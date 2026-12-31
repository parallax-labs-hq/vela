#!/bin/bash
# vela-setup.sh: provision a Linux lab device for its role, once, so it works
# in every lab without reflashing. Guides: docs/setup/provision-*.md (one per role).
#
#   sudo bash vela-setup.sh --name ep-01
#
# The name decides the role and the fixed lab address (docs/range-builds.md
# section 2). A demo device adds the px prefix and 100 to its address.
#
#   Name                  Role                               Lab address
#   ep-01 ... ep-29       endpoint (osquery + Vela ANIMUS     .61 ... .89
#                         installed, not started); with
#                         --targets also a practice target
#                         (Juice Shop, DVWA), e.g. ep-10 .70
#   sen-N1 ... sen-N19    network sensor (Detego)             .21 ... .39
#   sen-H1, sen-H2        honeypot: fake file server (SSH,    .45, .46
#                         FTP, telnet, a web sign-in page)
#                         that reports every touch to Vela
#                         as an alert; admin ssh on port 2222
#   sen-RT1, sen-RT2      red-team workstation: attack tools  .48, .49
#                         behind the red-team guard (sends
#                         traffic to the lab network only)
#   ops-01 ... ops-09     ops workstation, the team seat:     .91 ... .99
#                         a desktop with WinBox, a browser,
#                         Wireshark and the network tools
#   srv-01 ... srv-09     lab services server: lab DNS        .11 ... .19
#                         (dnsmasq) for the lab network only,
#                         names from the address plan
#   vela-01               the Vela server                     .10
#                         --build arx (default): a dedicated
#                         server fed by separate sensors
#                         --build capitolium: the whole Vela
#                         stack on this one box (Capitolium range
#                         guide). Old name minerva still accepted
#   (arx                  old name, still accepted: same as
#                         --name vela-01 --build arx)
#   px-<any of these>     demo device                         100 + the above
#
# What it does (each step is safe to run again):
#   1. Names the device (hostname and /etc/hosts).
#   2. Checks the administrator account can use sudo.
#   3. Gives the wired lab port its fixed address: no gateway, no DNS, no
#      IPv6, and no automatic (DHCP) profile left on that port.
#   4. Network safety: IP forwarding off, Docker never turns it on, and a
#      USB Ethernet adapter on a sensor comes up with no address (capture port).
#   5. Updates the system and installs the tools every lab uses (online only).
#   6. Installs the role's Vela software (online from parallax-labs.org, or from an
#      offline bundle or the Parallax Vela Pi image).
#   7. Records the role in /etc/vela/lab-role and installs the commands
#      vela-setup and vela-check, so later runs need no download.
#
# Options:
#   --name NAME        the role name (required on the first run; later runs
#                      reuse the recorded one)
#   --address A        lab address; worked out from the name when left out
#   --lab-iface IF     the wired lab port; eth0 on a Pi, found automatically
#                      when a PC has exactly one wired port
#   --account USER     administrator account (default: the recorded one, or
#                      the user who ran sudo, or labadmin)
#   --asset NAME       optional asset name (the name on the device's sticker,
#                      such as Juno). Set as the pretty hostname; the
#                      hostname stays the role name
#   --bundle DIR       install from an offline bundle (make-offline-bundle.sh)
#   --build B          vela-01 only: arx (default) or capitolium (old name
#                      minerva still works); later runs
#                      reuse the recorded build
#   --data DIR         Arx build only: where Vela keeps its data (default /srv/vela
#                      when that is a mounted disk, otherwise /var/lib/vela)
#   --update           reinstall the newest Vela even if it is installed
#   --metasploit       sen-RT only: also install Metasploit Framework from
#                      Rapid7's official package repository (about 1 GB);
#                      later runs keep it
#   --targets          endpoint only: also run the practice targets in Docker,
#                      reachable on the lab port only: OWASP Juice Shop branded
#                      as a Kestrel Bay store (port 3000) and DVWA (port 80),
#                      and the speed test server (iperf3, port 5201).
#                      Later runs keep them and pull their newest images online
#   --store S          with --targets: which made-up store Juice Shop plays:
#                      gg (the G&G Shop, Glitch & Grind's merch store; AP
#                      Networking, the default), worstbuy (WorstBuy's web
#                      store; AP Cybersecurity) or leftcoast (Left Coast
#                      Boardshop). Later runs reuse the recorded one
#   --clamav           endpoint only: also install the ClamAV antimalware
#                      scanner with today's definitions (AP Networking Campaign
#                      3, AP Cybersecurity Campaign 8). It never runs by itself.
#                      Later runs keep it and update the definitions
#   --media            endpoint only: also install file sharing (Samba),
#                      switched off, and a folder of sample media (AP Networking
#                      Campaign 5, ep-02). Later runs keep both as they are
#   --lab-dns          vela-01 only: also answer lab DNS on this device (the
#                      same service as srv-01, for a small range without
#                      srv-01); later runs keep it. --no-lab-dns turns it off
#   --browser B        ops workstation, or with --desktop: brave (default, from
#                      Brave's official package repository), firefox (Firefox
#                      ESR from Debian) or none; later runs reuse the recorded one
#   --desktop          devices that install without a desktop (vela-01 Arx
#                      build, ep, sen-N, sen-H, srv): add a light Xfce desktop
#                      with a sign-in screen, a browser and a Parallax Labs
#                      background. The network settings stay as they are, and
#                      the device never sleeps. Later runs keep it.
#                      --no-desktop goes back to the text login (the packages
#                      stay installed, so --desktop is quick the next time)
#   --student NAME     add a limited account that can sign in at this device's
#                      own screen and look around: no sudo, no Docker, no ssh,
#                      cannot restart or turn off the device or change its
#                      network. Asks for its password. Give the option more
#                      than once for more accounts; later runs leave them as
#                      they are. Delete one with: sudo deluser --remove-home NAME
#   --no-upgrade       skip the system update in step 5
#   --firstboot        run unattended (no prompts); for automated builds such
#                      as the auto-install USB (scripts/make-auto-usb.sh)
# Never turns on LIVE mode and never starts ANIMUS: each lab does that, with
# its own sign-off.
set -euo pipefail

STORE="" NAME="" ASSET="" BUILD="" ADDRESS="" IFACE="" ACCOUNT="" BUNDLE="" DATA="" UPDATE=no UPGRADE=yes FIRSTBOOT=no MSF="" TARGETS="" BROWSER="" LABDNS="" DESKTOP="" CLAMAV="" MEDIA="" STUDENTS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name) NAME="${2:-}"; shift 2 ;;
    --build) BUILD="${2,,}"; shift 2 ;;
    --asset) ASSET="${2:-}"; shift 2 ;;
    --address) ADDRESS="${2:-}"; shift 2 ;;
    --lab-iface) IFACE="${2:-}"; shift 2 ;;
    --account) ACCOUNT="${2:-}"; shift 2 ;;
    --bundle) BUNDLE="${2:-}"; shift 2 ;;
    --data) DATA="${2%/}"; shift 2 ;;
    --update) UPDATE=yes; shift ;;
    --metasploit) MSF=yes; shift ;;
    --targets) TARGETS=yes; shift ;;
    --store) STORE="${2,,}"; shift 2 ;;
    --clamav) CLAMAV=yes; shift ;;
    --media) MEDIA=yes; shift ;;
    --browser) BROWSER="${2,,}"; shift 2 ;;
    --lab-dns) LABDNS=yes; shift ;;
    --no-lab-dns) LABDNS=no; shift ;;
    --desktop) DESKTOP=yes; shift ;;
    --no-desktop) DESKTOP=no; shift ;;
    --student) STUDENTS+=("${2:-}"); shift; shift || true ;;
    --no-upgrade) UPGRADE=no; shift ;;
    --firstboot) FIRSTBOOT=yes; shift ;;
    -h|--help) sed -n '2,/^set -/{/^set -/!p}' "$0"; exit 0 ;;
    *) echo "vela-setup: unknown option $1 (see --help)" >&2; exit 1 ;;
  esac
done

ROLEFILE=/etc/vela/lab-role
LAB_PREFIX=10.44.0
STEPS=7
step() { printf '\n== %s/%s %s\n' "$1" "$STEPS" "$2"; }
ok()   { printf '   OK    %s\n' "$*"; }
note() { printf '   NOTE  %s\n' "$*"; }
die()  { printf '\nvela-setup: %s\n' "$*" >&2; exit 1; }
recorded() { [[ -f "$ROLEFILE" ]] && grep -E "^$1=" "$ROLEFILE" | tail -1 | cut -d= -f2- || true; }

# ---------- Checks before changing anything ----------
[[ $EUID -eq 0 ]] || die "run with sudo (sudo bash vela-setup.sh --name ep-01)."
[[ -n "$NAME" ]] || NAME=$(recorded NAME)
[[ -n "$NAME" ]] || die "--name is required on the first run (for example --name ep-01)."
[[ -n "$IFACE" ]] || IFACE=$(recorded LAB_IFACE)
# Adding or removing a drive or card can rename the built-in port. A recorded
# name that is gone is dropped here, and the port is found again below.
if [[ -n "$IFACE" && "$IFACE" == "$(recorded LAB_IFACE)" && ! -e "/sys/class/net/$IFACE" ]]; then
  echo "The lab port is no longer called $IFACE (a drive or card was added or removed); looking for it again."
  IFACE=""
fi
[[ -n "$BUILD" ]] || BUILD=$(recorded BUILD)
# Administrator account: --account, else the recorded one, else the user who
# ran sudo, else labadmin.
[[ -n "$ACCOUNT" ]] || ACCOUNT=$(recorded ACCOUNT)
[[ -n "$ACCOUNT" || -z "${SUDO_USER:-}" || "${SUDO_USER:-}" == root ]] || ACCOUNT=$SUDO_USER
[[ -n "$ACCOUNT" ]] || ACCOUNT=labadmin
# Student accounts: never the administrator's, and never one with extra rights
# (this script does not take rights away from an account that has them).
STUDENT_GROUP=vela-student
for s in "${STUDENTS[@]}"; do
  [[ "$s" =~ ^[a-z][a-z0-9-]{0,30}$ ]] || die "--student needs a name of small letters, digits and dashes, such as student (got '$s')."
  [[ "$s" != "$ACCOUNT" ]] || die "$s is this device's administrator account. Pick another name for --student."
  if id "$s" >/dev/null 2>&1; then
    (( $(id -u "$s") >= 1000 )) || die "$s is a system account. Pick another name for --student."
    extra=$(id -nG "$s" | tr ' ' '\n' | grep -xE 'root|sudo|adm|docker|disk|shadow|lxd|incus-admin|libvirt' | xargs || true)
    [[ -z "$extra" ]] || die "the account $s already has extra rights (group $extra). Pick another name for --student."
  fi
done
# The all-in-one build was called minerva until 2026-12-22. The old name is
# still accepted, on the command line and in a role record.
[[ "$BUILD" == minerva ]] && BUILD=capitolium
[[ -n "$ASSET" ]] || ASSET=$(recorded ASSET)
[[ -n "$STORE" ]] || STORE=$(recorded STORE)
[[ -n "$STORE" ]] || STORE=gg
case "$STORE" in
  gg) STORE_NAME="the G&G Shop" ;;
  worstbuy) STORE_NAME="WorstBuy's web store" ;;
  leftcoast) STORE_NAME="Left Coast Boardshop" ;;
  *) die "--store is gg (the G&G Shop), worstbuy (WorstBuy's web store) or leftcoast (Left Coast Boardshop)." ;;
esac

# Role and address from the name (docs/range-builds.md section 2).
# A lab prefix in front of the role name (smith-ep-01): px- is Parallax Labs'
# demo prefix and adds 100 to the address; any other prefix (1-8 letters
# and digits) only changes the name, never the address.
PX=0 PREFIX="" base="$NAME"
if [[ "${NAME,,}" =~ ^([a-z][a-z0-9]{0,7})-(ep-[0-9]+|sen-[a-z]+[0-9]+|ops-[0-9]+|srv-[0-9]+|vela-01|arx)$ ]]; then
  PREFIX="${BASH_REMATCH[1]}"; base="${NAME#*-}"
  [[ "$PREFIX" == px ]] && PX=100
fi
ROLE="" LAST=0
shopt -s nocasematch
if [[ "$base" =~ ^ep-(0[1-9]|[12][0-9])$ ]]; then
  ROLE=endpoint; LAST=$((60 + 10#${BASH_REMATCH[1]})); base="ep-${BASH_REMATCH[1]}"
elif [[ "$base" =~ ^sen-N([1-9]|1[0-9])$ ]]; then
  ROLE=sensor; LAST=$((20 + BASH_REMATCH[1])); base="sen-N${BASH_REMATCH[1]}"
elif [[ "$base" =~ ^sen-H([12])$ ]]; then
  ROLE=honeypot; LAST=$((44 + BASH_REMATCH[1])); base="sen-H${BASH_REMATCH[1]}"
elif [[ "$base" =~ ^sen-RT([12])$ ]]; then
  ROLE=redteam; LAST=$((47 + BASH_REMATCH[1])); base="sen-RT${BASH_REMATCH[1]}"
elif [[ "$base" =~ ^ops-0([1-9])$ ]]; then
  ROLE=ops; LAST=$((90 + BASH_REMATCH[1])); base="ops-0${BASH_REMATCH[1]}"
elif [[ "$base" =~ ^srv-0([1-9])$ ]]; then
  ROLE=services; LAST=$((10 + BASH_REMATCH[1])); base="srv-0${BASH_REMATCH[1]}"
elif [[ "$base" =~ ^arx$ ]]; then
  # Old name for the Arx build's server (parallax, 2026-12-14: the server is
  # vela-01 in every build). Still accepted, provisioned as vela-01.
  echo "vela-setup: the name arx is now vela-01 (Arx build); using that." >&2
  base="vela-01"; BUILD=arx
fi
if [[ "$base" =~ ^vela-01$ ]]; then
  base="vela-01"; LAST=10
  [[ -n "$BUILD" ]] || BUILD=arx
  case "$BUILD" in capitolium) ROLE=capitolium ;; arx) ROLE=server ;; *) die "--build must be capitolium or arx (got '$BUILD')." ;; esac
