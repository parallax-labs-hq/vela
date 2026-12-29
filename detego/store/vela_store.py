#!/usr/bin/env python3
"""
vela-store: Detego's light event store and API. Python standard library only.

- Receives Vela events (ECS + vela.*) from the shipper:   POST /api/ingest
- Keeps them in SQLite with a retention window
- Streams them to Revelo (the UI) as Server-Sent Events:  GET  /api/stream
- Serves the UI itself, and tells it which mode it's in:  GET  /api/config.js
- Asks for a sign-in once an admin has made one (vela_accounts.py); events
  from sensors come in without one, so they never stop
- On a sensor, forwards everything to vela-01 (Arx build) when VELA_FORWARD_URL is set.
  On the Arx build server (VELA_ROLE=server) the same program is the class aggregator.

Pi 5 cost (estimate, confirm with benchmarks): ~30-60 MB RAM, well under
5% of one core at lab traffic, SQLite on NVMe.
"""
import json
import os
import queue
import re
import sqlite3
import ssl
import threading
import time
import uuid
import urllib.parse
import urllib.request
from http.cookies import CookieError, SimpleCookie
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

SCHEMA_VERSION = "0.1.0"

# Instruo lookups (CVE, known exploited, ATT&CK), optional: needs the database
# built by instruo/lookup/vela_lookup.py. Found next to this file in the image,
# or in the repo when run from a clone.
import sys as _sys
for _name in ("lookup", "pcap"):
    for _p in (Path(__file__).resolve().parent / ("instruo-" + _name), Path(__file__).resolve().parent.parent.parent / "instruo" / _name):
        if (_p / ("vela_%s.py" % _name)).exists():
            _sys.path.insert(0, str(_p))
            break
try:
    import vela_lookup
except ImportError:   # pragma: no cover
    vela_lookup = None
try:
    import vela_pcap
except ImportError:   # pragma: no cover
    vela_pcap = None


import vela_accounts   # next to this file
import vela_ctfd
import vela_detect
import vela_helper
import vela_score


def env(name, default=""):
    return os.environ.get(name, default).strip()


# "station" was the per-device word until 2026-12-16 (now "sensor"). Old
# settings (VELA_ROLE=station, VELA_STATION, VELA_STATIONS) and old events
# (vela.station) are still accepted so existing installs keep working.
CFG = {
    "role": {"station": "sensor"}.get(env("VELA_ROLE", "sensor"), env("VELA_ROLE", "sensor")),   # sensor | server
    "mode": env("VELA_MODE", "TEST").upper(),          # TEST | LIVE | ANIMUS
    "sensor": env("VELA_SENSOR") or env("VELA_STATION") or "sen-N1",
    "port": int(env("VELA_STORE_PORT", "8040")),
    # ANIMUS serves only the watched computer itself unless the owner opens it up on purpose.
    "bind": env("VELA_STORE_BIND") or ("127.0.0.1" if env("VELA_MODE", "TEST").upper() == "ANIMUS" else "0.0.0.0"),
    "data_dir": env("VELA_DATA_DIR", "/var/lib/vela"),
    # Https (ADR 0009): on while this folder holds vela.crt and vela.key (sudo vela-https). Empty = never.
    "tls_dir": env("VELA_TLS_DIR"),
    "https_port": int(env("VELA_HTTPS_PORT", "8443")),
    # CTFd (ADR 0010): the scoreboard, when sudo vela-ctfd turned it on. Students reach it over https only.
    "ctfd_url": env("VELA_CTFD_URL"),
    "ctfd_token": env("VELA_CTFD_TOKEN"),
    "ctfd_port": int(env("VELA_CTFD_PORT", "8444")),
    # The AI triage helper's model (ADR 0011), when sudo vela-helper turned it on. Empty = not installed.
    "helper_url": env("VELA_HELPER_URL"),
    "ui_dir": env("VELA_UI_DIR", str(Path(__file__).resolve().parent.parent.parent / "ui")),
    "retention_hours": float(env("VELA_RETENTION_HOURS", "72")),
    "forward_url": env("VELA_FORWARD_URL"),
    "sensors": [s for s in (env("VELA_SENSORS") or env("VELA_STATIONS")).split(",") if s] or None,
    "thermal_path": env("VELA_THERMAL_PATH", "/sys/class/thermal/thermal_zone0/temp"),
    "proc_path": env("VELA_PROC_PATH", "/proc"),
    "flow_rate_limit": int(env("VELA_STREAM_FLOWS_PER_SEC", "25")),
    # Protect the Pi's disk: alerts are always kept; other events are kept up to
    # this many per second (0 = no limit), and the store never holds more than
    # max_events (oldest go first). Retention hours still apply.
    "store_events_per_sec": int(env("VELA_STORE_EVENTS_PER_SEC", "200")),
    "max_events": int(env("VELA_STORE_MAX_EVENTS", "1500000")),
    "lookup_db": env("VELA_LOOKUP_DB"),
    # Packet viewer folders: "inbox" = the synthetic TEST pcaps replay writes (read-only,
    # pruned after 10 minutes); "kept" = captures saved for class, on this device only.
    "pcap_inbox": env("VELA_PCAP_VIEW_INBOX", "/var/lib/vela-pcaps/inbox"),
}
MODES = ("TEST", "LIVE", "ANIMUS")
if CFG["mode"] not in MODES:
    raise SystemExit("VELA_MODE must be TEST, LIVE or ANIMUS")

# ANIMUS (SPEC section 3) watches one computer, never a network. A store in
# ANIMUS mode on the watched machine accepts only host records (from
# detego/host/vela_host.py) and Vela's own records, so no network sensor's
# output can land in it even if one were started by mistake.
ANIMUS_DATASETS = ("osquery.", "vela.")


def animus_allows(e):
    ds = e["event"].get("dataset", "")
    return e["vela"].get("mode") == "ANIMUS" and ds.startswith(ANIMUS_DATASETS)

# Default lab layout (Argo names, documentation addresses). Labs rename and
# re-address in their own env file, which stays out of the repo.
DEFAULT_DEVICES = [
    {"id": "rtr-01", "role": "router", "ip": "192.0.2.1"},
    {"id": "sw-01", "role": "switch", "ip": "192.0.2.2"},
    {"id": "vela-01", "role": "Vela server (Arx build)", "ip": "192.0.2.10"},
    {"id": "ap-01", "role": "wi-fi ap", "ip": "192.0.2.20"},
]


# ---------------------------------------------------------------- Phase 2: BLUE core
TRIAGE_STATES = ("new", "investigating", "resolved")
DISPOSITIONS = ("true_positive", "false_positive", "benign")
CASE_STATUSES = ("open", "investigating", "closed")
EXPLAIN_PATH = env("VELA_EXPLAIN_PATH", str(Path(__file__).resolve().parent / "explain.json"))


def load_explain(path=None):
    try:
        with open(path or EXPLAIN_PATH) as f:
            return json.load(f)
    except (OSError, ValueError):
        return {"rules": {}, "techniques": {}, "categories": {}, "fallback": {}}


EXPLAIN = load_explain()


def explain(e, kb=None):
    """Plain-language explanation for an alert: by rule id, then ATT&CK technique,
    then category, then a general fallback. Returns {what, why, next, source}."""
    kb = kb or EXPLAIN
    rid = str(e.get("rule", {}).get("id", ""))
    tid = (e.get("threat") or {}).get("technique", {}).get("id", "")
    cat = e.get("rule", {}).get("category", "")
    for source, table, key in (("rule", "rules", rid), ("technique", "techniques", tid), ("category", "categories", cat)):
        hit = kb.get(table, {}).get(key) if key else None
        if hit:
            return dict(hit, source=source)
    fb = kb.get("fallback") or {}
    return dict(fb, source="fallback") if fb else None


# ---------------------------------------------------------------- passive discovery
# Hosts are learned only from traffic the sensors already see (no scanning, no
# packets sent). A service counts when something answered on it: an app-layer
# record (DNS, HTTP, TLS, SSH) or a Zeek connection the responder completed.
ASSETS = {}
ASSETS_LOCK = threading.Lock()
ASSETS_DIRTY = {"v": False}
APP_PROTOS = {"dns", "http", "tls", "ssh", "smb", "ftp", "smtp", "dhcp", "ntp", "rdp"}
ANSWERED = {"SF", "S1", "S2", "S3", "RSTO", "RSTR", "OTH"}   # Zeek conn_state: responder took part
WELL_KNOWN = {22: "ssh", 53: "dns", 80: "http", 443: "tls", 445: "smb", 3389: "rdp", 21: "ftp", 25: "smtp", 123: "ntp", 3306: "mysql", 8080: "http"}


def _asset(ip, now, sensor):
    a = ASSETS.get(ip)
    if a is None:
        a = ASSETS[ip] = {"ip": ip, "first_seen": now, "last_seen": now, "events": 0, "talked_to": 0,
                          "services": {}, "names": [], "sensors": [], "alerts": 0, "worst": 0}
    a["last_seen"] = now
    a["events"] += 1
    if sensor and sensor not in a["sensors"]:
        a["sensors"] = (a["sensors"] + [sensor])[-6:]
    return a


def learn(e, now=None):
    """Update the asset inventory from one stored event."""
    src, dst = e.get("source") or {}, e.get("destination") or {}
    sip, dip = src.get("ip"), dst.get("ip")
    if not sip and not dip:
        return
    now = now or time.time()
    st = e.get("vela", {}).get("sensor", "")
    ds = e["event"].get("dataset", "")
    with ASSETS_LOCK:
        a_src = _asset(sip, now, st) if sip else None
        a_dst = _asset(dip, now, st) if dip else None
        if a_src and dip:
            a_src["talked_to"] += 1
        if e["event"].get("kind") == "alert":
            for a in (a_src, a_dst):
                if a:
                    a["alerts"] += 1
                    a["worst"] = max(a["worst"], e["event"].get("severity") or 0)
            ASSETS_DIRTY["v"] = True
            return
        port, proto = dst.get("port"), (e.get("network") or {}).get("protocol") or ""
        transport = (e.get("network") or {}).get("transport") or ""
        answered = ds in ("suricata.dns", "suricata.http", "suricata.tls", "suricata.ssh", "zeek.dns", "zeek.http",
                          "zeek.ssl", "zeek.ssh") or (ds == "zeek.conn" and (e.get("zeek") or {}).get("conn_state") in ANSWERED)
        # Suricata logs DNS replies from the server's side (source = server): skip them,
        # and skip ephemeral client ports, so only real services are listed.
        reply = (e.get("dns") or {}).get("type") in ("answer", "response")
        ephemeral = isinstance(port, int) and port >= 32768 and ds != "zeek.conn"
        if a_dst and port and answered and not reply and not ephemeral:
            key = "%s/%s" % (transport or "tcp", port)
            svc = a_dst["services"].setdefault(key, {"name": proto if proto in APP_PROTOS else WELL_KNOWN.get(port, ""), "seen": 0})
            svc["seen"] += 1
            if not svc["name"] and proto:
                svc["name"] = proto
        name = (e.get("url") or {}).get("domain") or (e.get("tls") or {}).get("client", {}).get("server_name")
        if a_dst and name and name not in a_dst["names"]:
            a_dst["names"] = (a_dst["names"] + [name])[-5:]
        ASSETS_DIRTY["v"] = True


