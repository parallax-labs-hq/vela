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

Mode "sandbox" (Phase 4 prototype): replay sends no traffic. The RED attacker
container plays the scenario as live traffic inside the sealed sandbox network;
replay only follows its progress file and posts the story.

It also posts the scenario's current step to vela-store so Revelo's story bar
and Scenario steps panel follow along.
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
SENSOR = os.environ.get("VELA_SENSOR") or os.environ.get("VELA_STATION") or "sen-N1"   # VELA_STATION: name before 2026-12-16
TX_IFACE = os.environ.get("VELA_REPLAY_TX_IFACE", "vela-test0-tx")
STEP_SECS = float(os.environ.get("VELA_STEP_SECONDS", "40"))
PAUSE_SECS = float(os.environ.get("VELA_LOOP_PAUSE_SECONDS", "20"))
SANDBOX_PROGRESS = os.environ.get("VELA_SANDBOX_PROGRESS", "/var/lib/vela/sandbox/progress.json")
INBOX_KEEP_SECS = 600   # Suricata reads a new file within seconds; keep 10 minutes to be safe

STORY = [
    ("Quiet", "Normal background traffic in {ST}'s sandbox. A few LOW alerts are expected.",
     "Learn what normal looks like: a steady event rate and only LOW alerts.", gen.step_quiet),
    ("Recon", "The RED attacker in {ST}'s sandbox pings hosts and scans the web server's ports.",
     "Look for one address touching many ports in a few seconds (ATT&CK T1046).", gen.step_recon),
    ("Password guessing", "The attacker on {ST} is opening SSH connections over and over.",
     "Look for many connections to port 22 from one address (ATT&CK T1110).", gen.step_ssh),
    ("Web attack", "The attacker on {ST} is sending SQL injection to leftcoastboardshop.example.",
     "Look for strange characters like ' OR 1=1 in web requests (ATT&CK T1190).", gen.step_web),
    ("Objective reached", "RED exported data on {ST}. Did BLUE catch the earlier steps?",
     "If BLUE spotted steps 2 to 4, this could have been stopped earlier.", gen.step_objective),
]


SCENARIO_DIR = os.environ.get("VELA_SCENARIO_DIR", os.path.join(os.path.dirname(os.path.abspath(__file__)), "scenarios"))
SCENARIO_ID = os.environ.get("VELA_SCENARIO", "001-left-coast-port-scan")


def load_scenario(scenario_id=None, folder=None):
    """Read scenarios/<id>.yaml. Returns (id, steps) where each step is
    (label, text, hint, generator function, expect dict). Falls back to the
    built-in copy of scenario 001 if the file or PyYAML is missing."""
    scenario_id = scenario_id or SCENARIO_ID
    path = os.path.join(folder or SCENARIO_DIR, scenario_id + ".yaml")
    try:
        import yaml
        with open(path) as f:
            doc = yaml.safe_load(f)
    except (ImportError, OSError) as e:
        print("vela-replay: using built-in scenario 001 (%s)" % e, flush=True)
        return "001-left-coast-port-scan", [s + ({},) for s in STORY]
    if not isinstance(doc, dict) or not isinstance(doc.get("steps"), list) or not doc["steps"]:
        raise ValueError("%s: needs a list of steps" % path)
    steps = []
    for i, st in enumerate(doc["steps"]):
        gen_name = st.get("generator", "")
        fn = getattr(gen, gen_name, None)
        if not gen_name or not callable(fn) or not (gen_name.startswith("step_") or gen_name == "background"):
            raise ValueError("%s step %d: unknown generator %r" % (path, i + 1, gen_name))
        if gen_name == "background":
            fn = gen.step_quiet
        steps.append((st["label"], st.get("text", ""), st.get("hint", ""), fn, st.get("expect") or {}))
    return doc.get("id", scenario_id), steps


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


RUN = {"id": None, "steps": None, "run": None}


def post_story(i, started=None):
    steps, sid = RUN["steps"], RUN["id"]
    label, text, hint, _, expect = steps[i]
    if i == 0:
        RUN["run"] = "%s-%d" % (SENSOR, int(time.time()))
    ev = {"event": {"kind": "event", "dataset": "vela.scenario"},
          "vela": {"schema_version": "0.1.0", "mode": "TEST", "sensor": SENSOR, "source": "scenario",
                   "scenario_id": sid,
                   "story": {"step": i + 1, "steps": len(steps), "label": label, "text": text.replace("{ST}", SENSOR.upper()),
                         "hint": hint, "sensor": SENSOR if i else None, "scenario_id": sid, "run": RUN["run"],
                         "expect": expect, "started": started or time.time(),
                         "all": [{"label": s[0], "hint": s[2], "expect": s[4]} for s in steps]}}}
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


def read_progress(path=None):
    """The attacker's progress file: {"step": n, "label": ..., "started": t}. None if missing or half-written."""
    try:
        with open(path or SANDBOX_PROGRESS) as f:
            p = json.load(f)
        return p if isinstance(p.get("step"), int) and p["step"] >= 1 else None
    except (OSError, ValueError, AttributeError):
        return None


def follow_sandbox(poll=2.0):
    """Sandbox mode: post the story whenever the attacker starts a new step."""
    last = None
    while True:
        p = read_progress()
        if p and (p["step"], p.get("started")) != last and p["step"] <= len(RUN["steps"]):
            last = (p["step"], p.get("started"))
            if p["step"] > 1 and RUN["run"] is None:
                continue   # joined mid-run: wait for step 1 so every run is complete
            post_story(p["step"] - 1, p.get("started"))   # the attacker's clock, not the poll time
        time.sleep(poll)


def main():
    check_safe()
    print("vela-replay: TEST mode, source=%s, sensor=%s" % (SOURCE, SENSOR), flush=True)
    threading.Thread(target=bench_load, daemon=True).start()
    RUN["id"], RUN["steps"] = load_scenario()
    print("vela-replay: scenario %s, %d steps" % (RUN["id"], len(RUN["steps"])), flush=True)
    if SOURCE == "sandbox":
        print("vela-replay: sandbox mode, following the attacker's progress (no replayed traffic)", flush=True)
        return follow_sandbox()
    while True:
        for i, (label, _, _, fn, _) in enumerate(RUN["steps"]):
            post_story(i)
            start = time.time()
            while time.time() - start < STEP_SECS:
                clock = gen.Clock(time.time())
                quiet = fn is gen.step_quiet
                emit(i, gen.background(clock, 8) if quiet else fn(clock))
                time.sleep(8 if quiet else STEP_SECS)
        time.sleep(PAUSE_SECS)


if __name__ == "__main__":
    main()