fi
shopt -u nocasematch
[[ -n "$ROLE" ]] || die "'$NAME' is not a role name this script provisions: ep-01 ... ep-29, sen-N1 ... sen-N19, sen-H1, sen-H2, sen-RT1, sen-RT2, ops-01 ... ops-09, srv-01 ... srv-09, or vela-01, each optionally with a lab prefix (px-ep-01, smith-ep-01)."
[[ "$MSF" != yes || "$ROLE" == redteam ]] || die "--metasploit is for the red-team workstation (sen-RT1, sen-RT2) only."
[[ "$TARGETS" != yes || "$ROLE" == endpoint ]] || die "--targets is for an endpoint (ep-01 ... ep-29) only. Practice targets never go on the red-team workstation or a Vela device."
[[ "$CLAMAV$MEDIA" != *yes* || "$ROLE" == endpoint ]] || die "--clamav and --media are for an endpoint (ep-01 ... ep-29) only."
[[ "$LABDNS" != yes || "$ROLE" == server || "$ROLE" == capitolium ]] || die "--lab-dns is for vela-01 only (a small range without srv-01). srv-01 always runs lab DNS."
[[ -z "$DESKTOP" || "$ROLE" != @(ops|redteam|capitolium) ]] || die "$NAME already installs with a desktop; --desktop and --no-desktop are for devices without one."
# Options chosen on an earlier run stay on, as long as the device keeps its role.
if [[ "$(recorded ROLE)" == "$ROLE" ]]; then
  [[ -n "$MSF" ]] || MSF=$(recorded METASPLOIT)
  [[ -n "$TARGETS" ]] || TARGETS=$(recorded TARGETS)
  [[ -n "$DESKTOP" ]] || DESKTOP=$(recorded DESKTOP)
  [[ -n "$CLAMAV" ]] || CLAMAV=$(recorded CLAMAV)
  [[ -n "$MEDIA" ]] || MEDIA=$(recorded MEDIA)
  [[ -n "$BROWSER" || ( "$ROLE" != ops && "$DESKTOP" != yes ) ]] || BROWSER=$(recorded BROWSER)
  [[ -n "$LABDNS" ]] || LABDNS=$(recorded LAB_DNS)
fi
[[ "$ROLE" == services ]] && LABDNS=yes
if [[ "$ROLE" == ops || "$DESKTOP" == yes ]]; then
  [[ -n "$BROWSER" ]] || BROWSER=brave
  [[ "$BROWSER" =~ ^(brave|firefox|none)$ ]] || die "--browser must be brave, firefox or none (got '$BROWSER')."
else
  [[ -z "$BROWSER" ]] || die "--browser is for an ops workstation (ops-01 ... ops-09) or a device with --desktop only."
fi
NAME=$([[ -n "$PREFIX" ]] && echo "$PREFIX-$base" || echo "$base")
[[ -n "$ADDRESS" ]] || ADDRESS="$LAB_PREFIX.$((LAST + PX))"
[[ "$ADDRESS" =~ ^10\.44\.0\.([0-9]{1,3})$ ]] && (( BASH_REMATCH[1] >= 1 && BASH_REMATCH[1] <= 254 )) \
  || die "--address must be 10.44.0.1 ... 10.44.0.254 (got '$ADDRESS')."

# 64-bit Debian 13 (Raspberry Pi OS is based on it).
OS_PRETTY=$(. /etc/os-release; echo "${PRETTY_NAME:-unknown}")
OS_CODENAME=$(. /etc/os-release; echo "${VERSION_CODENAME:-}")
ARCH=$(dpkg --print-architecture)
[[ "$ARCH" == arm64 || "$ARCH" == amd64 ]] || die "needs a 64-bit system (found $ARCH). On a Pi, flash Raspberry Pi OS Lite (64-bit)."
[[ "$OS_CODENAME" == trixie ]] || note "Written for Debian 13 (trixie); this is $OS_PRETTY. Continuing."

