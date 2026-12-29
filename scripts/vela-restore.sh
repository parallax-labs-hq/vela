#!/bin/bash
# vela-restore.sh: put a vela-backup file onto a device, so it comes back after
# a rebuild, or a standby (such as Neptune) takes over from another server.
# Guide: docs/setup/backup-restore-vela-01.md
#
#   sudo vela-restore --usb          the newest backup of this device on the USB drive
#   sudo vela-restore FILE           one backup file
#   sudo vela-restore --check ...    look inside a backup, change nothing
#
# Before it: this device is provisioned for the same role (vela-setup, or the
# auto-install USB).
# What it does:
#   1. Checks the file (checksum, password, manifest, role) before changing
#      anything.
#   2. Saves this device's own settings, accounts and data to
#      /var/backups/vela/before-restore-<time>.tar.gz (undo).
#   3. Puts the settings, accounts and Vela's data in place.
#   4. Starts what was running and runs vela-check.
# What it never does: change this device's name, address, lab port or guards;
# turn on LIVE or ANIMUS, load an attack scope, or start reading switches. Each
# of those needs a person to say so again.
#
# Options:
#   --usb [DEV]    read from the USB drive (DEV such as /dev/sdb1 only when more
#                  than one is plugged in)
#   --from NAME    with --usb: the newest backup of another device, such as px-ep-01
#   --password-file FILE   take the backup's password from the first line of FILE
#   --check        only read the backup and say what it holds
#   --yes          do not ask before replacing this device's settings
#   --no-accounts  leave this device's accounts and ssh identity as they are
#   --keep-name    a Vela server keeps its own name in Vela (default: take the
#                  backup's name, so the class wall shows the same server)
set -euo pipefail
umask 077

FILE="" CHECK=no YES=no KEEPNAME=no ACCOUNTS=yes USB=no USB_WANT="" FROM="" PWFILE=""
die() { printf '\nvela-restore: %s\n' "$*" >&2; exit 1; }
need() { [[ $# -ge 2 && -n "$2" ]] || die "$1 needs a value (see --help)."; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --usb) USB=yes; shift; [[ "${1:-}" == /dev/* ]] && { USB_WANT="$1"; shift; } ;;
    --from) need "$@"; FROM="$2"; shift 2 ;;
    --password-file) need "$@"; PWFILE="$2"; shift 2 ;;
    --check) CHECK=yes; shift ;;
    --yes) YES=yes; shift ;;
    --no-accounts) ACCOUNTS=no; shift ;;
    --keep-name) KEEPNAME=yes; shift ;;
    -h|--help) sed -n '2,/^set -/{/^set -/!p}' "$0"; exit 0 ;;
    -*) die "unknown option $1 (see --help)" ;;
    *) FILE="$1"; shift ;;
  esac
done
ok()   { printf '   OK    %s\n' "$*"; }
note() { printf '   NOTE  %s\n' "$*"; }
[[ $EUID -eq 0 ]] || die "run with sudo (sudo vela-restore --usb)."
[[ "$USB" == no || -z "$FILE" ]] || die "use --usb or a file, not both. For another device's backup on the drive: --usb --from NAME"
[[ -z "$FROM" || "$USB" == yes ]] || die "--from goes with --usb."
[[ "$USB" == yes || -n "$FILE" ]] || die "say where the backup is: sudo vela-restore --usb, or sudo vela-restore FILE. (sudo vela-backup --list shows the ones on this device.)"

ROLEFILE=/etc/vela/lab-role
recorded() { [[ -f "$ROLEFILE" ]] && grep -E "^$1=" "$ROLEFILE" | tail -1 | cut -d= -f2- || true; }
fileval() { grep -E "^$2=" "$1" 2>/dev/null | tail -1 | cut -d= -f2- || true; }
set_env() {  # set_env FILE KEY VALUE
  if grep -qE "^$2=" "$1"; then sed -i "s|^$2=.*|$2=$3|" "$1"; else echo "$2=$3" >> "$1"; fi
}
NAME=$(recorded NAME); NAME=${NAME:-$(hostname)}

