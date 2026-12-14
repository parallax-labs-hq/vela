#!/bin/bash
# animus-practice.sh: make harmless, clearly labeled "suspicious" changes on an
# ANIMUS practice machine (Lab 0C's ep-01) so analysts have something to find,
# then remove them again. Everything it creates is named vela-practice.
#
#   sudo vela-practice plant [account|cron|service|all]   (default all)
#   sudo vela-practice status
#   sudo vela-practice clean
#
# What each change is, and the alert Animus should raise within a minute:
#   account  local account vela-practice, no password, no login shell     T1136 Create Account
#   cron     /etc/cron.d/vela-practice, runs /bin/true every 30 minutes    T1053 Scheduled Task/Job
#   service  vela-practice.service: a tiny web server on 127.0.0.1:8088    T1543 Create or Modify System Process
#            serving an empty folder (this computer only, nothing exposed) + a new listening port
#
# Safety: it changes only this computer, never contacts a network, opens no
# port to other computers, and refuses to run anywhere but a machine set up
# for ANIMUS with the owner's consent (/etc/vela/animus.env). Not RED
# tooling: no exploit, no attack traffic, and "clean" undoes every change.
set -euo pipefail
ACTION="${1:-status}" WHAT="${2:-all}"
ENVF=/etc/vela/animus.env
say() { printf '== %s\n' "$*"; }
die() { printf 'vela-practice: %s\n' "$*" >&2; exit 2; }
[[ $EUID -eq 0 || "$ACTION" == status ]] || die "run with sudo."
grep -qE '^VELA_MODE=ANIMUS$' "$ENVF" 2>/dev/null && grep -qE '^VELA_ANIMUS_ACK=owner-or-consent$' "$ENVF" \
  || die "this is not an ANIMUS practice machine. Install and start Vela ANIMUS first (scripts/vela-animus.sh)."

UNIT=/etc/systemd/system/vela-practice.service CRON=/etc/cron.d/vela-practice

plant_account() {
  if id vela-practice >/dev/null 2>&1; then say "account vela-practice already there"; return; fi
  useradd --no-create-home --shell /usr/sbin/nologin --comment "Vela practice account" vela-practice
  passwd --lock vela-practice >/dev/null
  say "planted: local account vela-practice (locked, no login shell)"
}
plant_cron() {
  printf '# Vela practice change (scripts/animus-practice.sh). Harmless: runs /bin/true.\n*/30 * * * * root /bin/true\n' > "$CRON"
  chmod 644 "$CRON"
  say "planted: scheduled job $CRON"
}
plant_service() {
  mkdir -p /var/lib/vela-practice
  cat > "$UNIT" <<UNITF
[Unit]
Description=Vela practice service (harmless; remove with: sudo vela-practice clean)
[Service]
ExecStart=/usr/bin/python3 -m http.server 8088 --bind 127.0.0.1 --directory /var/lib/vela-practice
User=nobody
[Install]
WantedBy=multi-user.target
UNITF
  systemctl daemon-reload
  systemctl enable --now vela-practice.service >/dev/null 2>&1
  say "planted: service vela-practice, listening on 127.0.0.1:8088 (this computer only)"
}

case "$ACTION" in
  plant)
    case "$WHAT" in
      account) plant_account ;; cron) plant_cron ;; service) plant_service ;;
      all) plant_account; plant_cron; plant_service ;;
      *) die "plant what? account, cron, service or all" ;;
    esac
    say "Watch the This machine view: alerts arrive within one minute." ;;
  status)
    id vela-practice >/dev/null 2>&1 && echo "account  planted" || echo "account  -"
    [[ -f "$CRON" ]] && echo "cron     planted" || echo "cron     -"
    [[ -f "$UNIT" ]] && echo "service  planted ($(systemctl is-active vela-practice 2>/dev/null || true))" || echo "service  -" ;;
  clean)
    systemctl disable --now vela-practice.service >/dev/null 2>&1 || true
    rm -f "$UNIT"; systemctl daemon-reload
    rm -rf /var/lib/vela-practice
    rm -f "$CRON"
    id vela-practice >/dev/null 2>&1 && userdel vela-practice
    say "cleaned: every vela-practice change is gone. Watch for the GONE lines." ;;
  *) die "unknown action $ACTION (plant, status, clean)" ;;
esac
