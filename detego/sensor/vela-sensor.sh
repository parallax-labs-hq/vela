#!/bin/bash
# vela-sensor: start Suricata only in a way the hard rules allow.
#
#   TEST + files : read synthetic pcaps from the inbox. No network interface at all.
#   TEST + veth  : capture on vela-test0 (one end of a local veth pair, no address, no bridge).
#   LIVE         : capture on the lab interface parallax controls, after an explicit
#                  acknowledgement, never on the uplink.
#
# Anything else: refuse and exit. Safety does not depend on the UI.
set -euo pipefail

MODE="${VELA_MODE:-TEST}"
SOURCE="${VELA_TEST_SOURCE:-files}"
INBOX="${VELA_PCAP_INBOX:-/var/lib/vela/pcap-inbox}"
LOCAL_RULES=/opt/vela/rules/vela-local.rules
RULES_OUT=/var/lib/suricata/rules/suricata.rules
BUNDLE_RULES=/opt/vela-bundle/rules/suricata.rules   # ET Open, prepared at home by make-offline-bundle

refuse() { echo "vela-sensor: REFUSING: $*" >&2; exit 2; }

iface_info() { ip -d -j link show "$1" 2>/dev/null | python3 -c 'import json,sys; d=json.load(sys.stdin)[0]; print(d.get("linkinfo",{}).get("info_kind","physical"), d.get("master",""))'; }
iface_has_addr() { ip -j addr show "$1" | python3 -c 'import json,sys; print("yes" if json.load(sys.stdin)[0].get("addr_info") else "no")'; }

# ---- rules: ET Open + Vela teaching rules -------------------------------------
mkdir -p /var/lib/suricata/rules
update_rules() {
  if [[ "${VELA_RULES_ONLINE:-yes}" != "yes" && -s "$BUNDLE_RULES" ]]; then
    echo "vela-sensor: using ET Open rules from the offline bundle"
    cat "$BUNDLE_RULES" "$LOCAL_RULES" > "$RULES_OUT" && return 0
  fi
  if [[ "${VELA_RULES_ONLINE:-yes}" == "yes" ]] && timeout 120 suricata-update --no-test --local "$LOCAL_RULES" -q; then return 0; fi
  suricata-update --no-test --offline --local "$LOCAL_RULES" -q 2>/dev/null && [[ -s "$RULES_OUT" ]] && return 0
  if [[ -s "$BUNDLE_RULES" ]]; then cat "$BUNDLE_RULES" "$LOCAL_RULES" > "$RULES_OUT" && return 0; fi
  echo "vela-sensor: no ET Open rules available (offline?). Using Vela teaching rules only." >&2
  cp "$LOCAL_RULES" "$RULES_OUT"
}
update_rules || cp "$LOCAL_RULES" "$RULES_OUT"
echo "vela-sensor: $(grep -c '^alert' "$RULES_OUT" || true) rules loaded"

HOME_NET="${VELA_HOME_NET:-[192.0.2.0/24,198.51.100.0/24,203.0.113.0/24,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16]}"
COMMON=(-l /var/log/suricata -S "$RULES_OUT" --set "vars.address-groups.HOME_NET=$HOME_NET" -k none)

