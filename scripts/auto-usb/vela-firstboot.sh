#!/bin/bash
# vela-firstboot: finishes a device installed from the Vela auto-install USB.
# Runs once at the first start (vela-firstboot.service), on the update
# network: downloads the newest vela-setup (the copy from the USB if GitHub
# cannot be reached) and runs it for the role in the hostname typed during
# the install, with the options of the role chosen in the USB's boot menu.
# On success it turns itself off; on failure it tries again at the next start.
#
# Run it again by hand; any vela-setup option added at the end wins:
#   sudo vela-firstboot
#   sudo vela-firstboot --name ep-03            (also renames the device)
#   sudo vela-firstboot --lab-iface enp2s0      (two built-in wired ports)
# Guide: docs/setup/auto-install-usb.md. Log: /var/log/vela-firstboot.log
set -uo pipefail

CONF=/etc/vela/firstboot.conf
LOG=/var/log/vela-firstboot.log
ISSUE=/etc/issue.d/vela.issue
LIB=/usr/local/lib/vela
API=https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts
[[ $EUID -eq 0 ]] || { echo "vela-firstboot: run with sudo." >&2; exit 1; }
[[ -f "$CONF" ]] || { echo "vela-firstboot: no $CONF (this device was not installed from the auto-install USB)." >&2; exit 1; }
ACCOUNT=parallax OPTIONS=""
# shellcheck source=/dev/null
. "$CONF"
NAME=$(hostname)
args=("$@")
for ((i = 0; i < ${#args[@]} - 1; i++)); do [[ "${args[i]}" == --name ]] && NAME=${args[i+1]}; done

exec > >(tee -a "$LOG") 2>&1
# The console login screen: the Vela banner and the setup status. (agetty
# reads backslashes as codes; the banner has none.)
ART=$(cat <<'EOF_ART'
   *            .              +            .          *
       _    __________    ___         .
      | |  / / ____/ /   /   |              *      .
      | | / / __/ / /   / /| |    +
      | |/ / /___/ /___/ ___ |          .
      |___/_____/_____/_/  |_|   *               +
   .        *      Parallax Labs lab range      .     *
EOF_ART
)
banner() { mkdir -p "${ISSUE%/*}"; printf '%s\n\nVela: %s\n\n' "$ART" "$1" > "$ISSUE"; }
say() { printf '\n== vela-firstboot: %s\n' "$*"; }
say "$(date '+%Y-%m-%d %H:%M') provisioning $NAME (options: ${OPTIONS:-none}${*:+ $*})"
banner "first-start setup is running for $NAME (log: /var/log/vela-firstboot.log)"

# Wait up to 3 minutes for the update network (Wi-Fi and USB adapters can be slow).
online=no
for _ in $(seq 1 36); do
  if [[ -n "$(ip route show default 2>/dev/null)" ]] && getent hosts deb.debian.org >/dev/null 2>&1; then online=yes; break; fi
  sleep 5
done
[[ "$online" == yes ]] && say "update network: connected" || say "update network: not reached after 3 minutes"

# curl, which vela-setup uses to check the internet, is normally installed
# from the USB; if not, get it from Debian's own archive.
if [[ "$online" == yes ]] && ! command -v curl >/dev/null; then
  if ! grep -rqsE 'deb\.debian\.org' /etc/apt/sources.list /etc/apt/sources.list.d/; then
    printf '%s\n' "Types: deb" "URIs: http://deb.debian.org/debian" "Suites: trixie trixie-updates" \
      "Components: main non-free-firmware" "Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg" "" \
      "Types: deb" "URIs: http://security.debian.org/debian-security" "Suites: trixie-security" \
      "Components: main non-free-firmware" "Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg" \
      > /etc/apt/sources.list.d/debian.sources
  fi
  [[ -f /etc/apt/sources.list ]] && sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list
  apt-get -q update >/dev/null && DEBIAN_FRONTEND=noninteractive apt-get -y -q install curl ca-certificates >/dev/null \
    && say "installed curl from Debian's archive"
fi

# The newest vela-setup and vela-check from GitHub; the USB's copy otherwise.
for f in vela-setup.sh vela-check.sh; do
  if [[ "$online" == yes ]] && command -v curl >/dev/null \
     && curl -fsSL -m 60 -H 'Accept: application/vnd.github.raw' "$API/$f" -o "$LIB/$f.new" \
     && bash -n "$LIB/$f.new"; then
    mv "$LIB/$f.new" "$LIB/$f"; say "$f: newest copy from GitHub"
  else
    rm -f "$LIB/$f.new"; say "$f: using the copy from the USB"
  fi
done
chmod 755 "$LIB"/*.sh

# A second drive the installer set up (fstab LABEL=vela-...): make sure it
# is mounted before vela-setup looks for it. A nofail mount is not waited
# for at start-up, and vela-01 finds its data drive by /srv/vela being mounted.
while read -r spec dir _; do
  case "$spec" in LABEL=vela-*) ;; *) continue ;; esac
  mountpoint -q "$dir" && continue
  for _ in $(seq 1 12); do mount "$dir" 2>/dev/null && break; sleep 5; done
  if mountpoint -q "$dir"; then say "second drive: ${spec#LABEL=} mounted at $dir"
  else say "second drive: ${spec#LABEL=} is NOT mounted at $dir (is the drive in? lsblk -f lists drives)"; fi
done < /etc/fstab

say "running vela-setup"
# shellcheck disable=SC2086  # OPTIONS holds several words on purpose
bash "$LIB/vela-setup.sh" --name "$NAME" --account "$ACCOUNT" --firstboot $OPTIONS "$@"
rc=$?
if [[ $rc -eq 0 ]]; then
  systemctl disable vela-firstboot.service >/dev/null 2>&1
  say "DONE: $NAME is provisioned. Check it with: sudo vela-check"
  banner "$NAME is provisioned (first-start setup done). Check it with: sudo vela-check"
else
  say "FAILED (vela-setup exit $rc). Read the lines above, fix the cause, then run: sudo vela-firstboot (it also runs again at the next start)"
  banner "first-start setup FAILED for $NAME. Read /var/log/vela-firstboot.log, fix the cause, then run: sudo vela-firstboot"
fi
exit $rc
