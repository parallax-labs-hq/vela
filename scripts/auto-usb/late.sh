#!/bin/sh
# late.sh: runs inside the Debian installer (preseed/late_command) on the
# Vela auto-install USB, after the new system is installed in /target.
#   sh /cdrom/vela/late.sh [vela-setup options for the role]
# 1. Installs the Wi-Fi and Bluetooth firmware and tools from the USB's DVD
#    part, so a USB adapter plugged in later just works (each package on its
#    own: one that is missing is skipped, it never stops the install).
# 2. Copies the Vela setup scripts onto the new system and turns on
#    vela-firstboot, which runs vela-setup for the role at the first start.
OPTS="$*"
log() { logger -t vela-late "$*" 2>/dev/null; echo "vela-late: $*" >&2; }

# ---- 1. Firmware and wireless tools from the DVD part of the USB ----
PKGS="firmware-linux firmware-misc-nonfree firmware-mediatek firmware-realtek firmware-atheros firmware-iwlwifi firmware-brcm80211 firmware-libertas firmware-ti-connectivity firmware-intel-misc firmware-intel-sound wpasupplicant iw wireless-regdb rfkill usbutils curl ca-certificates sudo dhcpcd-base"
mkdir -p /target/media/vela-usb
if mount --bind /cdrom /target/media/vela-usb; then
  echo 'deb [trusted=yes] file:/media/vela-usb trixie main non-free-firmware' > /target/etc/apt/sources.list.d/vela-usb.list
  in-target apt-get -q update >/dev/null 2>&1
  for p in $PKGS; do
    in-target sh -c "DEBIAN_FRONTEND=noninteractive apt-get -y -q install $p" >/dev/null 2>&1 \
      && log "installed $p" || log "skipped $p (not on this USB)"
  done
  rm -f /target/etc/apt/sources.list.d/vela-usb.list
  in-target apt-get -q update >/dev/null 2>&1
  umount /target/media/vela-usb
fi
rmdir /target/media/vela-usb 2>/dev/null

# ---- 2. Vela setup and the first-start service ----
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
exit 0
