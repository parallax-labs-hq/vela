#!/bin/bash
# vela-zone.sh: move this lab device into a lab zone (a VLAN subnet) and back.
# Installed by vela-setup as the command vela-zone. Guide: docs/range-tools.md.
#
#   sudo vela-zone 4                    10.44.4.<its number>/24, gateway 10.44.4.1
#   sudo vela-zone 30 --gateway 10.44.30.5   a zone whose router is not .1
#   sudo vela-zone 0                    back home: 10.44.0.<its number>/24, no gateway
#   vela-zone                           show the zone it is in now
#
# The device keeps its last number in every zone (docs/station-builds.md
# section 2): ep-01 is .61 in zone 0, 10.44.4.61 in zone 4. Zone Z is the
# subnet 10.44.Z.0/24; the router side (VLAN Z*10 on rsw-01 or sw-01) is
# the lab's own job, not this tool's.
#
# Options:
#   --gateway A    the zone's router (default 10.44.Z.1; zone 0 never has one)
#   --profile P    the NetworkManager profile to change (default vela-lab, the
#                  wired lab port). A Wi-Fi endpoint names its Wi-Fi profile
#   --dry-run      print what would change and change nothing
#
# Only addresses in 10.44.0.0/16 are ever set. A gateway inside the lab range
# gives no route anywhere else: the lab stays closed, and on sen-RT the
# red-team guard still drops everything outside 10.44.0.0/16.
# Status: written 2026-12-15, NOT yet run on lab gear.
set -euo pipefail

ROLEFILE=/etc/vela/lab-role ZONEFILE=/etc/vela/zone
ZONE="" GW="" PROFILE="" DRY=no
die() { printf 'vela-zone: %s\n' "$*" >&2; exit 1; }
recorded() { [[ -r "$1" ]] && grep -E "^$2=" "$1" | tail -1 | cut -d= -f2- || true; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --gateway) GW="${2:-}"; shift 2 ;;
    --profile) PROFILE="${2:-}"; shift 2 ;;
    --dry-run) DRY=yes; shift ;;
    -h|--help) sed -n 2,24p "$0"; exit 0 ;;
    --flat|home) ZONE=0; shift ;;
    -*) die "unknown option $1 (see --help)" ;;
    *) [[ -z "$ZONE" ]] || die "give one zone number"; ZONE="$1"; shift ;;
  esac
done

