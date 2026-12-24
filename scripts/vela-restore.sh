#!/bin/bash
# vela-restore.sh: put a vela-backup file onto this Vela server, so it takes
# over from the one the backup came from (a standby such as Neptune taking
# over from Jupiter), or comes back after a rebuild.
# Guide: docs/setup/backup-restore-vela-01.md
#
#   sudo vela-restore /media/usb/vela-backup-px-vela-01-20261219T0230Z.tar.gz
#   sudo vela-restore --check FILE     look inside a backup, change nothing
#
# Before it: this device is provisioned for the same role (vela-setup, or
# the auto-install USB), so Docker, the Vela code and the service exist.
# What it does:
#   1. Checks the file (checksum when the .sha256 is next to it, the
#      manifest, the role) before changing anything.
#   2. Saves this device's own settings and store to
#      /var/backups/vela/before-restore-<time>.tar.gz (undo).
#   3. Stops Vela, puts the backup's settings and store in place, keeps
#      this device's own data folder, and always restores in TEST mode
#      (LIVE needs its own sign-off on every device; see the guide).
#   4. Starts Vela, waits for it to answer, and runs vela-check.
# Options:
#   --check        only read the backup and say what it holds
#   --yes          do not ask before replacing this device's settings
#   --keep-name    keep this device's own name in Vela (default: take the
#                  backup's name, so the class wall shows the same server)
set -euo pipefail

FILE="" CHECK=no YES=no KEEPNAME=no
while [[ $# -gt 0 ]]; do
  case "$1" in
    --check) CHECK=yes; shift ;;
    --yes) YES=yes; shift ;;
    --keep-name) KEEPNAME=yes; shift ;;
    -h|--help) sed -n 2,26p "$0"; exit 0 ;;
    -*) echo "vela-restore: unknown option $1 (see --help)" >&2; exit 1 ;;
    *) FILE="$1"; shift ;;
  esac
done
die() { printf '\nvela-restore: %s\n' "$*" >&2; exit 1; }
ok()   { printf '   OK    %s\n' "$*"; }
note() { printf '   NOTE  %s\n' "$*"; }
[[ $EUID -eq 0 ]] || die "run with sudo (sudo vela-restore FILE)."
[[ -n "$FILE" ]] || die "name the backup file (sudo vela-restore /media/usb/vela-backup-....tar.gz). sudo vela-backup --list shows them."
[[ -f "$FILE" ]] || die "no file $FILE."

ROLEFILE=/etc/vela/lab-role
ENVFILE=/etc/vela/vela.env
recorded() { [[ -f "$ROLEFILE" ]] && grep -E "^$1=" "$ROLEFILE" | tail -1 | cut -d= -f2- || true; }
mval() { grep -E "^$1=" "$WORK/MANIFEST" | tail -1 | cut -d= -f2- || true; }
set_env() {  # set_env FILE KEY VALUE
  if grep -qE "^$2=" "$1"; then sed -i "s|^$2=.*|$2=$3|" "$1"; else echo "$2=$3" >> "$1"; fi
}

# ---------- 1. Check the backup ----------
echo "== 1/4 Checking $(basename "$FILE")"
if [[ -f "$FILE.sha256" ]]; then
  ( cd "$(dirname "$FILE")" && sha256sum -c --quiet "$(basename "$FILE").sha256" ) >/dev/null 2>&1 \
    || die "$(basename "$FILE") does not match its checksum file: the copy is damaged. Copy it again."
  ok "Checksum matches"
else
  note "No $(basename "$FILE").sha256 next to it; checksum not checked"
fi
WORK=$(mktemp -d /var/tmp/vela-restore.XXXXXX); trap 'rm -rf "$WORK"' EXIT
tar -C "$WORK" -xzf "$FILE" || die "could not unpack $(basename "$FILE"): it is not a vela-backup file, or it is damaged."
[[ -f "$WORK/MANIFEST" && -d "$WORK/etc-vela" && -d "$WORK/store" ]] || die "$(basename "$FILE") is not a vela-backup file (no manifest)."
[[ "$(mval FORMAT)" == 1 ]] || die "this backup's format ($(mval FORMAT)) is newer than this vela-restore. Update first: sudo vela-setup --update"
B_NAME=$(mval NAME) B_ROLE=$(mval ROLE) B_BUILD=$(mval BUILD) B_MODE=$(mval MODE)
# The all-in-one build was called minerva until 2026-12-22: old backups and
# role records still match.
[[ "$B_ROLE" == minerva ]] && B_ROLE=capitolium
[[ "$B_BUILD" == minerva ]] && B_BUILD=capitolium
ok "Backup of $B_NAME (${B_ROLE:-unknown role}${B_BUILD:+, $B_BUILD build}), made $(mval MADE), mode then ${B_MODE:-TEST}"
dbsize=$(du -sh "$WORK/store" | cut -f1)
ok "Holds: settings ($(find "$WORK/etc-vela" -type f | wc -l) files) and the store ($dbsize)"
if [[ "$CHECK" == yes ]]; then echo ""; echo "Checked only (--check): nothing changed."; exit 0; fi

