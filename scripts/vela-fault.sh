#!/bin/bash
# vela-fault.sh: plant and clear named, harmless faults on a lab endpoint, for
# troubleshooting labs. Installed by vela-setup as the command vela-fault.
# Guide: docs/range-tools.md. Which faults each team gets: the instructor packet.
#
#   vela-fault list                          every fault, what students see
#   sudo vela-fault plant busy-cpu slow-link plant one or more faults
#   sudo vela-fault plant exposed            Lab 2's "exposed" services
#   sudo vela-fault status                   what is planted now
#   sudo vela-fault clear slow-link          clear one fault
#   sudo vela-fault clear all                clear everything this tool planted
#   sudo vela-fault reset-firewall           remove the students' host firewall table
#
# Options for plant:
#   --as ADDRESS     duplicate-address: the address to copy (required)
#   --gateway A      wrong-gateway: the wrong router address (default .254 in
#                    the device's own network, which nothing answers)
#   --profile P      address faults: the NetworkManager profile (default
#                    vela-lab; a Wi-Fi endpoint names its Wi-Fi profile)
#   --auto-clear M   clear everything by itself after M minutes (a safety net
#                    when an address fault will cut the administrator's ssh)
#   --seconds S      adapter-off: how long the adapter stays down (default 60)
# Option for reset-firewall:
#   --table T        the nftables table the students made (default lab_host)
#
# Every planted thing is labeled vela-lab so it is never mistaken for a real
# problem later. Faults stay on this device and the lab network: none sends
# traffic, and none touches a router. Address faults take effect 3 seconds
# after the command returns, so an ssh session sees the result printed first.
# State lives in /var/lib/vela/faults; clear uses it to put things back.
# Status: written 2026-12-15, NOT yet run on lab gear.
set -euo pipefail

STATE=/var/lib/vela/faults ROLEFILE=/etc/vela/lab-role
die()  { printf 'vela-fault: %s\n' "$*" >&2; exit 1; }
ok()   { printf '  OK    %s\n' "$*"; }
note() { printf '  NOTE  %s\n' "$*"; }
recorded() { [[ -r "$ROLEFILE" ]] && grep -E "^$1=" "$ROLEFILE" | tail -1 | cut -d= -f2- || true; }
IFACE=$(recorded LAB_IFACE); IFACE=${IFACE:-eth0}
ADDRESS=$(recorded ADDRESS)
log() { logger -t vela-fault "$* (by ${SUDO_USER:-root})" 2>/dev/null || true; }

# name | layer | what students see
CATALOG='busy-cpu|device|One process (vela-lab-indexer) near 100 % CPU; load average climbs
memory-hog|device|Available memory low (free -h); swapping; everything sluggish
full-disk|device|The root disk 95 % full or more (df -h); a large file /var/log/vela-lab-cache.log
slow-link|link|Lab port forced to 10 Mb/s (ethtool); ping looks normal, transfers about 100 times slower
exposed|service|Three labeled services: vela-lab-share (TCP 8000), vela-lab-legacy (TCP 2323), vela-lab-local (TCP 5000, this device only)
wrong-mask|address|Lab address with mask /28: reaches some lab devices but not others
duplicate-address|address|Lab address copied from another device (--as): both drop in and out
dhcp-no-answer|address|Profile switched to DHCP (automatic); with no DHCP server answering, a 169.254 address
wrong-gateway|address|Gateway set to an address nothing answers (.254): its own network works, other networks fail
adapter-off|link|The lab network adapter goes down, then comes back by itself after a set time (--seconds, default 60)'

known() { grep -q "^$1|" <<<"$CATALOG"; }
planted() { [[ -f "$STATE/$1" ]]; }
need_root() { [[ $EUID -eq 0 ]] || die "run with sudo."; }
need_nm() { command -v nmcli >/dev/null && systemctl is-active --quiet NetworkManager || die "address faults need NetworkManager."; }
prof_get() { nmcli -t -g "$2" con show "$1" 2>/dev/null; }
# Apply a profile change 3 seconds later, detached, so the reply reaches ssh first.
later_up() { setsid bash -c "sleep 3; nmcli con up '$1' >/dev/null 2>&1" </dev/null >/dev/null 2>&1 & }

AS="" GW="" PROFILE="vela-lab" AUTOCLEAR="" TABLE="lab_host" SECONDS_DOWN=60
parse_opts() {
  ARGS=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --as) AS="${2:-}"; shift 2 ;;
      --gateway) GW="${2:-}"; shift 2 ;;
      --profile) PROFILE="${2:-}"; shift 2 ;;
      --auto-clear) AUTOCLEAR="${2:-}"; shift 2 ;;
      --seconds) SECONDS_DOWN="${2:-}"; shift 2 ;;
      --table) TABLE="${2:-}"; shift 2 ;;
      -*) die "unknown option $1 (see --help)" ;;
      *) ARGS+=("$1"); shift ;;
    esac
  done
}

