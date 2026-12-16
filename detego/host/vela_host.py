#!/usr/bin/env python3
"""
vela-host: Detego's host sensor for ANIMUS mode (SPEC section 3, ADR 0005).
Python standard library only; runs natively on Windows, macOS and Linux.

ANIMUS watches ONE computer, never a network. This program asks osquery a
fixed set of questions about the machine it runs on (startup items,
services, scheduled tasks, user accounts, listening ports), every
VELA_HOST_INTERVAL seconds. The first answer to each question is the
baseline. After that, every row that appears becomes an alert with an
ATT&CK technique, and every row that disappears becomes an event, so the
"This machine" view shows what changed and why an analyst cares.

  python3 vela_host.py            run forever, send records to vela-store
  python3 vela_host.py --once     ask every question once, print records, send nothing
  python3 vela_host.py --check    check settings and osquery, then exit

Settings (environment):
  VELA_MODE=ANIMUS                         required; refuses any other mode
  VELA_ANIMUS_ACK=owner-or-consent         required; set it only on a machine you
                                           own, or whose owner gave written consent
  VELA_SENSOR                             name shown in Vela (default: ep-01)
  VELA_STORE_URL                           default http://127.0.0.1:8040/api/ingest
  VELA_DATA_DIR                            baseline folder (default: ProgramData\\Vela
                                           on Windows, /var/lib/vela elsewhere)
  VELA_OSQUERYI                            path to osqueryi (found automatically)
  VELA_HOST_INTERVAL                       seconds between rounds (default 60)

What it never does: capture packets, open a network socket other than the
one to vela-store, or change anything on the machine. osquery is read-only.

Cost (estimate, to confirm on real machines): the collector is about 15 MB
of memory and idle between rounds; each round starts osqueryi once per
question for well under a second each. On a Pi 5 this is under 1% of one
core averaged over a minute, no extra storage beyond a small baseline file,
and no thermal change.
"""
import json
import os
import platform
import shutil
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

SCHEMA_VERSION = "0.1.0"
ACK = "owner-or-consent"

# ---------------------------------------------------------------- the questions
# Each question: osquery SQL per platform, the columns that identify one row
# (so a changed path counts as a new row), and what a NEW row means.
# Rule ids 1200001+ are Vela host rules (Suricata teaching rules use 1100001+);
# explanations live in detego/store/explain.json under the same ids.
QUESTIONS = [
    {
        "id": "startup_items",
        "sql": {"any": "SELECT name, path, source, type FROM startup_items"},
        "key": ("name", "path", "source"),
        "label": "startup item",
        "rule": ("1200001", "VELA ANIMUS new startup item", 3),
        "technique": ("T1547", "Boot or Logon Autostart Execution"),
    },
    {
        "id": "services",
        "sql": {
            "windows": "SELECT name, display_name, path, start_type, user_account FROM services",
            # Unit files, not loaded units: loaded units come and go with every sign-in
            # (user@1000.service) and timer run, which would be noise.
            "linux": "SELECT filename AS name, path FROM file "
                     "WHERE path LIKE '/etc/systemd/system/%.service' OR path LIKE '/usr/lib/systemd/system/%.service'",
            "darwin": "SELECT label AS name, program AS path, run_at_load AS start_type FROM launchd",
        },
        "key": ("name", "path"),
        "label": "service",
        "rule": ("1200002", "VELA ANIMUS new service", 3),
        "technique": ("T1543", "Create or Modify System Process"),
    },
    {
        "id": "scheduled_tasks",
        "sql": {
            "windows": "SELECT name, path, action, enabled FROM scheduled_tasks",
            "posix": "SELECT event AS name, path, command AS action FROM crontab",
        },
        "key": ("name", "path", "action"),
        "label": "scheduled task",
        "rule": ("1200003", "VELA ANIMUS new scheduled task", 3),
        "technique": ("T1053", "Scheduled Task/Job"),
    },
    {
        "id": "users",
        "sql": {"any": "SELECT username, uid, description, directory FROM users"},
        "key": ("username", "uid"),
        "label": "user account",
        "rule": ("1200004", "VELA ANIMUS new local account", 4),
        "technique": ("T1136", "Create Account"),
    },
    {
        "id": "listening_ports",
        "sql": {"any": "SELECT DISTINCT p.name AS process, l.port, "
                       "CASE l.protocol WHEN 6 THEN 'tcp' WHEN 17 THEN 'udp' ELSE l.protocol END AS protocol, l.address "
                       "FROM listening_ports l JOIN processes p USING (pid) WHERE l.port != 0 "
                       # Short-lived UDP sockets (DNS lookups, mDNS, DHCP clients) take a random
                       # port from the ephemeral range on every start: watching them is only noise.
                       "AND NOT (l.protocol = 17 AND l.port >= 32768)"},
        "key": ("process", "port", "protocol", "address"),
        "label": "listening port",
        "rule": ("1200005", "VELA ANIMUS new listening port", 2),
        "technique": None,
    },
]