case "$MODE" in
  TEST)
    if [[ "$SOURCE" == "files" ]]; then
      mkdir -p "$INBOX"
      echo "vela-sensor: TEST mode, reading synthetic pcaps from $INBOX (no network capture)"
      exec /docker-entrypoint.sh "${COMMON[@]}" -r "$INBOX" --pcap-file-continuous --pcap-file-delete
    elif [[ "$SOURCE" == "veth" ]]; then
      IF="${VELA_CAPTURE_IFACE:-vela-test0}"
      [[ "$IF" == vela-test* ]] || refuse "TEST capture must use a vela-test* interface, got '$IF'"
      read -r kind master < <(iface_info "$IF") || refuse "interface $IF not found (run scripts/vela-test-link.sh up)"
      [[ "$kind" == "veth" ]] || refuse "$IF is '$kind', not a veth"
      [[ -z "$master" ]] || refuse "$IF is attached to bridge $master"
      [[ "$(iface_has_addr "$IF")" == "no" ]] || refuse "$IF has an IP address; the test link must have none"
      echo "vela-sensor: TEST mode, capturing the isolated test link $IF"
      exec /docker-entrypoint.sh "${COMMON[@]}" -i "$IF"
    elif [[ "$SOURCE" == "sandbox" ]]; then
      # Phase 4 prototype: watch the sealed RED sandbox bridge (compose profile "sandbox").
      IF="${VELA_CAPTURE_IFACE:-vela-sbx0}"
      [[ "$IF" == vela-sbx* ]] || refuse "sandbox capture must use a vela-sbx* bridge, got '$IF'"
      read -r kind master < <(iface_info "$IF") || refuse "interface $IF not found (start the sandbox profile first)"
      [[ "$kind" == "bridge" ]] || refuse "$IF is '$kind', not the sandbox bridge"
      [[ -z "$master" ]] || refuse "$IF is attached to $master"
      [[ "$(iface_has_addr "$IF")" == "no" ]] || refuse "$IF has an IP address; the sandbox bridge must have none (no way in or out)"
      echo "vela-sensor: TEST mode, capturing the sealed sandbox bridge $IF"
      exec /docker-entrypoint.sh "${COMMON[@]}" -i "$IF"
    else
      refuse "unknown VELA_TEST_SOURCE '$SOURCE' (files, veth or sandbox)"
    fi
    ;;
  LIVE)
    IF="${VELA_CAPTURE_IFACE:-}"
    [[ -n "$IF" ]] || refuse "LIVE needs VELA_CAPTURE_IFACE (the lab network interface)"
    [[ "${VELA_LIVE_ACK:-}" == "lab-network-only" ]] || refuse "LIVE needs VELA_LIVE_ACK=lab-network-only. Set it only on a network Parallax Labs controls, with admin sign-off (docs/classroom-use.md)."
    [[ "$IF" != vela-test* ]] || refuse "LIVE cannot use the test link"
    [[ -z "${VELA_UPLINK_IFACE:-}" || "$IF" != "$VELA_UPLINK_IFACE" ]] || refuse "$IF is the uplink. LIVE never captures the uplink (hard rule 1)."
    iface_info "$IF" >/dev/null || refuse "interface $IF not found"
    # Second guard: the interface that carries the default route is the way out
    # to the internet (hotspot or school), so it is the uplink whatever its name.
    # Exception: a wired sensor whose default gateway IS the lab router (rtr-01)
    # sets VELA_LAB_GATEWAY=yes. Only true when that router is on a network
    # Parallax Labs controls; the router's own uplink is never captured.
    if ip route show default 2>/dev/null | grep -qw "dev $IF" && [[ "${VELA_LAB_GATEWAY:-no}" != "yes" ]]; then
      refuse "$IF carries the default route, so it looks like an uplink. LIVE captures only the lab network (hard rule 1). If this sensor is wired to the lab router you control, set VELA_LAB_GATEWAY=yes."
    fi
    echo "vela-sensor: LIVE mode on lab interface $IF"
    # ARP-poisoning watch, next to Suricata (correlates MAC->IP, which a
    # signature cannot). LIVE only; never fatal if it cannot start.
    if [[ "${VELA_ARPWATCH:-yes}" == "yes" && -f /opt/vela/vela_arpwatch.py ]] && command -v python3 >/dev/null; then
      VELA_MODE=LIVE VELA_CAPTURE_IFACE="$IF" python3 /opt/vela/vela_arpwatch.py &
      echo "vela-sensor: vela-arpwatch started (pid $!)"
    fi
    exec /docker-entrypoint.sh "${COMMON[@]}" -i "$IF"
    ;;
  ANIMUS) refuse "ANIMUS watches one computer and never captures network traffic (SPEC section 3). Use the host sensor, detego/host/vela_host.py." ;;
  *) refuse "VELA_MODE must be TEST or LIVE" ;;
esac
