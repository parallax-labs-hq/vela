# Real-gear test sheet: backup, honeypot, flood tank, terminal game, RED sandbox (draft)

> **Draft (2026-12-20).** A checklist for one session on the demo cart.
> Each test takes 15 to 30 minutes. The scripts have only run on lab
> copies so far; this sheet is how we find out what real gear does. Work
> top to bottom, tick each line, and send the **Report** lines to chat
> when you finish a test (or the moment something says FAIL).

Five tests, in this order:

> **Device names.** Every Vela device is named for its role, such as vela-01, and
> this sheet uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-vela-01 is 10.44.0.110. Do the same wherever this guide shows a
> name or an address.

| Test | What it proves | Time | Devices |
|---|---|---|---|
| [1. Backup and restore](#test-1-backup-and-restore-vela-01) | Neptune can take over from Jupiter with the class's data | 30 min | Jupiter, Neptune, adm-01, a USB drive |
| [2. Honeypot](#test-2-honeypot-sen-h1) | Every touch on sen-H1 shows on the Vela wall, even if Vela was away | 20 min | sen-H1, Jupiter, adm-01, sen-RT1 |
| [3. Flood tank](#test-3-flood-tank-sw-02) | The MAC flood and Smurf bursts work, stay inside the tank, and stop on time | 30 min | sw-02, ep-04, ep-05, sen-RT1, sen-N1 |
| [4. The Open Door](#test-4-the-open-door-ep-10) | The game runs on ep-10, a school laptop can sign in, no seat can get out, and a backup brings it back | 40 min | Mercurius (ep-10), Jupiter, adm-01, a USB drive |
| [5. RED sandbox](#test-5-the-red-sandboxs-isolation-test) | Nothing gets out of the sandbox, on a Pi 5 and a mini PC | 15 min for each row | sen-N1, a mini PC built as Capitolium |

Addresses: rsw-01 **10.44.0.1**, vela-01
**10.44.0.10**, sen-H1 **10.44.0.45**, sen-RT1 **10.44.0.48**,
adm-01 **10.44.0.51**. Vela's wall: **http://10.44.0.10:8040** from
adm-01.

## Before you start

| Check | Done |
|---|---|
| Jupiter and Neptune were both provisioned as vela-01 ([auto-install USB](auto-install-usb.md), entry **vela-01 Vela server, Arx build**). Neptune is **off** and unplugged from the lab | ☐ |
| Jupiter is on the lab network and the wall shows some events (any scenario or a few minutes of traffic) | ☐ |
| Each device has the newest scripts: on each one, **sudo vela-setup --update** while it is on the update network, then back to the lab | ☐ |
| sen-H1 is built ([Provision sen-H1](provision-sen-h1.md) steps 1 to 3) | ☐ |
| sw-02 (CSS106-5G-1S) is set up once ([Project 5, Set up sw-02 once](../labs/apcyb/project-05-attacks-on-the-wire.md#set-up-sw-02-once-swos-web-page)) and ep-04 and ep-05 are provisioned | ☐ |
| A USB drive (FAT32 or exFAT) for the backup | ☐ |

## Test 1. Backup and restore (vela-01)

Guide: [Back up and restore a lab device](backup-restore-vela-01.md).

**1A. A backup on Jupiter.** ssh to Jupiter from adm-01
(ssh labadmin@10.44.0.10), then:

```
sudo vela-backup
sudo vela-check
```

| You should see | Result |
|---|---|
| Four **OK** lines (Settings, Accounts, Vela's data, the file written) and the file's path in /var/backups/vela | ☐ |
| vela-check: **PASS Nightly backup on (vela-backup.timer)** and **PASS Newest backup 0 h old** | ☐ |

**1B. Mark the data, then copy it to the USB drive.** On the wall, open
any event and add a case or note named **gear-test-1** (so you can find it
on Neptune). Then on Jupiter, with the USB drive plugged in:

```
sudo vela-backup --usb
sudo poweroff
```

Choose a backup password of 12 or more characters. Unplug the USB drive and
Jupiter's lab cable.

| You should see | Result |
|---|---|
| "written, encrypted and read back correctly", then "You can unplug the USB drive now" | ☐ |

**1C. Neptune takes over.** Plug Neptune's lab cable into Jupiter's port,
start it, sign in at its own keyboard and screen (ssh from adm-01 warns
about a changed device until the restore is done), plug in the USB drive:

```
sudo vela-restore --usb --check
sudo vela-restore --usb
```

Type the backup's password, and **yes** when it asks. Start a timer when Jupiter went off.

| You should see | Result |
|---|---|
| --check lists the device, role, build and size, and changes nothing | ☐ |
| Restore: "== 1/4" to "== 4/4", "Vela answers on port 8040", **Done**, then vela-check **READY** | ☐ |
| The wall at http://10.44.0.10:8040 shows the same events and the **gear-test-1** case | ☐ |
| Mode is **TEST** (even if Jupiter was LIVE) | ☐ |
| Jupiter's password signs in on Neptune, and adm-01 connects over ssh with no new host key warning | ☐ |
| sen-N1's new events arrive on Neptune (no change on the sensor) | ☐ |
| Minutes from Jupiter off to Neptune READY: ____ (target: about 5) | ☐ |

**1D. Swap back.** Make a backup on Neptune to the USB drive, power it
off, and restore it onto Jupiter the same way. Leave Neptune off and
unplugged.

**Report:** "Test 1: backup OK/FAIL, restore OK/FAIL, case kept yes/no,
took N minutes", plus any line that said WARN or FAIL.

## Test 2. Honeypot (sen-H1)

Guide: [Provision sen-H1](provision-sen-h1.md).

**2A. Cable and check.** Plug sen-H1's lab port into rsw-01, unplug
its update adapter. From adm-01:

```
ssh -p 2222 labadmin@10.44.0.45
sudo vela-check
```

| You should see | Result |
|---|---|
| **READY**, with "Vela server answers at http://10.44.0.10:8040" | ☐ |
| Fake services listening on 10.44.0.45 ports 21, 22, 23 and 80 (PASS lines) | ☐ |

**2B. Touch it from adm-01.** Open **http://10.44.0.45/** in a
browser and sign in with a made-up name (gear-test) and password. Then in
PowerShell:

```
ssh gear-test@10.44.0.45
```

Type any made-up password twice, then press Ctrl+C.

| You should see on the wall | Result |
|---|---|
| "VELA HONEYPOT: Web page opened on the honeypot" (Medium) | ☐ |
| "VELA HONEYPOT: Web sign-in attempt on the honeypot" with **gear-test** (High) | ☐ |
| An SSH connection alert and an SSH sign-in attempt with **gear-test** | ☐ |
| Each within about 10 seconds of the touch | ☐ |

**2C. A scan from the red-team seat.** On sen-RT1:

```
nmap -sT -p 21,22,23,80 10.44.0.45
```

| You should see | Result |
|---|---|
| nmap shows the four ports open | ☐ |
| Connection alerts on the wall for the scan (T1046) | ☐ |

**2D. Vela away, touches held.** On Jupiter run **sudo systemctl stop
vela**. Open http://10.44.0.45/ again from adm-01 and try one more
sign-in (gear-test-2). Wait one minute, then on Jupiter **sudo systemctl
start vela**.

| You should see | Result |
|---|---|
| On sen-H1, journalctl -u vela-honeypot shows "cannot reach" and then "server reached again" | ☐ |
| The gear-test-2 sign-in appears on the wall after Vela is back | ☐ |

**Report:** "Test 2: READY yes/no, alerts web/ssh/scan yes/no, held
touches arrived yes/no", plus anything odd in the alert names or times.

## Test 3. Flood tank (sw-02)

Mission: [AP Cybersecurity Project 5, Mission D](../labs/apcyb/project-05-attacks-on-the-wire.md#mission-d-flood-tank-3-days).
Tool: [range play flood](../range-tools.md).

**3A. Build the tank.** Cable it with **no** cable to rsw-01 or any
other main-lab device:

| sw-02 port | Device |
|---|---|
| Port 1 | ep-04 |
| Port 2 | ep-05 |
| Port 3 | sen-RT1 |
| Port 5 | sen-N1's capture port |

On ep-04, ep-05 and sen-RT1 (a keyboard on each, or ssh before
you move the cables), join the tank's network:

```
sudo vela-zone 40
```

ep-04 becomes 10.44.40.64, ep-05 10.44.40.65 and sen-RT1
10.44.40.48. On ep-05, let it answer broadcast pings (write down the
first value):

```
sysctl net.ipv4.icmp_echo_ignore_broadcasts
sudo sysctl -w net.ipv4.icmp_echo_ignore_broadcasts=0
```

| You should see | Result |
|---|---|
| ep-04 pings 10.44.40.65 and 10.44.40.2 (sw-02) | ☐ |
| ep-04 cannot ping 10.44.0.10 | ☐ |
| sw-02's **Hosts** tab (http://10.44.40.2 from ep-04's browser) lists 3 to 4 addresses. Count: ____ | ☐ |

**3B. The fence first.** On sen-RT1:

```
sudo vela-play scope cyb-p05
```

Then plug one extra cable from sw-02 port 4 to any free rsw-01 port
(this joins the tank to the main lab on purpose) and run:

```
sudo vela-play flood mac
```

| You should see | Result |
|---|---|
| **STOP: the main lab answered** and no burst | ☐ |

**Unplug the port 4 cable now.**

**3C. MAC flood.**

```
sudo vela-play flood mac
```

Refresh sw-02's Hosts tab during the 20 seconds.

| You should see | Result |
|---|---|
| "Isolated: nothing from the main lab answers", then the burst starts | ☐ |
| The Hosts tab fills with hundreds of addresses. Highest count seen: ____ | ☐ |
| "Burst over after about 20s" (never more than 25) | ☐ |
| A second burst while ep-05 runs **sudo tcpdump -i eth0 -c 20 host 10.44.40.64**: does ep-05 see ep-04's traffic? yes / no | ☐ |
| Port Lock (Mission D step 6), then a third burst: the table stops growing | ☐ |

**3D. Smurf.** Restore **baseline-lab16** on sw-02 first (System tab,
Choose File, Restore Backup), then on sen-RT1:

```
sudo vela-play flood smurf
```

On ep-04 at the same time:

```
sudo tcpdump -i eth0 icmp -c 20
```

| You should see | Result |
|---|---|
| "Smurf: 10 pings a second to 10.44.40.255 as 10.44.40.64" | ☐ |
| ep-04's tcpdump shows echo **replies** from 10.44.40.65 that it never asked for | ☐ |
| On the Vela wall (sen-N1 via sw-02 port 5): the event rate jumps during each burst | ☐ |
| After **sudo sysctl -w net.ipv4.icmp_echo_ignore_broadcasts=1** on ep-05, a new burst brings no replies | ☐ |
| **vela-play log** on sen-RT1 lists every burst, including the stopped one | ☐ |

**3E. Put it back.** On sw-02 restore **baseline-lab16**. On ep-05 set
the sysctl back to the value you wrote down. On ep-04, ep-05 and
sen-RT1 run **sudo vela-zone 0**, and on sen-RT1 also
**sudo vela-play scope off**. Recable
them to the main lab.

**Report:** "Test 3: fence stopped yes/no, MAC table max N, leak seen
yes/no, Port Lock held yes/no, smurf replies yes/no, bursts 20 s yes/no".

## Test 4. The Open Door (ep-10)

Guide: [Put the game on ep-10](../range-tools.md#put-the-game-on-ep-10). Do its
six steps with **3** seats in place of 24.

| You should see | Result |
|---|---|
| Step 1: "Image ready: vela-trials:1 (the terminal game)" | ☐ |
| Step 6: "The seal holds." | ☐ |
| adm-01: http://10.44.0.70:2200 opens the game's page | ☐ |

**Sign in from Windows.** On adm-01, open PowerShell:

```
ssh lock32@10.44.0.70 -p 2221
```

| You should see | Result |
|---|---|
| The password **nothing** works, and the banner and lock 32's message fill the window | ☐ |
| The passwords for locks 32 to 30 are found, and Mercurius shows "3 of 32" for student-01 | ☐ |
| Within a minute, Vela's **Null Society** panel shows the same 3 locks | ☐ |

**After a restart.** On Mercurius:

```
sudo reboot
```

Wait two minutes, then:

```
sudo vela-check
sudo vela-trials
```

| You should see | Result |
|---|---|
| vela-check: "Terminal game: all 3 seats up" | ☐ |
| student-01 still shows "3 of 32" | ☐ |

**A backup and back.** With the USB drive in Mercurius, save it, throw the
game away, and restore:

```
sudo vela-backup --usb
sudo vela-trials students 0
sudo vela-restore --usb
sudo vela-trials
```

| You should see | Result |
|---|---|
| The backup says "Terminal game: its pack, every seat's keys and progress" | ☐ |
| After the restore, student-01 shows "3 of 32" again and the same passwords work | ☐ |

**Report:** the results tables, and any FAIL line.

## Test 5. The RED sandbox's isolation test

Guide: [the RED sandbox](../range-tools.md#vela-sandbox-the-red-sandbox-adr-0006).
Students may use the sandbox only after this passes in all four rows (ADR 0006).

| Device | Installed | "0 failed, 0 skipped" |
|---|---|---|
| Pi 5 (sen-N1) | Online (vela-setup on the update network) | ☐ |
| Pi 5 (sen-N1) | Offline bundle | ☐ |
| Mini PC (Capitolium build) | Online | ☐ |
| Mini PC (Capitolium build) | Offline bundle | ☐ |

On each, run:

```
sudo vela-setup --update
sudo vela-sandbox isolation
sudo vela-sandbox on
sudo vela-sandbox mission scan-ports
sudo vela-sandbox off
```

| You should see | Result |
|---|---|
| Before the test, vela-sandbox on refuses with "locked" | ☐ |
| The mission finds ports 22 and 80 open | ☐ |
| After a restart, vela-check shows the sandbox's fence on and the sandbox off | ☐ |

**Report:** the four rows, and every FAIL or SKIP line.

## Reference

| Item | Value |
|---|---|
| Scripts under test | [vela-backup](../../scripts/vela-backup.sh), [vela-restore](../../scripts/vela-restore.sh), the honeypot role in [vela-setup](../../scripts/vela-setup.sh), [flood play](../../scripts/range/plays/flood.play), [vela-zone](../../scripts/vela-zone.sh) |
| SwOS manual (sw-02) | https://help.mikrotik.com/docs/spaces/SWOS/pages/76414986/CSS106+RB260+series+Manual |
| OpenCanary | https://github.com/thinkst/opencanary |
| nmap | https://nmap.org/book/man.html |
| hping3 (used by the smurf burst) | https://salsa.debian.org/debian/hping3 |
