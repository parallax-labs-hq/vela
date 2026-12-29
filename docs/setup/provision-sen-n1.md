# Provision sen-N1: a Raspberry Pi network sensor

This guide builds **sen-N1**, the network sensor: the box that sees lab
traffic, checks it with an intrusion detection engine and sends the
events to the Vela server. It is built **once** and then serves every Vela
range without reflashing: on its own lab port in the
[reference range](reference-range.md), and on a USB capture adapter
wherever a switch mirrors a port to it. It always starts in **TEST** mode;
a range guide switches it to LIVE with its own sign-off. Allow about an
hour and a half, most of it waiting for the install.

Two scripts do the work:

| Script | What it does |
|---|---|
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | Names the Pi, sets its fixed lab address, readies a USB capture adapter, keeps it from routing between networks, updates it, installs the lab tools and installs Vela's sensor (Docker, Suricata, Vector, the event store) in TEST mode. Safe to run again. |
| [scripts/vela-check.sh](../../scripts/vela-check.sh) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |

**What sen-N1 ends up with**

| Item | Value |
|---|---|
| Name | sen-N1 (px-sen-N1 for a demo device) |
| System | Raspberry Pi OS Lite (64-bit), fully updated |
| Account | **labadmin**, an administrator (sudo), ssh with password |
| Lab port | Ethernet (eth0), IPv4 **10.44.0.21** (px: 10.44.0.121), subnet mask 255.255.255.0, no gateway, no DNS, IPv6 off, no automatic (DHCP) settings |
| Wi-Fi | Used only for the temporary update network; off while a lab runs |
| Capture adapter | Any USB Ethernet adapter comes up with **no address** (profile vela-mirror), ready to capture a mirror port |
| Forwarding | Off: sen-N1 never routes between networks, and Docker never turns forwarding on |
| Tools | curl, ping, dig, netcat, ethtool, tcpdump, nano, Python 3, ssh server |
| Vela | Docker and the Vela sensor stack (sensor, event store, dashboard on port 8040) in **TEST** mode, starting at boot |
| Commands | **sudo vela-setup** (run the setup again) and **sudo vela-check** (check) |

<details>
<summary><b>Choosing the hardware.</b> We use a Raspberry Pi 5 (4 GB) and a USB 3 gigabit Ethernet adapter; any 64-bit Debian-based machine with 4 GB and two wired ports works.</summary>

We use a Raspberry Pi 5 (4 GB) in a [Pi 4GB kit](../pi-kit.md), plus a
USB 3 gigabit Ethernet adapter with a Realtek RTL8153 or ASIX AX88179
chip (both work in Raspberry Pi OS with no driver install). The adapter
is the capture port for a mirrored switch port; buying it now means the
sensor never needs rebuilding when a range adds mirroring. A Pi 5 with
8 GB is the reference sensor (ADR 0001) and 4 GB is being benchmarked
(SPEC Q21). Any 64-bit computer that runs Debian 13 (or Raspberry Pi OS
based on it) with at least 4 GB of memory and a wired Ethernet port
works: steps 1 to 4 are Raspberry Pi specific, and from step 5 on
everything is the same.

Pi 5 cost of the sensor: about 1.5 to 2.5 GB of memory with Suricata's
rules loaded, one to two cores busy while traffic flows, about 4 GB of
disk for software and up to 3 days of logs (rotated daily, 500 MB cap per
file). Keep the Active Cooler fitted: the sensor keeps the CPU busy.

</details>

<details>
<summary><b>Choosing names.</b> sen-N1 to sen-N19 take .21 to .39; a demo device adds px and 100 to its address.</summary>