HOME_ADDR=$(recorded "$ROLEFILE" ADDRESS)
NAME=$(recorded "$ROLEFILE" NAME)
[[ -n "$HOME_ADDR" ]] || die "no role record in $ROLEFILE. Provision this device first: sudo vela-setup --name ep-01"
LAST=${HOME_ADDR##*.}
NOW_ZONE=$(recorded "$ZONEFILE" ZONE); NOW_ZONE=${NOW_ZONE:-0}
[[ -n "$PROFILE" ]] || PROFILE=$(recorded "$ZONEFILE" PROFILE)
[[ -n "$PROFILE" ]] || PROFILE=vela-lab

if [[ -z "$ZONE" ]]; then
  if [[ "$NOW_ZONE" == 0 ]]; then echo "$NAME is in zone 0 (home): $HOME_ADDR/24, no gateway."
  else echo "$NAME is in zone $NOW_ZONE: $(recorded "$ZONEFILE" ADDRESS)/24, gateway $(recorded "$ZONEFILE" GATEWAY) (profile $PROFILE). Back home: sudo vela-zone 0"; fi
  exit 0
fi

[[ "$ZONE" =~ ^[0-9]{1,3}$ ]] && (( 10#$ZONE <= 254 )) || die "the zone is a number from 0 to 254 (got '$ZONE')."
ZONE=$((10#$ZONE))
[[ $EUID -eq 0 || "$DRY" == yes ]] || die "run with sudo (sudo vela-zone $ZONE)."
command -v nmcli >/dev/null && systemctl is-active --quiet NetworkManager \
  || die "NetworkManager is not running. vela-zone changes NetworkManager profiles only (Raspberry Pi OS and Debian with a desktop use it)."
nmcli -t -g connection.id con show "$PROFILE" >/dev/null 2>&1 || die "no NetworkManager profile named $PROFILE (nmcli con show lists them)."

ADDR="10.44.$ZONE.$LAST"
if [[ "$ZONE" == 0 ]]; then
  [[ -z "$GW" ]] || die "zone 0 has no gateway (the lab rule). Leave out --gateway."
  ADDR="$HOME_ADDR"
else
  [[ -n "$GW" ]] || GW="10.44.$ZONE.1"
  [[ "$GW" =~ ^10\.44\.$ZONE\.([0-9]{1,3})$ ]] && (( BASH_REMATCH[1] >= 1 && BASH_REMATCH[1] <= 254 )) \
    || die "the gateway must be in zone $ZONE (10.44.$ZONE.1 ... 10.44.$ZONE.254); got '$GW'."
  [[ "$GW" != "$ADDR" ]] || die "the gateway $GW is this device's own address."
fi

echo "$NAME: zone $NOW_ZONE -> zone $ZONE on profile $PROFILE"
echo "  address $ADDR/24, $([[ -n "$GW" ]] && echo "gateway $GW" || echo "no gateway"), no DNS"
[[ "$DRY" == yes ]] && { echo "(dry run: nothing changed)"; exit 0; }

nmcli con modify "$PROFILE" ipv4.method manual ipv4.addresses "$ADDR/24" ipv4.gateway "${GW}" \
  ipv4.dns "" ipv4.ignore-auto-dns yes ipv4.never-default "$([[ -n "$GW" ]] && echo no || echo yes)"
if [[ "$ZONE" == 0 ]]; then
  rm -f "$ZONEFILE"
else
  mkdir -p /etc/vela
  cat > "$ZONEFILE" <<EOF
# Written by vela-zone. vela-check reads it. Back home: sudo vela-zone 0
ZONE=$ZONE
ADDRESS=$ADDR
GATEWAY=$GW
PROFILE=$PROFILE
SINCE=$(date -u +%Y-%m-%dT%H:%MZ)
EOF
fi
logger -t vela-zone "zone $NOW_ZONE -> $ZONE ($ADDR, gateway ${GW:-none}) by ${SUDO_USER:-root}" 2>/dev/null || true

# Animus (on an endpoint) serves its store on the lab address.
if [[ -f /etc/vela/animus.env ]] && grep -q '^VELA_STORE_BIND=' /etc/vela/animus.env; then
  sed -i "s|^VELA_STORE_BIND=.*|VELA_STORE_BIND=$ADDR|" /etc/vela/animus.env
  systemctl is-active --quiet vela-animus 2>/dev/null && echo "  NOTE Animus is running: restart it to use the new address (sudo systemctl restart vela-animus)"
fi

dev=$(nmcli -t -g GENERAL.DEVICES con show "$PROFILE" 2>/dev/null || true)
ifn=$(nmcli -t -g connection.interface-name con show "$PROFILE" 2>/dev/null || true)
if [[ -n "$dev" ]] || [[ -n "$ifn" && "$(cat "/sys/class/net/$ifn/carrier" 2>/dev/null)" == 1 ]]; then
  nmcli con up "$PROFILE" >/dev/null && echo "  OK   $PROFILE is up with $ADDR" || echo "  NOTE $PROFILE did not come up; sudo vela-check shows why"
else
  echo "  NOTE $PROFILE is not connected now; it starts with the new address when it connects"
fi
if [[ -n "$GW" ]]; then
  ping -c 1 -W 2 "$GW" >/dev/null 2>&1 && echo "  OK   gateway $GW answers" \
    || echo "  NOTE gateway $GW does not answer yet (the zone's VLAN and router address must exist on the switch and router)"
fi
echo "Done. Check: sudo vela-check$([[ "$ZONE" != 0 ]] && echo "   Back home: sudo vela-zone 0")"
