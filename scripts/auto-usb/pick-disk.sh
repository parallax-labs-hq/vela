#!/bin/sh
# pick-disk.sh: runs inside the Debian installer (partman/early_command) on
# the Vela auto-install USB. Chooses the disk Debian is installed on:
# the first internal disk, NVMe before SATA, never a USB or removable drive
# and never the install USB itself. Any other disk (a second SSD) is left
# untouched. With no internal disk found, the installer asks instead.
log() { logger -t vela-pick-disk "$*" 2>/dev/null; echo "vela-pick-disk: $*" >&2; }

media=$(sed -n 's#^/dev/\([^ ]*\) /cdrom .*#\1#p' /proc/mounts | head -1)
media_disk=$(echo "$media" | sed -E 's/p?[0-9]+$//')
case "$media" in nvme*|mmcblk*) ;; *) media_disk=$(echo "$media" | sed -E 's/[0-9]+$//') ;; esac

pick=""
for kind in nvme sd vd mmcblk; do
  for path in /sys/block/$kind*; do
    [ -e "$path" ] || continue
    d=${path##*/}
    case "$d" in *boot[0-9]*|*rpmb) continue ;; esac   # eMMC boot areas
    [ "$d" = "$media_disk" ] && continue
    [ "$(cat "$path/removable" 2>/dev/null)" = 1 ] && continue
    readlink -f "$path" | grep -q '/usb' && continue
    [ "$(cat "$path/size" 2>/dev/null || echo 0)" -gt 0 ] || continue
    pick=$d; break 2
  done
done

if [ -z "$pick" ]; then
  log "no internal disk found; the installer will ask which disk to use"
  exit 0
fi
log "installing on /dev/$pick (install media: ${media:-unknown})"
debconf-set partman-auto/disk "/dev/$pick"
debconf-set grub-installer/bootdev "/dev/$pick"
