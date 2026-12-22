#!/bin/bash
# vela-backup.sh: save the Vela server's settings and data to one file, so a
# standby server (or the same box after a rebuild) can take over in minutes
# with vela-restore. Guide: docs/setup/backup-restore-vela-01.md
#
#   sudo vela-backup                       a backup in /var/backups/vela
#   sudo vela-backup --to /media/usb       a backup on a USB drive
#   sudo vela-backup --list                the backups already made
#
# What goes in the file (vela-backup-<name>-<UTC time>.tar.gz):
#   - /etc/vela: vela.env (settings, mode), lab-role (the role record),
#     lab-names (your own lab DNS names), and the rest of that folder
#   - Vela's store: the event database (copied safely while Vela runs),
#     kept captures, the lookup database and the rest of the store folder
#   - a manifest: device, role, build, Vela version, when, how big
# What stays out: Docker images and the Vela code (the setup script puts
# them back), raw sensor logs (they rotate away in days anyway).
#
# Options:
#   --to DIR      where the backup goes (default /var/backups/vela, which is
#                 on the system disk, so it survives a data disk failure)
#   --keep N      keep the newest N backups in that folder (default 7; 0 = all)
#   --quiet       print only the backup file's path (for the nightly timer)
#   --list        list the backups in --to DIR and stop
# Nothing is stopped: Vela keeps running while the backup is made.
set -euo pipefail

TO=/var/backups/vela KEEP=7 QUIET=no LIST=no
while [[ $# -gt 0 ]]; do
  case "$1" in
    --to) TO="${2%/}"; shift 2 ;;
    --keep) KEEP="$2"; shift 2 ;;
    --quiet) QUIET=yes; shift ;;
    --list) LIST=yes; shift ;;
    -h|--help) sed -n 2,28p "$0"; exit 0 ;;
    *) echo "vela-backup: unknown option $1 (see --help)" >&2; exit 1 ;;
  esac