# ---------- plant ----------
plant_busy_cpu() {
  systemd-run --quiet --unit=vela-lab-indexer --description="vela-lab fault: runaway process" \
    bash -c 'exec -a vela-lab-indexer sh -c "while :; do :; done"'
  echo "unit=vela-lab-indexer" > "$STATE/busy-cpu"
}
plant_memory_hog() {
  local avail_kb bytes
  avail_kb=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
  bytes=$(( (avail_kb - 300 * 1024) * 1024 ))   # leave about 300 MB
  (( bytes > 256 * 1024 * 1024 )) || die "less than about 550 MB available already; nothing to hog."
  systemd-run --quiet --unit=vela-lab-cache --description="vela-lab fault: memory hog" \
    python3 -c "import time; a=bytearray($bytes); a[::4096]=b'x'*len(a[::4096]); time.sleep(10**9)"
  echo "unit=vela-lab-cache" > "$STATE/memory-hog"
  ok "Holding about $(( bytes / 1024 / 1024 )) MB"
}
plant_full_disk() {
  local avail_kb size_kb
  avail_kb=$(df -Pk / | awk 'NR==2 {print $4}')
  local total_kb; total_kb=$(df -Pk / | awk 'NR==2 {print $2}')
  size_kb=$(( avail_kb - total_kb * 3 / 100 ))   # leave about 3 % free
  (( size_kb > 0 )) || die "the disk is already 97 % full."
  fallocate -l "$(( size_kb ))K" /var/log/vela-lab-cache.log
  echo "file=/var/log/vela-lab-cache.log" > "$STATE/full-disk"
  ok "$(df -h / | awk 'NR==2 {print "Root disk now " $5 " used"}')"
}
plant_slow_link() {
  command -v ethtool >/dev/null || die "ethtool is not installed (sudo vela-setup on the update network installs it)."
  ethtool -s "$IFACE" speed 10 duplex full autoneg off
  echo "iface=$IFACE" > "$STATE/slow-link"
}
EXPOSED_UNITS=(vela-lab-share vela-lab-legacy vela-lab-local)
plant_exposed() {
  install -d -m 755 /opt/vela-lab/share
  printf 'item,count,location\nprojector bulbs,4,storage B\nHDMI cables,12,storage B\n' > /opt/vela-lab/share/old-inventory.csv
  unit() {  # unit NAME DESCRIPTION EXEC
    cat > "/etc/systemd/system/$1.service" <<EOF
[Unit]
Description=$2 (vela-lab practice service, planted by vela-fault)

[Service]
ExecStart=$3
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
  }
  unit vela-lab-share "Old file share" "/usr/bin/python3 -m http.server 8000 --directory /opt/vela-lab/share"
  unit vela-lab-legacy "Legacy service" "/bin/sh -c 'exec /usr/bin/nc -lk 2323'"
  unit vela-lab-local "Local status page" "/usr/bin/python3 -m http.server 5000 --bind 127.0.0.1 --directory /opt/vela-lab/share"
  systemctl daemon-reload
  systemctl enable --now "${EXPOSED_UNITS[@]}" >/dev/null 2>&1
  echo "units=${EXPOSED_UNITS[*]}" > "$STATE/exposed"
  ok "Listening: 8000 and 2323 on every address, 5000 on 127.0.0.1"
}
save_profile() {  # save the profile's address settings for clear
  printf 'profile=%s\nmethod=%s\naddresses=%s\ngateway=%s\n' "$PROFILE" \
    "$(prof_get "$PROFILE" ipv4.method)" "$(prof_get "$PROFILE" ipv4.addresses)" "$(prof_get "$PROFILE" ipv4.gateway)" > "$STATE/$1"
}
address_fault_free() {
  local f; for f in wrong-mask duplicate-address dhcp-no-answer wrong-gateway; do
    planted "$f" && die "$f is already planted; plant only one address fault per device (clear it first)."
  done; true
}
plant_wrong_mask() {
  need_nm; address_fault_free
  local a; a=$(prof_get "$PROFILE" ipv4.addresses); a=${a%%,*}
  [[ -n "$a" ]] || die "profile $PROFILE has no fixed address."
  save_profile wrong-mask
  nmcli con modify "$PROFILE" ipv4.addresses "${a%/*}/28"; later_up "$PROFILE"
  ok "$PROFILE: ${a%/*}/28 in 3 seconds"
}
plant_duplicate_address() {
  need_nm; address_fault_free
  [[ "$AS" =~ ^10\.44\.[0-9]{1,3}\.[0-9]{1,3}$ ]] || die "duplicate-address needs --as and a lab address (for example --as 10.44.0.61)."
  local a; a=$(prof_get "$PROFILE" ipv4.addresses); a=${a%%,*}
  [[ "${a%/*}" != "$AS" ]] || die "$AS is already this device's own address."
  save_profile duplicate-address
  nmcli con modify "$PROFILE" ipv4.addresses "$AS/${a#*/}"; later_up "$PROFILE"
  ok "$PROFILE: $AS (copied) in 3 seconds"
}
plant_dhcp_no_answer() {
  need_nm; address_fault_free
  save_profile dhcp-no-answer
  nmcli con modify "$PROFILE" ipv4.method auto ipv4.addresses "" ipv4.gateway ""; later_up "$PROFILE"
  ok "$PROFILE: DHCP (automatic) in 3 seconds. A 169.254 address appears only once no DHCP server answers (rsw-fault dhcp-off)"
}
plant_wrong_gateway() {
  need_nm; address_fault_free
  local a; a=$(prof_get "$PROFILE" ipv4.addresses); a=${a%%,*}
  [[ -n "$a" ]] || die "profile $PROFILE has no fixed address."
  local gw=${GW:-${a%.*}.254}
  [[ "$gw" =~ ^10\.44\.[0-9]{1,3}\.[0-9]{1,3}$ ]] || die "--gateway takes a lab address (for example --gateway 10.44.1.254)."
  [[ "$gw" != "${a%/*}" ]] || die "$gw is this device's own address."
  save_profile wrong-gateway
  nmcli con modify "$PROFILE" ipv4.gateway "$gw"; later_up "$PROFILE"
  ok "$PROFILE: gateway $gw in 3 seconds"
}
plant_adapter_off() {
  need_nm
  [[ "$SECONDS_DOWN" =~ ^[0-9]+$ ]] && (( SECONDS_DOWN >= 5 && SECONDS_DOWN <= 3600 )) || die "--seconds is 5 to 3600 (how long the adapter stays down)."
  printf 'profile=%s\nseconds=%s\n' "$PROFILE" "$SECONDS_DOWN" > "$STATE/adapter-off"
  # A transient unit takes the adapter down 3 s from now (so this reply reaches
  # ssh first) and brings it back after SECONDS_DOWN, on its own, even if the
  # administrator's session is gone by then. clear stops it and brings it up.
  systemctl reset-failed vela-fault-adapter >/dev/null 2>&1 || true
  systemd-run --quiet --unit=vela-fault-adapter --description="vela-lab fault: adapter off for ${SECONDS_DOWN}s" \
    bash -c "sleep 3; nmcli con down '$PROFILE' >/dev/null 2>&1; sleep $SECONDS_DOWN; nmcli con up '$PROFILE' >/dev/null 2>&1; rm -f '$STATE/adapter-off'"
  ok "$PROFILE goes down in 3 seconds and comes back on its own after ${SECONDS_DOWN}s. Bring it back now: sudo vela-fault clear adapter-off"
}

