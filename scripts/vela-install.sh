#!/bin/bash
# vela-install.sh: install Vela on a sensor Pi (sen-NN) or the Vela server (vela-01, Arx build).
#
# Run it from inside a copy of the vela repo (a git clone, or the copy inside
# the offline bundle):
#
#   Online (phone hotspot):  sudo scripts/vela-install.sh --role sensor --name sen-N1
#   Offline (USB bundle):    sudo scripts/vela-install.sh --role sensor --name sen-N1 --bundle /media/usb/vela-bundle
#   Class server:            sudo scripts/vela-install.sh --role server  --name vela-01 [--bundle ...]
#   Animus (one computer):   sudo scripts/vela-install.sh --role animus  --name ep-01   (runs scripts/vela-animus.sh)
#   Data on another disk:    add --data /srv/vela   (default /var/lib/vela, logs /var/log/vela)
#
# One line from parallax-labs.org (no clone needed): see scripts/get-vela.sh
#
# What it does, in order:
#   1. Installs Docker + Compose (apt online, or static binaries from the bundle)
#   2. Loads (offline) or builds (online) the Vela container images
#   3. Copies the repo to /opt/vela
#   4. Writes /etc/vela/vela.env from the template (TEST mode) if it doesn't exist
#   5. Creates /var/lib/vela and /var/log/vela, plus log rotation
#   6. Installs the vela.service systemd unit and starts Vela in TEST mode
# It never turns on LIVE mode. LIVE is a manual edit with admin sign-off.
set -euo pipefail

ROLE="" NAME="" BUNDLE="" DATA=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --role) ROLE="$2"; shift 2 ;;
    --name) NAME="$2"; shift 2 ;;
    --bundle) BUNDLE="$(cd "$2" && pwd)"; shift 2 ;;
    --data) DATA="${2%/}"; shift 2 ;;
    -h|--help) sed -n 2,20p "$0"; exit 0 ;;
    *) echo "unknown option $1" >&2; exit 1 ;;
  esac
