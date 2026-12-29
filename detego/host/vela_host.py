#!/usr/bin/env python3
"""
vela-host: Detego's host sensor for ANIMUS mode (SPEC section 3, ADR 0005).
Python standard library only; runs natively on Windows, macOS and Linux.

ANIMUS watches ONE computer, never a network. This program asks osquery a
fixed set of questions about the machine it runs on (startup items,
services, scheduled tasks, user accounts, listening ports, and any files
the owner put on the watch list), every VELA_HOST_INTERVAL seconds. The first answer to each question is the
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
  VELA_WATCH_FILE                          the watch list, one file or folder a line
                                           (default /etc/vela/watch.txt, written by
                                           sudo vela-watch; none on Windows)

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

# Files and folders on the watch list (sudo vela-watch add ...). osquery reports a
# file's times and size without opening it, so asking never looks like a read.
# It cannot say WHO read or changed a file: that is a job for auditd.
WATCH_COLUMNS = "path, directory, type, size, mtime, atime, ctime, inode, uid, mode"
WATCH_RULES = {   # what happened -> (rule id, name, severity), ATT&CK technique, words
    "read": (("1200006", "VELA ANIMUS watched file was read", 3), ("T1005", "Data from Local System"), "Watched file read"),
    "changed": (("1200007", "VELA ANIMUS watched file changed", 3), ("T1565", "Data Manipulation"), "Watched file changed"),
    "removed": (("1200008", "VELA ANIMUS watched file is gone", 4), ("T1070", "Indicator Removal"), "Watched file gone"),
    "added": (("1200009", "VELA ANIMUS new file in a watched folder", 2), None, "New file in a watched folder"),
}
WATCH_MAX = 50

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


def watch_list(path):
    """The files and folders to watch: absolute paths, one a line, # for comments."""
    try:
        lines = Path(path).read_text(encoding="utf-8", errors="replace").splitlines()
    except OSError:
        return []
    out = [ln.strip() for ln in lines if ln.strip() and not ln.strip().startswith("#")]
    return list(dict.fromkeys(p.rstrip("/") or "/" for p in out if os.path.isabs(p)))[:WATCH_MAX]


def watch_sql(paths):
    quoted = ", ".join("'%s'" % p.replace("'", "''") for p in paths)
    return "SELECT %s FROM file WHERE path IN (%s) UNION SELECT %s FROM file WHERE directory IN (%s)" % (WATCH_COLUMNS, quoted, WATCH_COLUMNS, quoted)


def watch_change(old, new):
    """What happened to one watched file between two rounds: changed, read or nothing."""
    if any(old.get(k) != new.get(k) for k in ("mtime", "size", "inode", "uid", "mode")):
        return "changed"
    # A folder's own access time moves whenever someone lists it, so only files count as read.
    # Setting the time back (vela-watch arm) is not a read: a read only moves it forward.
    if new.get("type") != "directory" and int(new.get("atime") or 0) > int(old.get("atime") or 0):
        return "read"
    return None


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


def watch_record(row, action, sensor):
    """An alert about one watched file."""
    (rid, name, sev), technique, words = WATCH_RULES[action]
    e = base_event(sensor, "osquery.watched_files", "alert")
    e["event"].update(action=action, type=[{"read": "access", "changed": "change", "removed": "deletion", "added": "creation"}[action]], severity=sev)
    e["osquery"] = {"question": "watched_files", "row": row}
    e["file"] = {"path": row["path"]}
    at = {"read": row.get("atime"), "changed": row.get("ctime"), "added": row.get("ctime")}.get(action)
    if at and str(at).isdigit():
        e["file"]["accessed" if action == "read" else "ctime"] = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(int(at)))
    e["message"] = "%s: %s" % (words, row["path"]) + (" at %s UTC" % time.strftime("%H:%M:%S", time.gmtime(int(at))) if at and str(at).isdigit() else "")
    e["rule"] = {"id": rid, "name": name, "category": "Watched file"}
    if technique:
        e["threat"] = {"framework": "MITRE ATT&CK", "technique": {"id": technique[0], "name": technique[1]}}
    return e


class Collector:
    """Keeps the baseline and turns each round of answers into records."""

    def __init__(self, data_dir, sensor, ask, plat=None, watch=None):
        self.watch = watch or (lambda: [])          # function() -> paths; read again every round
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
        records += self.watched()
        self.save()
        return records

    def watched(self):
        """The watch list: a path new on the list only sets its baseline; after that, every read or change is an alert."""
        paths = list(self.watch())
        if not paths:
            self.baseline.pop("watched_files", None)
            return []
        try:
            rows = {r["path"].rstrip("/") or "/": r for r in self.ask(watch_sql(paths))}
        except Exception as err:
            e = base_event(self.sensor, "vela.host_error", "event")
            e["message"] = "osquery question watched_files failed: %s" % err
            return [e]
        before = self.baseline.get("watched_files") or {"paths": [], "rows": {}}
        old, known, records = before["rows"], set(before["paths"]), []
        listed = lambda p: p if p in paths else os.path.dirname(p)      # the line on the list that covers this file
        new = [p for p in paths if p not in known]
        if new:
            e = base_event(self.sensor, "vela.host_baseline", "event")
            e["message"] = "Now watching: " + ", ".join(p + ("" if p in rows else " (not there yet)") for p in new)
            e["vela"]["baseline"] = {"question": "watched_files", "rows": sum(listed(p) in new for p in rows)}
            records.append(e)
        for p in sorted(set(rows) | set(old)):
            if listed(p) not in known or listed(p) not in paths:        # just added to the list, or just taken off it
                continue
            a, b = old.get(p), rows.get(p)
            if a and b and b.get("type") == "directory" and p in paths:
                continue                                                # a watched folder: its files say what happened
            action = "removed" if not b else "added" if not a else watch_change(a, b)
            if action:
                records.append(watch_record(b or a, action, self.sensor))
        self.baseline["watched_files"] = {"paths": paths, "rows": rows}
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
    watch_file = env("VELA_WATCH_FILE", "" if platform_key() == "windows" else "/etc/vela/watch.txt")
    col = Collector(data_dir, sensor, lambda sql: run_osquery(sql, osqueryi), watch=lambda: watch_list(watch_file) if watch_file else [])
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
