#!/usr/bin/env python3
"""
vela-pcap (Instruo): a small packet browser for teaching, standard library only.

Reads classic pcap files (the format tcpdump and Scapy write) and decodes the
layers students meet first: Ethernet, IPv4, TCP, UDP, ICMP, DNS questions and
the first line of HTTP requests and responses. Anything else shows as raw bytes.
pcapng files: open them in Wireshark (link in the UI) for now.

  python3 vela_pcap.py FILE.pcap            one summary line per packet
  python3 vela_pcap.py FILE.pcap 12         layers and hex of packet 12

Pi 5 cost: reads the file on request; memory grows with the number of packets
shown (the API pages 500 at a time).
"""
import socket
import struct
import sys

TCP_FLAGS = [(0x01, "FIN"), (0x02, "SYN"), (0x04, "RST"), (0x08, "PSH"), (0x10, "ACK"), (0x20, "URG")]
HTTP_STARTS = (b"GET ", b"POST ", b"PUT ", b"HEAD ", b"DELETE ", b"OPTIONS ", b"PATCH ", b"HTTP/1.")


class PcapError(Exception):
    pass


def read_packets(path, limit=None, offset=0):
    """Yield (index, timestamp, raw bytes, original length)."""
    with open(path, "rb") as f:
        head = f.read(24)
        if len(head) < 24:
            raise PcapError("not a pcap file (too short)")
        magic = head[:4]
        if magic == b"\x0a\x0d\x0d\x0a":
            raise PcapError("pcapng file: open it in Wireshark")
        order = {b"\xd4\xc3\xb2\xa1": ("<", 1e-6), b"\xa1\xb2\xc3\xd4": (">", 1e-6),
                 b"\x4d\x3c\xb2\xa1": ("<", 1e-9), b"\xa1\xb2\x3c\x4d": (">", 1e-9)}.get(magic)
        if not order:
            raise PcapError("not a pcap file")
        end, scale = order
        linktype = struct.unpack(end + "I", head[20:24])[0]
        if linktype != 1:
            raise PcapError("link type %d not supported (Ethernet only)" % linktype)
        i = 0
        while True:
            rec = f.read(16)
            if len(rec) < 16:
                return
            sec, frac, incl, orig = struct.unpack(end + "IIII", rec)
            if incl > 262144:
                raise PcapError("corrupt record at packet %d" % (i + 1))
            data = f.read(incl)
            i += 1
            if i <= offset:
                continue
            yield i, sec + frac * scale, data, orig
            if limit and i >= offset + limit:
                return


def _dns_name(buf, pos, depth=0):
    labels = []
    while pos < len(buf) and depth < 10:
        n = buf[pos]
        if n == 0:
            return ".".join(labels), pos + 1
        if n & 0xC0 == 0xC0:
            ptr = struct.unpack("!H", buf[pos:pos + 2])[0] & 0x3FFF
            name, _ = _dns_name(buf, ptr, depth + 1)
            return ".".join(labels + ([name] if name else [])), pos + 2
        labels.append(buf[pos + 1:pos + 1 + n].decode("ascii", "replace"))
        pos += 1 + n
    return ".".join(labels), pos


