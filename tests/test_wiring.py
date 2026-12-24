#!/usr/bin/env python3
"""Tests for vela-wiring (switch ports -> cables). Run: python3 tests/test_wiring.py
Made-up network: 10.44.0.0/16 lab plan, documentation MACs (RFC 7042)."""
import importlib.machinery
import importlib.util
import json
import os
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_l = importlib.machinery.SourceFileLoader("vela_wiring", os.path.join(ROOT, "scripts", "vela-wiring"))
vw = importlib.util.module_from_spec(importlib.util.spec_from_loader("vela_wiring", _l))
_l.exec_module(vw)
sys.path.insert(0, os.path.join(ROOT, "detego", "store"))
os.environ.setdefault("VELA_DATA_DIR", tempfile.mkdtemp())
import vela_store as vs


def mac(n):
    return "00:00:5e:00:53:%02x" % n


RSW, SW, AP = mac(0xF1), mac(0xF2), mac(0x03)


def switch(ip, name, own, ports, fdb, neighbors=(), arp=None):
    """ports: names in order (index 1, 2, ...); fdb: {mac: port name}; neighbors: (port name, mac, name, their port, caps)."""
    idx = {n: str(i) for i, n in enumerate(ports, 1)}
    return {"ip": ip, "name": name, "about": "", "ips": [ip], "macs": [own], "arp": arp or {},
            "ports": {i: {"name": n, "label": "", "up": True, "mac": "", "switched": True} for n, i in idx.items()},
            "fdb": {m: {"port": idx[p], "vlan": 0} for m, p in fdb.items()},
            "neighbors": [{"port": idx[p], "mac": m, "name": n, "their_port": t, "ip": "", "caps": c} for p, m, n, t, c in neighbors]}


def lab(lldp=True, rsw_fdb=None, sw_fdb=None, extra=()):
    r = {SW: "ether8", mac(0x61): "ether4", mac(0x62): "ether8"} if rsw_fdb is None else rsw_fdb
    s = {RSW: "ether1", mac(0x61): "ether1", mac(0x62): "ether3"} if sw_fdb is None else sw_fdb
    return {"10.44.0.1": switch("10.44.0.1", "rsw-01", RSW, ["ether2", "ether4", "ether6", "ether8"], r,
                                ([("ether8", SW, "sw-01", "bridge/ether1", 0x28)] if lldp else []) + list(extra),
                                {"10.44.0.61": mac(0x61), "10.44.0.62": mac(0x62)}),
            "10.44.0.2": switch("10.44.0.2", "sw-01", SW, ["ether1", "ether2", "ether3"], s,
                                [("ether1", RSW, "rsw-01", "bridge/ether8", 0x28)] if lldp else [])}


def cables(view):
    return sorted((vw.who(l["a"]), l["a_port"], vw.who(l["b"]), l["b_port"], l["source"]) for l in view["links"])