done
[[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 1; }
# ANIMUS (one computer watching itself, no Docker): handled by its own script.
if [[ "$ROLE" == animus ]]; then
  exec bash "$(cd "$(dirname "$0")" && pwd)/vela-animus.sh" install ${NAME:+--name "$NAME"}
fi
[[ "$ROLE" == station ]] && ROLE=sensor   # --role station: the name before 2026-12-16, still accepted
[[ "$ROLE" == sensor || "$ROLE" == server ]] || { echo "--role sensor, server or animus" >&2; exit 1; }
[[ -n "$NAME" ]] || NAME=$([[ "$ROLE" == sensor ]] && echo sen-N1 || echo vela-01)
# Letters (any case, e.g. sen-N1), digits and dashes. Hostnames ignore case.
[[ "$NAME" =~ ^[A-Za-z0-9][A-Za-z0-9-]{0,30}$ ]] || { echo "--name: letters, digits and dashes only (no underscores)" >&2; exit 1; }
if [[ -n "$DATA" ]]; then
  [[ "$DATA" == /* ]] || { echo "--data needs a full path, like /srv/vela" >&2; exit 1; }
  DATA_ROOT="$DATA" LOG_ROOT="$DATA/log"
else
  DATA_ROOT=/var/lib/vela LOG_ROOT=/var/log/vela
fi

SRC="$(cd "$(dirname "$0")/.." && pwd)"
DEST=/opt/vela
ARCH=$(uname -m)            # aarch64 on the Pi, x86_64 on a PC
say() { printf '\n== %s\n' "$*"; }

# ---- 1. Docker ---------------------------------------------------------------
say "1/6 Docker"
if command -v docker >/dev/null; then
  echo "Docker already installed: $(docker --version)"
elif [[ -z "$BUNDLE" ]]; then
  apt-get update
  apt-get install -y docker.io docker-compose curl
else
  tgz=$(ls "$BUNDLE"/docker/docker-*-"$ARCH".tgz 2>/dev/null | head -1)
  [[ -n "$tgz" ]] || { echo "No Docker for $ARCH in $BUNDLE/docker" >&2; exit 1; }
  tar -xzf "$tgz" -C /usr/local/bin --strip-components=1
  mkdir -p /usr/local/lib/docker/cli-plugins
  install -m 755 "$BUNDLE/docker/docker-compose-linux-$ARCH" /usr/local/lib/docker/cli-plugins/docker-compose
  getent group docker >/dev/null || groupadd --system docker
  mkdir -p /etc/docker
  if ! command -v iptables >/dev/null && [[ ! -f /etc/docker/daemon.json ]]; then
    # Minimal Debian has no iptables. Vela sensors use host networking, so Docker
    # does not need to write firewall rules.
    echo '{ "iptables": false, "ip6tables": false }' > /etc/docker/daemon.json
  fi
  cat > /etc/systemd/system/docker.service <<'UNIT'
[Unit]
Description=Docker (static install from the Vela offline bundle)
After=network-online.target
Wants=network-online.target
[Service]
ExecStart=/usr/local/bin/dockerd
Restart=always
LimitNOFILE=infinity
Delegate=yes
KillMode=process
[Install]
WantedBy=multi-user.target
UNIT
  systemctl daemon-reload
  systemctl enable --now docker
fi
systemctl enable --now docker >/dev/null 2>&1 || true
for _ in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 1; done
docker info >/dev/null || { echo "Docker did not start. Try: journalctl -u docker" >&2; exit 1; }

# One launcher for both "docker compose" (plugin) and "docker-compose" (Debian package).
cat > /usr/local/bin/vela-compose <<'SH'
#!/bin/sh
if docker compose version >/dev/null 2>&1; then exec docker compose "$@"; else exec docker-compose "$@"; fi
SH
chmod 755 /usr/local/bin/vela-compose
vela-compose version

# ---- 2. Repo copy --------------------------------------------------------------
say "2/6 Copy Vela to $DEST"
if [[ "$SRC" != "$DEST" ]]; then
  mkdir -p "$DEST"
  tar -C "$SRC" --exclude=.git -cf - . | tar -C "$DEST" -xf -
fi
chmod +x "$DEST"/scripts/*.sh "$DEST"/scripts/bench/*.sh "$DEST"/detego/sensor/vela-sensor.sh "$DEST"/detego/zeek/vela-zeek.sh

# ---- 3. Settings ------------------------------------------------------------------
say "3/6 Settings in /etc/vela/vela.env"
mkdir -p /etc/vela
if [[ -f /etc/vela/vela.env ]]; then
  # Settings written before 2026-12-16 say VELA_STATION; the name is now VELA_SENSOR.
  sed -i 's/^VELA_STATION=/VELA_SENSOR=/; s/^VELA_STATIONS=/VELA_SENSORS=/' /etc/vela/vela.env
  echo "Keeping your existing /etc/vela/vela.env"
else
  cp "$DEST/deploy/$ROLE/vela.env.example" /etc/vela/vela.env
  sed -i "s/^VELA_SENSOR=.*/VELA_SENSOR=$NAME/" /etc/vela/vela.env
  [[ -n "$BUNDLE" ]] && sed -i "s/^VELA_RULES_ONLINE=.*/VELA_RULES_ONLINE=no/" /etc/vela/vela.env
  printf '\n# Where Vela keeps its data and logs on this machine.\nVELA_DATA_ROOT=%s\nVELA_LOG_ROOT=%s\n' "$DATA_ROOT" "$LOG_ROOT" >> /etc/vela/vela.env
  echo "Wrote /etc/vela/vela.env (TEST mode, name $NAME)"
fi
chmod 640 /etc/vela/vela.env

# ---- 4. Folders and log rotation ----------------------------------------------------
say "4/6 Folders and log rotation"
# Use the folders in vela.env if it already names them (rerun keeps your choice).
DATA_ROOT=$(grep -E '^VELA_DATA_ROOT=' /etc/vela/vela.env | cut -d= -f2- || true); DATA_ROOT=${DATA_ROOT:-/var/lib/vela}
LOG_ROOT=$(grep -E '^VELA_LOG_ROOT=' /etc/vela/vela.env | cut -d= -f2- || true); LOG_ROOT=${LOG_ROOT:-/var/log/vela}
mkdir -p "$DATA_ROOT"/{store,pcap-inbox,suricata,vector,bench} "$LOG_ROOT"/suricata "$LOG_ROOT"/zeek
echo "Data: $DATA_ROOT   Logs: $LOG_ROOT"
if [[ -n "$BUNDLE" && -d "$BUNDLE/rules" ]]; then
  mkdir -p /opt/vela-bundle/rules && cp "$BUNDLE"/rules/* /opt/vela-bundle/rules/
fi
cat > /etc/logrotate.d/vela <<ROT
$LOG_ROOT/suricata/*.json $LOG_ROOT/suricata/*.log $LOG_ROOT/zeek/*.log {
    daily
    rotate 3
    maxsize 500M
    missingok
    notifempty
    compress
    delaycompress
    copytruncate
}
ROT

# ---- 5. Images ----------------------------------------------------------------------
say "5/6 Container images"
cd "$DEST"
COMPOSE=(vela-compose --env-file /etc/vela/vela.env -f "deploy/$ROLE/compose.yaml")
PROFILE=(); [[ "$ROLE" == sensor ]] && PROFILE=(--profile test)
if [[ -n "$BUNDLE" ]]; then
  tag=$([[ "$ARCH" == aarch64 ]] && echo arm64 || echo amd64)
  img="$BUNDLE/images/vela-$ROLE-$tag.tar"
  [[ -f "$img" || "$ROLE" != sensor ]] || img="$BUNDLE/images/vela-station-$tag.tar"   # bundles made before 2026-12-16
  [[ -f "$img" ]] || { echo "Missing $img in the bundle" >&2; exit 1; }
  docker load -i "$img"
else
  "${COMPOSE[@]}" "${PROFILE[@]}" pull --ignore-buildable 2>/dev/null || "${COMPOSE[@]}" "${PROFILE[@]}" pull --ignore-pull-failures || true
  "${COMPOSE[@]}" "${PROFILE[@]}" build
fi

# ---- 6. Service -----------------------------------------------------------------------
say "6/6 vela.service"
cat > /etc/systemd/system/vela.service <<UNIT
[Unit]
Description=Vela ($ROLE $NAME)
After=docker.service network-online.target
Requires=docker.service
[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=$DEST
EnvironmentFile=/etc/vela/vela.env
ExecStart=/usr/local/bin/vela-compose --env-file /etc/vela/vela.env -f deploy/$ROLE/compose.yaml up -d --remove-orphans
ExecStop=/usr/local/bin/vela-compose --env-file /etc/vela/vela.env -f deploy/$ROLE/compose.yaml down
TimeoutStartSec=600
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable vela.service
systemctl restart vela.service

PORT=$(grep -E '^VELA_STORE_PORT=' /etc/vela/vela.env | cut -d= -f2); PORT=${PORT:-8040}
say "Done"
echo "Vela is running in TEST mode as $NAME."
echo "Open http://<this machine's lab address>:$PORT on a computer on the lab network."
echo "This machine's addresses: $(hostname -I 2>/dev/null)"
echo "Quick check here:  curl -s localhost:$PORT/api/health"
echo "Check:   sudo systemctl status vela    and    sudo vela-compose -f $DEST/deploy/$ROLE/compose.yaml ps"
echo "Settings: /etc/vela/vela.env (restart after edits: sudo systemctl restart vela)"
