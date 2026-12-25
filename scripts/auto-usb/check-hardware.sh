#!/bin/sh
# check-hardware.sh: runs inside the Debian installer on the Vela auto-install
# USB (from pick-disk.sh), before anything is erased.
#   sh check-hardware.sh ask <disk> [<second disk>]
#        checks memory and the drives. Healthy: shows nothing and goes on.
#        A problem: names it, says how to fix it, and asks what to do
#        (exit 0 = go on, exit 3 = check again; or the computer turns off).
#        With no disk named, it says no internal drive was found.
#   sh check-hardware.sh watch <disk>
#        stays in the background during the install. If the drive (or the USB
#        drive) stops answering, it says so on a screen of its own, instead of
#        a progress bar that stands still. Alt+F1 goes back to the installer.
#   sh check-hardware.sh test        prints what it finds, for tests
# It only reads. The first start then runs the full check (vela-hardware),
# which looks for the same lines in the system log: keep the two in step.
CDROM=${VELA_CDROM:-/cdrom} WORK=${VELA_HW_WORK:-/tmp/vela-hw}
SYS=${VELA_SYS:-/sys} DMESG=${VELA_DMESG:-dmesg} MEMINFO=${VELA_MEMINFO:-/proc/meminfo} DEV=${VELA_DEV:-/dev} TTY=${VELA_TTY:-/dev/tty6}
log() { logger -t vela-hardware "$*" 2>/dev/null; echo "vela-hardware: $*" >&2; }
MODE=${1:-}; shift 2>/dev/null
mkdir -p "$WORK"

# smartctl (reads a drive's own health report) and chvt come from the USB's DVD
# part (make-auto-usb.sh). Copied to memory first: they must still start when
# the drives do not answer.
if [ ! -d "$WORK/smart" ] && [ -d "$CDROM/vela/smart" ]; then cp -r "$CDROM/vela/smart" "$WORK/smart"; fi
[ -f "$WORK/check-hardware.sh" ] || cp "$0" "$WORK/check-hardware.sh" 2>/dev/null
tool() { t=$1; shift; "$WORK/smart/ld.so" --library-path "$WORK/smart" "$WORK/smart/$t" "$@"; }

# within SECONDS COMMAND...: a drive that stopped answering can hang its reader
# for good, so stop waiting (exit 9) instead.
within() {
  secs=$1; shift; rm -f "$WORK/done"
  ( "$@" > "$WORK/out" 2>&1; echo $? > "$WORK/done" ) &
  pid=$!
  while [ ! -f "$WORK/done" ] && [ "$secs" -gt 0 ]; do sleep 1; secs=$((secs - 1)); done
  [ -s "$WORK/done" ] || sleep 1
  [ -s "$WORK/done" ] || { kill -9 $pid 2>/dev/null; return 9; }
  return "$(cat "$WORK/done")"
}

