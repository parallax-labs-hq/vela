# Runbook: bring up sen-N1 and vela-01 (Phase 1)

From a blank Raspberry Pi 5 and a spare PC to a working Vela in **TEST mode**:
Detego (Suricata + Vector + store) on the Pi, Revelo in a browser, and the
class wall on `vela-01`. Then the ADR 0001 benchmarks.

Time: about 45 minutes for the Pi, 1 to 2 hours for `vela-01`, plus benchmark runs.
Commands in `this style` run on the Pi or `vela-01` (Linux) unless marked
**Windows**.

---

## 0. Where you may run what (read this first)

| Place | Network | Allowed |
|---|---|---|
| Your isolated SOHO demo box | Lab network you control, no school uplink | TEST. LIVE only after the classroom-use steps in [classroom-use.md](../classroom-use.md) |
| School or district CS lab (for example CyberPatriot weekend) | **District network** | **TEST only.** Do not plug any Vela device into a district wall jack, switch or Wi-Fi. Bring the SOHO box and keep Vela on it |
| Update network (home or office, cable or Wi-Fi) | Internet for installs only | Installs and updates. **Never LIVE capture on the update network** |

> **Hard rule 1:** LIVE mode monitors only the lab network Parallax Labs
> controls, never the district or school network. In the CS lab, leave
> `VELA_MODE=TEST` and do not set `VELA_LIVE_ACK`. The sensor refuses LIVE
> without it, and refuses any interface that carries the default route
> (the way out to the internet).

TEST mode with `VELA_TEST_SOURCE=files` (the default) uses **no network
interface at all**: Suricata reads synthetic pcap files from a folder. It is
safe anywhere, but in the CS lab, keep the gear on your own box anyway.

Students on district computers should **not** browse to the Pi (that would put
it on the district network). Use a laptop or monitor on the SOHO box.

---

## 1. At home: get the software onto USB (offline bundle)

Do this once, on your Windows PC with internet and Docker Desktop running.
Format the USB drive **exFAT** (big files do not fit on FAT32).

**Windows (PowerShell):**

```powershell
cd C:\Users\tuttl\dev\vela
git pull
powershell -ExecutionPolicy Bypass -File scripts\make-offline-bundle.ps1 -Out E:\vela-bundle
```

- `cd` moves into your copy of the repo.
- `git pull` downloads the latest commits from GitHub.
- The script downloads Docker for the Pi and for `vela-01`, builds the Vela images
  for the Pi's ARM chip (through emulation, so the first build is slow), saves
  ET Open rules, and copies the repo. Replace `E:` with your USB drive letter.

Expect roughly 1.5 to 2.5 GB. If a download fails, check the Docker version at
`download.docker.com/linux/static/stable/aarch64/` and rerun with
`-DockerVersion <version>`.

If you will have the update network instead, you can skip the bundle: the
installer downloads everything (section 3B). Making the bundle anyway is a
good backup.

---

## 2. Flash the Pi

1. Open **Raspberry Pi Imager** on Windows. Device: Raspberry Pi 5.
   OS: **Raspberry Pi OS Lite (64-bit)**. Storage: your microSD or SSD.
2. Click **Edit settings** (the gear):
   - Hostname: `sen-N1`
   - Username `parallax` and a password you will remember (not saved anywhere in the repo)
   - Wireless LAN: your update network, Wi-Fi country US (only for the online install)
   - Time zone and keyboard layout for where you are
   - Services: **Enable SSH** with password authentication
3. Write, put the card in the Pi, plug it into the SOHO switch, power on.
4. From your laptop on the SOHO network: `ssh parallax@sen-N1.local`
   (or plug a keyboard and monitor into the Pi).

**Set the clock if there is no internet.** The Pi has no clock battery by
default, so offline it can boot with the wrong date and alert times will be
wrong:

```bash
date                                         # what the Pi thinks the time is
sudo date -s "2026-12-13 09:00"              # set it (your local time)
```

---

## 3. Install Vela on the Pi

### 3A. Offline (USB bundle)

```bash
lsblk                                        # find the USB drive, e.g. sda1
sudo mkdir -p /mnt/usb && sudo mount /dev/sda1 /mnt/usb
sudo bash /mnt/usb/vela-bundle/vela/scripts/vela-install.sh \
     --role station --name sen-N1 --bundle /mnt/usb/vela-bundle
```

### 3B. Online (update network)

**Unplug the Pi's Ethernet cable first.** If the Pi is also wired to the lab
router, the wired route wins and the install finds no internet. Plug the cable
back in after the install finishes.

```bash
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role station --name sen-N1
```

The Pi builds the Vela images itself, so expect 20 to 30 minutes.