done
die() { printf 'vela-backup: %s\n' "$*" >&2; exit 1; }
say() { [[ "$QUIET" == yes ]] || printf '%s\n' "$*"; }
[[ $EUID -eq 0 ]] || die "run with sudo (sudo vela-backup)."
[[ "$KEEP" =~ ^[0-9]+$ ]] || die "--keep must be a number (got '$KEEP')."
[[ "$TO" == /* ]] || TO="$PWD/$TO"

if [[ "$LIST" == yes ]]; then
  shopt -s nullglob; files=("$TO"/vela-backup-*.tar.gz); shopt -u nullglob
  [[ ${#files[@]} -gt 0 ]] || { echo "No backups in $TO."; exit 0; }
  echo "Backups in $TO (newest last):"
  for f in "${files[@]}"; do printf '  %s  %s\n' "$(du -h "$f" | cut -f1)" "${f##*/}"; done
  exit 0
fi

ROLEFILE=/etc/vela/lab-role
ENVFILE=/etc/vela/vela.env
recorded() { [[ -f "$ROLEFILE" ]] && grep -E "^$1=" "$ROLEFILE" | tail -1 | cut -d= -f2- || true; }
envval() { grep -E "^$1=" "$ENVFILE" 2>/dev/null | tail -1 | cut -d= -f2- || true; }
[[ -f "$ENVFILE" ]] || die "no $ENVFILE: Vela is not installed here (run sudo vela-setup first)."
NAME=$(recorded NAME); NAME=${NAME:-$(hostname)}
ROLE=$(recorded ROLE) BUILD=$(recorded BUILD)
# The all-in-one build was called minerva until 2026-12-22.
[[ "$ROLE" == minerva ]] && ROLE=capitolium
[[ "$BUILD" == minerva ]] && BUILD=capitolium
[[ -z "$ROLE" || "$ROLE" == server || "$ROLE" == capitolium || "$ROLE" == sensor ]] \
  || die "$NAME is a $ROLE device; vela-backup is for Vela devices (vela-01, or a sensor)."
DATA_ROOT=$(envval VELA_DATA_ROOT); DATA_ROOT=${DATA_ROOT:-/var/lib/vela}
STORE="$DATA_ROOT/store"
[[ -d "$STORE" ]] || die "no store folder at $STORE (VELA_DATA_ROOT in $ENVFILE)."
command -v python3 >/dev/null || die "python3 is missing (sudo apt install python3)."

mkdir -p "$TO"; chmod 700 "$TO" 2>/dev/null || true
STAMP=$(date -u +%Y%m%dT%H%MZ)
OUT="$TO/vela-backup-$NAME-$STAMP.tar.gz"
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/etc-vela" "$WORK/store"

say "Backing up $NAME (${ROLE:-unknown role}) to $OUT"
# 1. Settings: all of /etc/vela.
cp -a /etc/vela/. "$WORK/etc-vela/"
say "   OK    Settings: /etc/vela ($(find "$WORK/etc-vela" -type f | wc -l) files)"

# 2. The store. SQLite databases are copied with SQLite's own online backup,
#    so the copy is whole even while Vela writes to them; everything else is
#    copied as it is. The -wal and -shm side files are never copied (the
#    online backup already includes what they hold).
dbs=$(python3 - "$STORE" "$WORK/store" <<'PY'
import os, shutil, sqlite3, sys
src, dst = sys.argv[1], sys.argv[2]
dbs = 0
for root, dirs, files in os.walk(src):
    rel = os.path.relpath(root, src)
    os.makedirs(os.path.join(dst, rel), exist_ok=True)
    for f in files:
        s, d = os.path.join(root, f), os.path.join(dst, rel, f)
        if f.endswith(("-wal", "-shm", "-journal")):
            continue
        if f.endswith((".sqlite3", ".sqlite", ".db")):
            a = sqlite3.connect("file:%s?mode=ro" % s, uri=True, timeout=30)
            b = sqlite3.connect(d)
            a.backup(b)
            b.execute("PRAGMA journal_mode=DELETE")
            ok = b.execute("PRAGMA quick_check").fetchone()[0]
            b.close(); a.close()
            if ok != "ok":
                sys.exit("vela-backup: the copy of %s failed its check: %s" % (s, ok))
            dbs += 1
        else:
            shutil.copy2(s, d)
print(dbs)
PY
)
say "   OK    Store: $STORE ($(du -sh "$WORK/store" | cut -f1), $dbs database(s) copied while Vela runs)"

# 3. Manifest: what this backup is, for vela-restore and for people.
commit=$(cat /opt/vela/.vela-version 2>/dev/null || git -C /opt/vela rev-parse --short HEAD 2>/dev/null || echo unknown)
{
  echo "# Vela backup manifest (vela-backup.sh)"
  echo "FORMAT=1"
  echo "NAME=$NAME"
  echo "ROLE=$ROLE"
  echo "BUILD=$BUILD"
  echo "MODE=$(envval VELA_MODE)"
  echo "DATA_ROOT=$DATA_ROOT"
  echo "VELA_VERSION=$commit"
  echo "MADE=$(date -u +%Y-%m-%dT%H:%MZ)"
  echo "HOST=$(hostname)"
} > "$WORK/MANIFEST"

tar -C "$WORK" -czf "$OUT.part" MANIFEST etc-vela store
chmod 600 "$OUT.part"; mv "$OUT.part" "$OUT"
( cd "$TO" && sha256sum "${OUT##*/}" > "${OUT##*/}.sha256" )
say "   OK    $(du -h "$OUT" | cut -f1) written, checksum in ${OUT##*/}.sha256"

# 4. Keep the newest N.
if (( KEEP > 0 )); then
  shopt -s nullglob; old=("$TO"/vela-backup-"$NAME"-*.tar.gz); shopt -u nullglob
  if (( ${#old[@]} > KEEP )); then
    for f in "${old[@]:0:${#old[@]}-KEEP}"; do rm -f "$f" "$f.sha256"; done
    say "   OK    Kept the newest $KEEP backups in $TO"
  fi
fi
if [[ "$QUIET" == yes ]]; then echo "$OUT"
else
  echo ""
  echo "Done: $OUT"
  echo "Restore it on the standby server (or this one after a rebuild):"
  echo "   sudo vela-restore $OUT"
fi