# The log's names for a drive: nvme0n1 is also nvme0 and its PCIe slot, sda is also ata1.
# Remembered, because a drive that drops out also drops out of /sys.
names_of() {
  if [ -e "$SYS/block/$1" ] || [ ! -f "$WORK/names-$1" ]; then
    { case "$1" in nvme*) echo "${1%n[0-9]*}" ;; *) echo "$1" ;; esac
      readlink -f "$SYS/block/$1" 2>/dev/null | tr / '\n' | grep -E '^(ata[0-9]+|mmc[0-9]+|[0-9a-f]{4}:[0-9a-f]{2}:[0-9a-f]{2}\.[0-9])$'
    } | sort -u > "$WORK/names-$1"
  fi
  cat "$WORK/names-$1"
}
# trouble DISK: the log lines that mean this drive stopped answering or had errors
trouble() {
  for n in $(names_of "$1"); do
    n=$(echo "$n" | sed 's/\./\\./g')
    $DMESG 2>/dev/null | grep -E "nvme $n: (controller is down|Device not ready|Disabling device after reset failure|Removing after probe failure|I/O .*timeout)|pcieport $n: pciehp: Slot\(.*\): (Link Down|Card not present)|$n(\.[0-9]+)?: (disabled|SError|exception Emask|failed command)|$n: .*([Tt]imeout waiting|error -110)|(I/O|critical medium|critical target) error, dev $n(n[0-9]+)?(p?[0-9]+)?,|EXT4-fs error \(device $n(n[0-9]+)?(p?[0-9]+)?\)|EXT4-fs \($n(n[0-9]+)?(p?[0-9]+)?\): (shut down requested|Remounting filesystem read-only)"
  done | sort -u
  # Some drives drop out without a line of their own in the log.
  [ -e "$SYS/block/$1" ] || echo "$1 is gone"
}
describe() {
  gb=$(( $(cat "$SYS/block/$1/size" 2>/dev/null || echo 0) / 1953125 ))
  echo "$(sed 's/  *$//' "$SYS/block/$1/device/model" 2>/dev/null || echo drive) ($gb GB)"
}

read_test() {  # 64 MB from places spread over the whole drive
  mb=$(( $(cat "$SYS/block/$1/size" 2>/dev/null || echo 0) / 2048 )); i=0
  while [ $i -lt 16 ]; do
    dd if="$DEV/$1" of=/dev/null bs=1M count=4 skip=$(( (mb > 4 ? mb - 4 : 0) * i / 15 )) 2>/dev/null || return 1
    i=$((i + 1))
  done
}

# smart_problem DISK: what the drive says about itself, "" when it is fine or says nothing
smart_problem() {
  [ -f "$WORK/smart/smartctl" ] || return 0
  within 30 tool smartctl -i -H -A "$DEV/$1"
  [ $? -eq 9 ] && { echo "did not answer when asked for its health"; return; }
  awk '
    /SMART overall-health.*FAILED|SMART Health Status:.*FAIL/ { bad = "says it is failing" }
    /^Available Spare:/ { gsub("%", ""); spare = $3 }
    /^Available Spare Threshold:/ { gsub("%", ""); if (spare != "" && spare + 0 < $4 + 0) bad = "says it is failing" }
    /^Media and Data Integrity Errors:/ { gsub(",", ""); if ($NF + 0 > 0 && bad == "") bad = "has lost data before (" $NF " times)" }
    ($1 == 197 || $1 == 198) && $2 ~ /_/ && $10 + 0 > 0 && bad == "" { bad = "has " $10 " spots it cannot read" }
    ($1 == 5) && $2 ~ /_/ && $10 + 0 > 0 && bad == "" { bad = "has " $10 " worn-out spots" }
    END { print bad }' "$WORK/out"
}

RESEAT="Turn the computer off and unplug it. Take the drive out and push it back in firmly."
problems() {  # one line each: what is wrong|how to fix it
  bad=$(sed -n 's/^EarlyMemtestBad: *\([0-9]*\) kB/\1/p' "$MEMINFO")
  if [ "${bad:-0}" -gt 0 ]; then
    echo "The memory has bad spots.|Turn the computer off and unplug it. Take the memory out and push it back in. If this comes back, replace it."
  fi
  if [ $# -eq 0 ]; then
    echo "No internal drive was found.|$RESEAT"
  fi
  for d in "$@"; do
    [ -n "$d" ] || continue
    what=$(smart_problem "$d"); fix="Use another drive: this one can fail and lose what is on it."
    [ "$what" = "did not answer when asked for its health" ] && fix=$RESEAT
    if [ -z "$what" ]; then
      within 60 read_test "$d"
      case $? in 0) ;; 9) what="stopped answering during a read test" ;; *) what="could not be read" ;; esac
      # What the log says counts too: a drive can drop out and come back.
      [ -z "$what" ] && [ -n "$(trouble "$d")" ] && what="stopped answering, or had errors, since the computer started"
      fix="$RESEAT If this comes back, use another slot or drive."
    fi
    [ -n "$what" ] && echo "The drive $(describe "$d") $what.|$fix"
  done
}

