#!/bin/bash
# vela-backup.sh: save a lab device's settings, accounts and Vela data to one
# file, so it can come back after a rebuild (or a standby can take over) with
# vela-restore. For every device vela-setup builds.
# Guide: docs/setup/backup-restore-vela-01.md
#
#   sudo vela-backup --usb                 a backup on the USB drive that is plugged in
#   sudo vela-backup                       a backup in /var/backups/vela on this device
#   sudo vela-backup --list                the backups already made (--usb --list: on the drive)
#
# What goes in the file:
#   - /etc/vela: Vela's settings, the role record, your own lab DNS names
#   - accounts: the administrator, student and other sign-ins of this device,
#     with their passwords (as hashes) and ssh keys, and the device's own ssh
#     identity, so other computers still recognize it
#   - Vela's data, where there is any: events, cases, kept captures and
#     dashboard sign-ins (copied safely while Vela runs), and the play pack
#   - on the practice target: every store's progress, and the terminal game
#     (its pack, every seat's keys and progress)
#   - a manifest: device, role, build, Vela version, when
# What stays out: Debian, Docker images and the Vela code (vela-setup puts them
# back), files in home folders, network settings, raw sensor logs.
#
# A backup that leaves this device (--usb, --to) is encrypted with a password
# you choose: vela-backup-<name>-<UTC time>.tar.gz.gpg. Nobody can open it
# without the password, and nobody can recover a forgotten one. The copies in
# /var/backups/vela stay on this device's own disk, readable by root only, and
# are not encrypted.
#
# Options:
#   --usb [DEV]   onto the USB drive (DEV such as /dev/sdb1 only when more than
#                 one is plugged in), in its vela-backups folder. The file is
#                 read back from the drive to prove it is good.
#   --to DIR      into another folder, encrypted
#   --password-file FILE   take the password from the first line of FILE
#   --keep N      keep this device's newest N backups in that folder (default 7; 0 = all)
#   --quiet       print only the backup file's path (for the nightly timer)
#   --list        list the backups and stop
# Nothing is stopped: Vela keeps running while the backup is made.
# Pi 5 cost: one CPU core for a few seconds up to a few minutes (the size of
# the event database), under 100 MB of memory.
set -euo pipefail
umask 077

LOCAL=/var/backups/vela
TO="" KEEP=7 QUIET=no LIST=no USB=no USB_WANT="" PWFILE="" LABEL=vela-backup
die() { printf 'vela-backup: %s\n' "$*" >&2; exit 1; }
need() { [[ $# -ge 2 && -n "$2" ]] || die "$1 needs a value (see --help)."; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --usb) USB=yes; shift; [[ "${1:-}" == /dev/* ]] && { USB_WANT="$1"; shift; } ;;
    --to) need "$@"; TO="$2"; [[ "$TO" == / ]] || TO="${TO%/}"; shift 2 ;;
    --password-file) need "$@"; PWFILE="$2"; shift 2 ;;
    --keep) need "$@"; KEEP="$2"; shift 2 ;;
    --quiet) QUIET=yes; shift ;;
    --list) LIST=yes; shift ;;
    --undo-copy) LABEL=before-restore; KEEP=0; shift ;;   # used by vela-restore
    -h|--help) sed -n '2,/^set -/{/^set -/!p}' "$0"; exit 0 ;;
    *) die "unknown option $1 (see --help)" ;;
  esac