class Cables(unittest.TestCase):
    def test_devices_sit_on_the_switch_nearest_to_them(self):
        got = cables(vw.build(vw.new_state(), lab(), 1000))
        self.assertIn(("rsw-01", "ether4", "10.44.0.61", "", "mac-table"), got)
        self.assertIn(("sw-01", "ether3", "10.44.0.62", "", "mac-table"), got)
        self.assertEqual(len(got), 3)
        self.assertIn(("rsw-01", "ether8", "sw-01", "ether1", "lldp"), got)

    def test_switch_link_without_lldp(self):
        got = cables(vw.build(vw.new_state(), lab(lldp=False), 1000))
        self.assertIn(("rsw-01", "ether8", "sw-01", "ether1", "mac-table"), got)
        self.assertEqual(len(got), 3)

    def test_three_switches_in_a_row_without_lldp(self):
        a, b, c = mac(0xE1), mac(0xE2), mac(0xE3)
        reads = {"10.44.0.1": switch("10.44.0.1", "s1", a, ["p1", "p2"], {b: "p2", c: "p2"}),
                 "10.44.0.2": switch("10.44.0.2", "s2", b, ["p1", "p2"], {a: "p1", c: "p2"}),
                 "10.44.0.3": switch("10.44.0.3", "s3", c, ["p1", "p2"], {a: "p1", b: "p1"})}
        self.assertEqual([x[:4] for x in cables(vw.build(vw.new_state(), reads, 1000))], [("s1", "p2", "s2", "p1"), ("s2", "p2", "s3", "p1")])

    def test_quiet_device_and_silent_switch_keep_their_cables(self):
        st = vw.new_state()
        before = cables(vw.build(st, lab(), 1000))
        st = json.loads(json.dumps(st))                 # as saved to disk
        reads = lab(rsw_fdb={SW: "ether8"})
        reads["10.44.0.2"] = {"error": "Timeout: No Response from 10.44.0.2"}
        view = vw.build(st, reads, 5000)
        self.assertEqual(cables(view), before)
        sw = view["switches"][1]
        self.assertEqual((sw["name"], sw["read"]), ("sw-01", 1000))
        self.assertIn("Timeout", sw["error"])
        self.assertIn("read key", vw.explain(sw["error"]))

    def test_new_device_replaces_the_old_one_on_a_port(self):
        st = vw.new_state()
        vw.build(st, lab(), 1000)
        got = cables(vw.build(st, lab(rsw_fdb={SW: "ether8", mac(0x64): "ether4", mac(0x62): "ether8"}), 1060))
        self.assertIn(("rsw-01", "ether4", mac(0x64), "", "mac-table"), got)
        self.assertFalse([c for c in got if c[2] == "10.44.0.61"])

    def test_several_devices_on_one_port_means_a_hidden_switch(self):
        fdb = {SW: "ether8", mac(0x61): "ether4", mac(0x64): "ether4", mac(0x62): "ether8"}
        st = vw.new_state()
        got = cables(vw.build(st, lab(rsw_fdb=fdb), 1000))
        self.assertIn(("rsw-01", "ether4", "(shared port)", "", "shared"), got)
        self.assertEqual(len([c for c in got if c[0] == "(shared port)"]), 2)
        del fdb[mac(0x64)]                              # one goes quiet: still shared, still two devices
        self.assertEqual(cables(vw.build(st, lab(rsw_fdb=fdb), 1060)), got)

    def test_wifi_clients_hang_off_the_access_point(self):
        fdb = {SW: "ether8", mac(0x62): "ether8", AP: "ether6", mac(0xA1): "ether6", mac(0xA2): "ether6"}
        st = vw.new_state()
        for n in (0xA1, 0xA2):
            vw.remember_ip(st, "10.44.0.%d" % (n + 40), mac(n), 1000)
        view = vw.build(st, lab(rsw_fdb=fdb, extra=[("ether6", AP, "ap-01", "eth0", 0x30)]), 1000)
        got = cables(view)
        self.assertIn(("rsw-01", "ether6", "ap-01", "eth0", "lldp"), got)
        self.assertEqual(sorted(l["b"]["mac"] for l in view["links"] if l["kind"] == "wifi" and l["a"]["name"] == "ap-01"), [mac(0xA1), mac(0xA2)])

    def test_access_point_that_cannot_name_itself(self):
        """The school guard drops LLDP on its port; the lab plan still says .3 is ap-01."""
        fdb = {SW: "ether8", mac(0x62): "ether8", AP: "ether6", mac(0xA1): "ether6"}
        st = vw.new_state()
        vw.remember_ip(st, "10.44.0.3", AP, 1000)
        vw.remember_ip(st, "10.44.0.201", mac(0xA1), 1000)
        got = cables(vw.build(st, lab(rsw_fdb=fdb), 1000))
        self.assertIn(("rsw-01", "ether6", "ap-01", "", "mac-table"), got)
        self.assertIn(("ap-01", "Wi-Fi", "10.44.0.201", "Wi-Fi", "behind"), got)

    def test_moved_device_with_stale_tables(self):
        """RouterOS 7.24.8: after a move between switches each can say 'it is on the other one'."""
        st = vw.new_state()
        vw.build(st, lab(), 1000)
        stale = lab(rsw_fdb={SW: "ether8", mac(0x62): "ether8"}, sw_fdb={RSW: "ether1", mac(0x62): "ether1"})
        for s in stale.values():                        # the only port in use with nothing known on it
            for p in s["ports"].values():
                p["up"] = p["name"] in ("ether1", "ether4", "ether8")
        self.assertEqual(vw.build(st, stale, 1060)["moved"], [])      # once can be bad timing
        view = vw.build(st, stale, 1120)
        self.assertEqual(view["moved"], [mac(0x62)])
        self.assertEqual([c for c in cables(view) if c[2] == "10.44.0.62"], [("rsw-01", "ether4", "10.44.0.62", "", "guess")])
        view = vw.build(st, lab(rsw_fdb={SW: "ether8", mac(0x62): "ether4"}, sw_fdb={RSW: "ether1", mac(0x62): "ether1"}), 1180)
        self.assertEqual(view["moved"], [])
        self.assertIn(("rsw-01", "ether4", "10.44.0.62", "", "mac-table"), cables(view))

    def test_new_address_same_device(self):
        st = vw.new_state()
        vw.build(st, lab(), 1000)
        vw.remember_ip(st, "10.44.4.62", mac(0x62), 1060)
        r = lab()
        r["10.44.0.1"]["arp"] = {}
        view = vw.build(st, r, 1060)
        self.assertEqual(view["aliases"], {"10.44.0.62": "10.44.4.62"})
        self.assertNotIn("10.44.0.62", view["macs"])

    def test_switch_taken_off_the_list_disappears(self):
        st = vw.new_state()
        vw.build(st, lab(), 1000)
        self.assertEqual([s["name"] for s in vw.build(st, {"10.44.0.1": lab()["10.44.0.1"]}, 1060)["switches"]], ["rsw-01"])


