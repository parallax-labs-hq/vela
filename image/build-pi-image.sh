#!/bin/bash
# build-pi-image.sh: build the Parallax Vela Pi image from the official
# Raspberry Pi OS Lite (64-bit) image. Runs as root on a 64-bit ARM Linux
# machine (the GitHub Actions ubuntu-24.04-arm runner: .github/workflows/pi-image.yml).
#
#   sudo VELA_IMAGE_URL=https://.../vela-pi-YYYYMMDD.img.xz bash image/build-pi-image.sh OUTDIR
#
# The image is Raspberry Pi OS Lite, unchanged except for:
#   - every package updated; lab tools, Docker (switched off) and Compose installed
#   - /opt/vela-bundle: osquery .deb, the Vela station container images,
#     the ET Open rules and a copy of the vela repository (an offline bundle)
#   - vela-setup and vela-check commands, and vela-firstboot.service, which
#     runs vela-setup --name <hostname> once at first boot
# Raspberry Pi Imager's customisation (hostname, user, Wi-Fi, ssh) works as on
# the official image. Guide: docs/setup/provision-ep-01.md
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }
[[ "$(uname -m)" == aarch64 ]] || { echo "build on a 64-bit ARM machine (aarch64)" >&2; exit 1; }
OUT="${1:?usage: build-pi-image.sh OUTDIR}"; mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
STAMP="${VELA_IMAGE_STAMP:-$(date -u +%Y%m%d)}"
NAME="vela-pi-$STAMP"
URL="${VELA_IMAGE_URL:-https://github.com/parallax-labs-hq/vela/releases/download/pi-image-$STAMP/$NAME.img.xz}"
GROW="${VELA_IMAGE_GROW:-4G}"
WORK="$(mktemp -d /var/tmp/vela-image.XXXX)"
R="$WORK/root"
LOOP=""
say() { printf '\n== %s\n' "$*"; }
cleanup() {
  set +e
  for m in boot/firmware dev/pts dev proc sys; do mountpoint -q "$R/$m" && umount -l "$R/$m"; done
  mountpoint -q "$R" && umount -l "$R"
  [[ -n "$LOOP" ]] && losetup -d "$LOOP"
}
trap cleanup EXIT
in_root() { chroot "$R" /usr/bin/env DEBIAN_FRONTEND=noninteractive LC_ALL=C "$@"; }

say "1/8 Official Raspberry Pi OS Lite (64-bit)"
curl -fsSL https://downloads.raspberrypi.com/os_list_imagingutility_v4.json -o "$WORK/official.json"
eval "$(python3 "$REPO/image/os-list.py" find "$WORK/official.json")"
echo "Base: $BASE_NAME, released $BASE_DATE"
curl -fL --retry 3 -o "$WORK/base.img.xz" "$BASE_URL"
if [[ -n "$BASE_SHA" ]]; then echo "$BASE_SHA  $WORK/base.img.xz" | sha256sum -c -; fi
xz -d -T0 "$WORK/base.img.xz"
if [[ -n "$BASE_EXTRACT_SHA" ]]; then echo "$BASE_EXTRACT_SHA  $WORK/base.img" | sha256sum -c -; fi
if [[ -z "$BASE_SHA$BASE_EXTRACT_SHA" ]]; then echo "No checksum in the official list; refusing to build." >&2; exit 1; fi
IMG="$WORK/$NAME.img"
mv "$WORK/base.img" "$IMG"

say "2/8 Room for the bundle (+$GROW)"
truncate -s "+$GROW" "$IMG"
parted -s "$IMG" resizepart 2 100%
LOOP="$(losetup -fP --show "$IMG")"
e2fsck -fy "${LOOP}p2" || [[ $? -le 1 ]]
resize2fs "${LOOP}p2"
mkdir -p "$R"
mount "${LOOP}p2" "$R"
mount "${LOOP}p1" "$R/boot/firmware"
for m in dev dev/pts proc sys; do mount --bind "/$m" "$R/$m"; done
# Name lookups for apt inside the image (put back as it was at the end).
if [[ -e "$R/etc/resolv.conf" || -L "$R/etc/resolv.conf" ]]; then mv "$R/etc/resolv.conf" "$R/etc/resolv.conf.vela-build"; fi
cp -L /etc/resolv.conf "$R/etc/resolv.conf"
# Nothing starts inside the build.
printf '#!/bin/sh\nexit 101\n' > "$R/usr/sbin/policy-rc.d"; chmod 755 "$R/usr/sbin/policy-rc.d"

