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
#   1. finds the newest Debian 13 DVD 1 image in --out (any file name, matched
#      by checksum) or downloads it from cdimage.debian.org (resumes by itself)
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
#   --account USER   administrator account (default labadmin)
#   --timezone TZ    time zone (default America/Los_Angeles)
#   --domain D       lab domain (default home.arpa)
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
OUT="$PWD" ISO="" ACCOUNT=labadmin TZONE=America/Los_Angeles DOMAIN=home.arpa ASKPW=no BROWSER=brave MSF=yes PREFIX="" PREFIX_SET=no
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
[[ "$ACCOUNT" =~ ^[a-z][a-z0-9-]{0,31}$ ]] || die "--account must be a Linux username (lower case, for example labadmin)."
[[ "$DOMAIN" =~ ^[A-Za-z0-9.-]+$ ]] || die "--domain looks wrong: $DOMAIN"
[[ "$TZONE" =~ ^[A-Za-z0-9_+/-]+$ ]] || die "--timezone looks wrong: $TZONE (for example America/Los_Angeles)"
[[ "$BROWSER" =~ ^(brave|firefox|none)$ ]] || die "--browser must be brave, firefox or none (got '$BROWSER')."
for f in vela-setup.sh vela-check.sh auto-usb/preseed-common.cfg auto-usb/pick-disk.sh auto-usb/late.sh \
         auto-usb/vela-firstboot.sh auto-usb/vela-firstboot.service auto-usb/roles.txt auto-usb/vela.templates \
         auto-usb/screens.sh auto-usb/screens.templates auto-usb/check-hardware.sh; do
  [[ -f "$HERE/$f" ]] || die "missing $HERE/$f. Download Vela again: https://parallax-labs.org/get/vela.zip"
done
mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)

