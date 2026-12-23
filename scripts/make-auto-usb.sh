#!/bin/bash
# make-auto-usb.sh: build the Vela auto-install USB image: the official
# Debian 13 DVD 1 image with a "Vela auto-install" boot menu added. Pick a
# role in that menu and the computer installs Debian by itself, then
# provisions the role (vela-setup) at its first start.
# Guide: docs/setup/auto-install-usb.md (build the drive). Each PC build
# guide (docs/setup/provision-*.md) has "Install with the auto-install USB".
#
#   bash scripts/make-auto-usb.sh --out /mnt/c/Users/<you>/Downloads
#
# Runs on Debian or Ubuntu, including WSL on a Windows PC. It:
#   1. downloads the newest Debian 13 DVD 1 image from cdimage.debian.org
#      (or uses the one you name with --iso) and checks its SHA256 against
#      Debian's published list,
#   2. asks once for an optional lab prefix (smith gives smith-ep-01) and the
#      administrator password the installed devices get, and stores only the
#      password's SHA-512 hash on the USB,
#   3. adds the Vela files (preseed answers, setup scripts) and the boot
#      menu, and writes vela-auto-<Debian image name>.iso next to it.
# Write that .iso to the USB drive with Rufus in DD Image mode.
#
# Options:
#   --out DIR        where the images go (default: the current folder)
#   --iso FILE       use a DVD 1 image you already downloaded (checked too)
#   --account USER   administrator account (default parallax)
#   --timezone TZ    time zone (default America/Los_Angeles)
#   --domain D       lab domain (default lab.parallax-labs.org)
#   --prefix P       lab prefix in front of every hostname (1-8 letters and
#                    digits, for example smith: smith-ep-01). Only the name
#                    changes; px is Parallax Labs' demo prefix and also adds
#                    100 to each address. Without it, the script asks
#                    (Enter = none).
#   --ask-password   do not store a password hash: the installer asks for it
#   --browser B      the ops workstation entry's browser: brave (default),
#                    firefox or none (vela-setup --browser)
#   --no-metasploit  the red-team entry leaves out Metasploit (about 1 GB)
# Per-device settings (--asset, --lab-iface) are not on the USB: after the
# first start, run sudo vela-setup with them (the device's build guide).
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
OUT="$PWD" ISO="" ACCOUNT=parallax TZONE=America/Los_Angeles DOMAIN=lab.parallax-labs.org ASKPW=no BROWSER=brave MSF=yes PREFIX="" PREFIX_SET=no
while [[ $# -gt 0 ]]; do
  case "$1" in
    --out) OUT="${2%/}"; shift 2 ;;
    --iso) ISO="$2"; shift 2 ;;
    --account) ACCOUNT="$2"; shift 2 ;;
    --timezone) TZONE="$2"; shift 2 ;;
    --domain) DOMAIN="$2"; shift 2 ;;
    --ask-password) ASKPW=yes; shift ;;
    --prefix) PREFIX="${2:-}"; PREFIX_SET=yes; shift 2 ;;
    --browser) BROWSER="${2,,}"; shift 2 ;;
    --no-metasploit) MSF=no; shift ;;
    -h|--help) sed -n 2,37p "$0"; exit 0 ;;
    *) echo "make-auto-usb: unknown option $1 (see --help)" >&2; exit 1 ;;
  esac
done
say() { printf '\n== %s\n' "$*"; }
die() { printf '\nmake-auto-usb: %s\n' "$*" >&2; exit 1; }
[[ "$ACCOUNT" =~ ^[a-z][a-z0-9-]{0,31}$ ]] || die "--account must be a Linux username (lower case, for example parallax)."
[[ "$DOMAIN" =~ ^[A-Za-z0-9.-]+$ ]] || die "--domain looks wrong: $DOMAIN"
[[ "$TZONE" =~ ^[A-Za-z0-9_+/-]+$ ]] || die "--timezone looks wrong: $TZONE (for example America/Los_Angeles)"
[[ "$BROWSER" =~ ^(brave|firefox|none)$ ]] || die "--browser must be brave, firefox or none (got '$BROWSER')."
for f in vela-setup.sh vela-check.sh auto-usb/preseed-common.cfg auto-usb/pick-disk.sh auto-usb/late.sh \
         auto-usb/vela-firstboot.sh auto-usb/vela-firstboot.service auto-usb/roles.txt auto-usb/vela.templates \
         auto-usb/screens.sh auto-usb/screens.templates; do
  [[ -f "$HERE/$f" ]] || die "missing $HERE/$f. Run this from your copy of the vela repository (git pull first)."
