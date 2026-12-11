#!/usr/bin/env python3
"""
vela-store: Detego's light event store and API. Python standard library only.

- Receives Vela events (ECS + vela.*) from the shipper:   POST /api/ingest
- Keeps them in SQLite with a retention window
- Streams them to Revelo (the UI) as Server-Sent Events:  GET  /api/stream
- Serves the UI itself, and tells it which mode it's in:  GET  /api/config.js
- On a station, forwards everything to arx when VELA_FORWARD_URL is set.
  On arx (VELA_ROLE=server) the same program is the class aggregator.

Pi 5 cost (estimate, confirm with benchmarks): ~30-60 MB RAM, well under
5% of one core at lab traffic, SQLite on NVMe.
"""
import json
import os
import queue
import sqlite3
import threading
import time
import uuid
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

SCHEMA_VERSION = "0.1.0"


def env(name, default=""):
    return os.environ.get(name, default).strip()


CFG = {
    "role": env("VELA_ROLE", "station"),               # station | server
    "mode": env("VELA_MODE", "TEST").upper(),          # TEST | LIVE
    "station": env("VELA_STATION", "vigil-01"),
    "port": int(env("VELA_STORE_PORT", "8040")),
    "data_dir": env("VELA_DATA_DIR", "/var/lib/vela"),
    "ui_dir": env("VELA_UI_DIR", str(Path(__file__).resolve().parent.parent.parent / "ui")),
    "retention_hours": float(env("VELA_RETENTION_HOURS", "72")),
    "forward_url": env("VELA_FORWARD_URL"),
    "stations": [s for s in env("VELA_STATIONS").split(",") if s] or None,
    "thermal_path": env("VELA_THERMAL_PATH", "/sys/class/thermal/thermal_zone0/temp"),
    "proc_path": env("VELA_PROC_PATH", "/proc"),
    "flow_rate_limit": int(env("VELA_STREAM_FLOWS_PER_SEC", "25")),
}
if CFG["mode"] not in ("TEST", "LIVE"):
    raise SystemExit("VELA_MODE must be TEST or LIVE")

# Default lab layout (Argo names, documentation addresses). Labs rename and
# re-address in their own env file, which stays out of the repo.
DEFAULT_DEVICES = [
    {"id": "castor", "role": "router", "ip": "192.0.2.1"},
    {"id": "pollux", "role": "switch", "ip": "192.0.2.2"},
    {"id": "arx", "role": "class server", "ip": "192.0.2.10"},
    {"id": "specula", "role": "wi-fi ap", "ip": "192.0.2.20"},
]


def topology():
    devices = json.loads(env("VELA_DEVICES_JSON") or "null") or DEFAULT_DEVICES
    names = CFG["stations"] or ([CFG["station"]] if CFG["role"] == "station" else sorted(HEALTH.keys()) or ["vigil-01"])
    stations = [{"id": s, "role": "station", "ip": "", "sandbox": ""} for s in names]
    return {"devices": devices, "stations": stations}


# ---------------------------------------------------------------- storage
class Store:
    def __init__(self, path):
        Path(path).parent.mkdir(parents=True, exist_ok=True)
        self.db = sqlite3.connect(path, check_same_thread=False, isolation_level=None)
        self.lock = threading.Lock()
        with self.lock:
            self.db.execute("PRAGMA journal_mode=WAL")
            self.db.execute("PRAGMA synchronous=NORMAL")
            self.db.execute("""CREATE TABLE IF NOT EXISTS events(
                id INTEGER PRIMARY KEY, ts TEXT, received REAL, kind TEXT, dataset TEXT,
                severity INTEGER, station TEXT, mode TEXT, doc TEXT)""")
            self.db.execute("CREATE INDEX IF NOT EXISTS ev_kind_id ON events(kind, id)")
            self.db.execute("CREATE INDEX IF NOT EXISTS ev_received ON events(received)")

    def add(self, events):
        now = time.time()
        rows = [(e.get("@timestamp", ""), now, e["event"].get("kind", "event"), e["event"].get("dataset", ""),
                 e["event"].get("severity"), e["vela"].get("station", ""), e["vela"].get("mode", ""),
                 json.dumps(e, separators=(",", ":"))) for e in events]
        with self.lock:
            self.db.execute("BEGIN")
            self.db.executemany("INSERT INTO events(ts,received,kind,dataset,severity,station,mode,doc) VALUES(?,?,?,?,?,?,?,?)", rows)
            self.db.execute("COMMIT")

    def recent(self, kind=None, limit=200):
        q, args = "SELECT doc FROM events", []
        if kind:
            q += " WHERE kind=?"; args.append(kind)
        q += " ORDER BY id DESC LIMIT ?"; args.append(int(limit))
        with self.lock:
            return [json.loads(r[0]) for r in self.db.execute(q, args)]

    def prune(self, hours):
        with self.lock:
            cur = self.db.execute("DELETE FROM events WHERE received < ?", (time.time() - hours * 3600,))
            return cur.rowcount

    def count(self):
        with self.lock:
            return self.db.execute("SELECT COUNT(*) FROM events").fetchone()[0]


