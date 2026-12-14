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
#   sudo bash vela-bench-run.sh 3        Zeek alone under the same load (15 min; needs this branch installed)
#   sudo bash vela-bench-run.sh 4        Suricata + Zeek together (30 min; needs this branch installed)
#   sudo bash vela-bench-run.sh zeek     3, then 4
#
# One line, no clone needed (works on a sensor installed from main):
#   curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/phase-2/scripts/bench/vela-bench-run.sh | sudo bash -s -- all
#
# Options (environment variables, all optional):
#   VELA_BENCH_MINUTES=5     shorter runs for a quick check (default: the ADR times)
#   VELA_BENCH_LOAD_MB=100   size of the looped synthetic background pcap (tests 2 and 6)
#   VELA_BENCH_MBPS=50       replay speed for tests 2, 3, 4; raise to 100, 200 to find the limit
#   VELA_BENCH_CLASS_MBPS=10 replay speed for test 6 (a class period of lab traffic)
#   VELA_BENCH_MIN_FREE_GB=4 stop a test early if free disk space drops below this
#
# Disk: the synthetic load is thousands of tiny connections per second, so it
# writes logs much faster than a real class (about 1 GB per minute at 50 Mbps
# on a fast PC). The runner watches free space, stops early if it runs low,
# and empties the benchmark's synthetic logs and events when it finishes.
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
CLASS_MBPS="${VELA_BENCH_CLASS_MBPS:-10}"
MIN_FREE_GB="${VELA_BENCH_MIN_FREE_GB:-4}"
MINUTES="${VELA_BENCH_MINUTES:-}"