WORK="" GH="" USB_MOUNTED=no
cleanup() {
  [[ -z "$GH" ]] || { gpgconf --homedir "$GH" --kill all 2>/dev/null || true; rm -rf "${GH:?}"; }
  [[ -z "$WORK" ]] || rm -rf "${WORK:?}"
  [[ "$USB_MOUNTED" == no ]] || usb_unmount || true
}
trap cleanup EXIT
trap 'exit 130' INT TERM

# ---------- 1. Check the backup ----------
if [[ "$USB" == yes ]]; then
  for l in "$(dirname "$(readlink -f "$0")")/vela-usb.sh" /usr/local/lib/vela/vela-usb.sh; do
    # shellcheck source=scripts/vela-usb.sh
    [[ -f "$l" ]] && { . "$l"; break; }
  done
  declare -F usb_pick >/dev/null || die "part of this command (vela-usb.sh) is missing. On the update network, run sudo vela-setup --update, then sudo vela-setup."
  usb_pick "$USB_WANT"; usb_mount ro
  # The time in the name sorts by age; the drive may hold many devices.
  all=$(find "$USB_DIR/$USB_FOLDER" "$USB_DIR" -maxdepth 1 -type f -regextype posix-extended \
    -regex '.*/vela-backup-.+-[0-9]{8}T[0-9]{4}Z\.tar\.gz(\.gpg)?' -printf '%f\t%p\n' 2>/dev/null | sort || true)
  want=${FROM:-$NAME}
  FILE=$(awk -F'\t' -v n="vela-backup-$want-" 'index($1, n) == 1 && substr($1, length(n) + 1) ~ /^[0-9]+T[0-9]+Z\.tar/ {f = $2} END {print f}' <<<"$all")
  if [[ -z "$FILE" ]]; then
    have=$(cut -f1 <<<"$all" | sed -nE 's/^vela-backup-(.+)-[0-9]{8}T[0-9]{4}Z\..*/\1/p' | sort -u | xargs)
    [[ -n "$have" ]] || die "no backups on the USB drive $USB_TEXT."
    die "no backup of $want on the USB drive $USB_TEXT. It has backups of: $have. To use one of those: sudo vela-restore --usb --from NAME"
  fi
