#!/bin/bash
# vela-hunt.sh: build the command-line scavenger hunt on an endpoint (ep-02),
# and remove it. Installed by vela-setup as the command vela-hunt. It is the
# range tool for Campaign 10 (Read the wire), Phase 2: students move through a
# server's folders with cd, ls and cat, and collect a file over sftp. Guide:
# docs/range-tools.md; the clue layout is public in the campaign's range pack.
#
#   sudo vela-hunt build     make the analyst account and the clue folders
#   sudo vela-hunt remove    delete the account (and its home) and the folders
#   vela-hunt status         is the hunt built, and who owns it
#
# build prints a one-time random password for the analyst account: write it on
# the board for this phase, then wipe it. The password is a key, so it is made
# here and never stored in the repo. Everything the hunt holds is made up.
# Status: written 2026-12-22, NOT yet run on lab gear.
set -euo pipefail

ROLEFILE=/etc/vela/lab-role
H=/home/analyst
die()  { printf 'vela-hunt: %s\n' "$*" >&2; exit 1; }
ok()   { printf '  OK    %s\n' "$*"; }
note() { printf '  NOTE  %s\n' "$*"; }
recorded() { [[ -r "$ROLEFILE" ]] && grep -E "^$1=" "$ROLEFILE" | tail -1 | cut -d= -f2- || true; }

CMD="${1:-}"
case "$CMD" in
  build)
    [[ $EUID -eq 0 ]] || die "run with sudo (sudo vela-hunt build)."
    [[ "$(recorded ROLE)" == endpoint ]] || die "the hunt is built on an endpoint (ep-02); this is $(recorded NAME), role $(recorded ROLE)."
    id analyst >/dev/null 2>&1 || useradd -m -c "analyst (vela-lab)" -s /bin/bash analyst
    # A one-time password, printed once. Not stored anywhere else.
    PW="$(head -c 256 /dev/urandom | tr -dc 'a-z' | cut -c1-5)-$(head -c 256 /dev/urandom | tr -dc 'a-z' | cut -c1-5)-$((RANDOM % 90 + 10))"
    echo "analyst:$PW" | chpasswd
    mkdir -p "$H/cases/2027" "$H/evidence" "$H/reports" \
      /srv/hunt/archive/day-shift /srv/hunt/archive/swing-shift /srv/hunt/archive/night-shift
    echo "Nothing here. Wrong shift." > /srv/hunt/archive/day-shift/note.txt
    echo "Nothing here. Wrong shift." > /srv/hunt/archive/swing-shift/note.txt
    echo "The next clue is two folders down, in cases/2027. Afterward, come back up one level at a time with cd .. and say where you are. Fact: the case number is GG-0412" > "$H/.clue-1"
    echo "The next clue is outside your home, under /srv/hunt/archive. Start from the top (cd /). Fact: the store went quiet at 14:05" > "$H/cases/2027/clue-2.txt"
    echo "Three shift folders are here. The next clue is in the one changed most recently. List them newest first with an ls option you have not used yet: find it in man ls." > /srv/hunt/archive/clue-3.txt
    echo "Go home (cd ~) and look in evidence/. Collect the file named in the last clue with sftp." > /srv/hunt/archive/night-shift/clue-4.txt
    echo "Collect evidence-GG-0412.txt with get, then put your hunt-report.txt into ~/reports." > "$H/evidence/clue-5.txt"
    printf "Case GG-0412 (made up). 14:05 the G&G Shop stopped answering. 14:15 it came back.\n" > "$H/evidence/evidence-GG-0412.txt"
    chown -R analyst:analyst "$H"
    # night-shift must be the most recently changed of the three (the clue).
    touch -d "3 days ago" /srv/hunt/archive/day-shift
    touch -d "2 days ago" /srv/hunt/archive/swing-shift
    touch /srv/hunt/archive/night-shift
    chmod -R a+rX /srv/hunt
    # Students collect the file over sftp, so the ssh server must be running.
    systemctl is-active --quiet ssh 2>/dev/null || note "ssh is not running: sftp needs it (sudo systemctl enable --now ssh)."
    ok "Hunt built: account analyst, clues under ~analyst and /srv/hunt, evidence-GG-0412.txt to collect over sftp"
    echo ""
    echo "analyst password for this phase: $PW"
    echo "(Write it on the board for the class, then wipe it. Remove the hunt after the campaign: sudo vela-hunt remove)"
    ;;
  remove)
    [[ $EUID -eq 0 ]] || die "run with sudo (sudo vela-hunt remove)."
    if id analyst >/dev/null 2>&1; then
      getent passwd analyst | grep -q 'vela-lab' || note "the analyst account is not tagged vela-lab; removing it anyway as the hunt owner."
      pkill -u analyst 2>/dev/null || true
      userdel -r analyst >/dev/null 2>&1 && ok "Removed the analyst account and its home" || note "could not remove the analyst account"
    else
      note "no analyst account to remove"
    fi
    rm -rf /srv/hunt && ok "Removed /srv/hunt" || true
    ;;
  status)
    if id analyst >/dev/null 2>&1 && [[ -d /srv/hunt ]]; then
      echo "Hunt built: analyst account present, /srv/hunt in place."
      echo "  newest shift folder (the clue-3 answer): $(ls -1t /srv/hunt/archive 2>/dev/null | grep -- -shift | head -1)"
    else
      echo "Hunt not built. Build it: sudo vela-hunt build"
    fi
    ;;
  -h|--help|"") sed -n 2,18p "$0" ;;
  *) die "unknown command $CMD (build, remove or status; see --help)." ;;
esac