# The wired lab port.
wired_ports() {
  local d n
  for d in /sys/class/net/*; do
    n=${d##*/}
    [[ -e "$d/device" && ! -e "$d/wireless" && ! -e "$d/phy80211" && "$(cat "$d/type")" == 1 ]] && echo "$n"
  done
}
if [[ -z "$IFACE" ]]; then
  if [[ -e /sys/class/net/eth0/device ]]; then IFACE=eth0
  else
    mapfile -t ports < <(wired_ports)
    # The port that carries the update network (the default route; usually a
    # USB Ethernet adapter, enx...) is never the lab port: with one other
    # wired port left, that one is the lab port.
    upd=$(ip route show default 2>/dev/null | sed -nE 's/.* dev ([^ ]+).*/\1/p' | head -1)
    builtin=(); for p in "${ports[@]}"; do [[ "$p" == "$upd" ]] || builtin+=("$p"); done
    onboard=(); for p in "${ports[@]}"; do [[ "$(readlink -f "/sys/class/net/$p")" == */usb* ]] || onboard+=("$p"); done
    if [[ ${#ports[@]} -eq 1 ]]; then IFACE=${ports[0]}
    elif [[ -n "$upd" && ${#builtin[@]} -eq 1 && ${#ports[@]} -eq 2 ]]; then IFACE=${builtin[0]}; echo "Lab port: $IFACE (the other wired port; $upd carries the update network)."
    elif [[ -z "$upd" && ${#onboard[@]} -eq 1 ]]; then IFACE=${onboard[0]}; echo "Lab port: $IFACE (the only built-in wired port; the rest are USB adapters)."
    elif [[ ${#ports[@]} -eq 0 ]]; then die "no wired Ethernet port found. Plug in the USB Ethernet adapter and run again."
    else die "more than one wired port: ${ports[*]}. Run again with --lab-iface and the one the lab cable uses (ip -br link lists them)."
    fi
  fi
fi
[[ -e "/sys/class/net/$IFACE" ]] || die "no network port named $IFACE (ip -br link lists them)."
[[ ! -e "/sys/class/net/$IFACE/wireless" ]] || die "$IFACE is Wi-Fi. The lab port must be wired."

# The red-team guard (installed in step 6) lets a sen-RT device send traffic
# to the lab network only. Setup pauses it to reach the update network and
# always switches it back on when it ends, even after an error.
GUARD_PAUSED=no TMP=""
cleanup() {
  [[ -n "$TMP" ]] && rm -rf "$TMP"
  if [[ "$GUARD_PAUSED" == yes ]]; then
    systemctl start vela-rt-guard >/dev/null 2>&1 && echo "   OK    Red-team guard back on" \
      || echo "   NOTE  Red-team guard did not restart: sudo systemctl start vela-rt-guard"
  fi
}
trap cleanup EXIT
# A guard someone switched off by hand comes back too.
if [[ "$ROLE" == redteam ]] && { systemctl is-active --quiet vela-rt-guard || systemctl is-enabled --quiet vela-rt-guard; } 2>/dev/null; then
  systemctl stop vela-rt-guard && GUARD_PAUSED=yes && echo "Red-team guard paused while setup runs."
fi

# The update port under NetworkManager (a desktop, or a Pi): the lab settings in
# step 3 turn off NetworkManager's automatic wired profiles, which would cut a
# USB Ethernet update network in the middle of the setup. The port gets a saved
# profile of its own, vela-update. A sensor's USB port is also its capture port,
# so there the profile never starts by itself.
save_update_port() {  # save_update_port PORT
  local id file auto=yes
  [[ -n "$1" && "$1" != "$IFACE" && -e "/sys/class/net/$1/device" && ! -e "/sys/class/net/$1/wireless" ]] || return 0
  systemctl is-active --quiet NetworkManager || return 0
  [[ "$(nmcli -t -g GENERAL.STATE device show "$1" 2>/dev/null)" != "10 "* ]] || return 0   # not NetworkManager's port
  id=$(nmcli -t -g GENERAL.CONNECTION device show "$1" 2>/dev/null || true)
  if [[ -n "$id" ]]; then
    file=$(nmcli -t -f NAME,DEVICE,FILENAME con show --active | sed -nE "s#^.*:$1:(.*)\$#\1#p" | head -1)
    # A saved profile for this port already. Debian's installer saves one too
    # ("Wired connection 1"), but for any port, so step 3 takes it away.
    [[ "$file" != /etc/* || "$(nmcli -t -g connection.interface-name con show "$id" 2>/dev/null)" != "$1" ]] || return 0
  fi
  [[ "$ROLE" == sensor ]] && auto=no
  nmcli con delete vela-update >/dev/null 2>&1 || true
  nmcli con add type ethernet ifname "$1" con-name vela-update connection.autoconnect "$auto" \
    ipv4.method auto ipv6.method disabled >/dev/null \
    && nmcli -w 45 con up vela-update >/dev/null 2>&1 \
    && echo "Update port: $1 saved as the vela-update profile." \
    || note "Could not start the update network on $1; check its cable"
}
# No way out yet, but one USB wired port has a cable in and no settings.
if [[ -z "$(ip route show default 2>/dev/null)" ]] && systemctl is-active --quiet NetworkManager; then
  spare=()
  for d in /sys/class/net/*; do
    [[ "$(readlink -f "$d")" == */usb* && ! -e "$d/wireless" && "${d##*/}" != "$IFACE" ]] || continue
    [[ "$(cat "$d/carrier" 2>/dev/null)" == 1 && -z "$(ip -4 -o addr show dev "${d##*/}")" ]] && spare+=("${d##*/}")
  done
  [[ ${#spare[@]} -eq 1 && "$ROLE" != sensor ]] && save_update_port "${spare[0]}"
fi

ONLINE=no
# Any answer counts as online, even a refusal: a busy site is not "no internet".
for u in https://deb.debian.org/ https://parallax-labs.org/; do
  code=$(curl -sS -m 8 -o /dev/null -w '%{http_code}' "$u" 2>/dev/null || true)
  [[ -n "$code" && "$code" != 000 ]] && { ONLINE=yes; break; }
done
# A fresh offline Debian install has no curl yet: that is not "no internet".
# Step 5 installs it.
if [[ "$ONLINE" == no ]] && ! command -v curl >/dev/null \
   && timeout 8 bash -c 'exec 3<>/dev/tcp/deb.debian.org/80' 2>/dev/null; then ONLINE=yes; fi
IMAGE_BUNDLE=/opt/vela-bundle
[[ -z "$BUNDLE" && -d "$IMAGE_BUNDLE/images" && ( "$ONLINE" == no || "$UPDATE" == no ) ]] && BUNDLE=$IMAGE_BUNDLE
[[ -z "$BUNDLE" || -d "$BUNDLE" ]] || die "no bundle folder at $BUNDLE."

# Step 3 gives the lab port its fixed address with no gateway, which would cut
# an internet connection that runs over that same port halfway through.
if [[ "$ONLINE" == yes && "$UPGRADE$UPDATE" != "nono" ]] && grep -qw "dev $IFACE" <<<"$(ip route show default 2>/dev/null)"; then
  die "the internet reaches this device through $IFACE, the port that becomes the lab port. Step 3 would cut it before the update and installs. Unplug that cable, join the update network (USB Wi-Fi adapter) and run this line again."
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
   .        *     Parallax Labs Cyber Range     .     *

ART
}
vela_banner
echo "Provisioning $NAME ($ROLE) with lab address $ADDRESS/24 on $IFACE."
[[ "$ONLINE" == yes ]] && echo "Internet: yes (update network)." || echo "Internet: no${BUNDLE:+ (installing from $BUNDLE)}."

# ---------- 1. Name ----------
step 1 "Device name"
if [[ "$(hostname)" == "$NAME" ]]; then ok "Already named $NAME"
else hostnamectl set-hostname "$NAME"; ok "Renamed to $NAME"; fi
if [[ -n "$ASSET" ]]; then hostnamectl set-hostname --pretty "$ASSET"; ok "Asset name $ASSET (pretty hostname; the hostname stays $NAME)"; fi
if grep -qE '^127\.0\.1\.1[[:space:]]' /etc/hosts; then
  sed -i -E "s/^127\.0\.1\.1[[:space:]].*/127.0.1.1\t$NAME/" /etc/hosts
else
  printf '127.0.1.1\t%s\n' "$NAME" >> /etc/hosts
fi
ok "/etc/hosts maps $NAME"
# cloud-init (Raspberry Pi OS 13 uses it for Imager's settings) would put the
# flashed name back into /etc/hosts at the next boot. Its job is done after
# the first boot, so it is switched off once it has finished.
if command -v cloud-init >/dev/null; then
  if grep -q "status: done" <<<"$(cloud-init status 2>/dev/null)"; then
    mkdir -p /etc/cloud && touch /etc/cloud/cloud-init.disabled
    ok "First-boot settings (cloud-init) finished; switched off so the name stays"
  else
    note "First-boot settings (cloud-init) still running; run vela-setup again after a restart"
  fi
fi

# ---------- 2. Account ----------
step 2 "Administrator account"
if id "$ACCOUNT" >/dev/null 2>&1; then ok "Account $ACCOUNT exists"
elif [[ "$FIRSTBOOT" == yes ]]; then die "no account $ACCOUNT. Set the username $ACCOUNT in Raspberry Pi Imager (or build the auto-install USB with --account $ACCOUNT) and install again."
else
  adduser --gecos "$ACCOUNT" "$ACCOUNT"
  ok "Created account $ACCOUNT"
fi
if grep -qx sudo <<<"$(id -nG "$ACCOUNT" | tr ' ' '\n')"; then ok "$ACCOUNT can use sudo"
else usermod -aG sudo "$ACCOUNT"; ok "Added $ACCOUNT to sudo"; fi
if systemctl cat ssh.service >/dev/null 2>&1; then
  systemctl enable --now ssh >/dev/null 2>&1 && ok "ssh on" || note "Could not start ssh"
else
  note "No ssh server installed; step 5 installs it when online"
fi

# Student accounts (--student): sign in on this device's own screen, look
# around, change nothing outside their own folder.
add_students() {
  local s p1 p2
  getent group "$STUDENT_GROUP" >/dev/null || groupadd --system "$STUDENT_GROUP"
  # At the screen only: the administrator's ssh is not touched.
  mkdir -p /etc/ssh/sshd_config.d /etc/polkit-1/rules.d
  printf '%s\n' "# Vela (vela-setup.sh --student): student accounts sign in at the device itself, not over ssh." \
    "DenyGroups $STUDENT_GROUP" > /etc/ssh/sshd_config.d/60-vela-student.conf
  if command -v sshd >/dev/null && systemctl is-active --quiet ssh; then
    if sshd -t 2>/dev/null; then systemctl reload ssh
    else rm -f /etc/ssh/sshd_config.d/60-vela-student.conf; note "The ssh settings did not pass their check; student accounts can still use ssh"; fi
  fi
  # Whoever sits at the screen may normally restart the device and change its network.
  cat > /etc/polkit-1/rules.d/10-vela-student.rules <<RULES
// Vela (vela-setup.sh --student): student accounts cannot turn off, restart
// or suspend this device, or change its network.
polkit.addRule(function (action, subject) {
  if (subject.isInGroup("$STUDENT_GROUP") &&
      (/^org\\.freedesktop\\.login1\\.(power-off|reboot|halt|suspend|hibernate|set-)/.test(action.id) ||
       action.id.indexOf("org.freedesktop.NetworkManager.") === 0))
    return polkit.Result.NO;
});
RULES
  chmod 644 /etc/polkit-1/rules.d/10-vela-student.rules
  for s in "${STUDENTS[@]}"; do
    if id "$s" >/dev/null 2>&1; then
      usermod -aG "$STUDENT_GROUP" "$s"; ok "Account $s kept, now a student account"
    else
      useradd --create-home --shell /bin/bash --groups "$STUDENT_GROUP" "$s"
      ok "Added student account $s"
    fi
    chmod 700 "$(getent passwd "$s" | cut -d: -f6)"
    [[ "$(passwd -S "$s" | awk '{print $2}')" == P ]] && continue   # has a password already
    if [[ ! -t 0 ]]; then note "$s has no password yet, so nobody can use it. Set one: sudo passwd $s"; continue; fi
    while :; do
      read -rsp "   Password for $s (8 or more characters; nothing shows while you type): " p1; echo
      (( ${#p1} >= 8 )) || { echo "   At least 8 characters. Try again."; continue; }
      read -rsp "   Type it again: " p2; echo
      [[ "$p1" == "$p2" ]] && break; echo "   The two did not match. Try again."
    done
    chpasswd <<<"$s:$p1"; ok "Password set for $s"
  done
  ok "Student accounts: no sudo, no ssh, cannot restart this device or change its network"
}
[[ ${#STUDENTS[@]} -eq 0 ]] || add_students

# ---------- 3. Lab address ----------
step 3 "Lab address on $IFACE"
ip link set "$IFACE" up 2>/dev/null || true   # an administratively disabled port stays dark otherwise
if systemctl is-active --quiet NetworkManager; then
  save_update_port "$(ip route show default 2>/dev/null | sed -nE 's/.* dev ([^ ]+).*/\1/p' | head -1)"
  # No automatic DHCP profiles ("Wired connection 1") on any wired port.
  mkdir -p /etc/NetworkManager/conf.d
  cat > /etc/NetworkManager/conf.d/90-vela-lab.conf <<'CONF'
# Vela lab (vela-setup.sh): no automatic DHCP profile on wired ports. The lab
# port uses the vela-lab profile; a sensor's capture adapter uses vela-mirror.
[main]
no-auto-default=*
CONF
  nmcli general reload conf >/dev/null 2>&1 || true
  [[ "$(nmcli -t -g GENERAL.STATE device show "$IFACE" 2>/dev/null)" == "10 "* ]] && nmcli device set "$IFACE" managed yes || true
  lab_settings=(connection.interface-name "$IFACE" connection.autoconnect yes connection.autoconnect-priority 10
    connection.autoconnect-retries 0 ipv4.method manual ipv4.addresses "$ADDRESS/24" ipv4.gateway ""
    ipv4.dns "" ipv4.ignore-auto-dns yes ipv4.never-default yes ipv6.method disabled)
  if nmcli -t -g connection.id con show vela-lab >/dev/null 2>&1; then
    nmcli con modify vela-lab "${lab_settings[@]}"
    ok "Updated the vela-lab profile"
  else
    nmcli con add type ethernet con-name vela-lab "${lab_settings[@]}" >/dev/null
    ok "Added the vela-lab profile"
  fi
  # Any other wired profile that could start on the lab port (DHCP, an old
  # static address) is removed (automatic ones) or stopped from starting.
  while IFS=: read -r uuid type _; do
    [[ "$type" == 802-3-ethernet ]] || continue
    id=$(nmcli -t -g connection.id con show "$uuid")
    [[ "$id" == vela-lab || "$id" == vela-mirror ]] && continue
    ifn=$(nmcli -t -g connection.interface-name con show "$uuid")
    [[ -z "$ifn" || "$ifn" == "$IFACE" ]] || continue
    file=$(nmcli -t -f UUID,FILENAME con show 2>/dev/null | sed -n "s/^$uuid://p" | head -1)
    if [[ "$file" == /run/* || -z "$file" ]]; then
      nmcli con delete "$uuid" >/dev/null 2>&1 && ok "Removed the automatic profile '$id' from $IFACE" && continue
    fi
    nmcli con modify "$uuid" connection.autoconnect no >/dev/null 2>&1 \
      && ok "Stopped the profile '$id' from starting on $IFACE" \
      || note "Could not change the profile '$id'; delete it with: sudo nmcli con delete '$id'"
  done < <(nmcli -t -f UUID,TYPE,DEVICE con show)
  if [[ "$(cat "/sys/class/net/$IFACE/carrier" 2>/dev/null)" == 1 ]]; then
    nmcli con up vela-lab >/dev/null && ok "Lab cable connected: vela-lab is up" || note "vela-lab did not come up yet; vela-check shows why"
  else
    note "No lab cable yet; vela-lab starts by itself when the cable goes in"
  fi
else
  # Debian without NetworkManager (a server install): ifupdown.
  mkdir -p /etc/network/interfaces.d
  grep -qE '^[[:space:]]*source(-directory)?[[:space:]]+/etc/network/interfaces\.d' /etc/network/interfaces 2>/dev/null \
    || printf '\nsource /etc/network/interfaces.d/*\n' >> /etc/network/interfaces
  if grep -qE "^[[:space:]]*(auto|allow-hotplug|iface)[[:space:]]+$IFACE([[:space:]]|$)" /etc/network/interfaces; then
    cp -n /etc/network/interfaces /etc/network/interfaces.before-vela
    # Comment out the installer's stanza for the lab port (its iface line and the indented lines after it).
    awk -v ifc="$IFACE" '
      /^[[:space:]]*(auto|allow-hotplug)[[:space:]]/ { n=split($0,w," "); hit=0; for(i=2;i<=n;i++) if(w[i]==ifc) hit=1; if(hit){print "#vela# " $0; next} }
      /^[[:space:]]*iface[[:space:]]/ { split($0,w," "); inblk=(w[2]==ifc) }
      /^[^[:space:]#]/ && !/^[[:space:]]*iface[[:space:]]/ { inblk=0 }
      inblk { print "#vela# " $0; next }
      { print }' /etc/network/interfaces.before-vela > /etc/network/interfaces
    ok "Turned off the installer's settings for $IFACE (copy in /etc/network/interfaces.before-vela)"
  fi
  cat > /etc/network/interfaces.d/vela-lab <<EOF
# Vela lab port (vela-setup.sh). No gateway and no DNS on purpose: the lab is closed.
allow-hotplug $IFACE
iface $IFACE inet static
    address $ADDRESS/24
    pre-up sysctl -q -w net.ipv6.conf.$IFACE.disable_ipv6=1 || true
EOF
  ok "Wrote /etc/network/interfaces.d/vela-lab"
  ip -4 addr flush dev "$IFACE" 2>/dev/null || true
  ifup --force "$IFACE" >/dev/null 2>&1 || ip addr replace "$ADDRESS/24" dev "$IFACE"
  ok "IPv4 $ADDRESS/24 on $IFACE"
fi
ok "IPv4 $ADDRESS, subnet mask 255.255.255.0, no gateway, no DNS, IPv6 off"

# ---------- 4. Network safety ----------
step 4 "Network safety"
cat > /etc/sysctl.d/90-vela-lab.conf <<'CONF'
# Vela lab (vela-setup.sh): this device never forwards traffic between networks.
net.ipv4.ip_forward = 0
net.ipv6.conf.all.forwarding = 0
CONF
if [[ "$ROLE" == server ]]; then
  # the Arx build's server publishes its dashboard port from a container, which needs Docker's
  # forwarding; Docker then drops all forwarded traffic except its own.
  sed -i 's/^net.ipv4.ip_forward = 0/# Arx build: Docker manages forwarding (FORWARD policy DROP)/' /etc/sysctl.d/90-vela-lab.conf
fi
sysctl -q --system >/dev/null 2>&1 || true
ok "IP forwarding off$([[ "$ROLE" == server ]] && echo ' (Arx build: left to Docker, which drops forwarded traffic)')"
if [[ "$ROLE" == sensor ]] && systemctl is-active --quiet NetworkManager; then
  mirror_settings=(match.interface-name "eth1 eth2 eth3 enx*" connection.autoconnect yes ipv4.method disabled ipv6.method disabled)
  if nmcli -t -g connection.id con show vela-mirror >/dev/null 2>&1; then
    nmcli con modify vela-mirror "${mirror_settings[@]}"
  else
    nmcli con add type ethernet con-name vela-mirror "${mirror_settings[@]}" >/dev/null
  fi
  ok "vela-mirror: a USB Ethernet adapter comes up with no address, ready to capture"
fi

# Lab DNS on a lab services server (srv-NN). dnsmasq answers on the lab
# port only, for lab names only: every role name in the address plan
# (docs/range-builds.md section 2, short and under the lab domain) and the
# lab's application names. It never forwards a question anywhere (the lab is
# closed) and never hands out addresses (rsw-01 is the DHCP server).
# The lab domain is the one this device was installed with (Debian installer
# "Domain name"), else home.arpa (RFC 8375, for private networks).
LAB_DOMAIN=$(dnsdomainname 2>/dev/null || true)
[[ -n "$LAB_DOMAIN" && "$LAB_DOMAIN" != localdomain && "$LAB_DOMAIN" =~ ^[A-Za-z0-9.-]+$ ]] || LAB_DOMAIN=home.arpa
LAB_NAMES=/etc/vela/lab-names
write_lab_dns() {
  mkdir -p /etc/dnsmasq.d /etc/vela
  {
    echo "# Generated by vela-setup.sh from the lab address plan; rewritten on every run."
    echo "# Add your own names to $LAB_NAMES instead."
    local n i line names plan
    plan=("1 rsw-01 rtr-01" "2 sw-01" "3 ap-01" "4 ap-02" "10 vela-01" "41 sen-S1" "42 sen-S2" "45 sen-H1" "46 sen-H2" "48 sen-RT1" "49 sen-RT2")
    for i in $(seq 1 9); do plan+=("$((10 + i)) srv-0$i" "$((50 + i)) adm-0$i" "$((90 + i)) ops-0$i"); done
    for i in $(seq 1 19); do plan+=("$((20 + i)) sen-N$i"); done
    for i in $(seq 1 29); do plan+=("$((60 + i)) $(printf 'ep-%02d' "$i")"); done
    for line in "${plan[@]}"; do
      read -r n names <<<"$line"
      echo "$LAB_PREFIX.$n $names"
      (( n < 100 )) && echo "$LAB_PREFIX.$((n + 100)) $(sed 's/[^ ]*/px-&/g' <<<"$names")"
      # This lab's own prefix (not px): same address as the plain name.
      [[ -n "$PREFIX" && "$PREFIX" != px ]] && echo "$LAB_PREFIX.$n $(sed "s/[^ ]*/$PREFIX-&/g" <<<"$names")"
    done
    echo "# Lab application names: the practice store on $( ((PX)) && echo px-ep-10 || echo ep-10)."
    echo "$LAB_PREFIX.$((70 + PX)) leftcoastboardshop.example store.lab.example store.worstbuy.example shop.glitchandgrind.example"
  } > /etc/vela/lab-hosts
  [[ -f "$LAB_NAMES" ]] || cat > "$LAB_NAMES" <<'NAMES'
# Your own lab names, one per line: address, then one or more names.
# srv-01 answers them on the lab network. vela-setup never changes this file.
# After a change:  sudo systemctl restart dnsmasq
# Example:
# 10.44.0.70 shop.lab.example
NAMES
  cat > /etc/dnsmasq.d/vela-lab.conf <<CONF
# Vela lab DNS (vela-setup.sh). The lab port only, lab names only.
interface=$IFACE
bind-dynamic
except-interface=lo
no-resolv
no-poll
no-hosts
addn-hosts=/etc/vela/lab-hosts
addn-hosts=$LAB_NAMES
domain=$LAB_DOMAIN
expand-hosts
local=/$LAB_DOMAIN/
local=/example/
domain-needed
bogus-priv
no-dhcp-interface=$IFACE
CONF
}
start_lab_dns() {
  write_lab_dns
  # Debian's dnsmasq would otherwise also become this device's own resolver.
  [[ -f /etc/default/dnsmasq ]] && { grep -q '^DNSMASQ_EXCEPT=' /etc/default/dnsmasq \
    && sed -i 's/^DNSMASQ_EXCEPT=.*/DNSMASQ_EXCEPT="lo"/' /etc/default/dnsmasq \
    || echo 'DNSMASQ_EXCEPT="lo"' >> /etc/default/dnsmasq; }
  if command -v dnsmasq >/dev/null; then
    dnsmasq --test >/dev/null 2>&1 || die "the lab DNS settings do not pass dnsmasq --test. Check $LAB_NAMES."
    systemctl enable dnsmasq >/dev/null 2>&1; systemctl restart dnsmasq \
      && ok "Lab DNS on: $IFACE only, $(grep -vc '^#' /etc/vela/lab-hosts) lab names (domain $LAB_DOMAIN), your names in $LAB_NAMES" \
      || note "dnsmasq did not start; vela-check shows why"
  else
    note "No internet: dnsmasq not installed yet. Run vela-setup again on the update network."
  fi
}
stop_lab_dns() {
  if [[ -f /etc/dnsmasq.d/vela-lab.conf ]]; then
    systemctl disable --now dnsmasq >/dev/null 2>&1 || true
    rm -f /etc/dnsmasq.d/vela-lab.conf
    ok "Lab DNS off (--no-lab-dns); your names stay in $LAB_NAMES"
  fi
}

# ---------- 5. System update and tools ----------
step 5 "System update and lab tools"
export DEBIAN_FRONTEND=noninteractive
TOOLS=(curl ca-certificates python3 openssh-server iputils-ping bind9-dnsutils netcat-openbsd ethtool nano tcpdump smartmontools gnupg)
# Lab tools: the speed test (iperf3) on endpoints and the ops workstation;
# the ops workstation also gets the network engineer's kit.
[[ "$ROLE" == endpoint || "$ROLE" == ops ]] && TOOLS+=(iperf3 iputils-tracepath)
[[ "$ROLE" == ops ]] && TOOLS+=(wireshark tshark mtr-tiny traceroute unzip openssh-client)
[[ "$ROLE" == endpoint ]] && TOOLS+=(iputils-arping smbclient)   # AP Networking Campaign 5: arping, and opening a share
[[ "$TARGETS" == yes ]] && TOOLS+=(docker.io nftables)
[[ "$ROLE" == sensor || "$ROLE" == capitolium ]] && TOOLS+=(nftables)   # the RED sandbox's fence
[[ "$LABDNS" == yes ]] && TOOLS+=(dnsmasq)
[[ "$ROLE" == honeypot ]] && TOOLS+=(python3-venv python3-pip)
[[ "$ROLE" == server || "$ROLE" == capitolium ]] && TOOLS+=(snmp)   # vela-wiring reads the switches with it
if [[ "$ONLINE" == yes ]]; then
  # An offline install (Debian DVD or USB, no network mirror) leaves apt with
  # no online archive, so updates and tools could not download. Add Debian's
  # own archive once; Raspberry Pi OS already lists it.
  if ! grep -rqsE 'deb\.debian\.org|security\.debian\.org' /etc/apt/sources.list /etc/apt/sources.list.d/ \
     && [[ "$OS_CODENAME" == trixie ]]; then
    printf '%s\n' "Types: deb" "URIs: http://deb.debian.org/debian" "Suites: trixie trixie-updates" \
      "Components: main non-free-firmware" "Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg" "" \
      "Types: deb" "URIs: http://security.debian.org/debian-security" "Suites: trixie-security" \
      "Components: main non-free-firmware" "Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg" \
      > /etc/apt/sources.list.d/debian.sources
    ok "Added Debian's online package archive (/etc/apt/sources.list.d/debian.sources)"
  fi
  [[ -f /etc/apt/sources.list ]] && sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list
  # Answers to the two package questions the lab tools ask: iperf3 does not
  # run as a server by itself (ep-10's speed test server is its own service),
  # and members of the wireshark group may capture without sudo.
  printf '%s\n' "iperf3 iperf3/start_daemon boolean false" \
    "wireshark-common wireshark-common/install-setuid boolean true" | debconf-set-selections
  # The lab DNS settings go in before dnsmasq is installed, so it never
  # answers on the update network, not even for a moment.
  [[ "$LABDNS" == yes ]] && write_lab_dns
  apt-get update -q >/dev/null
  if [[ "$UPGRADE" == yes ]]; then
    echo "   Updating Debian: a few minutes with nothing new on the screen ..."
    apt-get -y -q -o Dpkg::Options::=--force-confold full-upgrade >/dev/null
    ok "System up to date"
  fi
  apt-get -y -q install "${TOOLS[@]}" >/dev/null
  ok "Tools: ${TOOLS[*]}"
  # vela-hardware asks the drives itself once a day; Debian's background watcher
  # (smartd), which only reports by mail, stays off.
  systemctl disable --now smartmontools >/dev/null 2>&1 || true
  # Debian's own iperf3 service stays off: only the practice target's
  # vela-iperf3 service (--targets) answers speed tests.
  if systemctl is-enabled --quiet iperf3 2>/dev/null || systemctl is-active --quiet iperf3 2>/dev/null; then
    systemctl disable --now iperf3 >/dev/null 2>&1 && ok "Debian's iperf3 service off (vela-iperf3 is the speed test server)"
  fi
  systemctl enable --now ssh >/dev/null 2>&1 || true
else
  missing=(); for p in "${TOOLS[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p"); done
  if [[ ${#missing[@]} -eq 0 ]]; then ok "Tools already installed"
  else note "No internet: not installed yet: ${missing[*]}. Run vela-setup again on the update network."; fi
fi

# A Pi 5 keeps time with the official RTC battery (closed labs have no time
# server), but only charges it when asked. Harmless with no battery fitted.
if grep -qi "raspberry pi 5" /proc/device-tree/model 2>/dev/null && [[ -f /boot/firmware/config.txt ]]; then
  if grep -q '^dtparam=rtc_bbat_vchg=' /boot/firmware/config.txt; then ok "RTC battery charging already on"
  else printf '\n# Vela lab (vela-setup.sh): charge the RTC battery so the clock survives power-off.\ndtparam=rtc_bbat_vchg=3000000\n' >> /boot/firmware/config.txt
    ok "RTC battery charging on (takes effect after a restart)"; fi
fi

# ---------- 6. Role software ----------
step 6 "Vela for the $ROLE role"
SRC=""
TMP=$(mktemp -d)
# The public Vela download. It needs no account or key. (VELA_GET: for tests.)
VELA_GET=${VELA_GET:-https://parallax-labs.org/get}
fetch_vela() {
  curl -fsSL --retry 3 -o "$TMP/vela.tgz" "$VELA_GET/vela.tgz" \
    && tar -xzf "$TMP/vela.tgz" -C "$TMP" --strip-components=1 && SRC="$TMP"
}
get_vela() {  # sets SRC to a copy of the vela repo
  if [[ -n "$BUNDLE" && -d "$BUNDLE/vela/scripts" ]]; then SRC="$BUNDLE/vela"; return; fi
  [[ "$ONLINE" == yes ]] || die "no internet and no offline bundle. Join the update network (or give --bundle) and run again."
  fetch_vela || die "could not download Vela from parallax-labs.org. Check the update network and run the same line again."
}
set_env() {  # set_env FILE KEY VALUE
  if grep -qE "^$2=" "$1"; then sed -i "s|^$2=.*|$2=$3|" "$1"; else echo "$2=$3" >> "$1"; fi
}
docker_no_forward() {  # Docker never turns IP forwarding on (host networking only)
  mkdir -p /etc/docker
  python3 - <<'PY'
import json, os
p = "/etc/docker/daemon.json"
d = {}
if os.path.exists(p):
    try: d = json.load(open(p))
    except ValueError: d = {}
if d.get("ip-forward") is not False:
    d["ip-forward"] = False
    json.dump(d, open(p, "w"), indent=2)
PY
  if ! systemctl restart docker || ! docker info >/dev/null 2>&1; then
    python3 -c 'import json;p="/etc/docker/daemon.json";d=json.load(open(p));d.pop("ip-forward",None);json.dump(d,open(p,"w"),indent=2)'
    systemctl restart docker
    note "Docker would not start with forwarding off; put back as it was"
  fi
  sysctl -q -w net.ipv4.ip_forward=0 >/dev/null
  ok "Docker never turns forwarding on"
}
# The RED sandbox (ADR 0006) on the devices that watch it: the command, the
# firewall fence at every boot, and the images. Setup never starts the sandbox,
# and vela-sandbox keeps it locked until the isolation test passes on this
# device. A problem here never stops the setup: without the fence it cannot start.
install_sandbox() {
  local out img
  if [[ ! -f /opt/vela/scripts/vela-sandbox || ! -f /opt/vela/sandbox/fence/vela-fence.nft ]]; then
    note "RED sandbox: this copy of Vela is older than it. Run sudo vela-setup --update"; return
  fi
  install -m 755 /opt/vela/scripts/vela-sandbox /usr/local/sbin/vela-sandbox
  if out=$(vela-sandbox install 2>&1); then ok "RED sandbox: fence on, at every start"
  else note "RED sandbox: ${out##*$'\n'}"; return; fi
  img="$BUNDLE/images/vela-sandbox-$ARCH.tar"
  if [[ -n "$BUNDLE" && -f "$img" ]]; then docker load -q -i "$img" >/dev/null || note "RED sandbox: $img did not load"
  elif [[ "$ONLINE" == yes ]]; then
    echo "   Building the RED sandbox's images: a few minutes the first time ..."
    vela-sandbox build >"$TMP/sandbox.log" 2>&1 || { tail -3 "$TMP/sandbox.log"; note "RED sandbox: the images did not build (lines above). Run sudo vela-setup again later"; }
  fi
  if docker image inspect vela-target:0.2 vela-attacker:0.2 >/dev/null 2>&1; then
    ok "RED sandbox installed, off and locked until its isolation test passes here (sudo vela-sandbox isolation)"
  else note "RED sandbox: no images yet, so it cannot start. Run sudo vela-setup on the update network"; fi
}
# ClamAV (--clamav): the scanner and its definitions, no background service. A
# closed lab cannot fetch definitions, so each setup run online does.
install_clamav() {
  if [[ "$ONLINE" == yes ]]; then
    systemctl mask clamav-freshclam >/dev/null 2>&1   # its background downloads never start, not even during the install
    apt-get -y -q --no-install-recommends install clamav clamav-freshclam >/dev/null || { note "ClamAV did not install (lines above). Run sudo vela-setup again later"; return; }
    echo "   Downloading the ClamAV definitions (about 200 MB the first time) ..."
    freshclam --quiet >"$TMP/freshclam.log" 2>&1 && ok "ClamAV definitions up to date" \
      || { tail -2 "$TMP/freshclam.log"; note "The ClamAV definitions did not update (lines above). Run sudo vela-setup again later"; }
  fi
  if ! command -v clamscan >/dev/null; then note "No internet: ClamAV is not installed yet. Run vela-setup again on the update network."
  elif compgen -G '/var/lib/clamav/*.c[vl]d' >/dev/null; then ok "ClamAV ready: clamscan FILE (about 1 GB of memory and up to a minute on a Pi)"
  else note "ClamAV has no definitions yet, so it cannot scan. Run vela-setup again on the update network"; fi
}
# The media server practice (--media): Samba switched off, sample files in
# /srv/media. A class's own share and files are never touched here.
install_media() {
  if [[ "$ONLINE" == yes ]] && ! dpkg -s samba >/dev/null 2>&1; then
    # Masked while it installs, so sharing is never on, not even for a moment.
    systemctl mask smbd nmbd samba-ad-dc >/dev/null 2>&1
    apt-get -y -q --no-install-recommends install samba avahi-daemon >/dev/null || { systemctl unmask smbd nmbd samba-ad-dc >/dev/null 2>&1; note "Samba did not install (lines above). Run sudo vela-setup again later"; return; }
    systemctl unmask smbd >/dev/null 2>&1; systemctl disable --now smbd >/dev/null 2>&1 || true
  fi
  dpkg -s samba >/dev/null 2>&1 || { note "No internet: Samba is not installed yet. Run vela-setup again on the update network."; return; }
  if [[ ! -x /usr/local/sbin/vela-media || "$UPDATE" == yes ]]; then
    [[ -n "$SRC" ]] || get_vela
    install -m 755 "$SRC/scripts/vela-media" /usr/local/sbin/vela-media
  fi
  LAB_IFACE="$IFACE" vela-media install || { note "The sample media is not in place (line above)"; return; }
  systemctl is-active --quiet smbd && note "File sharing is ON. After the class: sudo vela-media reset" \
    || ok "File sharing (Samba) installed and off; sample media in /srv/media"
}
# Practice targets on an endpoint (--targets). Every container uses the host
# network, so nothing is forwarded, and the target guard (nftables) lets the
# target ports answer on the lab port only, never on the update network.
TARGET_DIR=/etc/vela/targets
INSTANCES=/usr/local/sbin/vela-instances   # runs the stores; its JS_IMAGE line is the one place that names the Juice Shop version
DVWA_IMAGE=ghcr.io/digininja/dvwa:latest
DB_IMAGE=docker.io/library/mariadb:10
install_targets() {
  command -v docker >/dev/null || die "Docker is not installed, so the practice targets cannot run. Run vela-setup again on the update network."
  command -v nft >/dev/null || die "nftables is not installed, so the target guard cannot start. Run vela-setup again on the update network."
  docker_no_forward
  mountpoint -q /var/lib/docker && ok "Target data on its own drive (/var/lib/docker)" \
    || note "/var/lib/docker is on the system drive (fine with one drive; see the guide's second-drive step)"
  # The store branding files (the G&G Shop, WorstBuy and Left Coast, made-up Kestrel Bay
  # stores) come with the Vela repository.
  if [[ ! -f "$TARGET_DIR/juice-shop-$STORE.yml" || ! -f "$TARGET_DIR/look/start.js" || ! -x "$INSTANCES" || "$UPDATE" == yes || "$ONLINE" == yes ]]; then
    [[ -n "$SRC" ]] || get_vela
    install -m 755 "$SRC/scripts/vela-instances" "$INSTANCES"
    install -d -m 755 "$TARGET_DIR"
    install -m 644 "$SRC"/deploy/targets/juice-shop-{gg,worstbuy,leftcoast}.yml "$TARGET_DIR/"
    # (gg-logo.svg, worstbuy-logo.svg and parallax-favicon.png stay in the repository only because
    # a vela-setup from before 2026-12-27 stops without them.)
    # The pictures and page look. Copied beside the old one first, so a broken copy never leaves a store without it.
    rm -rf "$TARGET_DIR/look.new"
    cp -r "$SRC/deploy/targets/look" "$TARGET_DIR/look.new"
    chmod -R u=rwX,go=rX "$TARGET_DIR/look.new"
    rm -rf "$TARGET_DIR/look"
    mv "$TARGET_DIR/look.new" "$TARGET_DIR/look"
    ok "Store branding in $TARGET_DIR"
  fi
  JS_IMAGE=$(sed -n 's/^JS_IMAGE = "\(.*\)"$/\1/p' "$INSTANCES")
  [[ -n "$JS_IMAGE" ]] || die "$INSTANCES names no Juice Shop version. Run vela-setup again on the update network."
  if [[ "$ONLINE" == yes ]]; then
    for img in "$JS_IMAGE" "$DVWA_IMAGE" "$DB_IMAGE"; do
      if docker pull -q "$img" >/dev/null || { sleep 10; docker pull -q "$img" >/dev/null; }; then ok "Image ready: $img"
      elif docker image inspect "$img" >/dev/null 2>&1; then note "Could not download $img; keeping the copy already here"
      else die "could not download $img. Check the update network and run the same line again."; fi
    done
  fi
  for img in "$JS_IMAGE" "$DVWA_IMAGE" "$DB_IMAGE"; do
    docker image inspect "$img" >/dev/null 2>&1 || die "no copy of $img yet. Run vela-setup again on the update network."
  done
  # The target guard: ports 80 (DVWA), 2200 to 2260 (the terminal game), 3000
  # (Juice Shop), 3001 to 3012 (a Juice Shop per team, whether or not they run
  # yet), 3306 (DVWA's
  # database) and 5201 (the speed test server) answer only on the lab port.
  # Written before the targets start.
  cat > /etc/vela/target-guard.nft <<GUARD
# Vela target guard (vela-setup.sh). The practice targets on this device
# answer only on the lab port $IFACE: never on the update network or any
# other port. Everything else is left as it is. The Game Day kit (Campaign 9)
# adds the match server (udp 7777) and the scoreboard (tcp 8088); the stream
# ingest reuses the speed-test port (5201).
table inet vela_target_guard
delete table inet vela_target_guard
table inet vela_target_guard {
  chain input {
    type filter hook input priority 0; policy accept;
    iif "lo" accept
    iifname != "$IFACE" tcp dport { 80, 2200-2260, 3000-3012, 3306, 5201, 8088 } drop
    iifname != "$IFACE" udp dport { 5201, 7777 } drop
  }
}
GUARD
  cat > /etc/systemd/system/vela-target-guard.service <<'UNIT'
[Unit]
Description=Vela target guard: practice targets answer on the lab port only
DefaultDependencies=no
Before=network-pre.target docker.service
Wants=network-pre.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/sbin/nft -f /etc/vela/target-guard.nft
ExecStop=/usr/sbin/nft delete table inet vela_target_guard

[Install]
WantedBy=multi-user.target
UNIT
  systemctl daemon-reload
  systemctl enable vela-target-guard >/dev/null 2>&1
  systemctl restart vela-target-guard
  ok "Target guard on: ports 80, 2200 to 2260, 3000 to 3012, 3306, 5201, 7777 and 8088 answer on $IFACE only"
  # (Re)create the containers, so a new image or new branding takes effect.
  # DVWA keeps its database in a volume. vela-instances makes the stores (the
  # class store and any team stores) and keeps their progress.
  docker rm -f vela-dvwa vela-dvwa-db >/dev/null 2>&1 || true
  docker run -d --name vela-dvwa-db --restart unless-stopped --network host \
    -e MARIADB_ROOT_PASSWORD=dvwa -e MARIADB_DATABASE=dvwa -e MARIADB_USER=dvwa -e 'MARIADB_PASSWORD=p@ssw0rd' \
    -v vela-dvwa-db:/var/lib/mysql "$DB_IMAGE" --bind-address=127.0.0.1 >/dev/null
  docker run -d --name vela-dvwa --restart unless-stopped --network host \
    -e DB_SERVER=127.0.0.1 -e DEFAULT_SECURITY_LEVEL=low "$DVWA_IMAGE" >/dev/null
  systemctl stop vela-instances 2>/dev/null || true
  local made
  made=$("$INSTANCES" setup "$STORE" 2>&1) || note "Stores: ${made#STOP  }"
  cat > /etc/systemd/system/vela-instances.service <<'UNIT'
[Unit]
Description=Vela practice targets: keeps each store's progress and tells Vela which are up
After=docker.service vela-target-guard.service
Wants=docker.service

[Service]
ExecStart=/usr/local/sbin/vela-instances serve
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
UNIT
  systemctl daemon-reload
  systemctl enable --now vela-instances >/dev/null 2>&1 || note "Could not start the vela-instances service (systemctl status vela-instances)"
  install_game
  ok "Targets started: $STORE_NAME (Juice Shop) on http://$ADDRESS:3000, DVWA on http://$ADDRESS/"
  # The speed test server for the lab tools: iperf3 on TCP and UDP 5201, as a
  # service with no rights of its own, restarted if it ever stops.
  command -v iperf3 >/dev/null || die "iperf3 is not installed, so the speed test server cannot start. Run vela-setup again on the update network."
  cat > /etc/systemd/system/vela-iperf3.service <<'UNIT'
[Unit]
Description=Vela speed test server (iperf3, port 5201) for the lab tools
After=network.target vela-target-guard.service
Requires=vela-target-guard.service

[Service]
ExecStart=/usr/bin/iperf3 --server --port 5201
DynamicUser=yes
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
UNIT
  systemctl daemon-reload
  systemctl enable vela-iperf3 >/dev/null 2>&1
  systemctl restart vela-iperf3
  ok "Speed test server (iperf3) on port 5201, lab port only: iperf3 -c $ADDRESS from any lab device"
  local i
  for i in $(seq 1 30); do curl -fsS -m 3 -o /dev/null http://127.0.0.1:3000/ 2>/dev/null && break; sleep 3; done
  grep -qE 'G&(amp;)?G Shop|WorstBuy|Left Coast' <<<"$(curl -fsS -m 3 http://127.0.0.1:3000/ 2>/dev/null)" \
    && ok "$STORE_NAME answers" || note "Juice Shop is still starting; sudo vela-check in a minute shows it"
}
# The terminal game (vela-trials): the command, the Linux image each sealed seat
# runs, and two services. The game itself is a pack from the instructor site,
# because it holds the answers. A problem here never stops the other targets.
TRIALS=/usr/local/sbin/vela-trials
install_game() {
  if [[ ! -x "$TRIALS" || "$UPDATE" == yes || "$ONLINE" == yes ]]; then
    [[ -n "$SRC" ]] || get_vela
    install -m 755 "$SRC/scripts/vela-trials" "$TRIALS"
  fi
  local image
  image=$(sed -n 's/^IMAGE = "\(.*\)"$/\1/p' "$TRIALS")
  if [[ "$ONLINE" == yes ]]; then
    echo "   Building the terminal game: a few minutes with nothing new on the screen ..."
    if docker build -q --pull --network host -t "$image" "$SRC/deploy/trials" >/dev/null; then ok "Image ready: $image (the terminal game)"
    elif docker image inspect "$image" >/dev/null 2>&1; then note "Could not rebuild $image; keeping the copy already here"
    else note "Could not build $image, so the terminal game can't run yet. Run vela-setup again on the update network"; fi
  fi
  cat > /etc/systemd/system/vela-trials.service <<'UNIT'
[Unit]
Description=Vela terminal game: passes sign-ins to the sealed seats and keeps progress
After=docker.service vela-target-guard.service
Wants=docker.service
Requires=vela-target-guard.service

[Service]
ExecStart=/usr/local/sbin/vela-trials serve
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
UNIT
  cat > /etc/systemd/system/vela-trials-web.service <<'UNIT'
[Unit]
Description=Vela terminal game: its web page, port 2200
After=vela-target-guard.service
Requires=vela-target-guard.service

[Service]
ExecStart=/usr/local/sbin/vela-trials web
DynamicUser=yes
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
UNIT
  systemctl daemon-reload
  systemctl enable vela-trials vela-trials-web >/dev/null 2>&1
  systemctl restart vela-trials vela-trials-web || note "Could not start the terminal game (systemctl status vela-trials)"
  [[ -f /var/lib/vela-trials/pack/trial.json ]] && ok "Terminal game: installed, web page http://$ADDRESS:2200/" \
    || ok "Terminal game: ready for its pack (docs/range-tools.md, vela-trials)"
}
# The ops workstation's desktop applications. WinBox comes from MikroTik's
# own download page (a zip with one program); the browser from Brave's
# official package repository or Debian.
WINBOX_PAGE=https://mikrotik.com/download/winbox
WINBOX_FALLBACK=https://download.mikrotik.com/routeros/winbox/4.5/WinBox_Linux.zip
install_winbox() {
  if [[ "$ARCH" != amd64 ]]; then
    note "WinBox for Linux runs on 64-bit Intel or AMD only (this is $ARCH): use WinBox on adm-01 or ssh to the routers"
    return
  fi
  if [[ -x /opt/winbox/WinBox && "$UPDATE" == no && "$ONLINE" == no ]]; then ok "WinBox already installed"; return; fi
  if [[ "$ONLINE" == no ]]; then note "No internet: WinBox not installed yet. Run vela-setup again on the update network."; return; fi
  local url
  url=$(curl -fsSL -m 20 "$WINBOX_PAGE" 2>/dev/null | grep -oE 'https://download\.mikrotik\.com/routeros/winbox/[0-9][0-9.]*/WinBox_Linux\.zip' | head -1 || true)
  [[ -n "$url" ]] || url=$WINBOX_FALLBACK
  curl -fsSL -o "$TMP/winbox.zip" "$url" || { note "Could not download WinBox from $url; run vela-setup again later"; return; }
  rm -rf "$TMP/winbox" && mkdir -p "$TMP/winbox"
  unzip -q -o "$TMP/winbox.zip" -d "$TMP/winbox"
  # The zip holds the program (WinBox) and an assets folder; keep them together.
  local exe
  exe=$(find "$TMP/winbox" -maxdepth 2 -type f -iname winbox | head -1)
  [[ -n "$exe" ]] || { note "The WinBox download had no WinBox program in it; run vela-setup again later"; return; }
  rm -rf /opt/winbox && mkdir -p /opt/winbox
  cp -a "$(dirname "$exe")/." /opt/winbox/
  [[ "$(basename "$exe")" == WinBox ]] || mv "/opt/winbox/$(basename "$exe")" /opt/winbox/WinBox
  chmod 755 /opt/winbox/WinBox
  ln -sf /opt/winbox/WinBox /usr/local/bin/winbox
  # Libraries WinBox's window needs that a minimal desktop can lack; each is
  # tried on its own so one missing name never stops the rest.
  local lib
  for lib in libxkbcommon-x11-0 libxcb-cursor0 libxcb-icccm4 libxcb-image0 libxcb-keysyms1 libxcb-render-util0 libxcb-xinerama0 libxcb-xkb1 libgl1 libfontconfig1; do
    dpkg -s "$lib" >/dev/null 2>&1 || apt-get -y -q install "$lib" >/dev/null 2>&1 || true
  done
  local icon
  icon=$(find /opt/winbox -type f -iname '*.png' -ipath '*winbox*' -printf '%s %p\n' 2>/dev/null | sort -rn | head -1 | cut -d' ' -f2-)
  [[ -n "$icon" ]] || icon=$(find /opt/winbox -type f -iname '*.png' -printf '%s %p\n' 2>/dev/null | sort -rn | head -1 | cut -d' ' -f2-)
  cat > /usr/share/applications/winbox.desktop <<DESKTOP
[Desktop Entry]
Type=Application
Name=WinBox
Comment=Configure MikroTik routers and switches
Exec=/opt/winbox/WinBox
Icon=${icon:-network-workgroup}
Terminal=false
Categories=Network;System;
DESKTOP
  local missing
  missing=$(ldd /opt/winbox/WinBox 2>/dev/null | awk '/not found/ {print $1}' | xargs)
  [[ -z "$missing" ]] && ok "WinBox $(sed -nE 's|.*/winbox/([0-9.]+)/.*|\1|p' <<<"$url") in /opt/winbox, in the Applications menu under Internet (or run: winbox)" \
    || note "WinBox installed, but these libraries are missing: $missing (sudo apt install the package that has each)"
}
install_browser() {
  case "$BROWSER" in
    none) ok "No browser installed (--browser none)" ;;
    firefox)
      if [[ "$ONLINE" == yes ]]; then apt-get -y -q install firefox-esr >/dev/null && ok "Browser: Firefox ESR (Debian)"
      else command -v firefox-esr >/dev/null && ok "Browser: Firefox ESR already installed" || note "No internet: Firefox not installed yet"; fi ;;
    brave)
      if [[ "$ARCH" != amd64 && "$ARCH" != arm64 ]]; then note "Brave has no $ARCH build: run again with --browser firefox"; return; fi
      if [[ "$ONLINE" == yes ]]; then
        # A download that fails here never stops the setup: the rest of the
        # device still gets built, and vela-check says what is missing.
        if curl -fsSL --retry 2 -o /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg \
           && curl -fsSL --retry 2 -o /etc/apt/sources.list.d/brave-browser-release.sources https://brave-browser-apt-release.s3.brave.com/brave-browser.sources \
           && apt-get update -q >/dev/null && apt-get -y -q install brave-browser >/dev/null; then
          ok "Browser: Brave, from Brave's official package repository (updates with the system)"
        else
          command -v brave-browser >/dev/null || rm -f /etc/apt/sources.list.d/brave-browser-release.sources
          note "Brave did not install (lines above). Run sudo vela-setup again later, or sudo vela-setup --browser firefox"
        fi
      else
        command -v brave-browser >/dev/null && ok "Browser: Brave already installed" || note "No internet: Brave not installed yet. Run vela-setup again on the update network."
      fi ;;
  esac
}
# The honeypot (sen-H1, sen-H2): OpenCanary runs fake services on the lab
# address only, and vela-honeypot sends every touch to the Vela server as an
# alert. Nothing here has a real job, so any touch is suspicious. Admin ssh
# moves to port 2222 so the fake SSH can take port 22.
HP_DIR=/opt/vela-honeypot
HP_OPENCANARY=opencanary==0.9.10
install_honeypot() {
  local venv="$HP_DIR/venv" server
  server="$LAB_PREFIX.$((10 + PX))"
  id vela-honeypot >/dev/null 2>&1 || useradd --system --home-dir "$HP_DIR" --shell /usr/sbin/nologin vela-honeypot
  mkdir -p "$HP_DIR" /etc/opencanaryd /var/log/vela-honeypot
  chown vela-honeypot:vela-honeypot /var/log/vela-honeypot
  # Admin ssh on port 2222 (the honeypot's fake SSH answers on 22).
  mkdir -p /etc/ssh/sshd_config.d
  printf '%s\n' "# Vela honeypot (vela-setup.sh): admin ssh moves here; the fake SSH honeypot answers on port 22." "Port 2222" \
    > /etc/ssh/sshd_config.d/90-vela-honeypot.conf
  systemctl restart ssh >/dev/null 2>&1 && ok "Admin ssh now on port 2222 (ssh -p 2222 $ACCOUNT@$ADDRESS)" || note "ssh did not restart; admin ssh is set to port 2222"
  # OpenCanary in its own Python environment, from PyPI (online).
  if [[ -x "$venv/bin/twistd" && "$UPDATE" == no ]]; then ok "OpenCanary already installed"
  elif [[ "$ONLINE" == yes ]]; then
    python3 -m venv "$venv"
    "$venv/bin/pip" install -q --upgrade pip >/dev/null 2>&1 || true
    if ! "$venv/bin/pip" install -q "$HP_OPENCANARY" >"$TMP/pip.log" 2>&1; then
      # No ready-made package for this computer: build it (adds about 250 MB of build tools).
      apt-get -y -q install build-essential python3-dev libffi-dev libssl-dev >/dev/null
      "$venv/bin/pip" install -q "$HP_OPENCANARY" >"$TMP/pip.log" 2>&1 || { tail -5 "$TMP/pip.log"; die "OpenCanary did not install (lines above)."; }
    fi
    ok "OpenCanary installed ($HP_OPENCANARY, $venv)"
  else
    [[ -x "$venv/bin/twistd" ]] || die "no internet and OpenCanary is not installed yet. Join the update network and run again."
  fi
  get_vela
  install -m 755 "$SRC/detego/honeypot/vela_honeypot.py" "$HP_DIR/vela_honeypot.py"
  python3 - "$NAME" "$ADDRESS" > /etc/opencanaryd/opencanary.conf <<'PY'
import json, sys
name, addr = sys.argv[1], sys.argv[2]
c = {
  "device.node_id": name, "device.listen_addr": addr,
  "ip.ignorelist": [], "logtype.ignorelist": [],
  "ftp.enabled": True, "ftp.port": 21, "ftp.banner": "FTP server ready",
  "ssh.enabled": True, "ssh.port": 22, "ssh.version": "SSH-2.0-OpenSSH_10.0p2 Debian-7",
  "telnet.enabled": True, "telnet.port": 23, "telnet.banner": "", "telnet.log_tcp_connection": True,
  "telnet.max_connections": 64, "telnet.timeout": 120,
  "http.enabled": True, "http.port": 80, "http.skin": "nasLogin", "http.banner": "Apache/2.4.65 (Debian)",
  "http.log_unimplemented_method_requests": True, "http.log_redirect_request": False,
  "logger": {"class": "PyLogger", "kwargs": {
    "formatters": {"plain": {"format": "%(message)s"}},
    "handlers": {"file": {"class": "logging.FileHandler", "filename": "/var/log/vela-honeypot/opencanary.json", "formatter": "plain"}}}},
}
for k in ("https", "httpproxy", "llmnr", "portscan", "smb", "mysql", "mssql", "redis", "rdp", "sip", "snmp", "ntp", "tftp", "tcpbanner", "vnc", "git", "mongodb"):
    c[k + ".enabled"] = False
print(json.dumps(c, indent=2))
PY
  chmod 644 /etc/opencanaryd/opencanary.conf
  mkdir -p /etc/vela
  printf '%s\n' "# vela-honeypot settings (vela-setup.sh; rewritten on every run)." "VELA_SENSOR=$NAME" \
    "VELA_STORE_URL=http://$server:8040/api/ingest" "VELA_HONEYPOT_LOG=/var/log/vela-honeypot/opencanary.json" > /etc/vela/honeypot.env
  cat > /etc/systemd/system/vela-opencanary.service <<UNIT
[Unit]
Description=Vela honeypot: OpenCanary fake services on the lab address $ADDRESS
After=network-online.target
Wants=network-online.target
[Service]
User=vela-honeypot
Group=vela-honeypot
WorkingDirectory=$HP_DIR
AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE
NoNewPrivileges=yes
ExecStart=$venv/bin/twistd --nodaemon --pidfile= --python=$venv/bin/opencanary.tac
Restart=always
RestartSec=5
[Install]
WantedBy=multi-user.target
UNIT
  cat > /etc/systemd/system/vela-honeypot.service <<UNIT
[Unit]
Description=Vela honeypot reporter: every touch on $NAME goes to Vela as an alert
After=vela-opencanary.service
[Service]
User=vela-honeypot
Group=vela-honeypot
EnvironmentFile=/etc/vela/honeypot.env
ExecStart=/usr/bin/python3 $HP_DIR/vela_honeypot.py
Restart=always
RestartSec=5
[Install]
WantedBy=multi-user.target
UNIT
  cat > /etc/logrotate.d/vela-honeypot <<'ROT'
/var/log/vela-honeypot/opencanary.json {
    daily
    rotate 7
    maxsize 50M
    missingok
    notifempty
    compress
    delaycompress
    copytruncate
}
ROT
  systemctl daemon-reload
  systemctl enable vela-opencanary vela-honeypot >/dev/null 2>&1
  systemctl restart vela-opencanary vela-honeypot \
    && ok "Honeypot on: fake SSH 22, FTP 21, telnet 23 and a web sign-in page on 80, on $ADDRESS only" \
    || note "The honeypot did not start yet (it needs the lab address up); vela-check shows why"
  ok "Every touch goes to the Vela server at $server as an alert (/etc/vela/honeypot.env)"
}
# The optional desktop (--desktop) on a device that installs without one. The
# packages are named one by one, without Debian's recommended extras: its own
# Xfce set brings NetworkManager, which would take over the update port, and a
# power manager that can put the device to sleep.
DESKTOP_PKGS=(xserver-xorg xfce4 xfce4-terminal lightdm lightdm-gtk-greeter mousepad ristretto thunar-volman
  gvfs mate-polkit kbd dbus-user-session at-spi2-core tango-icon-theme fonts-dejavu xdg-user-dirs)
DESKTOP_BG=/usr/share/backgrounds/vela/vela-desktop-background.jpg
DESKTOP_START=no DESKTOP_STOP=no
install_desktop() {
  local bg="" d
  if [[ "$ONLINE" == yes ]]; then
    echo "   Installing the Xfce desktop: a few minutes ..."
    apt-get -y -q --no-install-recommends install "${DESKTOP_PKGS[@]}" >"$TMP/desktop.log" 2>&1 \
      || { tail -5 "$TMP/desktop.log"; note "The desktop did not install (lines above). Run sudo vela-setup --desktop again"; return; }
    ok "Xfce desktop installed"
  elif ! dpkg -s xfce4-session lightdm >/dev/null 2>&1; then
    note "No internet: the desktop is not installed yet. Run vela-setup again on the update network."; return
  fi
  # A server stays awake, whatever a menu or a key on the desktop asks for.
  systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target >/dev/null 2>&1
  mkdir -p /etc/lightdm/lightdm.conf.d /etc/lightdm/lightdm-gtk-greeter.conf.d "${DESKTOP_BG%/*}"
  printf '%s\n' "# Vela (vela-setup.sh --desktop): the screen never turns itself off, so a" \
    "# projector or HDMI switch keeps its picture." "[Seat:*]" "xserver-command=X -s 0 -dpms" \
    > /etc/lightdm/lightdm.conf.d/90-vela-desktop.conf
  ok "Never sleeps; the screen stays on"
  # The background, from the copy of Vela at hand or the download.
  for d in "$(dirname "$(readlink -f "$0")")" "${SRC:+$SRC/scripts}" /opt/vela/scripts; do
    [[ -n "$d" && -f "$d/desktop/${DESKTOP_BG##*/}" ]] && { bg="$d/desktop/${DESKTOP_BG##*/}"; break; }
  done
  if [[ -z "$bg" && "$ONLINE" == yes ]]; then
    curl -fsSL -o "$TMP/bg.jpg" "$VELA_GET/${DESKTOP_BG##*/}" 2>/dev/null && bg="$TMP/bg.jpg"
  fi
  [[ -z "$bg" ]] || install -m 644 "$bg" "$DESKTOP_BG"
  if [[ -f "$DESKTOP_BG" ]]; then
    # Xfce starts every account and every newly plugged-in screen with this one
    # built-in picture, so ours stands in for it (the diversion keeps updates
    # from putting it back). A picture an account picks for itself is kept.
    d=/usr/share/backgrounds/xfce/xfce-x.svg
    dpkg-divert --local --rename --divert "$d.distrib" --add "$d" >/dev/null
    ln -sfn "$DESKTOP_BG" "$d"
    printf '%s\n' "# Vela (vela-setup.sh --desktop)" "[greeter]" "background=$DESKTOP_BG" \
      > /etc/lightdm/lightdm-gtk-greeter.conf.d/90-vela-desktop.conf
    ok "Background set for the sign-in screen and the desktop"
  else
    note "Could not get the background picture; run sudo vela-setup again later"
  fi
  install_browser
  systemctl set-default graphical.target >/dev/null 2>&1
  DESKTOP_START=yes   # started at the very end: it takes over the screen
}
desktop_off() {
  systemctl set-default multi-user.target >/dev/null 2>&1
  DESKTOP_STOP=yes   # stopped at the very end: it may hold the window this runs in
  ok "Desktop off (--no-desktop): text login from now on"
}
case "$ROLE" in
  services)
    start_lab_dns
    ;;
  ops)
    if ! dpkg -s xfce4-session >/dev/null 2>&1 && ! systemctl list-unit-files display-manager.service >/dev/null 2>&1; then
      note "No desktop found. ops workstations need the Debian desktop with Xfce (guide step 1); WinBox and the browser need it"
    fi
    install_browser
    install_winbox
    if getent group wireshark >/dev/null; then
      usermod -aG wireshark "$ACCOUNT"
      ok "$ACCOUNT may capture with Wireshark without sudo (from the next log in)"
    fi
    have="Wireshark, iperf3, tcpdump, mtr, ssh"
    { command -v brave-browser || command -v firefox-esr; } >/dev/null && have="the browser, $have"
    [[ -x /opt/winbox/WinBox ]] && have="WinBox, $have"
    ok "ops workstation has: $have"
    ;;
  endpoint)
    if ! command -v osqueryi >/dev/null && [[ -n "$BUNDLE" ]]; then
      # osquery_ only: osquery-dbgsym_ (debugging extras) does not install alone.
      deb=$(ls "$BUNDLE"/osquery/osquery_*"$ARCH"*.deb 2>/dev/null | head -1 || true)
      [[ -n "$deb" ]] && apt-get install -y -q "$deb" >/dev/null && systemctl disable --now osqueryd >/dev/null 2>&1 || true
    fi
    if [[ -f /etc/vela/animus.env && -x /usr/local/bin/vela-animus && "$UPDATE" == no ]] && command -v osqueryi >/dev/null; then
      ok "osquery and Vela ANIMUS already installed"
    else
      get_vela
      bash "$SRC/scripts/vela-animus.sh" install --name "$NAME"
    fi
    sed -i 's/^VELA_STATION=/VELA_SENSOR=/; s/^VELA_ROLE=station$/VELA_ROLE=sensor/' /etc/vela/animus.env   # names before 2026-12-16
    set_env /etc/vela/animus.env VELA_SENSOR "$NAME"
    # Lab 0C's start line can then leave out --bind; ANIMUS still waits for a lab to start it.
    set_env /etc/vela/animus.env VELA_STORE_BIND "$ADDRESS"
    ok "ANIMUS installed as $NAME, not started (a lab starts it with its own confirmation)"
    if [[ "$CLAMAV" == yes ]]; then install_clamav; fi
    if [[ "$MEDIA" == yes ]]; then install_media; fi
    if [[ "$TARGETS" == yes ]]; then install_targets; fi
    ;;
  sensor|capitolium|server)
    vrole=sensor; [[ "$ROLE" == server ]] && vrole=server
    if [[ "$ROLE" == server && -z "$DATA" ]]; then
      DATA=$(grep -E '^VELA_DATA_ROOT=' /etc/vela/vela.env 2>/dev/null | cut -d= -f2- || true)
      [[ -z "$DATA" ]] && mountpoint -q /srv/vela && DATA=/srv/vela
    fi
    if systemctl cat vela.service >/dev/null 2>&1 && [[ -f /etc/vela/vela.env && "$UPDATE" == no ]]; then
      ok "Vela already installed (run with --update for the newest version)"
    else
      get_vela
      args=(--role "$vrole" --name "$NAME"); [[ -n "$BUNDLE" ]] && args+=(--bundle "$BUNDLE"); [[ -n "$DATA" ]] && args+=(--data "$DATA")
      bash "$SRC/scripts/vela-install.sh" "${args[@]}"
    fi
    sed -i 's/^VELA_STATION=/VELA_SENSOR=/; s/^VELA_STATIONS=/VELA_SENSORS=/' /etc/vela/vela.env   # names before 2026-12-16
    set_env /etc/vela/vela.env VELA_SENSOR "$NAME"
    if [[ "$vrole" == sensor ]]; then
      # Sensors use the host network only, so Docker never needs to forward.
      docker_no_forward
    elif [[ "$ROLE" == server ]]; then
      # Docker sets the FORWARD policy to DROP only when it is the one that
      # turned forwarding on. Set it at every Docker start, so a server where
      # forwarding was already on never routes between networks either.
      mkdir -p /etc/systemd/system/docker.service.d
      printf '%s\n' "# Vela (vela-setup.sh): drop all forwarded traffic except Docker's own." "[Service]" \
        "ExecStartPost=/bin/sh -c 'iptables -P FORWARD DROP'" > /etc/systemd/system/docker.service.d/vela-forward.conf
      systemctl daemon-reload
      iptables -P FORWARD DROP && ok "Traffic between networks dropped (FORWARD policy DROP), at every start" \
        || note "Could not set the FORWARD policy; vela-check shows it"
    fi
    systemctl restart vela >/dev/null 2>&1 || note "Vela did not restart; vela-check shows why"
    ok "Vela installed as $NAME ($( [[ $ROLE == capitolium ]] && echo 'Capitolium build' || echo "$vrole" ), TEST mode)"
    if [[ "$ROLE" != server ]]; then install_sandbox; fi
    if [[ "$LABDNS" == yes ]]; then start_lab_dns; elif [[ "$LABDNS" == no ]]; then stop_lab_dns; fi
    ;;
  honeypot)
    install_honeypot
    ;;
  redteam)
    # Attack tools from Debian's own archive. The core group must install;
    # each of the rest installs where Debian 13 carries it, or is listed.
    RT_CORE=(nftables nmap ncat tshark wireshark)
    RT_MORE=(hydra john hashcat pocl-opencl-icd sqlmap gobuster dirb ffuf whatweb hping3 arp-scan netdiscover
      masscan nbtscan onesixtyone snmp smbclient python3-impacket crunch cewl dsniff ettercap-text-only bettercap)
    if [[ "$ONLINE" == yes ]]; then
      echo "wireshark-common wireshark-common/install-setuid boolean true" | debconf-set-selections
      apt-get -y -q install "${RT_CORE[@]}" >/dev/null
      ok "Core tools: ${RT_CORE[*]}"
      # All at once first; if apt refuses any one, each on its own, so one
      # missing package never stops the rest. Every failure is listed.
      if apt-get -y -q install "${RT_MORE[@]}" > "$TMP/rt-apt.log" 2>&1; then
        ok "Attack tools: ${RT_MORE[*]}"
      else
        have=() failed=()
        for p in "${RT_MORE[@]}"; do
          if apt-get -y -q install "$p" > "$TMP/rt-apt.log" 2>&1; then have+=("$p")
          else failed+=("$p"); printf '   WARN  %s did not install: %s\n' "$p" "$(grep -E '^(E|Error):' "$TMP/rt-apt.log" | tail -1)"; fi
        done
        [[ ${#have[@]} -eq 0 ]] || ok "Attack tools: ${have[*]}"
        [[ ${#failed[@]} -eq 0 ]] || note "NOT installed (see the WARN lines above): ${failed[*]}"
      fi
      if [[ "$MSF" == yes ]]; then
        if command -v msfconsole >/dev/null && [[ "$UPDATE" == no || -f /etc/apt/sources.list.d/metasploit-framework.list ]]; then
          ok "Metasploit Framework already installed (the system update keeps it current)"
        else
          # Rapid7's official installer: adds apt.metasploit.com and installs metasploit-framework.
          msf_path=config/templates/metasploit-framework-wrappers/msfupdate.erb
          rm -f /usr/share/keyrings/metasploit-framework.gpg   # the installer's gpg step asks before overwriting it
          # A download that fails here must not stop the setup before the
          # red-team guard below is on.
          if { curl -fsSL -H "Accept: application/vnd.github.raw" -o "$TMP/msfinstall" \
                 "https://api.github.com/repos/rapid7/metasploit-omnibus/contents/$msf_path" 2>/dev/null \
               || curl -fsSL -o "$TMP/msfinstall" "https://raw.githubusercontent.com/rapid7/metasploit-omnibus/master/$msf_path"; } \
             && chmod 755 "$TMP/msfinstall" && apt-get -y -q install gnupg >/dev/null \
             && "$TMP/msfinstall" >/dev/null && command -v msfconsole >/dev/null; then
            ok "Metasploit Framework installed from Rapid7's repository"
          else
            command -v msfconsole >/dev/null || rm -f /etc/apt/sources.list.d/metasploit-framework.list
            note "Metasploit did not install (lines above). Everything else goes on; run sudo vela-setup again later to add it"
          fi
        fi
      fi
    else
      missing=(); for p in "${RT_CORE[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p"); done
      if [[ ${#missing[@]} -eq 0 ]]; then ok "Core tools already installed"
      else note "No internet: not installed yet: ${missing[*]}. Run vela-setup again on the update network."; fi
    fi
    if getent group wireshark >/dev/null; then
      usermod -aG wireshark "$ACCOUNT"
      ok "$ACCOUNT may capture with Wireshark without sudo (from the next log in)"
    fi
    command -v nft >/dev/null || die "nftables is not installed, so the red-team guard cannot start. Run vela-setup again on the update network."
    # The red-team guard: hard rule 2 enforced on the device itself. Traffic
    # out may go only to the lab network on the lab port; nothing is forwarded.
    mkdir -p /etc/vela
    cat > /etc/vela/rt-guard.nft <<GUARD
# Vela red-team guard (vela-setup.sh). This device may send traffic only to
# the lab network (10.44.0.0/16) on its lab port $IFACE. Everything else
# going out is dropped: the internet, the update network, a school network.
table inet vela_rt_guard
delete table inet vela_rt_guard
table inet vela_rt_guard {
  chain output {
    type filter hook output priority 0; policy drop;
    oif "lo" accept
    ct state established,related accept
    oifname "$IFACE" ip daddr 10.44.0.0/16 accept
    oifname "$IFACE" ip daddr 224.0.0.251 udp dport 5353 accept
    udp sport 68 udp dport 67 accept
  }
  chain forward {
    type filter hook forward priority 0; policy drop;
  }
}
GUARD
    cat > /etc/systemd/system/vela-rt-guard.service <<'UNIT'
[Unit]
Description=Vela red-team guard: traffic out to the lab network only
DefaultDependencies=no
Before=network-pre.target
Wants=network-pre.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/sbin/nft -f /etc/vela/rt-guard.nft
ExecStop=/usr/sbin/nft delete table inet vela_rt_guard

[Install]
WantedBy=multi-user.target
UNIT
    systemctl daemon-reload
    systemctl enable vela-rt-guard >/dev/null 2>&1
    GUARD_PAUSED=yes   # cleanup switches it on (or back on) when setup ends
    ok "Red-team guard installed: traffic out to 10.44.0.0/16 on $IFACE only, nothing forwarded, on at every start"
    systemctl is-active --quiet docker 2>/dev/null && note "Docker is running here. Targets belong on their own devices, not on the red-team workstation"
    ;;
esac
if [[ "$DESKTOP" == yes ]]; then install_desktop
elif [[ "$DESKTOP" == no ]] && dpkg -s lightdm >/dev/null 2>&1; then desktop_off; fi

# ---------- 7. Record the role and install the commands ----------
step 7 "Role record and commands"
mkdir -p /etc/vela
cat > "$ROLEFILE" <<EOF
# Written by vela-setup.sh. vela-setup and vela-check read it.
NAME=$NAME
ASSET=$ASSET
ROLE=$ROLE
BUILD=$BUILD
ADDRESS=$ADDRESS
LAB_IFACE=$IFACE
ACCOUNT=$ACCOUNT
METASPLOIT=$MSF
TARGETS=$TARGETS
STORE=$STORE
BROWSER=$BROWSER
LAB_DNS=$LABDNS
DESKTOP=$DESKTOP
CLAMAV=$CLAMAV
MEDIA=$MEDIA
SET_UP=$(date -u +%Y-%m-%dT%H:%MZ)
EOF
self="$(readlink -f "$0" 2>/dev/null || true)"
here="$(dirname "$self")"
if [[ -f "$self" && "${self##*/}" == vela-setup* && "$self" != /usr/local/sbin/vela-setup ]]; then install -m 755 "$self" /usr/local/sbin/vela-setup; fi
for c in "$here/vela-check.sh" "${SRC:+$SRC/scripts/vela-check.sh}"; do
  [[ -n "$c" && -f "$c" ]] && { install -m 755 "$c" /usr/local/bin/vela-check; break; }
done
# The range tools, installed where their labs use them (docs/range-tools.md):
#   vela-hardware  every provisioned device (checks its drives, memory,
#              temperature, space and network ports, daily and at each start)
#   vela-zone  every provisioned device (moves it into a lab zone and back)
#   vela-backup, vela-restore  every provisioned device
#   vela-fault endpoints (plants and clears troubleshooting faults)
#   vela-hunt  endpoints (builds the Campaign 10 scavenger hunt on ep-02)
#   vela-play  endpoints (setup plays), sen-RT (red-team plays) and sen-H
#              (the honeypot reset), plus the
#              setup plays and scope files under /usr/local/share/vela/range
src_scripts=""; for d in "$here" "${SRC:+$SRC/scripts}" "${BUNDLE:+$BUNDLE/vela/scripts}" /opt/vela/scripts; do [[ -n "$d" && -f "$d/vela-zone.sh" ]] && { src_scripts="$d"; break; }; done
# Roles whose software does not come from the Vela repository get a copy here.
if [[ -z "$src_scripts" && "$ONLINE" == yes ]]; then
  fetch_vela && src_scripts="$SRC/scripts" || note "Could not download the range tools. Run sudo vela-setup again later"
fi
if [[ -n "$src_scripts" && -f "$src_scripts/vela-hardware" ]]; then
  install -m 755 "$src_scripts/vela-hardware" /usr/local/sbin/vela-hardware
  cat > /etc/systemd/system/vela-hardware.service <<'UNIT'
[Unit]
Description=Vela hardware check (drives, memory, temperature, space, network ports)
After=network.target vela.service
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/vela-hardware daily
Nice=10
IOSchedulingClass=idle
TimeoutStartSec=10min
UNIT
  cat > /etc/systemd/system/vela-hardware.timer <<'UNIT'
[Unit]
Description=Vela hardware check: once a day and at every start (an hourly run only delivers a report Vela has not got yet)
[Timer]
OnBootSec=3min
OnUnitActiveSec=1h
[Install]
WantedBy=timers.target
UNIT
  systemctl daemon-reload
  systemctl enable --now vela-hardware.timer >/dev/null 2>&1 || note "Could not turn on the daily hardware check (systemctl status vela-hardware.timer)"
  HARDWARE=yes
fi
# --update from the installed command brings the command itself up to date too.
if [[ "$UPDATE" == yes && "$self" == /usr/local/sbin/vela-setup && -n "$SRC" && "$src_scripts" == "$SRC/scripts" ]] \
   && bash -n "$src_scripts/vela-setup.sh" 2>/dev/null && ! cmp -s "$src_scripts/vela-setup.sh" "$self"; then
  install -m 755 "$src_scripts/vela-setup.sh" "$self"
  note "vela-setup itself was older and is now updated. Run sudo vela-setup once more to finish"
fi
if [[ -n "$src_scripts" ]]; then
  # Backup and restore, on every device (docs/setup/backup-restore-vela-01.md).
  if [[ -f "$src_scripts/vela-usb.sh" ]]; then
    install -m 755 "$src_scripts/vela-backup.sh" /usr/local/sbin/vela-backup
    install -m 755 "$src_scripts/vela-restore.sh" /usr/local/sbin/vela-restore
    install -D -m 644 "$src_scripts/vela-usb.sh" /usr/local/lib/vela/vela-usb.sh
  fi
  install -m 755 "$src_scripts/vela-zone.sh" /usr/local/bin/vela-zone
  case "$ROLE" in
    endpoint) install -m 755 "$src_scripts/vela-fault.sh" /usr/local/bin/vela-fault
              install -m 755 "$src_scripts/vela-play.sh" /usr/local/bin/vela-play
              # vela-hunt (the Campaign 10 scavenger hunt, net-p10) runs on ep-02.
              [[ -f "$src_scripts/vela-hunt.sh" ]] && install -m 755 "$src_scripts/vela-hunt.sh" /usr/local/bin/vela-hunt
              # vela-race (the key-length race, cyb-p12) runs on endpoints and the ops seat.
              [[ -f "$src_scripts/vela-race" ]] && install -m 755 "$src_scripts/vela-race" /usr/local/bin/vela-race
              # vela-door (the door/motion sensor service, cyb-p04) ships on every
              # endpoint but runs only on the one with the sensor kit (ep-03). The
              # unit is installed but not enabled; the lab starts it by hand.
              if [[ -f "$src_scripts/vela-door" ]]; then
                install -m 755 "$src_scripts/vela-door" /usr/local/bin/vela-door
                [[ -f /etc/vela/door.env ]] || { install -d -m 755 /etc/vela; printf 'VELA_STORE_URL=http://%s:8040/api/ingest\nVELA_SENSOR=%s\nVELA_DOOR_PIN=17\nVELA_MOTION_PIN=27\n' "$LAB_PREFIX.$((10 + PX))" "$NAME" > /etc/vela/door.env 2>/dev/null || true; }
                cat > /etc/systemd/system/vela-door.service <<'UNIT'
[Unit]
Description=Vela door and motion sensor (cyb-p04 physical-security lab)
After=network-online.target
[Service]
EnvironmentFile=-/etc/vela/door.env
ExecStart=/usr/local/bin/vela-door serve
Restart=on-failure
[Install]
WantedBy=multi-user.target
UNIT
                systemctl daemon-reload >/dev/null 2>&1 || true
              fi ;;
    redteam|honeypot) install -m 755 "$src_scripts/vela-play.sh" /usr/local/bin/vela-play ;;
    ops)      [[ -f "$src_scripts/vela-race" ]] && install -m 755 "$src_scripts/vela-race" /usr/local/bin/vela-race ;;
    server|capitolium)
      # A nightly backup to /var/backups/vela (system disk, newest 7 kept).
      # That disk is erased by a rebuild: sudo vela-backup --usb makes the copy
      # that survives one.
      if [[ -x /usr/local/sbin/vela-backup ]]; then
        cat > /etc/systemd/system/vela-backup.service <<'UNIT'
[Unit]
Description=Vela nightly backup (vela-backup to /var/backups/vela)
After=vela.service
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/vela-backup --quiet
UNIT
        cat > /etc/systemd/system/vela-backup.timer <<'UNIT'
[Unit]
Description=Vela nightly backup
[Timer]
OnCalendar=*-*-* 02:30
Persistent=true
RandomizedDelaySec=10m
[Install]
WantedBy=timers.target
UNIT
        systemctl daemon-reload
        systemctl enable --now vela-backup.timer >/dev/null 2>&1 \
          && ok "Nightly backup on (02:30, /var/backups/vela, newest 7 kept); restore with sudo vela-restore FILE" \
          || note "Could not turn on the nightly backup timer (systemctl status vela-backup.timer)"
        # A first backup now, so vela-check has no "No backup yet" on a new server.
        if ! compgen -G '/var/backups/vela/vela-backup-*.tar.gz' >/dev/null; then FIRST_BACKUP=yes; fi
      fi
      # vela-wiring: reads switch ports for the Network Map. Installed, not
      # turned on: an administrator does that once (sudo vela-wiring on).
      if [[ -f "$src_scripts/vela-wiring" ]]; then
        install -m 755 "$src_scripts/vela-wiring" /usr/local/bin/vela-wiring
        cat > /etc/systemd/system/vela-wiring.service <<'UNIT'
[Unit]
Description=Vela switch port reader (real cables on the Network Map)
After=network-online.target vela.service
[Service]
ExecStart=/usr/local/bin/vela-wiring serve
DynamicUser=yes
StateDirectory=vela-wiring
RuntimeDirectory=vela-wiring
RuntimeDirectoryMode=0750
# The service is its own user and can't open /etc/vela/wiring.key: hand it a copy in memory.
ExecStartPre=+/bin/sh -c 'install -m 400 -o "$(stat -Lc %%u /run/vela-wiring)" /etc/vela/wiring.key /run/vela-wiring/key'
EnvironmentFile=/etc/vela/wiring.env
AmbientCapabilities=CAP_NET_RAW
CapabilityBoundingSet=CAP_NET_RAW
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
MemoryMax=128M
Restart=on-failure
RestartSec=30
[Install]
WantedBy=multi-user.target
UNIT
        systemctl daemon-reload >/dev/null 2>&1 || true
        systemctl try-restart vela-wiring >/dev/null 2>&1 || true
      fi
      # vela-ready: is the whole lab ready for class? Runs only when asked.
      [[ -f "$src_scripts/vela-ready" ]] && install -m 755 "$src_scripts/vela-ready" /usr/local/bin/vela-ready
      # vela-mail: the practice inbox for the phishing lab (cyb-p02), on vela-01.
      # The unit is installed and enabled but loads only a small sample until the
      # instructor play pack's message set is present; restart it to reload.
      if [[ -f "$src_scripts/vela-mail" ]]; then
        install -m 755 "$src_scripts/vela-mail" /usr/local/bin/vela-mail
        [[ -f /etc/vela/mail.env ]] || { install -d -m 755 /etc/vela; printf 'VELA_MAIL_ADDR=%s\nVELA_MAIL_WEB_PORT=8025\nVELA_MAIL_SMTP_PORT=1025\n' "$ADDRESS" > /etc/vela/mail.env 2>/dev/null || true; }
        cat > /etc/systemd/system/vela-mail.service <<'UNIT'
[Unit]
Description=Vela practice inbox (cyb-p02 phishing lab)
After=network-online.target
[Service]
EnvironmentFile=-/etc/vela/mail.env
ExecStart=/usr/local/bin/vela-mail serve
Restart=on-failure
[Install]
WantedBy=multi-user.target
UNIT
        systemctl daemon-reload >/dev/null 2>&1 || true
        systemctl enable --now vela-mail >/dev/null 2>&1 \
          && ok "Practice inbox on http://$ADDRESS:8025/ (restart to reload the message set: sudo systemctl restart vela-mail)" \
          || note "Could not start vela-mail (systemctl status vela-mail)"
      fi ;;
  esac
  if [[ "$ROLE" == @(endpoint|redteam|honeypot) ]] && [[ -d "$src_scripts/range" ]]; then
    install -d -m 755 /usr/local/share/vela/range
    cp -r "$src_scripts/range/." /usr/local/share/vela/range/
    chown -R root:root /usr/local/share/vela/range; chmod -R go-w /usr/local/share/vela/range
  fi
fi
# vela-accounts: who may sign in to the dashboard. It comes with Vela, so it
# always matches the Vela that is running here.
if [[ "$ROLE" == @(server|capitolium|sensor) && -f /opt/vela/detego/store/vela_accounts.py ]]; then
  printf '%s\n' '#!/bin/sh' '# Vela dashboard sign-ins (vela-setup.sh installs this).' \
    'exec python3 /opt/vela/detego/store/vela_accounts.py "$@"' > /usr/local/sbin/vela-accounts
  chmod 755 /usr/local/sbin/vela-accounts
fi
# vela-https: the dashboard over an encrypted connection (ADR 0009). On for the
# Vela server; a sensor's own dashboard can turn it on by hand.
if [[ "$ROLE" == @(server|capitolium|sensor) && -f /opt/vela/detego/store/vela_https.py ]]; then
  printf '%s\n' '#!/bin/sh' '# Https for the Vela dashboard (vela-setup.sh installs this).' \
    'exec python3 /opt/vela/detego/store/vela_https.py "$@"' > /usr/local/sbin/vela-https
  chmod 755 /usr/local/sbin/vela-https
  if [[ "$ROLE" != sensor ]] && ! [[ -f /etc/vela/tls/off ]]; then
    if out=$(vela-https on 2>&1); then ok "Https on: https://$ADDRESS:8443 (fingerprint: sudo vela-https)"
    else note "Https is not on: ${out//$'\n'/ }"; fi
  fi
fi
# vela-ctfd: the scoreboard and its challenges (ADR 0010). Off until asked for.
if [[ "$ROLE" == server && -f /opt/vela/scripts/vela-ctfd ]]; then
  install -m 755 /opt/vela/scripts/vela-ctfd /usr/local/sbin/vela-ctfd
fi
# vela-helper: the AI triage helper (ADR 0011). Off until asked for.
if [[ "$ROLE" == server && -f /opt/vela/scripts/vela-helper ]]; then
  install -m 755 /opt/vela/scripts/vela-helper /usr/local/sbin/vela-helper
fi
ok "Role recorded in $ROLEFILE"
if [[ "${FIRST_BACKUP:-no}" == yes ]]; then
  /usr/local/sbin/vela-backup --quiet >/dev/null 2>&1 && ok "First backup made (/var/backups/vela)" \
    || note "The first backup did not run; make one with: sudo vela-backup"
fi
if [[ "${HARDWARE:-no}" == yes ]]; then
  ok "Daily hardware check on; checking now"
  # Only what needs a look is printed. It never stops the setup.
  hw=$(/usr/local/sbin/vela-hardware --plain 2>&1 || true)
  bad=$(grep -E '^(FAIL|WARN)' <<<"$hw" || true)
  if [[ -n "$bad" ]]; then while IFS= read -r l; do note "HARDWARE $l"; done <<<"$bad"
  elif grep -q '^PASS' <<<"$hw"; then ok "Hardware is healthy (sudo vela-hardware shows every line)"
  else note "The hardware check did not run: sudo vela-hardware"; fi
fi
cmds="vela-check"; command -v vela-hardware >/dev/null && cmds+=", vela-hardware"; command -v vela-zone >/dev/null && cmds+=", vela-zone"
command -v vela-fault >/dev/null && cmds+=", vela-fault"; command -v vela-play >/dev/null && cmds+=", vela-play"
command -v vela-hunt >/dev/null && cmds+=", vela-hunt"
command -v vela-backup >/dev/null && cmds+=", vela-backup, vela-restore"
command -v vela-accounts >/dev/null && cmds+=", vela-accounts"
command -v vela-https >/dev/null && cmds+=", vela-https"
command -v vela-ctfd >/dev/null && cmds+=", vela-ctfd"
command -v vela-helper >/dev/null && cmds+=", vela-helper"
command -v vela-wiring >/dev/null && cmds+=", vela-wiring"
command -v vela-ready >/dev/null && cmds+=", vela-ready"
[[ "$TARGETS" == yes && -x "$INSTANCES" ]] && cmds+=", vela-instances"
[[ "$TARGETS" == yes && -x "$TRIALS" ]] && cmds+=", vela-trials"
command -v vela-check >/dev/null && ok "Commands: sudo vela-setup (run again any time), $cmds" \
  || note "vela-check not installed: put vela-check.sh next to vela-setup.sh and run again"

# The login screen's banner comes from the install USB (vela-firstboot). An
# older USB wrote the tagline used until 2026-12-31: correct it there and in
# the installed copy, which would write it again.
for f in /etc/issue.d/vela.issue /usr/local/sbin/vela-firstboot; do
  if grep -qs 'Parallax Labs Lab Range' "$f"; then
    sed -i 's/ Parallax Labs Lab Range  */Parallax Labs Cyber Range     /' "$f"
    [[ "$f" != *.issue ]] || agetty --reload 2>/dev/null || true
  fi
done
# On disk before it says Done: a plug pulled seconds later would leave the files
# written just now empty (commands, the role record, the red-team guard).
sync
echo ""
echo "Done. $NAME is provisioned. Check it:  sudo vela-check"
[[ "$TARGETS" == yes ]] && echo "Practice targets: $STORE_NAME http://$ADDRESS:3000 and DVWA http://$ADDRESS/, speed test server port 5201 (lab port only)."
[[ "$LABDNS" == yes ]] && echo "Lab DNS: point the range's DHCP (rsw-01) at $ADDRESS as the DNS server. Names: role names, e.g. vela-01 or vela-01.$LAB_DOMAIN; add your own in $LAB_NAMES."
[[ "$ROLE" == redteam ]] && echo "Red-team guard on: $NAME reaches the lab network only. Update it later with sudo vela-setup on the update network."
[[ "$ROLE" == redteam ]] && echo "Range plays: install the instructor pack (sudo vela-play install FILE), then load a lab scope (sudo vela-play scope cyb-p05)."
[[ "$(hostname)" != "$NAME" || -f /var/run/reboot-required ]] && echo "A restart finishes the update or rename:  sudo reboot"
if [[ "$DESKTOP_START" == yes ]]; then
  if systemctl is-active --quiet lightdm; then echo "Desktop: on. Sign in on the screen as $ACCOUNT."
  else
    echo "Desktop: the sign-in screen opens on this device's screen now. Sign in as $ACCOUNT."
    systemctl start lightdm || note "The sign-in screen did not start; restart the device (sudo reboot), then sudo vela-check"
  fi
elif [[ "$DESKTOP_STOP" == yes ]] && systemctl is-active --quiet lightdm; then
  echo "Desktop: closing now. Log in at the text login."
  systemd-run --quiet --collect sh -c 'sleep 2; systemctl stop lightdm; chvt 1'
fi
exit 0
