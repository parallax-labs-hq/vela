#!/usr/bin/env python3
"""
vela-honeypot: sends every touch on the honeypot (sen-H1) to Vela as an alert.

OpenCanary runs the fake services and writes one JSON line per touch to its
log. This program follows that log, turns each line into a Vela event (ECS +
vela.*, the shape vela-store's POST /api/ingest takes) and sends it to the
Vela server. Nothing on a honeypot has a real job, so every touch is an alert.
Python standard library only.

Settings (environment, from /etc/vela/honeypot.env):
  VELA_SENSOR       this device's name (sen-H1, px-sen-H1)
  VELA_STORE_URL    the Vela server's ingest address, for example
                    http://10.44.0.10:8040/api/ingest
  VELA_HONEYPOT_LOG OpenCanary's log (default /var/log/vela-honeypot/opencanary.json)
  VELA_SELF_TEST    "yes": read the log once from the start, print the
                    events and stop (no network); used by vela-check

Pi 5 cost: a few MB of RAM, idle between touches.
Guide: docs/setup/provision-sen-h1.md
"""
import json
import os
import sys
import time
import urllib.request

SCHEMA_VERSION = "0.1.0"
SENSOR = os.environ.get("VELA_SENSOR", "sen-H1").strip() or "sen-H1"
URL = os.environ.get("VELA_STORE_URL", "http://10.44.0.10:8040/api/ingest").strip()
LOG = os.environ.get("VELA_HONEYPOT_LOG", "/var/log/vela-honeypot/opencanary.json").strip()
MAX_QUEUE = 5000            # events held while the server is away; the oldest go first

# OpenCanary log types: (name, what happened, Vela severity 1 LOW .. 4 CRIT, ATT&CK technique)
TYPES = {
    2000: ("ftp.login", "FTP sign-in attempt on the honeypot", 3, ("T1110", "Brute Force")),
    2001: ("ftp.connect", "FTP connection to the honeypot", 2, ("T1046", "Network Service Discovery")),
    3000: ("http.get", "Web page opened on the honeypot", 2, ("T1046", "Network Service Discovery")),
    3001: ("http.login", "Web sign-in attempt on the honeypot", 3, ("T1110", "Brute Force")),
    3002: ("http.method", "Unusual web request to the honeypot", 2, ("T1190", "Exploit Public-Facing Application")),
    4000: ("ssh.connect", "SSH connection to the honeypot", 2, ("T1046", "Network Service Discovery")),
    4001: ("ssh.version", "SSH client spoke to the honeypot", 2, ("T1046", "Network Service Discovery")),
    4002: ("ssh.login", "SSH sign-in attempt on the honeypot", 3, ("T1110", "Brute Force")),
    5001: ("portscan.syn", "Port scan of the honeypot", 2, ("T1046", "Network Service Discovery")),
    6001: ("telnet.login", "Telnet sign-in attempt on the honeypot", 3, ("T1110", "Brute Force")),
    6002: ("telnet.connect", "Telnet connection to the honeypot", 2, ("T1046", "Network Service Discovery")),
    8001: ("mysql.login", "Database sign-in attempt on the honeypot", 3, ("T1110", "Brute Force")),
}
SKIP = {1000, 1001, 1002, 1004, 1005}   # OpenCanary's own start-up and status lines


def now_iso():
    return time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime()) + "Z"