FACTS_SQL = {
    "os": "SELECT name, version, platform FROM os_version",
    "system": "SELECT hostname, cpu_brand, physical_memory FROM system_info",
    "uptime": "SELECT total_seconds FROM uptime",
    "processes": "SELECT COUNT(*) AS count FROM processes",
}


class Refuse(Exception):
    pass


def env(name, default=""):
    return os.environ.get(name, default).strip()


def platform_key():
    s = sys.platform
    return "windows" if s.startswith("win") else "darwin" if s == "darwin" else "linux"


def sql_for(q, plat):
    sql = q["sql"]
    if plat in sql:
        return sql[plat]
    if plat != "windows" and "posix" in sql:
        return sql["posix"]
    return sql.get("any")


def default_data_dir():
    if platform_key() == "windows":
        return str(Path(os.environ.get("ProgramData", r"C:\ProgramData")) / "Vela")
    return "/var/lib/vela"


def find_osqueryi():
    p = env("VELA_OSQUERYI")
    if p:
        return p
    found = shutil.which("osqueryi")
    if found:
        return found
    for c in (r"C:\Program Files\osquery\osqueryi.exe", "/usr/local/bin/osqueryi", "/usr/bin/osqueryi"):
        if os.path.exists(c):
            return c
    return None


def check_settings(e):
    """Hard rules for ANIMUS, enforced before anything runs."""
    mode = e.get("VELA_MODE", "").strip().upper()
    if mode != "ANIMUS":
        raise Refuse("the host sensor runs only in ANIMUS mode (VELA_MODE=ANIMUS); got %r" % (mode or "unset"))
    if e.get("VELA_ANIMUS_ACK", "").strip() != ACK:
        raise Refuse("ANIMUS needs VELA_ANIMUS_ACK=%s. Set it only on a machine you own or are authorized "
                     "to monitor; a participant's own machine needs their written consent (docs/classroom-use.md)." % ACK)


# ---------------------------------------------------------------- osquery
def run_osquery(sql, osqueryi, timeout=30):
    """One question, one short-lived osqueryi. Returns a list of row dicts."""
    out = subprocess.run([osqueryi, "--json", sql], capture_output=True, text=True, timeout=timeout)
    if out.returncode != 0:
        raise RuntimeError((out.stderr or out.stdout).strip()[:300])
    return json.loads(out.stdout or "[]")


def row_key(q, row):
    return "|".join(str(row.get(k, "")) for k in q["key"])


# ---------------------------------------------------------------- records
def now_iso():
    return time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime()) + "Z"


def base_event(sensor, dataset, kind):
    return {"@timestamp": now_iso(),
            "event": {"kind": kind, "dataset": dataset, "module": "osquery", "category": ["host"]},
            "host": {"name": sensor},
            "observer": {"hostname": sensor, "type": "host"},
            "vela": {"schema_version": SCHEMA_VERSION, "mode": "ANIMUS", "sensor": sensor, "source": "vela-host"}}


def change_record(q, row, action, sensor):
    """A new row is an alert; a removed row is an event. ECS-shaped (event.action, host.*)."""
    e = base_event(sensor, "osquery." + q["id"], "alert" if action == "added" else "event")
    e["event"]["action"] = action
    e["event"]["type"] = ["creation"] if action == "added" else ["deletion"]
    e["osquery"] = {"question": q["id"], "row": row}
    e["message"] = "%s %s: %s" % ("New" if action == "added" else "Removed", q["label"],
                                  " ".join(str(row.get(k, "")) for k in q["key"] if row.get(k, "") != "").strip())
    if action == "added":
        rid, name, sev = q["rule"]
        e["event"]["severity"] = sev
        e["rule"] = {"id": rid, "name": name, "category": "Host change"}
        if q["technique"]:
            e["threat"] = {"framework": "MITRE ATT&CK",
                           "technique": {"id": q["technique"][0], "name": q["technique"][1]}}
    return e