def guess_role(a):
    """A plain guess for the map: 'server' if it answers services, 'endpoint' if it only starts conversations."""
    names = {s["name"] for s in a["services"].values()}
    if "dns" in names and len(names) == 1:
        return "dns server"
    if a["services"]:
        return "server"
    return "endpoint" if a["talked_to"] else "seen"


def assets_view():
    with ASSETS_LOCK:
        out = [dict(a, role=guess_role(a)) for a in ASSETS.values()]
    out.sort(key=lambda a: tuple(int(x) if x.isdigit() else 0 for x in a["ip"].split(".")) if "." in a["ip"] else (999,))
    return out


def assets_loop(store):
    while True:
        time.sleep(10)
        if ASSETS_DIRTY["v"]:
            ASSETS_DIRTY["v"] = False
            with ASSETS_LOCK:
                snap = json.loads(json.dumps(ASSETS))
            store.save_assets(snap)
            publish("assets", {"count": len(snap)})


def topology():
    devices = json.loads(env("VELA_DEVICES_JSON") or "null") or DEFAULT_DEVICES
    names = CFG["sensors"] or ([CFG["sensor"]] if CFG["role"] == "sensor" else sorted(HEALTH.keys()) or ["sen-N1"])
    sensors = [{"id": s, "role": "sensor", "ip": "", "sandbox": ""} for s in names]
    return {"devices": devices, "sensors": sensors}


# ---------------------------------------------------------------- storage
def _run_doc(text):
    """A stored scenario run; runs saved before 2026-12-16 name the sensor "station"."""
    doc = json.loads(text)
    if "station" in doc:
        doc.setdefault("sensor", doc.pop("station"))
    return doc


class Store:
    def __init__(self, path):
        Path(path).parent.mkdir(parents=True, exist_ok=True)
        self.db = sqlite3.connect(path, check_same_thread=False, isolation_level=None)
        self.lock = threading.Lock()
        with self.lock:
            self.db.execute("PRAGMA journal_mode=WAL")
            self.db.execute("PRAGMA synchronous=NORMAL")
            # Stores made before 2026-12-16 call the sensor column "station".
            for table in ("events", "scenario_runs"):
                cols = [r[1] for r in self.db.execute("PRAGMA table_info(%s)" % table)]
                if "station" in cols and "sensor" not in cols:
                    self.db.execute("ALTER TABLE %s RENAME COLUMN station TO sensor" % table)
            self.db.execute("""CREATE TABLE IF NOT EXISTS events(
                id INTEGER PRIMARY KEY, ts TEXT, received REAL, kind TEXT, dataset TEXT,
                severity INTEGER, sensor TEXT, mode TEXT, doc TEXT)""")
            self.db.execute("CREATE INDEX IF NOT EXISTS ev_kind_id ON events(kind, id)")
            self.db.execute("CREATE INDEX IF NOT EXISTS ev_received ON events(received)")
            # Phase 2 (BLUE core): triage state per alert, and cases that group alerts.
            self.db.execute("""CREATE TABLE IF NOT EXISTS triage(
                event_id TEXT PRIMARY KEY, state TEXT, disposition TEXT, analyst TEXT,
                note TEXT, updated REAL)""")
            self.db.execute("""CREATE TABLE IF NOT EXISTS cases(
                id INTEGER PRIMARY KEY, title TEXT, status TEXT, severity INTEGER,
                analyst TEXT, summary TEXT, created REAL, updated REAL)""")
            self.db.execute("""CREATE TABLE IF NOT EXISTS case_events(
                case_id INTEGER, event_id TEXT, added REAL, PRIMARY KEY(case_id, event_id))""")
            self.db.execute("""CREATE TABLE IF NOT EXISTS case_notes(
                id INTEGER PRIMARY KEY, case_id INTEGER, ts REAL, analyst TEXT, text TEXT)""")
            # Phase 3/5: scenario runs, for the detection-coverage (gap) report.
            self.db.execute("""CREATE TABLE IF NOT EXISTS scenario_runs(
                run TEXT PRIMARY KEY, sensor TEXT, scenario_id TEXT, started REAL, doc TEXT)""")
            # Passive discovery: every address seen in traffic, and what it serves.
            self.db.execute("""CREATE TABLE IF NOT EXISTS assets(
                ip TEXT PRIMARY KEY, doc TEXT, last_seen REAL)""")
            # The latest wiring from vela-wiring: which device is on which switch port.
            self.db.execute("CREATE TABLE IF NOT EXISTS wiring(id INTEGER PRIMARY KEY CHECK(id=1), doc TEXT)")
            # The latest hardware check of each device, from vela-hardware.
            self.db.execute("CREATE TABLE IF NOT EXISTS hardware(device TEXT PRIMARY KEY, checked REAL, doc TEXT)")
            self.db.execute("CREATE TABLE IF NOT EXISTS settings(name TEXT PRIMARY KEY, value TEXT)")
            self.db.execute("CREATE INDEX IF NOT EXISTS ev_event_id ON events(json_extract(doc, '$.event.id'))")

    def add(self, events):
        now = time.time()
        rows = [(e.get("@timestamp", ""), now, e["event"].get("kind", "event"), e["event"].get("dataset", ""),
                 e["event"].get("severity"), e["vela"].get("sensor", ""), e["vela"].get("mode", ""),
                 json.dumps(e, separators=(",", ":"))) for e in events]
        with self.lock:
            self.db.execute("BEGIN")
            self.db.executemany("INSERT INTO events(ts,received,kind,dataset,severity,sensor,mode,doc) VALUES(?,?,?,?,?,?,?,?)", rows)
            self.db.execute("COMMIT")

    def setting(self, name, default=None):
        with self.lock:
            row = self.db.execute("SELECT value FROM settings WHERE name=?", (name,)).fetchone()
        return json.loads(row[0]) if row else default

    def set_setting(self, name, value):
        with self.lock:
            self.db.execute("INSERT OR REPLACE INTO settings(name,value) VALUES(?,?)", (name, json.dumps(value)))

    def remove_batch(self, batch):
        """Delete the practice events a range play loaded under this tag, and nothing else."""
        with self.lock:
            return self.db.execute("DELETE FROM events WHERE instr(doc, ?) > 0 AND json_extract(doc, '$.vela.batch')=?", (json.dumps(batch), batch)).rowcount

    def recent(self, kind=None, limit=200, since=0):
        q, args = "SELECT doc FROM events", []
        if kind:
            q += " WHERE kind=?"; args.append(kind)
            if since:
                q += " AND received>=?"; args.append(since)
        q += " ORDER BY id DESC LIMIT ?"; args.append(int(limit))
        with self.lock:
            return [json.loads(r[0]) for r in self.db.execute(q, args)]

    def prune(self, hours):
        with self.lock:
            cur = self.db.execute("DELETE FROM events WHERE received < ?", (time.time() - hours * 3600,))
            return cur.rowcount

    def record_step(self, story, sensor, now):
        run = story.get("run")
        if not run:
            return
        with self.lock:
            r = self.db.execute("SELECT doc FROM scenario_runs WHERE run=?", (run,)).fetchone()
            doc = _run_doc(r[0]) if r else {"run": run, "sensor": sensor, "scenario_id": story.get("scenario_id"),
                                              "plan": story.get("all", []), "steps": {}}
            doc["steps"][str(story.get("step"))] = {"started": story.get("started") or now, "received": now,
                                                     "label": story.get("label"), "expect": story.get("expect") or {}}
            self.db.execute("INSERT OR REPLACE INTO scenario_runs(run,sensor,scenario_id,started,doc) VALUES(?,?,?,?,?)",
                            (run, sensor, doc["scenario_id"], min(s["received"] for s in doc["steps"].values()), json.dumps(doc)))

    def runs(self, limit=20):
        with self.lock:
            rows = self.db.execute("SELECT doc FROM scenario_runs ORDER BY started DESC LIMIT ?", (limit,)).fetchall()
        return [_run_doc(r[0]) for r in rows]

    def alerts_between(self, sensor, t0, t1):
        with self.lock:
            rows = self.db.execute("SELECT doc, received FROM events WHERE kind='alert' AND sensor=? AND received>=? AND received<? ORDER BY id",
                                   (sensor, t0, t1)).fetchall()
        return [(json.loads(d), r) for d, r in rows]

    def save_assets(self, assets):
        with self.lock:
            self.db.execute("BEGIN")
            self.db.executemany("INSERT OR REPLACE INTO assets(ip,doc,last_seen) VALUES(?,?,?)",
                                [(ip, json.dumps(a, separators=(",", ":")), a["last_seen"]) for ip, a in assets.items()])
            self.db.execute("COMMIT")

    def load_assets(self):
        with self.lock:
            return {r[0]: json.loads(r[1]) for r in self.db.execute("SELECT ip, doc FROM assets")}

    def save_wiring(self, doc):
        with self.lock:
            self.db.execute("INSERT OR REPLACE INTO wiring(id,doc) VALUES(1,?)", (json.dumps(doc, separators=(",", ":")),))

    def wiring(self):
        with self.lock:
            row = self.db.execute("SELECT doc FROM wiring WHERE id=1").fetchone()
        return json.loads(row[0]) if row else None

    def save_hardware(self, device, doc):
        with self.lock:
            self.db.execute("DELETE FROM hardware WHERE checked < ?", (time.time() - HARDWARE_KEEP,))
            known = self.db.execute("SELECT COUNT(*) FROM hardware WHERE device<>?", (device,)).fetchone()[0]
            if known < HARDWARE_DEVICES:
                self.db.execute("INSERT OR REPLACE INTO hardware(device,checked,doc) VALUES(?,?,?)",
                                (device, doc["checked"], json.dumps(doc, separators=(",", ":"))))

    def hardware(self):
        with self.lock:
            rows = self.db.execute("SELECT device, doc FROM hardware WHERE checked >= ? ORDER BY device", (time.time() - HARDWARE_KEEP,)).fetchall()
        return [dict(json.loads(d), device=n) for n, d in rows]

    def cap(self, max_events):
        """Delete the oldest events beyond max_events. Returns rows removed."""
        with self.lock:
            lo, hi = self.db.execute("SELECT MIN(id), MAX(id) FROM events").fetchone()
            if lo is None or hi - lo + 1 <= max_events:
                return 0
            return self.db.execute("DELETE FROM events WHERE id <= ?", (hi - max_events,)).rowcount

    def count(self):
        with self.lock:
            return self.db.execute("SELECT COUNT(*) FROM events").fetchone()[0]

    # ---- Phase 2: triage and cases (BLUE core) ----
    def by_event_ids(self, ids):
        if not ids:
            return []
        marks = ",".join("?" * len(ids))
        with self.lock:
            rows = self.db.execute("SELECT doc FROM events WHERE json_extract(doc, '$.event.id') IN (%s) ORDER BY id" % marks, list(ids))
            return [json.loads(r[0]) for r in rows]

    def triage_of(self, ids):
        if not ids:
            return {}
        marks = ",".join("?" * len(ids))
        with self.lock:
            rows = self.db.execute("SELECT event_id,state,disposition,analyst,note,updated FROM triage WHERE event_id IN (%s)" % marks, list(ids))
            return {r[0]: {"state": r[1], "disposition": r[2], "analyst": r[3], "note": r[4], "updated": r[5]} for r in rows}

    def set_triage(self, ids, state, disposition=None, analyst="", note=""):
        now = time.time()
        with self.lock:
            self.db.execute("BEGIN")
            for i in ids:
                self.db.execute("""INSERT INTO triage(event_id,state,disposition,analyst,note,updated) VALUES(?,?,?,?,?,?)
                    ON CONFLICT(event_id) DO UPDATE SET state=excluded.state, disposition=excluded.disposition,
                    analyst=excluded.analyst, note=CASE WHEN excluded.note='' THEN triage.note ELSE excluded.note END,
                    updated=excluded.updated""", (i, state, disposition, analyst, note, now))
            self.db.execute("COMMIT")
        return self.triage_of(ids)

    def alerts(self, state=None, limit=200):
        """Recent alerts with their triage merged in as vela.triage."""
        docs = self.recent("alert", limit if not state else 2000, self.setting("queue_since", 0))
        tri = self.triage_of([d["event"]["id"] for d in docs if d.get("event", {}).get("id")])
        out = []
        for d in docs:
            t = tri.get(d["event"].get("id")) or {"state": "new", "disposition": None}
            d.setdefault("vela", {})["triage"] = t
            if state and t["state"] != state:
                continue
            out.append(d)
            if len(out) >= limit:
                break
        return out

    def create_case(self, title, severity=2, analyst="", summary="", event_ids=()):
        now = time.time()
        with self.lock:
            cur = self.db.execute("INSERT INTO cases(title,status,severity,analyst,summary,created,updated) VALUES(?,?,?,?,?,?,?)",
                                  (title, "open", int(severity), analyst, summary, now, now))
            cid = cur.lastrowid
        if event_ids:
            self.add_to_case(cid, event_ids)
        return self.get_case(cid)

    def add_to_case(self, cid, event_ids):
        now = time.time()
        with self.lock:
            self.db.execute("BEGIN")
            for i in event_ids:
                self.db.execute("INSERT OR IGNORE INTO case_events(case_id,event_id,added) VALUES(?,?,?)", (cid, i, now))
            self.db.execute("UPDATE cases SET updated=? WHERE id=?", (now, cid))
            self.db.execute("COMMIT")

    def update_case(self, cid, fields):
        allowed = {k: v for k, v in fields.items() if k in ("title", "status", "severity", "analyst", "summary")}
        if "status" in allowed and allowed["status"] not in CASE_STATUSES:
            raise ValueError("status must be one of %s" % ", ".join(CASE_STATUSES))
        if not allowed:
            return self.get_case(cid)
        sets = ", ".join("%s=?" % k for k in allowed)
        with self.lock:
            self.db.execute("UPDATE cases SET %s, updated=? WHERE id=?" % sets, list(allowed.values()) + [time.time(), cid])
        return self.get_case(cid)

    def add_note(self, cid, text, analyst=""):
        now = time.time()
        with self.lock:
            self.db.execute("INSERT INTO case_notes(case_id,ts,analyst,text) VALUES(?,?,?,?)", (cid, now, analyst, text))
            self.db.execute("UPDATE cases SET updated=? WHERE id=?", (now, cid))
        return self.get_case(cid)

    def list_cases(self):
        with self.lock:
            rows = self.db.execute("""SELECT c.id,c.title,c.status,c.severity,c.analyst,c.summary,c.created,c.updated,
                (SELECT COUNT(*) FROM case_events e WHERE e.case_id=c.id) FROM cases c ORDER BY c.updated DESC""").fetchall()
        return [dict(zip(("id", "title", "status", "severity", "analyst", "summary", "created", "updated", "alert_count"), r)) for r in rows]

    def get_case(self, cid):
        with self.lock:
            r = self.db.execute("SELECT id,title,status,severity,analyst,summary,created,updated FROM cases WHERE id=?", (cid,)).fetchone()
            if not r:
                return None
            ids = [x[0] for x in self.db.execute("SELECT event_id FROM case_events WHERE case_id=? ORDER BY added", (cid,))]
            notes = [dict(zip(("ts", "analyst", "text"), n)) for n in
                     self.db.execute("SELECT ts,analyst,text FROM case_notes WHERE case_id=? ORDER BY ts", (cid,))]
        c = dict(zip(("id", "title", "status", "severity", "analyst", "summary", "created", "updated"), r))
        events = self.by_event_ids(ids)
        events.sort(key=lambda e: e.get("@timestamp", ""))
        c["event_ids"], c["notes"], c["timeline"] = ids, notes, events
        c["techniques"] = sorted({e["threat"]["technique"]["id"] for e in events
                                  if isinstance(e.get("threat"), dict) and e["threat"].get("technique", {}).get("id")})
        return c


