#!/usr/bin/env python3
"""
vela-replay: TEST-mode traffic for Detego. Never touches a real network.

Mode "files" (default): every step, build a fresh synthetic pcap (current
timestamps) and drop it into the inbox folder Suricata watches
(--pcap-file-continuous). No network interface is used at all, so this is
safe on any network, including a school or district one.

Mode "veth": for benchmarks. Replays pcaps with tcpreplay into one end of a
local veth pair (vela-test0-tx -> vela-test0). The pair has no address and is
not bridged anywhere. The script refuses any other interface.

It also posts the scenario's current step to vela-store so Revelo's story bar
and Scenario steps module follow along.
"""
import json
import os
import subprocess
import sys
import tempfile
import threading
import time
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_synthetic_pcap as gen  # noqa: E402
from scapy.all import wrpcap  # noqa: E402

MODE = os.environ.get("VELA_MODE", "TEST").upper()
SOURCE = os.environ.get("VELA_TEST_SOURCE", "files")
INBOX = os.environ.get("VELA_PCAP_INBOX", "/var/lib/vela/pcap-inbox")
STORE = os.environ.get("VELA_STORE_URL", "http://127.0.0.1:8040/api/ingest")
STATION = os.environ.get("VELA_STATION", "sen-N1")
TX_IFACE = os.environ.get("VELA_REPLAY_TX_IFACE", "vela-test0-tx")
STEP_SECS = float(os.environ.get("VELA_STEP_SECONDS", "40"))
PAUSE_SECS = float(os.environ.get("VELA_LOOP_PAUSE_SECONDS", "20"))
INBOX_KEEP_SECS = 600   # Suricata reads a new file within seconds; keep 10 minutes to be safe

STORY = [
    ("Quiet", "Normal background traffic in {ST}'s sandbox. A few LOW alerts are expected.",
     "Learn what normal looks like: a steady event rate and only LOW alerts.", gen.step_quiet),
    ("Recon", "The RED attacker in {ST}'s sandbox pings hosts and scans the web server's ports.",
     "Look for one address touching many ports in a few seconds (ATT&CK T1046).", gen.step_recon),
    ("Password guessing", "The attacker on {ST} is opening SSH connections over and over.",
     "Look for many connections to port 22 from one address (ATT&CK T1110).", gen.step_ssh),
    ("Web attack", "The attacker on {ST} is sending SQL injection to snapgram.example.",
     "Look for strange characters like ' OR 1=1 in web requests (ATT&CK T1190).", gen.step_web),
    ("Objective reached", "RED exported data on {ST}. Did BLUE catch the earlier steps?",
     "If BLUE spotted steps 2 to 4, this could have been stopped earlier.", gen.step_objective),
]


def refuse(msg):
    print("vela-replay: REFUSING: " + msg, flush=True)
    sys.exit(2)


def check_safe():
    if MODE != "TEST":
        refuse("VELA_MODE is %s. Replay only runs in TEST mode." % MODE)
    if SOURCE == "veth":
        if not TX_IFACE.startswith("vela-test"):
            refuse("replay interface must be a vela-test* veth, got %r" % TX_IFACE)
        kind = subprocess.run(["ip", "-d", "-j", "link", "show", TX_IFACE], capture_output=True, text=True)
        try:
            info = json.loads(kind.stdout)[0]
        except (ValueError, IndexError):
            refuse("interface %s not found. Run scripts/vela-test-link.sh up first." % TX_IFACE)
        if info.get("linkinfo", {}).get("info_kind") != "veth":
            refuse("%s is not a veth interface" % TX_IFACE)
        if info.get("master"):
            refuse("%s is attached to a bridge (%s); it must stand alone" % (TX_IFACE, info["master"]))
        addrs = subprocess.run(["ip", "-j", "addr", "show", TX_IFACE], capture_output=True, text=True)
        if json.loads(addrs.stdout or "[{}]")[0].get("addr_info"):
            refuse("%s has an IP address; the test link must have none" % TX_IFACE)


