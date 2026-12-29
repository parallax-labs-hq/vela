# Provision ep-01: a Raspberry Pi endpoint

This guide builds **ep-01**, the endpoint: the ordinary computer that
analysts watch. It is built **once** and then serves every Vela range
and every lab without reflashing: as the watched machine on the
[reference range](reference-range.md), and as the suspect machine in
[Animus](animus-endpoint.md). Allow about an hour, most of it waiting for
updates.

Two scripts do the work:

| Script | What it does |
|---|---|
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | Names the Pi, sets its fixed lab address, keeps it from routing between networks, updates it, installs the lab tools and installs osquery and Vela's ANIMUS software (not started). Safe to run again. |
| [scripts/vela-check.sh](../../scripts/vela-check.sh) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |

**What ep-01 ends up with**

| Item | Value |
|---|---|
| Name | ep-01 (px-ep-01 for a demo device) |
| System | Raspberry Pi OS Lite (64-bit), fully updated |
| Account | **labadmin**, an administrator (sudo), ssh with password |
| Lab port | Ethernet (eth0), IPv4 **10.44.0.61** (px: 10.44.0.161), subnet mask 255.255.255.0, no gateway, no DNS, IPv6 off, no automatic (DHCP) settings |
| Wi-Fi | Used only for the temporary update network; off while a lab runs |
| Forwarding | Off: ep-01 never routes between networks |
| Tools | curl, ping, tracepath, dig, netcat, ethtool, nano, Python 3, ssh server; tcpdump (capture in the terminal) and iperf3 (speed tests against the practice target ep-10) |
| Animus | osquery and Vela ANIMUS installed and **stopped**; a lab starts it with its own confirmation |
| Commands | **sudo vela-setup** (run the setup again) and **sudo vela-check** (check) |

<details>
<summary><b>Choosing the hardware.</b> We use a Raspberry Pi 5 (4 GB); any 64-bit Debian-based machine with 4 GB and a wired port works.</summary>

We use a Raspberry Pi 5 (4 GB) in a
[Pi 4GB kit](../pi-kit.md). Endpoints are sized for the heaviest service a
lab will ever run on them, not the first one, so one build lasts the year.
Any 64-bit computer that runs Debian 13 (or Raspberry Pi OS based on it)
with at least 4 GB of memory and a wired Ethernet port works: steps 1 to 4
are Raspberry Pi specific, and from step 5 on everything is the same.

</details>

<details>
<summary><b>Choosing names.</b> ep-01 to ep-29 take .61 to .89; a demo device adds px and 100 to its address.</summary>