say "3/8 System update, lab tools, Docker"
in_root apt-get update -q
in_root apt-get -y -q -o Dpkg::Options::=--force-confold full-upgrade
in_root apt-get -y -q install curl ca-certificates python3 openssh-server iputils-ping bind9-dnsutils \
  netcat-openbsd ethtool tcpdump nano docker.io docker-compose
# Docker is switched on only on roles that use it (vela-setup does that).
in_root systemctl disable docker.service docker.socket containerd.service || true
in_root apt-get clean

B="$R/opt/vela-bundle"
mkdir -p "$B"/{osquery,images,rules,vela}

say "4/8 osquery (official GitHub release, arm64)"
osq=$(curl -fsSL https://api.github.com/repos/osquery/osquery/releases/latest \
  | python3 -c 'import json,re,sys; print(next(a["browser_download_url"] for a in json.load(sys.stdin)["assets"] if re.search(r"linux[._-](arm64|aarch64)\.deb$", a["name"])))')
curl -fL --retry 3 -o "$B/osquery/${osq##*/}" "$osq"
ls -l "$B/osquery"

say "5/8 Vela station images (built here, arm64) and ET Open rules"
cd "$REPO"
docker build -q -t vela-store:0.1 -f detego/store/Dockerfile .
docker build -q -t vela-replay:0.1 detego/replay
docker pull -q jasonish/suricata:8.0
docker pull -q timberio/vector:0.54.0-debian
docker save -o "$B/images/vela-station-arm64.tar" vela-store:0.1 vela-replay:0.1 jasonish/suricata:8.0 timberio/vector:0.54.0-debian
docker run --rm -v "$B/rules:/out" --entrypoint suricata-update jasonish/suricata:8.0 --no-test --no-reload -o /out
ls -lh "$B/images" "$B/rules"

say "6/8 Vela repository copy and commands"
tar -C "$REPO" --exclude=.git --exclude=image/out -cf - . | tar -C "$B/vela" -xf -
install -m 755 "$REPO/scripts/vela-setup.sh" "$R/usr/local/sbin/vela-setup"
install -m 755 "$REPO/scripts/vela-check.sh" "$R/usr/local/bin/vela-check"
install -m 755 "$REPO/image/vela-firstboot.sh" "$R/usr/local/sbin/vela-firstboot"
install -m 644 "$REPO/image/vela-firstboot.service" "$R/etc/systemd/system/vela-firstboot.service"
in_root systemctl enable vela-firstboot.service
commit=$(git -C "$REPO" rev-parse --short HEAD 2>/dev/null || echo unknown)
cat > "$R/etc/vela-image" <<INFO
# Parallax Vela Pi image
VELA_IMAGE=$NAME
VELA_COMMIT=$commit
BASE_IMAGE=$BASE_NAME ($BASE_DATE)
BUILT=$(date -u +%FT%TZ)
INFO
(cd "$B" && find osquery images rules -type f -exec sha256sum {} + > SHA256SUMS)
cp "$R/etc/vela-image" "$OUT/vela-image.txt"
du -sh "$B"

say "7/8 Close the image"
rm -f "$R/usr/sbin/policy-rc.d" "$R/etc/resolv.conf"
if [[ -e "$R/etc/resolv.conf.vela-build" || -L "$R/etc/resolv.conf.vela-build" ]]; then mv "$R/etc/resolv.conf.vela-build" "$R/etc/resolv.conf"; fi
rm -rf "$R/var/lib/apt/lists/"* "$R/tmp/"* "$R/root/.bash_history"
fstrim -v "$R" || true
cleanup; LOOP=""
trap - EXIT

say "8/8 Compress and write the Imager list"
xz -T0 -6 -k "$IMG"
mv "$IMG" "$IMG.xz" "$OUT/"
python3 "$REPO/image/os-list.py" make "$WORK/official.json" "$OUT/$NAME.img.xz" "$OUT/$NAME.img" "$URL" "$OUT/vela-pi.json"
(cd "$OUT" && sha256sum "$NAME.img.xz" > "$NAME.img.xz.sha256")
rm -f "$OUT/$NAME.img"
ls -lh "$OUT"
