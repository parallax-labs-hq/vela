#!/bin/bash
# vela-bench.sh: measure a sensor during one ADR 0001 benchmark.
#
#   sudo scripts/bench/vela-bench.sh <test 1-7> [minutes]
#
# Samples every 5 seconds: CPU %, RAM used, RAM available, CPU temperature,
# throttling flags (vcgencmd get_throttled), Suricata kernel packets/drops
# (from the vela-store health API) and disk used by Vela logs.
# Writes a CSV to /var/lib/vela/bench/ and prints one Markdown row to paste
# into the ADR 0001 results table.
#
# This script only measures. Set the sensor up for each test first; the
# runbook (docs/runbooks/bring-up-sensor.md, section "Benchmarks") lists the
# exact commands. Synthetic traffic only (data rule): results are numbers,
# never captures.
set -uo pipefail

TEST="${1:-}"
MIN_DEFAULT=(0 10 15 15 30 15 50 50)
[[ "$TEST" =~ ^[1-7]$ ]] || { echo "usage: $0 <test 1-7> [minutes]" >&2; exit 1; }
MINUTES="${2:-${MIN_DEFAULT[$TEST]}}"
PORT="${VELA_STORE_PORT:-8040}"
SENSOR="${VELA_SENSOR:-${VELA_SENSOR:-$(hostname -s)}}"
ENV_FILE="${VELA_ENV_FILE:-/etc/vela/vela.env}"
envget() { [[ -r "$ENV_FILE" ]] && grep -E "^$1=" "$ENV_FILE" | tail -1 | cut -d= -f2-; }
DATA_ROOT="$(envget VELA_DATA_ROOT)"; DATA_ROOT="${DATA_ROOT:-/var/lib/vela}"
LOG_ROOT="$(envget VELA_LOG_ROOT)"; LOG_ROOT="${LOG_ROOT:-/var/log/vela}"
OUT_DIR="$DATA_ROOT/bench"
INTERVAL=5

case "$TEST" in
  3|4) docker ps --format '{{.Names}}' 2>/dev/null | grep -q zeek || {
         echo "Test $TEST needs Zeek running. Easiest: sudo bash vela-bench-run.sh $TEST (it turns Zeek on and off for you)."; exit 0; } ;;
esac

mkdir -p "$OUT_DIR"
CSV="$OUT_DIR/test$TEST-$(date +%Y%m%d-%H%M).csv"
echo "time,cpu_pct,ram_used_mb,ram_avail_mb,temp_c,throttled,kernel_packets,kernel_drops,log_mb" > "$CSV"

cpu_snap() { awk '/^cpu /{print $5+$6, $2+$3+$4+$5+$6+$7+$8+$9}' /proc/stat; }
mem() { awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{printf "%d %d", (t-a)/1024, a/1024}' /proc/meminfo; }
temp() { [[ -r /sys/class/thermal/thermal_zone0/temp ]] && awk '{printf "%.1f", $1/1000}' /sys/class/thermal/thermal_zone0/temp || echo ""; }
throttled() { command -v vcgencmd >/dev/null && vcgencmd get_throttled | cut -d= -f2 || echo "n/a"; }
drops() {
  curl -s --max-time 2 "http://127.0.0.1:$PORT/api/health" | python3 -c '
import json,sys
try:
    d=json.load(sys.stdin); s=d.get("sensors",{}).get(sys.argv[1]) or next(iter(d.get("sensors",{}).values()),{})
    print(s.get("kernel_packets",""), s.get("kernel_drops",""))
except Exception: print("", "")' "$SENSOR" 2>/dev/null || echo " "
}
logmb() { du -sm "$LOG_ROOT" "$DATA_ROOT/store" 2>/dev/null | awk '{s+=$1}END{print s+0}'; }

echo "Benchmark $TEST on $SENSOR for $MINUTES min. Writing $CSV"
echo "Press Ctrl+C to stop early (the summary still prints)."
LOG_START=$(logmb)
read -r pi pt < <(cpu_snap)
END=$(( $(date +%s) + MINUTES * 60 ))
trap 'END=0' INT

while (( $(date +%s) < END )); do
  sleep "$INTERVAL"
  read -r ci ct < <(cpu_snap)
  cpu=$(awk -v a="$pi" -v b="$pt" -v c="$ci" -v d="$ct" 'BEGIN{dt=d-b; v=(dt>0)?100*(1-(c-a)/dt):0; printf "%.0f", v}')
  pi=$ci; pt=$ct
  read -r used avail < <(mem)
  read -r kp kd < <(drops)
  line="$(date +%H:%M:%S),$cpu,$used,$avail,$(temp),$(throttled),$kp,$kd,$(logmb)"
  echo "$line" >> "$CSV"
  printf '\r%s  cpu %3s%%  ram %5s MB used  %5s MB free  temp %5s C  throttled %s   ' \
    "$(date +%H:%M:%S)" "$cpu" "$used" "$avail" "$(temp)" "$(throttled)"
done
echo

python3 - "$CSV" "$TEST" "$LOG_START" <<'PY'
import csv, sys
path, test, log_start = sys.argv[1], sys.argv[2], float(sys.argv[3] or 0)
rows = list(csv.DictReader(open(path)))
if not rows:
    print("No samples taken."); sys.exit()
def nums(k):
    return [float(r[k]) for r in rows if r[k] not in ("", None)]
cpu, used, avail, temp = nums("cpu_pct"), nums("ram_used_mb"), nums("ram_avail_mb"), nums("temp_c")
thr = sorted({r["throttled"] for r in rows})
kp, kd = nums("kernel_packets"), nums("kernel_drops")
drop = (100 * (kd[-1] - kd[0]) / (kp[-1] - kp[0])) if len(kp) > 1 and kp[-1] > kp[0] else None
logs = nums("log_mb")
grown = (logs[-1] - log_start) if logs else 0
mins = len(rows) * 5 / 60
parts = []
if cpu: parts.append("CPU avg %.0f%% / max %.0f%%" % (sum(cpu) / len(cpu), max(cpu)))
if used: parts.append("RAM used max %.0f MB, free min %.0f MB" % (max(used), min(avail)))
if temp: parts.append("temp max %.1f C" % max(temp))
parts.append("throttled %s" % ",".join(thr))
if drop is not None: parts.append("drops %.2f%%" % drop)
parts.append("logs +%.0f MB in %.0f min (%.2f GB per 50 min)" % (grown, mins, grown / 1024 * 50 / mins if mins else 0))
print("\nPaste into ADR 0001 (Result column of test %s):\n" % test)
print("| %s | %s |" % (test, "; ".join(parts)))
bad = []
if avail and min(avail) < 1536: bad.append("less than 1.5 GB RAM free")
if drop is not None and drop >= 1: bad.append("kernel drops 1% or more")
if any(t not in ("0x0", "n/a") for t in thr): bad.append("throttling flags set")
print("\nPass bar: " + ("PASS" if not bad else "CHECK: " + ", ".join(bad)))
print("CSV kept at %s (numbers only; it stays on the sensor, not in the repo)." % path)
PY
