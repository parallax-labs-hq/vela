#!/usr/bin/env python3
"""
Build synthetic pcaps for Vela TEST mode and benchmarks. Nothing here comes
from a real network: every address is RFC 5737 documentation space and every
domain is under .example. Output goes to scenarios/pcaps/synthetic/ (the only
place .gitignore lets pcaps live) or a folder you pass in.

  python3 make_synthetic_pcap.py OUT_DIR            # scenario 001, five steps
  python3 make_synthetic_pcap.py OUT_DIR --bulk 200 # + background traffic, N MB (benchmarks)

Scenario 001 (Left Coast Boardshop): an attacker in the sandbox scans, guesses SSH
passwords, attacks the web app with SQL injection, then exports data.
"""
import argparse
import os
import random
import time

from scapy.all import DNS, DNSQR, DNSRR, ICMP, IP, TCP, UDP, Ether, Raw, wrpcap

ATTACKER = "203.0.113.2"
CLIENTS = ["203.0.113.3", "203.0.113.4"]
WEB, SSH, DNS_SRV = "203.0.113.5", "203.0.113.6", "203.0.113.7"
MAC_A, MAC_B = "00:00:5e:00:53:01", "00:00:5e:00:53:02"   # RFC 7042 documentation MACs


class Clock:
    def __init__(self, start):
        self.t = start

    def tick(self, s=0.001):
        self.t += s
        return self.t


def pkt(clock, p, gap=0.0005):
    p = Ether(src=MAC_A, dst=MAC_B) / p
    p.time = clock.tick(gap)
    return p


def tcp_session(clock, src, dst, dport, request, response, sport=None):
    """A full TCP conversation so Suricata's app-layer parsers see it."""
    sport = sport or random.randint(32768, 60999)
    c, s = random.randint(1000, 10 ** 9), random.randint(1000, 10 ** 9)
    out = [pkt(clock, IP(src=src, dst=dst) / TCP(sport=sport, dport=dport, flags="S", seq=c)),
           pkt(clock, IP(src=dst, dst=src) / TCP(sport=dport, dport=sport, flags="SA", seq=s, ack=c + 1)),
           pkt(clock, IP(src=src, dst=dst) / TCP(sport=sport, dport=dport, flags="A", seq=c + 1, ack=s + 1))]
    c += 1; s += 1
    if request:
        out.append(pkt(clock, IP(src=src, dst=dst) / TCP(sport=sport, dport=dport, flags="PA", seq=c, ack=s) / Raw(request)))
        c += len(request)
        out.append(pkt(clock, IP(src=dst, dst=src) / TCP(sport=dport, dport=sport, flags="A", seq=s, ack=c)))
    if response:
        out.append(pkt(clock, IP(src=dst, dst=src) / TCP(sport=dport, dport=sport, flags="PA", seq=s, ack=c) / Raw(response)))
        s += len(response)
        out.append(pkt(clock, IP(src=src, dst=dst) / TCP(sport=sport, dport=dport, flags="A", seq=c, ack=s)))
    out += [pkt(clock, IP(src=src, dst=dst) / TCP(sport=sport, dport=dport, flags="FA", seq=c, ack=s)),
            pkt(clock, IP(src=dst, dst=src) / TCP(sport=dport, dport=sport, flags="FA", seq=s, ack=c + 1)),
            pkt(clock, IP(src=src, dst=dst) / TCP(sport=sport, dport=dport, flags="A", seq=c + 1, ack=s + 1))]
    return out


def http(clock, src, method, path, ua="Mozilla/5.0 (X11; Linux aarch64) Firefox/140.0", body=b"", status=200, host="leftcoastboardshop.example"):
    req = ("%s %s HTTP/1.1\r\nHost: %s\r\nUser-Agent: %s\r\nAccept: */*\r\n" % (method, path, host, ua)).encode()
    if body:
        req += b"Content-Type: application/x-www-form-urlencoded\r\nContent-Length: %d\r\n" % len(body)
    req += b"\r\n" + body
    page = b"<html><body>Left Coast Boardshop</body></html>"
    resp = b"HTTP/1.1 %d OK\r\nContent-Type: text/html\r\nContent-Length: %d\r\n\r\n" % (status, len(page)) + page
    return tcp_session(clock, src, WEB, 80, req, resp)