fi
[[ -f "$FILE" ]] || die "no file $FILE."
base=${FILE##*/}
echo "== 1/4 Checking $base"
if [[ -f "$FILE.sha256" ]]; then
  [[ "$(sha256sum < "$FILE" | cut -d' ' -f1)" == "$(cut -d' ' -f1 "$FILE.sha256")" ]] \
    || die "$base does not match its checksum file: the copy is damaged. Use another backup, or copy it again."
  ok "Checksum matches"
else
  note "No $base.sha256 next to it; checksum not checked"
fi
WORK=$(mktemp -d /var/tmp/vela-restore.XXXXXX)
if [[ "$FILE" == *.gpg ]]; then
  command -v gpg >/dev/null && command -v gpg-agent >/dev/null \
    || die "gpg is missing, which opens encrypted backups. Run sudo vela-setup on the update network (or: sudo apt install gnupg)."
  GH=$(mktemp -d /run/vela-gpg.XXXXXX)
  opened=no
  for try in 1 2 3; do
    if [[ -n "$PWFILE" ]]; then IFS= read -r PW < "$PWFILE" || [[ -n "$PW" ]] || die "could not read a password from $PWFILE."
    else
      [[ -t 0 ]] || die "this backup needs its password: run this in a terminal, or give --password-file FILE."
      read -rsp "   Backup password (nothing shows while you type): " PW; echo
    fi
    # gpg reports success only after its own check that nothing was altered.
    if gpg --homedir "$GH" --batch --quiet --no-options --pinentry-mode loopback --passphrase-fd 3 --yes \
         -o "$WORK/in" --decrypt "$FILE" 3<<<"$PW" 2>/dev/null; then opened=yes; break; fi
    [[ -z "$PWFILE" && $try -lt 3 ]] || break
    echo "   That password does not open it. Try again."
  done
  PW=""
  [[ "$opened" == yes ]] || die "the backup did not open. The password is wrong (it is the one typed when the backup was made), or the file is damaged. Nothing was changed."
  ok "Password accepted"
else
  cp "$FILE" "$WORK/in"
fi
[[ "$USB_MOUNTED" == no ]] || { usb_unmount && echo "   The USB drive is no longer needed; you can unplug it."; }
B="$WORK/b"; mkdir "$B"
tar -C "$B" -xzf "$WORK/in" 2>/dev/null || die "could not unpack $base: it is not a vela-backup file, or it is damaged."
# Only plain files and folders are restored.
odd=$(find "$B" -mindepth 1 ! -type f ! -type d -printf '%P\n' -delete | xargs)
[[ -z "$odd" ]] || note "Left out, not plain files: $odd"
mval() { fileval "$B/MANIFEST" "$1"; }
[[ -f "$B/MANIFEST" && -d "$B/etc-vela" ]] || die "$base is not a vela-backup file (no manifest)."
FORMAT=$(mval FORMAT)
[[ "$FORMAT" == 1 || "$FORMAT" == 2 ]] || die "this backup's format ($FORMAT) is newer than this vela-restore. Update first: sudo vela-setup --update"
B_NAME=$(mval NAME) B_ROLE=$(mval ROLE) B_BUILD=$(mval BUILD) B_MODE=$(mval MODE)
# The all-in-one build was called minerva until 2026-12-22: old backups and
# role records still match.
[[ "$B_ROLE" == minerva ]] && B_ROLE=capitolium
[[ "$B_BUILD" == minerva ]] && B_BUILD=capitolium
ok "Backup of $B_NAME (${B_ROLE:-unknown role}${B_BUILD:+, $B_BUILD build}), made $(mval MADE)${B_MODE:+, mode then $B_MODE}"
dbsize=none; [[ ! -d "$B/store" ]] || dbsize=$(du -sh "$B/store" | cut -f1)
people=$(cut -d: -f1 "$B/system/accounts" 2>/dev/null | xargs || true)
ok "Holds: settings ($(find "$B/etc-vela" -type f | wc -l) files), accounts (${people:-none}), Vela's data ($dbsize)$([[ -d "$B/plays" ]] && echo ', the play pack')$([[ -f "$B/stores-progress.json" ]] && echo ", the stores' progress")$([[ -d "$B/trials" ]] && echo ', the terminal game')"

# The vela-setup options the backed-up device was built with, as one line.
B_REC="$B/etc-vela/lab-role"
opts=""
for pair in ASSET:--asset BUILD:--build BROWSER:--browser STORE:--store; do
  v=$(fileval "$B_REC" "${pair%%:*}"); [[ "$v" =~ ^[A-Za-z0-9._-]+$ && "$v" != "$(recorded "${pair%%:*}")" ]] || continue
  # A standby has a sticker of its own; only a device without one is asked.
  [[ "$pair" != ASSET:* || -z "$(recorded ASSET)" ]] || continue
  [[ "$pair" == STORE:* && "$(fileval "$B_REC" TARGETS)" != yes ]] || opts+=" ${pair##*:} $v"
done
for pair in TARGETS:--targets METASPLOIT:--metasploit LAB_DNS:--lab-dns DESKTOP:--desktop CLAMAV:--clamav MEDIA:--media; do
  [[ "$pair" == LAB_DNS:* && "$B_ROLE" == services ]] && continue
  if [[ "$(fileval "$B_REC" "${pair%%:*}")" == yes && "$(recorded "${pair%%:*}")" != yes ]]; then opts+=" ${pair##*:}"; fi
done
if [[ "$CHECK" == yes ]]; then
  [[ -z "$opts" ]] || note "$B_NAME was built with options this device does not have: sudo vela-setup$opts"
  echo ""; echo "Checked only (--check): nothing changed."; exit 0
fi

ROLE=$(recorded ROLE) BUILD=$(recorded BUILD) ADDRESS=$(recorded ADDRESS)
[[ "$ROLE" == minerva ]] && ROLE=capitolium
[[ "$BUILD" == minerva ]] && BUILD=capitolium
[[ -f "$ROLEFILE" || -f /etc/vela/vela.env ]] \
  || die "this device has no Vela role yet. Provision it first for the same role (sudo vela-setup --name $B_NAME), then restore."
[[ -z "$B_ROLE" || -z "$ROLE" || "$B_ROLE" == "$ROLE" ]] \
  || die "this device is a $ROLE device and the backup is from a $B_ROLE device. Restore only onto the same role (provision this device as $B_NAME first)."
[[ -z "$B_BUILD" || -z "$BUILD" || "$B_BUILD" == "$BUILD" ]] \
  || die "this device is the $BUILD build and the backup is from the $B_BUILD build. Provision it with --build $B_BUILD first."
[[ ! -f "$B/etc-vela/vela.env" || ( -f /etc/vela/vela.env && -n "$(systemctl cat vela.service 2>/dev/null)" ) ]] \
  || die "Vela is not installed on this device yet. Finish sudo vela-setup first, then restore."
[[ "$ACCOUNTS" == no || -s "$B/system/accounts" ]] || ACCOUNTS=none
echo ""
what="settings"
[[ "$ACCOUNTS" != yes ]] || what="settings and passwords"
[[ ! -d "$B/store" ]] || what="${what/ and /, } and Vela's data"
echo "This replaces the $what on $NAME (${ADDRESS:-no lab address}) with the backup of $B_NAME made $(mval MADE)."
echo "The name, address and lab port of this device stay."
if [[ "$YES" != yes ]]; then
  [[ -t 0 ]] || die "nothing changed: run this in a terminal to confirm, or add --yes."
  read -rp "Type yes to go on: " a
  [[ "$a" == yes ]] || die "stopped; nothing changed."
fi

# ---------- 2. Undo copy of this device ----------
echo "== 2/4 Saving this device as it is now (undo)"
VB="$(dirname "$(readlink -f "$0")")/vela-backup"; [[ -f "$VB" ]] || VB="$VB.sh"
if UNDO=$(bash "$VB" --undo-copy --quiet 2>"$WORK/undo.log"); then
  ok "Saved to $UNDO"
  UNDOCMD="sudo vela-restore $UNDO"
else
  # A damaged store cannot be copied the safe way. That may be the reason for
  # this restore, so keep the files as they are and go on.
  root=$(fileval /etc/vela/vela.env VELA_DATA_ROOT); root=${root:-/var/lib/vela}
  mkdir -p /var/backups/vela; chmod 700 /var/backups/vela
  UNDO="/var/backups/vela/before-restore-raw-$(date -u +%Y%m%dT%H%M%SZ).tar.gz"
  systemctl stop vela >/dev/null 2>&1 || true
  paths=(etc/vela); [[ ! -d "$root/store" ]] || paths+=("${root#/}/store")
  tar -C / -czf "$UNDO" "${paths[@]}" || die "could not save an undo copy, so nothing was changed: $(tail -1 "$WORK/undo.log")"
  note "The usual copy failed ($(tail -1 "$WORK/undo.log")), so the settings and data were saved as they are: $UNDO"
  UNDOCMD="sudo tar -C / -xzf $UNDO"
fi

# ---------- 3. Put the backup in place ----------
echo "== 3/4 Restoring"
running=()
for s in vela vela-animus-store vela-animus-host vela-mail; do
  if systemctl is-active --quiet "$s" 2>/dev/null || [[ "$s" == vela && -f /etc/vela/vela.env ]]; then running+=("$s"); fi
done
[[ ${#running[@]} -eq 0 ]] || systemctl stop "${running[@]}" >/dev/null 2>&1 || true

# Settings, in the unpacked copy first.
new="$B/etc-vela"
if [[ -f "$new/vela.env" ]]; then
  E="$new/vela.env" OLD=/etc/vela/vela.env
  DATA_ROOT=$(fileval "$OLD" VELA_DATA_ROOT); DATA_ROOT=${DATA_ROOT:-/var/lib/vela}
  LOG_ROOT=$(fileval "$OLD" VELA_LOG_ROOT)
  set_env "$E" VELA_DATA_ROOT "$DATA_ROOT"
  set_env "$E" VELA_LOG_ROOT "${LOG_ROOT:-/var/log/vela}"
  set_env "$E" VELA_MODE TEST
  # LIVE's own sign-off does not travel, and TEST needs its sample player.
  if grep -q '^VELA_LIVE_ACK=' "$E"; then set_env "$E" VELA_LIVE_ACK ""; fi
  if [[ "$ROLE" == sensor || "$ROLE" == capitolium ]]; then
    prof=$(fileval "$E" COMPOSE_PROFILES)
    [[ ",$prof," == *,test,* ]] || set_env "$E" COMPOSE_PROFILES "test${prof:+,$prof}"
  fi
  # Port names can differ on other hardware.
  for k in VELA_CAPTURE_IFACE VELA_UPLINK_IFACE; do
    v=$(fileval "$E" "$k")
    [[ -z "$v" || -e "/sys/class/net/$v" ]] || set_env "$E" "$k" "$(fileval "$OLD" "$k")"
  done
  # A standby server takes over the name; every other device keeps its own.
  [[ "$KEEPNAME" == no && ( "$ROLE" == server || "$ROLE" == capitolium ) ]] || set_env "$E" VELA_SENSOR "$NAME"
fi
if [[ -f "$new/animus.env" ]]; then
  bind=$(fileval /etc/vela/animus.env VELA_STORE_BIND)
  set_env "$new/animus.env" VELA_SENSOR "$NAME"
  set_env "$new/animus.env" VELA_STORE_BIND "${bind:-127.0.0.1}"
  set_env "$new/animus.env" VELA_ANIMUS_ACK "$(fileval /etc/vela/animus.env VELA_ANIMUS_ACK)"
fi
[[ ! -f "$new/door.env" ]] || set_env "$new/door.env" VELA_SENSOR "$NAME"
[[ ! -f "$new/mail.env" || -z "$ADDRESS" ]] || set_env "$new/mail.env" VELA_MAIL_ADDR "$ADDRESS"
# Files vela-setup writes for this device's own ports and address, and what
# belongs to one lab session, are not copied: this device's own stay.
tar -C "$new" --exclude=./{lab-role,firstboot.conf,rt-guard.nft,target-guard.nft,lab-hosts,honeypot.env,targets,zone,scope.txt,range-lab} -cf - . \
  | tar -C /etc/vela --no-overwrite-dir -xf -
chown -R root:root /etc/vela
chmod -R go-w /etc/vela; chmod 755 /etc/vela
for f in vela.env animus.env; do [[ ! -f "/etc/vela/$f" ]] || chmod 640 "/etc/vela/$f"; done
[[ ! -f /etc/vela/wiring.key ]] || chmod 600 /etc/vela/wiring.key
[[ ! -d /etc/vela/tls ]] || chmod 755 /etc/vela/tls
for f in tls/vela.key orders.json; do [[ ! -f "/etc/vela/$f" ]] || chmod 600 "/etc/vela/$f"; done
ok "Settings from $B_NAME in /etc/vela"

# Accounts. Passwords are put back as the hashes they were saved as; nothing
# is ever unlocked, and no account is deleted.
restore_accounts() {
  local user kind hash groups g gs uid home line want
  while IFS=: read -r user kind hash groups; do
    [[ "$user" =~ ^[a-z_][a-z0-9_-]{0,31}$ && "$kind" =~ ^(admin|student|other)$ ]] || { note "Skipped an account line that is not valid"; continue; }
    if [[ "$kind" == student ]]; then
      # The limits come first: no student account without them.
      if [[ ! -f "$B/system/60-vela-student.conf" || ! -f "$B/system/10-vela-student.rules" ]]; then
        note "Skipped student account $user: its limits are not in the backup. Add it with: sudo vela-setup --student $user"; continue
      fi
      if id "$user" >/dev/null 2>&1 && ! grep -qw vela-student <<<"$(id -nG "$user")"; then
        note "Skipped student account $user: this device has a full account with that name"; continue
      fi
      getent group vela-student >/dev/null || groupadd --system vela-student
      [[ -f /etc/ssh/sshd_config.d/60-vela-student.conf ]] \
        || install -D -m 644 "$B/system/60-vela-student.conf" /etc/ssh/sshd_config.d/60-vela-student.conf
      [[ -f /etc/polkit-1/rules.d/10-vela-student.rules ]] \
        || install -D -m 644 "$B/system/10-vela-student.rules" /etc/polkit-1/rules.d/10-vela-student.rules
      groups=vela-student
    fi
    if id "$user" >/dev/null 2>&1; then
      uid=$(id -u "$user")
      (( uid >= 1000 && uid < 60000 )) || { note "Skipped $user: a system account here"; continue; }
      if [[ "$kind" != student ]] && grep -qw vela-student <<<"$(id -nG "$user")"; then
        note "Skipped $user: a student account here, a full account in the backup"; continue
      fi
      want=kept
    else
      useradd --create-home --shell /bin/bash "$user"; want=added
    fi
    IFS=, read -ra gs <<<"$groups"
    for g in "${gs[@]}"; do
      if [[ "$g" =~ ^[a-z_][a-z0-9_-]{0,31}$ && "$g" != root && "$g" != "$user" ]] && getent group "$g" >/dev/null; then usermod -aG "$g" "$user"; fi
    done
    home=$(getent passwd "$user" | cut -d: -f6)
    [[ "$kind" != student ]] || chmod 700 "$home"
    line="Account $user $want"
    if [[ "$hash" =~ ^\$[A-Za-z0-9./\$=,_-]+$ ]]; then chpasswd -e <<<"$user:$hash"; line+=", password as in the backup"
    else line+=", password not changed (it had none in the backup)"; fi
    if [[ "$kind" != student && -f "$B/system/keys/$user" && ! -L "$home/.ssh" && ! -L "$home/.ssh/authorized_keys" ]]; then
      install -d -m 700 -o "$user" -g "$(id -g "$user")" "$home/.ssh"
      touch "$home/.ssh/authorized_keys"
      # Add the keys that are missing; keep the ones already here.
      grep -vxFf "$home/.ssh/authorized_keys" "$B/system/keys/$user" > "$WORK/add" 2>/dev/null || true
      if [[ -s "$WORK/add" ]]; then
        [[ -z "$(tail -c1 "$home/.ssh/authorized_keys")" ]] || echo >> "$home/.ssh/authorized_keys"
        cat "$WORK/add" >> "$home/.ssh/authorized_keys"
      fi
      chown "$user:$(id -g "$user")" "$home/.ssh/authorized_keys"; chmod 600 "$home/.ssh/authorized_keys"
      line+=", ssh keys"
    fi
    ok "$line"
  done < "$B/system/accounts"
  # The device's ssh identity goes only onto the same device, so other
  # computers recognize it after a rebuild and no two devices share one.
  local k restored=no
  if [[ "$B_NAME" == "$NAME" ]]; then
    for k in "$B"/system/ssh/ssh_host_*_key; do
      [[ -f "$k" && -f "$k.pub" ]] && ssh-keygen -y -P "" -f "$k" >/dev/null 2>&1 || continue
      install -m 600 "$k" "/etc/ssh/${k##*/}"; install -m 644 "$k.pub" "/etc/ssh/${k##*/}.pub"; restored=yes
    done
  fi
  if command -v sshd >/dev/null; then
    if sshd -t 2>/dev/null; then systemctl try-restart ssh >/dev/null 2>&1 || true
    else note "The ssh settings did not pass their check; ssh was left running as it was (sudo sshd -t shows why)"; fi
  fi
  [[ "$restored" == no ]] || ok "ssh identity of $NAME put back, so other computers still recognize it"
}
case "$ACCOUNTS" in
  yes) restore_accounts ;;
  no) ok "Accounts left as they are (--no-accounts)" ;;
  none) note "This backup is from before accounts were saved: accounts left as they are" ;;
esac

if [[ -d "$B/store" ]]; then
  if [[ -f /etc/vela/vela.env ]]; then
    mkdir -p "$DATA_ROOT/store"
    find "${DATA_ROOT:?}/store" -mindepth 1 -delete
    cp -a "$B/store/." "$DATA_ROOT/store/"
    ok "Vela's data restored to $DATA_ROOT/store ($dbsize)"
  elif [[ -f /etc/vela/animus.env ]]; then
    # An endpoint keeps other things in this folder, so nothing is deleted:
    # SQLite loads each saved database over the one that is here.
    dir=$(fileval /etc/vela/animus.env VELA_DATA_DIR); dir=${dir:-/var/lib/vela}
    if python3 -I - "$B/store" "$dir" <<'PY'
import glob, os, sqlite3, sys
src, dst = sys.argv[1:3]
for s in glob.glob(os.path.join(src, "*.sqlite3")):
    a, b = sqlite3.connect(s), sqlite3.connect(os.path.join(dst, os.path.basename(s)))
    a.backup(b)
    b.close(); a.close()
    os.chmod(os.path.join(dst, os.path.basename(s)), os.stat(s).st_mode & 0o777)
PY
    then
      [[ ! -d "$B/store/pcaps" ]] || { mkdir -p "$dir/pcaps"; cp -a "$B/store/pcaps/." "$dir/pcaps/"; }
      ok "ANIMUS records restored to $dir ($dbsize)"
    else note "The ANIMUS records were not restored (lines above). Clear them with sudo vela-animus reset, then restore again"; fi
  fi
fi
if [[ -d "$B/plays" ]]; then
  mkdir -p /var/lib/vela/plays; cp -a "$B/plays/." /var/lib/vela/plays/
  chown -R root:root /var/lib/vela/plays; ok "Range play pack restored"
fi
# The practice target: the stores and the terminal game, made again with the
# saved progress. A device without --targets has neither command; the note at
# the end names the option.
if [[ -f "$B/stores-progress.json" ]]; then
  if [[ -x /usr/local/sbin/vela-instances && "$(recorded TARGETS)" == yes ]]; then
    systemctl stop vela-instances >/dev/null 2>&1 || true
    install -D -m 600 "$B/stores-progress.json" /var/lib/vela-instances/state.json
    # The new, empty stores go first: vela-instances asks a running store for
    # its progress before it believes the saved one.
    docker ps -aq --filter name=^vela-juice-shop | xargs -r docker rm -f >/dev/null 2>&1 || true
    store=$(recorded STORE)
    if out=$(vela-instances setup "${store:-gg}" 2>&1); then ok "Practice stores back, with their progress"
    else note "Practice stores: ${out##*$'\n'}"; fi
    systemctl start vela-instances >/dev/null 2>&1 || true
  else note "The practice stores' progress was not restored: this device has no practice targets yet. Add them (sudo vela-setup --targets), then restore again"; fi
fi
if [[ -d "$B/trials" ]]; then
  if [[ -x /usr/local/sbin/vela-trials && "$(recorded TARGETS)" == yes ]]; then
    systemctl stop vela-trials >/dev/null 2>&1 || true
    install -d -m 700 /var/lib/vela-trials
    for f in state.json host_key host_key.pub pack; do
      [[ -e "$B/trials/$f" ]] || continue
      rm -rf "/var/lib/vela-trials/$f"; cp -a "$B/trials/$f" /var/lib/vela-trials/
    done
    if [[ -d "$B/trials/site" ]]; then
      rm -rf /usr/local/share/vela-trials/site; install -d -m 755 /usr/local/share/vela-trials
      cp -a "$B/trials/site" /usr/local/share/vela-trials/
    fi
    chown -R root:root /var/lib/vela-trials /usr/local/share/vela-trials 2>/dev/null || true
    if [[ ! -d "$B/trials/pack" ]]; then ok "Terminal game: progress restored (it had no pack)"
    elif out=$(vela-trials rebuild 2>&1); then ok "Terminal game back: ${out##*OK    }"
    else note "Terminal game: ${out##*$'\n'} Then: sudo vela-trials rebuild"; fi
    systemctl start vela-trials >/dev/null 2>&1 || true
  else note "The terminal game was not restored: this device has no practice targets yet. Add them (sudo vela-setup --targets), then restore again"; fi
fi
if [[ -f "$B/sandbox-progress.json" ]]; then
  mkdir -p /var/lib/vela/sandbox; cp -p "$B/sandbox-progress.json" /var/lib/vela/sandbox/progress.json
  ok "Sandbox mission progress restored"
fi

# ---------- 4. Start and check ----------
echo "== 4/4 Starting and checking"
[[ ${#running[@]} -eq 0 ]] || systemctl restart "${running[@]}" >/dev/null 2>&1 || note "Not everything started again; vela-check shows what"
if [[ -f /etc/dnsmasq.d/vela-lab.conf ]]; then
  systemctl restart dnsmasq >/dev/null 2>&1 && ok "Lab DNS has your own names again" || note "Lab DNS did not start; check /etc/vela/lab-names"
fi
if [[ -f /etc/vela/vela.env ]]; then
  PORT=$(fileval /etc/vela/vela.env VELA_STORE_PORT); PORT=${PORT:-8040}
  up=no
  for _ in $(seq 1 60); do curl -fsS -m 3 "http://127.0.0.1:$PORT/api/health" >/dev/null 2>&1 && { up=yes; break; }; sleep 3; done
  [[ "$up" == yes ]] && ok "Vela answers on port $PORT, in TEST mode" || note "Vela did not answer within 3 minutes; vela-check shows why"
  if command -v vela-accounts >/dev/null; then
    signin=$(vela-accounts list 2>&1 | head -1) || true
    note "Dashboard sign-ins came with the backup. $signin"
  fi
fi
[[ "$B_MODE" != LIVE ]] || note "$B_NAME was in LIVE mode. LIVE needs its own sign-off here: follow the LIVE steps in the guide."
if [[ -f /etc/vela/wiring.env && -f /etc/vela/wiring.key ]] && ! systemctl is-active --quiet vela-wiring; then
  note "Real cables on the Network Map: the switch key is back, the reader is off. If this is your lab network, turn it on: sudo systemctl enable --now vela-wiring"
fi
[[ "$ROLE" != redteam ]] || note "No attack scope was restored. Load the lab's scope when the lab starts: sudo vela-play scope LAB"
[[ -z "$opts" ]] || note "$B_NAME was built with options this device does not have. To add them, on the update network: sudo vela-setup$opts"
echo ""
if command -v vela-check >/dev/null; then vela-check || true; echo ""; fi
echo "Done: $NAME now has the settings of $B_NAME from $(mval MADE)."
[[ "$ACCOUNTS" != yes ]] || echo "Sign in with the passwords from that time. Do not close this window until a new sign-in works."
echo "To undo:  $UNDOCMD"
