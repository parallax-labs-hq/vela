#!/bin/sh
# pick-disk.sh: runs inside the Debian installer (partman/early_command) on
# the Vela auto-install USB. Chooses the disk Debian is installed on:
# the first internal disk, NVMe before SATA, never a USB or removable drive
# and never the install USB itself. With no internal disk found, the
# installer asks instead (and its disk screen keeps Debian's own wording).
#   sh /cdrom/vela/pick-disk.sh <role key from roles.txt>
# A second internal disk is never touched here: the installer asks what to
# do with it (suggested answer by role), and late.sh does it after the
# install. The answer waits in /tmp/vela-second-drive.
log() { logger -t vela-pick-disk "$*" 2>/dev/null; echo "vela-pick-disk: $*" >&2; }

media=$(sed -n 's#^/dev/\([^ ]*\) /cdrom .*#\1#p' /proc/mounts | head -1)
media_disk=$(echo "$media" | sed -E 's/p?[0-9]+$//')
case "$media" in nvme*|mmcblk*) ;; *) media_disk=$(echo "$media" | sed -E 's/[0-9]+$//') ;; esac

ROLE=${1:-}
part_of() { case "$1" in nvme*|mmcblk*) echo "/dev/${1}p1" ;; *) echo "/dev/${1}1" ;; esac; }
label_of() { blkid -o value -s LABEL "$(part_of "$1")" 2>/dev/null || true; }
# Internal disks in order: NVMe, SATA/SAS, virtio, eMMC; never USB,
# removable or the install media. Within a kind they go by the slot they are
# plugged into, not by name: Linux numbers two NVMe drives in the order they
# answer, so nvme0n1 and nvme1n1 can swap from one start to the next.
candidates() {
  for kind in nvme sd vd mmcblk; do
    for path in /sys/block/$kind*; do
      [ -e "$path" ] || continue
      d=${path##*/}
      case "$d" in *boot[0-9]*|*rpmb) continue ;; esac   # eMMC boot areas
      [ "$d" = "$media_disk" ] && continue
      [ "$(cat "$path/removable" 2>/dev/null)" = 1 ] && continue
      readlink -f "$path" | grep -q '/usb' && continue
      [ "$(cat "$path/size" 2>/dev/null || echo 0)" -gt 0 ] || continue
      echo "$(readlink -f "$path") $d"
    done | sort | sed 's/.* //'
  done
}
# A drive that a Vela install set up as a data drive goes last, so a rebuild
# never offers to put Debian on it while another disk is there.
internal_disks() {
  data=""
  for d in $(candidates); do
    case "$(label_of "$d")" in vela-*) data="$data $d" ;; *) echo "$d" ;; esac
  done
  for d in $data; do echo "$d"; done
}
pick=$(internal_disks | head -1)
second=$(internal_disks | sed -n 2p)


# Is this computer healthy enough to install on? check-hardware.sh shows a
# screen only when it is not. "Check again" starts over: a drive may be back.
hw=$(dirname "$0")/check-hardware.sh
if [ -f "$hw" ]; then
  # shellcheck disable=SC2086  # no drive = no argument
  sh "$hw" ask $pick $second; [ $? -eq 3 ] && exec sh "$0" "$ROLE"
fi

if [ -z "$pick" ]; then
  log "no internal disk found; the installer will ask which disk to use"
  exit 0
fi
log "installing on /dev/$pick (install media: ${media:-unknown})"
# From here on, tell the person if the drive stops answering. Closed off from
# this script's input and output, which belong to the installer's questions.
if [ -f "$hw" ]; then
  setsid=""; command -v setsid >/dev/null 2>&1 && setsid=setsid
  $setsid sh /tmp/vela-hw/check-hardware.sh watch "$pick" </dev/null >/dev/null 2>&1 3>&- 4>&- 5>&- 6>&- &