# ---------------------------------------------------------------- live state
HEALTH = {}          # sensor -> latest health dict
HEALTH_LOCK = threading.Lock()
SUBSCRIBERS = set()  # queues of connected UIs
SUB_LOCK = threading.Lock()
RATE = {"count": 0}
STORY = {"now": None}
FORWARD_Q = queue.Queue(maxsize=50000)
STATS = {"ingested": 0, "rejected": 0, "forwarded": 0, "forward_errors": 0, "not_stored": 0}
STORE_BUDGET = {"sec": 0, "used": 0}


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
    """One readable line for the event stream panel."""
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
        "t": int(time.time() * 1000), "sensor": e["vela"].get("sensor", ""), "proto": net.get("transport", "") or "",
        "src": _hostport(src), "dst": _hostport(dst),
        "what": what.strip(),
    }


def normalize(e):
    """Accept an event if it has the Vela shape; fill vela.* defaults. Returns None to reject."""
    if not isinstance(e, dict) or not isinstance(e.get("event"), dict):
        return None
    v = e.setdefault("vela", {})
    if "station" in v:                     # events from a sensor not yet updated (pre 2026-12-16)
        old = v.pop("station")
        v.setdefault("sensor", old)
    if isinstance(v.get("story"), dict) and "station" in v["story"]:
        v["story"].setdefault("sensor", v["story"].pop("station"))
    v.setdefault("schema_version", SCHEMA_VERSION)
    v.setdefault("mode", CFG["mode"])
    v.setdefault("sensor", CFG["sensor"])
    v.setdefault("source", "unknown")
    if v["mode"] not in MODES:
        return None
    if CFG["mode"] == "ANIMUS" and CFG["role"] != "server" and not animus_allows(e):
        return None
    e["event"].setdefault("id", uuid.uuid4().hex[:20])   # ECS event.id: lets the UI de-duplicate
    e.setdefault("@timestamp", time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime()) + "Z")
    return e


HARDWARE_KEEP = 30 * 86400     # a device that has not reported for 30 days leaves the list
HARDWARE_DEVICES = 200
HARDWARE_LEVELS = ("ok", "warn", "fail")


def hardware_doc(h):
    """A vela-hardware report with nothing in it but what the panel shows, or None if it is not one."""
    if not isinstance(h, dict) or not isinstance(h.get("items"), list) or not isinstance(h.get("checked"), (int, float)):
        return None
    items = [{"area": str(i.get("area", ""))[:20], "level": i["level"], "what": str(i.get("what", ""))[:200], "fix": str(i.get("fix", ""))[:300]}
             for i in h["items"][:40] if isinstance(i, dict) and i.get("level") in HARDWARE_LEVELS]
    # The device's own clock may be wrong: a closed lab has no time server.
    return {"checked": min(h["checked"], time.time()), "result": max((i["level"] for i in items), key=HARDWARE_LEVELS.index, default="ok"), "items": items}


INSTANCES = {}                 # device -> latest report from vela-instances: its practice targets, newest only
INSTANCE_NAMES = re.compile(r"store|dvwa|team-([1-9]|1[0-2])")
GAMES = ("null-society",)      # terminal games on ep-10: seats and levels instead of one score
GAME_KEY = re.compile(r"[a-z0-9-]{1,40}")
CTFD = None                    # vela_ctfd.CTFd, set by main() when CTFd is on
INSTANCE_STATES = ("up", "starting", "stopped")