# ---------------------------------------------------------------- live state
HEALTH = {}          # station -> latest health dict
HEALTH_LOCK = threading.Lock()
SUBSCRIBERS = set()  # queues of connected UIs
SUB_LOCK = threading.Lock()
RATE = {"count": 0}
STORY = {"now": None}
FORWARD_Q = queue.Queue(maxsize=50000)
STATS = {"ingested": 0, "rejected": 0, "forwarded": 0, "forward_errors": 0}


def publish(kind, data):
    msg = "event: %s\ndata: %s\n\n" % (kind, json.dumps(data, separators=(",", ":")))
    with SUB_LOCK:
        for q in list(SUBSCRIBERS):
            try:
                q.put_nowait(msg)
            except queue.Full:
                pass  # slow client: drop rather than grow memory


def _hostport(side):
    ip, port = side.get("ip", ""), side.get("port")
    return "%s:%s" % (ip, port) if port not in (None, "") else ip


def flow_summary(e):
    """One readable line for the event stream module."""
    src, dst, net = e.get("source", {}), e.get("destination", {}), e.get("network", {})
    what = ""
    if e.get("dns"):
        what = "DNS %s %s" % (e["dns"].get("type", "query"), e["dns"].get("question", {}).get("name", ""))
    elif e.get("http"):
        h = e["http"]
        what = "HTTP %s %s %s" % (h.get("request", {}).get("method", ""), e.get("url", {}).get("path", ""), h.get("response", {}).get("status_code", ""))
    elif e.get("tls"):
        what = "TLS %s" % e["tls"].get("client", {}).get("server_name", "")
    else:
        what = (net.get("protocol") or e["event"].get("dataset", "").replace("suricata.", "")).upper()
    return {
        "t": int(time.time() * 1000), "station": e["vela"].get("station", ""), "proto": net.get("transport", "") or "",
        "src": _hostport(src), "dst": _hostport(dst),
        "what": what.strip(),
    }


def normalize(e):
    """Accept an event if it has the Vela shape; fill vela.* defaults. Returns None to reject."""
    if not isinstance(e, dict) or not isinstance(e.get("event"), dict):
        return None
    v = e.setdefault("vela", {})
    v.setdefault("schema_version", SCHEMA_VERSION)
    v.setdefault("mode", CFG["mode"])
    v.setdefault("station", CFG["station"])
    v.setdefault("source", "unknown")
    if v["mode"] not in ("TEST", "LIVE"):
        return None
    e["event"].setdefault("id", uuid.uuid4().hex[:20])   # ECS event.id: lets the UI de-duplicate
    e.setdefault("@timestamp", time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime()) + "Z")
    return e


FLOW_BUDGET = {"sec": 0, "used": 0}


def ingest(events, store, forward=True):
    keep = []
    for e in events:
        e = normalize(e)
        if e is None:
            STATS["rejected"] += 1
            continue
        ds = e["event"].get("dataset", "")
        if ds == "vela.health":           # a station's health, forwarded to arx
            with HEALTH_LOCK:
                HEALTH[e["vela"]["station"]] = e["vela"].get("health", {})
            continue
        if ds == "vela.scenario":         # TEST scenario step from vela-replay
            STORY["now"] = e["vela"].get("story")
            publish("story", STORY["now"])
            if forward and CFG["forward_url"]:
                _forward(e)
            continue
        if ds == "suricata.stats":        # sensor counters: keep drops for health, don't store
            cap = e.get("suricata", {}).get("stats", {}).get("capture", {})
            with HEALTH_LOCK:
                h = HEALTH.setdefault(e["vela"]["station"], {})
                h["kernel_packets"] = cap.get("kernel_packets", 0)
                h["kernel_drops"] = cap.get("kernel_drops", 0)
            if forward and CFG["forward_url"]:
                _forward(e)
            continue
        keep.append(e)
    if not keep:
        return 0
    store.add(keep)
    STATS["ingested"] += len(keep)
    RATE["count"] += len(keep)
    now = int(time.time())
    if FLOW_BUDGET["sec"] != now:
        FLOW_BUDGET.update(sec=now, used=0)
    for e in keep:
        if e["event"].get("kind") == "alert":
            publish("alert", e)
        elif FLOW_BUDGET["used"] < CFG["flow_rate_limit"]:
            FLOW_BUDGET["used"] += 1
            publish("flow", flow_summary(e))
        if forward and CFG["forward_url"]:
            _forward(e)
    return len(keep)


