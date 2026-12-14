# Lab 0A: Hello, Vela! (Minerva build)

The fastest way to see Vela working: **one Raspberry Pi runs the whole
stack**, and you watch it from your own PC's web browser. Vela on one box
is called a **Minerva build**; this lab builds one on a Pi. Allow under an
hour, most of it waiting for the install.

> **Honest note.** This is Vela squeezed into one box. The sensor, the event
> store and the dashboard all share one Pi, and it watches a recorded
> practice attack (**TEST** mode), not a real network. That is perfect for
> learning the dashboard. Real deployments give each job its own box.

**Devices**

| Device | Role | Hardware | Qty | Notes |
|---|---|---|---|---|
| vela-01 | **Minerva build**: sensor, event store and dashboard in one box | [Pi 4GB kit](../pi-kit.md) | 1 | A larger kit works too |
| adm-01 | **Admin console**: you run everything from here | [PC](../pi-kit.md#pc) (Windows) | 1 | Needs an Ethernet port; a USB Ethernet adapter works too |

**Connections** (Ethernet cables: 1, Cat 6, 1 to 2 m)

| Link | From | Type | To | Connected at |
|---|---|---|---|---|
| 1 | adm-01, Ethernet port | Ethernet | vela-01, Ethernet port | Step 6 |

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
<summary><b>What's real in this lab.</b> Practice traffic, real detection: every alert is real; two panels are demo.</summary>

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
Ethernet port and a way to install software. Steps 1 and 2 are Raspberry
Pi specific; the Vela install line and every later step work on any
Debian-based system. adm-01 can be any PC with a wired port and a web
browser (the address steps show Windows).

</details>

<details>
<summary><b>Choosing names.</b> Role names like vela-01; demo devices add the px prefix and 100 to their address.</summary>

This guide uses role names (vela-01, adm-01). If
you keep demo or model devices on the same network as student lab
devices, add a short prefix to every name so the two sets never collide.
Parallax Labs uses px: px-vela-01 and px-adm-01. Use the prefixed name
everywhere the guide shows the plain one, including the hostname in
step 1, the name in the install line and the .local address in step 3.
Prefixed devices also add 100 to their lab address, so px-vela-01 is
10.44.0.110 and px-adm-01 is 10.44.0.151.

</details>

<details>
<summary><b>Before you start: software.</b> Installed once over a temporary update network that step 7 closes.</summary>

vela-01 needs its software installed
once. Installing is not part of the lab: it uses a temporary update path
that is closed again before the lab begins (see
[Getting software into a closed lab](../closed-lab-updates.md)). Steps 1
to 4 install over a temporary Wi-Fi update network; step 7 closes it.

</details>

> **px Hack: Give the Minerva build a machine of its own.** A box that
> runs the whole stack is easiest to trust when nothing else lives on it,
> so keep it off everyday work. If you'd rather not buy a Pi, retired
> office PCs are the cheapest source: organizations replace desktops every
> few years, and the outgoing business mini and small-form-factor PCs (4
> cores, 8 GB or more, an SSD, a wired port) run a Minerva build well and
> make good lab endpoints too. Ask your IT department what's in the
> surplus pile before buying new; in schools, that's the district's
> retired PCs.

---

## Install the software

### Step 1. Flash the card (vela-01)

On adm-01, open **Raspberry Pi Imager**
(get it from https://www.raspberrypi.com/software/). Put the microSD card in
adm-01.

Choose:

- Device: **Raspberry Pi 5**
- OS: **Raspberry Pi OS (other) → Raspberry Pi OS Lite (64-bit)**
- Storage: the microSD card

When it asks about OS customisation, click **Edit settings** and fill in:

- Hostname: **vela-01**
- Username: **parallax**, and a password you will remember
- Wireless LAN: your **update network** name and password, country **US**
  (for the install only)
- Locale: time zone **America/Los_Angeles**, keyboard **us**
- Services tab: **Enable SSH**, use password authentication
- Options tab: **Eject media when finished** ticked; **Play sound when finished** and **Enable telemetry** unticked

Click **Save**, then **Yes** to write.

**You should see:** "Write Successful" after about 5 minutes.

### Step 2. First boot

Put the card in the Pi 4GB kit. **Do not plug in the
Ethernet cable yet.** Turn on your update network. Plug in the Pi's power.

Connect adm-01 to the same update network. Wait 3 minutes.

**You should see:** the Pi listed as a connected device on your update
network.

### Step 3. Log in to vela-01

On adm-01, open **PowerShell** and run:

```
ssh parallax@vela-01.local
```

Type **yes** if it asks about a fingerprint, then your password.

**You should see:** a prompt ending in

```
parallax@vela-01:~ $
```

### Step 4. Install Vela (one line)

In the same PowerShell window (you are now on vela-01), run:

```
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role station --name vela-01
```

(In the installer, "--role station" installs the sensor together with its
own event store and dashboard, which is exactly the Minerva build.
Renaming that option is an open item.)

It takes **20 to 30 minutes**.

**You should see at the end:** lines starting with "== 6/6" and no red
error, then the prompt again.

## Build the lab

### Step 5. Give vela-01 its lab address

Still on vela-01, run this one line:

```
sudo nmcli con add type ethernet ifname eth0 con-name vela-lab ipv4.method manual ipv4.addresses 10.44.0.10/24 connection.autoconnect-priority 10
```

It gives vela-01's Ethernet port the fixed lab address 10.44.0.10 and
makes that the setting the port always uses. No gateway: the lab cable
never leads to the internet.

**You should see:** a line saying the connection "vela-lab" was added.

### Step 6. Cable the lab and give adm-01 its lab address

1. Plug the Ethernet cable into vela-01 and into adm-01.
2. On adm-01, open **Settings → Network & internet → Ethernet**.
3. Next to **IP assignment**, click **Edit**, choose **Manual**, turn on
   **IPv4**, and fill in:
   - IP address: **10.44.0.51**
   - Subnet mask: **255.255.255.0**
   - Gateway: **empty**
   - Preferred DNS: **empty**, and its DNS over HTTPS: **Off**
   - Alternate DNS: **empty**, and its DNS over HTTPS: **Off**

   Leave the **IPv6** switch **off**.
4. Click **Save**.

**You should see:** the Ethernet page shows the IPv4 address 10.44.0.51.

### Step 7. Log in over the lab cable and close the update path

1. In PowerShell, type **exit** to leave the old session.
2. Disconnect adm-01 from the update network and turn the update network
   off.
3. Log in again, this time over the lab cable:

```
ssh parallax@10.44.0.10
```

   Type **yes** if it asks about a fingerprint, then your password.

4. Turn vela-01's Wi-Fi off, so it stays off the update network:

```
sudo nmcli radio wifi off
```

**You should see:** the prompt ending in parallax@vela-01:~ $ again. From
now on adm-01 and vela-01 talk only over the lab cable.

## Hello, Vela!

### Step 8. Check Vela is running

In the same window, run:

```
curl -s localhost:8040/api/health; echo
```

**You should see:** a line that contains both of these:

```
"ok": true
```

```
"mode": "TEST"
```

### Step 9. Open the dashboard: Hello, Vela!

On adm-01, open **Brave** (or any current browser) and go to:

```
http://10.44.0.10:8040
```

**You should see:** the Vela dashboard with the **TEST** banner and a
dashed line under the top bar. The story bar at the top walks through a
practice attack, one step about every 40 seconds: **Quiet**, **Recon**,
**Password guessing**, **Web attack**, **Objective reached**. Alerts appear
as each step plays. Then the story starts again.

**Vela works.**

### Step 10. First exercise: read the story

1. Wait for the story bar to show **Quiet**.
2. Watch one full loop (about 4 minutes) without clicking anything.
3. Write down which step produces the **first alert that is not LOW**, and
   what that alert says.
4. Read the hint under each step in the story bar. Did the alerts match
   the hint?

**You should see:** only LOW alerts during Quiet, and stronger alerts once
the attacker starts working.

## Done

Lab 0A is complete. To shut the Pi down safely, in PowerShell on vela-01
run:

```
sudo shutdown -h now
```

---

## Reference

### If something goes wrong

| Problem | Fix |
|---|---|
| Step 3: ssh can't find vela-01.local | Wait 2 more minutes. Still failing: on your update network's list of connected devices, find the Pi's address and use ssh parallax@ followed by that address |
| Step 7: ssh to 10.44.0.10 times out | Check the cable is in both devices and that adm-01's Ethernet shows 10.44.0.51. On vela-01 (keyboard and screen), run nmcli con up vela-lab |
| The install stops with an error | Run the same install line again; it is safe to repeat |
| Step 5 prints nothing | Vela is still starting. Wait 2 minutes, then run sudo systemctl status vela and check it says "active" |
| The browser can't open the dashboard | Check step 7 works first (ssh over the cable). The address is http://10.44.0.10:8040 |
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
unplug the lab cable, run sudo nmcli radio wifi on, update, then turn Wi-Fi
off and plug the cable back in.

### Authorization

Vela is for authorized educational networks only. This lab watches no
network at all. Classroom use still follows
[classroom-use.md](../classroom-use.md).

### Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- Raspberry Pi documentation: https://www.raspberrypi.com/documentation/computers/getting-started.html
