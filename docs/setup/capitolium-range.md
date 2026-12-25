# Build a Capitolium range

The fastest way to see Vela working: **one Raspberry Pi runs the whole
stack**, and you watch it from your own PC's web browser. Vela on one box
is called a **Capitolium build** (it was the Minerva build until 2026-12-22);
this guide builds one on a Pi. Allow about
an hour, most of it waiting for the setup script.

> **Honest note.** This is Vela squeezed into one box. The sensor, the event
> store and the dashboard all share one Pi, and it watches a recorded
> practice attack (**TEST** mode), not a real network. That is perfect for
> learning the dashboard. Real deployments give each job its own box.

**Devices**

| Device | Role | Hardware | Qty | Notes |
|---|---|---|---|---|
| vela-01 | **Capitolium build**: sensor, event store and dashboard in one box | [Pi 4GB kit](../pi-kit.md) | 1 | A larger kit works too |
| adm-01 | **Admin console**: you run everything from here | [PC](../pi-kit.md#pc) (Windows) | 1 | Needs an Ethernet port; a USB Ethernet adapter works too |

**Connections** (Ethernet cables: 1, Cat 6, 1 to 2 m)

| Link | From | Type | To | Connected at |
|---|---|---|---|---|
| 1 | adm-01, Ethernet port | Ethernet | vela-01, Ethernet port | Step 8 |

A **Pi kit** or **PC** means a complete working computer, with everything it needs to run ([what's included](../pi-kit.md)). Labs count only Ethernet cables, because the network connections are what Vela monitors.

**The lab network** is a single Ethernet cable between adm-01 and vela-01.
No switch, no router, no internet.

**Lab addresses** (fixed; each device sets its own)

| Device | Lab address | Subnet mask | Gateway |
|---|---|---|---|
| vela-01 | 10.44.0.10 | 255.255.255.0 (/24) | none |
| adm-01 | 10.44.0.51 | 255.255.255.0 (/24) | none |

These are the addresses every Vela lab gives these roles: the Vela server
is always .10 and the admin console is always .51.

<details>
<summary><b>Why 10.44.0.x?</b> It never collides with a home or school network.</summary>

10.44.0.0/24 is a private range (RFC 1918) set aside for labs. It is
deliberately not the range home routers use out of the box (such as
192.168.88.x, 192.168.0.x or 192.168.1.x), so the lab never collides with
a home or school network that adm-01 is also joined to.

</details>

**How the data flows:**

```flow
vela-01 | Practice traffic (TEST) | server    | plays a recorded attack story
vela-01 | Sensor (Detego)         | appliance | spots the attack
vela-01 | Dashboard (Revelo)      | server    | stores and shows it
adm-01  | Admin console           | endpoint  | views it over the lab cable
note: Everything except adm-01 runs inside one Pi. In TEST mode Vela watches no real traffic.
```

<details>
<summary><b>What's real here.</b> Practice traffic, real detection: every alert is real; two panels are demo.</summary>

The practice attack is made of synthetic
packets, but they are analyzed by a real intrusion detection engine
(Suricata, with the ET Open rules and Vela's teaching rules), stored by
vela-store and streamed live to the dashboard. Every alert you see is a
real detection of practice traffic. Two dashboard panels are demo
content: the **world threat map** (always pretend, and labeled so) and the
**toolkit** switches (Instruo is not built yet; they only change the
page). This guide's first run on real hardware is in progress, so if what
you see differs from a "You should see" line, report it.

</details>

<details>
<summary><b>Choosing the hardware.</b> We use a Raspberry Pi 5 (4 GB); any 64-bit Linux machine with 4 GB and a wired port works.</summary>

We use a Raspberry Pi 5 (4 GB) as vela-01.
Any 64-bit Linux machine works if it has at least 4 GB of memory, a wired
Ethernet port and a way to install software. Steps 1 to 3 are Raspberry
Pi specific; the setup script and every later step work on Debian 13 as
well (a mini PC, for example). adm-01 can be any PC with a wired port and a web
browser (the address steps show Windows).

</details>

<details>
<summary><b>Choosing names.</b> Role names like vela-01; demo devices add the px prefix and 100 to their address.</summary>

This guide uses role names (vela-01, adm-01). If
you keep demo or model devices on the same network as student lab
devices, add a short prefix to every name so the two sets never collide.
For example px-vela-01 and px-adm-01 (px is the one prefix
that also adds 100 to each address). Use the prefixed name
everywhere the guide shows the plain one, including the hostname in
step 2, the name in the setup line and the .local address in step 4.
Prefixed devices also add 100 to their lab address, so px-vela-01 is
10.44.0.110 and px-adm-01 is 10.44.0.151.

</details>

> **px Hack: Give the Capitolium build a machine of its own.** A box that
> runs the whole stack is easiest to trust when nothing else lives on it,
> so keep it off everyday work. If you'd rather not buy a Pi, retired
> office PCs are the cheapest source: organizations replace desktops every
> few years, and the outgoing business mini and small-form-factor PCs (4
> cores, 8 GB or more, an SSD, a wired port) run a Capitolium build well and
> make good lab endpoints too. Ask your IT department what's in the
> surplus pile before buying new; in schools, that's the district's
> retired PCs.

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
| Hostname | Hostname | **vela-01** (or px-vela-01) |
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

1. Put the card in the slot under vela-01's board. **Do not plug in an
   Ethernet cable yet.**
2. Turn on the update network. Plug in the Pi's power supply.
3. Join adm-01 to the same update network (Wi-Fi).
4. Wait 5 minutes: the first boot applies the settings and restarts once.

**You should see:** vela-01 listed as a connected device on the update
network (on your router's list of connected devices).

### Step 4. Log in to vela-01

On adm-01, open **PowerShell** and run:

```
ssh labadmin@vela-01.local
```

Type **yes** if it asks about a fingerprint, then the password from step 2.

**You should see:** a prompt ending in

```
labadmin@vela-01:~ $
```

## Set up vela-01

### Step 5. Get the scripts

In the same window (you are on vela-01), run:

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
| **--name** | vela-01 (required) | The role name. px-vela-01 for a demo device |
| **--asset** | Jupiter | The name on the device's sticker. Stored as the pretty hostname; the hostname stays vela-01 |
| **--lab-dns** | on or off | vela-01 also answers lab DNS for the range, so a lab about names needs no extra box ([Provision srv-01](provision-srv-01.md#lab-dns-on-vela-01-small-ranges)) |

```
sudo bash vela-setup.sh --name vela-01 --build capitolium
```

For a demo device, use **--name px-vela-01** instead. It takes 30 to 45
minutes: the system update, then Docker and the Vela containers.
**--build capitolium** tells the script to install the whole stack on this
one device, which is what makes it a Capitolium range. (Without it,
vela-01 is set up as a dedicated server, as in
[Provision vela-01](provision-vela-01.md).)

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, then **Done. vela-01 is provisioned.** NOTE lines are information,
not errors.

<details>
<summary><b>What the script sets, and how to see it.</b> Every setting, with the command that shows it.</summary>

| Script step | Value | See it with |
|---|---|---|
| 1. Name | vela-01, also in /etc/hosts; cloud-init switched off once finished | hostname |
| 2. Account | labadmin in the sudo group; ssh server on | groups labadmin |
| 3. Lab address | NetworkManager profile **vela-lab** on eth0: manual 10.44.0.10/24, no gateway, no DNS, IPv6 disabled, starts by itself. No automatic wired profiles; any other wired profile on eth0 removed or stopped | nmcli con show vela-lab |
| 4. Safety | IP forwarding off (/etc/sysctl.d/90-vela-lab.conf) | sysctl net.ipv4.ip_forward |
| 5. Update and tools | Full system update; curl, ca-certificates, python3, openssh-server, iputils-ping, bind9-dnsutils, netcat-openbsd, ethtool, tcpdump, nano. Pi 5: RTC battery charging on | apt list --installed |
| 6. Vela | Docker from Debian, the whole Vela stack (sensor, event store, dashboard) in /opt/vela, service vela starting at boot, settings /etc/vela/vela.env (name vela-01, TEST mode). Docker set never to turn forwarding on | systemctl status vela |
| 7. Record | /etc/vela/lab-role; commands vela-setup, vela-check and vela-hardware; the daily hardware check | cat /etc/vela/lab-role |

</details>

### Step 7. Restart and check

1. Restart vela-01:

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

## Build the lab

### Step 8. Plug vela-01 into adm-01

1. Plug the Ethernet cable into vela-01's Ethernet port and into adm-01's
   lab port. adm-01 is already provisioned
   ([Provision adm-01](provision-adm-01.md)), so its lab port has
   10.44.0.51.
2. In PowerShell on adm-01, type **exit** to leave the Wi-Fi session, then
   log in over the cable:

```
ssh labadmin@10.44.0.10
```

   Type **yes** if it asks about a fingerprint, then the password.

**You should see:** the prompt ending in labadmin@vela-01:~ $. In Brave
on adm-01, http://10.44.0.10:8040 opens the dashboard (step 10 looks at it
properly).

### Step 9. Close the update path

1. Turn vela-01's Wi-Fi off, so it stays off the update network:

```
sudo nmcli radio wifi off
```

2. Run the check again:

```
sudo vela-check
```

**You should see:** **Wi-Fi not connected**, **Vela health ok**,
**Mode: TEST** and a last line starting with **READY**. One WARN line is
expected on a single cable: "Lab router 10.44.0.1 does not answer ping".
From now on adm-01 and vela-01 talk only over the lab cable.

## Hello, Vela!

### Step 10. Open the dashboard: Hello, Vela!

On adm-01, open **Brave** (or any current browser) and go to:

```
http://10.44.0.10:8040
```

**You should see:** the Vela dashboard with the **TEST** banner and a
dashed line under the top bar. The story bar at the top walks through a
practice attack, one step about every 40 seconds: **Quiet**, **Recon**,
**Password guessing**, **Web attack**, **Objective reached**. Alerts appear
as each step plays. Then the story starts again.

**Vela works.** Anyone on the lab network can open it. To ask for a sign-in,
with view-only ones for students, see
[Ask for a sign-in](provision-vela-01.md#optional-ask-for-a-sign-in-on-the-dashboard).

### Step 11. First exercise: read the story

1. Wait for the story bar to show **Quiet**.
2. Watch one full loop (about 4 minutes) without clicking anything.
3. Write down which step produces the **first alert that is not LOW**, and
   what that alert says.
4. Read the hint under each step in the story bar. Did the alerts match
   the hint?

**You should see:** only LOW alerts during Quiet, and stronger alerts once
the attacker starts working.

## Done

The Capitolium range is built. To shut the Pi down safely, in PowerShell on vela-01
run:

```
sudo shutdown -h now
```

---

## Reference

### If something goes wrong

| Problem | Fix |
|---|---|
| Vela shows **HARDWARE** at the top, or vela-check has a line that starts with **Hardware:** | The line says which part and what to do. See every check: sudo vela-hardware. After the repair, clear the old errors: sudo vela-hardware fixed |
| Step 4: ssh can't find vela-01.local | Wait 2 more minutes. Still failing: on your update network's list of connected devices, find the Pi's address and use ssh labadmin@ followed by that address |
| Step 6 stops with an error | Run the same line again; it is safe to repeat. It picks up where it stopped |
| Step 8: ssh to 10.44.0.10 times out | Check the cable is in both devices and that adm-01's Ethernet shows 10.44.0.51 (run adm-check on adm-01). On vela-01 (keyboard and screen), run sudo vela-check: it names the problem |
| vela-check says Vela health is not ok | Vela is still starting. Wait 2 minutes and check again; then run sudo systemctl status vela and check it says "active" |
| The browser can't open the dashboard | Check step 8 works first (ssh over the cable). The address is http://10.44.0.10:8040 |
| The story bar never moves | Run sudo systemctl restart vela and reload the page after 2 minutes |

### Why TEST mode only

TEST mode plays recorded, made-up traffic inside the Pi and captures nothing
from any network, not even the lab cable. Watching real
traffic (LIVE mode) needs a closed lab network that your organization
controls, with written authorization (hard rule 1 in
[SPEC.md](../../SPEC.md)).

### Updating vela-01 later

Updates use the update path again, never the lab cable. See
[Getting software into a closed lab](../closed-lab-updates.md), option A:
unplug the lab cable, run sudo nmcli radio wifi on, then sudo vela-setup
--update, then sudo nmcli radio wifi off, plug the cable back in and run
sudo vela-check.

### Authorization

Vela is for authorized educational networks only. This range watches no
network at all. Classroom use still follows
[classroom-use.md](../classroom-use.md).

### Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- Raspberry Pi documentation: https://www.raspberrypi.com/documentation/computers/getting-started.html