def _forward(e):
    try:
        FORWARD_Q.put_nowait(e)
    except queue.Full:
        STATS["forward_errors"] += 1


# ---------------------------------------------------------------- background work
def read_cpu(proc):
    with open(os.path.join(proc, "stat")) as f:
        parts = [int(x) for x in f.readline().split()[1:]]
    idle = parts[3] + (parts[4] if len(parts) > 4 else 0)
    return idle, sum(parts)


def sample_health(prev):
    proc = CFG["proc_path"]
    h = {"station": CFG["station"], "online": True}
    try:
        idle, total = read_cpu(proc)
        if prev:
            di, dt = idle - prev[0], total - prev[1]
            h["cpu"] = round(100 * (1 - di / dt)) if dt else 0
        prev = (idle, total)
    except OSError:
        pass
    try:
        mem = {}
        with open(os.path.join(proc, "meminfo")) as f:
            for line in f:
                k, v = line.split(":", 1)
                mem[k] = int(v.split()[0])
        h["ram_total_gb"] = round(mem["MemTotal"] / 1048576, 1)
        h["ram_gb"] = round((mem["MemTotal"] - mem.get("MemAvailable", 0)) / 1048576, 1)
    except (OSError, KeyError, ValueError):
        pass
    try:
        with open(CFG["thermal_path"]) as f:
            h["temp_c"] = round(int(f.read().strip()) / 1000, 1)
    except (OSError, ValueError):
        pass
    return h, prev


def health_loop():
    prev = None
    while True:
        h, prev = sample_health(prev)
        with HEALTH_LOCK:
            cur = HEALTH.setdefault(CFG["station"], {})
            cur.update(h)
            snapshot = dict(cur)
        if CFG["forward_url"]:
            _forward({"event": {"kind": "metric", "dataset": "vela.health"},
                      "vela": {"schema_version": SCHEMA_VERSION, "mode": CFG["mode"], "station": CFG["station"],
                               "source": "vela-store", "health": snapshot}})
        time.sleep(2)


def ticker_loop():
    while True:
        time.sleep(1)
        n, RATE["count"] = RATE["count"], 0
        publish("rate", {"t": int(time.time() * 1000), "count": n})
        if int(time.time()) % 2 == 0:
            with HEALTH_LOCK:
                lst = [dict(v, station=k) for k, v in sorted(HEALTH.items()) if k and v.get("cpu") is not None]
            for h in lst:
                h.setdefault("ram_total_gb", 8)
                pk, dr = h.get("kernel_packets", 0), h.get("kernel_drops", 0)
                h["drop_pct"] = round(100 * dr / pk, 2) if pk else 0
            publish("health", lst)


def forward_loop():
    while True:
        batch = [FORWARD_Q.get()]
        try:
            while len(batch) < 500:
                batch.append(FORWARD_Q.get_nowait())
        except queue.Empty:
            pass
        body = "\n".join(json.dumps(e, separators=(",", ":")) for e in batch).encode()
        for attempt in range(5):
            try:
                req = urllib.request.Request(CFG["forward_url"], data=body, headers={"Content-Type": "application/x-ndjson"})
                urllib.request.urlopen(req, timeout=5).read()
                STATS["forwarded"] += len(batch)
                break
            except OSError:
                STATS["forward_errors"] += 1
                time.sleep(min(30, 2 ** attempt))
        time.sleep(0.5)


def prune_loop(store):
    while True:
        store.prune(CFG["retention_hours"])
        time.sleep(600)


# ---------------------------------------------------------------- HTTP
TYPES = {".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".css": "text/css; charset=utf-8",
         ".json": "application/json", ".png": "image/png", ".svg": "image/svg+xml", ".md": "text/plain; charset=utf-8"}