# ---------- clear ----------
val() { grep -E "^$2=" "$STATE/$1" | cut -d= -f2-; }
clear_one() {
  local f=$1
  planted "$f" || { note "$f is not planted"; return 0; }
  case "$f" in
    busy-cpu|memory-hog) systemctl stop "$(val "$f" unit)" >/dev/null 2>&1 || true ;;
    full-disk) rm -f /var/log/vela-lab-cache.log ;;
    slow-link) ethtool -s "$(val "$f" iface)" autoneg on || true ;;
    exposed)
      systemctl disable --now "${EXPOSED_UNITS[@]}" >/dev/null 2>&1 || true
      for u in "${EXPOSED_UNITS[@]}"; do rm -f "/etc/systemd/system/$u.service"; done
      rm -rf /opt/vela-lab/share; rmdir /opt/vela-lab 2>/dev/null || true
      systemctl daemon-reload ;;
    wrong-mask|duplicate-address|dhcp-no-answer|wrong-gateway)
      need_nm
      local p; p=$(val "$f" profile)
      nmcli con modify "$p" ipv4.method "$(val "$f" method)" ipv4.addresses "$(val "$f" addresses)" ipv4.gateway "$(val "$f" gateway)"
      later_up "$p" ;;
    adapter-off)
      need_nm
      systemctl stop vela-fault-adapter >/dev/null 2>&1 || true
      systemctl reset-failed vela-fault-adapter >/dev/null 2>&1 || true
      nmcli con up "$(val "$f" profile)" >/dev/null 2>&1 || true ;;
  esac
  rm -f "$STATE/$f"; log "cleared $f"; ok "Cleared $f"
}