Endpoints take .61 to .89: ep-01 is 10.44.0.61, ep-02 is 10.44.0.62, and
so on ([Range builds, section 2](../range-builds.md#2-lab-addresses)).
A demo or model device that shares a network with participant devices
adds the prefix px and 100 to its address, so px-ep-01 is 10.44.0.161.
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
  home or office network, by cable or Wi-Fi ([option A](../closed-lab-updates.md)). ep-01 joins it over
  Wi-Fi for setup only.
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
| Hostname | Hostname | **ep-01** (or px-ep-01) |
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

1. Put the card in the slot under ep-01's board. **Do not plug in an
   Ethernet cable yet.**
2. Turn on the update network. Plug in the Pi's power supply.
3. Join adm-01 to the same update network (Wi-Fi).
4. Wait 5 minutes: the first boot applies the settings and restarts once.

**You should see:** ep-01 listed as a connected device on the update
network (on your router's list of connected devices).

### Step 4. Log in to ep-01

On adm-01, open **PowerShell** and run:

```
ssh labadmin@ep-01.local
```

Type **yes** if it asks about a fingerprint, then the password from step 2.

**You should see:** a prompt ending in

```
labadmin@ep-01:~ $
```

## Set up ep-01

### Step 5. Get the scripts

In the same window (you are on ep-01), run:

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
| **--name** | ep-01 (required) | The role name. px-ep-01 for a demo device; ep-02 for a second endpoint |
| **--asset** | Topaz | The name on the device's sticker (see the asset-name tip below). Stored as the pretty hostname; the hostname stays the role name |
| **--clamav** | nothing | ep-02 only: adds the ClamAV scanner for AP Networking Campaign 3 |
| **--media** | nothing | ep-02 only: adds file sharing, switched off, and sample media for AP Networking Campaign 5 |

```
sudo bash vela-setup.sh --name ep-01
```

For a demo device, use **--name px-ep-01** instead. It takes 10 to 20
minutes, most of it the system update.

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, then **Done. ep-01 is provisioned.** NOTE lines are information,
not errors.

<details>
<summary><b>What the script sets, and how to see it.</b> Every setting, with the command that shows it.</summary>

| Script step | Value | See it with |
|---|---|---|
| 1. Name | ep-01, also in /etc/hosts; cloud-init switched off once finished | hostname |
| 2. Account | labadmin in the sudo group; ssh server on | groups labadmin |
| 3. Lab address | NetworkManager profile **vela-lab** on eth0: manual 10.44.0.61/24, no gateway, no DNS, IPv6 disabled, starts by itself. No automatic wired profiles (/etc/NetworkManager/conf.d/90-vela-lab.conf); any other wired profile on eth0 removed or stopped | nmcli con show vela-lab |
| 4. Safety | IP forwarding off (/etc/sysctl.d/90-vela-lab.conf) | sysctl net.ipv4.ip_forward |
| 5. Update and tools | Full system update; curl, ca-certificates, python3, openssh-server, iputils-ping, bind9-dnsutils, netcat-openbsd, ethtool, nano, tcpdump, iperf3, iputils-tracepath, iputils-arping, smbclient (Debian's own iperf3 server stays off). Pi 5: RTC battery charging on (dtparam=rtc_bbat_vchg=3000000 in /boot/firmware/config.txt) | apt list --installed |
| 6. Animus | osquery from its official GitHub releases, Vela in /opt/vela, services vela-animus-store and vela-animus-host installed and **off**, settings /etc/vela/animus.env (name ep-01, dashboard address 10.44.0.61) | sudo vela-animus status |
| 7. Record | /etc/vela/lab-role; commands vela-setup, vela-check and vela-hardware; the daily hardware check | cat /etc/vela/lab-role |

</details>

### Step 7. Restart and check

1. Restart ep-01:

```
sudo reboot
```

2. Wait 1 minute, log in again (step 4) and run:

```
sudo vela-check
```

**You should see:** PASS lines and a last line starting with **READY**.
One WARN is expected now: "Lab cable not connected". If a WARN says
"First-boot settings (cloud-init) still on", run sudo vela-setup once
more.

## Connect to the lab and check

### Step 8. Plug ep-01 into adm-01

1. Plug the Ethernet cable into ep-01 and into adm-01's lab port.
   First time adm-01 goes on a lab cable? Nothing on adm-01 changes:
   its lab address is already saved.
2. In PowerShell on adm-01, type **exit** to leave the Wi-Fi session, then
   log in over the cable:

```
ssh labadmin@10.44.0.61
```

   Type **yes** if it asks about a fingerprint, then the password.

**You should see:** the prompt ending in labadmin@ep-01:~ $.

### Step 9. Close the update path

1. Turn ep-01's Wi-Fi off, so it stays off the update network:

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

ep-01 is ready. To put it away, run sudo poweroff. Run sudo vela-check
whenever ep-01 joins a range, to confirm nothing has changed.

> **px Hack: Label the Pi and its card.** Put the role name (ep-01) on
> the case lid and on a small sticker on the microSD card's edge. Pi kits
> look identical on a cart, and a card in the wrong Pi still boots as the
> name on the card, not the name on the case. Label the cable end too:
> a cable tagged ep-01 goes in the port marked ep-01 on rsw-01.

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
| Step 4: ssh can't find ep-01.local | Wait 2 more minutes. Still failing: on the update network's list of connected devices, find the Pi's address and use ssh labadmin@ followed by that address |
| Step 4: "REMOTE HOST IDENTIFICATION HAS CHANGED" | The card was reflashed. On adm-01 run ssh-keygen -R ep-01.local (or -R 10.44.0.61), then log in again |
| Step 5: curl says 403 or "rate limit" | GitHub allows 60 downloads an hour per network. Wait 10 minutes and run it again |
| Step 6: "no internet and no offline bundle" | ep-01 is not on the update network. Check sudo nmcli radio wifi says enabled and the update network is up, then run it again |
| Step 6: "could not find the osquery package" | GitHub could not be reached for a moment. Run the setup line again; it skips what is done |
| Step 8: ssh to 10.44.0.61 times out | Run sudo vela-check on ep-01 (keyboard and screen, or over Wi-Fi): its "Lab port" lines name the problem. Check adm-01 shows 10.44.0.51 on its Ethernet |
| Check: "Other profiles can start on eth0" | A DHCP profile is still there. Run sudo vela-setup |
| Check: "Extra addresses on eth0" | An old DHCP address is still on the port. Run sudo vela-setup, then unplug and replug the cable |
| Check: "Under-voltage" | Use the official 27 W USB-C power supply; phone chargers are too weak for a Pi 5 |
| Check: "Clock reads ..." | A closed lab has no time source. Set it: sudo date -s "2026-12-14 08:00" with the real time |

### Renaming, or a second endpoint

Run the setup again with the new name; it renames ep-01 and moves its lab
address (ep-02 takes 10.44.0.62):

```
sudo vela-setup --name ep-02
```

Then restart. A second endpoint is a second card and Pi built with this
guide and the name ep-02.

### Updating ep-01 later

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

The second line updates the system and reinstalls the newest Vela; its
settings and any Animus baseline stay. Plug the lab cable back in and run
sudo vela-check. If Animus has been started on ep-01, expect alerts after
an update (new files and services), or reset its baseline as the
[Animus guide](animus-endpoint.md) shows.

### Why ep-01 has no gateway and no DNS

The lab network is closed. A gateway or DNS server on the lab port would
tell ep-01 to send internet traffic into the lab, where there is none, and
would make the lab look like a way out. With neither, ep-01 reaches only
lab addresses over the cable. The setup also removes the automatic
"Wired connection" profile, which would ask the lab for a DHCP address
whenever the vela-lab profile is not active.

### Authorization

ep-01 is a computer the organization owns, built to be watched. Never
plug it into a school or district wall jack, switch or Wi-Fi. Classroom
use follows [classroom-use.md](../classroom-use.md).

### Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi Imager documentation: https://www.raspberrypi.com/documentation/computers/imager.html
- Cloud-init on Raspberry Pi OS: https://www.raspberrypi.com/news/cloud-init-on-raspberry-pi-os/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- 27W USB-C power supply: https://www.raspberrypi.com/products/27w-power-supply/
- NetworkManager nmcli: https://networkmanager.dev/docs/api/latest/nmcli.html
- osquery: https://osquery.io/
- osquery releases on GitHub: https://github.com/osquery/osquery/releases
- GitHub API, repository contents: https://docs.github.com/rest/repos/contents
