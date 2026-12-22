# Back up and restore vela-01 (draft)

> **Draft (2026-12-19).** The scripts were tested on a lab copy (a backup
> made while Vela was writing, restored onto a second server); not yet run
> on lab hardware. Report anything that differs.

vela-01 holds the lab's settings and everything students found: events,
cases, notes and kept captures. Two commands keep that safe, so a standby
server can take over in minutes, or the same box can come back after a
rebuild:

| Command | What it does |
|---|---|
| **sudo vela-backup** | Saves vela-01's settings (/etc/vela) and Vela's store to one file, while Vela keeps running. A nightly copy runs by itself at 02:30 into /var/backups/vela (the newest 7 are kept) |
| **sudo vela-restore FILE** | Puts a backup onto this server: checks the file, saves this server's own settings first (undo), restores, starts Vela in TEST mode and runs vela-check |

Both are installed by [vela-setup](provision-vela-01.md) on every vela-01
(Arx and Capitolium builds). Scripts:
[scripts/vela-backup.sh](../../scripts/vela-backup.sh),
[scripts/vela-restore.sh](../../scripts/vela-restore.sh).

## The standby server

Our cart has two servers with the same role:

| Asset | Job | State |
|---|---|---|
| **Jupiter** (HP G6) | px-vela-01, the live server | On the lab network |
| **Neptune** (HP G4) | px-vela-01, the standby | Provisioned the same way, then kept **off** and off the network |

Both are provisioned as px-vela-01 (the [auto-install USB](auto-install-usb.md)
entry **vela-01 Vela server, Arx build**). Only one is ever on the lab
network: two devices with the same name and address would clash.

## Make a backup

On vela-01:

```
sudo vela-backup
```

**You should see:** three OK lines (settings, store, the file written)
and **Done:** with the file's path, such as
/var/backups/vela/vela-backup-px-vela-01-20261219T0230Z.tar.gz.

To put it on a USB drive (FAT32 or exFAT is fine), plug the drive in and:

```
lsblk -o NAME,SIZE,LABEL,MOUNTPOINT
sudo mount /dev/sdX1 /mnt
sudo vela-backup --to /mnt
sudo umount /mnt
```

Use the drive's name from the lsblk list in place of sdX1. **sudo
vela-backup --list --to /mnt** lists the backups on the drive.

## Restore onto the standby (Neptune takes over)

1. Make a fresh backup on Jupiter onto the USB drive (above), then shut
   Jupiter down (**sudo poweroff**) and unplug its lab cable.
2. Plug Neptune's lab cable into the same port Jupiter used and start it.
3. On Neptune, plug in the USB drive and run:

```
sudo mount /dev/sdX1 /mnt
sudo vela-restore --check /mnt/vela-backup-px-vela-01-<time>.tar.gz
sudo vela-restore /mnt/vela-backup-px-vela-01-<time>.tar.gz
```

The first line only reads the backup and says what it holds. The second
asks you to type **yes**, then restores.

**You should see:** four sections ("== 1/4" to "== 4/4"), "Vela answers
on port 8040", **Done**, and then vela-check ending in **READY**.
Sensors keep sending to 10.44.0.110 and need no change, because Neptune
now has Jupiter's name and address.

Allow about 5 minutes from Jupiter off to Neptune ready. When Jupiter is
fixed, do the same the other way round.

## What a backup holds

| Held | Not held (vela-setup puts it back) |
|---|---|
| /etc/vela: settings (vela.env), the role record, your lab DNS names | Docker and the Vela code |
| Vela's store: events, cases, notes, scenario runs, kept captures, the lookup database | Raw sensor logs (they rotate away in days anyway) |
| A manifest: device, role, build, mode, when | |

## Safety rules the restore keeps

- **Same role only.** A server backup goes onto a server provisioned the
  same way (same build). A sensor or endpoint refuses it.
- **This device's own hardware settings stay:** its lab port, its asset
  name and its data folder.
- **Always TEST.** A server restored from a LIVE backup starts in TEST
  mode. LIVE needs its own sign-off on every device; switch it the usual
  way.
- **Undo.** Before changing anything, this server's own settings and store
  are saved to /var/backups/vela/before-restore-<time>.tar.gz. To undo:
  **sudo tar -C / -xzf** that file, then **sudo systemctl restart vela**.
- **A damaged copy is refused** when its .sha256 file is next to it (vela-backup
  always writes one; copy both).

## Reference

| Item | Value |
|---|---|
| Nightly backup | vela-backup.timer, 02:30 (within 10 minutes), catches up after a power-off; into /var/backups/vela, newest 7 kept |
| vela-check | Warns when the newest backup is older than 48 hours, or when the timer is off |
| Backup file | vela-backup-<name>-<UTC time>.tar.gz plus .sha256; readable by root only (it holds the lab's settings) |
| Size | A few MB to a few hundred MB, mostly the event database |