say_on_screen() {  # a whole screen of its own; the installer keeps running on its screen
  { printf '\033[2J\033[H\033[1;33m%s\033[0m\n\n' "  VELA: $1"; shift
    for l in "$@"; do echo "  $l"; done
    printf '\n  To see the installer again, press Alt+F1.\n'; } > "$TTY"
  tool chvt "${TTY#/dev/tty}" 2>/dev/null || chvt "${TTY#/dev/tty}" 2>/dev/null
}

case "$MODE" in
  test) problems "$@" ;;
  ask)
    log "checking the memory and the drives: $*"
    problems "$@" > "$WORK/problems"
    [ -s "$WORK/problems" ] || { log "healthy"; exit 0; }
    while read -r l; do log "PROBLEM: $l"; done < "$WORK/problems"
    [ -f /usr/share/debconf/confmodule ] && debconf-loadtemplate vela "$CDROM/vela/vela.templates" 2>/dev/null || exit 0
    . /usr/share/debconf/confmodule
    off="Turn the computer off to fix it" again="Check again" go="Install anyway"
    db_subst vela/hardware CHOICES "$off, $again, $go" || true
    i=1
    while [ $i -le 3 ]; do
      l=$(sed -n ${i}p "$WORK/problems")
      db_subst vela/hardware P$i "${l%%|*}" || true
      db_subst vela/hardware F$i "$(echo "$l" | sed -n 's/^[^|]*|//p')" || true
      i=$((i + 1))
    done
    db_set vela/hardware "$off" || true
    db_fset vela/hardware seen false || true
    db_input critical vela/hardware || true
    db_go || true
    db_get vela/hardware || RET=$go
    log "answer: $RET"
    case "$RET" in "$off") poweroff -f; sleep 60 ;; "$again") exit 3 ;; esac
    exit 0 ;;
  watch)
    d=${1:-}; [ -n "$d" ] || exit 0
    name=$(describe "$d")
    usb=$(sed -n 's#^/dev/\([a-z0-9]*\) /cdrom .*#\1#p' /proc/mounts | head -1)
    before=$(trouble "$d" | wc -l) told=""
    while :; do
      sleep 5
      if [ -z "$told" ] && [ "$(trouble "$d" | wc -l)" -gt "$before" ]; then
        told=yes; last=$(trouble "$d" | tail -1)
        log "the drive has trouble during the install: $last"
        say_on_screen "this computer's drive is not answering" \
          "Drive:  $name" "" \
          "The installation will probably stand still or fail. The Vela USB is fine." "" \
          "1. Hold the power button until the computer turns off, and unplug it." \
          "2. Take the drive out and push it back in firmly." \
          "3. Start the installation again from the Vela USB." "" \
          "If this comes back, use another slot, then another drive." "" \
          "What Linux said:" "$(echo "$last" | cut -c1-76)"
      fi
      if [ -n "$usb" ] && $DMESG 2>/dev/null | grep -qE "I/O error, dev ${usb%%[0-9]*}[0-9]*,|ISOFS error|SQUASHFS error"; then
        [ -d /target/etc/vela ] && exit 0      # nearly done, or the stick was pulled out at the end as asked
        log "the USB drive has read errors"
        say_on_screen "the Vela USB drive cannot be read" \
          "The installation will probably stand still or fail. This computer is fine." "" \
          "1. Turn the computer off." "2. Plug the USB drive straight into another port, not into a hub." \
          "3. Start the installation again." "" "If this comes back, make the Vela USB again on another USB drive."
        usb=""
      fi
    done ;;
  *) echo "check-hardware.sh: ask, watch or test" >&2; exit 1 ;;
esac
