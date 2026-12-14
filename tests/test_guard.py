"""vela_guard policy tests (hard rule 1). Uses a fake /sys/class/net tree.
Checked against the real kernel too (veth, bridge, address, default route) in the sandbox."""
import os
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FAKE = tempfile.mkdtemp(prefix="vela-guard-")
os.environ["VELA_GUARD_SYS_NET"] = os.path.join(FAKE, "net")
os.environ["VELA_GUARD_PROC_NET"] = os.path.join(FAKE, "proc")
sys.path.insert(0, os.path.join(ROOT, "detego", "sensor"))
import vela_guard as g  # noqa: E402


def iface(name, kind="physical", addr="no", master=None):
    d = os.path.join(FAKE, "net", name)
    os.makedirs(d, exist_ok=True)
    open(os.path.join(d, "vela_kind"), "w").write(kind)
    open(os.path.join(d, "vela_addr"), "w").write(addr)
    m = os.path.join(d, "master")
    if master and not os.path.exists(m):
        os.makedirs(os.path.join(FAKE, "net", master), exist_ok=True)
        os.symlink(os.path.join(FAKE, "net", master), m)


os.makedirs(os.path.join(FAKE, "proc"), exist_ok=True)
open(os.path.join(FAKE, "proc", "route"), "w").write("Iface\tDestination\tGateway\nwan0\t00000000\t0102000A\nlab0\t0002000A\t00000000\n")
iface("vela-test0", "veth"); iface("vela-test1", "veth", addr="yes"); iface("vela-test2", "veth", master="br0")
iface("vela-test3", "dummy"); iface("lab0"); iface("wan0")
iface("vela-sbx0", "bridge"); iface("vela-sbx1", "bridge", addr="yes"); iface("vela-sbx2", "veth")
LIVE = {"VELA_MODE": "LIVE", "VELA_LIVE_ACK": "lab-network-only"}


class Guard(unittest.TestCase):
    def ok(self, env, want):
        self.assertEqual(g.decide(env), want)

    def no(self, env, text):
        with self.assertRaises(g.Refuse) as c:
            g.decide(env)
        self.assertIn(text, str(c.exception))

    def test_test_files_needs_no_interface(self):
        self.ok({"VELA_MODE": "TEST"}, "files")

    def test_test_link_only_clean_veth(self):
        self.ok({"VELA_TEST_SOURCE": "veth"}, "iface vela-test0")
        self.no({"VELA_TEST_SOURCE": "veth", "VELA_CAPTURE_IFACE": "lab0"}, "vela-test*")
        self.no({"VELA_TEST_SOURCE": "veth", "VELA_CAPTURE_IFACE": "vela-test1"}, "IP address")
        self.no({"VELA_TEST_SOURCE": "veth", "VELA_CAPTURE_IFACE": "vela-test2"}, "bridge")
        self.no({"VELA_TEST_SOURCE": "veth", "VELA_CAPTURE_IFACE": "vela-test3"}, "not a veth")
        self.no({"VELA_TEST_SOURCE": "veth", "VELA_CAPTURE_IFACE": "vela-test8"}, "not found")
        self.no({"VELA_TEST_SOURCE": "wifi"}, "unknown")

    def test_sandbox_only_sealed_bridge(self):
        self.ok({"VELA_TEST_SOURCE": "sandbox"}, "iface vela-sbx0")
        self.no({"VELA_TEST_SOURCE": "sandbox", "VELA_CAPTURE_IFACE": "lab0"}, "vela-sbx*")
        self.no({"VELA_TEST_SOURCE": "sandbox", "VELA_CAPTURE_IFACE": "vela-sbx1"}, "IP address")
        self.no({"VELA_TEST_SOURCE": "sandbox", "VELA_CAPTURE_IFACE": "vela-sbx2"}, "not the sandbox bridge")
        self.no({"VELA_TEST_SOURCE": "sandbox", "VELA_CAPTURE_IFACE": "vela-sbx9"}, "not found")

    def test_live_rules(self):
        self.ok(dict(LIVE, VELA_CAPTURE_IFACE="lab0"), "iface lab0")
        self.no({"VELA_MODE": "LIVE", "VELA_CAPTURE_IFACE": "lab0"}, "VELA_LIVE_ACK")
        self.no(dict(LIVE), "needs VELA_CAPTURE_IFACE")
        self.no(dict(LIVE, VELA_CAPTURE_IFACE="vela-test0"), "test link")
        self.no(dict(LIVE, VELA_CAPTURE_IFACE="lab0", VELA_UPLINK_IFACE="lab0"), "uplink")
        self.no(dict(LIVE, VELA_CAPTURE_IFACE="wan0"), "default route")
        self.ok(dict(LIVE, VELA_CAPTURE_IFACE="wan0", VELA_LAB_GATEWAY="yes"), "iface wan0")

    def test_animus_and_unknown_modes_refused(self):
        self.no({"VELA_MODE": "ANIMUS"}, "never captures network traffic")
        self.no(dict(LIVE, VELA_MODE="ANIMUS", VELA_CAPTURE_IFACE="lab0"), "never captures network traffic")
        self.no({"VELA_MODE": "ANIMUS", "VELA_TEST_SOURCE": "sandbox"}, "never captures network traffic")
        self.no({"VELA_MODE": "OTHER"}, "TEST or LIVE")


if __name__ == "__main__":
    unittest.main()
