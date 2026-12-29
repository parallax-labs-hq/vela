#!/usr/bin/env python3
"""
vela-arpwatch: a tiny ARP-poisoning detector that runs next to Suricata on a
sensor and raises one Vela alert when a single hardware (MAC) address starts
claiming two or more IP addresses on the local segment - the signature of ARP
cache poisoning (an attacker steps into the path by answering ARP for someone
else's address).

Why a small tool and not a Suricata rule: "one MAC claims two addresses" is a
correlation across packets (the same sender MAC asserting different sender IPs),
which a single stateless signature cannot express. This keeps the teaching rule
honest - the alert says exactly what was seen.

Standard library only, like vela_guard.py, so it runs on any sensor image.
It only ever reads ARP frames; it never sends anything and never changes a host.

Hard rule 1: this watches a real segment, so it runs in LIVE only, on the lab
capture interface. In TEST (synthetic replay) there is no real ARP to watch.

  sudo VELA_MODE=LIVE VELA_CAPTURE_IFACE=eth1 python3 vela_arpwatch.py

Environment:
  VELA_MODE            must be LIVE (anything else: refuse and exit 2)
  VELA_CAPTURE_IFACE   the lab interface to watch (required)
  VELA_STORE_URL       where to POST the alert (default http://10.44.0.10:8040/api/ingest)
  VELA_SENSOR          sensor name for the alert (default sen-N1)
  VELA_ARP_ALLOW       comma-separated MACs allowed to hold several IPs
                       (e.g. a router), never alerted on. Default empty.
  VELA_ARP_WINDOW      seconds a MAC's claims are remembered (default 120)
  VELA_ARP_RELALERT    seconds before the same MAC can alert again (default 300)
"""
import json
import os
import socket
import struct
import sys
import time
import urllib.request

MODE = os.environ.get("VELA_MODE", "").upper()
IFACE = os.environ.get("VELA_CAPTURE_IFACE", "")
STORE = os.environ.get("VELA_STORE_URL", "http://10.44.0.10:8040/api/ingest")
SENSOR = os.environ.get("VELA_SENSOR", "sen-N1")
ALLOW = {m.strip().lower() for m in os.environ.get("VELA_ARP_ALLOW", "").split(",") if m.strip()}
WINDOW = float(os.environ.get("VELA_ARP_WINDOW", "120"))
REALERT = float(os.environ.get("VELA_ARP_RELALERT", "300"))
ETH_P_ARP = 0x0806

RULE_ID = 1100010
RULE_NAME = "VELA ARP: one MAC claims two addresses"


def refuse(msg):
    print("vela-arpwatch: REFUSING: " + msg, flush=True)
    sys.exit(2)


def mac_str(b):
    return ":".join("%02x" % x for x in b)


def ip_str(b):
    return ".".join(str(x) for x in b)


def post_alert(mac, ips):
    """One alert, shaped like a Suricata local-rule alert so it lands in the
    Alert queue next to the other VELA rules."""
    ev = {
        "@timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "event": {"kind": "alert", "dataset": "suricata.alert", "severity": 3},
        "rule": {"name": RULE_NAME, "id": RULE_ID, "category": "attempted-admin"},
        "source": {"mac": mac},
        "vela": {"schema_version": "0.1.0", "mode": "LIVE", "sensor": SENSOR,
                 "source": "vela-arpwatch",
                 "arp": {"mac": mac, "claimed_ips": sorted(ips)},
                 "mitre": {"technique_id": "T1557.002",
                           "technique_name": "ARP Cache Poisoning"}},
        "message": "%s now answers for %s" % (mac, ", ".join(sorted(ips))),
    }
    try:
        req = urllib.request.Request(STORE, data=json.dumps([ev]).encode(),
                                     headers={"Content-Type": "application/json"})
        urllib.request.urlopen(req, timeout=3).read()
        print("vela-arpwatch: ALERT %s claims %s" % (mac, sorted(ips)), flush=True)
    except OSError as e:
        print("vela-arpwatch: store not reachable (%s)" % e, flush=True)


def run(sock):
    seen = {}        # mac -> {ip: last_seen}
    last_alert = {}  # mac -> time of last alert
    while True:
        frame = sock.recv(65535)
        if len(frame) < 42:            # 14 Ethernet + 28 ARP (IPv4)
            continue
        oper = struct.unpack("!H", frame[20:22])[0]   # 1 request, 2 reply
        sha = mac_str(frame[22:28])
        spa = ip_str(frame[28:32])
        if sha in ALLOW or spa == "0.0.0.0":           # 0.0.0.0 = ARP probe, not a claim
            continue
        now = time.time()
        claims = seen.setdefault(sha, {})
        claims[spa] = now
        for ip, t in list(claims.items()):            # forget old claims
            if now - t > WINDOW:
                del claims[ip]
        if len(claims) >= 2 and now - last_alert.get(sha, 0) > REALERT:
            last_alert[sha] = now
            post_alert(sha, set(claims))
        _ = oper   # opcode kept for clarity; replies and requests both count


def main():
    if MODE != "LIVE":
        refuse("VELA_MODE is %r. vela-arpwatch watches a real segment and runs in LIVE only." % MODE)
    if not IFACE:
        refuse("set VELA_CAPTURE_IFACE to the lab interface to watch.")
    try:
        sock = socket.socket(socket.AF_PACKET, socket.SOCK_RAW, socket.htons(ETH_P_ARP))
        sock.bind((IFACE, 0))
    except (OSError, AttributeError) as e:
        refuse("cannot open %s for ARP capture (%s). Run as root on Linux." % (IFACE, e))
    print("vela-arpwatch: LIVE, watching ARP on %s, alerting to %s" % (IFACE, STORE), flush=True)
    try:
        run(sock)
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