# ---------- Tools ----------
need=()
command -v xorriso >/dev/null || need+=(xorriso)
command -v curl >/dev/null || need+=(curl ca-certificates)
command -v openssl >/dev/null || need+=(openssl)
if [[ ${#need[@]} -gt 0 ]]; then
  say "Installing ${need[*]} (sudo may ask for your Linux password)"
  sudo apt-get -q update >/dev/null && sudo DEBIAN_FRONTEND=noninteractive apt-get -y -q install "${need[@]}" >/dev/null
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
   .        *      Parallax Labs Lab Range      .     *

ART
}
vela_banner
# ---------- 1. The official Debian 13 DVD 1 image ----------
CD=${VELA_DEBIAN_CD:-https://cdimage.debian.org/debian-cd/current/amd64/iso-dvd}  # override for tests only
say "1/3 Debian 13 DVD 1 image"
SUMS=$(mktemp); WORK=$(mktemp -d); trap 'rm -rf "$SUMS" "$WORK"' EXIT
curl -fsSL "$CD/SHA256SUMS" -o "$SUMS" || die "could not read $CD/SHA256SUMS. Check the internet connection."
# Shown as a Windows path when it is one (/mnt/c/Users/... -> C:\Users\...).
winpath() { if [[ "$1" =~ ^/mnt/([a-z])(/.*)?$ ]]; then local d=${BASH_REMATCH[1]} r=${BASH_REMATCH[2]}; printf '%s:%s' "${d^^}" "${r//\//\\}"; else printf '%s' "$1"; fi; }
# Is this file one of the images in SHA256SUMS? Prints the official name.
# Remembers the last file it hashed, so a 4 GB image is read only once.
HASHED="" HASHED_NAME=""
official() {
  if [[ "$1" != "$HASHED" ]]; then
    local h; h=$(sha256sum "$1" | cut -d' ' -f1)
    HASHED=$1 HASHED_NAME=$(awk -v h="$h" '$1 == h {print $2; exit}' "$SUMS")
  fi
  printf '%s' "$HASHED_NAME"
}
if [[ -z "$ISO" ]]; then
  name=$(awk '/amd64-DVD-1\.iso$/ {print $2; exit}' "$SUMS")
  [[ -n "$name" ]] || die "no DVD 1 image listed in $CD/SHA256SUMS."
  echo "   Looking for $name in $(winpath "$OUT") ..."
  ISO="$OUT/$name"
  if [[ -f "$ISO" ]] && [[ "$(official "$ISO")" == "$name" ]]; then :
  else
    # A copy under another name (...DVD-1 (1).iso) counts if its
    # checksum matches. Files under 3 GB are partial downloads: skipped.
    found=""
    while IFS= read -r -d '' f; do
      [[ "$f" == "$ISO" || "$(basename "$f")" == vela-auto-* ]] && continue
      (( $(stat -c %s "$f") > 3000000000 )) || continue
      echo "   Checking $(basename "$f") ..."
      [[ "$(official "$f")" == "$name" ]] && { found=$f; break; }
      echo "   $(basename "$f") is not $name (an older or damaged image): not used."
    done < <(find "$OUT" -maxdepth 1 -type f -iname '*DVD-1*.iso' -print0 2>/dev/null)
    if [[ -n "$found" ]]; then ISO=$found
    else
      if [[ -f "$ISO" ]]; then echo "   $name is there but not complete: continuing the download."
      else echo "   Not found. To skip the download, put $name in $(winpath "$OUT") and run again."; fi
      echo "   Downloading $name (about 4 GB) from cdimage.debian.org ..."
      # A dropped or timed-out connection resumes where it stopped (up to 20 tries).
      ok_dl=no
      for try in $(seq 1 20); do
        rc=0
        curl -fL -C - --connect-timeout 30 --speed-limit 1024 --speed-time 60 -o "$ISO" "$CD/$name" || rc=$?
        HASHED=""
        [[ $rc -eq 0 ]] && { ok_dl=yes; break; }
        # 23: the file cannot be written; trying again would not help.
        [[ $rc -eq 23 ]] && die "could not write $name to $(winpath "$OUT"). Is the drive full, or the file open in another program? Fix that and run the same line again: it continues where it stopped."
        # 33: the server cannot resume, so start this file again.
        [[ $rc -eq 33 ]] && rm -f "$ISO"
        echo "   Connection dropped (curl error $rc). Resuming in 10 s (try $try of 20) ..."; sleep 10
      done
      HASHED=""
      [[ $ok_dl == yes ]] || die "download still failing. Run the same line again later: it continues where it stopped."
    fi
  fi
fi
[[ -f "$ISO" ]] || die "no image at $ISO."
echo "   Checking $(basename "$ISO") against Debian's SHA256SUMS ..."
name=$(official "$ISO")
[[ -n "$name" ]] || die "$(basename "$ISO") does NOT match any image in Debian's current SHA256SUMS ($CD/). Delete it and run again (or leave out --iso)."
[[ "$name" == *amd64-DVD-1.iso || -n "${VELA_DEBIAN_CD:-}" ]] || die "$(basename "$ISO") is $name, not the DVD 1 image."
if [[ "$(basename "$ISO")" == "$name" ]]; then echo "   OK  $name matches Debian's published SHA256."
else echo "   OK  $(basename "$ISO") is $name and matches Debian's published SHA256."; fi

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
   "$HERE/auto-usb/screens.sh" "$HERE/auto-usb/screens.templates" "$HERE/auto-usb/check-hardware.sh" "$V/"
# The hardware check before the install (check-hardware.sh) reads the drives'
# own health reports with smartctl, which the installer does not have. It and
# the libraries it needs come from the image itself (checked above).
SMART_PKGS="smartmontools kbd libc6 libstdc++6 libgcc-s1 libcap-ng0 libselinux1 libpcre2-8-0"
add_smart() {
  local list p deb x="$WORK/debs"
  mkdir -p "$x/root" "$V/smart"
  list=$(xorriso -osirrox on -indev "$ISO" -find /pool -name '*_amd64.deb' -exec echo -- 2>/dev/null | tr -d "'")
  for p in $SMART_PKGS; do
    deb=$(grep -F "/${p}_" <<<"$list" | head -1)
    [[ -n "$deb" ]] || { echo "   Note: no $p on this image."; return 1; }
    xorriso -osirrox on -indev "$ISO" -extract "$deb" "$x/$p.deb" >/dev/null 2>&1 && dpkg-deb -x "$x/$p.deb" "$x/root" || return 1
  done
  for p in smartctl chvt 'libc.so.6' 'libm.so.6' 'libstdc++.so.6' 'libgcc_s.so.1' 'libcap-ng.so.0' 'libselinux.so.1' 'libpcre2-8.so.0'; do
    p=$(find "$x/root" -name "$p" | head -1); [[ -n "$p" ]] || return 1
    install -m 755 "$(readlink -f "$p")" "$V/smart/$(basename "$p")"
  done
  install -m 755 "$(readlink -f "$(find "$x/root" -name 'ld-linux-x86-64.so.2' | head -1)")" "$V/smart/ld.so"
  # Prove it runs before it goes on the USB.
  "$V/smart/ld.so" --library-path "$V/smart" "$V/smart/smartctl" --version >/dev/null 2>&1
}
if add_smart; then echo "   OK  The installer can read a drive's own health report (smartctl)."
else rm -rf "$V/smart"; echo "   Note: the installer will check drives without their own health report."; fi
echo "$ACCOUNT" > "$V/account"
commit=$(git -C "$HERE" rev-parse --short HEAD 2>/dev/null || cut -d" " -f1 "$HERE/../VERSION" 2>/dev/null || echo unknown)
echo "built $(date -u '+%Y-%m-%d %H:%MZ') from vela $commit, $name; ops browser $BROWSER, Metasploit $MSF, prefix ${PREFIX:-none}" > "$V/built"

# Role files and menu entries, one per line of roles.txt.
# memtest=4: Linux tests all memory with 4 patterns as it starts (some seconds
# with a black screen) and check-hardware.sh reads the result.
BOOT="auto=true priority=high locale=en_US.UTF-8 keymap=us memtest=4"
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
  Hardware problem           only if the check finds one. It says how to fix it
  Hostname                   filled in from the role you picked; change it
                             if needed (ep-02, px-ep-10)
  Second drive               blank drive: press Enter. Used drive: choose
                             the answer that erases it to reuse it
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
# The hostname is the role name: shown with this default, change it if needed.
# netcfg/hostname keeps that default even when the home router (DHCP or DNS)
# remembers another name for the USB network adapter from an earlier install.
d-i netcfg/hostname string ${PREFIX:+$PREFIX-}$host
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
# The Vela menu goes FIRST and is highlighted, on both menus: Enter opens
# the role list (which erases nothing by itself), never Debian's own
# installer. Neither menu starts anything on a timer.
awk -v f="$grub_menu" '!done && /^(menuentry|submenu)/ { while ((getline l < f) > 0) print l; print ""; done=1 } { print }' \
  "$WORK/grub.cfg" > "$WORK/grub.new" && mv "$WORK/grub.new" "$WORK/grub.cfg"
grep -q "^submenu --hotkey=v 'Vela" "$WORK/grub.cfg" || cat "$grub_menu" >> "$WORK/grub.cfg"
grep -q '^set timeout' "$WORK/grub.cfg" && sed -i 's/^set timeout=.*/set timeout=-1/' "$WORK/grub.cfg"
maps=(-map "$V" /vela -map "$WORK/grub.cfg" /boot/grub/grub.cfg)
if [[ -s "$WORK/menu.cfg" ]]; then
  if grep -q '^include gtk.cfg' "$WORK/menu.cfg"; then
    sed -i '0,/^include gtk.cfg/s//include vela.cfg\n&/' "$WORK/menu.cfg"
  else
    sed -i '0,/^include stdmenu.cfg/s//&\ninclude vela.cfg/' "$WORK/menu.cfg"
  fi
  grep -q '^include vela.cfg' "$WORK/menu.cfg" || echo "include vela.cfg" >> "$WORK/menu.cfg"
  # Debian's speech menu (spkgtk.cfg) sets a 30 s timeout that starts an
  # install: the last timeout line wins, and 0 means wait for a key.
  echo "timeout 0" >> "$WORK/menu.cfg"
  maps+=(-map "$WORK/menu.cfg" /isolinux/menu.cfg -map "$sys_menu" /isolinux/vela.cfg)
  # Graphical install marks itself "menu default"; take that off so the
  # first entry (Vela) is highlighted.
  for c in gtk.cfg txt.cfg; do
    xorriso -osirrox on -indev "$ISO" -extract "/isolinux/$c" "$WORK/$c" >/dev/null 2>&1 || continue
    chmod u+w "$WORK/$c"
    if grep -q 'menu default' "$WORK/$c"; then
      sed -i '/^[[:space:]]*menu default[[:space:]]*$/d' "$WORK/$c"
      maps+=(-map "$WORK/$c" "/isolinux/$c")
    fi
  done
fi

NEW="$OUT/vela-auto-$name"
rm -f "$NEW"
# The new image is about as big as Debian's: say so now, not halfway through.
need_mb=$(( $(stat -c %s "$ISO") / 1048576 + 200 )) free_mb=$(df -Pm "$OUT" | awk 'NR == 2 {print $4}')
[[ -z "$free_mb" || "$free_mb" -ge "$need_mb" ]] || die "not enough room in $(winpath "$OUT"): the image needs $((need_mb / 1024 + 1)) GB free and $((free_mb / 1024)) GB is. Free some space and run the same line again."
echo "   Writing $(basename "$NEW") (a few minutes) ..."
xorriso -indev "$ISO" -outdev "$NEW" "${maps[@]}" -boot_image any replay >"$WORK/xorriso.log" 2>&1 \
  || { tail -20 "$WORK/xorriso.log" >&2; die "xorriso could not write the image."; }
( cd "$OUT" && sha256sum "$(basename "$NEW")" > "$(basename "$NEW").sha256" )
say "Done"
echo "   Image:     $NEW"
echo "   Checksum:  $NEW.sha256"
echo "   Contents:  $(cat "$V/built")"
echo "   Next: write the image to the USB drive with Rufus in DD Image mode (guide step 3)."