class Collector:
    """Keeps the baseline and turns each round of answers into records."""

    def __init__(self, data_dir, sensor, ask, plat=None):
        self.path = Path(data_dir) / "host" / "baseline.json"
        self.sensor = sensor
        self.ask = ask                    # function(sql) -> rows; injected so tests never call osquery
        self.plat = plat or platform_key()
        try:
            self.baseline = json.loads(self.path.read_text())
        except (OSError, ValueError):
            self.baseline = {}

    def save(self):
        self.path.parent.mkdir(parents=True, exist_ok=True)
        tmp = self.path.with_suffix(".tmp")
        tmp.write_text(json.dumps(self.baseline, sort_keys=True))
        os.replace(tmp, self.path)

    def round(self):
        records = []
        for q in QUESTIONS:
            sql = sql_for(q, self.plat)
            if not sql:
                continue
            try:
                rows = self.ask(sql)
            except Exception as err:      # one failed question never stops the others
                e = base_event(self.sensor, "vela.host_error", "event")
                e["message"] = "osquery question %s failed: %s" % (q["id"], err)
                records.append(e)
                continue
            now = {row_key(q, r): r for r in rows}
            before = self.baseline.get(q["id"])
            if before is None:            # first answer: this is the baseline, no alerts
                e = base_event(self.sensor, "vela.host_baseline", "event")
                e["message"] = "Baseline taken: %d %s rows" % (len(now), q["label"])
                e["vela"]["baseline"] = {"question": q["id"], "rows": len(now)}
                records.append(e)
            else:
                for k in sorted(set(now) - set(before)):
                    records.append(change_record(q, now[k], "added", self.sensor))
                for k in sorted(set(before) - set(now)):
                    records.append(change_record(q, before[k], "removed", self.sensor))
            self.baseline[q["id"]] = now
        self.save()
        return records

    def facts(self):
        """The machine at a glance, for the "This machine" view (kind metric, not stored as alerts)."""
        f = {}
        for name, sql in FACTS_SQL.items():
            try:
                rows = self.ask(sql)
                f[name] = rows[0] if rows else {}
            except Exception:
                f[name] = {}
        e = base_event(self.sensor, "vela.host_facts", "metric")
        try:
            du = shutil.disk_usage(os.path.abspath(os.sep))
            f["disk"] = {"total_gb": round(du.total / 1e9, 1), "free_gb": round(du.free / 1e9, 1)}
        except OSError:
            pass
        f["platform"] = platform.platform(terse=True)
        e["vela"]["host"] = f
        return e


def send(records, url):
    if not records:
        return
    body = "\n".join(json.dumps(r) for r in records).encode()
    req = urllib.request.Request(url, data=body, method="POST", headers={"Content-Type": "application/x-ndjson"})
    with urllib.request.urlopen(req, timeout=10) as r:
        r.read()


def check_requested(url, since):
    """True if someone pressed "Check now" in the dashboard after `since` (vela-store /api/host/check)."""
    try:
        with urllib.request.urlopen(url.replace("/api/ingest", "/api/host/check"), timeout=3) as r:
            return float(json.load(r).get("requested") or 0) > since
    except Exception:
        return False


def main(argv):
    try:
        check_settings(os.environ)
    except Refuse as err:
        print("vela-host: REFUSING: %s" % err, file=sys.stderr)
        return 2
    osqueryi = find_osqueryi()
    if not osqueryi:
        print("vela-host: osqueryi not found. Install osquery from https://osquery.io/downloads "
              "or set VELA_OSQUERYI to its path.", file=sys.stderr)
        return 2
    sensor = env("VELA_SENSOR", "") or env("VELA_STATION", "ep-01")   # VELA_STATION: name before 2026-12-16
    url = env("VELA_STORE_URL", "http://127.0.0.1:8040/api/ingest")
    data_dir = env("VELA_DATA_DIR", default_data_dir())
    interval = max(15, int(env("VELA_HOST_INTERVAL", "60") or 60))
    col = Collector(data_dir, sensor, lambda sql: run_osquery(sql, osqueryi))
    if "--check" in argv:
        rows = run_osquery("SELECT version FROM osquery_info", osqueryi)
        print("vela-host: ok. osquery %s at %s, sensor %s, data %s, store %s" % (
            rows[0].get("version", "?") if rows else "?", osqueryi, sensor, data_dir, url))
        return 0
    if "--once" in argv:
        for r in [col.facts()] + col.round():
            print(json.dumps(r))
        return 0
    print("vela-host %s mode=ANIMUS sensor=%s every %ds, osquery=%s, store=%s" % (
        SCHEMA_VERSION, sensor, interval, osqueryi, url), flush=True)
    while True:
        started = time.time()
        try:
            send([col.facts()] + col.round(), url)
        except Exception as err:
            print("vela-host: round failed: %s" % err, file=sys.stderr, flush=True)
        # Wait for the next round, but answer "Check now" within about 5 seconds.
        while time.time() - started < interval:
            time.sleep(5)
            if check_requested(url, started):
                break


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
