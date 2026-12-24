#!/bin/sh
# screens.sh: runs inside the Debian installer on the Vela auto-install USB
# and swaps in Vela's own wording (screens.templates) for the few screens
# the installer still shows, so each one says what to pick:
#   sh /cdrom/vela/screens.sh disk "<disk>"  pick-disk.sh, once it chose the
#        disk: "Write the changes to disks?" names it and Yes is highlighted
#   sh /cdrom/vela/screens.sh done           late.sh: "Installation
#        complete: take the USB drive out now", with the device's name
# Only the wording and the highlighted answer change. If anything here
# fails, the installer shows Debian's own screen instead.
# The network and hostname screens keep Debian's wording: the installer
# loads their part from the USB after the earliest hook (preseed/
# early_command) runs, which would undo a change. The network screen is
# answered instead (netcfg/choose_interface auto in preseed-common.cfg).
STAGE=${1:-}
DIR=$(dirname "$0")
log() { logger -t vela-screens "$*" 2>/dev/null; echo "vela-screens: $*" >&2; }

# Load only the named templates from screens.templates: each screen belongs
# to an installer part that is loaded at a different time, and its own
# wording is loaded with it.
load() {
  out=/tmp/vela-screens-$STAGE.templates
  awk -v want=" $* " '
    /^Template: / { keep = index(want, " " $2 " ") > 0 }
    keep' "$DIR/screens.templates" > "$out"
  debconf-loadtemplate vela-screens "$out" 2>/dev/null || { log "could not load $*"; return 1; }
}

[ -f /usr/share/debconf/confmodule ] || exit 0
case "$STAGE" in
  disk)
    # partman/confirm when the disk has partitions that get erased,
    # partman/confirm_nooverwrite when it is blank: same screen title.
    load partman/confirm partman/confirm_nooverwrite || exit 0
    . /usr/share/debconf/confmodule
    for q in partman/confirm partman/confirm_nooverwrite; do
      db_subst $q VELADISK "${2:-the first internal disk}"
      # The disk was chosen by pick-disk.sh, so Yes is the highlighted
      # answer; the screen still stops and names the disk first.
      db_set $q true
      db_fset $q seen false
    done
    log "disk screen explained: ${2:-}" ;;
  done)
    load finish-install/reboot_in_progress || exit 0
    . /usr/share/debconf/confmodule
    host=$(cat /target/etc/hostname 2>/dev/null)
    db_subst finish-install/reboot_in_progress VELAHOST "${host:-the device}"
    # A desktop's graphical sign-in has no room for the Vela message.
    if [ -x /target/usr/sbin/lightdm ]; then
      done_text="The desktop appears before it is finished: your build guide has the line that shows when it is done."
    else
      done_text="It is done when the login screen says: Vela: ${host:-the device} is provisioned."
    fi
    db_subst finish-install/reboot_in_progress VELADONE "$done_text"
    log "last screen explained (${host:-no hostname})" ;;
esac
exit 0
