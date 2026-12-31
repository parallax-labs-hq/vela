#!/bin/bash
# vela-play.sh: run range plays, the named, pre-scoped steps of a lab, the
# same way every class. Installed by vela-setup as the command vela-play.
# Guide: docs/range-tools.md.
#
#   vela-play list                    the plays on this device
#   sudo vela-play scope cyb-p05       load a lab's scope (sen-RT only):
#                                     /etc/vela/scope.txt lists its targets;
#                                     on an endpoint it only records the lab
#                                     id, for setup plays such as accounts
#   vela-play scope                   show the loaded scope
#   sudo vela-play scope off          unload it: red-team plays refuse to run
#   sudo vela-play arp-path --start   run a play (each play lists its actions)
#   vela-play arp-path --help         what a play does, its labs and actions
#   sudo vela-play install FILE       add a play pack (.tar.gz from the
#                                     instructor site); later installs replace it
#   vela-play log                     the last 40 runs on this device
#
# Two kinds of play:
#   red-team plays run on sen-RT1/sen-RT2 only. Before every run this tool
#     checks that the red-team guard is on, a lab scope is loaded, the play
#     belongs to that lab, every target is listed in the scope, every target
#     is inside the lab range 10.44.0.0/16 and is reached through the lab
#     port. Any failed check stops the play before it sends a packet. Plays
#     never target anything outside 10.44.0.0/16, whatever a scope file
#     says: an external network (even a Volenti-marked one) is never a play
#     target (hard rule 2).
#   setup plays run on an endpoint (made-up accounts, practice services,
#     background traffic). They listen on the lab address only. The honeypot
#     (sen-H1) has one of its own, honeypot --reset.
#
# Every run is logged in /var/log/vela/plays.log and the system journal.
# Status: written 2026-12-15, NOT yet run on lab gear.
set -euo pipefail

ROLEFILE=/etc/vela/lab-role SCOPE=/etc/vela/scope.txt LABFILE=/etc/vela/range-lab
SHARE=/usr/local/share/vela/range PACKDIR=/var/lib/vela/plays STATE_ROOT=/var/lib/vela/play-state
LOGFILE=/var/log/vela/plays.log
PLAY_DIRS=("$PACKDIR" "$SHARE/plays")
[[ -n "${VELA_RANGE_DIR:-}" ]] && PLAY_DIRS=("$VELA_RANGE_DIR/plays" "${PLAY_DIRS[@]}") && SHARE="$VELA_RANGE_DIR"   # for testing from a checkout

say()  { printf '%s\n' "$*"; }
ok()   { printf '  OK    %s\n' "$*"; }
note() { printf '  NOTE  %s\n' "$*"; }
die()  { printf 'vela-play: %s\n' "$*" >&2; exit 1; }
recorded() { [[ -r "$1" ]] && grep -E "^$2=" "$1" | tail -1 | cut -d= -f2- || true; }
ROLE=$(recorded "$ROLEFILE" ROLE) NAME=$(recorded "$ROLEFILE" NAME) IFACE=$(recorded "$ROLEFILE" LAB_IFACE)
HOME_ADDR=$(recorded "$ROLEFILE" ADDRESS)
LAB_ADDR=$(recorded /etc/vela/zone ADDRESS); LAB_ADDR=${LAB_ADDR:-$HOME_ADDR}   # after vela-zone, the zone address
ACTIVE_LAB=$(recorded "$LABFILE" LAB)

logrun() {
  mkdir -p "${LOGFILE%/*}" 2>/dev/null || true
  local line; line="$(date -u +%Y-%m-%dT%H:%M:%SZ) $NAME ${SUDO_USER:-$(id -un)} $*"
  echo "$line" >> "$LOGFILE" 2>/dev/null || true
  logger -t vela-play "$*" 2>/dev/null || true
}