The installer (`scripts/vela-install.sh`) installs Docker, copies Vela to
`/opt/vela`, writes `/etc/vela/vela.env` in **TEST** mode, sets up log
rotation and starts the `vela` service. Rerunning it is safe; it keeps your
`vela.env`.

### 3C. Check it

```bash
sudo systemctl status vela                       # should say active (exited)
sudo vela-compose -f /opt/vela/deploy/station/compose.yaml ps   # 4 containers Up
curl -s localhost:8040/api/health; echo          # "ok": true, events_stored climbing
sudo docker logs vela-vela-sensor-1 | head       # "rules loaded", "TEST mode"
```

Then open `http://sen-N1.local:8040` on a laptop on the SOHO network.
You should see the TEST banner, the story bar walking through scenario 001
(Quiet, Recon, Password guessing, Web attack, Objective) and alerts arriving
every 40 seconds. The **Tour** tab is the admin walkthrough.

If the sensor says "Using Vela teaching rules only", ET Open was not found:
fine for a demo (the 8 teaching rules drive the scenario).

---

## 3D. Starter lab router: MikroTik RB5009UPr+S+IN as `rsw-01`

The RB5009 is one box doing router and switch (`rsw-01`; `rtr-01` + `sw-01`
are for kits that split the jobs). It has no Wi-Fi radios. Get **WinBox** for
Windows from the official page: https://mikrotik.com/download

Ports: ether1 (internet) stays **empty**, so the lab is closed. adm-01 (your
PC) on ether2, sen-N1 on ether3, ep-01 on ether4, vela-01 on ether5.

1. Plug your PC into ether2.
2. In WinBox, open **Neighbors**, pick the RB5009, log in as `admin` with the
   password on the sticker. Set your own password when asked.
3. **New Terminal**, paste this one line:

```
/system identity set name=rsw-01
/ip address set [find interface=bridge] address=10.44.0.1/24 network=10.44.0.0
/ip pool set [find] ranges=10.44.0.200-10.44.0.254
/ip dhcp-server network set [find] address=10.44.0.0/24 gateway="" dns-server=""
/ip dns static set [find name=router.lan] address=10.44.0.1
```

