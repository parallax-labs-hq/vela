#!/bin/bash
# vela-bench-run.sh: run ADR 0001 benchmarks 1, 2 and 6 hands-free on an
# installed sensor (sen-N1). It sets the sensor up for each test, runs
# vela-bench.sh, puts every setting back, and prints the rows to paste into
# ADR 0001.
#
#   sudo bash vela-bench-run.sh 1        idle: OS + Docker, Vela stopped (10 min)
#   sudo bash vela-bench-run.sh 2        Suricata + ET Open under replayed load (15 min)
#   sudo bash vela-bench-run.sh 6        one class period of logs (50 min)
#   sudo bash vela-bench-run.sh all      1, then 2, then 6 (about 80 min)
#
# One line, no clone needed (works on a sensor installed from main):
#   curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/phase-2/scripts/bench/vela-bench-run.sh | sudo bash -s -- all
#
# Options (environment variables, all optional):
#   VELA_BENCH_MINUTES=5     shorter runs for a quick check (default: the ADR times)
#   VELA_BENCH_LOAD_MB=100   size of the looped synthetic background pcap (tests 2 and 6)
#   VELA_BENCH_MBPS=50       replay speed; raise to 100, 200 to find the limit
#
# Safety: traffic is synthetic and stays on the test link, a virtual cable
# inside this computer with no address and no bridge (scripts/vela-test-link.sh).
# Nothing touches any real network, so it is fine on a closed lab bench.
# /etc/vela/vela.env is copied before any change and restored at the end,
# including after Ctrl+C.
set -uo pipefail
# The whole script sits in one { } block so bash reads all of it before it
# runs any of it (safe when piped from curl).
{

WHAT="${1:-}"
VELA_DIR="${VELA_DIR:-/opt/vela}"
ENV_FILE="${VELA_ENV_FILE:-/etc/vela/vela.env}"
LOAD_MB="${VELA_BENCH_LOAD_MB:-100}"
MBPS="${VELA_BENCH_MBPS:-50}"
MINUTES="${VELA_BENCH_MINUTES:-}"

case "$WHAT" in 1|2|6|all) ;; *) sed -n 2,22p "$0" 2>/dev/null || echo "usage: vela-bench-run.sh 1|2|6|all"; exit 1 ;; esac
[[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 1; }
[[ -f "$ENV_FILE" ]] || { echo "No $ENV_FILE. Install Vela first (Lab 0A)." >&2; exit 1; }
[[ -x "$VELA_DIR/scripts/bench/vela-bench.sh" || -f "$VELA_DIR/scripts/bench/vela-bench.sh" ]] || { echo "No $VELA_DIR/scripts/bench/vela-bench.sh. Install Vela first (Lab 0A)." >&2; exit 1; }
grep -qE '^VELA_MODE=LIVE' "$ENV_FILE" && { echo "This sensor is in LIVE mode. Benchmarks run in TEST mode only; switch back first." >&2; exit 1; }

BENCH="$VELA_DIR/scripts/bench/vela-bench.sh"
LINK="$VELA_DIR/scripts/vela-test-link.sh"
STAMP=$(date +%Y%m%d-%H%M)
BACKUP="$ENV_FILE.before-bench-$STAMP"
DATA_ROOT=$(grep -E '^VELA_DATA_ROOT=' "$ENV_FILE" | cut -d= -f2-); DATA_ROOT=${DATA_ROOT:-/var/lib/vela}
RESULTS="$DATA_ROOT/bench/results-$STAMP.md"
mkdir -p "$DATA_ROOT/bench"
CHANGED=0
say() { printf '\n== %s\n' "$*"; }

restore() {
  if (( CHANGED )); then
    say "Putting the sensor back the way it was"
    cp "$BACKUP" "$ENV_FILE"
    systemctl restart vela
    bash "$LINK" down >/dev/null 2>&1 || true
    CHANGED=0
    echo "Restored $ENV_FILE (copy kept at $BACKUP) and removed the test link."
  fi
  systemctl is-active --quiet vela || systemctl start vela
}
trap restore EXIT
trap 'echo; echo "Stopping early; the summary for this test still prints."' INT

set_env() {  # set_env KEY VALUE: replace the line or add it
  if grep -qE "^$1=" "$ENV_FILE"; then sed -i "s|^$1=.*|$1=$2|" "$ENV_FILE"; else echo "$1=$2" >> "$ENV_FILE"; fi
}

run_bench() {  # run_bench TEST
  local t=$1
  # vela-bench.sh prints the row; keep a copy for the summary at the end.
  local out; out=$(mktemp)
  bash "$BENCH" "$t" ${MINUTES:+"$MINUTES"} | tee -i "$out"
  sed -n '/^| /p' "$out" >> "$RESULTS"; rm -f "$out"
}

test1() {
  say "Test 1: idle (OS + Docker, Vela stopped)"
  systemctl stop vela
  run_bench 1
  systemctl start vela
}

load_up() {
  (( CHANGED )) && return 0
  say "Setting up the test link and benchmark load ($LOAD_MB MB looped at $MBPS Mbps)"
  cp "$ENV_FILE" "$BACKUP"; CHANGED=1
  bash "$LINK" up || { echo "Could not create the test link; nothing was benchmarked." >&2; return 1; }
  set_env VELA_TEST_SOURCE veth
  set_env VELA_CAPTURE_IFACE vela-test0
  set_env VELA_BENCH_LOAD_MB "$LOAD_MB"
  set_env VELA_BENCH_MBPS "$MBPS"
  systemctl restart vela
  echo -n "Waiting for the replay to start the load (building the pcap takes a minute or two) "
  local replay i
  for i in $(seq 1 120); do
    replay=$(docker ps --format '{{.Names}}' | grep -m1 replay || true)
    if [[ -n "$replay" ]] && docker logs "$replay" 2>&1 | grep -q "benchmark load"; then echo " ready."; return 0; fi
    if [[ -n "$replay" ]] && docker logs "$replay" 2>&1 | grep -q "REFUSING"; then
      echo; docker logs "$replay" 2>&1 | grep REFUSING; echo "The replay refused to start; nothing was benchmarked." >&2; return 1
    fi
    echo -n "."; sleep 5
  done
  echo; echo "The load did not start within 10 minutes. Check: sudo docker logs $replay" >&2
  return 1
}

test2() { load_up || return 1; say "Test 2: Suricata + ET Open under replayed load"; run_bench 2; }
test6() { load_up || return 1; say "Test 6: one class period of logs"; run_bench 6; }

{
  echo "# Vela benchmarks on $(hostname -s), $(date '+%Y-%m-%d %H:%M')"
  echo
  echo "Load: $LOAD_MB MB synthetic pcap looped at $MBPS Mbps on the test link. Model: $( (tr -d "\0" < /proc/device-tree/model) 2>/dev/null || uname -m), RAM $(awk '/MemTotal/{printf "%.1f GB", $2/1048576}' /proc/meminfo)."
  echo
  echo "| # | Result |"
  echo "|---|---|"
} > "$RESULTS"

case "$WHAT" in
  1) test1 ;;
  2) test2 ;;
  6) test6 ;;
  all) test1; test2 && test6 ;;
esac
restore

say "Results (also saved in $RESULTS)"
cat "$RESULTS"
echo
echo "Paste the rows into the ADR 0001 table, or send the file to chat. Numbers only; no captures."
exit 0
}