Network sensors take .21 to .39: sen-N1 is 10.44.0.21, sen-N2 is
10.44.0.22, and so on ([Range builds, section 2](../range-builds.md#2-lab-addresses)).
A demo or model device that shares a network with participant devices
adds the prefix px and 100 to its address, so px-sen-N1 is 10.44.0.121.
Use that name in Raspberry Pi Imager (step 2) and in the setup line
(step 6); the script works out the address from the name.

</details>

<details>
<summary><b>Before you start.</b> adm-01 provisioned, a temporary update network, one Ethernet cable.</summary>

- **adm-01,** provisioned with
  [Provision adm-01](provision-adm-01.md), with Raspberry Pi Imager on it
  (step 2) and a microSD card reader.
- **An update network:** any internet connection the organization controls
  that is not the lab and not a school or district network, such as a
  home or office network, by cable or Wi-Fi ([option A](../closed-lab-updates.md)). sen-N1 joins it
  over Wi-Fi for setup only. The install downloads about 1.5 GB.
- **One Ethernet cable** (Cat 6, 1 to 2 m), for step 8.
- A place to record the password (the organization's password manager or
  sealed record).

</details>

---

## Build the card

### Step 1. Assemble the Pi 4GB kit

Fit the Active Cooler and the case as in
[Pi kits and PCs](../pi-kit.md#pi-kits). Leave the power supply unplugged.

### Step 2. Flash the card with Raspberry Pi Imager

On adm-01, install **Raspberry Pi Imager** 2.0 or later from
https://www.raspberrypi.com/software/ and open it. Put the microSD card in
adm-01's card reader.

1. Click **App Options** (bottom left) and set:
   - **Play sound when finished:** Off
   - **Eject media when finished:** On
   - **Disable warnings:** Off
   - **Content Repository:** Raspberry Pi (default)
   - **Enable anonymous statistics (telemetry):** Off

   Click **Save**.
2. **Device:** **Raspberry Pi 5**. Click **Next**.
3. **OS:** **Raspberry Pi OS (other)**, then **Raspberry Pi OS Lite
   (64-bit)**. Click **Next**.
4. **Storage:** the microSD card. Keep **Exclude system drives** ticked.
   Click **Next**.
5. **Customisation.** Fill in every tab, then click **Next**:

| Tab | Field | Value |
|---|---|---|
| Hostname | Hostname | **sen-N1** (or px-sen-N1) |
| Localisation | Capital city | The organization's capital city (for the United States, **Washington**). This also sets the Wi-Fi country |
| Localisation | Time zone | The organization's time zone (we use **America/Los_Angeles**) |
| Localisation | Keyboard layout | **us** (or the organization's layout) |
| User | Username | **labadmin** (or your own; then use it wherever this guide says labadmin) |
| User | Password, and its confirmation | A strong password. Record it |
| Wi-Fi | Network type | **Secure network** |
| Wi-Fi | SSID | The update network's name |
| Wi-Fi | Password | The update network's password |
| Wi-Fi | Hidden SSID | Unticked (ticked only if the update network is hidden) |
| Remote access | Enable SSH | **On**, with **password authentication** |
| Raspberry Pi Connect | Enable Raspberry Pi Connect | **Off** |
| Interfaces & Features | I2C, SPI, 1-Wire, USB Gadget Mode | **Off** |
| Interfaces & Features | Serial | **Disabled** |

6. **Writing:** check the summary, click **Write**, then **I understand,
   erase and write**. Wait for writing and verifying to finish (about 5
   minutes).
7. **Done:** click **Finish** and take the card out.

**You should see:** the **Done** screen with no error.

<details>
<summary><b>Why these settings.</b> One account, ssh, Wi-Fi for setup only, nothing extra switched on.</summary>

The hostname, account and ssh are the same on every Vela device, so every
guide logs in the same way. Wi-Fi is the temporary update network only:
the setup script never gives Wi-Fi to the lab, and step 9 switches it off.
Raspberry Pi Connect is a remote-access service that would need the
internet; a closed lab has none, and the lab is reached over the lab
cable instead. The hardware interfaces stay off because nothing in a lab
uses them. Raspberry Pi OS 13 applies these settings at first boot with
cloud-init; the setup script switches cloud-init off once it has finished,
so a restart never brings the flashed values back.

</details>

### Step 3. First boot on the update network

1. Put the card in the slot under sen-N1's board. **Do not plug in an
   Ethernet cable yet.**
2. Turn on the update network. Plug in the Pi's power supply.
3. Join adm-01 to the same update network (Wi-Fi).
4. Wait 5 minutes: the first boot applies the settings and restarts once.

**You should see:** sen-N1 listed as a connected device on the update
network (on your router's list of connected devices).

### Step 4. Log in to sen-N1

On adm-01, open **PowerShell** and run:

```
ssh labadmin@sen-N1.local
```

Type **yes** if it asks about a fingerprint, then the password from step 2.

**You should see:** a prompt ending in

```
labadmin@sen-N1:~ $
```

## Set up sen-N1

### Step 5. Get the scripts

In the same window (you are on sen-N1), run:

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -H "Accept: application/vnd.github.raw" -o $s https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts/$s; done
```

It downloads both scripts from the official Vela repository through
GitHub's API, which always serves the newest version (no cached copies).

**You should see:** both files listed when you run:

```
ls vela-*.sh
```

### Step 6. Run the setup script

On the guides site, fill in the options you need and the command updates
to match:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | sen-N1 (required) | The role name. px-sen-N1 for a demo device; sen-N2 for a second sensor |
| **--asset** | Topaz | The name on the device's sticker (see the asset-name tip below). Stored as the pretty hostname; the hostname stays the role name |

```
sudo bash vela-setup.sh --name sen-N1
```

For a demo device, use **--name px-sen-N1** instead. It takes 30 to 45
minutes: the system update, then Docker and the Vela containers.

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, then **Done. sen-N1 is provisioned.** NOTE lines are information,
not errors. The [RED sandbox](../range-tools.md#vela-sandbox-the-red-sandbox-adr-0006)
is installed too, off and locked.

<details>
<summary><b>What the script sets, and how to see it.</b> Every setting, with the command that shows it.</summary>

| Script step | Value | See it with |
|---|---|---|
| 1. Name | sen-N1, also in /etc/hosts; cloud-init switched off once finished | hostname |
| 2. Account | labadmin in the sudo group; ssh server on | groups labadmin |
| 3. Lab address | NetworkManager profile **vela-lab** on eth0: manual 10.44.0.21/24, no gateway, no DNS, IPv6 disabled, starts by itself. No automatic wired profiles (/etc/NetworkManager/conf.d/90-vela-lab.conf); any other wired profile on eth0 removed or stopped | nmcli con show vela-lab |
| 4. Safety | IP forwarding off (/etc/sysctl.d/90-vela-lab.conf). Profile **vela-mirror**: any adapter named eth1 to eth3 or enx... comes up with IPv4 and IPv6 disabled | nmcli con show vela-mirror |
| 5. Update and tools | Full system update; curl, ca-certificates, python3, openssh-server, iputils-ping, bind9-dnsutils, netcat-openbsd, ethtool, tcpdump, nano. Pi 5: RTC battery charging on (dtparam=rtc_bbat_vchg=3000000 in /boot/firmware/config.txt) | apt list --installed |
| 6. Vela | Docker from Debian, Vela in /opt/vela, containers built, service vela starting at boot, settings /etc/vela/vela.env (name sen-N1, TEST mode). Docker set never to turn forwarding on (/etc/docker/daemon.json) | systemctl status vela |
| 7. Record | /etc/vela/lab-role; commands vela-setup, vela-check and vela-hardware; the daily hardware check | cat /etc/vela/lab-role |

</details>

### Step 7. Restart and check

1. Restart sen-N1:

```
sudo reboot
```

2. Wait 1 minute, log in again (step 4) and run:

```
sudo vela-check
```

**You should see:** PASS lines and a last line starting with **READY**.
One WARN is expected now: "Lab cable not connected". The check also
shows **Mode: TEST** and **Vela health ok**. If a WARN says
"First-boot settings (cloud-init) still on", run sudo vela-setup once
more.

## Connect to the lab and check

### Step 8. Plug sen-N1 into adm-01

1. Plug the Ethernet cable into sen-N1's own Ethernet port (not the USB
   adapter) and into adm-01's lab port.
   First time adm-01 goes on a lab cable? Nothing on adm-01 changes:
   its lab address is already saved.
2. In PowerShell on adm-01, type **exit** to leave the Wi-Fi session, then
   log in over the cable:

```
ssh labadmin@10.44.0.21
```

   Type **yes** if it asks about a fingerprint, then the password.

**You should see:** the prompt ending in labadmin@sen-N1:~ $. In Brave
on adm-01, http://10.44.0.21:8040 opens the sensor's own dashboard with
the TEST banner.

### Step 9. Close the update path

1. Turn sen-N1's Wi-Fi off, so it stays off the update network:

```
sudo nmcli radio wifi off
```

2. Run the check again:

```
sudo vela-check
```

**You should see:** **Wi-Fi not connected** and a last line starting with
**READY**. Two WARN lines are expected on a single cable: "Vela server
10.44.0.10 does not answer ping" and "Lab router 10.44.0.1 does not answer
ping".

sen-N1 is ready. To put it away, run sudo poweroff. Run sudo vela-check
whenever sen-N1 joins a range, to confirm nothing has changed.

> **px Hack: Add the RTC battery.** A closed lab has no time server, and
> a Pi 5 forgets the time when it loses power, so alerts can show the
> wrong date. The Pi 5 has a real-time clock built in; plug the official
> rechargeable **Raspberry Pi RTC Battery**
> (https://www.raspberrypi.com/products/rtc-battery/) into the connector
> marked BAT and it keeps time with the power off. The setup script
> already switched on the battery's charging. The Pi sets its clock by
> itself while it is on the update network, and the battery keeps it
> right all year. Worth it on every sensor.

> **px Hack: Asset names on the sticker, role names on the network.**
> Hostnames are always role names (adm-01, ep-01, px-vela-01), so every
> guide, script and dashboard works the same in every lab. A favorite
> name on a sticker (Juno, Topaz) is an **asset name**: it says which
> physical box this is, not what job it does today. Add it to the setup
> line with **-AssetName Juno** (Windows) or **--asset Juno** (Linux) and
> it is stored as the Computer description or the pretty hostname, so the
> sticker and the device still match while the network sees only the
> role. Record both in the gear inventory.

---

## Reference

### Troubleshooting

| Problem | Fix |
|---|---|
| Vela shows **HARDWARE** at the top, or vela-check has a line that starts with **Hardware:** | The line says which part and what to do. See every check: sudo vela-hardware. After the repair, clear the old errors: sudo vela-hardware fixed |
| Step 4: ssh can't find sen-N1.local | Wait 2 more minutes. Still failing: on the update network's list of connected devices, find the Pi's address and use ssh labadmin@ followed by that address |
| Step 4: "REMOTE HOST IDENTIFICATION HAS CHANGED" | The card was reflashed. On adm-01 run ssh-keygen -R sen-N1.local (or -R 10.44.0.21), then log in again |
| Step 5: curl says 403 or "rate limit" | GitHub allows 60 downloads an hour per network. Wait 10 minutes and run it again |
| Step 6: "no internet and no offline bundle" | sen-N1 is not on the update network. Check sudo nmcli radio wifi says enabled and the update network is up, then run it again |
| Step 6 stops during the container build | The update network dropped. Run the setup line again with --update added at the end |
| Check: "Vela does not answer on port 8040" | Wait 2 minutes after a restart, then check again. Still failing: sudo systemctl restart vela, wait 2 minutes |
| Check: "Other profiles can start on eth0" | A DHCP profile is still there. Run sudo vela-setup |
| Check: "Capture adapter ... has an address" | Run sudo vela-setup, then unplug and replug the adapter |
| Check: "Under-voltage" | Use the official 27 W USB-C power supply, and plug the USB adapter into a blue USB 3 port |
| Check: "Clock reads ..." | Set it: sudo date -s "2026-12-14 08:00" with the real time, or fit the RTC battery (px Hack above) |

### The capture adapter

When a range mirrors a switch port to the sensor, plug the USB Ethernet
adapter into one of sen-N1's **blue** USB 3 ports and its cable into the
mirror port. The vela-mirror profile brings it up with no address, so it
only listens. Find its name with:

```
ip -br link
```

It starts with **enx** or is **eth1**. The range guide then sets that
name as Vela's capture port; nothing is reinstalled.

### Renaming, or a second sensor

Run the setup again with the new name; it renames the sensor and moves its
lab address (sen-N2 takes 10.44.0.22):

```
sudo vela-setup --name sen-N2
```

Then restart.

### Updating sen-N1 later

Updates use the update path, never the lab cable: unplug the lab cable,
then run:

```
sudo nmcli radio wifi on
```

```
sudo vela-setup --update
```

```
sudo nmcli radio wifi off
```

The second line updates the system and rebuilds the newest Vela; the
settings in /etc/vela/vela.env (including LIVE mode, if a range set it)
stay as they are. Plug the lab cable back in and run sudo vela-check.

### Why sen-N1 has no gateway and no DNS

The lab network is closed. A gateway on the lab port would make it look
like a way out, and the sensor refuses to capture the port that carries
the default route (hard rule 1). With no gateway, no DNS and no DHCP
profile, the lab port carries only lab traffic.

### Authorization

sen-N1 watches only networks the organization controls, and only in LIVE
mode after the administrator sign-off
([classroom-use.md](../classroom-use.md)). Never plug it into a school or
district wall jack, switch or Wi-Fi.

### Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi Imager documentation: https://www.raspberrypi.com/documentation/computers/imager.html
- Cloud-init on Raspberry Pi OS: https://www.raspberrypi.com/news/cloud-init-on-raspberry-pi-os/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- 27W USB-C power supply: https://www.raspberrypi.com/products/27w-power-supply/
- Raspberry Pi RTC Battery: https://www.raspberrypi.com/products/rtc-battery/
- NetworkManager nmcli: https://networkmanager.dev/docs/api/latest/nmcli.html
- Docker Engine on Debian: https://docs.docker.com/engine/install/debian/
- Suricata documentation: https://docs.suricata.io/
- GitHub API, repository contents: https://docs.github.com/rest/repos/contents
