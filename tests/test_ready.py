#!/usr/bin/env python3
"""Tests for vela-ready (is the lab ready for class?). Run: python3 tests/test_ready.py
Made-up network: 10.44.0.0/16 lab plan, documentation MACs (RFC 7042)."""
import importlib.machinery
import importlib.util
import os
import socket
import struct
import sys
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
_l = importlib.machinery.SourceFileLoader("vela_ready", os.path.join(ROOT, "scripts", "vela-ready"))
vr = importlib.util.module_from_spec(importlib.util.spec_from_loader("vela_ready", _l))
_l.exec_module(vr)

ME = "10.44.0.10"


def mac(n):
    return "00:00:5e:00:53:%02x" % n


ROUTER = {"ip": "10.44.0.1", "mac": mac(1)}


def saved(*nums):
    return {vr.plan_name("10.44.0.%d" % n): {"ip": "10.44.0.%d" % n, "mac": mac(n)} for n in nums}


def on(*nums):
    return {"10.44.0.%d" % n: {mac(n)} for n in nums}


def said(lines, level):
    return " | ".join(x.text for x in lines if x.level == level)


class Plan(unittest.TestCase):
    def test_names_follow_the_lab_plan(self):
        for n, name in ((1, "rsw-01"), (2, "sw-01"), (4, "ap-02"), (10, "vela-01"), (11, "srv-01"), (21, "sen-N1"), (45, "sen-H1"),
                        (48, "sen-RT1"), (51, "adm-01"), (70, "ep-10"), (91, "ops-01"), (101, "px-rsw-01"), (121, "px-sen-N1"), (170, "px-ep-10")):
            self.assertEqual(vr.plan_name("10.44.0.%d" % n), name)


class MayAsk(unittest.TestCase):
    """Hard rule 1: when the network must be left alone."""
    good = {"mode": "LIVE", "cable": True, "addresses": [ME], "want": ME, "iface": "eth0", "exits": []}

    def refused(self, **change):
        with self.assertRaises(vr.NotChecked) as got:
            vr.may_ask(dict(self.good, **change))
        return str(got.exception)

    def test_live_on_the_lab_port(self):
        self.assertEqual(vr.may_ask(self.good), ME)

    def test_other_modes(self):
        self.assertIn("TEST mode", self.refused(mode="TEST"))
        self.assertIn("ANIMUS mode", self.refused(mode="ANIMUS"))

    def test_home_or_school_network(self):
        self.assertIn("home or school", self.refused(exits=["eth0"]))
        self.assertIn("192.168.1.23", self.refused(addresses=["192.168.1.23"]))
        self.assertIn("192.168.1.23", self.refused(addresses=[ME, "192.168.1.23"]))
        self.assertIn("none", self.refused(addresses=[]))

    class FakeWire:
        ip = ME

        def __init__(self, heard):
            self.heard, self.asked = heard, []

        def ask(self, ips, source=None):
            self.asked += ips

    def test_another_router_stops_it_and_only_the_router_was_asked_for(self):
        w = self.FakeWire({"10.44.0.1": {mac(0x99): 1}})
        with self.assertRaises(vr.NotChecked) as got:
            vr.find_router(w, {"router": ROUTER, "devices": {}})
        self.assertIn("another network", str(got.exception))
        self.assertEqual(set(w.asked), {"10.44.0.1"})

    def test_the_confirmed_router(self):
        self.assertEqual(vr.find_router(self.FakeWire({"10.44.0.1": {mac(1): 3}}), {"router": ROUTER, "devices": {}}), ROUTER)


