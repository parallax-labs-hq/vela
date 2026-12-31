#!/bin/bash
# vela-check.sh: confirm a Linux lab device is ready for every Vela lab.
# Read-only: it changes nothing. Guides: docs/setup/provision-*.md (one per role).
#
#   sudo vela-check                 (after vela-setup has run once)
#   sudo bash vela-check.sh --name ep-01
#
# Each line reads PASS, WARN (works, but look at it) or FAIL (fix it), and the
# last line READY or NOT READY. The exit code is the number of FAIL lines.
# Options: --name, --address and --lab-iface as in vela-setup.sh. Without
# them it reads the role vela-setup recorded in /etc/vela/lab-role.
set -uo pipefail

NAME="" ADDRESS="" IFACE="" ACCOUNT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name) NAME="${2:-}"; shift 2 ;;
    --address) ADDRESS="${2:-}"; shift 2 ;;
    --lab-iface) IFACE="${2:-}"; shift 2 ;;
    --account) ACCOUNT="${2:-}"; shift 2 ;;
    -h|--help) sed -n 2,11p "$0"; exit 0 ;;
    *) echo "vela-check: unknown option $1" >&2; exit 1 ;;
  esac
done
FAILS=0 WARNS=0
if [[ -t 1 ]]; then G=$'\e[32m' Y=$'\e[33m' R=$'\e[31m' C=$'\e[36m' N=$'\e[0m'; else G="" Y="" R="" C="" N=""; fi
pass() { printf '%sPASS%s  %s\n' "$G" "$N" "$*"; }
warn() { WARNS=$((WARNS + 1)); printf '%sWARN%s  %s\n' "$Y" "$N" "$*"; }
fail() { FAILS=$((FAILS + 1)); printf '%sFAIL%s  %s\n' "$R" "$N" "$*"; }
section() { printf '\n%s%s%s\n' "$C" "$*" "$N"; }
ROLEFILE=/etc/vela/lab-role
recorded() { [[ -r "$ROLEFILE" ]] && grep -E "^$1=" "$ROLEFILE" | tail -1 | cut -d= -f2- || true; }
ROOT=no; [[ $EUID -eq 0 ]] && ROOT=yes

[[ -n "$NAME" ]] || NAME=$(recorded NAME)
[[ -n "$NAME" ]] || { echo "vela-check: give --name (for example --name ep-01), or run vela-setup first." >&2; exit 1; }
[[ -n "$IFACE" ]] || IFACE=$(recorded LAB_IFACE)
[[ -n "$ACCOUNT" ]] || ACCOUNT=$(recorded ACCOUNT)
[[ -n "$ACCOUNT" || -z "${SUDO_USER:-}" || "${SUDO_USER:-}" == root ]] || ACCOUNT=$SUDO_USER
[[ -n "$ACCOUNT" ]] || ACCOUNT=labadmin

# Role and address from the name, as in vela-setup.sh.
# A lab prefix in front of the role name (smith-ep-01): px- is Parallax Labs'
# demo prefix and adds 100 to the address; any other prefix (1-8 letters
# and digits) only changes the name, never the address.
PX=0 PREFIX="" base="$NAME"
if [[ "${NAME,,}" =~ ^([a-z][a-z0-9]{0,7})-(ep-[0-9]+|sen-[a-z]+[0-9]+|ops-[0-9]+|srv-[0-9]+|vela-01|arx)$ ]]; then
  PREFIX="${BASH_REMATCH[1]}"; base="${NAME#*-}"
  [[ "$PREFIX" == px ]] && PX=100
fi
ROLE="" LAST=0
shopt -s nocasematch
if [[ "$base" =~ ^ep-(0[1-9]|[12][0-9])$ ]]; then ROLE=endpoint; LAST=$((60 + 10#${BASH_REMATCH[1]}))
elif [[ "$base" =~ ^sen-N([1-9]|1[0-9])$ ]]; then ROLE=sensor; LAST=$((20 + BASH_REMATCH[1]))
elif [[ "$base" =~ ^sen-H([12])$ ]]; then ROLE=honeypot; LAST=$((44 + BASH_REMATCH[1]))
elif [[ "$base" =~ ^sen-RT([12])$ ]]; then ROLE=redteam; LAST=$((47 + BASH_REMATCH[1]))
elif [[ "$base" =~ ^ops-0([1-9])$ ]]; then ROLE=ops; LAST=$((90 + BASH_REMATCH[1]))
elif [[ "$base" =~ ^srv-0([1-9])$ ]]; then ROLE=services; LAST=$((10 + BASH_REMATCH[1]))
elif [[ "$base" =~ ^vela-01$ ]]; then LAST=10; [[ "$(recorded BUILD)" =~ ^(capitolium|minerva)$ ]] && ROLE=capitolium || ROLE=server   # minerva: the build's name until 2026-12-22
elif [[ "$base" =~ ^arx$ ]]; then ROLE=server; LAST=10   # old name for vela-01 (Arx build)
fi
shopt -u nocasematch
[[ -n "$ROLE" ]] || { echo "vela-check: '$NAME' is not a role name (ep-01, sen-N1, sen-H1, sen-RT1, ops-01, srv-01, vela-01, optionally with a lab prefix such as px- or smith-)." >&2; exit 1; }
[[ -n "$ADDRESS" ]] || ADDRESS="10.44.0.$((LAST + PX))"
[[ -n "$IFACE" ]] || { [[ -e /sys/class/net/eth0 ]] && IFACE=eth0; }
SERVER="10.44.0.$((10 + PX))" GATEWAY="10.44.0.1"
# A demo cart's router is px-rsw-01 (.101); a demo device on a student range
# has rsw-01 (.1). Either one answering is fine.
GATEWAY_ALT=""; ((PX)) && { GATEWAY="10.44.0.101"; GATEWAY_ALT="10.44.0.1"; }
# A lab may move this device into a zone with vela-zone (docs/range-tools.md):
# then the zone's address and gateway are the expected ones.
ZONE=0 ZONE_GW="" ZONE_NOTE=""
if [[ -r /etc/vela/zone ]]; then
  ZONE=$(grep -E '^ZONE=' /etc/vela/zone | cut -d= -f2); ZONE=${ZONE:-0}
  zp=$(grep -E '^PROFILE=' /etc/vela/zone | cut -d= -f2)
  if [[ "$ZONE" != 0 && -n "$zp" && "$zp" != vela-lab ]]; then
    ZONE_NOTE="profile $zp (not the wired lab port) is in zone $ZONE"; ZONE=0
  fi
  if [[ "$ZONE" != 0 ]]; then
    ADDRESS=$(grep -E '^ADDRESS=' /etc/vela/zone | cut -d= -f2)
    ZONE_GW=$(grep -E '^GATEWAY=' /etc/vela/zone | cut -d= -f2); GATEWAY="$ZONE_GW" GATEWAY_ALT=""
  fi
fi
case "$ROLE" in services|honeypot) MINMEM=1500 ;; endpoint|ops) MINMEM=3500 ;; sensor|capitolium) MINMEM=3500 ;; server|redteam) MINMEM=7500 ;; esac

