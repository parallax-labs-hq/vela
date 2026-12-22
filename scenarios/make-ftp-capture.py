#!/usr/bin/env python3
"""make-ftp-capture.py: build the synthetic FTP capture for AP Networking
Campaign 10 (Read the wire), Phase 2. It writes a pcap of a MADE-UP plain-FTP
session on the closed lab network: a login (so the username and password show
in clear text) and a small file transfer over a passive-mode data connection
(so the file's contents show too). Students open it in Wireshark and see why
plain FTP is unsafe.

Everything here is invented for teaching: lab addresses in 10.44.0.0/16
(docs/range-builds.md), documentation MAC addresses 00:00:5E:00:53:xx
(RFC 7042), a made-up account and a made-up file. No real data (hard rule 3).

Pure standard library, so it reproduces on any lab machine with no packages:

    python3 scenarios/make-ftp-capture.py

Writes scenarios/pcaps/synthetic/apnet-p10-ftp.pcap. Run with -I if you run it
from an untrusted directory. Status: written 2026-12-22.
"""
import os, struct, sys

CLIENT_IP, SERVER_IP = "10.44.0.91", "10.44.0.62"      # ops-01, ep-02 (lab)
CLIENT_MAC = bytes.fromhex("00005E005301")             # RFC 7042 documentation range
SERVER_MAC = bytes.fromhex("00005E005302")
CTRL_CPORT, CTRL_SPORT = 49200, 21                     # control channel
DATA_CPORT, DATA_SPORT = 49201, 50000                  # passive data channel (227 below)
PASSWORD = "tide-kelp-42"                               # made up, the teaching point
FILE_BODY = (b"Case GG-0412 (made up). 14:05 the G&G Shop stopped answering. "
             b"14:15 it came back.\n")

packets = []   # (seconds, byte_frame)
_clock = [1_767_600_000.0]   # a fixed, made-up capture time


def checksum(data: bytes) -> int:
    if len(data) % 2:
        data += b"\x00"
    s = sum(struct.unpack("!%dH" % (len(data) // 2), data))
    s = (s >> 16) + (s & 0xFFFF)
    s += s >> 16
    return (~s) & 0xFFFF


def ipv4(src, dst, payload):
    hdr = struct.pack("!BBHHHBBH4s4s", 0x45, 0, 20 + len(payload), 0, 0x4000,
                      64, 6, 0, _ip(src), _ip(dst))
    hdr = hdr[:10] + struct.pack("!H", checksum(hdr)) + hdr[12:]
    return hdr + payload


def _ip(a):
    return bytes(int(x) for x in a.split("."))


def tcp(src, dst, sport, dport, seq, ack, flags, payload=b""):
    off = (5 << 4)
    hdr = struct.pack("!HHIIBBHHH", sport, dport, seq, ack, off, flags, 65535, 0, 0)
    pseudo = _ip(src) + _ip(dst) + struct.pack("!BBH", 0, 6, len(hdr) + len(payload))
    csum = checksum(pseudo + hdr + payload)
    hdr = hdr[:16] + struct.pack("!H", csum) + hdr[18:]
    return hdr + payload


def eth(smac, dmac, payload):
    return dmac + smac + b"\x08\x00" + payload


def emit(from_client, seq, ack, flags, payload=b""):
    if from_client:
        frame = eth(CLIENT_MAC, SERVER_MAC,
                    ipv4(CLIENT_IP, SERVER_IP, tcp(CLIENT_IP, SERVER_IP, _sp[0], _dp[0], seq, ack, flags, payload)))
    else:
        frame = eth(SERVER_MAC, CLIENT_MAC,
                    ipv4(SERVER_IP, CLIENT_IP, tcp(SERVER_IP, CLIENT_IP, _dp[0], _sp[0], seq, ack, flags, payload)))
    _clock[0] += 0.0012
    packets.append((_clock[0], frame))


FIN, SYN, RST, PSH, ACK = 0x01, 0x02, 0x04, 0x08, 0x10
_sp = [CTRL_CPORT]   # current client port / server port for emit()
_dp = [CTRL_SPORT]


class Conn:
    """A tiny TCP state machine: handshake, data each way, teardown."""
    def __init__(self, cport, sport, cseq=1000, sseq=5000):
        self.cport, self.sport = cport, sport
        self.cseq, self.sseq = cseq, sseq

    def _use(self):
        _sp[0], _dp[0] = self.cport, self.sport

    def handshake(self):
        self._use()
        emit(True, self.cseq, 0, SYN); self.cseq += 1
        emit(False, self.sseq, self.cseq, SYN | ACK); self.sseq += 1
        emit(True, self.cseq, self.sseq, ACK)

    def send(self, from_client, data):
        self._use()
        if from_client:
            emit(True, self.cseq, self.sseq, PSH | ACK, data); self.cseq += len(data)
            emit(False, self.sseq, self.cseq, ACK)
        else:
            emit(False, self.sseq, self.cseq, PSH | ACK, data); self.sseq += len(data)
            emit(True, self.cseq, self.sseq, ACK)

    def close(self):
        self._use()
        emit(True, self.cseq, self.sseq, FIN | ACK); self.cseq += 1
        emit(False, self.sseq, self.cseq, FIN | ACK); self.sseq += 1
        emit(True, self.cseq, self.sseq, ACK)


def main():
    ctrl = Conn(CTRL_CPORT, CTRL_SPORT)
    ctrl.handshake()
    ctrl.send(False, b"220 Glitch & Grind practice FTP (vela-lab). Authorized lab use only.\r\n")
    ctrl.send(True, b"USER analyst\r\n")
    ctrl.send(False, b"331 Password required for analyst.\r\n")
    ctrl.send(True, ("PASS %s\r\n" % PASSWORD).encode())        # cleartext: the point
    ctrl.send(False, b"230 Login successful.\r\n")
    ctrl.send(True, b"SYST\r\n")
    ctrl.send(False, b"215 UNIX Type: L8\r\n")
    ctrl.send(True, b"TYPE I\r\n")
    ctrl.send(False, b"200 Switching to Binary mode.\r\n")
    ctrl.send(True, b"PASV\r\n")
    p_hi, p_lo = DATA_SPORT >> 8, DATA_SPORT & 0xFF
    ctrl.send(False, ("227 Entering Passive Mode (10,44,0,62,%d,%d).\r\n" % (p_hi, p_lo)).encode())
    ctrl.send(True, b"RETR evidence-GG-0412.txt\r\n")
    ctrl.send(False, b"150 Opening BINARY mode data connection for evidence-GG-0412.txt.\r\n")
    # The passive data connection carries the file in clear text.
    data = Conn(DATA_CPORT, DATA_SPORT, cseq=2000, sseq=7000)
    data.handshake()
    data.send(False, FILE_BODY)
    data.close()
    ctrl.send(False, b"226 Transfer complete.\r\n")
    ctrl.send(True, b"QUIT\r\n")
    ctrl.send(False, b"221 Goodbye.\r\n")
    ctrl.close()

    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "pcaps", "synthetic", "apnet-p10-ftp.pcap")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "wb") as f:
        f.write(struct.pack("!IHHIIII", 0xA1B2C3D4, 2, 4, 0, 0, 262144, 1))   # pcap header, DLT_EN10MB
        for t, frame in packets:
            sec, usec = int(t), int(round((t - int(t)) * 1_000_000))
            f.write(struct.pack("!IIII", sec, usec, len(frame), len(frame)) + frame)
    print("wrote %s (%d packets)" % (out, len(packets)))


if __name__ == "__main__":
    main()
