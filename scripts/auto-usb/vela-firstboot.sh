#!/bin/bash
# vela-firstboot: finishes a device installed from the Vela auto-install USB.
# Runs once at the first start (vela-firstboot.service), on the update
# network: downloads the newest vela-setup (the copy from the USB if the site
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
VELA_GET=${VELA_GET:-https://parallax-labs.org/get}   # the public download; needs no key
[[ $EUID -eq 0 ]] || { echo "vela-firstboot: run with sudo." >&2; exit 1; }
[[ -f "$CONF" ]] || { echo "vela-firstboot: no $CONF (this device was not installed from the auto-install USB)." >&2; exit 1; }
ACCOUNT=labadmin OPTIONS=""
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
   .        *     Parallax Labs Cyber Range     .     *
EOF_ART
)
banner() { mkdir -p "${ISSUE%/*}"; printf '%s\n\nVela: %s\n\n' "$ART" "$1" > "$ISSUE"
  agetty --reload 2>/dev/null || true; }   # a login prompt already on the screen shows the new text
say() { printf '\n== vela-firstboot: %s\n' "$*"; }
say "$(date '+%Y-%m-%d %H:%M') provisioning $NAME (options: ${OPTIONS:-none}${*:+ $*})"
banner "first-start setup is running for $NAME (log: /var/log/vela-firstboot.log)"

# The installer writes the update port's name into /etc/network/interfaces.
# The installed system can know the same USB adapter by another name (the
# installer may say enp0s20f0u2 where Debian says enx...), and so can a
# different adapter plugged in later. Then nothing starts it. If a port named
# there does not exist and exactly one USB port of the same kind (en... wired,
# wl... Wi-Fi) has no settings yet, that port takes the settings over.
NET=${VELA_SYS_NET:-/sys/class/net} IFS_FILE=${VELA_INTERFACES:-/etc/network/interfaces}   # overrides for tests only
repair_update_port() {
  local old kind d n free
  [[ -f "$IFS_FILE" ]] || return 0
  for old in $(awk '$1 == "iface" && $2 != "lo" && $3 == "inet" {print $2}' "$IFS_FILE"); do
    [[ -e "$NET/$old" ]] && continue
    kind=${old:0:2}; [[ "$kind" == en || "$kind" == wl ]] || continue
    free=()
    for d in "$NET/$kind"*; do
      [[ -e "$d" ]] || continue
      n=${d##*/}
      [[ "$(readlink -f "$d")" == */usb* ]] || continue
      grep -qsE "^[[:space:]]*iface[[:space:]]+$n[[:space:]]" "$IFS_FILE" "$IFS_FILE".d/* && continue
      free+=("$n")
    done
    [[ ${#free[@]} -eq 1 ]] || continue
    sed -i -E "s/^([[:space:]]*(auto|allow-hotplug|iface)[[:space:]]+)$old([[:space:]]|$)/\1${free[0]}\3/" "$IFS_FILE"
    say "update port: the installer called it $old, this system calls it ${free[0]}; settings moved"
    ifup "${free[0]}" >/dev/null 2>&1 || say "update port: ${free[0]} did not start (is the cable in, or the Wi-Fi in range?)"
  done
}

# Wait up to 3 minutes for the update network (Wi-Fi and USB adapters can be slow).
online=no
for i in $(seq 1 36); do
  [[ $i -eq 5 && -z "$(ip route show default 2>/dev/null)" ]] && repair_update_port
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

# The newest vela-setup and vela-check from parallax-labs.org; the USB's copy otherwise.
for f in vela-setup.sh vela-check.sh; do
  if [[ "$online" == yes ]] && command -v curl >/dev/null \
     && curl -fsSL -m 60 "$VELA_GET/$f" -o "$LIB/$f.new" \
     && bash -n "$LIB/$f.new"; then
    mv "$LIB/$f.new" "$LIB/$f"; say "$f: newest copy from parallax-labs.org"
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
  sync   # on disk before it is switched off, so a power cut here runs it again
  systemctl disable vela-firstboot.service >/dev/null 2>&1
  sync
  say "DONE: $NAME is provisioned. Check it with: sudo vela-check"
  hw=""; grep -qs '"result": "fail"' /var/lib/vela-hardware/state.json && hw=" HARDWARE PROBLEM found, see: sudo vela-hardware"
  banner "$NAME is provisioned (first-start setup done). Check it with: sudo vela-check$hw"
else
  say "FAILED (vela-setup exit $rc). Read the lines above, fix the cause, then run: sudo vela-firstboot (it also runs again at the next start)"
  banner "first-start setup FAILED for $NAME. Read /var/log/vela-firstboot.log, fix the cause, then run: sudo vela-firstboot"
fi
exit $rc