NAME=$(recorded NAME); NAME=${NAME:-$(hostname)}
ROLE=$(recorded ROLE) BUILD=$(recorded BUILD)
[[ "$ROLE" == minerva ]] && ROLE=capitolium
[[ "$BUILD" == minerva ]] && BUILD=capitolium
[[ -f "$ENVFILE" ]] && systemctl cat vela.service >/dev/null 2>&1 \
  || die "Vela is not installed on this device yet. Provision it first for the same role (sudo vela-setup --name $B_NAME), then restore."
[[ -z "$B_ROLE" || -z "$ROLE" || "$B_ROLE" == "$ROLE" ]] \
  || die "this device is a $ROLE device and the backup is from a $B_ROLE device. Restore only onto the same role (provision this device as $B_NAME first)."
[[ -z "$B_BUILD" || -z "$BUILD" || "$B_BUILD" == "$BUILD" ]] \
  || die "this device is the $BUILD build and the backup is from the $B_BUILD build. Provision it with --build $B_BUILD first."
DATA_ROOT=$(grep -E '^VELA_DATA_ROOT=' "$ENVFILE" | cut -d= -f2- || true); DATA_ROOT=${DATA_ROOT:-/var/lib/vela}
LOG_ROOT=$(grep -E '^VELA_LOG_ROOT=' "$ENVFILE" | cut -d= -f2- || true); LOG_ROOT=${LOG_ROOT:-/var/log/vela}
echo ""
echo "This replaces Vela's settings and data on $NAME ($(hostname -I 2>/dev/null | awk '{print $1}')) with the backup of $B_NAME."
echo "Data folder here stays $DATA_ROOT. Vela restarts in TEST mode."
if [[ "$YES" != yes ]]; then
  read -rp "Type yes to go on: " a
  [[ "$a" == yes ]] || die "stopped; nothing changed."
fi

# ---------- 2. Undo copy of this device ----------
echo "== 2/4 Saving this device's own settings and store (undo)"
mkdir -p /var/backups/vela; chmod 700 /var/backups/vela
UNDO="/var/backups/vela/before-restore-$(date -u +%Y%m%dT%H%MZ).tar.gz"
systemctl stop vela >/dev/null 2>&1 || true
tar -C / -czf "$UNDO" etc/vela "${DATA_ROOT#/}/store" 2>/dev/null || tar -C / -czf "$UNDO" etc/vela
chmod 600 "$UNDO"
ok "Saved to $UNDO (to undo: sudo tar -C / -xzf $UNDO, then sudo systemctl restart vela)"

# ---------- 3. Put the backup in place ----------
echo "== 3/4 Restoring"
# This device's own lines in its role record (its port, its asset name) win;
# the backup's lab settings (vela.env, your lab names) come across.
keep_role=$(mktemp); cp -a "$ROLEFILE" "$keep_role" 2>/dev/null || true
cp -a "$WORK/etc-vela/." /etc/vela/
[[ -s "$keep_role" ]] && cp -a "$keep_role" "$ROLEFILE"; rm -f "$keep_role"
set_env "$ENVFILE" VELA_DATA_ROOT "$DATA_ROOT"
set_env "$ENVFILE" VELA_LOG_ROOT "$LOG_ROOT"
set_env "$ENVFILE" VELA_MODE TEST
[[ "$KEEPNAME" == yes ]] && set_env "$ENVFILE" VELA_SENSOR "$NAME"
chmod 640 "$ENVFILE"
ok "Settings from $B_NAME in /etc/vela (data folder $DATA_ROOT kept; mode TEST)"
[[ "${B_MODE:-TEST}" == LIVE ]] && note "$B_NAME was in LIVE mode. LIVE needs its own sign-off on this device: follow the LIVE steps in the guide."
mkdir -p "$DATA_ROOT/store"
find "$DATA_ROOT/store" -mindepth 1 -delete
cp -a "$WORK/store/." "$DATA_ROOT/store/"
ok "Store restored to $DATA_ROOT/store ($dbsize)"

# ---------- 4. Start and check ----------
echo "== 4/4 Starting Vela"
systemctl restart vela
PORT=$(grep -E '^VELA_STORE_PORT=' "$ENVFILE" | cut -d= -f2- || true); PORT=${PORT:-8040}
up=no
for _ in $(seq 1 60); do curl -fsS -m 3 "http://127.0.0.1:$PORT/api/health" >/dev/null 2>&1 && { up=yes; break; }; sleep 3; done
[[ "$up" == yes ]] && ok "Vela answers on port $PORT" || note "Vela did not answer within 3 minutes; vela-check shows why"
echo ""
if command -v vela-accounts >/dev/null; then
  signin=$(vela-accounts list 2>&1 | head -1) || true
  note "Dashboard sign-ins came with the backup. $signin"
fi
echo "Done: $NAME now holds $B_NAME's settings and data (TEST mode)."
if command -v vela-check >/dev/null; then echo ""; vela-check || true; fi
