#!/bin/bash
# vela-zeek: start Zeek only in a way the hard rules allow (same policy as
# vela-sensor, enforced by vela_guard.py). Optional: enable with the "zeek"
# compose profile (COMPOSE_PROFILES=test,zeek in /etc/vela/vela.env).
#
#   TEST + files : read each new synthetic pcap from the inbox (no interface).
#   TEST + veth  : capture the isolated test link vela-test0.
#   LIVE         : capture the lab interface, after the same checks as Suricata.
#
# Logs: JSON, one file per log type, in /var/log/zeek (conn.log, dns.log,
# http.log, ssl.log, ssh.log, notice.log, weird.log). vela-shipper reads them.
set -euo pipefail
LOGS=/var/log/zeek
INBOX="${VELA_PCAP_INBOX:-/var/lib/vela/pcap-inbox}"
SITE=/opt/vela/zeek/vela.zeek
mkdir -p "$LOGS"

decision=$(python3 /opt/vela/vela_guard.py) || exit 2
echo "vela-zeek: $(zeek --version), decision: $decision"

if [[ "$decision" == files ]]; then
  echo "vela-zeek: TEST mode, reading synthetic pcaps from $INBOX (no network capture)"
  SEEN="$LOGS/.seen"; touch "$SEEN"
  WORK=$(mktemp -d)
  while true; do
    # Oldest first; skip files still being written (replay renames into place, but be safe).
    for f in $(ls -1tr "$INBOX"/step-*.pcap 2>/dev/null); do
      name=$(basename "$f")
      grep -qxF "$name" "$SEEN" && continue
      rm -f "$WORK"/*.log
      (cd "$WORK" && zeek -C -r "$f" "$SITE" >/dev/null 2>&1) || echo "vela-zeek: could not read $name" >&2
      for log in "$WORK"/*.log; do [[ -e "$log" ]] && cat "$log" >> "$LOGS/$(basename "$log")"; done
      echo "$name" >> "$SEEN"
    done
    tail -n 500 "$SEEN" > "$SEEN.tmp" && mv "$SEEN.tmp" "$SEEN"
    sleep 2
  done
fi

IF="${decision#iface }"
echo "vela-zeek: capturing $IF"
cd "$LOGS"
exec zeek -C -i "$IF" "$SITE"