case "$WHAT" in 1|2|3|4|6|all|zeek) ;; *) sed -n 2,27p "$0" 2>/dev/null || echo "usage: vela-bench-run.sh 1|2|3|4|6|all|zeek"; exit 1 ;; esac
[[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 1; }
command -v docker >/dev/null || { echo "Docker is missing. Install Vela first (Lab 0A)." >&2; exit 1; }
grep -q 'deploy/server' /etc/systemd/system/vela.service 2>/dev/null && { echo "This is the Vela server (arx). The benchmarks are for a sensor (sen-N1)." >&2; exit 1; }
[[ -f "$ENV_FILE" ]] || { echo "No $ENV_FILE. Install Vela first (Lab 0A)." >&2; exit 1; }
[[ -x "$VELA_DIR/scripts/bench/vela-bench.sh" || -f "$VELA_DIR/scripts/bench/vela-bench.sh" ]] || { echo "No $VELA_DIR/scripts/bench/vela-bench.sh. Install Vela first (Lab 0A)." >&2; exit 1; }
grep -qE '^VELA_MODE=LIVE' "$ENV_FILE" && { echo "This sensor is in LIVE mode. Benchmarks run in TEST mode only; switch back first." >&2; exit 1; }

BENCH="$VELA_DIR/scripts/bench/vela-bench.sh"
LINK="$VELA_DIR/scripts/vela-test-link.sh"
STAMP=$(date +%Y%m%d-%H%M)
BACKUP="$ENV_FILE.before-bench-$STAMP"
DATA_ROOT=$(grep -E '^VELA_DATA_ROOT=' "$ENV_FILE" | cut -d= -f2-); DATA_ROOT=${DATA_ROOT:-/var/lib/vela}
LOG_ROOT=$(grep -E '^VELA_LOG_ROOT=' "$ENV_FILE" | cut -d= -f2-); LOG_ROOT=${LOG_ROOT:-/var/log/vela}
free_gb() { df -P -k "$1" 2>/dev/null | awk 'NR==2{printf "%d", $4/1048576}'; }
RESULTS="$DATA_ROOT/bench/results-$STAMP.md"
mkdir -p "$DATA_ROOT/bench"
CHANGED=0
ZEEK_ADDED=0
START_EPOCH=$(date +%s)
say() { printf '\n== %s\n' "$*"; }

clean_logs() {
  # The benchmark load is synthetic TEST traffic; its logs and stored events are
  # not worth keeping and can be many GB. Vela is stopped while this runs.
  local before after
  before=$(free_gb "$LOG_ROOT")
  for f in "$LOG_ROOT"/suricata/eve.json "$LOG_ROOT"/suricata/fast.log "$LOG_ROOT"/suricata/stats.log "$LOG_ROOT"/zeek/*.log; do
    [[ -f "$f" ]] && : > "$f"
  done
  rm -f "$LOG_ROOT"/suricata/*.gz "$LOG_ROOT"/suricata/*.json.[0-9]* 2>/dev/null
  # Remove only the events stored since the benchmark started; anything older stays.
  if [[ -f "$DATA_ROOT/store/vela.sqlite3" ]] && command -v python3 >/dev/null; then
    python3 - "$DATA_ROOT/store/vela.sqlite3" "$START_EPOCH" <<'PY' || echo "Could not trim stored events (not a problem)."
import sqlite3, sys
db = sqlite3.connect(sys.argv[1])
n = db.execute("DELETE FROM events WHERE received >= ?", (float(sys.argv[2]),)).rowcount
db.commit(); db.execute("VACUUM"); db.close()
print("Removed %d benchmark events from the event store." % n)
PY
  fi
  after=$(free_gb "$LOG_ROOT")
  echo "Emptied the benchmark's synthetic logs and stored events (free space ${before} GB -> ${after} GB)."
}

restore() {
  if (( CHANGED )); then
    say "Putting the sensor back the way it was"
    cp "$BACKUP" "$ENV_FILE"
    systemctl stop vela
    # A service outside the restored profiles (Zeek) is not stopped by the unit; stop it here.
    (( ZEEK_ADDED )) && docker ps -a --format '{{.Names}}' | grep 'vela-zeek' | xargs -r docker rm -f >/dev/null
    clean_logs
    systemctl start vela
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
  # Watchdog: if free space drops below MIN_FREE_GB, stop this test early (the summary still prints).
  ( while sleep 10; do
      f=$(free_gb "$LOG_ROOT"); [[ -n "$f" ]] || continue
      if (( f < MIN_FREE_GB )); then
        echo; echo "Free disk space is down to ${f} GB; stopping test $t early to protect the disk."
        pkill -INT -f "vela-bench.sh $t" ; break
      fi
    done ) &
  local dog=$!
  bash "$BENCH" "$t" ${MINUTES:+"$MINUTES"} | tee -i "$out"
  kill "$dog" 2>/dev/null; wait "$dog" 2>/dev/null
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

zeek_on() {
  [[ -f "$VELA_DIR/detego/zeek/vela-zeek.sh" ]] || { echo "Zeek is not in this install (it arrives with the phase-2 branch). Skipping." >&2; return 1; }
  load_up || return 1
  local prof; prof=$(grep -E '^COMPOSE_PROFILES=' "$ENV_FILE" | cut -d= -f2-)
  if [[ ",$prof," != *",zeek,"* ]]; then
    set_env COMPOSE_PROFILES "${prof:+$prof,}zeek"; ZEEK_ADDED=1
    local logs; logs=$(grep -E '^VELA_LOG_ROOT=' "$ENV_FILE" | cut -d= -f2- || true)
    mkdir -p "${logs:-/var/log/vela}/zeek"
    systemctl restart vela
    sleep 20
  fi
}
sensor_name() { docker ps -a --format '{{.Names}}' | grep -m1 'vela-sensor'; }
test3() {
  zeek_on || return 1
  say "Test 3: Zeek alone under the same load (Suricata paused)"
  docker stop "$(sensor_name)" >/dev/null
  run_bench 3
  docker start "$(sensor_name)" >/dev/null
}
test4() { zeek_on || return 1; say "Test 4: Suricata + Zeek together"; run_bench 4; }
test6() {
  load_up || return 1
  if [[ "$(grep -E '^VELA_BENCH_MBPS=' "$ENV_FILE" | cut -d= -f2)" != "$CLASS_MBPS" ]]; then
    set_env VELA_BENCH_MBPS "$CLASS_MBPS"; systemctl restart vela; sleep 30
  fi
  say "Test 6: one class period of logs ($CLASS_MBPS Mbps of synthetic lab traffic)"
  run_bench 6
}

{
  echo "# Vela benchmarks on $(hostname -s), $(date '+%Y-%m-%d %H:%M')"
  echo
  echo "Load: $LOAD_MB MB synthetic pcap looped on the test link at $MBPS Mbps (tests 2-4) and $CLASS_MBPS Mbps (test 6). Model: $( (tr -d "\0" < /proc/device-tree/model) 2>/dev/null || uname -m), RAM $(awk '/MemTotal/{printf "%.1f GB", $2/1048576}' /proc/meminfo)."
  echo
  echo "| # | Result |"
  echo "|---|---|"
} > "$RESULTS"

case "$WHAT" in
  1) test1 ;;
  2) test2 ;;
  6) test6 ;;
  all) test1; test2 && test6 ;;
  3) test3 ;;
  4) test4 ;;
  zeek) test3 && test4 ;;
esac
restore

say "Results (also saved in $RESULTS)"
cat "$RESULTS"
echo
echo "Paste the rows into the ADR 0001 table, or send the file to chat. Numbers only; no captures."
exit 0
}