def instances_doc(d):
    """A vela-instances report with nothing in it but what the panels show, or None if it is not one."""
    if not isinstance(d, dict) or not isinstance(d.get("instances"), list):
        return None

    def num(x, top=1e11):
        return max(0, min(x, top)) if isinstance(x, (int, float)) and x == x else 0
    # Times come from ep-10's own clock, which a closed lab never corrects: turn them into ours.
    rows, off = [], time.time() - num(d["now"]) if num(d.get("now")) else 0
    for i in d["instances"][:20]:
        if isinstance(i, dict) and i.get("name") in GAMES and i.get("state") in INSTANCE_STATES:
            levels = [{"key": x["key"], "title": str(x.get("title", ""))[:80], "points": int(num(x.get("points"), 10000))}
                      for x in (i.get("levels") if isinstance(i.get("levels"), list) else [])[:100] if isinstance(x, dict) and GAME_KEY.fullmatch(str(x.get("key")))]
            keys = {x["key"] for x in levels}
            seats = [{"name": s["name"], "done": {k: num(t) + off for k, t in s["done"].items() if k in keys and num(t)}}
                     for s in (i.get("seats") if isinstance(i.get("seats"), list) else [])[:60]
                     if isinstance(s, dict) and vela_ctfd.SEAT.fullmatch(str(s.get("name"))) and isinstance(s.get("done"), dict)]
            rows.append({"name": i["name"], "tool": i["name"], "title": str(i.get("title", ""))[:60], "port": int(num(i.get("port"), 65535)),
                         "state": i["state"], "levels": levels, "seats": seats})
            continue
        if not isinstance(i, dict) or not INSTANCE_NAMES.fullmatch(str(i.get("name"))) or i.get("state") not in INSTANCE_STATES:
            continue
        r = {"name": i["name"], "tool": "dvwa" if i["name"] == "dvwa" else "juice-shop", "port": int(num(i.get("port"), 65535)), "state": i["state"]}
        if r["tool"] == "juice-shop":
            r["saved"] = i.get("saved") is True
            r["reset"] = num(i.get("reset")) + off if num(i.get("reset")) else 0
            if isinstance(i.get("solved"), int):
                recent = [x for x in i.get("recent") or [] if isinstance(x, dict)] if isinstance(i.get("recent"), list) else []
                r.update(solved=num(i["solved"], 999), usable=num(i.get("usable"), 999),
                         recent=[{"name": str(x.get("name", ""))[:80], "stars": int(num(x.get("stars"), 6)), "at": num(x.get("at")) + off} for x in recent[:5]])
                if isinstance(i.get("done"), dict):
                    r["done"] = {str(k)[:80]: num(t) + off for k, t in list(i["done"].items())[:200] if num(t)}
        rows.append(r)
    return {"store": str(d.get("store", ""))[:40], "received": time.time(), "instances": rows}


def instances_view():
    with ORDERS_CV:
        order_sweep()
        orders = [dict(o) for o in ORDERS]
    with HEALTH_LOCK:
        return [dict(d, instances=[{k: v for k, v in i.items() if k != "done"} for i in d["instances"]], device=n, now=time.time(), orders_on=machine_here(n), orders=[o for o in orders if o["device"] == n][-8:])
                for n, d in sorted(INSTANCES.items())]


def credit(doc):
    """Solves on a paired machine become points for the CTFd account of the same name."""
    done, finished = [], []
    if not CTFD:
        return
    for i in doc["instances"]:
        if i["tool"] == "juice-shop" and i["name"] != "store":
            done += [(i["name"], "juice-shop", k, t) for k, t in i.get("done", {}).items()]
        for s in i.get("seats", []):
            done += [(s["name"], i["tool"], k, t) for k, t in s["done"].items()]
            if i["tool"] == vela_ctfd.GAME and i["levels"] and len(s["done"]) == len(i["levels"]):
                finished.append((s["name"], max(s["done"].values())))
    try:
        for i in doc["instances"]:
            if i.get("levels"):
                CTFD.levels(i["tool"], i["title"], i["levels"])
        if (done or finished) and CTFD.credit(done, finished):
            publish("ctfd", {})
    except vela_ctfd.Problem as ex:
        print("vela-store: points not passed on, trying again with the next report: %s" % ex, flush=True)


FLOW_BUDGET = {"sec": 0, "used": 0}
HOST_FACTS = {}   # ANIMUS: sensor -> latest vela.host_facts from detego/host/vela_host.py
HOST_CHECK = {"requested": 0.0}   # ANIMUS "Check now": vela-host asks osquery at once when this is newer than its last round


DETECTIONS = None   # vela_detect.Detections, set by main(): searches saved as detections
SCORES = None       # vela_score.Scores
HELPER = None       # vela_helper.Helper, when the AI helper is installed


def ingest(events, store, forward=True, bulk=False):
    """bulk: a range play loading practice records. They skip the per-second limit, and stay on this server."""
    keep, raised = [], []
    for e in events:
        e = normalize(e)
        if e is None:
            STATS["rejected"] += 1
            continue
        ds = e["event"].get("dataset", "")
        if ds == "vela.health":           # a sensor's health, forwarded to the Arx build server
            with HEALTH_LOCK:
                HEALTH[e["vela"]["sensor"]] = e["vela"].get("health", {})
            continue
        if ds == "vela.host_facts":       # ANIMUS: the watched machine at a glance (latest only, not stored)
            with HEALTH_LOCK:
                HOST_FACTS[e["vela"]["sensor"]] = dict(e["vela"].get("host") or {}, updated=e["@timestamp"])
            publish("host", {"sensor": e["vela"]["sensor"], "host": HOST_FACTS[e["vela"]["sensor"]]})
            if forward and CFG["forward_url"]:
                _forward(e)
            continue
        if ds == "vela.wiring":           # switch ports, from scripts/vela-wiring (latest only)
            w = e["vela"].get("wiring")
            if isinstance(w, dict) and all(isinstance(w.get(k), list) for k in ("links", "switches")) and isinstance(w.get("macs"), dict):
                store.save_wiring(w)
                if forward and CFG["forward_url"]:
                    _forward(e)
            else:
                STATS["rejected"] += 1
            continue
        if ds == "vela.hardware":         # a device's daily hardware check, from scripts/vela-hardware (latest only)
            h = hardware_doc(e["vela"].get("hardware"))
            if h and e["vela"]["sensor"]:
                store.save_hardware(str(e["vela"]["sensor"])[:40], h)
                publish("hardware", store.hardware())
                if forward and CFG["forward_url"]:
                    _forward(e)
            else:
                STATS["rejected"] += 1
            continue
        if ds == "vela.instances":        # practice targets on ep-10, from scripts/vela-instances (latest only, not stored)
            d, name = instances_doc(e["vela"].get("instances")), str(e["vela"]["sensor"] or "")[:40]
            with HEALTH_LOCK:
                # Anyone on the lab network can post here, so a paired machine's own report always wins.
                sure = INSTANCES.get(name, {})
                keep_it = bool(d and name and (name in INSTANCES or len(INSTANCES) < 20)) and not (sure.get("sure") and time.time() - sure["received"] < 70)
                if keep_it:
                    INSTANCES[name] = d
            if keep_it:
                publish("instances", instances_view())
                if forward and CFG["forward_url"]:
                    _forward(e)
            else:
                STATS["rejected"] += 1
            continue
        if ds == "vela.scenario":         # TEST scenario step from vela-replay
            STORY["now"] = e["vela"].get("story")
            if isinstance(STORY["now"], dict):
                store.record_step(STORY["now"], e["vela"]["sensor"], time.time())
            publish("story", STORY["now"])
            if forward and CFG["forward_url"]:
                _forward(e)
            continue
        if ds == "suricata.stats":        # sensor counters: keep drops for health, don't store
            cap = e.get("suricata", {}).get("stats", {}).get("capture", {})
            with HEALTH_LOCK:
                h = HEALTH.setdefault(e["vela"]["sensor"], {})
                h["kernel_packets"] = cap.get("kernel_packets", 0)
                h["kernel_drops"] = cap.get("kernel_drops", 0)
            if forward and CFG["forward_url"]:
                _forward(e)
            continue
        if DETECTIONS and CFG["mode"] != "ANIMUS":
            raised += filter(None, map(normalize, DETECTIONS.see(e, _epoch((e.get("event") or {}).get("start") or e.get("@timestamp"), time.time()))))
        if e["event"].get("kind") != "alert" and CFG["store_events_per_sec"] and not bulk:
            sec = int(time.time())
            if STORE_BUDGET["sec"] != sec:
                STORE_BUDGET.update(sec=sec, used=0)
            if STORE_BUDGET["used"] >= CFG["store_events_per_sec"]:
                learn(e)                      # still teaches discovery
                STATS["not_stored"] += 1      # counted in the event rate, not written to disk
                RATE["count"] += 1
                continue
            STORE_BUDGET["used"] += 1
        keep.append(e)
    accepted = len(keep)
    keep += raised
    if not keep:
        return 0
    for e in keep:
        if e["event"].get("kind") == "alert" and "explain" not in e["vela"]:
            ex = explain(e)
            if ex:
                e["vela"]["explain"] = ex
    store.add(keep)
    for e in keep:
        learn(e)
    STATS["ingested"] += len(keep)
    RATE["count"] += len(keep)
    now = int(time.time())
    if FLOW_BUDGET["sec"] != now:
        FLOW_BUDGET.update(sec=now, used=0)
    for e in keep:
        if e["event"].get("kind") == "alert":
            publish("alert", e)
            if HELPER:
                HELPER.see(e)
        elif FLOW_BUDGET["used"] < CFG["flow_rate_limit"]:
            FLOW_BUDGET["used"] += 1
            publish("flow", flow_summary(e))
        if forward and CFG["forward_url"]:
            _forward(e)
    return accepted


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
    h = {"sensor": CFG["sensor"], "online": True}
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
            cur = HEALTH.setdefault(CFG["sensor"], {})
            cur.update(h)
            snapshot = dict(cur)
        if CFG["forward_url"]:
            _forward({"event": {"kind": "metric", "dataset": "vela.health"},
                      "vela": {"schema_version": SCHEMA_VERSION, "mode": CFG["mode"], "sensor": CFG["sensor"],
                               "source": "vela-store", "health": snapshot}})
        time.sleep(2)


def ticker_loop():
    while True:
        time.sleep(1)
        n, RATE["count"] = RATE["count"], 0
        publish("rate", {"t": int(time.time() * 1000), "count": n})
        if int(time.time()) % 2 == 0:
            with HEALTH_LOCK:
                lst = [dict(v, sensor=k) for k, v in sorted(HEALTH.items()) if k and v.get("cpu") is not None]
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
        if CFG["max_events"]:
            store.cap(CFG["max_events"])
        time.sleep(60)


PIPELINE_LAG = 120   # seconds an alert may take from packet to store


def _epoch(ts, default):
    """ISO 8601 (Suricata: 2026-12-12T08:19:24.729979+0000, Zeek: ...Z) -> epoch seconds."""
    import datetime
    if not ts:
        return default
    t = str(ts).replace("Z", "+00:00")
    if len(t) > 5 and t[-5] in "+-" and t[-3] != ":":
        t = t[:-2] + ":" + t[-2:]
    try:
        return datetime.datetime.fromisoformat(t).timestamp()
    except ValueError:
        return default


