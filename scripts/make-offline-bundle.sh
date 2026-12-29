#!/bin/bash
# make-offline-bundle.sh: build the USB bundle at home, on a machine with
# internet and Docker (Linux, macOS, or WSL). Windows: use make-offline-bundle.ps1.
#
#   scripts/make-offline-bundle.sh /path/to/usb/vela-bundle
#
# The bundle holds everything a sensor or vela-01 (Arx build) needs with no internet:
#   docker/   Docker static binaries + Compose plugin (aarch64 for the Pi, x86_64 for an Arx build server)
#   images/   vela-sensor-arm64.tar and vela-server-amd64.tar (docker save),
#             vela-sandbox-arm64.tar and -amd64.tar (the RED sandbox)
#   rules/    suricata.rules: ET Open, downloaded today
#   vela/     a copy of this repo (run the installer from here)
#   SHA256SUMS
# Versions: change them here (check download.docker.com/linux/static/stable/).
set -euo pipefail
DOCKER_VERSION="${DOCKER_VERSION:-29.10.2}"
COMPOSE_URL_BASE="${COMPOSE_URL_BASE:-https://github.com/docker/compose/releases/latest/download}"
OUT="${1:?usage: $0 <output folder, for example /media/usb/vela-bundle>}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$OUT"/{docker,images,rules,vela}
OUT="$(cd "$OUT" && pwd)"
say() { printf '\n== %s\n' "$*"; }

say "1/5 Docker static binaries $DOCKER_VERSION and Compose"
for a in aarch64 x86_64; do
  f="$OUT/docker/docker-$DOCKER_VERSION-$a.tgz"
  [[ -s "$f" ]] || curl -fL -o "$f" "https://download.docker.com/linux/static/stable/$a/docker-$DOCKER_VERSION.tgz"
  c="$OUT/docker/docker-compose-linux-$a"
  [[ -s "$c" ]] || curl -fL -o "$c" "$COMPOSE_URL_BASE/docker-compose-linux-$a"
done

say "2/5 ET Open rules (suricata-update inside the Suricata image)"
docker pull jasonish/suricata:8.0
docker run --rm -v "$OUT/rules:/out" --entrypoint suricata-update jasonish/suricata:8.0 \
  --no-test --no-reload -o /out
ls -l "$OUT/rules"

say "3/5 Sensor images for the Pi (linux/arm64)"
cd "$REPO"
docker buildx build --platform linux/arm64 -t vela-store:0.1 -f detego/store/Dockerfile --load .
docker buildx build --platform linux/arm64 -t vela-replay:0.1 --load detego/replay
docker pull --platform linux/arm64 jasonish/suricata:8.0
docker pull --platform linux/arm64 timberio/vector:0.54.0-debian
docker save --platform linux/arm64 -o "$OUT/images/vela-sensor-arm64.tar" \
  vela-store:0.1 vela-replay:0.1 jasonish/suricata:8.0 timberio/vector:0.54.0-debian \
  || docker save -o "$OUT/images/vela-sensor-arm64.tar" \
  vela-store:0.1 vela-replay:0.1 jasonish/suricata:8.0 timberio/vector:0.54.0-debian

say "4/5 Server image for vela-01 (Arx build) (linux/amd64)"
docker buildx build --platform linux/amd64 -t vela-store:0.1 -f detego/store/Dockerfile --load .
docker save -o "$OUT/images/vela-server-amd64.tar" vela-store:0.1

# The RED sandbox (ADR 0006): its two images, for sensors on a Pi or a PC.
for a in arm64 amd64; do
  docker buildx build --platform "linux/$a" -t vela-target:0.2 --load sandbox/target
  docker buildx build --platform "linux/$a" -t vela-attacker:0.2 --load sandbox/attacker
  docker save -o "$OUT/images/vela-sandbox-$a.tar" vela-target:0.2 vela-attacker:0.2
done

say "5/5 Repo copy and checksums"
tar -C "$REPO" --exclude=.git -cf - . | tar -C "$OUT/vela" -xf -
(cd "$OUT" && find docker images rules -type f -exec sha256sum {} + > SHA256SUMS)
du -sh "$OUT"
echo "Bundle ready. On the Pi: sudo $OUT/vela/scripts/vela-install.sh --role sensor --name sen-N1 --bundle $OUT"