class Devices(unittest.TestCase):
    def test_all_there(self):
        got = vr.judge_devices(on(1, 21, 61), saved(1, 21, 61), ME)
        self.assertEqual([x.level for x in got], ["PASS"])

    def test_missing(self):
        self.assertIn("ep-01 is missing", said(vr.judge_devices(on(1, 21), saved(1, 21, 61), ME), "FAIL"))

    def test_wrong_address_is_not_also_missing(self):
        lab = dict(on(1), **{"10.44.0.205": {mac(21)}})
        got = said(vr.judge_devices(lab, saved(1, 21), ME), "FAIL")
        self.assertEqual(got, "sen-N1 is at the wrong address: 10.44.0.205 instead of 10.44.0.21")

    def test_left_in_a_zone_is_said_once(self):
        other = {"10.44.4.61": {mac(61)}}
        self.assertEqual(said(vr.judge_devices(on(1), saved(1, 61), ME, other), "FAIL"), "")
        self.assertIn("zone 4", said(vr.judge_strays(other, {}, saved(1, 61)), "WARN"))
        self.assertIn("ep-01", said(vr.judge_strays(other, {}, saved(1, 61)), "WARN"))

    def test_two_devices_on_one_address(self):
        lab = dict(on(1), **{"10.44.0.61": {mac(61), mac(0x77)}})
        self.assertIn("used twice", said(vr.judge_devices(lab, saved(1, 61), ME), "FAIL"))

    def test_someone_has_the_servers_address(self):
        self.assertIn("this server's address", said(vr.judge_devices(dict(on(1), **{ME: {mac(0x77)}}), saved(1), ME), "FAIL"))

    def test_replaced_and_new_devices(self):
        lab = dict(on(1, 62), **{"10.44.0.61": {mac(0x77)}, "10.44.0.230": {mac(0x78)}})
        got = vr.judge_devices(lab, saved(1, 61), ME)
        self.assertIn("different device now has ep-01's address", said(got, "WARN"))
        self.assertIn("ep-02 (10.44.0.62)", said(got, "WARN"))
        self.assertIn("1 guest", said(got, "NOTE"))

    def test_no_list_yet(self):
        self.assertIn("On now: rsw-01, ep-01", said(vr.judge_devices(on(1, 61), {}, ME), "WARN"))

    def test_strays(self):
        got = vr.judge_strays({"192.168.88.1": {mac(0x88)}, "169.254.9.9": {mac(0x89)}, "192.0.2.7": {mac(0x8A)}}, {})
        self.assertIn("factory address", said(got, "FAIL"))
        self.assertIn("another network", said(got, "FAIL"))
        self.assertIn("made one up", said(got, "WARN"))
        self.assertEqual(vr.judge_strays({}, {})[0].level, "PASS")

    def test_a_device_that_answers_for_everyone(self):
        heard = {"10.44.0.%d" % n: {mac(0x88): 1} for n in range(60, 80)}
        heard["10.44.0.61"][mac(61)] = 1
        lab, _, greedy = vr.split_heard(heard, ME)
        self.assertEqual(lab, {"10.44.0.61": {mac(61)}})
        self.assertEqual(greedy, {mac(0x88): 20})


class Dhcp(unittest.TestCase):
    good = {"mac": mac(1), "server": "10.44.0.1", "address": "10.44.0.220", "gateway": [], "dns": []}

    def test_good_router(self):
        self.assertEqual({x.level for x in vr.judge_dhcp([self.good], ROUTER)}, {"PASS"})
        self.assertEqual({x.level for x in vr.judge_dhcp([dict(self.good, dns=["10.44.0.11"])], ROUTER)}, {"PASS"})

    def test_stray_router(self):
        got = vr.judge_dhcp([self.good, dict(self.good, mac=mac(0x88), server="192.168.88.1")], ROUTER)
        self.assertIn("stray router", said(got, "FAIL"))
        self.assertNotIn("No stray", said(got, "PASS"))

    def test_nobody_answers(self):
        self.assertIn("hands out no addresses", said(vr.judge_dhcp([], ROUTER), "FAIL"))

    def test_a_way_out(self):
        got = vr.judge_dhcp([dict(self.good, gateway=["10.44.0.1"], dns=["9.9.9.9"], address="10.44.0.20")], ROUTER)
        self.assertEqual(len([x for x in got if x.level == "FAIL"]), 3)

    def test_reading_an_offer(self):
        boot = struct.pack("!BBBBIHH4s4s4s4s16s192x", 2, 1, 6, 0, 7, 0, 0, b"\0" * 4, socket.inet_aton("10.44.0.220"), b"\0" * 4, b"\0" * 4, vr.mac_bytes(mac(10)))
        body = boot + b"\x63\x82\x53\x63\x35\x01\x02\x36\x04" + socket.inet_aton("10.44.0.1") + b"\x03\x04" + socket.inet_aton("10.44.0.9") + b"\xff"
        frame = vr.ip_frame(mac(1), vr.BROADCAST, "10.44.0.1", "255.255.255.255", 17, struct.pack("!HHHH", 67, 68, 8 + len(body), 0) + body)
        self.assertEqual(vr.dhcp_offer(frame, 7), dict(self.good, gateway=["10.44.0.9"]))
        self.assertIsNone(vr.dhcp_offer(frame, 8))
        self.assertIsNone(vr.dhcp_offer(frame[:200], 7))