fi
debconf-set partman-auto/disk "/dev/$pick"
debconf-set grub-installer/bootdev "/dev/$pick"
# "Write the changes to disks?" names this disk, with Yes highlighted
# (screens.sh). The question still stops the install once.
pick_gb=$(( $(cat "/sys/block/$pick/size" 2>/dev/null || echo 0) / 2097152 ))
pick_model=$(cat "/sys/block/$pick/device/model" 2>/dev/null | sed 's/  *$//')
sh "$(dirname "$0")/screens.sh" disk "/dev/$pick, ${pick_model:-disk} ${pick_gb} GB" || true

# ---------- The second internal disk: ask what to do with it ----------
rm -f /tmp/vela-second-drive
[ -n "$second" ] || exit 0
label=$(label_of "$second")
# Anything already on the drive (a file system on its first partition, or a
# partition table): then an erase answer is never the highlighted one.
fstype=$(blkid -o value -s TYPE "$(part_of "$second")" 2>/dev/null || true)
[ -n "$fstype" ] || fstype=$(blkid -o value -s PTTYPE "/dev/$second" 2>/dev/null || true)
gb=$(( $(cat "/sys/block/$second/size" 2>/dev/null || echo 0) / 2097152 ))
model=$(cat "/sys/block/$second/device/model" 2>/dev/null | sed 's/  *$//')
# Suggested use by role (the highlighted answer).
case "$ROLE" in
  vela-arx) want=vela-data ;;           # Vela's data and recordings
  vela-capitolium) want=vela-docker ;;     # the all-in-one stack's containers
  ep-targets) want=vela-targets ;;      # the practice targets' containers
  *) want=leave ;;
esac
c_data="Vela data at /srv/vela (erases the drive)"
c_docker="Docker data at /var/lib/docker (erases the drive)"
c_targets="Practice targets at /var/lib/docker (erases the drive)"
c_extra="Extra storage at /srv/data (erases the drive)"
c_keep="Keep what is on it (drive label $label) and use it again"
c_leave="Leave it alone (not used)"
choices=""; add() { choices="${choices:+$choices, }$1"; }
case "$label" in vela-data|vela-docker|vela-targets|vela-extra) add "$c_keep" ;; esac
case "$want" in
  vela-data) add "$c_data" ;; vela-docker) add "$c_docker" ;; vela-targets) add "$c_targets" ;;
esac
add "$c_leave"; [ "$want" = leave ] && add "$c_extra"
if [ "$label" = "$want" ]; then default=$c_keep
elif [ -n "$fstype" ]; then default=$c_leave   # holds something: erasing it must be a choice, never Enter
else case "$want" in
  vela-data) default=$c_data ;; vela-docker) default=$c_docker ;; vela-targets) default=$c_targets ;; *) default=$c_leave ;;
esac; fi
info="/dev/$second, ${model:-disk} ${gb} GB"
[ -n "$label" ] && info="$info, labelled $label"
[ -z "$label" ] && [ -n "$fstype" ] && info="$info, not empty ($fstype)"

answer=$default
if [ -f /usr/share/debconf/confmodule ] && debconf-loadtemplate vela /cdrom/vela/vela.templates 2>/dev/null; then
  . /usr/share/debconf/confmodule
  db_subst vela/second-drive CHOICES "$choices"
  db_subst vela/second-drive DISK "$info"
  db_set vela/second-drive "$default"
  db_fset vela/second-drive seen false
  db_input critical vela/second-drive || true
  db_go || true
  db_get vela/second-drive && answer=$RET
fi
case "$answer" in
  "$c_data") act=vela-data ;; "$c_docker") act=vela-docker ;; "$c_targets") act=vela-targets ;;
  "$c_extra") act=vela-extra ;; "$c_keep") act="keep-$label" ;; *) act=leave ;;
esac
echo "$act $second" > /tmp/vela-second-drive
log "second drive /dev/$second ($info): $act"
exit 0