# The Vela banner, on a terminal only (logs and pipes stay plain).
vela_banner() {
  [[ -t 1 ]] || return 0
  cat <<'ART'

   *            .              +            .          *
       _    __________    ___         .
      | |  / / ____/ /   /   |              *      .
      | | / / __/ / /   / /| |    +
      | |/ / /___/ /___/ ___ |          .
      |___/_____/_____/_/  |_|   *               +
   .        *      Parallax Labs Lab Range      .     *

ART
}
vela_banner
printf '%sChecking %s (%s, lab address %s on %s)%s\n' "$C" "$NAME" "$ROLE" "$ADDRESS" "${IFACE:-?}" "$N"
[[ -z "$ZONE_NOTE" ]] || warn "Wi-Fi $ZONE_NOTE. Home again after the lab: sudo vela-zone 0"
[[ "$ZONE" == 0 ]] || warn "In lab zone $ZONE ($ADDRESS, gateway $ZONE_GW) for a lab. Home again after the lab: sudo vela-zone 0"
[[ "$ROOT" == yes ]] || warn "Not run with sudo: a few checks are skipped. Run: sudo vela-check"

# ---------- System ----------
section "System"
OS_PRETTY=$(. /etc/os-release; echo "${PRETTY_NAME:-unknown}")
OS_CODENAME=$(. /etc/os-release; echo "${VERSION_CODENAME:-}")
arch=$(dpkg --print-architecture)
if [[ "$arch" == arm64 || "$arch" == amd64 ]]; then pass "$OS_PRETTY, 64-bit ($arch)"; else fail "Not 64-bit ($arch). Flash a 64-bit system"; fi
[[ "$OS_CODENAME" == trixie ]] && pass "Debian 13 (trixie) base" || warn "Expected a Debian 13 (trixie) base, found ${OS_CODENAME:-unknown}"
model=$(cat /proc/device-tree/model 2>/dev/null | tr -d '\0' || true)
[[ -n "$model" ]] && pass "Hardware: $model"
mem=$(( $(awk '/^MemTotal/ {print $2}' /proc/meminfo) / 1024 ))
if (( mem >= MINMEM )); then pass "Memory ${mem} MB"
else warn "Memory ${mem} MB; the $ROLE role is sized for at least $((MINMEM / 1000 + 1)) GB so it can serve every lab"; fi
free=$(df -Pm / | awk 'NR==2 {print $4}')
if (( free >= 4096 )); then pass "Free disk ${free} MB"; elif (( free >= 1024 )); then warn "Free disk only ${free} MB"; else fail "Free disk ${free} MB: under 1 GB"; fi
[[ -f /var/run/reboot-required ]] && warn "A restart is pending (updates). Run: sudo reboot" || pass "No restart pending"
if command -v vcgencmd >/dev/null; then
  t=$(vcgencmd get_throttled 2>/dev/null | cut -d= -f2)
  if [[ -n "$t" ]]; then
    v=$((t))
    if (( v & 0x1 )); then fail "Under-voltage now: use the official 27 W USB-C power supply"
    elif (( v & 0x10000 )); then warn "Under-voltage happened since boot: check the power supply and cable"
    else pass "Power supply OK (no under-voltage)"; fi
    (( v & 0x4 )) && warn "The CPU is being slowed by heat now: check the Active Cooler"
  fi
fi
if [[ -r /sys/class/thermal/thermal_zone0/temp ]]; then
  c=$(( $(cat /sys/class/thermal/thermal_zone0/temp) / 1000 ))
  if (( c < 75 )); then pass "Temperature ${c} C"; elif (( c < 85 )); then warn "Temperature ${c} C: check the cooler"; else fail "Temperature ${c} C: too hot"; fi
fi
if [[ "$ROOT" == yes ]] && command -v vela-hardware >/dev/null; then
  hw=$(vela-hardware --look --plain 2>/dev/null)
  while IFS= read -r l; do
    case "$l" in FAIL*) fail "Hardware: ${l#FAIL  }" ;; WARN*) warn "Hardware: ${l#WARN  }" ;; esac
  done <<<"$hw"
  if ! grep -qE '^(FAIL|WARN)' <<<"$hw"; then
    grep -q '^PASS' <<<"$hw" && pass "Hardware is healthy ($(grep -c '^PASS' <<<"$hw") checks; sudo vela-hardware lists them)" || warn "The hardware check did not run. Try: sudo vela-hardware"
  fi
  systemctl is-active --quiet vela-hardware.timer && pass "Daily hardware check on" || warn "Daily hardware check off. Run: sudo vela-setup"
elif [[ "$ROOT" == yes ]]; then
  warn "No hardware check on this device. Run on the update network: sudo vela-setup --update"
fi
year=$(date +%Y)
if (( year >= 2026 )); then pass "Clock: $(date '+%Y-%m-%d %H:%M %Z')"; else warn "Clock reads $(date '+%Y-%m-%d'): alert times will be wrong. Set it: sudo date -s \"YYYY-MM-DD HH:MM\""; fi

# ---------- Name and account ----------
section "Name and account"
if [[ "$(hostname)" == "$NAME" ]]; then pass "Name is $NAME"; else fail "Name is $(hostname), expected $NAME (run: sudo vela-setup --name $NAME)"; fi
if grep -qE "^127\.0\.1\.1[[:space:]]+$NAME([[:space:]]|$)" /etc/hosts; then pass "/etc/hosts maps $NAME"; else fail "/etc/hosts does not map $NAME (sudo warns 'unable to resolve host'). Run: sudo vela-setup"; fi
if [[ -e /etc/cloud/cloud-init.disabled || ! -d /etc/cloud ]]; then pass "First-boot settings finished and off"
else warn "First-boot settings (cloud-init) still on: a restart could put the flashed name back. Run: sudo vela-setup"; fi
if id "$ACCOUNT" >/dev/null 2>&1; then
  pass "Account $ACCOUNT exists"
  grep -qx sudo <<<"$(id -nG "$ACCOUNT" | tr ' ' '\n')" && pass "$ACCOUNT can use sudo" || fail "$ACCOUNT is not in the sudo group"