class Frames(unittest.TestCase):
    def test_arp(self):
        self.assertEqual(vr.arp_sender(vr.arp_question(mac(1), "10.44.0.1", ME)), ("10.44.0.1", mac(1)))
        self.assertIsNone(vr.arp_sender(vr.arp_question(mac(1), "0.0.0.0", ME)))

    def test_answers_from_outside(self):
        body = struct.pack("!BBHHH", 0, 0, 0, 77, 5)
        self.assertEqual(vr.outside_answer(vr.ip_frame(mac(1), mac(10), "1.1.1.1", ME, 1, body), ME, 77, 40000, 9), 5)
        self.assertIsNone(vr.outside_answer(vr.ip_frame(mac(1), mac(10), "10.44.0.1", ME, 1, body), ME, 77, 40000, 9))
        syn_ack = struct.pack("!HHIIBBHHH", 443, 40003, 1, 10, 0x50, 0x12, 0, 0, 0)
        self.assertEqual(vr.outside_answer(vr.ip_frame(mac(1), mac(10), "9.9.9.9", ME, 6, syn_ack), ME, 77, 40000, 9), 3)

    def test_checksum_of_a_sent_header_is_zero(self):
        self.assertEqual(vr.checksum(vr.echo_question(mac(1), mac(2), ME, "1.1.1.1", 1, 1)[14:34]), 0)


class LinksAndSensors(unittest.TestCase):
    def test_ping_output(self):
        self.assertEqual(vr.parse_ping("20 packets transmitted, 19 received, 5% packet loss, time 3811ms\nrtt min/avg/max/mdev = 0.2/0.4/0.9/0.1 ms"), (5.0, 0.4))
        self.assertEqual(vr.parse_ping("20 packets transmitted, 0 received, 100% packet loss, time 3ms"), (100.0, None))
        self.assertIsNone(vr.parse_ping(""))

    def test_pings(self):
        got = vr.judge_pings({"a": (0, 1), "b": (10, 1), "c": (40, 1), "d": (0, 90), "e": (100, None)})
        self.assertEqual([x.level for x in got], ["PASS", "WARN", "FAIL", "WARN", "NOTE"])

    def test_ports(self):
        def p(**k):
            return dict({"name": "ether4", "label": "", "up": True, "mbps": 1000, "errors": 0, "who": "ep-01"}, **k)
        def j(*ports):
            return vr.judge_ports([{"name": "rsw-01", "error": "", "ports": list(ports)}])
        self.assertEqual(j(p(), p(up=False, mbps=0))[0].level, "PASS")
        self.assertIn("rsw-01 ether4 (ep-01) runs at 100 Mbps", said(j(p(mbps=100)), "WARN"))
        self.assertIn("10 Mbps", said(j(p(mbps=10)), "FAIL"))
        self.assertIn("damaged", said(j(p(errors=3)), "WARN"))
        self.assertIn("internet port", said(j(p(label="Internet port: stays empty (closed lab)")), "FAIL"))

    def test_sensors(self):
        s = {"ip": "10.44.0.21", "on": True, "mode": "LIVE", "recent": True}
        def j(seen=None, **k):
            return vr.judge_sensors({"sen-N1": dict(s, **k)}, {"sen-n1": seen} if seen else {}, 5)
        self.assertEqual([x.level for x in j({"to": {"10.44.0.3"}, "late": 2})], ["PASS"])
        self.assertIn("only the test traffic sent to itself", said(j({"to": {"10.44.0.21"}, "late": 0}), "WARN"))
        self.assertIn("120 minute(s) behind", said(j({"to": {"10.44.0.3"}, "late": -7200}), "WARN"))
        for want, k in (("not on the network", {"on": False}), ("not running", {"mode": ""}), ("TEST mode", {"mode": "TEST"}),
                        ("does not see", {}), ("nothing from it reaches", {"recent": False}), ("did not arrive", {"recent": None})):
            self.assertIn(want, said(j(**k), "FAIL"))
        self.assertEqual(vr.judge_sensors({}, {}, 5)[0].level, "WARN")

    def test_sensor_clock(self):
        self.assertEqual(vr.stamp("2026-12-12T08:19:24.500000+0000"), vr.stamp("2026-12-12T08:19:24.5Z"))
        self.assertIsNone(vr.stamp("soon"))


class Server(unittest.TestCase):
    me = {"name": "vela-01", "iface": "eth0", "cable": True, "speed": "1000", "exits": [], "health": {"ok": True}}

    def test_in_order(self):
        self.assertEqual({x.level for x in vr.judge_server(self.me, (0, "READY"))}, {"PASS"})

    def test_faults(self):
        got = said(vr.judge_server(dict(self.me, speed="100", exits=["usb0"]), (1, "FAIL  Docker not running\nNOT READY")), "FAIL")
        self.assertIn("Docker not running", got)
        self.assertIn("usb0", got)
        self.assertIn("100 Mbps", said(vr.judge_server(dict(self.me, speed="100"), (0, "")), "WARN"))
        self.assertIn("No cable", said(vr.judge_server(dict(self.me, cable=False, speed=""), (0, "")), "FAIL"))


if __name__ == "__main__":
    unittest.main()