done
mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)

# ---------- Tools ----------
need=()
command -v xorriso >/dev/null || need+=(xorriso)
command -v curl >/dev/null || need+=(curl ca-certificates)
command -v openssl >/dev/null || need+=(openssl)
if [[ ${#need[@]} -gt 0 ]]; then
  say "Installing ${need[*]} (sudo may ask for your Linux password)"
  sudo apt-get -q update >/dev/null && sudo apt-get -y -q install "${need[@]}" >/dev/null
fi

# The Vela banner, on a terminal only (logs and pipes stay plain).
vela_banner() {
  [[ -t 1 ]] || return 0
  cat <<'ART'

   *            .              +            .          *
       _    __________    ___         .
      | |  / / ____/ /   /   |              *      .
      | | / / __/ / /   / /| |    +
      | |/ / /___/ /___/ ___ |          .
      |___/_____/_____/_/  |_|   *               +
   .        *      Parallax Labs lab range      .     *

ART
}
vela_banner
# ---------- 1. The official Debian 13 DVD 1 image ----------
CD=${VELA_DEBIAN_CD:-https://cdimage.debian.org/debian-cd/current/amd64/iso-dvd}  # override for tests only
say "1/3 Debian 13 DVD 1 image"
SUMS=$(mktemp); WORK=$(mktemp -d); trap 'rm -rf "$SUMS" "$WORK"' EXIT
curl -fsSL "$CD/SHA256SUMS" -o "$SUMS" || die "could not read $CD/SHA256SUMS. Check the internet connection."
if [[ -z "$ISO" ]]; then
  name=$(awk '/amd64-DVD-1\.iso$/ {print $2; exit}' "$SUMS")
  [[ -n "$name" ]] || die "no DVD 1 image listed in $CD/SHA256SUMS."
  ISO="$OUT/$name"
  if [[ ! -f "$ISO" ]] || ! grep -q "$(sha256sum "$ISO" | cut -d' ' -f1)  $name" "$SUMS"; then
    echo "   Downloading $name (about 4 GB) from cdimage.debian.org ..."
    curl -fL -C - --retry 3 -o "$ISO" "$CD/$name" || die "download failed. Run the same line again to continue it."
  fi
fi
[[ -f "$ISO" ]] || die "no image at $ISO."
name=$(basename "$ISO")
echo "   Checking $name against Debian's SHA256SUMS ..."
want=$(awk -v n="$name" '$2 == n {print $1}' "$SUMS")
[[ -n "$want" ]] || die "$name is not in the current SHA256SUMS ($CD/). Download the current DVD 1 image (or leave out --iso)."
have=$(sha256sum "$ISO" | cut -d' ' -f1)
[[ "$have" == "$want" ]] || die "$name does NOT match Debian's checksum. Delete it and run again."
echo "   OK  $name matches Debian's published SHA256."

# ---------- 2. Lab prefix and administrator password ----------
say "2/3 Lab prefix and administrator password for every device this USB installs"
check_prefix() { PREFIX=${PREFIX,,}; PREFIX=${PREFIX%-}; [[ -z "$PREFIX" || "$PREFIX" =~ ^[a-z][a-z0-9]{0,7}$ ]]; }
if [[ "$PREFIX_SET" == yes ]]; then
  check_prefix || die "--prefix must be 1-8 letters and digits, starting with a letter (for example smith)."
elif [[ -t 0 ]]; then
  echo "   A lab prefix goes in front of every hostname: smith gives smith-ep-01, smith-vela-01."
  echo "   It changes only the names, never the addresses. Press Enter for none (ep-01, vela-01)."
  while :; do
    read -rp "   Lab prefix: " PREFIX
    check_prefix && break
    echo "   Use 1-8 letters and digits, starting with a letter (or press Enter for none)."
  done
fi
if [[ -n "$PREFIX" ]]; then
  echo "   OK  Hostnames start with $PREFIX- (for example $PREFIX-ep-01)."
  [[ "$PREFIX" == px ]] && echo "   Note: px is the demo prefix: it also adds 100 to every address (px-ep-01 = 10.44.0.161)."
else
  echo "   OK  No lab prefix: plain role names (ep-01, vela-01)."
fi
if [[ "$ASKPW" == yes ]]; then
  PWLINES="# The installer asks for the password of $ACCOUNT (--ask-password)."
  echo "   The installer will ask for it on each device (--ask-password)."
else
  echo "   Account: $ACCOUNT. Type the password twice (nothing shows while you type)."
  while :; do
    read -rsp "   Password: " p1; echo
    read -rsp "   Again:    " p2; echo
    [[ -n "$p1" && "$p1" == "$p2" ]] && break
    echo "   The two did not match (or were empty). Try again."
  done
  hash=$(printf '%s' "$p1" | openssl passwd -6 -stdin); unset p1 p2
  PWLINES="d-i passwd/user-password-crypted password $hash"
  echo "   OK  Stored as a SHA-512 hash only (the password itself is not on the USB)."
fi

# ---------- 3. Vela files and boot menu ----------
say "3/3 Adding the Vela auto-install menu"
V="$WORK/vela"; mkdir -p "$V"
awk -v acct="$ACCOUNT" -v tz="$TZONE" -v dom="$DOMAIN" -v pw="$PWLINES" '
  { gsub(/@ACCOUNT@/, acct); gsub(/@TIMEZONE@/, tz); gsub(/@DOMAIN@/, dom) }
  /^@PASSWORD_LINES@$/ { print pw; next }
  { print }' "$HERE/auto-usb/preseed-common.cfg" > "$V/common.cfg"
cp "$HERE/vela-setup.sh" "$HERE/vela-check.sh" "$HERE/auto-usb/pick-disk.sh" "$HERE/auto-usb/late.sh" \
   "$HERE/auto-usb/vela-firstboot.sh" "$HERE/auto-usb/vela-firstboot.service" "$HERE/auto-usb/vela.templates" \
   "$HERE/auto-usb/screens.sh" "$HERE/auto-usb/screens.templates" "$V/"
echo "$ACCOUNT" > "$V/account"
commit=$(git -C "$HERE" rev-parse --short HEAD 2>/dev/null || echo unknown)
echo "built $(date -u '+%Y-%m-%d %H:%MZ') from vela $commit, $name; ops browser $BROWSER, Metasploit $MSF, prefix ${PREFIX:-none}" > "$V/built"

# Role files and menu entries, one per line of roles.txt.
BOOT="auto=true priority=high locale=en_US.UTF-8 keymap=us"
grub_menu="$WORK/grub-vela.cfg" sys_menu="$WORK/vela.cfg"
{
  echo ""
  echo "# Vela auto-install (scripts/make-auto-usb.sh). Each entry ERASES the computer's first internal disk."
  echo "submenu --hotkey=v 'Vela auto-install (erases the disk) ...' {"
  # First (and highlighted) entry: what to plug in and what the installer
  # will ask. It only shows text; Esc goes back to the roles.
  echo "  menuentry 'Read me first: what to plug in, what it asks' {"
  while IFS= read -r line; do printf '    echo \"%s\"\n' "$line"; done <<'HELP'
Vela auto-install: read me first
--------------------------------
Every role below ERASES this computer's first internal disk.
The USB drive and any second drive are never erased without asking.

Before you pick a role:
  * Update network on a USB adapter: USB Ethernet (cable to your home or
    office router) or USB Wi-Fi.
  * Built-in network port UNPLUGGED: it becomes the lab port.

The installer picks the network port with a cable plugged in (your USB
adapter) by itself, then stops only for these screens:
  Wi-Fi name and password    USB Wi-Fi only
  Hostname                   filled in; change only the number
  Second drive               blank drive: press Enter. Used drive: choose
                             the "erases the drive" answer to reuse it
  Write the changes to disks?  check the disk it names, Yes is highlighted
  Installation complete      pull the USB drive out, then Continue

Guide: your device's build guide at parallax-labs.org/guides
Press Esc to go back to the roles.
HELP
  echo "    sleep --interruptible 900"
  echo "  }"
} > "$grub_menu"
{
  echo "# Vela auto-install (scripts/make-auto-usb.sh). Each entry ERASES the computer's first internal disk."
  echo "menu begin vela"
  echo "  menu label ^Vela auto-install (erases the disk)"
  echo "  menu title Vela auto-install: pick a role (erases the internal disk)"
} > "$sys_menu"
while IFS='|' read -r key host desktop opts label; do
  [[ -z "$key" || "$key" == \#* ]] && continue
  case "$BROWSER" in brave) bl=Brave ;; firefox) bl="Firefox ESR" ;; none) bl="no browser" ;; esac
  if [[ "$MSF" == yes ]]; then mo=--metasploit ml=", Metasploit"; else mo="" ml=""; fi
  opts=${opts//@BROWSER@/$BROWSER}; opts=${opts//@MSF@/$mo}
  label=${label//@BROWSER_LABEL@/$bl}; label=${label//@MSF_LABEL@/$ml}
  tasks="standard, ssh-server"; [[ "$desktop" == xfce ]] && tasks="standard, ssh-server, desktop, xfce-desktop"
  cat > "$V/role-$key.cfg" <<ROLE
# role-$key.cfg: $label (made by make-auto-usb.sh from roles.txt)
d-i preseed/include string common.cfg
# The hostname is the role name: shown with this default, change the number.
d-i netcfg/get_hostname string ${PREFIX:+$PREFIX-}$host
d-i netcfg/get_hostname seen false
tasksel tasksel/first multiselect $tasks
# The disk: the first internal one; the installer asks about a second one.
d-i partman/early_command string sh /cdrom/vela/pick-disk.sh $key
d-i preseed/late_command string sh /cdrom/vela/late.sh $opts
ROLE
  cat >> "$grub_menu" <<ENTRY
  menuentry '$label' {
    set background_color=black
    linux    /install.amd/vmlinuz $BOOT file=/cdrom/vela/role-$key.cfg vga=788 --- quiet
    initrd   /install.amd/initrd.gz
  }
ENTRY
  cat >> "$sys_menu" <<ENTRY
  label vela-$key
    menu label $label
    kernel /install.amd/vmlinuz
    append $BOOT file=/cdrom/vela/role-$key.cfg vga=788 initrd=/install.amd/initrd.gz --- quiet
    text help
      ERASES the first internal disk. Update network on a USB adapter
      (USB Ethernet or USB Wi-Fi); built-in port unplugged. Then:
      hostname (change the number), Write the changes to disks? (Yes),
      Installation complete (pull the USB out). See the build guide
    endtext
ENTRY
done < "$HERE/auto-usb/roles.txt"
echo "}" >> "$grub_menu"
printf '  label vela-back\n    menu label ^Back to the main menu\n    menu exit\nmenu end\n' >> "$sys_menu"

# Boot menus from the image: GRUB (UEFI computers) and ISOLINUX (older BIOS).
xorriso -osirrox on -indev "$ISO" -extract /boot/grub/grub.cfg "$WORK/grub.cfg" \
  -extract /isolinux/menu.cfg "$WORK/menu.cfg" >/dev/null 2>&1 || true
[[ -s "$WORK/grub.cfg" ]] || die "no /boot/grub/grub.cfg in $name. Is it the amd64 DVD 1 image?"
chmod u+w "$WORK/grub.cfg" "$WORK/menu.cfg" 2>/dev/null || true
cat "$grub_menu" >> "$WORK/grub.cfg"
maps=(-map "$V" /vela -map "$WORK/grub.cfg" /boot/grub/grub.cfg)
if [[ -s "$WORK/menu.cfg" ]]; then
  if grep -q '^include txt.cfg' "$WORK/menu.cfg"; then
    sed -i '0,/^include txt.cfg/s//&\ninclude vela.cfg/' "$WORK/menu.cfg"
  else
    echo "include vela.cfg" >> "$WORK/menu.cfg"
  fi
  maps+=(-map "$WORK/menu.cfg" /isolinux/menu.cfg -map "$sys_menu" /isolinux/vela.cfg)
fi

NEW="$OUT/vela-auto-$name"
rm -f "$NEW"
echo "   Writing $(basename "$NEW") (a few minutes) ..."
xorriso -indev "$ISO" -outdev "$NEW" "${maps[@]}" -boot_image any replay >"$WORK/xorriso.log" 2>&1 \
  || { tail -20 "$WORK/xorriso.log" >&2; die "xorriso could not write the image."; }
( cd "$OUT" && sha256sum "$(basename "$NEW")" > "$(basename "$NEW").sha256" )
say "Done"
echo "   Image:     $NEW"
echo "   Checksum:  $NEW.sha256"
echo "   Contents:  $(cat "$V/built")"
echo "   Next: write the image to the USB drive with Rufus in DD Image mode (guide step 3)."