def post_story(i):
    label, text, hint, _ = STORY[i]
    ev = {"event": {"kind": "event", "dataset": "vela.scenario"},
          "vela": {"schema_version": "0.1.0", "mode": "TEST", "station": STATION, "source": "scenario",
                   "scenario_id": "001-snapgram-port-scan",
                   "story": {"step": i + 1, "steps": len(STORY), "label": label, "text": text.replace("{ST}", STATION.upper()),
                         "hint": hint, "station": STATION if i else None, "scenario_id": "001-snapgram-port-scan",
                         "all": [{"label": s[0], "hint": s[2]} for s in STORY]}}}
    try:
        req = urllib.request.Request(STORE, data=json.dumps(ev).encode(), headers={"Content-Type": "application/json"})
        urllib.request.urlopen(req, timeout=3).read()
    except OSError as e:
        print("vela-replay: store not reachable yet (%s)" % e, flush=True)


def emit(i, packets):
    if SOURCE == "veth":
        with tempfile.NamedTemporaryFile(suffix=".pcap", delete=False) as f:
            path = f.name
        wrpcap(path, packets)
        subprocess.run(["tcpreplay", "-q", "-i", TX_IFACE, "--mbps", os.environ.get("VELA_REPLAY_MBPS", "5"), path], check=False)
        os.unlink(path)
    else:
        os.makedirs(INBOX, exist_ok=True)
        tmp = os.path.join(INBOX, ".writing.pcap")
        wrpcap(tmp, packets)
        os.rename(tmp, os.path.join(INBOX, "step-%d-%d.pcap" % (i + 1, int(time.time()))))  # atomic: Suricata never sees half a file
        prune_inbox()


def prune_inbox(max_age=INBOX_KEEP_SECS):
    """Suricata runs as an unprivileged user and cannot delete the files this
    container writes, so replay removes its own pcaps once Suricata has had
    time to read them. Keeps the inbox from growing on a sensor left running."""
    cutoff = time.time() - max_age
    removed = 0
    for name in os.listdir(INBOX):
        if not (name.startswith("step-") and name.endswith(".pcap")):
            continue
        path = os.path.join(INBOX, name)
        try:
            if os.path.getmtime(path) < cutoff:
                os.unlink(path)
                removed += 1
        except OSError:
            pass
    return removed


def bench_load():
    """Benchmarks only: loop a large synthetic background pcap on the test link
    at VELA_BENCH_MBPS, on top of the scenario. Needs VELA_TEST_SOURCE=veth."""
    mb = int(os.environ.get("VELA_BENCH_LOAD_MB", "0") or 0)
    if not mb or SOURCE != "veth":
        return
    path = gen.write_bulk("/tmp/vela-bench-bulk.pcap", mb)
    rate = os.environ.get("VELA_BENCH_MBPS", "50")
    print("vela-replay: benchmark load %d MB looping at %s Mbps on %s" % (mb, rate, TX_IFACE), flush=True)
    while True:
        subprocess.run(["tcpreplay", "-q", "-i", TX_IFACE, "--mbps", rate, "--loop", "0", path], check=False)
        time.sleep(1)


def main():
    check_safe()
    print("vela-replay: TEST mode, source=%s, station=%s" % (SOURCE, STATION), flush=True)
    threading.Thread(target=bench_load, daemon=True).start()
    while True:
        for i, (label, _, _, fn) in enumerate(STORY):
            post_story(i)
            start = time.time()
            while time.time() - start < STEP_SECS:
                clock = gen.Clock(time.time())
                emit(i, fn(clock) if label != "Quiet" else gen.background(clock, 8))
                time.sleep(8 if label == "Quiet" else STEP_SECS)
        time.sleep(PAUSE_SECS)


if __name__ == "__main__":
    main()