def coverage(store, run_doc, now=None):
    """Detection coverage for one scenario run: for each step, did an alert with an
    expected ATT&CK technique (or rule id) arrive while the step ran, how fast, and
    were the step's alerts triaged. The PURPLE detection-gap report."""
    now = now or time.time()
    steps = sorted(run_doc["steps"].items(), key=lambda kv: int(kv[0]))
    starts = [st.get("started") or st["received"] for _, st in steps]
    durations = [b - a for a, b in zip(starts, starts[1:]) if b > a]
    out, total, hit = [], 0, 0
    for idx, (num, st) in enumerate(steps):
        # Step windows use the scenario clock (packet times), not arrival times:
        # alerts reach the store a few seconds after the packets (sensor + shipper).
        t0 = st.get("started") or st["received"]
        if idx + 1 < len(steps):
            t1 = steps[idx + 1][1].get("started") or steps[idx + 1][1]["received"]
        else:   # last step so far: assume it lasts as long as the longest earlier step
            t1 = t0 + max(durations or [60])
        alerts = [(a, r) for a, r in store.alerts_between(run_doc["sensor"], t0 - 5, t1 + PIPELINE_LAG)
                  if t0 <= _epoch(a.get("@timestamp"), r) < t1]
        want_t = set(st["expect"].get("techniques") or [])
        want_r = {str(x) for x in st["expect"].get("rules") or []}
        seen_t = {(a.get("threat") or {}).get("technique", {}).get("id") for a, _ in alerts} - {None}
        matched = [(a, r) for a, r in alerts if (a.get("threat") or {}).get("technique", {}).get("id") in want_t
                   or str(a.get("rule", {}).get("id")) in want_r]
        tri = store.triage_of([a["event"]["id"] for a, _ in alerts if a["event"].get("id")])
        expected = bool(want_t or want_r)
        detected = bool(matched) if expected else None
        # Not matched yet but the step ended under a minute ago: alerts may still be on the way.
        pending = expected and not matched and now - min(t1, now) < 60
        if pending:
            detected = None
        if expected and not pending:
            total += 1
            hit += 1 if detected else 0
        out.append({"step": int(num), "label": st["label"], "expected": sorted(want_t | want_r),
                    "detected": detected, "pending": bool(pending), "missing": sorted(want_t - seen_t) if expected and not pending else [],
                    "time_to_detect_s": round(max(0.0, matched[0][1] - t0), 1) if matched else None,
                    "alerts": len(alerts), "triaged": sum(1 for v in tri.values() if v["state"] != "new"),
                    "techniques_seen": sorted(seen_t), "running": idx + 1 == len(steps) and len(steps) < len(run_doc.get("plan") or steps)})
    return {"run": run_doc["run"], "sensor": run_doc["sensor"], "scenario_id": run_doc["scenario_id"],
            "steps": out, "detected": hit, "expected": total,
            "score_pct": round(100 * hit / total) if total else None}


def coverage_report(cov):
    lines = ["# Detection coverage: %s" % cov["scenario_id"], "",
             "Sensor %s, run %s. Detected %d of %d steps that should raise an alert%s." % (
                 cov["sensor"], cov["run"], cov["detected"], cov["expected"],
                 " (%d%%)" % cov["score_pct"] if cov["score_pct"] is not None else ""), "",
             "| Step | Expected | Detected | Time to detect | Alerts | Triaged | Gap |", "|---|---|---|---|---|---|---|"]
    for s in cov["steps"]:
        det = "-" if s["detected"] is None else ("yes" if s["detected"] else "**no**")
        ttd = "%.0f s" % s["time_to_detect_s"] if s["time_to_detect_s"] is not None else "-"
        gap = ", ".join(s["missing"]) if s["missing"] else "-"
        lines.append("| %d %s | %s | %s | %s | %d | %d | %s |" % (s["step"], s["label"], ", ".join(s["expected"]) or "-", det, ttd,
                                                              s["alerts"], s["triaged"], gap))
    lines += ["", "A gap is an expected ATT&CK technique with no alert during its step. Close it by tuning or adding a rule, then run the scenario again.", ""]
    return "\n".join(lines)


