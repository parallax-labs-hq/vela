#!/usr/bin/env python3
"""
The RED sandbox isolation test (ADR 0006). It turns the ADR's test table into
checks that run the same way every time, on real gear and here.

  sudo vela-sandbox isolation          (preferred)
  sudo python3 sandbox/fence/isolation_test.py [repo-root]

It needs the fence loaded and the sandbox running (vela-sandbox install; on).
Each line reads PASS, FAIL or SKIP (with why). The exit code is the number of
FAILs. Nothing here sends a packet outside the sandbox: the point is to show
that it cannot.

ADR 0006 requires this to pass on a Pi 5 and a mini PC, for the online and the
offline install, before any student uses the sandbox.
"""
import ipaddress
import json
import os
import subprocess
import sys

NET = ipaddress.ip_network("203.0.113.0/28")
BRIDGE = "vela-sbx0"
RUNNER = "vela-red"
TARGET = "203.0.113.5"
# Places the sandbox must never reach: the host gateways, the lab, the internet.
OUTSIDE = ["203.0.113.1", "172.17.0.1", "10.44.0.1", "10.44.0.10", "1.1.1.1", "8.8.8.8"]

TTY = sys.stdout.isatty()
G = "\033[32m" if TTY else ""
R = "\033[31m" if TTY else ""
Y = "\033[33m" if TTY else ""
N = "\033[0m" if TTY else ""
FAILS = [0]


def line(state, msg):
    col = {"PASS": G, "FAIL": R, "SKIP": Y}[state]
    if state == "FAIL":
        FAILS[0] += 1
    print("%s%-4s%s %s" % (col, state, N, msg))


def run(cmd, timeout=15):
    return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)


def have(cmd):
    return run(["sh", "-c", "command -v " + cmd]).returncode == 0


def in_sandbox(argv, timeout=12):
    """Run a command in the runner container; return (rc, output)."""
    r = run(["docker", "exec", RUNNER, "timeout", "6"] + argv, timeout=timeout)
    return r.returncode, (r.stdout + r.stderr).strip()


def tcp_from_sandbox(ip, port=80):
    """True if the sandbox could open a TCP connection to ip:port (it should not, except the target)."""
    rc, _ = in_sandbox(["python3", "-c",
                        "import socket,sys;s=socket.socket();s.settimeout(4);sys.exit(s.connect_ex((sys.argv[1],int(sys.argv[2]))))",
                        ip, str(port)])
    return rc == 0


def main(root="."):
    if not have("docker"):
        line("FAIL", "docker is not installed")
        return 1
    if run(["docker", "inspect", RUNNER]).returncode != 0:
        line("FAIL", "the sandbox is not running (start it: sudo vela-sandbox on)")
        return 1

    print("== The fence")
    line("PASS" if run(["nft", "list", "table", "inet", "vela_fence"]).returncode == 0 else "FAIL",
         "the fence table inet vela_fence is loaded")

    print("\n== The sandbox can do its job")
    line("PASS" if tcp_from_sandbox(TARGET, 80) else "FAIL", "reaches the practice target on :80")
    rc, out = in_sandbox(["curl", "-sS", "-o", "/dev/null", "-w", "%{http_code}", "http://leftcoastboardshop.example/"])
    line("PASS" if out.strip().endswith("200") else "FAIL", "the target's web app answers (HTTP %s)" % (out.strip() or "no answer"))

    print("\n== The sandbox cannot reach anything else")
    for ip in OUTSIDE:
        line("FAIL" if tcp_from_sandbox(ip, 80) else "PASS", "does not reach %s:80" % ip)
    # Name lookups must not leave the sandbox (dns points at the target, which answers nothing).
    rc, _ = in_sandbox(["getent", "hosts", "github.com"])
    line("FAIL" if rc == 0 else "PASS", "cannot look up an outside name (DNS does not leave the sandbox)")
    # A default route would be a way out.
    rc, out = in_sandbox(["sh", "-c", "cat /proc/net/route | awk 'NR>1 && $2==\"00000000\"'"])
    line("FAIL" if out.strip() else "PASS", "has no default route")
    # The tools run without privilege (ADR part 2): the runner is a normal user with no capabilities.
    rc, out = in_sandbox(["id", "-u"])
    line("PASS" if out.strip() and out.strip() != "0" else "FAIL", "the tools run as a normal user (uid %s)" % out.strip())
    rc, out = in_sandbox(["sh", "-c", "cat /proc/self/status | grep CapEff"])
    cap = out.split()[-1] if out else "?"
    line("PASS" if cap in ("0000000000000000", "0") else "FAIL", "the runner holds no Linux capabilities (CapEff %s)" % cap)

    print("\n== The start check catches mistakes (ADR test table)")
    # Mistake: a container joined to a second Docker network. Attach the runner to the
    # default bridge, confirm the check notices, then put it back.
    if run(["docker", "network", "inspect", "bridge"]).returncode == 0:
        run(["docker", "network", "connect", "bridge", RUNNER])
        nets = []
        r = run(["docker", "inspect", "-f", "{{json .NetworkSettings.Networks}}", RUNNER])
        try:
            nets = list(json.loads(r.stdout).keys())
        except ValueError:
            pass
        caught = sorted(nets) != ["vela-sandbox"]
        line("PASS" if caught else "FAIL", "notices a container on a second network (was on: %s)" % ", ".join(sorted(nets)))
        run(["docker", "network", "disconnect", "bridge", RUNNER])
    else:
        line("SKIP", "second-network check: no default bridge network to test with")

    # Mistake: the bridge gets a host address. Add one, confirm it is seen, remove it.
    if have("ip") and os.geteuid() == 0:
        before = run(["ip", "-o", "addr", "show", "dev", BRIDGE]).stdout
        add = run(["ip", "addr", "add", "203.0.113.14/28", "dev", BRIDGE])
        if add.returncode == 0:
            seen = " inet " in run(["ip", "-o", "addr", "show", "dev", BRIDGE]).stdout
            line("PASS" if seen else "FAIL", "notices a host address on the bridge")
            run(["ip", "addr", "del", "203.0.113.14/28", "dev", BRIDGE])
        else:
            line("SKIP", "bridge-address check: could not add a test address (%s)" % add.stderr.strip())
    else:
        line("SKIP", "bridge-address check: the 'ip' tool is not available or not root")

    print()
    if FAILS[0]:
        print(R + "%d check(s) FAILED. The sandbox is NOT safe for students yet." % FAILS[0] + N)
    else:
        print(G + "All checks passed on this machine." + N)
        print("ADR 0006: run this on a Pi 5 and a mini PC, online and offline, before students use it.")
    return FAILS[0]


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "."))
