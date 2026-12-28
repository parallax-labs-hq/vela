"""Packet viewer tests: decode synthetic packets (documentation addresses only)."""
import os
import struct
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "instruo", "pcap"))
import vela_pcap as vp  # noqa: E402

try:
    from scapy.all import DNS, DNSQR, ICMP, IP, TCP, UDP, Ether, Raw, wrpcap
except ImportError:  # pragma: no cover
    wrpcap = None

MAC = dict(src="00:00:5e:00:53:01", dst="00:00:5e:00:53:02")


@unittest.skipIf(wrpcap is None, "scapy not installed")
class Pcap(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.path = os.path.join(tempfile.mkdtemp(), "t.pcap")
        wrpcap(cls.path, [
            Ether(**MAC) / IP(src="203.0.113.2", dst="203.0.113.5") / TCP(sport=40000, dport=80, flags="S"),
            Ether(**MAC) / IP(src="203.0.113.2", dst="203.0.113.5") / TCP(sport=40000, dport=80, flags="PA") /
            Raw(b"GET /login HTTP/1.1\r\nHost: leftcoastboardshop.example\r\n\r\n"),
            Ether(**MAC) / IP(src="203.0.113.3", dst="203.0.113.7") / UDP(sport=5353, dport=53) / DNS(rd=1, qd=DNSQR(qname="worstbuy.example")),
            Ether(**MAC) / IP(src="203.0.113.2", dst="203.0.113.9") / ICMP(type=8),
        ])

    def test_summaries(self):
        rows = vp.summary(self.path)
        self.assertEqual([r["proto"] for r in rows], ["TCP", "HTTP", "DNS", "ICMP"])
        self.assertEqual(rows[0]["info"], "[SYN] seq=0")
        self.assertEqual(rows[1]["info"], "GET /login HTTP/1.1 (leftcoastboardshop.example)")
        self.assertEqual(rows[2]["info"], "query worstbuy.example")
        self.assertEqual(rows[3]["info"], "echo request")
        self.assertEqual(rows[2]["src"], "203.0.113.3:5353")

    def test_paging_and_packet_detail(self):
        self.assertEqual([r["n"] for r in vp.summary(self.path, offset=2, limit=1)], [3])
        p = vp.packet(self.path, 2)
        self.assertEqual([l["layer"] for l in p["layers"]], ["Ethernet", "IPv4", "TCP", "HTTP"])
        self.assertIn("GET /login", p["hex"])
        self.assertIsNone(vp.packet(self.path, 99))

    def test_rejects_non_pcap(self):
        bad = self.path + ".txt"
        open(bad, "wb").write(b"\x0a\x0d\x0d\x0a" + b"\0" * 40)
        with self.assertRaises(vp.PcapError):
            vp.summary(bad)


if __name__ == "__main__":
    unittest.main()