class Reading(unittest.TestCase):
    def test_parse_walk(self):
        got = vw.parse_walk('.1.2.3.1 = Hex-STRING: 65 74 68 65 72 31 \n.1.2.3.2 = ""\n.1.2.3.4 = INTEGER: 7\n'
                            '.1.2.3.5 = Hex-STRING: 41 41 \n42 42 \n.1.2.4.1 = INTEGER: 1\n.1.2.3.9 = No Such Object available\n', "1.2.3")
        self.assertEqual(got, {"1": b"ether1", "2": b"", "4": 7, "5": b"AABB"})

    def test_read_switch(self):
        o = vw.OID
        table = {o["sys"]: {"5.0": b"rsw-01", "1.0": b"RouterOS"}, o["if_name"]: {"3": b"ether2", "9": b"ether8"}, o["if_label"]: {"3": b"adm-01"},
                 o["if_up"]: {"3": 1, "9": 1}, o["if_mac"]: {"3": bytes.fromhex("00005e0053f1")}, o["own_ip"]: {"10.44.0.1": 11, "127.0.0.1": 1},
                 o["base_port"]: {"1": 3, "7": 9}, o["fdb"]: {"0.0.94.0.83.81": 1, "0.0.94.0.83.98": 7, "1.0.94.0.0.1": 7},
                 o["fdb_vlan"]: {"4.0.0.94.0.83.81": 1}, o["arp"]: {"11.10.44.0.51": bytes.fromhex("00005e005351")},
                 o["lldp_port"]: {"9": b"ether8"}, o["lldp"]: {"5.0.9.1": b"00:00:5e:00:53:f2", "4.0.9.1": 4, "6.0.9.1": 5, "7.0.9.1": b"ether1", "9.0.9.1": b"sw-01", "12.0.9.1": b"("},
                 o["lldp_ip"]: {"0.9.1.1.4.10.44.0.2": 2}}
        r = vw.read_switch("10.44.0.1", lambda base: table[base])
        self.assertEqual(r["fdb"], {mac(0x51): {"port": "3", "vlan": 4}, mac(0x62): {"port": "9", "vlan": 0}})   # no multicast
        self.assertEqual(r["ports"]["3"]["label"], "adm-01")
        self.assertEqual(r["ips"], ["10.44.0.1"])
        self.assertEqual(r["neighbors"], [{"port": "9", "mac": SW, "their_port": "ether1", "name": "sw-01", "ip": "10.44.0.2", "caps": 0x28}])

    def test_arp_frames(self):
        head = b"\xff" * 6 + bytes.fromhex("00005e005361") + b"\x08\x06" + b"\x00\x01\x08\x00\x06\x04\x00\x01"
        body = bytes.fromhex("00005e005361") + bytes([10, 44, 0, 61]) + b"\0" * 6 + bytes([10, 44, 0, 1])
        self.assertEqual(vw.arp_sender(head + body), ("10.44.0.61", mac(0x61)))
        self.assertIsNone(vw.arp_sender(head + body[:6] + b"\0" * 14))      # address check, no sender yet
        self.assertIsNone(vw.arp_sender(b"\0" * 20))


