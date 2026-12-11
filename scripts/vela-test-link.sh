#!/bin/bash
# vela-test-link.sh: create or remove the isolated TEST link used for benchmarks.
#
#   sudo scripts/vela-test-link.sh up      create vela-test0-tx -> vela-test0
#   sudo scripts/vela-test-link.sh down    remove it
#   sudo scripts/vela-test-link.sh status  show it
#
# The link is a veth pair: two virtual network cards joined by a virtual cable,
# inside this computer only. Replay sends synthetic packets into vela-test0-tx,
# Suricata captures them on vela-test0. The pair gets NO IP address, NO bridge
# and NO IPv6, so nothing on it can reach any real network. The sensor and the
# replay container both refuse to run if any of that changes.
set -euo pipefail
A=vela-test0
B=vela-test0-tx

need_root() { [[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 1; }; }

case "${1:-status}" in
  up)
    need_root
    if ! ip link show "$A" >/dev/null 2>&1; then
      ip link add "$A" type veth peer name "$B"
    fi
    for i in "$A" "$B"; do
      sysctl -qw "net.ipv6.conf.$i.disable_ipv6=1"
      ip addr flush dev "$i"
      ip link set "$i" nomaster 2>/dev/null || true
      ip link set "$i" up
    done
    # Large enough for jumbo-free replays; keeps tcpreplay from failing on 1514-byte frames.
    ip link set "$A" mtu 1500; ip link set "$B" mtu 1500
    echo "Test link up: $B -> $A (no address, no bridge, no IPv6)."
    ;;
  down)
    need_root
    ip link del "$A" 2>/dev/null && echo "Test link removed." || echo "Test link was not there."
    ;;
  status)
    ip -br link show "$A" 2>/dev/null || echo "Test link is down (not created)."
    ip -br addr show "$A" 2>/dev/null || true
    ;;
  *) echo "usage: $0 up|down|status" >&2; exit 1 ;;
esac
