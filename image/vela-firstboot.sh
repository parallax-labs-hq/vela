#!/bin/bash
# vela-firstboot: runs once, at the first boot of the Parallax Vela Pi image.
# The hostname set in Raspberry Pi Imager is the role name (ep-01, sen-N1,
# vela-01, px-ep-01 ...). vela-setup provisions that role from the offline
# bundle in /opt/vela-bundle; no internet needed. Log: /var/log/vela-firstboot.log
set -uo pipefail
exec >>/var/log/vela-firstboot.log 2>&1
echo "== vela-firstboot $(date -u +%FT%TZ) hostname=$(hostname)"
[[ -f /etc/vela/lab-role ]] && { echo "Already provisioned."; exit 0; }
# Imager's settings (hostname, user, Wi-Fi) are applied by cloud-init.
command -v cloud-init >/dev/null && cloud-init status --wait >/dev/null 2>&1
echo "cloud-init finished; hostname is now $(hostname)"
if /usr/local/sbin/vela-setup --name "$(hostname)" --firstboot --no-upgrade; then
  echo "== vela-firstboot: done"
else
  echo "== vela-firstboot: vela-setup did not finish. Log in and run: sudo vela-setup --name ROLE-NAME"
fi
exit 0
