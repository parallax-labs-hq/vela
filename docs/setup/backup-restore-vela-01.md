# Back up and restore a lab device (draft)

> **Draft (2026-12-25).** Tested on virtual machines, including full
> rebuilds and USB drives; not yet run on lab hardware. Report anything that
> differs.

Save a device to a USB drive with one command. After a rebuild, one command
puts it back: settings, accounts, passwords and everything students found.

> **Device names.** Every Vela device is named for its role, such as vela-01, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-vela-01 is 10.44.0.110. Do the same wherever this guide shows a
> name or an address.

| Command | What it does |
|---|---|
| **sudo vela-backup --usb** | Saves this device to the USB drive, locked with a password |
| **sudo vela-restore --usb** | Puts this device's newest backup back |

They work on every device built with vela-setup: vela-01, sensors, endpoints,
ops workstations, srv-01, the honeypot and the red-team workstation. They do
**not** cover adm-01 (Windows) or the MikroTik gear; rebuild those from their
own guides.

vela-01 also backs itself up every night at 02:30, but onto its own disk. A
rebuild erases that disk, so only the USB copy survives one.

## Make a backup

**You need:** a USB drive formatted as exFAT or FAT32. Files already on it
stay. The install USB does not work for this.

**1.** Plug the USB drive into the device.

**2.** Debian:

```
sudo vela-backup --usb
```

**3.** Type a password for the backup, twice: 12 or more characters. Four
random words work well.

> **Write the password down and keep it away from the drive.** Without it
> nobody can open the backup, not even you.

**You should see** a few OK lines, ending with:

```
   OK    ... written, encrypted and read back correctly

Done: vela-backup-vela-01-20261225T0230Z.tar.gz.gpg
You can unplug the USB drive now.
```

One drive can hold every device. It keeps the newest 7 backups of each.

**It says "unknown option --usb" or "command not found"?** The device was
built before this command existed. Unplug its lab cable, plug in the USB
adapter for the update network and run:

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo bash vela-setup.sh --update
```

   On **sen-RT1**, run this one instead. Its guard blocks downloads:

```
sudo systemctl stop vela-rt-guard; for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo systemctl start vela-rt-guard; sudo bash vela-setup.sh --update
```

Then unplug the adapter, plug the lab cable back in and start at step 1.

## Restore after a rebuild

**1.** Build the device again with its own guide, using the **same name** as
before (such as vela-01).

**2.** Plug in the USB drive.

**3.** Sign in at the device's own keyboard and screen. (Until the restore is
done, ssh from adm-01 warns that the device changed.) Then:

```
sudo vela-restore --usb
```

**4.** Type the backup's password, then type **yes**.

**You should see** "== 1/4" to "== 4/4", then vela-check ending in **READY**,
then **Done**.

**5.** Your passwords are now the ones from the day of the backup. Leave this
window open, open a second one and sign in to make sure it works.

Read any **NOTE** lines. They say what still needs you, such as an option the
old device was built with.

## Move to the standby server

Our cart has two servers built the same way, both named vela-01.
**Jupiter** is live. **Neptune** is the standby and stays off, because two
devices with one address would clash.

**1.** On Jupiter, with the USB drive plugged in:

```
sudo vela-backup --usb
```

**2.** Shut Jupiter down and unplug its lab cable:

```
sudo poweroff
```

**3.** Plug the lab cable into Neptune and start it.

**4.** Plug the USB drive into Neptune, sign in at its own keyboard and
screen, and run:

```
sudo vela-restore --usb
```

Sensors need no change: Neptune now has Jupiter's settings and the same
address. Allow about 5 minutes. To go back, do the same the other way round.

## If something goes wrong

| It says | Do this |
|---|---|
| no USB drive found | Wait a few seconds and try again. Still nothing: format the drive as exFAT on a Windows PC (this erases it) |
| More than one USB drive is plugged in | Unplug the others, or add the name it shows, such as --usb /dev/sdb1 |
| That password does not open it | Try again. A forgotten password cannot be recovered |
| does not match its checksum file | That copy is damaged. Use an older backup or another drive |
| the file reads back wrong | The USB drive is failing. Use another one |
| no backup of ... on the USB drive | The device's name is different from before. Build it again with the old name, or add --from and the old name |
| gpg is missing | Put the device on the update network and run sudo vela-setup |

**To undo a restore**, run the **To undo** line it printed at the end. Accounts
and files that the restore added stay.

## Reference

### What a backup holds

| Held | Not held |
|---|---|
| Vela's settings (/etc/vela), your lab DNS names, the switch read key | Debian, Docker and the Vela code (the build guide puts them back) |
| Accounts on the device: names, passwords (as hashes), groups, ssh keys | Files in home folders |
| The device's ssh identity, so adm-01 connects without a warning | Network settings (vela-setup sets them from the name) |
| Events, cases, notes, kept captures, dashboard sign-ins, the play pack | Raw sensor logs, the ANIMUS baseline |
| On ep-10: every store's solved challenges, and The Open Door with every student's keys and progress | Store shopping (accounts, baskets, reviews), DVWA's database |
| On vela-01: CTFd's accounts, teams, scores and challenges | |

### What a restore never does

- **It never turns on LIVE or ANIMUS.** A server that was in LIVE comes back in
  TEST. LIVE needs its own sign-off each time.
- **It never loads an attack scope** on the red-team workstation, and it never
  touches the red-team guard.
- **It never starts reading switches.** The key comes back; you turn the
  reader on again.
- **It never changes** the device's name, address or lab port.
- **It never mixes roles.** A server's backup goes only onto a server of the
  same build.
- **Student accounts come back with their limits** (no sudo, no ssh), or not
  at all.

### Keeping the drive safe

The USB copy is encrypted (AES-256, with gpg), so a lost drive does not give
away the lab's passwords. It is as strong as the password you chose. Keep the
drive locked up anyway: it holds student sign-ins and class data. The nightly
copies in /var/backups/vela are not encrypted. They stay on vela-01's own
disk, where only an administrator can read them.

### More commands

| Command | What it does |
|---|---|
| sudo vela-backup | Saves to /var/backups/vela on this device |
| sudo vela-backup --usb --list | Lists the backups on the USB drive |
| sudo vela-restore --usb --check | Opens the backup and says what it holds; changes nothing |
| sudo vela-restore --usb --from ep-01 | Uses another device's backup (same role). This device keeps its own name and ssh identity |
| sudo vela-restore --usb --no-accounts | Leaves this device's accounts and passwords as they are |
| sudo vela-restore FILE | Restores one file, such as a nightly backup |

| Item | Value |
|---|---|
| Backup file | vela-backups/vela-backup-(name)-(UTC time).tar.gz.gpg, with a .sha256 file next to it |
| Undo copy | /var/backups/vela/before-restore-(time).tar.gz, one for each restore |
| Nightly backup (vela-01) | vela-backup.timer, 02:30, newest 7 kept; vela-check warns when the newest is over 48 hours old |
| Older backups | .tar.gz files made before 2026-12-25 still restore; they hold no accounts |
| Cost on a Pi 5 | One CPU core for a few seconds up to a few minutes, under 100 MB of memory |

Scripts: [vela-backup.sh](../../scripts/vela-backup.sh),
[vela-restore.sh](../../scripts/vela-restore.sh),
[vela-usb.sh](../../scripts/vela-usb.sh). Encryption:
[GnuPG](https://gnupg.org/documentation/).