def case_report(c):
    """A case as a Markdown incident report (industry layout: summary, timeline,
    techniques, analyst notes, disposition)."""
    sev = {1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT"}
    when = lambda t: time.strftime("%Y-%m-%d %H:%M UTC", time.gmtime(t))
    out = ["# Case %d: %s" % (c["id"], c["title"]), "",
           "| Field | Value |", "|---|---|",
           "| Status | %s |" % c["status"], "| Severity | %s |" % sev.get(c["severity"], c["severity"]),
           "| Analyst | %s |" % (c["analyst"] or "-"), "| Opened | %s |" % when(c["created"]),
           "| Updated | %s |" % when(c["updated"]), "| Mode | %s |" % CFG["mode"], ""]
    out += ["## Summary", "", c["summary"] or "_No summary yet._", ""]
    out += ["## Timeline", "", "| Time | Severity | Alert | From | To | ATT&CK |", "|---|---|---|---|---|---|"]
    for e in c["timeline"]:
        t = (e.get("threat") or {}).get("technique", {})
        out.append("| %s | %s | %s | %s | %s | %s |" % (
            e.get("@timestamp", "")[:19].replace("T", " "), sev.get(e["event"].get("severity"), ""),
            e.get("rule", {}).get("name", e["event"].get("dataset", "")),
            _hostport(e.get("source", {})), _hostport(e.get("destination", {})),
            ("%s %s" % (t.get("id", ""), t.get("name", ""))).strip() or "-"))
    if not c["timeline"]:
        out.append("| - | - | No alerts linked yet | - | - | - |")
    out += ["", "## ATT&CK techniques", ""]
    out += ["- [%s](https://attack.mitre.org/techniques/%s/)" % (t, t.replace(".", "/")) for t in c["techniques"]] or ["_None mapped._"]
    out += ["", "## Analyst notes", ""]
    out += ["- %s %s: %s" % (when(n["ts"]), n["analyst"] or "analyst", n["text"]) for n in c["notes"]] or ["_No notes yet._"]
    scope = {"TEST": "Addresses shown are from the synthetic TEST network only.",
             "LIVE": "Addresses shown are from the authorized lab network only.",
             "ANIMUS": "Records come from the watched machine only; no network traffic was captured."}[CFG["mode"]]
    out += ["", "_Generated by Vela. Mode %s. %s_" % (CFG["mode"], scope), ""]
    return "\n".join(out)


def host_report(store, limit=2000):
    """ANIMUS: the watched machine as a Markdown report (facts, then every change with its triage)."""
    sev = {1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT"}
    with HEALTH_LOCK:
        machines = dict(HOST_FACTS)
        health = dict(HEALTH)
    out = ["# Host report", "", "_Generated by Vela at %s. Mode %s. Records come from the watched machine only; "
           "no network traffic was captured._" % (time.strftime("%Y-%m-%d %H:%M UTC", time.gmtime()), CFG["mode"]), ""]
    for name, f in sorted(machines.items()) or [(CFG["sensor"], {})]:
        os_, sys_, h = f.get("os") or {}, f.get("system") or {}, health.get(name) or {}
        out += ["## %s" % name, "", "| Field | Value |", "|---|---|",
                "| System | %s %s |" % (os_.get("name", "n/a"), os_.get("version", "")),
                "| Processor | %s |" % sys_.get("cpu_brand", "n/a"),
                "| Processes | %s |" % (f.get("processes") or {}).get("count", "n/a"),
                "| Disk free | %s of %s GB |" % ((f.get("disk") or {}).get("free_gb", "n/a"), (f.get("disk") or {}).get("total_gb", "n/a"))]
        if h.get("cpu") is not None:
            out.append("| CPU / memory / temperature | %s%% / %s of %s GB / %s |" % (
                h.get("cpu"), h.get("ram_gb", "n/a"), h.get("ram_total_gb", "n/a"),
                "%s °C" % h["temp_c"] if h.get("temp_c") is not None else "n/a"))
        out.append("")
    changes = [e for e in store.recent(None, limit) if str(e["event"].get("dataset", "")).startswith("osquery.")]
    changes.reverse()
    tri = store.triage_of([e["event"]["id"] for e in changes if e["event"].get("kind") == "alert"])
    out += ["## Changes since the baseline", "", "| Time (UTC) | Change | Severity | ATT&CK | Triage | Analyst note |", "|---|---|---|---|---|---|"]
    for e in changes:
        t = (e.get("threat") or {}).get("technique", {})
        tr = tri.get(e["event"]["id"], {})
        out.append("| %s | %s | %s | %s | %s | %s |" % (
            e.get("@timestamp", "")[:19].replace("T", " "), (e.get("message") or "").replace("|", "/"),
            sev.get(e["event"].get("severity"), "event"), ("%s %s" % (t.get("id", ""), t.get("name", ""))).strip() or "-",
            (tr.get("state") or ("new" if e["event"].get("kind") == "alert" else "-")) + (" (%s)" % tr["disposition"] if tr.get("disposition") else ""),
            (tr.get("note") or "").replace("|", "/").replace("\n", " ")))
    if not changes:
        out.append("| - | No changes since the baseline | - | - | - | - |")
    out += ["", "Removals are recorded as events, not alerts, except for watched files. Techniques: https://attack.mitre.org/techniques/enterprise/", ""]
    return "\n".join(out)


LOOKUP = {}

# ---------------------------------------------------------------- HTTP
TYPES = {".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".css": "text/css; charset=utf-8",
         ".json": "application/json", ".png": "image/png", ".svg": "image/svg+xml", ".md": "text/plain; charset=utf-8"}


def public_config():
    return {"role": CFG["role"], "mode": CFG["mode"], "sensor": CFG["sensor"], "schema_version": SCHEMA_VERSION,
            "topology": topology(), "helper": HELPER is not None}


COOKIE = "vela_session"
# Answered without a sign-in: what sensors and checks use, and signing in itself.
# Everything else under / that is not listed needs a sign-in once sign-in is on.
OPEN_GET = ("/api/health", "/api/host/check", "/api/me")
OPEN_POST = ("/api/ingest", "/api/login", "/api/logout")
MACHINE_POST = ("/api/pair", "/api/orders/next", "/api/orders/result", "/api/report")   # paired machines: https and a key of their own
SEARCHES = threading.BoundedSemaphore(2)   # searches at the same time
STREAM_RECHECK = 15   # seconds between sign-in checks on an open live stream
OPEN_USER = {"name": "", "level": "admin"}   # sign-in off: everyone may do everything, as before


class Tls:
    """The https side: reads the certificate vela-https made, again whenever it changes, so nothing needs a restart."""
    lock, ctx, seen = threading.Lock(), None, None

    @classmethod
    def context(cls):
        """An SSLContext, or None while https is off."""
        if not CFG["tls_dir"]:
            return None
        crt, key, off = (os.path.join(CFG["tls_dir"], n) for n in ("vela.crt", "vela.key", "off"))
        try:
            now = None if os.path.exists(off) else (os.stat(crt).st_mtime_ns, os.stat(key).st_mtime_ns)
        except OSError:
            now = None
        with cls.lock:
            if now != cls.seen:
                cls.ctx = None
                if now:
                    try:
                        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
                        ctx.minimum_version = ssl.TLSVersion.TLSv1_2
                        ctx.load_cert_chain(crt, key)
                        cls.ctx = ctx
                    except (OSError, ssl.SSLError) as ex:   # caught halfway through a change: look again next time
                        print("vela-store: https certificate not readable: %s" % ex, flush=True)
                        return None
                cls.seen = now
            return cls.ctx


class HttpsServer(ThreadingHTTPServer):
    daemon_threads = True
    secure = True

    def process_request_thread(self, request, client_address):
        """The handshake runs in the connection's own thread, so one slow browser never holds up the rest."""
        ctx = Tls.context()
        try:
            if ctx is None:
                raise OSError("https is off")
            request.settimeout(10)
            request = ctx.wrap_socket(request, server_side=True)
            request.settimeout(None)
        except (OSError, ValueError):              # off, not https, or a browser that does not trust us yet
            self.close_request(request)
            return
        super().process_request_thread(request, client_address)

    def handle_error(self, request, client_address):
        """A browser that closes a page mid-answer is not worth a page of log."""
        if not isinstance(_sys.exc_info()[1], OSError):
            super().handle_error(request, client_address)


# ---- orders for paired machines (ADR 0009): what the Challenges view's buttons send ----
# Vela never connects to the machine. The machine asks for its next order over https.
ORDER_WAIT, ORDER_RUN, MACHINE_HERE = 30, 300, 45   # seconds: to be picked up, to finish, and since a machine last asked
ORDER_KINDS = ("reset", "undo", "start", "stop")
ORDERS, ORDERS_CV, MACHINES_SEEN, MACHINE_ASKING = [], threading.Condition(), {}, {}


def order_sweep():
    """Give up on orders nobody picked up, so a reset never happens long after the click. Call with ORDERS_CV held."""
    now = time.time()
    for o in ORDERS:
        if o["state"] == "waiting" and now - o["at"] > ORDER_WAIT:
            o.update(state="failed", text="%s did not pick this up. Nothing was changed." % o["device"])
        elif o["state"] == "running" and now - o["at"] > ORDER_RUN:
            o.update(state="failed", text="%s did not say how it went. Look there: sudo vela-instances log" % o["device"])
    del ORDERS[:-40]


def machine_here(device):
    return time.monotonic() - MACHINES_SEEN.get(device, -1e9) < MACHINE_HERE


def order_new(device, order, target, by):
    """Returns (order, None) or (None, why not)."""
    with HEALTH_LOCK:
        here = INSTANCES.get(device, {}).get("instances", [])
        known = {i["name"] for i in here if i["tool"] not in GAMES}
        if order == "reset":               # one seat of a game, or all of them
            known |= {"%s:%s" % (i["name"], s) for i in here if i["tool"] in GAMES for s in [x["name"] for x in i["seats"]] + ["all"]}
    if order not in ORDER_KINDS or not (target in known or (target == "teams" and order == "reset" and any(n.startswith("team-") for n in known))):
        return None, "that device has no such target"
    if target == "dvwa" and order in ("reset", "undo"):
        return None, "DVWA resets from its own Setup page"
    with ORDERS_CV:
        order_sweep()
        if not machine_here(device):
            return None, "%s is not connected for orders" % device
        if ":" in target and any(o["device"] == device and o["state"] in ("waiting", "running") and o["target"].split(":")[0] == target.split(":")[0] for o in ORDERS):
            return None, "still busy with the last order for that game"
        if any(o["device"] == device and o["state"] in ("waiting", "running") and (o["target"] == target or "teams" in (o["target"], target)) for o in ORDERS):
            return None, "still busy with the last order for that target"
        o = {"id": uuid.uuid4().hex[:12], "device": device, "order": order, "target": target, "by": by, "at": time.time(), "state": "waiting", "text": ""}
        ORDERS.append(o)
        ORDERS_CV.notify_all()
    print("vela-store: order %s %s on %s by %s" % (order, target, device, by), flush=True)
    return o, None


def order_next(device, wait=20):
    """The next order for this machine, or None after a while without one."""
    end, me = time.monotonic() + wait, object()
    with ORDERS_CV:
        MACHINE_ASKING[device] = me
        ORDERS_CV.notify_all()
        while True:
            if MACHINE_ASKING[device] is not me:       # it asked again: this connection is dead, and must not take the order
                return None
            MACHINES_SEEN[device] = time.monotonic()
            order_sweep()
            o = next((o for o in ORDERS if o["device"] == device and o["state"] == "waiting"), None)
            if o:
                o["state"] = "running"
                return {k: o[k] for k in ("id", "order", "target", "by")}
            left = end - time.monotonic()
            if left <= 0:
                return None
            ORDERS_CV.wait(left)


def order_done(device, oid, ok, text):
    with ORDERS_CV:
        MACHINES_SEEN[device] = time.monotonic()
        for o in ORDERS:
            if o["id"] == oid and o["device"] == device and o["state"] == "running":
                o.update(state="done" if ok else "failed", text=str(text)[:400])
                return True
    return False


class Handler(BaseHTTPRequestHandler):
    server_version = "vela-store/0.1"
    store = None
    accounts = None      # vela_accounts.Accounts, set by main(); None = no sign-in (tests)
    user = OPEN_USER

    # ---- sign-in ----
    def who(self):
        """The signed-in user, OPEN_USER while sign-in is off, or None. An accounts
        file that can't be read counts as None: refuse rather than open up."""
        try:
            if self.accounts is None or not self.accounts.sign_in_on():
                return OPEN_USER
            if self.must_move():
                return None
            return self.accounts.session(self._token())
        except sqlite3.Error as ex:
            print("vela-store: accounts file not readable, refusing: %s" % ex, flush=True)
            return None

    def private(self):
        """Can nobody on the network read this? Https, or a browser on this server itself."""
        return getattr(self.server, "secure", False) or self.headers.get("Host", "").rsplit(":", 1)[0] in ("localhost", "127.0.0.1")

    def must_move(self):
        """Once people sign in, a browser on plain http is sent to https: no password or sign-in crosses the network in the clear."""
        return not self.private() and Tls.context() is not None

    def _token(self):
        try:
            c = SimpleCookie(self.headers.get("Cookie", "")).get(COOKIE)
        except CookieError:
            return ""
        return c.value if c else ""

    def _own_page(self):
        """A browser names the page a POST comes from; another site's page may not post here."""
        origin = self.headers.get("Origin")
        return not origin or origin.split("://", 1)[-1] == self.headers.get("Host", "")

    def _refuse(self, code, why):
        try:
            self._json_body()   # read what was sent, so the browser sees the answer
        except ValueError:
            pass
        self._send(code, {"error": why})

    def login(self):
        try:
            body = self._json_body(64 * 1024)
            name, password = str(body.get("name", ""))[:64], str(body.get("password", ""))[:256]
        except (ValueError, AttributeError):
            return self._send(400, {"error": "bad json"})
        try:
            if self.accounts is None or not self.accounts.sign_in_on():
                return self._send(200, {"sign_in": False})
            if self.must_move():
                return self._send(403, {"error": "Sign in over https: https://%s/" % self.https_host()})
            token = self.accounts.sign_in(name, password, self.client_address[0])
        except vela_accounts.TooManyTries:
            return self._send(429, {"error": "Too many wrong passwords. Wait a minute, then try again."})
        except sqlite3.Error:
            return self._send(503, {"error": "Vela can't read its accounts. On the server, run: sudo vela-accounts list"})
        if not token:
            return self._send(401, {"error": "That name and password don't match."})
        self._send(200, {"sign_in": True}, cookie="%s=%s; Path=/; HttpOnly; SameSite=Lax%s" % (COOKIE, token, "; Secure" if getattr(self.server, "secure", False) else ""))

    def logout(self):
        try:
            if self.accounts is not None and self._token() and self.accounts.sign_in_on():
                self.accounts.sign_out(self._token())
        except sqlite3.Error:
            pass
        self._send(200, {"ok": True}, cookie="%s=; Path=/; Max-Age=0; HttpOnly; SameSite=Lax" % COOKIE)

    def https_host(self):
        host = self.headers.get("Host", "").rsplit(":", 1)[0]
        return "%s:%d" % (host if re.fullmatch(r"[A-Za-z0-9.-]{1,253}", host) else CFG["sensor"], CFG["https_port"])

    def log_message(self, fmt, *args):  # keep container logs quiet
        pass

    def _send(self, code, body, ctype="application/json", cookie=None):
        if isinstance(body, (dict, list)):
            body = json.dumps(body).encode()
        elif isinstance(body, str):
            body = body.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        if cookie:
            self.send_header("Set-Cookie", cookie)
        self.end_headers()
        self.wfile.write(body)

    def _json_body(self, limit=1024 * 1024):
        n = int(self.headers.get("Content-Length") or 0)
        if n > limit:
            raise ValueError("too large")
        raw = self.rfile.read(n).decode("utf-8", "replace").strip()
        return json.loads(raw) if raw else {}

    def blue(self, method, path, args):
        """Phase 2 BLUE core API: triage and cases. Returns True if handled."""
        st = self.store
        parts = [p for p in path.split("/") if p][1:]   # drop "api"
        if not parts or parts[0] not in ("alerts", "triage", "cases", "explain"):
            return False
        try:
            body = self._json_body() if method == "POST" else {}
        except ValueError:
            self._send(400, {"error": "bad json"}); return True
        analyst = self.user["name"] or str(body.get("analyst", ""))[:40]   # signed in: always your own name
        if parts == ["alerts"] and method == "GET":
            state = args.get("state") or None
            self._send(200, st.alerts(state, min(int(args.get("limit", "200")), 2000))); return True
        if parts == ["explain"] and method == "GET":
            self._send(200, EXPLAIN); return True
        if parts == ["triage"] and method == "POST":
            ids = [str(i) for i in body.get("ids", [])][:500]
            state = body.get("state", "")
            disp = body.get("disposition") or None
            if state not in TRIAGE_STATES or (disp and disp not in DISPOSITIONS) or not ids:
                self._send(400, {"error": "need ids, state in %s, optional disposition in %s" % (TRIAGE_STATES, DISPOSITIONS)}); return True
            if state == "resolved" and not disp:
                self._send(400, {"error": "a resolved alert needs a disposition"}); return True
            res = st.set_triage(ids, state, disp, analyst, str(body.get("note", ""))[:2000])
            publish("triage", res)
            self._send(200, res); return True
        if parts == ["cases"]:
            if method == "GET":
                self._send(200, st.list_cases()); return True
            title = str(body.get("title", "")).strip()[:120]
            if not title:
                self._send(400, {"error": "a case needs a title"}); return True
            c = st.create_case(title, body.get("severity", 2), analyst, str(body.get("summary", ""))[:4000],
                               [str(i) for i in body.get("event_ids", [])][:500])
            publish("case", {"id": c["id"], "title": c["title"], "status": c["status"]})
            self._send(201, c); return True
        if parts[0] == "cases" and len(parts) >= 2 and parts[1].isdigit():
            cid = int(parts[1])
            if st.get_case(cid) is None:
                self._send(404, {"error": "no such case"}); return True
            sub = parts[2] if len(parts) > 2 else ""
            try:
                if method == "GET" and not sub:
                    c = st.get_case(cid)
                elif method == "POST" and not sub:
                    c = st.update_case(cid, body)
                elif method == "POST" and sub == "notes" and str(body.get("text", "")).strip():
                    c = st.add_note(cid, str(body["text"])[:4000], analyst)
                elif method == "POST" and sub == "alerts":
                    st.add_to_case(cid, [str(i) for i in body.get("event_ids", [])][:500]); c = st.get_case(cid)
                elif method == "GET" and sub == "report":
                    self._send(200, case_report(st.get_case(cid)), "text/markdown; charset=utf-8"); return True
                else:
                    self._send(400, {"error": "unsupported"}); return True
            except ValueError as ex:
                self._send(400, {"error": str(ex)}); return True
            publish("case", {"id": c["id"], "title": c["title"], "status": c["status"]})
            self._send(200, c); return True
        self._send(404, {"error": "not found"}); return True

    def machine_post(self, path):
        """A paired machine (vela-instances on ep-10) asks for its orders and says how they went."""
        if not getattr(self.server, "secure", False) or self.accounts is None:
            return self._refuse(403, "https only")
        try:
            body = self._json_body(64 * 1024)
            name = str(body.get("name", ""))[:40]
            if path == "/api/pair":
                key = self.accounts.finish_pairing(name, str(body.get("secret", ""))[:64])
                return self._send(200, {"key": key}) if key else self._send(403, {"error": "that code is wrong, used or too old"})
            if not self.accounts.machine(name, str(body.get("key", ""))[:128]):
                return self._send(403, {"error": "not paired"})
        except (ValueError, AttributeError):
            return self._send(400, {"error": "bad json"})
        except sqlite3.Error:
            return self._send(503, {"error": "accounts not readable"})
        if path == "/api/report":
            d = instances_doc(body.get("instances"))
            if not d:
                return self._send(400, {"error": "not a report"})
            with HEALTH_LOCK:
                INSTANCES[name] = dict(d, sure=True)
            publish("instances", instances_view())
            self._send(200, {"ok": True})
            return credit(d)
        if path == "/api/orders/next":
            new = not machine_here(name)
            if new:
                MACHINES_SEEN[name] = time.monotonic()
                publish("instances", instances_view())
            o = order_next(name)
            if o:
                publish("instances", instances_view())
            return self._send(200, {"order": o})
        ok = order_done(name, str(body.get("id", "")), bool(body.get("ok")), body.get("text", ""))
        publish("instances", instances_view())
        return self._send(200, {"ok": ok})

    def may_order(self):
        """Admins only, signed in, and never over plain http. Says why not, or returns True."""
        if self.user is OPEN_USER:
            self._refuse(403, "turn on sign-in first: on the server, run sudo vela-accounts add NAME --level admin")
        elif not self.private():
            self._refuse(403, "https only")
        elif not vela_accounts.at_least(self.user["level"], "admin"):
            self._refuse(403, "admins only")
        else:
            return True
        return False

    def ctfd(self, path, args):
        """The CTFd panel and the challenge editor. Even looking is for signed-in admins: hidden challenges and answers are in here."""
        if not self.may_order():
            return None
        if CTFD is None:
            return self._refuse(404, "CTFd is off: on the server, run sudo vela-ctfd on")
        try:
            if self.command == "POST":
                out = CTFD.change(self._json_body(vela_ctfd.MAX_FILE), self.user["name"])
                publish("ctfd", {})
                return self._send(200, out)
            if path == "/api/ctfd/challenge":
                return self._send(200, CTFD.challenge(args.get("id", "")))
            if path == "/api/ctfd/file":
                return self._send(200, CTFD.file())
            return self._send(200, CTFD.view())
        except vela_ctfd.Problem as ex:
            return self._send(409, {"error": str(ex)[:1].upper() + str(ex)[1:]})
        except (ValueError, AttributeError, TypeError, KeyError):
            return self._send(400, {"error": "Vela could not read that"})

    def order(self):
        """A button in the Challenges view. Admins only, signed in, and never over plain http."""
        if not self.may_order():
            return None
        try:
            body = self._json_body(64 * 1024)
            o, why = order_new(str(body.get("device", "")), str(body.get("order", "")), str(body.get("target", "")), self.user["name"])
        except (ValueError, AttributeError):
            return self._send(400, {"error": "bad json"})
        if not o:
            return self._send(409, {"error": why})
        publish("instances", instances_view())
        return self._send(202, o)

    def desk(self, path, args):
        """Search, detections, the red vs blue score, the AI helper and the classroom controls. Returns True if handled."""
        if path not in ("/api/search", "/api/detections", "/api/score", "/api/score/report", "/api/helper", "/api/classroom"):
            return False
        post, admin = self.command == "POST", vela_accounts.at_least(self.user["level"], "admin")
        no = lambda why, code=403: self._send(code, {"error": why[:1].upper() + why[1:]}) or True
        try:
            body = self._json_body() if post else {}
            if not isinstance(body, dict):
                raise ValueError("Vela could not read that")
            by = self.user["name"] or str(body.get("analyst", ""))[:40]
            if path == "/api/search" and not post:
                if not SEARCHES.acquire(timeout=10):
                    return no("other searches are still running. Try again in a moment", 429)
                try:
                    out = vela_detect.search(self.store, urllib.parse.unquote_plus(args.get("q", "")))
                finally:
                    SEARCHES.release()
                out["rows"] = [dict(flow_summary(e), at=e.get("@timestamp", "")) for e in out["events"]]
                return self._send(200, out) or True
            if path == "/api/detections":
                if post and body.get("do") == "delete":
                    DETECTIONS.delete(body.get("id"))
                elif post:
                    DETECTIONS.save(body, by)
                if post:
                    publish("detections", {})
                return self._send(200, {"detections": DETECTIONS.all()}) or True
            if path == "/api/score/report" and not post:
                return self._send(200, SCORES.report(), "text/markdown; charset=utf-8") or True
            if path == "/api/score":
                if post and body.get("do") == "call":
                    SCORES.call(body, by)
                elif post:
                    if not admin:
                        return no("only the white team (an admin sign-in) can do that")
                    SCORES.change(body)
                if post:
                    publish("score", {})
                return self._send(200, dict(SCORES.view(admin), sign_in=self.user is not OPEN_USER)) or True
            if path == "/api/helper":
                if HELPER is None:
                    return self._send(200, {"installed": False, "on": False, "calls": []}) or True
                if post and "on" in body:
                    if not admin:
                        return no("only an admin can switch the helper")
                    HELPER.switch(bool(body["on"]), by)
                elif post:
                    HELPER.answer(body, by)
                if post:
                    publish("helper", {})
                return self._send(200, HELPER.view(admin and self.user is not OPEN_USER)) or True
            if path == "/api/classroom" and post:       # clear the queue: older alerts leave the screens, nothing is deleted
                if not admin:
                    return no("admins only")
                self.store.set_setting("queue_since", time.time() if body.get("clear") else 0)
                publish("classroom", {})
            if path == "/api/classroom":
                return self._send(200, {"queue_since": self.store.setting("queue_since", 0)}) or True
        except ValueError as ex:                        # BadSearch and Problem are ValueErrors with a sentence in them
            return no("Vela could not read that" if isinstance(ex, json.JSONDecodeError) else str(ex), 400)
        return no("not found", 404)

    def do_POST(self):
        path = self.path.split("?")[0]
        if path in MACHINE_POST:
            return self.machine_post(path)
        if path in ("/api/login", "/api/logout"):
            if not self._own_page():
                return self._refuse(403, "not from this page")
            return self.login() if path == "/api/login" else self.logout()
        if path not in OPEN_POST:
            self.user = self.who()
            if self.user is None:
                return self._refuse(401, "sign in first")
            if self.user is not OPEN_USER and not self._own_page():
                return self._refuse(403, "not from this page")
            if not vela_accounts.at_least(self.user["level"], "analyst"):
                return self._refuse(403, "view only: this sign-in can't change anything")
        if path == "/api/orders":
            return self.order()
        if path == "/api/ctfd":
            return self.ctfd(path, {})
        if path == "/api/pcaps/keep":
            try:
                name = str(self._json_body().get("name", ""))
            except ValueError:
                return self._send(400, {"error": "bad json"})
            src = self.pcap_path("inbox", name)
            if not src:
                return self._send(404, {"error": "no such capture"})
            dst_dir = self.pcap_dirs()["kept"]
            os.makedirs(dst_dir, exist_ok=True)
            with open(src, "rb") as a, open(os.path.join(dst_dir, name), "wb") as b:
                b.write(a.read())
            return self._send(200, {"kept": name})
        if path == "/api/host/check":     # ANIMUS host action: read-only, so any analyst may ask
            HOST_CHECK["requested"] = time.time()
            return self._send(200, {"requested": HOST_CHECK["requested"]})
        if self.desk(path, {}) or self.blue("POST", path, {}):
            return
        if path != "/api/ingest":
            return self._send(404, {"error": "not found"})
        opts = dict(p.split("=", 1) for p in self.path.partition("?")[2].split("&") if "=" in p)
        if "remove" in opts:              # a range play takes back the practice events it loaded
            if CFG["forward_url"] or not re.fullmatch(r"[a-z0-9-]{1,40}", opts["remove"]):
                return self._refuse(400, "not a batch on this server")
            return self._send(200, {"removed": self.store.remove_batch(opts["remove"])})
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
        bulk = opts.get("bulk") == "1" and not CFG["forward_url"]
        if bulk and len(events) > 5000:
            return self._send(413, {"error": "5000 events at most in one request"})
        accepted = ingest(events if isinstance(events, list) else [events], self.store, bulk=bulk)
        self._send(200, {"accepted": accepted})

    def do_GET(self):
        path, _, query = self.path.partition("?")
        args = dict(p.split("=", 1) for p in query.split("&") if "=" in p)
        self.user = self.who()
        if path == "/api/me":
            signed_in = self.user is not None and self.user is not OPEN_USER
            return self._send(200, {"sign_in": self.user is not OPEN_USER, "user": self.user if signed_in else None})
        if self.user is None and path not in OPEN_GET:
            # Only the program's own files (no data in them); static() sends pages to the sign-in page.
            return self._send(401, {"error": "sign in first"}) if path.startswith("/api") else self.static(path)
        if path in ("/api/config", "/api/config.js"):
            cfg = dict(public_config(), user=None if self.user is OPEN_USER else self.user,
                       private=self.private(), https="https://%s/" % self.https_host() if Tls.context() else "",
                       ctfd="https://%s:%d/" % (self.https_host().rsplit(":", 1)[0], CFG["ctfd_port"]) if CTFD else "")
            if path == "/api/config":
                return self._send(200, cfg)
            return self._send(200, "window.VELA_CONFIG = %s;\n" % json.dumps(cfg), TYPES[".js"])
        if path == "/api/health":
            with HEALTH_LOCK:
                h = dict(HEALTH)
            if self.user is None and self.client_address[0] != "127.0.0.1":
                return self._send(200, {"ok": True, "role": CFG["role"], "mode": CFG["mode"]})
            return self._send(200, {"ok": True, "role": CFG["role"], "mode": CFG["mode"], "events_stored": self.store.count(),
                                    "stats": STATS, "sensors": h})
        if path == "/api/host/check":
            return self._send(200, {"requested": HOST_CHECK["requested"]})
        if path == "/api/host/report":
            return self._send(200, host_report(self.store), "text/markdown; charset=utf-8")
        if path == "/api/host":           # ANIMUS "This machine" facts, latest per watched machine
            with HEALTH_LOCK:
                hf = dict(HOST_FACTS)
            return self._send(200, {"mode": CFG["mode"], "machines": hf})
        if path == "/api/events":
            kind = args.get("kind") or None
            limit = min(int(args.get("limit", "200")), 2000)
            return self._send(200, self.store.recent(kind, limit))
        if path == "/api/stream":
            return self.stream()
        if path.startswith("/api/pcaps"):
            return self.pcaps(path, args)
        if path == "/api/lookup":
            return self.lookup(args)
        if path in ("/api/coverage/sensors", "/api/coverage/stations"):   # old path kept for older pages
            # Class view (Arx build server): each sensor's current run and its last finished run.
            by = {}
            for r in self.store.runs(400):
                by.setdefault(r["sensor"], []).append(r)
            out = []
            for st, rs in sorted(by.items()):
                cur = coverage(self.store, rs[0])
                done = next((coverage(self.store, r) for r in rs[1:]), None)
                out.append({"sensor": st, "scenario_id": cur["scenario_id"], "current": {k: cur[k] for k in ("run", "detected", "expected", "score_pct")},
                            "current_steps": [{k: x[k] for k in ("step", "label", "detected", "pending")} for x in cur["steps"]],
                            "last_full": {k: done[k] for k in ("run", "detected", "expected", "score_pct")} if done else None,
                            "runs": len(rs)})
            return self._send(200, {"sensors": out})
        if path in ("/api/coverage", "/api/coverage/report"):
            runs = self.store.runs(50)
            if args.get("run"):
                runs = [r for r in runs if r["run"] == args["run"]]
            if not runs:
                return self._send(200, {"runs": [], "coverage": None})
            cov = coverage(self.store, runs[0])
            if path.endswith("report"):
                return self._send(200, coverage_report(cov), "text/markdown; charset=utf-8")
            prev = None
            if not args.get("run") and len(runs) > 1:
                p = coverage(self.store, runs[1])
                prev = {k: p[k] for k in ("run", "detected", "expected", "score_pct")}
            return self._send(200, {"runs": [{"run": r["run"], "sensor": r["sensor"], "scenario_id": r["scenario_id"]} for r in runs],
                                    "coverage": cov, "previous": prev})
        if path == "/api/assets":
            return self._send(200, {"mode": CFG["mode"], "assets": assets_view()})
        if path == "/api/wiring":         # null until vela-wiring has read a switch
            return self._send(200, {"wiring": self.store.wiring()})
        if path == "/api/hardware":       # latest hardware check per device, from vela-hardware
            return self._send(200, {"devices": self.store.hardware()})
        if path in ("/api/ctfd", "/api/ctfd/challenge", "/api/ctfd/file"):
            return self.ctfd(path, args)
        if path == "/api/instances":      # practice targets and each team's progress, from vela-instances
            return self._send(200, {"devices": instances_view()})
        if self.desk(path, args) or self.blue("GET", path, args):
            return
        return self.static(path)

    def pcap_dirs(self):
        return {"inbox": CFG["pcap_inbox"], "kept": os.path.join(CFG["data_dir"], "pcaps")}

    def pcap_path(self, folder, name):
        d = self.pcap_dirs().get(folder)
        if not d or not name or "/" in name or name.startswith(".") or not name.endswith((".pcap", ".cap")):
            return None
        p = os.path.join(d, name)
        return p if os.path.isfile(p) else None

    def pcaps(self, path, args):
        """GET /api/pcaps                          list captures
           GET /api/pcaps/<folder>/<name>?offset=  packet summaries (500 per page)
           GET /api/pcaps/<folder>/<name>/<n>      one packet: layers + hex
           POST /api/pcaps/keep {name}             copy an inbox capture to kept"""
        if vela_pcap is None:
            return self._send(200, {"ready": False, "files": []})
        parts = [p for p in path.split("/") if p][2:]
        if not parts:
            files = []
            for folder, d in self.pcap_dirs().items():
                try:
                    for n in sorted(os.listdir(d), reverse=True):
                        fp = os.path.join(d, n)
                        if n.endswith((".pcap", ".cap")) and not n.startswith(".") and os.path.isfile(fp):
                            st = os.stat(fp)
                            files.append({"folder": folder, "name": n, "bytes": st.st_size, "modified": st.st_mtime})
                except OSError:
                    pass
            return self._send(200, {"ready": True, "mode": CFG["mode"], "files": files[:300]})
        fp = self.pcap_path(parts[0], parts[1] if len(parts) > 1 else "")
        if not fp:
            return self._send(404, {"error": "no such capture"})
        try:
            if len(parts) == 3 and parts[2].isdigit():
                pk = vela_pcap.packet(fp, int(parts[2]))
                return self._send(200 if pk else 404, pk or {"error": "no such packet"})
            off = max(0, int(args.get("offset", "0") or 0))
            return self._send(200, {"packets": vela_pcap.summary(fp, off, 500), "offset": off})
        except vela_pcap.PcapError as ex:
            return self._send(400, {"error": str(ex)})

    def lookup(self, args):
        from urllib.parse import unquote_plus
        db = CFG["lookup_db"] or os.path.join(CFG["data_dir"], "instruo", "lookup.sqlite3")
        if vela_lookup is None or not os.path.exists(db):
            return self._send(200, {"ready": False, "results": [],
                                    "how": "Build the lookup database (instruo/lookup/vela_lookup.py build) and copy it to %s" % db})
        lk = LOOKUP.get(db) or LOOKUP.setdefault(db, vela_lookup.Lookup(db))
        q = unquote_plus(args.get("q", ""))[:120]
        if not q:
            return self._send(200, {"ready": True, "meta": lk.meta(), "results": []})
        return self._send(200, {"ready": True, "results": lk.search(q)})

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
            checked = time.monotonic()
            while True:
                try:
                    msg = q.get(timeout=15)
                except queue.Empty:
                    msg = ": keep-alive\n\n"
                if time.monotonic() - checked > STREAM_RECHECK:   # signed out, removed, or sign-in turned on
                    checked = time.monotonic()
                    if self.who() is None:
                        return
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
        if self.user is None and target.suffix == ".html" and (target != root / "login.html" or self.must_move()):
            self.send_response(302)
            # The browser keeps #view through both, so sign-in returns to it.
            self.send_header("Location", "https://%s/" % self.https_host() if self.must_move() else "/login.html")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", "0")
            self.end_headers()
            return
        self._send(200, target.read_bytes(), TYPES.get(target.suffix, "application/octet-stream"))


def main():
    global CTFD, DETECTIONS, SCORES, HELPER
    store = Store(os.path.join(CFG["data_dir"], "vela.sqlite3"))
    DETECTIONS, SCORES = vela_detect.Detections(store), vela_score.Scores(store)
    if CFG["helper_url"] and CFG["mode"] != "ANIMUS":
        HELPER = vela_helper.Helper(store, CFG["helper_url"], publish)
        threading.Thread(target=HELPER.loop, daemon=True).start()
    Handler.store = store
    Handler.accounts = vela_accounts.Accounts(CFG["data_dir"])
    ASSETS.update(store.load_assets())
    threading.Thread(target=assets_loop, args=(store,), daemon=True).start()
    for fn, a in ((health_loop, ()) if CFG["role"] == "sensor" else (None, ()), (ticker_loop, ()), (prune_loop, (store,))):
        if fn:
            threading.Thread(target=fn, args=a, daemon=True).start()
    if CFG["forward_url"]:
        threading.Thread(target=forward_loop, daemon=True).start()
    srv = ThreadingHTTPServer((CFG["bind"], CFG["port"]), Handler)
    srv.daemon_threads = True
    if CFG["tls_dir"]:
        https = HttpsServer((CFG["bind"], CFG["https_port"]), Handler)
        threading.Thread(target=https.serve_forever, daemon=True).start()
        if CFG["ctfd_url"] and CFG["ctfd_token"]:
            CTFD = vela_ctfd.Gate.ctfd = vela_ctfd.CTFd(CFG["ctfd_url"], CFG["ctfd_token"], CFG["data_dir"])
            vela_ctfd.Gate.cookie, vela_ctfd.Gate.look_dir = COOKIE, Path(CFG["ui_dir"]) / "null"
            gate = HttpsServer((CFG["bind"], CFG["ctfd_port"]), vela_ctfd.Gate)
            threading.Thread(target=gate.serve_forever, daemon=True).start()
    print("vela-store %s role=%s mode=%s sensor=%s listen=%s:%d ui=%s forward=%s" % (
        SCHEMA_VERSION, CFG["role"], CFG["mode"], CFG["sensor"], CFG["bind"], CFG["port"], CFG["ui_dir"], CFG["forward_url"] or "-"), flush=True)
    srv.serve_forever()


if __name__ == "__main__":
    main()