else fail "Account $ACCOUNT is missing"; fi
systemctl is-active --quiet ssh && pass "ssh server running" || fail "ssh server not running (sudo systemctl enable --now ssh)"
r=$(recorded NAME)
if [[ -z "$r" ]]; then fail "No role record ($ROLEFILE). Run: sudo vela-setup --name $NAME"
elif [[ "$r" != "$NAME" ]]; then fail "Role record says $r, checking $NAME. Run: sudo vela-setup --name $NAME"
else pass "Role record: $NAME ($ROLE)"; fi

# ---------- Lab port ----------
section "Lab port"
if [[ -z "$IFACE" || ! -e "/sys/class/net/$IFACE" ]]; then
  fail "No lab port ${IFACE:-found}. Run: sudo vela-setup"
else
  [[ -e "/sys/class/net/$IFACE/wireless" ]] && fail "$IFACE is Wi-Fi; the lab port must be wired" || pass "Lab port $IFACE is wired"
  flags=$(ip -o link show "$IFACE" | sed -E 's/.*<([^>]*)>.*/\1/')
  if [[ ",$flags," != *",UP,"* ]]; then fail "$IFACE is switched off (administratively down). Run: sudo vela-setup"; fi
  carrier=$(cat "/sys/class/net/$IFACE/carrier" 2>/dev/null || echo 0)
  if systemctl is-active --quiet NetworkManager; then
    pass "NetworkManager running"
    state=$(nmcli -t -g GENERAL.STATE device show "$IFACE" 2>/dev/null)
    [[ "$state" == "10 "* ]] && fail "NetworkManager does not manage $IFACE ($state). Run: sudo vela-setup"
    if nmcli -t -g connection.id con show vela-lab >/dev/null 2>&1; then
      g() { nmcli -t -g "$1" con show vela-lab 2>/dev/null; }
      [[ "$(g connection.interface-name)" == "$IFACE" ]] && pass "vela-lab profile is on $IFACE" || fail "vela-lab profile is on '$(g connection.interface-name)', not $IFACE"
      [[ "$(g ipv4.method)" == manual ]] && pass "vela-lab: fixed address (DHCP off)" || fail "vela-lab uses $(g ipv4.method), not a fixed address"
      [[ "$(g ipv4.addresses)" == "$ADDRESS/24" ]] && pass "vela-lab: $ADDRESS/24" || fail "vela-lab address is '$(g ipv4.addresses)', expected $ADDRESS/24"
      if [[ -n "$ZONE_GW" ]]; then
        [[ "$(g ipv4.gateway)" == "$ZONE_GW" ]] && pass "vela-lab: zone $ZONE gateway $ZONE_GW" || fail "vela-lab gateway is '$(g ipv4.gateway)', expected $ZONE_GW for zone $ZONE (sudo vela-zone $ZONE, or sudo vela-zone 0)"
      else
        [[ -z "$(g ipv4.gateway)" ]] && pass "vela-lab: no gateway" || fail "vela-lab has a gateway ($(g ipv4.gateway)); it must be empty"
      fi
      [[ -z "$(g ipv4.dns)" ]] && pass "vela-lab: no DNS" || fail "vela-lab has DNS servers ($(g ipv4.dns)); they must be empty"
      [[ "$(g connection.autoconnect)" == yes ]] && pass "vela-lab starts by itself" || fail "vela-lab does not start by itself (autoconnect off)"
    else
      fail "No vela-lab profile. Run: sudo vela-setup"
    fi
    # The usual real failure: a DHCP profile that can still win the lab port.
    others=()
    while IFS=: read -r uuid type _; do
      [[ "$type" == 802-3-ethernet ]] || continue
      id=$(nmcli -t -g connection.id con show "$uuid")
      [[ "$id" == vela-lab || "$id" == vela-mirror ]] && continue
      ifn=$(nmcli -t -g connection.interface-name con show "$uuid")
      [[ -z "$ifn" || "$ifn" == "$IFACE" ]] || continue
      [[ "$(nmcli -t -g connection.autoconnect con show "$uuid")" == yes ]] && others+=("$id")
    done < <(nmcli -t -f UUID,TYPE,DEVICE con show)
    if [[ ${#others[@]} -eq 0 ]]; then pass "No other profile (such as DHCP) can start on $IFACE"
    else fail "Other profiles can start on $IFACE: ${others[*]}. Run: sudo vela-setup"; fi
    if [[ "$carrier" == 1 ]]; then
      active=$(nmcli -t -g GENERAL.CONNECTION device show "$IFACE" 2>/dev/null)
      [[ "$active" == vela-lab ]] && pass "Lab cable connected; vela-lab active" || fail "Lab cable connected but '$active' is active on $IFACE, not vela-lab (sudo nmcli con up vela-lab)"
    fi
  elif [[ -f /etc/network/interfaces.d/vela-lab ]]; then
    pass "Lab port set in /etc/network/interfaces.d/vela-lab"
    grep -q "address $ADDRESS/24" /etc/network/interfaces.d/vela-lab && pass "Fixed address $ADDRESS/24" || fail "/etc/network/interfaces.d/vela-lab does not set $ADDRESS/24"
    grep -qE '^[[:space:]]*(gateway|dns-)' /etc/network/interfaces.d/vela-lab && fail "vela-lab file has a gateway or DNS line" || pass "No gateway or DNS in the vela-lab file"
    grep -qE "^[[:space:]]*iface[[:space:]]+${IFACE}[[:space:]]+inet[[:space:]]+dhcp" /etc/network/interfaces && fail "/etc/network/interfaces still starts DHCP on $IFACE. Run: sudo vela-setup"
    pgrep -f "dhclient.*$IFACE|dhcpcd.*$IFACE" >/dev/null && fail "A DHCP client is running on $IFACE"
    [[ "$carrier" == 1 ]] && pass "Lab cable connected"
  else
    fail "Lab port not set up. Run: sudo vela-setup"
  fi
  addrs=$(ip -4 -o addr show dev "$IFACE" | awk '{print $4}' | xargs)
  if [[ "$carrier" == 1 ]]; then
    if [[ "$addrs" == "$ADDRESS/24" ]]; then pass "IPv4 on $IFACE: $ADDRESS/24 only"
    elif [[ " $addrs " == *" $ADDRESS/24 "* ]]; then fail "Extra addresses on $IFACE: $addrs (DHCP or old settings). Run: sudo vela-setup"
    else fail "$IFACE has '${addrs:-no address}', expected $ADDRESS/24"; fi
    if [[ -n "$ZONE_GW" ]]; then
      grep -qw "via $ZONE_GW" <<<"$(ip route show default)" && pass "Default route via the zone $ZONE router $ZONE_GW" || warn "No default route via $ZONE_GW yet"
    else
      grep -qw "dev $IFACE" <<<"$(ip route show default)" && fail "$IFACE carries a default route (a gateway); the lab has none" || pass "No default route on $IFACE"
    fi
    if [[ "$ADDRESS" != "$SERVER" ]]; then
      ping -c 1 -W 2 "$SERVER" >/dev/null 2>&1 && pass "Vela server $SERVER answers ping" || warn "Vela server $SERVER does not answer ping (fine if this lab has none, or it is off)"
    fi
    router=""
    for a in $GATEWAY $GATEWAY_ALT; do ping -c 1 -W 2 "$a" >/dev/null 2>&1 && { router=$a; break; }; done
    [[ -n "$router" ]] && pass "Lab router $router answers ping" || warn "Lab router $GATEWAY${GATEWAY_ALT:+ (or $GATEWAY_ALT)} does not answer ping (fine in a lab with no router)"
  else
    warn "Lab cable not connected: fine until this device joins the range (address and ping checks skipped)"
  fi
fi

# ---------- Other networks ----------
section "Other networks"
fwd=$(cat /proc/sys/net/ipv4/ip_forward)
if [[ "$fwd" == 0 ]]; then pass "IP forwarding off"
elif [[ "$ROLE" == server ]] && [[ "$ROOT" == yes ]] && grep -q -- "-P FORWARD DROP" <<<"$(iptables -S FORWARD 2>/dev/null | head -1)"; then
  pass "IP forwarding on for Docker only (FORWARD policy DROP)"
else fail "IP forwarding is on: this device could route between networks. Run: sudo vela-setup"; fi
# The RED sandbox's bridge exists only while the sandbox runs; its own check is below.
bridges=$(ip -o link show type bridge 2>/dev/null | awk -F': ' '{print $2}' | grep -vE '^(docker0|br-[0-9a-f]{12})$' | xargs)
[[ "$bridges" == vela-sbx0 && "$ROLE" =~ ^(sensor|capitolium)$ ]] && bridges=""
[[ -z "$bridges" ]] && pass "No network bridge" || fail "Network bridge found: $bridges. Never bridge into the lab"
# How to close the Wi-Fi update path: a server has no NetworkManager.
systemctl is-active --quiet NetworkManager && wifi_off="sudo nmcli radio wifi off" || wifi_off="unplug the USB Wi-Fi adapter"
wifi_up=""
for d in /sys/class/net/*; do
  [[ -e "$d/wireless" ]] || continue
  w=${d##*/}
  grep -q inet <<<"$(ip -4 -o addr show dev "$w")" && wifi_up="$w"
done
if [[ -n "$wifi_up" && "$ROLE" == redteam && "${carrier:-0}" == 1 ]]; then fail "Wi-Fi ($wifi_up) is connected while the lab cable is in. The red-team workstation is never on two networks: sudo nmcli radio wifi off"
elif [[ -n "$wifi_up" && "${carrier:-0}" == 1 ]]; then warn "Wi-Fi ($wifi_up) is connected while the lab cable is in. Close the update path: $wifi_off"
elif [[ -n "$wifi_up" ]]; then pass "Wi-Fi connected and lab cable out (update network use)"
else pass "Wi-Fi not connected"; fi
# The same for an update network on a cable (usually a USB Ethernet adapter).
upd=$(ip route show default 2>/dev/null | sed -nE 's/.* dev ([^ ]+).*/\1/p' | grep -vx "${IFACE:-none}" | head -1)
if [[ -n "$upd" && ! -e "/sys/class/net/$upd/wireless" ]]; then
  if [[ "${carrier:-0}" == 1 ]]; then warn "The update network ($upd) is connected while the lab cable is in. Close the update path: unplug the update network's cable or USB adapter"
  else pass "Update network connected on $upd and lab cable out"; fi
fi

# ---------- Role ----------
# Lab DNS: always on srv-NN; on vela-01 with --lab-dns (a small range).
check_lab_dns() {
  local conf other a q
  command -v dnsmasq >/dev/null && pass "dnsmasq installed" || fail "dnsmasq missing. Run sudo vela-setup on the update network"
  systemctl is-enabled --quiet dnsmasq 2>/dev/null && pass "Lab DNS starts at boot" || fail "dnsmasq is not set to start at boot. Run: sudo vela-setup"
  systemctl is-active --quiet dnsmasq 2>/dev/null && pass "Lab DNS running" || fail "Lab DNS (dnsmasq) is not running: sudo journalctl -u dnsmasq -n 20"
  conf=/etc/dnsmasq.d/vela-lab.conf
  if [[ -r "$conf" ]] && grep -qx "interface=$IFACE" "$conf" && grep -qx no-resolv "$conf"; then
    pass "Lab DNS settings: lab port $IFACE only, never forwards questions"
  else fail "Lab DNS settings missing or changed ($conf). Run: sudo vela-setup"; fi
  if [[ "$ROOT" == yes ]] && command -v ss >/dev/null; then
    other=$(ss -Hlnu 'sport = :53' 2>/dev/null | awk '{print $4}' | sed -E 's/%[^:]*//; s/:53$//' | grep -vxF "$ADDRESS" | xargs)
    [[ -z "$other" ]] && pass "DNS answers on the lab address only" || warn "Port 53 is also open on: $other (expected only $ADDRESS)"
  fi
  if command -v dig >/dev/null && grep -qw "$ADDRESS" <<<"$(ip -4 -o addr show dev "$IFACE" 2>/dev/null)"; then
    q=vela-01; ((PX)) && q=px-vela-01
    a=$(dig +short +time=2 +tries=1 "@$ADDRESS" "$q" 2>/dev/null | head -1)
    [[ "$a" == "10.44.0.$((10 + PX))" ]] && pass "Lab DNS answers: $q is $a" || fail "Lab DNS did not answer $q (got '${a:-nothing}'): sudo journalctl -u dnsmasq -n 20"
    a=$(dig +short +time=2 +tries=1 "@$ADDRESS" leftcoastboardshop.example 2>/dev/null | head -1)
    [[ -n "$a" ]] && pass "Lab DNS answers: leftcoastboardshop.example is $a" || fail "Lab DNS did not answer leftcoastboardshop.example. Run: sudo vela-setup"
  else
    warn "Lab DNS not tested: the lab address $ADDRESS is not up yet (lab cable) or dig is missing"
  fi
  [[ -r /etc/vela/lab-names ]] && pass "Your own lab names: /etc/vela/lab-names ($(grep -cvE '^[[:space:]]*(#|$)' /etc/vela/lab-names) line(s))"
}
section "Role: $ROLE"
health() { curl -fsS -m 5 "http://127.0.0.1:${1:-8040}/api/health" 2>/dev/null; }
case "$ROLE" in
  endpoint)
    command -v osqueryi >/dev/null && pass "osquery installed ($(osqueryi --version 2>/dev/null | awk '{print $NF}'))" || fail "osquery missing. Run: sudo vela-setup --update (on the update network)"
    systemctl is-enabled --quiet osqueryd 2>/dev/null && warn "osqueryd is set to start; Vela uses osqueryi only" || pass "osqueryd service off (Vela asks osqueryi)"
    [[ -x /usr/local/bin/vela-animus ]] && pass "vela-animus command installed" || fail "vela-animus missing. Run: sudo vela-setup --update"
    [[ -x /usr/local/bin/vela-practice ]] && pass "vela-practice command installed" || fail "vela-practice missing. Run: sudo vela-setup --update"
    [[ -x /usr/local/bin/vela-watch ]] && pass "vela-watch command installed" || fail "vela-watch missing. Run: sudo vela-setup --update"
    for t in iperf3 tcpdump tracepath; do
      command -v "$t" >/dev/null && pass "Lab tool: $t" || fail "Lab tool missing: $t. Run sudo vela-setup on the update network"
    done
    if [[ "$ROOT" == yes && -f /etc/vela/animus.env ]]; then
      st=$(grep -E '^VELA_(SENSOR|STATION)=' /etc/vela/animus.env | tail -1 | cut -d= -f2-)
      [[ "$st" == "$NAME" ]] && pass "ANIMUS name: $NAME" || fail "ANIMUS name is '$st', expected $NAME. Run: sudo vela-setup"
      ack=$(grep -E '^VELA_ANIMUS_ACK=' /etc/vela/animus.env | cut -d= -f2-)
      [[ -z "$ack" ]] && pass "ANIMUS not started (the Animus endpoint guide starts it)" || pass "ANIMUS started ($(systemctl is-active vela-animus-host 2>/dev/null))"
    elif [[ "$ROOT" == yes ]]; then fail "No /etc/vela/animus.env. Run: sudo vela-setup"; fi
    if [[ "$(recorded CLAMAV)" == yes ]]; then
      command -v clamscan >/dev/null && pass "ClamAV installed" || fail "ClamAV missing. Run sudo vela-setup on the update network"
      defs=$(ls -t /var/lib/clamav/daily.c[vl]d 2>/dev/null | head -1)
      if [[ -z "$defs" ]]; then fail "ClamAV has no definitions, so it cannot scan. Run sudo vela-setup on the update network"
      else
        age=$(( ($(date +%s) - $(stat -c %Y "$defs")) / 86400 ))
        (( age <= 30 )) && pass "ClamAV definitions ${age} days old" || warn "ClamAV definitions ${age} days old. Run sudo vela-setup on the update network"
      fi
    fi
    if [[ "$(recorded MEDIA)" == yes ]]; then
      dpkg -s samba >/dev/null 2>&1 && [[ -x /usr/local/sbin/vela-media ]] && pass "File sharing (Samba) installed" || fail "The media add-on is missing. Run sudo vela-setup on the update network"
      if systemctl is-active --quiet smbd; then warn "File sharing is on (fine during Campaign 5). After the class: sudo vela-media reset"; else pass "File sharing off"; fi
      [[ -n "$(ls -A /srv/media 2>/dev/null)" ]] && pass "Sample media in /srv/media" || fail "No sample media in /srv/media. Run: sudo vela-media reset"
    fi
    if [[ "$(recorded TARGETS)" == yes ]]; then
      section "Practice targets"
      systemctl is-active --quiet docker && pass "Docker running" || fail "Docker not running (sudo systemctl restart docker)"
      if [[ "$ROOT" == yes ]]; then
        grep -qsE '"ip-forward":[[:space:]]*false' /etc/docker/daemon.json && pass "Docker never turns forwarding on" || fail "Docker may turn IP forwarding on. Run: sudo vela-setup"
        rules=$(nft list chain inet vela_target_guard input 2>/dev/null || true)
        [[ "$rules" == *5201* ]] && pass "Target guard covers the speed test port 5201" || fail "Target guard does not cover port 5201. Run: sudo vela-setup"
        [[ "$rules" == *3000-3012* ]] && pass "Target guard covers the team stores (ports 3000 to 3012)" || fail "Target guard does not cover the team stores. Run: sudo vela-setup"
        [[ "$rules" == *2200-2260* ]] && pass "Target guard covers the terminal game (ports 2200 to 2260)" || fail "Target guard does not cover the terminal game. Run: sudo vela-setup"
        if [[ -f /var/lib/vela-trials/pack/trial.json ]]; then
          for u in vela-trials vela-trials-web; do
            systemctl is-active --quiet "$u" && pass "Terminal game service $u running" || fail "Terminal game service $u not running. Run: sudo vela-setup"
          done
          seats=$(vela-trials 2>/dev/null | awk '$1 ~ /^(team|student)-/ {n++; if ($2 == "up") up++} END {print up + 0, n + 0}')
          if [[ "${seats#* }" == 0 ]]; then warn "The terminal game has no seats yet. Make some: sudo vela-trials students 24"
          elif [[ "${seats% *}" == "${seats#* }" ]]; then pass "Terminal game: all ${seats#* } seats up"
          else warn "Terminal game: ${seats% *} of ${seats#* } seats up. See which: sudo vela-trials"; fi
        fi
        teams=$(python3 -c 'import json;print(int(json.load(open("/etc/vela/instances.json")).get("teams",0)))' 2>/dev/null || echo 0)
        for ((i = 1; i <= teams; i++)); do
          if [[ "$(docker inspect -f '{{.State.Running}}' "vela-juice-shop-team-$i" 2>/dev/null)" != true ]]; then warn "Store team-$i is stopped. Start it: sudo vela-instances start team-$i"
          elif curl -fsS -m 5 -o /dev/null "http://127.0.0.1:$((3000 + i))/" 2>/dev/null; then pass "Store team-$i answers on port $((3000 + i))"
          else fail "Store team-$i does not answer on port $((3000 + i)). Reset it: sudo vela-instances reset team-$i"; fi
        done
        systemctl is-active --quiet vela-instances && pass "Store progress is kept and reported (vela-instances)" || fail "vela-instances is not running: progress is lost at a restart. Run: sudo vela-setup"
        for c in vela-juice-shop vela-dvwa vela-dvwa-db; do
          [[ "$(docker inspect -f '{{.State.Running}}' "$c" 2>/dev/null)" == true ]] && pass "Container $c running" || fail "Container $c not running. Run: sudo vela-setup"
        done
        mountpoint -q /var/lib/docker && pass "Target data on its own drive (/var/lib/docker)" || warn "/var/lib/docker is on the system drive (fine if this device has one drive)"
      fi
      grep -qE 'G&(amp;)?G Shop|WorstBuy|Left Coast' <<<"$(curl -fsS -m 5 http://127.0.0.1:3000/ 2>/dev/null)" \
        && pass "The store (Juice Shop) answers on port 3000" \
        || fail "The store (Juice Shop) does not answer on port 3000 (it takes about a minute after a start; then sudo vela-setup)"
      grep -q 'DVWA' <<<"$(curl -fsS -m 5 http://127.0.0.1/login.php 2>/dev/null)" \
        && pass "DVWA answers on port 80" || fail "DVWA does not answer on port 80. Run: sudo vela-setup"
      systemctl is-active --quiet vela-iperf3 2>/dev/null && pass "Speed test server (vela-iperf3) running" || fail "Speed test server not running. Run: sudo vela-setup (on the update network if iperf3 is missing)"
      if command -v iperf3 >/dev/null && systemctl is-active --quiet vela-iperf3 2>/dev/null; then
        iperf3 -c 127.0.0.1 -p 5201 -t 1 >/dev/null 2>&1 && pass "Speed test server answers on port 5201" || warn "Speed test server did not answer a 1-second test (busy with another test? try again)"
      fi
      systemctl is-enabled --quiet vela-target-guard 2>/dev/null && pass "Target guard starts at boot" || fail "Target guard not installed or not enabled. Run: sudo vela-setup"
      if systemctl is-active --quiet vela-target-guard 2>/dev/null; then pass "Target guard on"
      else fail "Target guard is OFF: the targets could answer on other networks. Run: sudo systemctl start vela-target-guard"; fi
      if [[ "$ROOT" == yes ]] && command -v nft >/dev/null; then
        rules=$(nft list chain inet vela_target_guard input 2>/dev/null || true)
        [[ "$rules" == *"iifname != \"$IFACE\""* ]] && pass "Targets answer on the lab port $IFACE only" || fail "Target guard rules missing or not tied to $IFACE. Run: sudo vela-setup"
      fi
    else
      systemctl is-active --quiet docker 2>/dev/null && warn "Docker is running; an endpoint does not need it (sudo systemctl disable --now docker)"
    fi
    ;;
  sensor|capitolium|server)
    systemctl is-active --quiet docker && pass "Docker running" || fail "Docker not running (sudo systemctl restart docker)"
    systemctl is-enabled --quiet vela 2>/dev/null && pass "Vela starts at boot" || fail "Vela service not installed or not enabled. Run: sudo vela-setup --update"
    if h=$(health); then
      pass "Vela answers on port 8040"
      [[ "$h" == *'"ok": true'* || "$h" == *'"ok":true'* ]] && pass "Vela health ok" || fail "Vela health is not ok: $h"
      mode=$(printf '%s' "$h" | sed -nE 's/.*"mode": ?"([A-Z]+)".*/\1/p')
      [[ -n "$mode" ]] && pass "Mode: $mode"
    else
      fail "Vela does not answer on port 8040 (sudo systemctl restart vela, wait 2 minutes, check again)"
    fi
    if [[ "$ROOT" == yes && -f /etc/vela/vela.env ]]; then
      st=$(grep -E '^VELA_(SENSOR|STATION)=' /etc/vela/vela.env | tail -1 | cut -d= -f2-)
      [[ "$st" == "$NAME" ]] && pass "Vela name: $NAME" || fail "Vela name is '$st', expected $NAME. Run: sudo vela-setup"
    fi
    if [[ "$ROLE" != server && "$ROOT" == yes && -f /etc/docker/daemon.json ]]; then
      grep -qE '"ip-forward":[[:space:]]*false' /etc/docker/daemon.json && pass "Docker never turns forwarding on" || warn "Docker may turn IP forwarding on. Run: sudo vela-setup"
    fi
    if [[ "$ROLE" != server && "$ROOT" == yes ]]; then
      if ! command -v vela-sandbox >/dev/null; then warn "RED sandbox not installed. Run: sudo vela-setup --update (on the update network)"
      else
        sbx=$(vela-sandbox check 2>&1)
        if grep -q '^SEALED' <<<"$sbx"; then pass "RED sandbox: fence on, seal holds"
        else while IFS= read -r l; do [[ "$l" == BAD* ]] && fail "RED sandbox: ${l#BAD }"; done <<<"$sbx"; fi
        systemctl is-enabled --quiet vela-fence 2>/dev/null && pass "RED sandbox: fence starts at boot" || fail "RED sandbox: the fence does not start at boot. Run: sudo vela-setup"
        pass "RED sandbox $([[ -e /sys/class/net/vela-sbx0 ]] && echo running || echo off). Isolation test: $(sed -n 's/^Isolation test: //p' <<<"$sbx")"
      fi
    fi
    if [[ "$ROLE" == sensor ]] && systemctl is-active --quiet NetworkManager; then
      nmcli -t -g connection.id con show vela-mirror >/dev/null 2>&1 && pass "vela-mirror profile ready for a capture adapter" || fail "No vela-mirror profile. Run: sudo vela-setup"
      for d in /sys/class/net/*; do
        n=${d##*/}; [[ "$n" == "$IFACE" || ! -e "$d/device" || -e "$d/wireless" ]] && continue
        [[ "$n" =~ ^(eth[1-9]|enx) ]] || continue
        a=$(ip -4 -o addr show dev "$n" | awk '{print $4}' | xargs)
        [[ -z "$a" ]] && pass "Capture adapter $n has no address" || fail "Capture adapter $n has an address ($a); it must have none"
      done
    fi
    if [[ "$ROLE" == server ]]; then
      mountpoint -q /srv/vela && pass "Data disk mounted at /srv/vela" || warn "/srv/vela is not a separate disk (fine if this server has one disk)"
    fi
    if [[ "$ROLE" == server || "$ROLE" == capitolium ]]; then
      if command -v vela-backup >/dev/null; then
        systemctl is-enabled --quiet vela-backup.timer 2>/dev/null && pass "Nightly backup on (vela-backup.timer)" || warn "Nightly backup off. Run: sudo vela-setup"
        newest=$(ls -t /var/backups/vela/vela-backup-*.tar.gz 2>/dev/null | head -1 || true)
        if [[ -z "$newest" ]]; then warn "No backup yet. Make one now: sudo vela-backup"
        else
          age=$(( ($(date +%s) - $(stat -c %Y "$newest")) / 3600 ))
          (( age <= 48 )) && pass "Newest backup ${age} h old: ${newest##*/}" || warn "Newest backup is ${age} h old (${newest##*/}). Make one now: sudo vela-backup"
        fi
      else
        warn "vela-backup not installed. Run: sudo vela-setup --update"
      fi
    fi
    ;;
  ops)
    if dpkg -s xfce4-session >/dev/null 2>&1; then pass "Xfce desktop installed"
    else warn "No Xfce desktop: WinBox, Wireshark and the browser need a desktop (guide step 1)"; fi
    for t in ssh iperf3 tcpdump tracepath mtr wireshark tshark; do
      command -v "$t" >/dev/null && pass "Tool: $t" || fail "Tool missing: $t. Run sudo vela-setup on the update network"
    done
    grep -qx wireshark <<<"$(id -nG "$ACCOUNT" 2>/dev/null | tr ' ' '\n')" && pass "$ACCOUNT may capture with Wireshark" || fail "$ACCOUNT is not in the wireshark group (captures need sudo). Run: sudo vela-setup"
    if [[ "$arch" == amd64 ]]; then
      if [[ -x /opt/winbox/WinBox ]]; then
        miss=$(ldd /opt/winbox/WinBox 2>/dev/null | awk '/not found/ {print $1}' | xargs)
        [[ -z "$miss" ]] && pass "WinBox installed (/opt/winbox, Applications menu)" || fail "WinBox is missing libraries: $miss"
      else fail "WinBox not installed. Run sudo vela-setup on the update network"; fi
    else
      warn "WinBox for Linux needs a 64-bit Intel or AMD computer ($arch): use WinBox on adm-01"
    fi
    case "$(recorded BROWSER)" in
      brave) command -v brave-browser >/dev/null && pass "Browser: Brave" || fail "Brave not installed. Run sudo vela-setup on the update network" ;;
      firefox) command -v firefox-esr >/dev/null && pass "Browser: Firefox ESR" || fail "Firefox not installed. Run sudo vela-setup on the update network" ;;
      none) pass "No browser asked for (--browser none)" ;;
      *) warn "No browser recorded. Run: sudo vela-setup" ;;
    esac
    systemctl is-active --quiet iperf3 2>/dev/null && warn "Debian's iperf3 server is running here; only ep-10 serves speed tests (sudo systemctl disable --now iperf3)"
    systemctl is-active --quiet docker 2>/dev/null && warn "Docker is running; an ops workstation does not need it"
    ;;
  services)
    check_lab_dns
    ;;
  honeypot)
    for u in vela-opencanary vela-honeypot; do
      systemctl is-enabled --quiet "$u" 2>/dev/null && pass "$u starts at boot" || fail "$u not installed or not enabled. Run: sudo vela-setup"
      systemctl is-active --quiet "$u" 2>/dev/null && pass "$u running" || fail "$u not running (sudo systemctl restart $u; journalctl -u $u)"
    done
    if command -v ss >/dev/null; then
      listening=$(ss -Htln 2>/dev/null | awk '{print $4}')
      for port in 21 22 23 80; do
        if grep -qx "$ADDRESS:$port" <<<"$listening"; then pass "Fake service on $ADDRESS:$port"
        elif grep -qE "^(0\.0\.0\.0|\*|\[::\]):$port$" <<<"$listening"; then fail "Port $port answers on every network, not just the lab port. Run: sudo vela-setup"
        else fail "Nothing on $ADDRESS:$port (lab cable in? sudo systemctl restart vela-opencanary)"; fi
      done
      grep -qE ":2222$" <<<"$listening" && pass "Admin ssh on port 2222" || warn "Admin ssh is not on port 2222. Run: sudo vela-setup"
    fi
    if [[ -r /etc/vela/honeypot.env ]]; then
      url=$(grep -E '^VELA_STORE_URL=' /etc/vela/honeypot.env | cut -d= -f2-)
      code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' "${url%/api/ingest}/api/health" 2>/dev/null || true)
      [[ "$code" == 200 ]] && pass "Vela server answers at ${url%/api/ingest}: touches reach it" \
        || warn "Vela server not reached at ${url%/api/ingest} (fine until vela-01 is on the lab network); touches are held and sent later"
    else fail "No /etc/vela/honeypot.env. Run: sudo vela-setup"; fi
    ;;
  redteam)
    systemctl is-enabled --quiet vela-rt-guard 2>/dev/null && pass "Red-team guard starts at boot" || fail "Red-team guard not installed or not enabled. Run: sudo vela-setup"
    if systemctl is-active --quiet vela-rt-guard 2>/dev/null; then pass "Red-team guard on"
    else fail "Red-team guard is OFF: this device could reach other networks. Run: sudo systemctl start vela-rt-guard"; fi
    if [[ "$ROOT" == yes ]] && command -v nft >/dev/null; then
      rules=$(nft list chain inet vela_rt_guard output 2>/dev/null || true)
      if [[ "$rules" == *"policy drop"* && "$rules" == *"10.44.0.0/16"* ]]; then
        pass "Guard rules: traffic out to 10.44.0.0/16 only, everything else dropped"
        [[ "$rules" == *"oifname \"$IFACE\""* ]] && pass "Guard is tied to the lab port $IFACE" || fail "Guard is not tied to the lab port $IFACE. Run: sudo vela-setup"
      else fail "Guard rules missing or changed. Run: sudo vela-setup"; fi
    fi
    code=$(curl -sS -m 5 -o /dev/null -w '%{http_code}' https://deb.debian.org/ 2>/dev/null || true)
    if [[ -n "$code" && "$code" != 000 ]]; then fail "This device reached the internet. Turn the Wi-Fi off and start the guard: sudo nmcli radio wifi off; sudo systemctl start vela-rt-guard"
    else pass "Internet not reachable (as it should be)"; fi
    for t in nmap ncat tshark wireshark tcpdump; do
      command -v "$t" >/dev/null && pass "Tool: $t" || fail "Tool missing: $t. Run sudo vela-setup on the update network"
    done
    found=() gone=()
    for t in hydra john hashcat sqlmap gobuster ffuf whatweb hping3 arp-scan netdiscover masscan smbclient; do
      command -v "$t" >/dev/null && found+=("$t") || gone+=("$t")
    done
    [[ ${#found[@]} -gt 0 ]] && pass "Attack tools: ${found[*]}"
    [[ ${#gone[@]} -eq 0 ]] || warn "Not installed: ${gone[*]} (Debian 13 may not carry some; run sudo vela-setup on the update network)"
    if [[ "$(recorded METASPLOIT)" == yes ]]; then
      command -v msfconsole >/dev/null && pass "Metasploit Framework installed" || fail "Metasploit was asked for but is missing. Run sudo vela-setup --metasploit on the update network"
    fi
    grep -qx wireshark <<<"$(id -nG "$ACCOUNT" 2>/dev/null | tr ' ' '\n')" && pass "$ACCOUNT may capture with Wireshark" || warn "$ACCOUNT is not in the wireshark group (captures need sudo). Run: sudo vela-setup"
    systemctl is-active --quiet docker 2>/dev/null && warn "Docker is running. Targets belong on their own devices, not on the red-team workstation"
    ;;
esac

if [[ "$ROLE" == server || "$ROLE" == capitolium ]] && [[ "$(recorded LAB_DNS)" == yes ]]; then
  section "Lab DNS (--lab-dns)"
  check_lab_dns
fi

if [[ "$ROOT" == yes ]] && command -v vela-accounts >/dev/null; then
  section "Dashboard sign-in"
  if ! out=$(vela-accounts list 2>&1); then fail "${out//$'\n'/ }"
  elif [[ "$out" == "Sign-in is ON"* ]]; then
    pass "Vela asks for a sign-in ($(($(wc -l <<<"$out") - 1)) sign-in(s); sudo vela-accounts list)"
    code=$(curl -s -m 5 -o /dev/null -w '%{http_code}' http://127.0.0.1:8040/api/alerts 2>/dev/null || true)
    if [[ "$code" == 401 ]]; then pass "The dashboard is closed without one"
    elif [[ "$code" == 200 ]]; then fail "The dashboard opens without a sign-in. Run: sudo systemctl restart vela"; fi
  else pass "Off: anyone on the lab network can open the dashboard (turn it on: sudo vela-accounts add NAME --level admin)"; fi
fi

if [[ "$ROOT" == yes ]] && command -v vela-https >/dev/null && [[ "$ROLE" != sensor || -f /etc/vela/tls/vela.crt ]]; then
  section "Https"
  if [[ -f /etc/vela/tls/off || ! -f /etc/vela/tls/vela.crt ]]; then warn "Https is off: passwords cross the lab network unprotected (turn it on: sudo vela-https on)"
  elif curl -fsS -m 5 --cacert /etc/vela/tls/vela.crt -o /dev/null https://localhost:8443/api/health 2>/dev/null; then pass "Vela answers over https on port 8443"
  else fail "Vela does not answer over https (sudo systemctl restart vela, wait 1 minute, check again)"; fi
  out=$(vela-https 2>&1); [[ "$out" != *NOTE* ]] || warn "${out##*NOTE  }"
fi

if [[ "$ROOT" == yes ]] && grep -q '^VELA_CTFD_URL=.' /etc/vela/vela.env 2>/dev/null; then
  section "CTFd"
  if curl -fsS -m 10 --cacert /etc/vela/tls/vela.crt -o /dev/null https://localhost:8444/login 2>/dev/null; then pass "CTFd answers on port 8444"
  else fail "CTFd does not answer (sudo vela-ctfd shows why; or: sudo systemctl restart vela, wait 1 minute, check again)"; fi
fi

if [[ "$ROOT" == yes ]] && grep -q '^VELA_HELPER_URL=.' /etc/vela/vela.env 2>/dev/null && command -v vela-helper >/dev/null; then
  section "AI triage helper"
  if vela-helper >/dev/null 2>&1; then pass "The AI helper answers"
  else fail "The AI helper does not answer (sudo vela-helper shows why)"; fi
fi

students=$(getent group vela-student | cut -d: -f4 | tr ',' ' ')
if [[ -n "$students" ]]; then
  section "Student accounts"
  for s in $students; do
    extra=$(id -nG "$s" 2>/dev/null | tr ' ' '\n' | grep -xE 'root|sudo|adm|docker|disk|shadow|lxd|incus-admin|libvirt' | xargs || true)
    [[ -z "$extra" ]] && pass "$s has no extra rights" || fail "$s has extra rights (group $extra). Take them away: sudo gpasswd -d $s ${extra%% *}"
  done
  if [[ "$ROOT" == yes ]] && command -v sshd >/dev/null; then
    grep -qix "denygroups vela-student" <<<"$(sshd -T 2>/dev/null)" && pass "Student accounts cannot use ssh" || fail "Student accounts can use ssh. Run: sudo vela-setup --student ${students%% *}"
  fi
  if [[ "$ROOT" == yes ]]; then
    [[ -f /etc/polkit-1/rules.d/10-vela-student.rules ]] && pass "Student accounts cannot restart this device" || fail "Student accounts can restart this device. Run: sudo vela-setup --student ${students%% *}"
  fi
fi

if [[ "$(recorded DESKTOP)" == yes ]]; then
  section "Desktop (--desktop)"
  dpkg -s xfce4-session lightdm >/dev/null 2>&1 && pass "Xfce desktop installed" || fail "Desktop not installed. Run on the update network: sudo vela-setup --desktop"
  [[ "$(systemctl get-default)" == graphical.target ]] && systemctl is-active --quiet lightdm && pass "Sign-in screen on, at every start" || fail "Sign-in screen not running. Run: sudo vela-setup --desktop"
  [[ "$(systemctl is-enabled sleep.target 2>/dev/null)" == masked && "$(systemctl is-enabled suspend.target 2>/dev/null)" == masked ]] && pass "Never sleeps" || fail "This device could go to sleep. Run: sudo vela-setup --desktop"
  case "$(recorded BROWSER)" in
    brave) command -v brave-browser >/dev/null && pass "Browser: Brave" || warn "Brave not installed. On the update network: sudo vela-setup, or sudo vela-setup --browser firefox" ;;
    firefox) command -v firefox-esr >/dev/null && pass "Browser: Firefox ESR" || warn "Firefox not installed. Run sudo vela-setup on the update network" ;;
  esac
fi

echo ""
if (( FAILS == 0 )); then printf '%sREADY: %s passed with %d warning(s).%s\n' "$G" "$NAME" "$WARNS" "$N"
else printf '%sNOT READY: %d FAIL line(s), %d warning(s). Fix the FAIL lines and run again.%s\n' "$R" "$FAILS" "$WARNS" "$N"; fi
exit "$FAILS"