# ---------- commands ----------
CMD="${1:-}"; [[ $# -gt 0 ]] && shift
case "$CMD" in
  list)
    printf '%-18s %-8s %s\n' FAULT LAYER "WHAT STUDENTS SEE"
    while IFS='|' read -r n l w; do printf '%-18s %-8s %s\n' "$n" "$l" "$w"; done <<<"$CATALOG" ;;
  status)
    mkdir -p "$STATE"; any=no
    for f in "$STATE"/*; do [[ -f "$f" ]] || continue; any=yes; echo "planted: ${f##*/} ($(tr '\n' ' ' < "$f"))"; done
    [[ "$any" == yes ]] || echo "No faults planted by vela-fault."
    grep -q vela-fault-autoclear <<<"$(systemctl list-timers --all 2>/dev/null)" && echo "Auto-clear is scheduled (systemctl list-timers vela-fault-autoclear)" || true ;;
  plant)
    need_root; parse_opts "$@"; mkdir -p "$STATE"
    [[ ${#ARGS[@]} -gt 0 ]] || die "name at least one fault (vela-fault list)."
    [[ "$(recorded ROLE)" == endpoint ]] || die "faults are planted on endpoints only (this is $(recorded NAME), role $(recorded ROLE))."
    order=(); last=()
    for f in "${ARGS[@]}"; do
      known "$f" || die "no fault named $f (vela-fault list)."
      planted "$f" && die "$f is already planted (sudo vela-fault clear $f first)."
      # slow-link last, so it never slows the rest of the planting.
      [[ "$f" == slow-link ]] && last+=("$f") || order+=("$f")
    done
    for f in "${order[@]}" "${last[@]}"; do
      echo "Planting $f"; "plant_${f//-/_}"; log "planted $f"
    done
    if [[ -n "$AUTOCLEAR" ]]; then
      [[ "$AUTOCLEAR" =~ ^[0-9]+$ ]] || die "--auto-clear takes whole minutes."
      systemctl stop vela-fault-autoclear.timer >/dev/null 2>&1 || true
      systemd-run --quiet --unit=vela-fault-autoclear --on-active="${AUTOCLEAR}m" "$(readlink -f "$0")" clear all
      ok "Everything clears by itself in $AUTOCLEAR minutes"
    fi
    echo "Done. sudo vela-fault status lists what is planted; sudo vela-fault clear all puts it back." ;;
  clear)
    need_root; parse_opts "$@"; mkdir -p "$STATE"
    [[ ${#ARGS[@]} -gt 0 ]] || die "name a fault, or all."
    if [[ "${ARGS[0]}" == all ]]; then
      ARGS=(); for f in "$STATE"/*; do [[ -f "$f" ]] && ARGS+=("${f##*/}"); done
      # Address faults last: they may cut this ssh session.
      for f in "${ARGS[@]}"; do [[ "$f" == wrong-mask || "$f" == duplicate-address || "$f" == dhcp-no-answer || "$f" == wrong-gateway || "$f" == adapter-off ]] || clear_one "$f"; done
      for f in "${ARGS[@]}"; do [[ "$f" == wrong-mask || "$f" == duplicate-address || "$f" == dhcp-no-answer || "$f" == wrong-gateway || "$f" == adapter-off ]] && clear_one "$f"; done
      systemctl stop vela-fault-autoclear.timer >/dev/null 2>&1 || true
      [[ ${#ARGS[@]} -gt 0 ]] || echo "Nothing planted."
    else
      for f in "${ARGS[@]}"; do known "$f" || die "no fault named $f"; clear_one "$f"; done
    fi
    echo "Then run: sudo vela-check" ;;
  reset-firewall)
    need_root; parse_opts "$@"
    [[ "$TABLE" != vela_* ]] || die "tables named vela_... belong to Vela's own guards; never removed here."
    if nft list table inet "$TABLE" >/dev/null 2>&1; then nft delete table inet "$TABLE"; ok "Removed the students' table inet $TABLE"; log "removed nft table inet $TABLE"
    else note "No table inet $TABLE. Tables now: $(nft list tables 2>/dev/null | tr '\n' ' ')"; fi ;;
  -h|--help|"") sed -n 2,30p "$0" ;;
  *) die "unknown command $CMD (see --help)" ;;
esac