Connect WinBox by the router's MAC address (not IP) so the session survives
the address change. These lines name the router `rsw-01`, move it off
MikroTik's factory range (192.168.88.x, which home MikroTik gear also uses)
to the lab range 10.44.0.0/24, stop handing out a gateway or DNS (so lab
devices keep their own internet (the update network) instead of routing
into a router with no uplink), and move the DHCP pool to .200 to .254 so it
never clashes with the fixed lab addresses (vela-01 .10, sen-N1 .21, adm-01 .51,
ep-01 .61; full plan in [station-builds.md section 2](../station-builds.md#2-lab-addresses)).

**Hardware mirror port: yes.** The RB5009's switch chip (Marvell 88E6393X)
supports port mirroring
([MikroTik switch chip features](https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features/)),
so LIVE capture can later copy lab ports to vela-01's second NIC at no router CPU
cost. TEST mode does not need it; leave mirroring off tonight.

---

## 4. Bring up `vela-01` (the class server)

Any 64-bit PC with 8 GB RAM or more and an SSD (see
[reference-lab.md](../reference-lab.md)).

1. Install **Debian 13** from the offline install USB (see
   [Offline Debian install USB](../offline-debian-usb.md); it needs no network). Hostname `vela-01`. In software
   selection, tick only **SSH server** and **standard system utilities**.
2. Plug it into the SOHO switch. Then install Vela one of two ways.

   **With internet (update network), one line.** `--data` puts Vela's data on a
   second disk; leave it out to use `/var/lib/vela`:

```bash
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role server --name vela-01 --data /srv/vela
```

   **Offline, from the USB bundle:**

```bash
sudo bash /mnt/usb/vela-bundle/vela/scripts/vela-install.sh --role server --name vela-01 --bundle /mnt/usb/vela-bundle --data /srv/vela
```

   The station Pi can use the same one line with `--role station --name sen-N1`.

3. Find its address: `hostname -I`. On **sen-N1**, point the station at it:

```bash
sudo nano /etc/vela/vela.env
#   VELA_FORWARD_URL=http://<vela-01 address>:8040/api/ingest
sudo systemctl restart vela
```

4. Open `http://<vela-01 address>:8040` on the class wall display. The top bar
   says `ARX · CLASS WALL`; sen-N1's alerts and health appear within seconds.
   Add more stations to `VELA_STATIONS` in vela-01's `/etc/vela/vela.env`
   (comma separated) and restart.

Addresses stay on the devices. Never copy them into the repo (data rule).

---

## 5. Benchmarks (ADR 0001)

Run these on the SOHO box, not on a district network. Traffic is synthetic.
Each run prints one row to paste into the ADR 0001 results table; the CSV stays
on the Pi in `/var/lib/vela/bench/`.

Tests 3 and 4 need Zeek, which moved to Phase 2 (ADR 0002). Skip them.

> **Easier (phase-2 branch):** `scripts/bench/vela-bench-run.sh` does every
> step below for you, puts the settings back afterwards, protects the disk and
> cleans up. See [handoffs/phase-2.md](../../handoffs/phase-2.md). The manual
> steps below write logs very fast under the benchmark load (about 1 GB a
> minute at 50 Mbps on a fast PC); watch free space with `df -h` during test 6.

**Test 1: idle (OS + Docker, Vela stopped)**

```bash
sudo systemctl stop vela
sudo /opt/vela/scripts/bench/vela-bench.sh 1      # 10 minutes
```

**Test 2: Suricata + ET Open under replayed traffic.** This uses the isolated
test link (a virtual cable inside the Pi with no address) so Suricata captures
packets the way it would in LIVE, without touching any network:

```bash
sudo /opt/vela/scripts/vela-test-link.sh up
sudo nano /etc/vela/vela.env
#   VELA_TEST_SOURCE=veth
#   VELA_CAPTURE_IFACE=vela-test0
#   VELA_BENCH_LOAD_MB=100      (background traffic, looped)
#   VELA_BENCH_MBPS=50          (raise to 100, 200 to find the limit)
sudo systemctl restart vela
sudo docker logs -f vela-vela-replay-1            # wait for "benchmark load", then Ctrl+C
sudo /opt/vela/scripts/bench/vela-bench.sh 2      # 15 minutes
```

**Test 5: everything + dashboard open.** Same settings as test 2, with the
Wall view open in a browser on the SOHO network. (The sandbox arrives in a
later phase; note that in the row.)

```bash
sudo /opt/vela/scripts/bench/vela-bench.sh 5
```

**Test 6: one class period of logs.** Same settings; the row shows log growth
scaled to 50 minutes.

```bash
sudo /opt/vela/scripts/bench/vela-bench.sh 6      # 50 minutes
```

**Test 7: sustained heat, Active Cooler on.** Raise `VELA_BENCH_MBPS` to the
highest rate that passed test 2, restart, then:

```bash
sudo /opt/vela/scripts/bench/vela-bench.sh 7      # 50 minutes
```

**Pass bar** (ADR 0001): no throttling (`throttled 0x0`), kernel drops under
1%, at least 1.5 GB RAM free. The script prints PASS or what to check.

**Back to normal afterwards:**

```bash
sudo nano /etc/vela/vela.env       # VELA_TEST_SOURCE=files, VELA_CAPTURE_IFACE= (empty), VELA_BENCH_LOAD_MB=0
sudo systemctl restart vela
sudo /opt/vela/scripts/vela-test-link.sh down
```

---

## 6. CyberPatriot weekend plan (5 hours, district CS lab)

Everything stays TEST. Suggested order:

1. Set up the SOHO box (router, switch, Pi, laptop) on a table. No cable to
   the district network. Power on.
2. If the Pi is already installed: open `http://sen-N1.local:8040`. Done.
3. If not: install from the USB bundle (section 3A), about 15 minutes.
4. If `vela-01` is ready: section 4.
5. Show the Tour tab, then the Wall and Analyst views. Try renaming a module
   or a station from the "Rename things" dialog.
6. Benchmarks 1, 2 and 6 fit in the 5 hours if the Pi is in place early.
   The test link never leaves the Pi, so it is fine on the SOHO box in the CS
   lab; just keep the box off the district network.
7. Pack up: `sudo systemctl stop vela`, then power off with `sudo poweroff`.

---

## 7. Troubleshooting

| Symptom | Check |
|---|---|
| Page does not load | `sudo systemctl status vela`; `curl localhost:8040/api/health` on the Pi |
| No alerts | `sudo docker logs vela-vela-sensor-1` and `...-replay-1`; is `COMPOSE_PROFILES=test` in vela.env? |
| `REFUSING:` in the sensor log | Working as designed: the message says which safety check failed |
| Alerts with odd times | Set the clock (section 2) |
| Disk filling | `du -sh /var/log/vela /var/lib/vela`; lower `VELA_RETENTION_HOURS` |
| Docker will not start (offline install) | `journalctl -u docker -n 50` |
| `\r: command not found` | The repo copy has Windows line endings; reclone or rebuild the bundle after `git pull` |

Useful commands:

```bash
sudo systemctl restart vela                                      # apply vela.env changes
sudo vela-compose -f /opt/vela/deploy/station/compose.yaml logs -f --tail 20   # all logs live
sudo vela-compose -f /opt/vela/deploy/station/compose.yaml down                # stop everything
```
