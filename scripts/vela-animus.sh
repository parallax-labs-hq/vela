#!/bin/bash
# vela-animus.sh: run Vela in ANIMUS mode on this Linux computer (Lab 0C, ADR 0005).
# ANIMUS watches ONE computer from the inside with osquery. It never captures
# network traffic and never changes the machine. No Docker.
#
#   sudo scripts/vela-animus.sh install [--name ep-01]      osquery + Vela in /opt/vela + two services (not started)
#   sudo vela-animus start --ack owner-or-consent [--bind 10.44.0.61] [--name ep-01]
#   sudo vela-animus status | stop | reset       (stop also removes any vela-practice changes)
#
# One line from GitHub: curl -fsSL .../scripts/get-vela.sh | sudo bash -s -- --role animus --name ep-01
#
# start needs --ack owner-or-consent: give it only on a computer you own, or
# whose owner gave written consent (docs/classroom-use.md).
# --bind is the address the dashboard answers on (default 127.0.0.1, this
# computer only). In Lab 0C it is ep-01's lab address, so adm-01 can open it
# over the lab cable. The dashboard waits until that address exists.
#
# Files: /etc/vela/animus.env (settings), /var/lib/vela (data and baseline),
# services vela-animus-store and vela-animus-host. Data never goes in a repo.
#
# Pi 5 cost (estimate): vela-store 30-60 MB, vela-host about 15 MB, osquery
# 50-150 MB for under a second per question once a minute; well under 5% of
# one core on average; a few MB of disk; no thermal change.
set -euo pipefail
ACTION="${1:-status}"; shift || true
NAME="" ACK="" BIND=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name) NAME="$2"; shift 2 ;;
    --ack) ACK="$2"; shift 2 ;;
    --bind) BIND="$2"; shift 2 ;;
    -h|--help) sed -n 2,24p "$0"; exit 0 ;;
    *) echo "unknown option $1" >&2; exit 1 ;;
  esac
done
say() { printf '== %s\n' "$*"; }
die() { printf 'vela-animus: %s\n' "$*" >&2; exit 2; }
[[ $EUID -eq 0 || "$ACTION" == status ]] || die "run with sudo."
DEST=/opt/vela ENVF=/etc/vela/animus.env DATA=/var/lib/vela
SRC="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"

setting() { grep -E "^$1=" "$ENVF" 2>/dev/null | tail -1 | cut -d= -f2-; }
# Settings files written before 2026-12-16 say "station" (now "sensor").
[[ -w "$ENVF" ]] && sed -i 's/^VELA_STATION=/VELA_SENSOR=/; s/^VELA_ROLE=station$/VELA_ROLE=sensor/' "$ENVF" 2>/dev/null || true
put() {  # put KEY VALUE into the settings file
  if grep -qE "^$1=" "$ENVF"; then sed -i "s|^$1=.*|$1=$2|" "$ENVF"; else echo "$1=$2" >> "$ENVF"; fi
}

install_osquery() {
  if command -v osqueryi >/dev/null; then say "osquery already installed: $(osqueryi --version)"; return; fi
  local arch rx url tmp
  # Only the program itself, osquery_<version>: each release also has an
  # osquery-dbgsym package (debugging extras), which does not install alone.
  case "$(dpkg --print-architecture)" in
    arm64) rx='(^|/)osquery_[^/]*linux[._-](arm64|aarch64)\.deb$' ;;
    amd64) rx='(^|/)osquery_[^/]*linux[._-](amd64|x86_64)\.deb$' ;;
    *) die "no osquery package for $(dpkg --print-architecture). See https://osquery.io/downloads/official" ;;
  esac
  say "Downloading osquery from its official GitHub releases (https://github.com/osquery/osquery/releases)"
  # GitHub's API answers only 60 questions an hour per internet address, so a
  # whole class behind one router can be refused. Then osquery's own package
  # archive (the store behind pkg.osquery.io) has the same .deb files.
  url=$(curl -fsSL --retry 2 https://api.github.com/repos/osquery/osquery/releases/latest 2>/dev/null \
        | python3 -c 'import json,re,sys; rx=sys.argv[1]; print(next(a["browser_download_url"] for a in json.load(sys.stdin)["assets"] if re.search(rx,a["name"])))' "$rx" 2>/dev/null) || url=""
  if [[ -z "$url" ]]; then
    say "GitHub did not answer; using osquery's own package archive"
    url=$(curl -fsSL --retry 2 "https://osquery-packages.s3.amazonaws.com/?prefix=deb/osquery_5" \
          | grep -oE '<Key>deb/osquery_[0-9.]+-1\.linux[^<]*\.deb' | sed 's|<Key>||' | grep -E "$rx" | sort -V | tail -1) || url=""
    [[ -z "$url" ]] || url="https://osquery-packages.s3.amazonaws.com/$url"
  fi
  [[ -n "$url" ]] \
    || die "could not find the osquery package. Download the .deb for this computer from https://osquery.io/downloads/official and run: sudo apt install ./<file>.deb"
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' RETURN
  curl -fL --retry 2 -o "$tmp/osquery.deb" "$url" || die "could not download $url. Check the update network and run again."
  apt-get install -y "$tmp/osquery.deb"
  # osqueryd (the always-on service) is not used; Vela asks questions with osqueryi.
  systemctl disable --now osqueryd >/dev/null 2>&1 || true
  say "osquery installed: $(osqueryi --version)"
}

