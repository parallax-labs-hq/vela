#!/bin/sh
# late.sh: runs inside the Debian installer (preseed/late_command) on the
# Vela auto-install USB, after the new system is installed in /target.
#   sh /cdrom/vela/late.sh [vela-setup options for the role]
# 1. Installs the Wi-Fi and Bluetooth firmware and tools from the USB's DVD
#    part, so a USB adapter plugged in later just works (each package on its
#    own: one that is missing is skipped, it never stops the install).
# 2. Sets up the second internal drive as answered in the installer
#    (pick-disk.sh): formats and mounts it, keeps it, or leaves it alone.
# 3. Copies the Vela setup scripts onto the new system and turns on
#    vela-firstboot, which runs vela-setup for the role at the first start.
# 4. Rewords the "Installation complete" screen: take the USB drive out now.
OPTS="$*"
log() { logger -t vela-late "$*" 2>/dev/null; echo "vela-late: $*" >&2; }

# ---- 1. Firmware and wireless tools from the DVD part of the USB ----
PKGS="firmware-linux firmware-misc-nonfree firmware-mediatek firmware-realtek firmware-atheros firmware-iwlwifi firmware-brcm80211 firmware-libertas firmware-ti-connectivity firmware-intel-misc firmware-intel-sound wpasupplicant iw wireless-regdb rfkill usbutils smartmontools curl ca-certificates sudo dhcpcd-base"
mkdir -p /target/media/vela-usb
if mount --bind /cdrom /target/media/vela-usb; then
  echo 'deb [trusted=yes] file:/media/vela-usb trixie main non-free-firmware' > /target/etc/apt/sources.list.d/vela-usb.list
  in-target apt-get -q update >/dev/null 2>&1
  # All at once first: the start-up image is then rebuilt once, not after each
  # firmware package (minutes on a slow disk). The loop then finds them already
  # there, and gets the rest one by one if the first line failed.
  in-target sh -c "have=; for p in $PKGS; do apt-get -s install \$p >/dev/null 2>&1 && have=\"\$have \$p\"; done; DEBIAN_FRONTEND=noninteractive apt-get -y -q install \$have" >/dev/null 2>&1
  for p in $PKGS; do
    in-target sh -c "DEBIAN_FRONTEND=noninteractive apt-get -y -q install $p" >/dev/null 2>&1 \
      && log "installed $p" || log "skipped $p (not on this USB)"
  done
  rm -f /target/etc/apt/sources.list.d/vela-usb.list
  in-target apt-get -q update >/dev/null 2>&1
  umount /target/media/vela-usb
fi
rmdir /target/media/vela-usb 2>/dev/null

# ---- 2. The second drive ----
mount_for() {
  case "$1" in
    vela-data) echo /srv/vela ;; vela-docker|vela-targets) echo /var/lib/docker ;; vela-extra) echo /srv/data ;;
  esac
}
add_fstab() {  # label: mount it by label at its folder at every start
  dir=$(mount_for "$1")
  mkdir -p "/target$dir"
  sed -i "\#^LABEL=$1 #d" /target/etc/fstab
  echo "LABEL=$1 $dir ext4 defaults,nofail 0 2" >> /target/etc/fstab
  log "second drive: LABEL=$1 mounts at $dir"
}
if [ -f /tmp/vela-second-drive ]; then
  read -r act disk < /tmp/vela-second-drive
  case "$disk" in nvme*|mmcblk*) part="/dev/${disk}p1" ;; *) part="/dev/${disk}1" ;; esac
  case "$act" in
    vela-data|vela-docker|vela-targets|vela-extra)
      # One partition over the whole drive, ext4, labelled for its use.
      if [ -b "/dev/$disk" ] && [ "$disk" != "$(basename "$(sed -n 's#^\(/dev/[^ ]*\) /target .*#\1#p' /proc/mounts | head -1)" | sed -E 's/p?[0-9]+$//')" ]; then
        in-target wipefs -a "/dev/$disk" >/dev/null 2>&1
        # Never pipe into in-target: it talks to the installer on its
        # standard input, and a pipe there scrambles the installer's menus.
        printf 'label: gpt\n,,L\n' > /target/tmp/vela-sfdisk
        in-target sh -c "sfdisk -q /dev/$disk < /tmp/vela-sfdisk" >/dev/null 2>&1
        rm -f /target/tmp/vela-sfdisk
        udevadm settle 2>/dev/null; sleep 2
        if in-target mkfs.ext4 -q -F -L "$act" "$part" >/dev/null 2>&1; then
          add_fstab "$act"; log "second drive /dev/$disk erased and formatted as $act"
        else
          log "second drive /dev/$disk: formatting FAILED; left unused (set it up by hand: see the guide)"
        fi
      fi ;;
    keep-vela-data|keep-vela-docker|keep-vela-targets|keep-vela-extra)
      add_fstab "${act#keep-}"; log "second drive /dev/$disk kept with its data" ;;
    *) log "second drive /dev/$disk left alone" ;;
  esac
fi

# ---- 3. Vela setup and the first-start service ----
mkdir -p /target/usr/local/lib/vela /target/etc/vela /target/etc/issue.d
cp /cdrom/vela/vela-setup.sh /cdrom/vela/vela-check.sh /target/usr/local/lib/vela/
cp /cdrom/vela/vela-firstboot.sh /target/usr/local/sbin/vela-firstboot
cp /cdrom/vela/vela-firstboot.service /target/etc/systemd/system/vela-firstboot.service
chmod 755 /target/usr/local/lib/vela/*.sh /target/usr/local/sbin/vela-firstboot
chmod 644 /target/etc/systemd/system/vela-firstboot.service
{
  echo "# Written by the Vela auto-install USB ($(cat /cdrom/vela/built 2>/dev/null))."
  echo "ACCOUNT=$(cat /cdrom/vela/account)"
  echo "OPTIONS=\"$OPTS\""
} > /target/etc/vela/firstboot.conf
echo 'Vela: first-start setup waiting to run (log: /var/log/vela-firstboot.log)' > /target/etc/issue.d/vela.issue
in-target systemctl enable vela-firstboot.service >/dev/null 2>&1 \
  || ln -sf /etc/systemd/system/vela-firstboot.service /target/etc/systemd/system/multi-user.target.wants/vela-firstboot.service
log "vela-firstboot turned on (options: ${OPTS:-none})"

# ---- 4. The last screen says to take the USB drive out (screens.sh) ----
sh /cdrom/vela/screens.sh done || true
exit 0