class Limits(unittest.TestCase):
    def test_only_lab_switches(self):
        for bad in ("192.168.1.1", "10.45.0.1", "8.8.8.8", "school.example", "10.44.0.1; reboot"):
            with self.assertRaises(vw.WiringError):
                vw.check_switches(["10.44.0.1", bad])
        self.assertEqual(vw.check_switches(["10.44.0.1", "10.44.0.1"]), ["10.44.0.1"])

    def test_addresses_outside_the_lab_are_not_remembered(self):
        st = vw.new_state()
        vw.remember_ip(st, "192.0.2.9", mac(9), 1)
        vw.remember_ip(st, "10.44.0.61", "ff:ff:ff:ff:ff:ff", 1)
        self.assertEqual(st["ips"], {})

    def test_serve_needs_the_confirmation(self):
        old = vw.ENV_FILE
        vw.ENV_FILE = os.path.join(tempfile.mkdtemp(), "wiring.env")
        self.addCleanup(setattr, vw, "ENV_FILE", old)
        with open(vw.ENV_FILE, "w") as f:
            f.write("VELA_WIRING_SWITCHES=10.44.0.1\n")
        with self.assertRaisesRegex(vw.WiringError, "not confirmed"):
            vw.serve(rounds=1)

    def test_key_is_private_and_checked(self):
        d = tempfile.mkdtemp()
        vw.write_conf(d, "Example-read-key")
        self.assertEqual(os.stat(os.path.join(d, "snmp.conf")).st_mode & 0o777, 0o600)
        self.assertFalse(vw.good_key("short"))
        self.assertFalse(vw.good_key('has"quote-and-more'))


class StoreKeepsWiring(unittest.TestCase):
    def test_latest_view_is_kept_and_bad_ones_refused(self):
        st = vs.Store(os.path.join(tempfile.mkdtemp(), "t.sqlite3"))
        self.assertIsNone(st.wiring())
        def send(w):
            vs.ingest([{"event": {"kind": "state", "dataset": "vela.wiring"}, "vela": {"mode": "LIVE", "wiring": w}}], st)
        view = vw.build(vw.new_state(), lab(), 1000)
        send(view)
        send({"links": "nope"})
        self.assertEqual(st.wiring(), json.loads(json.dumps(view)))
        self.assertEqual(st.count(), 0)                 # state, not an event in the stream


if __name__ == "__main__":
    unittest.main(verbosity=1)