case "$ACTION" in
  install)
    command -v python3 >/dev/null || { apt-get update; apt-get install -y python3; }
    command -v curl >/dev/null || { apt-get update; apt-get install -y curl; }
    install_osquery
    say "Copy Vela to $DEST"
    if [[ "$SRC" != "$DEST" ]]; then mkdir -p "$DEST"; tar -C "$SRC" --exclude=.git -cf - . | tar -C "$DEST" -xf -; fi
    chmod +x "$DEST/scripts/vela-animus.sh" "$DEST/scripts/animus-practice.sh" "$DEST/scripts/vela-watch"
    ln -sf "$DEST/scripts/vela-animus.sh" /usr/local/bin/vela-animus
    ln -sf "$DEST/scripts/animus-practice.sh" /usr/local/bin/vela-practice
    ln -sf "$DEST/scripts/vela-watch" /usr/local/bin/vela-watch
    mkdir -p /etc/vela "$DATA"; chmod 750 "$DATA"
    [[ -f "$ENVF" ]] || cat > "$ENVF" <<EOF
# Vela ANIMUS settings (scripts/vela-animus.sh). Start with: sudo vela-animus start --ack owner-or-consent
VELA_MODE=ANIMUS
VELA_ROLE=sensor
VELA_SENSOR=${NAME:-ep-01}
VELA_STORE_PORT=8040
VELA_STORE_BIND=127.0.0.1
VELA_STORE_URL=http://127.0.0.1:8040/api/ingest
VELA_DATA_DIR=$DATA
VELA_UI_DIR=$DEST/ui
VELA_HOST_INTERVAL=60
VELA_ANIMUS_ACK=
EOF
    chmod 640 "$ENVF"
    [[ -n "$NAME" ]] && put VELA_SENSOR "$NAME"
    cat > /etc/systemd/system/vela-animus-store.service <<UNIT
[Unit]
Description=Vela ANIMUS event store and dashboard
After=network-online.target
[Service]
EnvironmentFile=$ENVF
ExecStart=/usr/bin/python3 $DEST/detego/store/vela_store.py
Restart=always
RestartSec=10
[Install]
WantedBy=multi-user.target
UNIT
    cat > /etc/systemd/system/vela-animus-host.service <<UNIT
[Unit]
Description=Vela ANIMUS host sensor (osquery)
After=vela-animus-store.service
[Service]
EnvironmentFile=$ENVF
ExecStart=/usr/bin/python3 $DEST/detego/host/vela_host.py
Restart=always
RestartSec=30
[Install]
WantedBy=multi-user.target
UNIT
    systemctl daemon-reload
    say "Installed. Not started: Animus starts only after you confirm ownership or consent:"
    echo "   sudo vela-animus start --ack owner-or-consent"
    ;;
  start)
    [[ -f "$ENVF" ]] || die "not installed. Run the install step first."
    [[ "$ACK" == owner-or-consent ]] || die "start needs --ack owner-or-consent. Give it only on a computer you own, or whose owner gave written consent."
    put VELA_ANIMUS_ACK "$ACK"
    [[ -n "$NAME" ]] && put VELA_SENSOR "$NAME"
    if [[ -n "$BIND" ]]; then put VELA_STORE_BIND "$BIND"; fi
    set -a; . "$ENVF"; set +a
    python3 "$DEST/detego/host/vela_host.py" --check || die "the host sensor check failed (see the line above)."
    systemctl enable --now vela-animus-store.service vela-animus-host.service >/dev/null
    systemctl restart vela-animus-store.service vela-animus-host.service
    say "Vela ANIMUS is running as $(setting VELA_SENSOR)."
    say "Dashboard: http://$(setting VELA_STORE_BIND):$(setting VELA_STORE_PORT)/#machine"
    ;;
  status)
    for s in vela-animus-store vela-animus-host; do printf '%-20s %s\n' "$s" "$(systemctl is-active $s 2>/dev/null || true)"; done
    if [[ -f "$ENVF" ]]; then
      say "Name $(setting VELA_SENSOR), dashboard http://$(setting VELA_STORE_BIND):$(setting VELA_STORE_PORT)/#machine"
    else say "Not installed."; fi
    say "osquery: $(command -v osqueryi >/dev/null && osqueryi --version || echo 'not installed')"
    ;;
  stop)
    systemctl disable --now vela-animus-host.service vela-animus-store.service >/dev/null 2>&1 || true
    # Leave a plain endpoint behind (build once, reuse all year): remove any practice changes.
    if [[ -x "$DEST/scripts/animus-practice.sh" ]] && grep -q planted <<<"$("$DEST/scripts/animus-practice.sh" status 2>/dev/null)"; then
      "$DEST/scripts/animus-practice.sh" clean
    fi
    say "Stopped. The baseline is kept in $DATA/host."
    ;;
  reset)
    systemctl disable --now vela-animus-host.service vela-animus-store.service >/dev/null 2>&1 || true
    rm -rf "$DATA/host" "$DATA/vela.sqlite3"*
    say "Stopped and deleted the baseline and stored records. The next start takes a new baseline."
    ;;
  *) die "unknown action $ACTION (install, start, status, stop, reset)" ;;
esac