# ---------- address checks (python3 is on every lab device) ----------
in_lab_range() { python3 -c 'import ipaddress,sys
n=ipaddress.ip_network(sys.argv[1],strict=False)
sys.exit(0 if n.subnet_of(ipaddress.ip_network("10.44.0.0/16")) else 1)' "$1" 2>/dev/null; }
scope_entries() { [[ -r "$SCOPE" ]] && sed -e 's/#.*//' -e 's/[[:space:]]//g' "$SCOPE" | grep -v '^$' || true; }
in_scope() {  # in_scope ADDRESS: exit status 0 when listed (or inside a listed network)
  python3 -c 'import ipaddress,sys
a=ipaddress.ip_address(sys.argv[1])
sys.exit(0 if any(a in ipaddress.ip_network(n,strict=False) for n in sys.argv[2:]) else 1)' "$1" $(scope_entries) 2>/dev/null
}
# Plays call target ADDRESS for every address they send to. It stops the play
# unless the address is in the lab range, in the loaded scope, and routed out
# of the lab port.
target() {
  local a=$1
  [[ "$a" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]] || die "STOP: '$a' is not an IPv4 address."
  in_lab_range "$a/32" || die "STOP: $a is outside the lab range 10.44.0.0/16. Plays never reach it."
  in_scope "$a" || die "STOP: $a is not in the loaded scope ($ACTIVE_LAB). cat $SCOPE lists what is."
  local dev; dev=$(ip -o route get "$a" 2>/dev/null | sed -nE 's/.* dev ([^ ]+).*/\1/p')
  [[ "$dev" == "$IFACE" ]] || die "STOP: $a would leave through '${dev:-nothing}', not the lab port $IFACE."
}
# target_net CIDR: the same checks for a whole network (a ping sweep); it must
# sit inside a network the scope lists.
target_net() {
  local n=$1
  in_lab_range "$n" || die "STOP: $n is outside the lab range 10.44.0.0/16."
  python3 -c 'import ipaddress,sys
n=ipaddress.ip_network(sys.argv[1],strict=False)
sys.exit(0 if any(n.subnet_of(ipaddress.ip_network(s,strict=False)) for s in sys.argv[2:]) else 1)' "$n" $(scope_entries) \
    || die "STOP: $n is not inside a network listed in the loaded scope ($ACTIVE_LAB)."
  local first; first=$(python3 -c 'import ipaddress,sys; print(next(ipaddress.ip_network(sys.argv[1],strict=False).hosts()))' "$n")
  local dev; dev=$(ip -o route get "$first" 2>/dev/null | sed -nE 's/.* dev ([^ ]+).*/\1/p')
  [[ "$dev" == "$IFACE" ]] || die "STOP: $n would leave through '${dev:-nothing}', not the lab port $IFACE."
}
scope_nets() { local e; for e in $(scope_entries); do [[ "$e" == */* && "$e" != */32 ]] || continue; target_net "$e"; echo "$e"; done; }
# All scope addresses that are single hosts (networks are skipped), checked.
scope_hosts() { local e; for e in $(scope_entries); do [[ "$e" == */* && "$e" != */32 ]] && continue; e=${e%/32}; target "$e"; echo "$e"; done; }

guard_on() {
  systemctl is-active --quiet vela-rt-guard 2>/dev/null && nft list table inet vela_rt_guard >/dev/null 2>&1
}
need_tool() { local t; for t; do command -v "$t" >/dev/null || die "$t is not installed. Run sudo vela-setup on the update network (it installs the red-team tools)."; done; }

# Background helpers: each play process runs as its own systemd unit, so it
# survives the ssh session and stops cleanly.
bg_start() {  # bg_start ID COMMAND...
  local id=$1; shift
  systemctl is-active --quiet "vela-play-$id" 2>/dev/null && { note "vela-play-$id is already running"; return 0; }
  systemctl reset-failed "vela-play-$id" >/dev/null 2>&1 || true
  systemd-run --quiet --unit="vela-play-$id" --description="Vela range play $PLAY ($id)" "$@"
  ok "Started vela-play-$id (journalctl -u vela-play-$id shows its output)"
}
bg_stop() { local id; for id; do systemctl stop "vela-play-$id" >/dev/null 2>&1 && ok "Stopped vela-play-$id" || note "vela-play-$id was not running"; done; }
bg_status() { local id; for id; do systemctl is-active --quiet "vela-play-$id" 2>/dev/null && say "  running  vela-play-$id" || say "  stopped  vela-play-$id"; done; }

find_play() {
  local d; for d in "${PLAY_DIRS[@]}"; do [[ -f "$d/$1.play" ]] && { echo "$d/$1.play"; return 0; }; done; return 1
}
meta() { sed -nE "s/^# $2: //p" "$1" | head -1; }   # meta FILE KEY

# ---------- commands ----------
CMD="${1:-}"; [[ $# -gt 0 ]] && shift
case "$CMD" in
  ""|-h|--help) sed -n 2,30p "$0"; exit 0 ;;
  list)
    printf '%-16s %-8s %-28s %s\n' PLAY RUNS-ON LABS SUMMARY
    seen=" "
    for d in "${PLAY_DIRS[@]}"; do
      for f in "$d"/*.play; do
        [[ -f "$f" ]] || continue; n=${f##*/}; n=${n%.play}
        [[ "$seen" == *" $n "* ]] && continue; seen+="$n "
        printf '%-16s %-8s %-28s %s\n' "$n" "$(meta "$f" runs-on)" "$(meta "$f" labs)" "$(meta "$f" summary)"
      done
    done
    [[ -d "$PACKDIR" ]] || say "(No play pack installed. Red-team plays come in the pack from the instructor site: sudo vela-play install FILE)"
    exit 0 ;;
  log) tail -n 40 "$LOGFILE" 2>/dev/null || say "No runs logged yet."; exit 0 ;;
  scope)
    want="${1:-}"
    if [[ -z "$want" ]]; then
      if [[ -n "$ACTIVE_LAB" && -r "$SCOPE" ]]; then say "Scope loaded: $ACTIVE_LAB ($SCOPE)"; cat "$SCOPE"
      else say "No scope loaded. Red-team plays will not run. Load one: sudo vela-play scope LAB (for example cyb-p05)"; fi
      exit 0
    fi
    [[ $EUID -eq 0 ]] || die "run with sudo."
    if [[ "$want" == off ]]; then rm -f "$SCOPE" "$LABFILE"; logrun "scope off"; ok "Scope unloaded: red-team plays refuse to run"; exit 0; fi
    [[ "$want" =~ ^(cyb|net)-p?[0-9]{2}$ ]] || die "a lab id looks like cyb-p05, net-p03 or net-12 (labs.json ids)."
    if [[ "$ROLE" == endpoint ]]; then
      # Endpoints never get a target list (they run setup plays only); this just
      # records which lab is running, so setup plays such as accounts find that
      # lab's files in the pack's data/ folder.
      install -d -m 755 /etc/vela
      printf 'LAB=%s\nSET=%s\nBY=%s\n' "$want" "$(date -u +%Y-%m-%dT%H:%MZ)" "${SUDO_USER:-root}" > "$LABFILE"
      logrun "lab $want"
      ok "Lab $want set on this endpoint for setup plays (no targets: endpoints never run attacks)"
      exit 0
    fi
    [[ "$ROLE" == redteam ]] || die "scopes are loaded on the red-team workstation (sen-RT1, sen-RT2), and lab ids on endpoints, only."
    src=""; for d in "$PACKDIR/scopes" "$SHARE/scopes"; do [[ -f "$d/$want.txt" ]] && { src="$d/$want.txt"; break; }; done
    [[ -n "$src" ]] || die "no scope for $want. Scopes on this device: $(ls "$SHARE/scopes" "$PACKDIR/scopes" 2>/dev/null | grep -oE '^[a-z]+-p?[0-9]+' | sort -u | xargs)"
    while read -r e; do
      [[ -z "$e" ]] && continue
      in_lab_range "$e" || die "the scope file $src lists $e, outside 10.44.0.0/16. Not loaded."
    done < <(sed -e 's/#.*//' -e 's/[[:space:]]//g' "$src" | grep -v '^$' || true)
    install -d -m 755 /etc/vela
    install -m 644 "$src" "$SCOPE"
    printf 'LAB=%s\nSET=%s\nBY=%s\n' "$want" "$(date -u +%Y-%m-%dT%H:%MZ)" "${SUDO_USER:-root}" > "$LABFILE"
    logrun "scope $want"
    ok "Scope $want loaded into $SCOPE:"; sed -e 's/#.*//' "$SCOPE" | grep -v '^[[:space:]]*$' | sed 's/^/          /'
    guard_on || note "The red-team guard is OFF. Plays will refuse until it is on: sudo systemctl start vela-rt-guard"
    exit 0 ;;
  install)
    [[ $EUID -eq 0 ]] || die "run with sudo."
    pack="${1:-}"; [[ -f "$pack" ]] || die "give the pack file (for example sudo vela-play install vela-plays.tar.gz)."
    tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
    tar -xzf "$pack" -C "$tmp" --no-same-owner
    [[ -d "$tmp/plays" ]] || die "$pack is not a play pack (no plays folder)."
    bad=$(find "$tmp" -mindepth 1 \( -type l -o ! \( -type f -o -type d \) \) | head -1)
    [[ -z "$bad" ]] || die "$pack holds a link or special file ($bad). Not installed."
    rm -rf "$PACKDIR"; install -d -m 755 "$PACKDIR"
    cp -r "$tmp"/. "$PACKDIR"/; chown -R root:root "$PACKDIR"; chmod -R go-w "$PACKDIR"
    logrun "install $(basename "$pack") $(sha256sum "$pack" | cut -c1-12)"
    extra=$(ls "$PACKDIR/plays" | sed -n 's/\.play$//p' | xargs); nd=$(find "$PACKDIR/data" -type f 2>/dev/null | wc -l)
    ok "Play pack installed in $PACKDIR: ${extra:-no extra plays}; $nd data file(s)"
    exit 0 ;;
