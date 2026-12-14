#!/usr/bin/env python3
"""
vela-guard: decide whether a sensor may capture, using the same rules as
vela-sensor.sh, in Python standard library only (no `ip` command needed), so
every sensor image (Suricata, Zeek, later ones) enforces one policy.

  python3 vela_guard.py            exit 0 and print the decision, or exit 2 and print why not

Reads VELA_MODE, VELA_TEST_SOURCE, VELA_CAPTURE_IFACE, VELA_UPLINK_IFACE,
VELA_LIVE_ACK, VELA_LAB_GATEWAY. Prints one of:
  files                 TEST, read synthetic pcaps (no interface at all)
  iface <name>          capture this interface (TEST test link, or LIVE lab interface)

Policy (hard rule 1):
  TEST + files : always allowed, no interface.
  TEST + veth  : only a vela-test* veth with no address and no bridge.
  TEST + sandbox: only a vela-sbx* bridge with no host address (Phase 4 prototype).
  LIVE         : needs VELA_LIVE_ACK=lab-network-only, never the test link,
                 never the uplink, never the interface carrying the default
                 route unless VELA_LAB_GATEWAY=yes.
  ANIMUS       : always refused. Animus watches one computer, never a network.
"""
import array
import fcntl
import os
import socket
import struct
import sys

SYS_NET = os.environ.get("VELA_GUARD_SYS_NET", "/sys/class/net")
PROC_NET = os.environ.get("VELA_GUARD_PROC_NET", "/proc/net")


class Refuse(Exception):
    pass


def _ioctl_driver(iface):
    """Driver name via ethtool ioctl (veth, r8169, ...). None if unknown."""
    SIOCETHTOOL, ETHTOOL_GDRVINFO = 0x8946, 0x00000003
    buf = array.array("B", struct.pack("I", ETHTOOL_GDRVINFO) + b"\0" * 192)
    addr, _ = buf.buffer_info()
    ifreq = struct.pack("16sP", iface.encode()[:15], addr)
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            fcntl.ioctl(s.fileno(), SIOCETHTOOL, ifreq)
    except OSError:
        return None
    return bytes(buf[4:36]).split(b"\0", 1)[0].decode() or None


def iface_kind(iface):
    """'veth' for a veth pair end, else the driver name or 'physical'."""
    override = os.path.join(SYS_NET, iface, "vela_kind")   # tests only
    if os.path.exists(override):
        return open(override).read().strip()
    return _ioctl_driver(iface) or "physical"


def iface_exists(iface):
    return os.path.isdir(os.path.join(SYS_NET, iface))


def iface_master(iface):
    m = os.path.join(SYS_NET, iface, "master")
    return os.path.basename(os.path.realpath(m)) if os.path.exists(m) else ""


def iface_has_addr(iface):
    override = os.path.join(SYS_NET, iface, "vela_addr")   # tests only
    if os.path.exists(override):
        return open(override).read().strip() == "yes"
    try:   # IPv4
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            fcntl.ioctl(s.fileno(), 0x8915, struct.pack("256s", iface.encode()[:15]))   # SIOCGIFADDR
            return True
    except OSError:
        pass
    try:   # IPv6
        with open(os.path.join(PROC_NET, "if_inet6")) as f:
            return any(line.split()[-1] == iface for line in f if line.strip())
    except OSError:
        return False


def default_route_ifaces():
    out = set()
    try:
        with open(os.path.join(PROC_NET, "route")) as f:
            next(f, None)
            for line in f:
                p = line.split()
                if len(p) > 2 and p[1] == "00000000":
                    out.add(p[0])
    except OSError:
        pass
    return out


def _sandbox(iface):
    """Phase 4 prototype: the sealed RED sandbox bridge (compose profile "sandbox").
    Must be a vela-sbx* bridge with no address on the host, so nothing routes in or out."""
    if not iface.startswith("vela-sbx"):
        raise Refuse("sandbox capture must use a vela-sbx* bridge, got '%s'" % iface)
    if not iface_exists(iface):
        raise Refuse("interface %s not found (start the sandbox profile first)" % iface)
    kind = iface_kind(iface)
    if kind != "bridge":
        raise Refuse("%s is '%s', not the sandbox bridge" % (iface, kind))
    if iface_master(iface):
        raise Refuse("%s is attached to %s" % (iface, iface_master(iface)))
    if iface_has_addr(iface):
        raise Refuse("%s has an IP address; the sandbox bridge must have none (no way in or out)" % iface)
    return "iface " + iface


def decide(env):
    mode = env.get("VELA_MODE", "TEST").upper()
    source = env.get("VELA_TEST_SOURCE", "files") or "files"
    iface = env.get("VELA_CAPTURE_IFACE", "")
    if mode == "ANIMUS":
        raise Refuse("ANIMUS watches one computer and never captures network traffic (SPEC section 3). "
                     "Network sensors do not run in ANIMUS; use the host sensor, detego/host/vela_host.py.")
    if mode == "TEST":
        if source == "files":
            return "files"
        if source == "sandbox":
            return _sandbox(iface or "vela-sbx0")
        if source != "veth":
            raise Refuse("unknown VELA_TEST_SOURCE '%s' (files, veth or sandbox)" % source)
        iface = iface or "vela-test0"
        if not iface.startswith("vela-test"):
            raise Refuse("TEST capture must use a vela-test* interface, got '%s'" % iface)
        if not iface_exists(iface):
            raise Refuse("interface %s not found (run scripts/vela-test-link.sh up)" % iface)
        kind = iface_kind(iface)
        if kind != "veth":
            raise Refuse("%s is '%s', not a veth" % (iface, kind))
        if iface_master(iface):
            raise Refuse("%s is attached to bridge %s" % (iface, iface_master(iface)))
        if iface_has_addr(iface):
            raise Refuse("%s has an IP address; the test link must have none" % iface)
        return "iface " + iface
    if mode == "LIVE":
        if not iface:
            raise Refuse("LIVE needs VELA_CAPTURE_IFACE (the lab network interface)")
        if env.get("VELA_LIVE_ACK", "") != "lab-network-only":
            raise Refuse("LIVE needs VELA_LIVE_ACK=lab-network-only. Set it only on a network Parallax Labs controls, "
                         "with admin sign-off (docs/classroom-use.md).")
        if iface.startswith("vela-test"):
            raise Refuse("LIVE cannot use the test link")
        if env.get("VELA_UPLINK_IFACE") and iface == env["VELA_UPLINK_IFACE"]:
            raise Refuse("%s is the uplink. LIVE never captures the uplink (hard rule 1)." % iface)
        if not iface_exists(iface):
            raise Refuse("interface %s not found" % iface)
        if iface in default_route_ifaces() and env.get("VELA_LAB_GATEWAY", "no") != "yes":
            raise Refuse("%s carries the default route, so it looks like an uplink. LIVE captures only the lab network "
                         "(hard rule 1). If this station is wired to the lab router you control, set VELA_LAB_GATEWAY=yes." % iface)
        return "iface " + iface
    raise Refuse("VELA_MODE must be TEST or LIVE")


def main():
    try:
        print(decide(os.environ))
    except Refuse as e:
        print("vela-guard: REFUSING: %s" % e, file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