def to_event(line):
    """One OpenCanary JSON line -> one Vela event, or None for its own status lines."""
    try:
        d = json.loads(line)
    except ValueError:
        return None
    if not isinstance(d, dict):
        return None
    t = d.get("logtype")
    if t in SKIP:
        return None
    name, what, sev, tech = TYPES.get(t, ("touch", "Something touched the honeypot", 2, None))
    data = d.get("logdata") if isinstance(d.get("logdata"), dict) else {}
    e = {
        "@timestamp": (d.get("utc_time", "").replace(" ", "T")[:19] + "Z") if d.get("utc_time") else now_iso(),
        "event": {"kind": "alert", "dataset": "honeypot." + name, "module": "honeypot",
                  "category": ["intrusion_detection"], "severity": sev, "action": name},
        "rule": {"id": "vela-honeypot-%s" % t, "name": "VELA HONEYPOT: " + what, "category": "Honeypot touch"},
        "message": what,
        "source": {"ip": d.get("src_host", "")},
        "destination": {"ip": d.get("dst_host", "")},
        "network": {"transport": "udp" if t in (10001, 11001, 13001, 15001) else "tcp"},
        "observer": {"hostname": SENSOR, "type": "honeypot"},
        "vela": {"schema_version": SCHEMA_VERSION, "sensor": SENSOR, "source": "vela-honeypot"},
    }
    if isinstance(d.get("src_port"), int) and d["src_port"] >= 0:
        e["source"]["port"] = d["src_port"]
    if isinstance(d.get("dst_port"), int) and d["dst_port"] >= 0:
        e["destination"]["port"] = d["dst_port"]
    # What the visitor typed or asked for. Passwords are kept: they are made up
    # by the red cell for the lab, and seeing them is the point of the lesson.
    user = data.get("USERNAME") or data.get("USER")
    if user:
        e["user"] = {"name": str(user)[:128]}
    if data.get("PASSWORD") is not None:
        e["vela"]["honeypot"] = {"password": str(data["PASSWORD"])[:128]}
    if data.get("PATH"):
        e["url"] = {"path": str(data["PATH"])[:512]}
    if data.get("USERAGENT"):
        e["user_agent"] = {"original": str(data["USERAGENT"])[:512]}
    if data.get("REMOTEVERSION"):
        e.setdefault("vela", {}).setdefault("honeypot", {})["client"] = str(data["REMOTEVERSION"])[:128]
    if tech:
        e["threat"] = {"framework": "MITRE ATT&CK", "technique": {"id": tech[0], "name": tech[1]}}
    return e


def send(events):
    body = "\n".join(json.dumps(e, separators=(",", ":")) for e in events).encode()
    req = urllib.request.Request(URL, data=body, headers={"Content-Type": "application/x-ndjson"})
    with urllib.request.urlopen(req, timeout=5) as r:
        return r.status == 200


def follow(path):
    """Yield new lines of path, from its end; reopens it when it is rotated or replaced."""
    f, ino = None, None
    while True:
        if f is None:
            try:
                f = open(path, "r", encoding="utf-8", errors="replace")
                ino = os.fstat(f.fileno()).st_ino
                f.seek(0, os.SEEK_END)
            except OSError:
                time.sleep(2)
                continue
        line = f.readline()
        if line:
            yield line
            continue
        try:
            st = os.stat(path)
            if st.st_ino != ino or st.st_size < f.tell():
                f.close(); f = None   # rotated or truncated: start again at the new file's start
                f = open(path, "r", encoding="utf-8", errors="replace"); ino = os.fstat(f.fileno()).st_ino
                continue
        except OSError:
            pass
        yield None


def main():
    if os.environ.get("VELA_SELF_TEST") == "yes":
        n = 0
        with open(LOG, encoding="utf-8", errors="replace") as f:
            for line in f:
                e = to_event(line)
                if e:
                    print(json.dumps(e)); n += 1
        print("%d event(s)" % n, file=sys.stderr)
        return 0
    print("vela-honeypot: %s -> %s (log %s)" % (SENSOR, URL, LOG), flush=True)
    queue, last_try, last_beat, warned = [], 0.0, 0.0, False
    for line in follow(LOG):
        if line:
            e = to_event(line)
            if e:
                queue.append(e)
        now = time.time()
        if now - last_beat > 30:   # heartbeat: the server shows sen-H1 as reporting
            queue.append({"event": {"kind": "metric", "dataset": "vela.health"},
                          "vela": {"schema_version": SCHEMA_VERSION, "sensor": SENSOR, "source": "vela-honeypot",
                                   "health": {"honeypot": "up", "updated": now_iso()}}})
            last_beat = now
        if len(queue) > MAX_QUEUE:
            del queue[: len(queue) - MAX_QUEUE]
        if queue and (line is None or len(queue) >= 50) and now - last_try >= 1:
            last_try = now
            try:
                if send(queue[:500]):
                    if warned:
                        print("vela-honeypot: server reached again", flush=True); warned = False
                    del queue[:500]
            except Exception as ex:   # server away: keep the events and try again
                if not warned:
                    print("vela-honeypot: cannot reach %s (%s); holding events" % (URL, ex), flush=True)
                    warned = True
        if line is None:
            time.sleep(0.5)


if __name__ == "__main__":
    sys.exit(main())