esac

# ---------- run a play ----------
PLAY="$CMD"
[[ "$PLAY" =~ ^[a-z0-9-]+$ ]] || die "unknown command $PLAY (see --help)."
FILE=$(find_play "$PLAY") || die "no play named $PLAY on this device (vela-play list). Red-team and account plays come in the play pack."
RUNS_ON=$(meta "$FILE" runs-on) LABS=$(meta "$FILE" labs)
ACTION="run"
if [[ "${1:-}" == --help || "${1:-}" == -h ]]; then sed -e '/^!/q' "$FILE" | sed -e '/^!/d' -e 's/^# \?//'; exit 0; fi
if [[ "${1:-}" == --* ]]; then ACTION="${1#--}"; shift; fi
[[ "$ACTION" =~ ^[a-z][a-z0-9-]*$ ]] || die "bad action."
[[ $EUID -eq 0 ]] || die "run with sudo (sudo vela-play $PLAY${ACTION:+ --$ACTION})."

# Checks before anything runs.
case "$RUNS_ON" in
  redteam)
    [[ "$ROLE" == redteam ]] || die "$PLAY runs on the red-team workstation (sen-RT1) only; this is ${NAME:-an unprovisioned device}."
    if [[ "$ACTION" != stop && "$ACTION" != status ]]; then
      guard_on || die "STOP: the red-team guard is off. sudo systemctl start vela-rt-guard, then sudo vela-check."
      [[ -n "$ACTIVE_LAB" && -s "$SCOPE" ]] || die "STOP: no lab scope loaded. sudo vela-play scope LAB (one of: $LABS)."
      [[ " $LABS " == *" $ACTIVE_LAB "* ]] || die "STOP: $PLAY belongs to $LABS; the loaded scope is $ACTIVE_LAB."
      [[ -n "$IFACE" && -e "/sys/class/net/$IFACE" ]] || die "no lab port recorded. Run sudo vela-setup."
    fi ;;
  endpoint)
    [[ "$ROLE" == endpoint ]] || die "$PLAY runs on an endpoint (ep-01 ... ep-29) only; this is ${NAME:-an unprovisioned device}." ;;
  honeypot)
    [[ "$ROLE" == honeypot ]] || die "$PLAY runs on the honeypot (sen-H1) only; this is ${NAME:-an unprovisioned device}." ;;
  *) die "the play file $FILE has no valid runs-on line." ;;
esac

STATE_DIR="$STATE_ROOT/$PLAY"; mkdir -p "$STATE_DIR"
# Keys (account lists, word lists) live in the installed pack's data/ folder,
# whichever folder the play itself came from.
DATA_DIR="$(dirname "$(dirname "$FILE")")/data"; [[ -d "$PACKDIR/data" ]] && DATA_DIR="$PACKDIR/data"
# shellcheck source=/dev/null
source "$FILE"
fn="play_${ACTION//-/_}"
[[ "$ACTION" == start ]] && ! declare -F play_start >/dev/null && fn=play_run
declare -F "$fn" >/dev/null || die "$PLAY has no --$ACTION. Actions: $(declare -F | awk '{print $3}' | sed -nE 's/^play_//p' | tr _ - | sed 's/^run$/(none)/' | xargs)"
logrun "$PLAY --$ACTION lab=${ACTIVE_LAB:--} $*"
say "Range play $PLAY --$ACTION on $NAME${ACTIVE_LAB:+ (lab $ACTIVE_LAB)}"
"$fn" "$@"
logrun "$PLAY --$ACTION finished"