done
say() { [[ "$QUIET" == yes ]] || printf '%s\n' "$*"; }
[[ $EUID -eq 0 ]] || die "run with sudo (sudo vela-backup)."
[[ "$KEEP" =~ ^[0-9]+$ ]] || die "--keep must be a number (got '$KEEP')."
[[ "$USB" == no || -z "$TO" ]] || die "use --usb or --to, not both."
[[ -n "$TO" ]] || TO=$LOCAL
[[ "$TO" == /* ]] || TO="$PWD/$TO"
command -v python3 >/dev/null || die "python3 is missing. Run sudo vela-setup on the update network."

WORK="" GH="" PART="" USB_MOUNTED=no
cleanup() {
  [[ -z "$PART" ]] || rm -f "$PART"
  [[ -z "$GH" ]] || { gpgconf --homedir "$GH" --kill all 2>/dev/null || true; rm -rf "$GH"; }
  [[ -z "$WORK" ]] || rm -rf "$WORK"
  [[ "$USB_MOUNTED" == no ]] || usb_unmount || true
}
trap cleanup EXIT
trap 'exit 130' INT TERM
if [[ "$USB" == yes ]]; then
  for l in "$(dirname "$(readlink -f "$0")")/vela-usb.sh" /usr/local/lib/vela/vela-usb.sh; do
    # shellcheck source=scripts/vela-usb.sh
    [[ -f "$l" ]] && { . "$l"; break; }
  done
  declare -F usb_pick >/dev/null || die "part of this command (vela-usb.sh) is missing. On the update network, run sudo vela-setup --update, then sudo vela-setup."
  usb_pick "$USB_WANT"
  usb_mount "$([[ "$LIST" == yes ]] && echo ro || echo rw)"
  TO="$USB_DIR/$USB_FOLDER"
fi

if [[ "$LIST" == yes ]]; then
  shopt -s nullglob; files=("$TO"/vela-backup-*.tar.gz "$TO"/vela-backup-*.tar.gz.gpg); shopt -u nullglob
  where=$TO; [[ "$USB" == no ]] || where="the USB drive $USB_TEXT"
  [[ ${#files[@]} -gt 0 ]] || { echo "No backups in $where."; exit 0; }
  echo "Backups in $where:"
  for f in "${files[@]}"; do printf '  %6s  %s\n' "$(du -h "$f" | cut -f1)" "${f##*/}"; done
  exit 0
fi

# A copy that leaves this device is encrypted; one in /var/backups/vela is not.
ENCRYPT=yes; [[ "$(readlink -m "$TO")" == "$LOCAL" ]] && ENCRYPT=no

ROLEFILE=/etc/vela/lab-role
recorded() { [[ -f "$ROLEFILE" ]] && grep -E "^$1=" "$ROLEFILE" | tail -1 | cut -d= -f2- || true; }
fileval() { grep -E "^$2=" "$1" 2>/dev/null | tail -1 | cut -d= -f2- || true; }
[[ -d /etc/vela && ( -f "$ROLEFILE" || -f /etc/vela/vela.env ) ]] || die "this device has no Vela role yet (run sudo vela-setup first)."
NAME=$(recorded NAME); NAME=${NAME:-$(hostname)}
ROLE=$(recorded ROLE) BUILD=$(recorded BUILD) ACCOUNT=$(recorded ACCOUNT)
# The all-in-one build was called minerva until 2026-12-22.
[[ "$ROLE" == minerva ]] && ROLE=capitolium
[[ "$BUILD" == minerva ]] && BUILD=capitolium
# Where Vela's data is, for the roles that keep any.
STORE="" DATA_ROOT="" MODE=""
if [[ -f /etc/vela/vela.env ]]; then
  DATA_ROOT=$(fileval /etc/vela/vela.env VELA_DATA_ROOT); DATA_ROOT=${DATA_ROOT:-/var/lib/vela}
  STORE="$DATA_ROOT/store" MODE=$(fileval /etc/vela/vela.env VELA_MODE)
  [[ -d "$STORE" ]] || die "no store folder at $STORE (VELA_DATA_ROOT in /etc/vela/vela.env). Is the data drive in?"
elif [[ -f /etc/vela/animus.env ]]; then
  STORE=$(fileval /etc/vela/animus.env VELA_DATA_DIR); STORE=${STORE:-/var/lib/vela}; MODE=ANIMUS
  [[ -d "$STORE" ]] || STORE=""
fi

# The password, before any work, so nobody waits to be asked.
PW=""
if [[ "$ENCRYPT" == yes ]]; then
  command -v gpg >/dev/null && command -v gpg-agent >/dev/null \
    || die "gpg is missing, which encrypts the backup. Run sudo vela-setup on the update network (or: sudo apt install gnupg)."
  if [[ -n "$PWFILE" ]]; then
    IFS= read -r PW < "$PWFILE" || [[ -n "$PW" ]] || die "could not read a password from $PWFILE."
    (( ${#PW} >= 12 )) || die "the password in $PWFILE is shorter than 12 characters."
  else
    [[ -t 0 ]] || die "a backup outside $LOCAL needs a password: run this in a terminal, or give --password-file FILE."
    say "This backup holds passwords and keys, so it is locked with a password of its own."
    say "Use 12 or more characters; four random words work well. Write it down somewhere"
    say "safe, not on the drive: without it nobody can open the backup, not even you."
    while :; do
      read -rsp "Backup password (nothing shows while you type): " PW; echo
      (( ${#PW} >= 12 )) || { echo "At least 12 characters. Try again."; continue; }
      read -rsp "Type it again: " p2; echo
      [[ "$PW" == "$p2" ]] && break; echo "The two did not match. Try again."
    done
  fi
fi

if [[ ! -d "$TO" ]]; then mkdir -p "$TO" || die "could not make the folder $TO."; fi
[[ "$TO" != "$LOCAL" ]] || chmod 700 "$TO"
STAMP=$(date -u +%Y%m%dT%H%MZ)
OUT="$TO/$LABEL-$NAME-$STAMP.tar.gz"
[[ "$LABEL" == vela-backup ]] || OUT="$TO/$LABEL-$(date -u +%Y%m%dT%H%M%SZ).tar.gz"
[[ "$ENCRYPT" == no ]] || OUT+=.gpg
WORK=$(mktemp -d /var/tmp/vela-backup.XXXXXX)
B="$WORK/b"   # what goes in the file
mkdir -p "$B/etc-vela" "$B/system/ssh" "$B/system/keys"

if [[ "$USB" == yes ]]; then say "Backing up $NAME (${ROLE:-unknown role}) to the USB drive $USB_TEXT"
else say "Backing up $NAME (${ROLE:-unknown role}) to $OUT"; fi

# 1. Settings: all of /etc/vela.
cp -a /etc/vela/. "$B/etc-vela/"
say "   OK    Settings: /etc/vela ($(find "$B/etc-vela" -type f | wc -l) files)"

# 2. Accounts: every person's account (not Debian's own system accounts), one
#    line each: name, kind, password hash, groups. Root's password stays out.
n=0
while IFS=: read -r user _ uid _ _ home shell; do
  (( uid >= 1000 && uid < 60000 )) || continue
  [[ "$user" =~ ^[a-z_][a-z0-9_-]{0,31}$ && "$shell" != */nologin && "$shell" != */false ]] || continue
  groups=$(id -nG "$user" | tr ' ' ',') kind=other
  [[ ",$groups," == *,vela-student,* ]] && kind=student
  [[ "$user" == "$ACCOUNT" ]] && kind="admin"
  printf '%s:%s:%s:%s\n' "$user" "$kind" "$(getent shadow "$user" | cut -d: -f2)" "$groups" >> "$B/system/accounts"
  # Student accounts cannot use ssh, so they have no keys to keep.
  [[ "$kind" == student || ! -f "$home/.ssh/authorized_keys" || -L "$home/.ssh/authorized_keys" ]] \
    || cp "$home/.ssh/authorized_keys" "$B/system/keys/$user"
  n=$((n + 1))
done < <(getent passwd)
for f in /etc/ssh/sshd_config.d/60-vela-student.conf /etc/polkit-1/rules.d/10-vela-student.rules; do
  [[ ! -f "$f" ]] || cp "$f" "$B/system/"
done
shopt -s nullglob; hostkeys=(/etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub); shopt -u nullglob
[[ ${#hostkeys[@]} -eq 0 ]] || cp -p "${hostkeys[@]}" "$B/system/ssh/"
say "   OK    Accounts: $n with passwords and ssh keys, and this device's ssh identity"

# 3. Vela's data. SQLite databases are copied with SQLite's own online backup,
#    so the copy is whole even while Vela writes to them; everything else is
#    copied as it is. The -wal and -shm side files are never copied (the
#    online backup already includes what they hold). An endpoint keeps other
#    things in the same folder, so there only the databases and kept captures
#    are taken (a rebuilt computer needs a new ANIMUS baseline anyway).
if [[ -n "$STORE" ]]; then
  mkdir "$B/store"
  dbs=$(python3 -I - "$STORE" "$B/store" "$MODE" <<'PY'
import os, shutil, sqlite3, sys
src, dst, mode = sys.argv[1:4]
dbs = 0
for root, dirs, files in os.walk(src):
    if root == src and mode == "ANIMUS":
        dirs[:] = [d for d in dirs if d == "pcaps"]
        files = [f for f in files if f.endswith(".sqlite3")]
    rel = os.path.relpath(root, src)
    os.makedirs(os.path.join(dst, rel), exist_ok=True)
    st = os.stat(root); shutil.copystat(root, os.path.join(dst, rel)); os.chown(os.path.join(dst, rel), st.st_uid, st.st_gid)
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
            shutil.copystat(s, d)
            st = os.stat(s); os.chown(d, st.st_uid, st.st_gid)
            dbs += 1
        elif os.path.isfile(s) and not os.path.islink(s):
            shutil.copy2(s, d)
            st = os.stat(s); os.chown(d, st.st_uid, st.st_gid)
print(dbs)
PY
  ) || die "Vela's data could not be copied; no backup was made."
  say "   OK    Vela's data: $STORE ($(du -sh "$B/store" | cut -f1), $dbs database(s) copied while Vela runs)"
fi
if [[ -d /var/lib/vela/plays ]]; then
  cp -a /var/lib/vela/plays "$B/plays"
  say "   OK    Range play pack"
fi
# The practice stores and the terminal game keep whole files at all times
# (each write replaces the file in one step), so a plain copy is safe.
if [[ -f /var/lib/vela-instances/state.json ]]; then
  vela-instances >/dev/null 2>&1 || true   # its service notes progress once a minute; this notes it now
  cp -p /var/lib/vela-instances/state.json "$B/stores-progress.json"
  say "   OK    Practice stores: progress"
fi
if [[ -f /var/lib/vela-trials/state.json ]]; then
  # Listing the seats first counts the newest sign-ins.
  vela-trials >/dev/null 2>&1 || true
  mkdir "$B/trials"
  for f in state.json host_key host_key.pub pack; do
    [[ ! -e "/var/lib/vela-trials/$f" ]] || cp -a "/var/lib/vela-trials/$f" "$B/trials/"
  done
  [[ ! -d /usr/local/share/vela-trials/site ]] || cp -a /usr/local/share/vela-trials/site "$B/trials/"
  say "   OK    Terminal game: its pack, every seat's keys and progress"
fi
if [[ -f /var/lib/vela/sandbox/progress.json ]]; then
  cp -p /var/lib/vela/sandbox/progress.json "$B/sandbox-progress.json"
  say "   OK    Sandbox mission progress"
fi

# 4. Manifest: what this backup is, for vela-restore and for people.
commit=$(cat /opt/vela/.vela-version 2>/dev/null || git -C /opt/vela rev-parse --short HEAD 2>/dev/null || echo unknown)
{
  echo "# Vela backup manifest (vela-backup.sh)"
  echo "FORMAT=2"
  echo "NAME=$NAME"
  echo "ROLE=$ROLE"
  echo "BUILD=$BUILD"
  echo "MODE=$MODE"
  echo "DATA_ROOT=$DATA_ROOT"
  echo "VELA_VERSION=$commit"
  echo "MADE=$(date -u +%Y-%m-%dT%H:%MZ)"
  echo "HOST=$(hostname)"
} > "$B/MANIFEST"

# 5. Write it. Compressed (and encrypted) on this device first, so nothing
#    readable ever touches the drive.
tar -C "$B" -czf "$WORK/out" .
if [[ "$ENCRYPT" == yes ]]; then
  GH=$(mktemp -d /run/vela-gpg.XXXXXX)
  gpgrun() { gpg --homedir "$GH" --batch --quiet --no-options --pinentry-mode loopback --passphrase-fd 3 "$@" 3<<<"$PW"; }
  gpgrun --yes --symmetric --cipher-algo AES256 --s2k-mode 3 --s2k-digest-algo SHA512 --s2k-count 65011712 \
    --compress-algo none -o "$WORK/out.gpg" "$WORK/out" 2>"$WORK/gpg.log" \
    || die "the backup could not be encrypted: $(tail -1 "$WORK/gpg.log")"
  want=$(sha256sum < "$WORK/out")
  got=$(gpgrun --decrypt "$WORK/out.gpg" 2>/dev/null | sha256sum)
  [[ "$want" == "$got" ]] || die "the encrypted copy did not open again; no backup was written."
  mv "$WORK/out.gpg" "$WORK/out"
fi
size=$(stat -c %s "$WORK/out")
free=$(df -PB1 "$TO" | awk 'NR==2 {print $4}')
(( free > size + 1048576 )) || die "not enough room in $TO: the backup is $(numfmt --to=iec "$size"), $(numfmt --to=iec "$free") is free."
[[ "$(stat -f -c %T "$TO")" != msdos || $size -lt 4294967295 ]] || die "the backup is over 4 GB, too big for a FAT32 drive. Use a drive formatted as exFAT."
sum=$(sha256sum "$WORK/out" | cut -d' ' -f1)
PART="$OUT.part"
cp "$WORK/out" "$PART" || die "could not write to $TO. Try another drive."
mv -f "$PART" "$OUT"; PART=""
printf '%s  %s\n' "$sum" "${OUT##*/}" > "$OUT.sha256"
if [[ "$USB" == yes && "$USB_MOUNTED" == yes ]]; then
  # Read the file back from the drive itself (closing and opening the drive
  # empties this device's own copy of it), so a bad drive shows up now.
  usb_unmount || die "the USB drive would not close. Do not trust this copy; try again."
  blockdev --flushbufs "$USB_DEV"
  usb_mount rw
else sync -f "$OUT"; fi
( cd "$TO" && sha256sum -c --quiet "${OUT##*/}.sha256" ) >/dev/null 2>&1 \
  || die "the file reads back wrong from $TO. That drive is failing: use another one."
say "   OK    $(numfmt --to=iec "$size") written$([[ "$ENCRYPT" == yes ]] && echo ', encrypted') and read back correctly"

# 6. Keep the newest N.
if (( KEEP > 0 )); then
  mapfile -t old < <(find "$TO" -maxdepth 1 -type f -regextype posix-extended \
    -regex ".*/vela-backup-$NAME-[0-9]{8}T[0-9]{4}Z\.tar\.gz(\.gpg)?" | sort)
  if (( ${#old[@]} > KEEP )); then
    for f in "${old[@]:0:${#old[@]}-KEEP}"; do rm -f "$f" "$f.sha256"; done
    say "   OK    Kept the newest $KEEP backups of $NAME"
  fi
fi
if [[ "$QUIET" == yes ]]; then echo "$OUT"
elif [[ "$USB" == yes ]]; then
  closed=$USB_MOUNTED
  usb_unmount || die "the backup is written, but the drive would not close. Shut this device down before you unplug it."
  echo ""
  echo "Done: ${OUT##*/}"
  [[ "$closed" == yes ]] && echo "You can unplug the USB drive now." || echo "Eject the USB drive on the desktop before you unplug it."
  echo "After a rebuild, plug it in and run:  sudo vela-restore --usb"
else
  echo ""
  echo "Done: $OUT"
  echo "To put it back:  sudo vela-restore $OUT"
fi