def dns(clock, src, name):
    qid = random.randint(1, 65000)
    sport = random.randint(32768, 60999)
    return [pkt(clock, IP(src=src, dst=DNS_SRV) / UDP(sport=sport, dport=53) / DNS(id=qid, rd=1, qd=DNSQR(qname=name))),
            pkt(clock, IP(src=DNS_SRV, dst=src) / UDP(sport=53, dport=sport) /
                DNS(id=qid, qr=1, aa=1, qd=DNSQR(qname=name), an=DNSRR(rrname=name, rdata=WEB)))]


def background(clock, n):
    out = []
    names = ["leftcoastboardshop.example", "cdn.leftcoastboardshop.example", "worstbuy.example", "updates.example"]
    paths = ["/", "/boards", "/search?q=deck", "/static/app.js", "/board/42"]
    for _ in range(n):
        c = random.choice(CLIENTS)
        out += dns(clock, c, random.choice(names))
        out += http(clock, c, "GET", random.choice(paths))
        clock.tick(random.uniform(0.05, 0.4))
    return out


def step_quiet(clock):
    return background(clock, 40)


def step_recon(clock):
    out = []
    for i in range(1, 15):   # ping sweep
        out.append(pkt(clock, IP(src=ATTACKER, dst="203.0.113.%d" % i) / ICMP(type=8)))
    ports = [21, 22, 23, 25, 53, 80, 110, 139, 143, 443, 445, 993, 995, 1433, 1521, 2049, 3306, 3389, 5432, 5900,
             6379, 8000, 8080, 8443, 9000, 9200, 11211, 27017, 5000, 7001]
    sport = random.randint(40000, 50000)
    for p in ports:          # SYN scan against the web server
        out.append(pkt(clock, IP(src=ATTACKER, dst=WEB) / TCP(sport=sport, dport=p, flags="S"), gap=0.01))
        flags = "SA" if p in (22, 80) else "RA"
        out.append(pkt(clock, IP(src=WEB, dst=ATTACKER) / TCP(sport=p, dport=sport, flags=flags)))
    out += background(clock, 10)
    return out


def step_ssh(clock):
    out = []
    banner = b"SSH-2.0-OpenSSH_9.9\r\n"
    for _ in range(10):
        out += tcp_session(clock, ATTACKER, SSH, 22, b"SSH-2.0-libssh2_1.11.0\r\n", banner)
        clock.tick(0.8)
    return out + background(clock, 10)


def step_web(clock):
    out = []
    ua = "sqlmap/1.9 (https://sqlmap.org)"
    for q in ["1", "1'", "1' OR '1'='1", "1' UNION SELECT username,password FROM users--", "1' AND 1=1--"]:
        out += http(clock, ATTACKER, "GET", "/search?q=" + q.replace(" ", "%20").replace("'", "%27"), ua=ua)
        clock.tick(0.3)
    out += http(clock, ATTACKER, "POST", "/login", body=b"user=admin&password=summer2026", status=302)
    return out + background(clock, 10)


def step_objective(clock):
    return http(clock, ATTACKER, "GET", "/admin/export?table=users") + background(clock, 5)


STEPS = [("001-1-quiet", step_quiet), ("001-2-recon", step_recon), ("001-3-ssh-guessing", step_ssh),
         ("001-4-web-attack", step_web), ("001-5-objective", step_objective)]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--bulk", type=int, default=0, help="also write N MB of background traffic for benchmarks")
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    random.seed(1)
    clock = Clock(time.time())
    allp = []
    for name, fn in STEPS:
        pk = fn(clock)
        wrpcap(os.path.join(a.out, name + ".pcap"), pk)
        allp += pk
        print("wrote %s.pcap (%d packets)" % (name, len(pk)))
    wrpcap(os.path.join(a.out, "001-left-coast-all.pcap"), allp)
    if a.bulk:
        path = write_bulk(os.path.join(a.out, "bulk-background.pcap"), a.bulk, clock)
        print("wrote bulk-background.pcap (%d MB)" % (os.path.getsize(path) // 1048576))


def write_bulk(path, megabytes, clock=None):
    """Write about `megabytes` MB of synthetic background traffic (benchmarks)."""
    clock = clock or Clock(time.time())
    target, size, first = megabytes * 1024 * 1024, 0, True
    while size < target:
        wrpcap(path, background(clock, 200), append=not first)
        first = False
        size = os.path.getsize(path)
    return path


if __name__ == "__main__":
    main()