def decode(data):
    """Return (layers list, summary dict)."""
    layers, s = [], {"proto": "ETH", "src": "", "dst": "", "info": ""}
    if len(data) < 14:
        return [{"layer": "Raw", "fields": {"bytes": len(data)}}], s
    dmac, smac = data[0:6], data[6:12]
    etype = struct.unpack("!H", data[12:14])[0]
    mac = lambda b: ":".join("%02x" % x for x in b)
    layers.append({"layer": "Ethernet", "fields": {"source MAC": mac(smac), "destination MAC": mac(dmac), "type": "0x%04x" % etype}})
    s.update(src=mac(smac), dst=mac(dmac))
    p = data[14:]
    if etype == 0x0806:
        s.update(proto="ARP", info="ARP")
        layers.append({"layer": "ARP", "fields": {"bytes": len(p)}})
        return layers, s
    if etype != 0x0800 or len(p) < 20:
        s["info"] = "ethertype 0x%04x" % etype
        return layers, s
    ihl = (p[0] & 0x0F) * 4
    proto, src, dst = p[9], socket.inet_ntoa(p[12:16]), socket.inet_ntoa(p[16:20])
    total = struct.unpack("!H", p[2:4])[0]
    layers.append({"layer": "IPv4", "fields": {"source": src, "destination": dst, "TTL": p[8], "protocol": proto, "total length": total}})
    s.update(src=src, dst=dst, proto="IPv4")
    t = p[ihl:]
    if proto == 6 and len(t) >= 20:
        sp, dp, seq, ack = struct.unpack("!HHII", t[:12])
        off, flags = (t[12] >> 4) * 4, t[13]
        names = [n for b, n in TCP_FLAGS if flags & b]
        payload = t[off:]
        layers.append({"layer": "TCP", "fields": {"source port": sp, "destination port": dp, "flags": ",".join(names) or "-",
                                                   "seq": seq, "ack": ack, "payload bytes": len(payload)}})
        s.update(src="%s:%d" % (src, sp), dst="%s:%d" % (dst, dp), proto="TCP", info="[%s] seq=%d" % (",".join(names), seq))
        if payload.startswith(HTTP_STARTS):
            line = payload.split(b"\r\n", 1)[0].decode("ascii", "replace")[:200]
            host = ""
            for h in payload.split(b"\r\n")[1:12]:
                if h.lower().startswith(b"host:"):
                    host = h[5:].strip().decode("ascii", "replace")
            layers.append({"layer": "HTTP", "fields": {"first line": line, "host": host}})
            s.update(proto="HTTP", info=line + ((" (" + host + ")") if host else ""))
        elif payload.startswith(b"SSH-"):
            line = payload.split(b"\r\n", 1)[0].decode("ascii", "replace")[:120]
            layers.append({"layer": "SSH", "fields": {"banner": line}})
            s.update(proto="SSH", info=line)
        elif payload:
            layers.append({"layer": "Data", "fields": {"bytes": len(payload)}})
    elif proto == 17 and len(t) >= 8:
        sp, dp, ln = struct.unpack("!HHH", t[:6])
        layers.append({"layer": "UDP", "fields": {"source port": sp, "destination port": dp, "length": ln}})
        s.update(src="%s:%d" % (src, sp), dst="%s:%d" % (dst, dp), proto="UDP", info="len=%d" % ln)
        d = t[8:]
        if (sp == 53 or dp == 53) and len(d) >= 12:
            tid, fl, qd, an = struct.unpack("!HHHH", d[:8])
            name, _ = _dns_name(d, 12) if qd else ("", 0)
            kind = "response" if fl & 0x8000 else "query"
            layers.append({"layer": "DNS", "fields": {"id": tid, "type": kind, "question": name, "answers": an}})
            s.update(proto="DNS", info="%s %s%s" % (kind, name, (" (%d answers)" % an) if kind == "response" else ""))
    elif proto == 1 and len(t) >= 4:
        typ, code = t[0], t[1]
        label = {0: "echo reply", 8: "echo request", 3: "unreachable", 11: "time exceeded"}.get(typ, "type %d" % typ)
        layers.append({"layer": "ICMP", "fields": {"type": typ, "code": code, "meaning": label}})
        s.update(proto="ICMP", info=label)
    return layers, s


def hexdump(data, width=16):
    out = []
    for i in range(0, len(data), width):
        chunk = data[i:i + width]
        out.append("%04x  %-*s  %s" % (i, width * 3, " ".join("%02x" % b for b in chunk),
                                       "".join(chr(b) if 32 <= b < 127 else "." for b in chunk)))
    return "\n".join(out)


def summary(path, offset=0, limit=500):
    rows, first = [], None
    for i, ts, data, orig in read_packets(path, limit, offset):
        first = first if first is not None else ts
        _, s = decode(data)
        rows.append(dict(s, n=i, t=round(ts, 6), length=orig))
    return rows


def packet(path, n):
    for i, ts, data, orig in read_packets(path, 1, n - 1):
        layers, s = decode(data)
        return {"n": i, "t": ts, "length": orig, "summary": s, "layers": layers, "hex": hexdump(data[:2048])}
    return None


if __name__ == "__main__":
    if len(sys.argv) == 3:
        import json
        print(json.dumps(packet(sys.argv[1], int(sys.argv[2])), indent=2))
    else:
        for r in summary(sys.argv[1]):
            print("%5d %-8s %-22s -> %-22s %s" % (r["n"], r["proto"], r["src"], r["dst"], r["info"]))