def public_config():
    return {"role": CFG["role"], "mode": CFG["mode"], "station": CFG["station"], "schema_version": SCHEMA_VERSION,
            "topology": topology()}


class Handler(BaseHTTPRequestHandler):
    server_version = "vela-store/0.1"
    store = None

    def log_message(self, fmt, *args):  # keep container logs quiet
        pass

    def _send(self, code, body, ctype="application/json"):
        if isinstance(body, (dict, list)):
            body = json.dumps(body).encode()
        elif isinstance(body, str):
            body = body.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        if self.path.split("?")[0] != "/api/ingest":
            return self._send(404, {"error": "not found"})
        n = int(self.headers.get("Content-Length") or 0)
        if n > 20 * 1024 * 1024:
            return self._send(413, {"error": "too large"})
        raw = self.rfile.read(n).decode("utf-8", "replace").strip()
        events = []
        try:
            if raw.startswith("["):
                events = json.loads(raw)
            elif raw:
                events = [json.loads(line) for line in raw.splitlines() if line.strip()]
        except ValueError:
            return self._send(400, {"error": "bad json"})
        accepted = ingest(events if isinstance(events, list) else [events], self.store)
        self._send(200, {"accepted": accepted})

    def do_GET(self):
        path, _, query = self.path.partition("?")
        args = dict(p.split("=", 1) for p in query.split("&") if "=" in p)
        if path == "/api/config.js":
            return self._send(200, "window.VELA_CONFIG = %s;\n" % json.dumps(public_config()), TYPES[".js"])
        if path == "/api/config":
            return self._send(200, public_config())
        if path == "/api/health":
            with HEALTH_LOCK:
                h = dict(HEALTH)
            return self._send(200, {"ok": True, "role": CFG["role"], "mode": CFG["mode"], "events_stored": self.store.count(),
                                    "stats": STATS, "stations": h})
        if path == "/api/events":
            kind = args.get("kind") or None
            limit = min(int(args.get("limit", "200")), 2000)
            return self._send(200, self.store.recent(kind, limit))
        if path == "/api/stream":
            return self.stream()
        return self.static(path)

    def stream(self):
        q = queue.Queue(maxsize=2000)
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream")
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Accel-Buffering", "no")
        self.end_headers()
        with SUB_LOCK:
            SUBSCRIBERS.add(q)
        try:
            self.wfile.write(("event: hello\ndata: %s\n\n" % json.dumps(public_config())).encode())
            if STORY["now"]:
                self.wfile.write(("event: story\ndata: %s\n\n" % json.dumps(STORY["now"])).encode())
            self.wfile.flush()
            while True:
                try:
                    msg = q.get(timeout=15)
                except queue.Empty:
                    msg = ": keep-alive\n\n"
                self.wfile.write(msg.encode())
                self.wfile.flush()
        except (BrokenPipeError, ConnectionResetError, OSError):
            pass
        finally:
            with SUB_LOCK:
                SUBSCRIBERS.discard(q)

    def static(self, path):
        root = Path(CFG["ui_dir"]).resolve()
        rel = path.lstrip("/") or "index.html"
        target = (root / rel).resolve()
        if root not in target.parents and target != root:
            return self._send(403, {"error": "forbidden"})
        if target.is_dir():
            target = target / "index.html"
        if not target.is_file():
            return self._send(404, {"error": "not found"})
        self._send(200, target.read_bytes(), TYPES.get(target.suffix, "application/octet-stream"))


def main():
    store = Store(os.path.join(CFG["data_dir"], "vela.sqlite3"))
    Handler.store = store
    for fn, a in ((health_loop, ()) if CFG["role"] == "station" else (None, ()), (ticker_loop, ()), (prune_loop, (store,))):
        if fn:
            threading.Thread(target=fn, args=a, daemon=True).start()
    if CFG["forward_url"]:
        threading.Thread(target=forward_loop, daemon=True).start()
    srv = ThreadingHTTPServer(("0.0.0.0", CFG["port"]), Handler)
    srv.daemon_threads = True
    print("vela-store %s role=%s mode=%s station=%s port=%d ui=%s forward=%s" % (
        SCHEMA_VERSION, CFG["role"], CFG["mode"], CFG["station"], CFG["port"], CFG["ui_dir"], CFG["forward_url"] or "-"), flush=True)
    srv.serve_forever()


if __name__ == "__main__":
    main()
