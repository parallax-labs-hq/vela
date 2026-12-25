# shellcheck shell=bash
# vela-usb.sh: find, mount and unmount a USB drive for vela-backup and
# vela-restore (both load this file; it does nothing by itself).
# Installed by vela-setup as /usr/local/lib/vela/vela-usb.sh.
#
# It never formats or erases anything, and it never picks:
#   - a drive that is not on USB,
#   - an install USB (a Debian or Vela one),
#   - a USB drive this device is running from or keeps its data on.
# The caller defines die().

# shellcheck disable=SC2034  # used by the two commands
USB_FOLDER=vela-backups        # the folder on the drive that holds the backups
USB_MNT=/run/vela-usb
USB_DEV="" USB_DIR="" USB_MOUNTED=no USB_TEXT=""

# usb_list: one line per usable partition: device, file system, size, label.
usb_list() {
  lsblk -J -o NAME,PATH,TYPE,TRAN,FSTYPE,SIZE,LABEL,PARTTYPE,MOUNTPOINTS | python3 -I -c '
import json, sys
GOOD = ("vfat", "exfat", "ext4", "ntfs")
EFI = "c12a7328-f81f-11d2-ba4b-00a0c93ec93b"
def tree(d):
    yield d
    for c in d.get("children") or []:
        yield from tree(c)
for disk in json.load(sys.stdin)["blockdevices"]:
    if disk.get("tran") != "usb":
        continue
    parts = list(tree(disk))
    if any(p.get("fstype") == "iso9660" for p in parts):
        continue   # an install USB
    mounts = [m for p in parts for m in (p.get("mountpoints") or []) if m]
    if any(not m.startswith(("/media/", "/run/media/", "/mnt", "/run/vela-usb")) for m in mounts):
        continue   # this device runs from it, or keeps data on it
    for p in parts:
        label = p.get("label") or ""
        if p.get("fstype") in GOOD and p.get("parttype") != EFI and not label.startswith("vela-"):
            print("\t".join((p["path"], p["fstype"], p["size"], label or "no label")))
'
}

# usb_pick [DEVICE]: sets USB_DEV, or stops with what to do.
usb_pick() {
  local want="$1" rows=() r
  mapfile -t rows < <(usb_list)
  if [[ -n "$want" ]]; then
    for r in "${rows[@]}"; do [[ "${r%%$'\t'*}" == "$want" ]] && rows=("$r") && break; done
    [[ "${rows[0]%%$'\t'*}" == "$want" ]] \
      || die "$want is not a USB drive partition that can hold backups. Leave it out, or see the drives with: lsblk -o NAME,TRAN,SIZE,LABEL,FSTYPE"
  fi
  if [[ ${#rows[@]} -eq 0 ]]; then
    die "no USB drive found. Plug one in (formatted as exFAT or FAT32), wait a few seconds and run this again. An install USB does not count."
  elif [[ ${#rows[@]} -gt 1 && -z "$want" ]]; then
    printf 'More than one USB drive is plugged in:\n' >&2
    for r in "${rows[@]}"; do IFS=$'\t' read -r a b c d <<<"$r"; printf '   %-12s %s, %s, %s\n' "$a" "$d" "$c" "$b" >&2; done
    die "unplug the ones you do not need, or name one after --usb, such as: --usb ${rows[0]%%$'\t'*}"
  fi
  IFS=$'\t' read -r USB_DEV USB_FS USB_SIZE USB_LABEL <<<"${rows[0]}"
  USB_TEXT="$USB_LABEL ($USB_DEV, $USB_SIZE)"
}

# usb_mount ro|rw: sets USB_DIR. A drive the desktop already opened is used
# where it is, and stays open afterwards.
usb_mount() {
  local mode="$1" opts
  USB_DIR=$(findmnt -n -o TARGET --source "$USB_DEV" 2>/dev/null | head -1 || true)
  if [[ -n "$USB_DIR" ]]; then
    [[ "$mode" == ro ]] || [[ -w "$USB_DIR" && ",$(findmnt -n -o OPTIONS --target "$USB_DIR")," != *,ro,* ]] \
      || die "the USB drive is open read-only at $USB_DIR. Eject it, plug it in again and run this again."
    return 0
  fi
  opts="$mode,nosuid,nodev,noexec"
  [[ "$USB_FS" == vfat || "$USB_FS" == exfat ]] && opts+=",umask=077"
  mkdir -p "$USB_MNT"
  mount -t "${USB_FS/#ntfs/ntfs3}" -o "$opts" "$USB_DEV" "$USB_MNT" 2>/dev/null \
    || die "could not open the USB drive $USB_TEXT. Try it in another computer, or use another drive."
  USB_DIR=$USB_MNT USB_MOUNTED=yes
}

usb_unmount() {
  [[ "$USB_MOUNTED" == yes ]] || return 0
  sync -f "$USB_MNT" 2>/dev/null || true
  umount "$USB_MNT" && USB_MOUNTED=no
}
