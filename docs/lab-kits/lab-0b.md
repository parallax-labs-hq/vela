# Lab 0B: Hello, Vela! (reference station)

The smallest complete Vela station built the way a real SOC is built:
every box has **one job**. Lab 0A put Vela in one box; this lab pulls it
apart.

**Devices**

| Device | Role | Hardware | Qty | Notes |
|---|---|---|---|---|
| ep-01 | **Endpoint**: the machine being watched | [Pi 4GB kit](../pi-kit.md) | 1 | A larger kit works too |
| rsw-01 | **Router and switch** in one box: the closed lab network | MikroTik RB5009UPr+S+IN | 1 | No Wi-Fi. [Product page](https://mikrotik.com/product/rb5009upr_s_in) |
| sen-N1 | **Sensor**: sees the traffic and sends it to arx | [Pi 4GB kit](../pi-kit.md) | 1 | A Pi 8GB kit is the reference sensor |
| arx | **Server**: stores and analyzes events, serves the dashboard | [PC](../pi-kit.md#pc) (the Vela server) | 1 | Needs a wired port free for the lab. See [reference lab](../reference-lab.md) |
| adm-01 | **Admin console**: you run everything from here; never watched | [PC](../pi-kit.md#pc) (Windows) | 1 | Your own PC with an Ethernet port (or a USB Ethernet adapter) |

**Connections** (Ethernet cables: 4, Cat 6, 1 to 2 m)

| Link | From | Type | To | Connected at |
|---|---|---|---|---|
| 1 | adm-01, Ethernet port | Ethernet | rsw-01 port 2 (ether2) | Step 7 |
| 2 | sen-N1, Ethernet port | Ethernet | rsw-01 port 3 (ether3) | Step 10 |
| 3 | ep-01, Ethernet port | Ethernet | rsw-01 port 4 (ether4) | Step 10 |
| 4 | arx, lab port | Ethernet | rsw-01 port 5 (ether5) | Step 14 |
| none | rsw-01 port 1 (ether1, internet port) | none | **stays empty** | |

A **Pi kit** or **PC** means a complete working computer, with everything it needs to run ([what's included](../pi-kit.md)). Labs count only Ethernet cables, because the network connections are what Vela monitors.

**Lab addresses** (fixed; each device sets its own)

| Device | Lab address | Subnet mask | Gateway | Set in |
|---|---|---|---|---|
| rsw-01 | 10.44.0.1 | 255.255.255.0 (/24) | (it is the router) | Step 8 |
| arx | 10.44.0.10 | 255.255.255.0 (/24) | none | Step 15 |
| sen-N1 | 10.44.0.21 | 255.255.255.0 (/24) | none | Step 9 |
| adm-01 | 10.44.0.51 | 255.255.255.0 (/24) | none | Step 7 |
| ep-01 | 10.44.0.61 | 255.255.255.0 (/24) | none | Step 10 |
| Anything else | rsw-01 hands out 10.44.0.200 to .254 | | none | Step 8 |

The router is always .1, the Vela server .10, the first sensor .21, the
first admin console .51 and the first endpoint .61. adm-01 and the Vela
server keep the same addresses they had in Lab 0A. Fixed addresses stay
below .100 and rsw-01's automatic addresses (DHCP) start at .200, so the
two never clash.

<details>
<summary><b>Why rsw-01 doesn't keep its factory addresses.</b> Moving off 192.168.88.x avoids home-network collisions; step 8 does it.</summary>

A new MikroTik router comes set to 192.168.88.x, and many students and
teachers have the same gear at home. Moving a new router off its factory
range on day one is standard practice: the lab then never collides with a
home network a laptop is also joined to, and any device still on a factory
address stands out. Step 8 does it.

</details>

<details>
<summary><b>What's real in this lab.</b> Real packets, real detection on the closed lab; two panels are demo.</summary>

sen-N1 captures real packets on its lab
port and analyzes them with a real intrusion detection engine (Suricata,
with the ET Open rules and Vela's teaching rules). vela-store keeps the
events, streams them to the dashboard and, in Part B, forwards them to
arx. Every alert comes from traffic on this lab. Two dashboard panels
are demo content: the **world threat map** (always pretend, and labeled
so) and the **toolkit** switches (Instruo is not built yet; they only
change the page). The **network map** shows a default layout until it is
configured. This guide's first run on real hardware is in progress, so if
what you see differs from a "You should see" line, report it.

</details>

<details>
<summary><b>Choosing the hardware.</b> What we use for each role, and what any replacement needs.</summary>

The guide calls every device by its role
name. The table shows what we use in our lab; any device that meets the
same needs works:

- **rsw-01** (we use a MikroTik RB5009UPr+S+IN): a router with a
  built-in switch; at least 5 wired ports (one internet port left empty,
  four for the lab); a DHCP server you can set to hand out **no gateway**
  and whose address range you can change;
  **hardware port mirroring** (SPAN), so it can copy traffic to a sensor;
  runs normally with its internet port unplugged. Steps 6 to 8 use
  MikroTik's WinBox; on another brand, do the same in its admin page:
  name it rsw-01, give it the address 10.44.0.1/24, stop its DHCP
  handing out a gateway and set its DHCP range to 10.44.0.200 to
  10.44.0.254.
- **sen-N1** (we use a Raspberry Pi 5, 4 GB): a 64-bit Linux machine with
  at least 4 GB of memory, one wired port and a way to install software.
  The flashing steps are Raspberry Pi specific; the Vela install line works
  on any Debian-based system.
- **ep-01** (we use a Raspberry Pi 5, 4 GB, so the same ep-01 serves
  every lab): any machine with a wired port that can run ssh and curl.
- **adm-01** (a Windows PC): any PC with a wired port and a web browser.

</details>

<details>
<summary><b>Choosing names.</b> Role names like sen-N1; demo devices add the px prefix and 100 to their address.</summary>

This guide uses role names (arx, rsw-01, sen-N1,
ep-01, adm-01). If you keep demo or model devices on the same network as
student lab devices, add a short prefix to every name so the two sets
never collide. Parallax Labs uses px: px-arx, px-rsw-01, px-sen-N1,
px-ep-01 and px-adm-01. Use the prefixed name everywhere the guide shows
the plain one, including hostnames, the names in the install lines and
.local addresses. Prefixed devices also add 100 to their lab address
(px-arx is 10.44.0.110, px-sen-N1 is 10.44.0.121, and so on).

When the Debian installer on arx asks for a **domain name**, use a
subdomain of a domain your organization owns (we use
lab.parallax-labs.org). If you don't own one, use home.arpa, which is
reserved for home and lab networks (RFC 8375).

</details>

<details>
<summary><b>Before you start: software.</b> Installed once over a temporary update network that step 10 closes.</summary>

The Pis need their software installed
once. Installing is not part of the lab: it uses a temporary update path
that is closed again before the lab runs (see
[Getting software into a closed lab](../closed-lab-updates.md)). Steps 1
to 9 install sen-N1 over a temporary Wi-Fi update network; step 10 closes
it. arx gets its software the same way before Part B.

</details>

> **px Hack: Keep Minerva and arx on separate machines.** If you built a
> Minerva build in [Lab 0A](lab-0a.md), leave it as it is and build arx on
> a different computer. You keep a working demo station while you build
> this one, and either can be rebuilt without touching the other. Retired
> office PCs are the easy source for both, and for spare endpoints:
> the business mini and small-form-factor PCs that organizations replace
> every few years (4 cores, 8 to 16 GB, an SSD) make good servers. Ask your
> IT department for its surplus; in schools, that's the district's retired
> PCs. arx needs a wired port free for the lab, and a USB Ethernet adapter
> adds one.


**How the data flows:**

```flow
ep-01  | Watched machine | endpoint  | does something
rsw-01 | Router + switch | appliance | carries the traffic
sen-N1 | Sensor          | appliance | sees it
arx    | Vela server     | server    | stores and analyzes it
adm-01 | Admin console   | endpoint  | views it on arx's dashboard
note: All five sit on the closed lab network that rsw-01 provides.
```

**Two sittings.** Part A (steps 1 to 12) needs no arx: you build the lab
and prove the sensor works. Part B (steps 13 to 20) connects arx and
proves the whole flow. A **station** is Vela's three layers working together on one network: **Detego** (the sensors that watch), **Revelo** (the views arx serves) and **Instruo** (the tools arx provides). arx is the citadel at its center.

> **Why this lab is wired**
>
> The router at home does three jobs in one box:
>
> 1. **Routing:** moves traffic between your home network and other networks. The modem is what actually connects you to your internet provider; the router directs traffic through it.
> 2. **Switching:** connects the devices inside your home to each other.
> 3. **Wireless:** lets devices join without a cable.
>
> For this first lab we simplify a little by removing just one job: wireless. rsw-01 still does routing and switching together, because almost every router does. A built-in switch is standard, even on business routers. So rsw-01 is a home router without the Wi-Fi: every device plugs in with a cable, and you can see exactly what is connected.
>
> **Why there's no modem**
>
> At home, a modem connects your network to your internet provider (over cable, fiber or phone lines). This lab doesn't need one, because it never connects to the internet. It's a closed network: rsw-01's internet port (ether1) stays empty on purpose, so everything you watch stays inside the lab. When a device needs software or updates, it uses a separate, temporary update path, never the lab network (see [Getting software into a closed lab](../closed-lab-updates.md)). ep-01 never goes online at all.

---

## Part A: build the lab and prove the sensor (no arx)

### Step 1. Flash the sensor's card (sen-N1)

On adm-01, open **Raspberry Pi Imager**
(get it from https://www.raspberrypi.com/software/). Put the first microSD
card in adm-01.

Choose:

- Device: **Raspberry Pi 5**
- OS: **Raspberry Pi OS (other) → Raspberry Pi OS Lite (64-bit)**
- Storage: the microSD card

When it asks about OS customisation, click **Edit settings** and fill in:

- Hostname: **sen-N1**
- Username: **parallax**, and a password you will remember
- Wireless LAN: your **update network** name and password, country **US**
- Locale: time zone **America/Los_Angeles**, keyboard **us**
- Services tab: **Enable SSH**, use password authentication
- Options tab: **Eject media when finished** ticked; **Play sound when finished** and **Enable telemetry** unticked

Click **Save**, then **Yes** to write.

**You should see:** "Write Successful" after about 5 minutes.

### Step 2. Flash the endpoint's card (ep-01)

Put the second microSD card in adm-01 and repeat step 1 with two changes:

- Hostname: **ep-01**
- Wireless LAN: **unticked** (the endpoint only ever uses the lab network)

**You should see:** "Write Successful".

### Step 3. First boot of sen-N1 (Ethernet unplugged)

Put the sen-N1 card in sen-N1's Pi 4GB kit. **Do not plug in
an Ethernet cable yet.** Turn on your update network. Plug in the Pi's power.

Connect adm-01 to the same update network. Wait 3 minutes.

**You should see:** the Pi listed as a connected device on your update
network.

### Step 4. Log in to sen-N1

On adm-01, open **PowerShell** and run:

```
ssh parallax@sen-N1.local
```

Type **yes** if it asks about a fingerprint, then your password.

**You should see:** a prompt ending in

```
parallax@sen-N1:~ $
```

### Step 5. Install Vela on the sensor (one line)

In the same PowerShell window (you are now on sen-N1), run:

```
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role station --name sen-N1
```

(In the installer, "--role station" means "this is a sensor". Renaming that
option is an open item.)

Leave it running. It takes **20 to 30 minutes**. Do steps 6 to 8 while you
wait, then come back to this window.

**You should see at the end:** lines starting with "== 6/6" and no red
error, then the prompt again.

### Step 6. Get WinBox

(MikroTik-specific: WinBox is MikroTik's admin tool.) On adm-01, download **WinBox** for Windows from
https://mikrotik.com/download and open it.

### Step 7. Connect adm-01 to rsw-01

1. Plug rsw-01 into power.
2. Plug an Ethernet cable from adm-01 into **port 2** (ether2). Leave
   **port 1** (ether1, the internet port) **empty**.
3. Give adm-01 its lab address. On adm-01, open **Settings → Network &
   internet → Ethernet**. Next to **IP assignment**, click **Edit**, choose
   **Manual**, turn on **IPv4**, and fill in:
   - IP address: **10.44.0.51**
   - Subnet mask: **255.255.255.0**
   - Gateway: **empty**
   - Preferred DNS: **empty**, and its DNS over HTTPS: **Off**
   - Alternate DNS: **empty**, and its DNS over HTTPS: **Off**

   Leave the **IPv6** switch **off**, then click **Save**. (If you did Lab
   0A on this PC, this is already set: check it reads 10.44.0.51.)

**You should see:** the Ethernet page shows the IPv4 address
10.44.0.51.

adm-01 stays on the update network until sen-N1's install finishes. Step 10 closes it.

### Step 8. Set up rsw-01 and move it to the lab range

1. In WinBox, open the **Neighbors** tab. In the row for the router, click
   its **MAC Address** (six pairs of letters and numbers, such as
   00:00:5E:00:53:01), not its IP address. Connecting by MAC address keeps
   WinBox connected while the router's address changes in part 3.
   Login: **admin**. Password: the one printed on the router's sticker.
   Click **Connect**.
2. When it asks, set a new admin password and write it down.
3. Click **New Terminal** in the left menu. Paste these five lines and
   press Enter:

```
/system identity set name=rsw-01
/ip address set [find interface=bridge] address=10.44.0.1/24 network=10.44.0.0
/ip pool set [find] ranges=10.44.0.200-10.44.0.254
/ip dhcp-server network set [find] address=10.44.0.0/24 gateway="" dns-server=""
/ip dns static set [find name=router.lan] address=10.44.0.1
```

4. Check the router's new address:

```
/ip address print
```

**You should see:** the terminal prompt reads

```
[admin@rsw-01] >
```

and the address list shows 10.44.0.1/24 on the interface **bridge**.

What the five lines did, in order:

- Named the box rsw-01.
- Moved the router from its factory address, 192.168.88.1, to the lab
  address 10.44.0.1.
- Set its automatic addresses (DHCP) to 10.44.0.200 to .254, out of the
  way of the lab's fixed addresses.
- Told its DHCP server to hand out that range with **no gateway** and no
  DNS server, so nothing on the lab gets a route to the internet.
- Pointed the router's own name, router.lan, at its new address.

(Its ports can supply PoE power; devices that don't ask for PoE, like
these Pis and PCs, get none, so that's safe.)

### Step 9. Check the sensor is running

Back in PowerShell on sen-N1 (after step 5 finished), run:

```
curl -s localhost:8040/api/health; echo
```

**You should see:** a line that contains

```
"ok": true
```

Then give sen-N1 its lab address. In the same window, run this one line:

```
sudo nmcli con add type ethernet ifname eth0 con-name vela-lab ipv4.method manual ipv4.addresses 10.44.0.21/24 connection.autoconnect-priority 10
```

It gives sen-N1's Ethernet port the fixed lab address 10.44.0.21, with
no gateway, and makes that the setting the port always uses.

**You should see:** a line saying the connection "vela-lab" was added.

### Step 10. Cable the lab

1. Plug an Ethernet cable from sen-N1 into **port 3**.
2. Put the ep-01 card in ep-01's Pi 4GB kit, plug an Ethernet cable from it into
   **port 4**, and power it on.

adm-01 stays on port 2. Wait 2 minutes for ep-01 to boot.

Now close the update path. The lab runs on rsw-01's network only:

3. In PowerShell, type **exit** to leave the old session.
4. Disconnect adm-01 from the update network and turn the update network
   off.
5. Log in to sen-N1 again, this time through rsw-01:

```
ssh parallax@10.44.0.21
```

   Type **yes** if it asks about a fingerprint, then your password.

6. Turn sen-N1's Wi-Fi off, so it stays off the update network:

```
sudo nmcli radio wifi off
```

**You should see:** the prompt ending in parallax@sen-N1:~ $ again. From
now on every device talks only over the lab network.

Now give ep-01 its lab address. ep-01 starts with an automatic address
from rsw-01, so you reach it by name this once:

7. Open a **second** PowerShell window on adm-01 and run:

```
ssh parallax@ep-01.local
```

   Type **yes** if it asks about a fingerprint, then your password.

8. On ep-01, run this one line:

```
sudo nmcli con add type ethernet ifname eth0 con-name vela-lab ipv4.method manual ipv4.addresses 10.44.0.61/24 connection.autoconnect-priority 10
```

9. Restart ep-01 so it switches to its fixed address:

```
sudo reboot
```

   The window says the connection closed. Wait 1 minute, then log in at
   the new address:

```
ssh parallax@10.44.0.61
```

   Type **yes** if it asks about a fingerprint, then your password.

**You should see:** the prompt ending in parallax@ep-01:~ $. Keep this
window open for step 12.

### Step 11. Switch the sensor to LIVE

In PowerShell on sen-N1, open the settings file:

```
sudo nano /etc/vela/vela.env
```

Change these lines so they read exactly:

```
VELA_MODE=LIVE
VELA_CAPTURE_IFACE=eth0
VELA_UPLINK_IFACE=wlan0
VELA_LIVE_ACK=lab-network-only
VELA_LAB_GATEWAY=no
```

Find the line **COMPOSE_PROFILES=test** and delete it.

Save: press **Ctrl+O**, then **Enter**, then **Ctrl+X**.

Restart Vela:

```
sudo systemctl restart vela
```

Wait 30 seconds, then check:

```
sudo docker logs vela-vela-sensor-1 | tail -3
```

**You should see:**

```
vela-sensor: LIVE mode on lab interface eth0
```

### Step 12. Sensor self-check: Hello, network

In the second PowerShell window (logged in to ep-01 from step 10), run
these three lines one at a time:

```
curl -A "nmap-test" http://10.44.0.21:8040/
```

```
curl "http://10.44.0.21:8040/?q=1'%20or%201=1"
```

```
curl -d "user=demo&password=demo" http://10.44.0.21:8040/login
```

Until arx is connected, the sensor keeps its own short-term copy, so you can
check it directly. On adm-01, open **Brave** (or any current browser) and go to:

```
http://10.44.0.21:8040
```

**You should see:** a **LIVE** banner and three alerts with ep-01's lab
address, 10.44.0.61, as the source:

- VELA Web scanner user-agent seen
- VELA SQL injection attempt in a web request
- VELA Password sent over plain HTTP

**The sensor works.** (The three lines only send harmless test text. They
attack nothing.)

**Stop here if arx isn't with you.** To pack up, run sudo poweroff on
sen-N1 and ep-01, then unplug everything. Part B picks up from here.

---

## Part B: connect arx and prove the whole flow

Bring the whole lab (rsw-01, sen-N1, ep-01, cables) to arx. **Plug nothing
into the school or district network.** arx's lab port connects only to
rsw-01.

### Step 13. Check Vela on arx

Log in to arx (keyboard and screen, or ssh) and run:

```
sudo systemctl status vela --no-pager | head -3
```

**You should see:** "active". If it says "could not be found", install
Vela on arx first (arx needs its update path; see
[Getting software into a closed lab](../closed-lab-updates.md)):

```
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role server --name arx --data /srv/vela
```

### Step 14. Power up the lab and plug in arx

1. Power on rsw-01, sen-N1 and ep-01. Plug adm-01 into port 2 as before.
2. Plug an Ethernet cable from arx's **lab port** into **port 5** of
   rsw-01.

### Step 15. Give arx its lab address

On arx (keyboard and screen):

1. List the network ports:

```
ip -br link
```

   Find the **lab port**: the wired port that shows **UP** now that it is
   cabled to rsw-01. Wired port names start with **en** (for example
   enp1s0, or enx followed by 12 letters and numbers for a USB Ethernet
   adapter). Below it's called LAB-PORT; type the real name wherever you
   see that.

2. Check whether the Debian installer already set up that port:

```
grep -n LAB-PORT /etc/network/interfaces
```

   If it prints any lines, open the file and put a **#** at the start of
   each line it printed, so they stop counting:

```
sudo nano /etc/network/interfaces
```

   Save: press **Ctrl+O**, then **Enter**, then **Ctrl+X**. If it printed
   nothing, skip to part 3.

3. Create the lab address file:

```
sudo nano /etc/network/interfaces.d/vela-lab
```

   Type these three lines, with the real port name in place of LAB-PORT:

```
auto LAB-PORT
iface LAB-PORT inet static
    address 10.44.0.10/24
```

   Save (Ctrl+O, Enter, Ctrl+X). There is no gateway line on purpose: the
   lab never leads to the internet.

4. Restart arx so it picks up the address:

```
sudo reboot
```

   Log in again once it has started, and check:

```
ip -br addr show LAB-PORT
```

**You should see:** the lab port is **UP** with the address
10.44.0.10/24.

### Step 16. Tell arx to expect sen-N1

On arx, open the settings file:

```
sudo nano /etc/vela/vela.env
```

Make sure this line reads:

```
VELA_STATIONS=sen-N1
```

Save (Ctrl+O, Enter, Ctrl+X) and restart:

```
sudo systemctl restart vela
```

### Step 17. Point sen-N1 at arx

From adm-01, log in to sen-N1 (ssh parallax@10.44.0.21) and open its
settings file:

```
sudo nano /etc/vela/vela.env
```

Set this line:

```
VELA_FORWARD_URL=http://10.44.0.10:8040/api/ingest
```

Save and restart:

```
sudo systemctl restart vela
```

### Step 18. Open arx's dashboard

On adm-01, open **Brave** (or any current browser) and go to:

```
http://10.44.0.10:8040
```

**You should see:** the top bar says **ARX**, and sen-N1 appears in
station health within a few seconds.

### Step 19. Hello, World: the whole flow

On ep-01 (ssh parallax@10.44.0.61), run the three lines from step 12
again.

**You should see on arx's dashboard:** the three alerts, with ep-01 as the
source and **sen-N1** as the sensor that saw them.

**Hello, World works.** ep-01 did something, sen-N1 saw it, arx stored
and analyzed it, and you viewed it from adm-01. That is a SOC pipeline, end
to end.

### Step 20. First exercise: what can one sensor see?

1. Write down a guess: will Vela alert when ep-01 talks to **rsw-01**
   (10.44.0.1) instead of sen-N1?
2. On ep-01, run:

```
ping -c 4 10.44.0.1
```

3. Look at arx's dashboard.

**You should see:** nothing new. rsw-01's switch sends ep-01's traffic only
to rsw-01, never to sen-N1's port, so the sensor never sees it. A sensor sees only the traffic that reaches
its own switch port.

## Done

Lab 0B is complete.

---

## Reference

Background and options. You don't need this to finish the steps above.

### If something goes wrong

| Problem | Fix |
|---|---|
| ssh can't find sen-N1.local | Wait 2 more minutes. Still failing: on your update network's list of connected devices, find the Pi's address and use ssh parallax@ followed by that address |
| ssh can't find ep-01.local (step 10) | Check ep-01's cable is in port 4 and wait 2 more minutes. Still failing: in WinBox, open IP → DHCP Server → Leases and use ep-01's address there (it starts with 10.44.0.2) |
| ssh to 10.44.0.21 or .61 times out | Check the cable is in the right port and adm-01's Ethernet shows 10.44.0.51. On that Pi (keyboard and screen), run sudo nmcli con up vela-lab |
| The install stops with an error | Run the same install line again; it is safe to repeat |
| Browser can't open 10.44.0.21:8040 | On sen-N1, run hostname -I: it should list 10.44.0.21. If not, run sudo nmcli con up vela-lab |
| Sensor log starts with REFUSING | Read the message: it names the safety check. "eth0 carries the default route" means rsw-01 is still handing out a gateway; repeat step 8 part 3, then unplug and replug sen-N1's cable |
| No alerts after step 12 | Check step 11's log says LIVE on eth0, and that you ran the curl lines on ep-01 (the prompt shows parallax@ep-01) |
| Step 15: no lab port shows UP | Check the cable from arx's lab port into rsw-01 port 5. Both ends' lights should be on |
| Step 15: the address is missing after the restart | Run sudo ifup LAB-PORT and read the error. "Unknown interface" means a typo in the port name in /etc/network/interfaces.d/vela-lab |
| arx has a desktop (NetworkManager) and step 15 did nothing | Instead, run the nmcli line from step 9 on arx with LAB-PORT in place of eth0 and 10.44.0.10/24 in place of 10.44.0.21/24 |
| arx shows no sen-N1 after step 18 | On sen-N1, check the VELA_FORWARD_URL line reads http://10.44.0.10:8040/api/ingest, then sudo systemctl restart vela. From sen-N1, ping -c 2 10.44.0.10 should answer |
| Lab addresses stop working while adm-01 is also on another network | That network probably uses 10.44.0.x too. Disconnect adm-01 from it and try again |
| WinBox loses rsw-01 during step 8 | You connected by IP address. In Neighbors, connect again by clicking rsw-01's **MAC Address** and run the step 8 lines again: they are safe to repeat |
| Alert times are wrong | The Pi has no clock without internet: sudo date -s "2026-12-13 19:00" with the real time |

### Why the sensor has its own dashboard at all

Today's sensor software keeps a short-term copy of its events so it can run
alone. In Lab 0B you use that only for the Part A self-check; arx is the
place analysts work. A sensor-only build (no local dashboard) is an open
item.

### Back to TEST mode

On sen-N1: sudo nano /etc/vela/vela.env, set VELA_MODE=TEST, empty
VELA_CAPTURE_IFACE and VELA_LIVE_ACK, add the line COMPOSE_PROFILES=test
back, save, and run sudo systemctl restart vela.

### Why sen-N1's Ethernet stays out during the install

If sen-N1 is wired to rsw-01 during the install, it may try to reach the
internet through rsw-01, which has no internet. The install then fails.

### Why adm-01 is never the watched endpoint

The admin console is where you control the lab, so it stays outside what
analysts investigate, as in a real SOC. ep-01 is the machine under watch.

### Authorization

The lab network here is one you own and control (hard rule 1). In a program
with participants, record the administrator sign-off first
([classroom-use.md](../classroom-use.md)). Never connect this lab to a
school or district wall jack, switch or Wi-Fi.

### Other ways to build Lab 0B

- **Portable variant (no arx):** stop after Part A. One Pi is sensor,
  storage and dashboard together; handy for demos, but it mixes jobs.
- **No spare Pi for ep-01:** any laptop on port 4 works as the endpoint;
  run the curl lines there (on Windows, type curl.exe).
- **Pi 5 8 GB** is the reference sensor. 4 GB is being benchmarked (SPEC
  Q21). Endpoints use 4 GB so one build serves every lab.
- **No Wi-Fi update network allowed:** install from the USB offline bundle
  (option B in [Getting software into a closed lab](../closed-lab-updates.md)).

### Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- MikroTik RB5009UPr+S+IN: https://mikrotik.com/product/rb5009upr_s_in
- RB5009UPr+S+IN user manual: https://help.mikrotik.com/docs/spaces/UM/pages/141197359/RB5009UPr+S+IN
- WinBox and RouterOS downloads: https://mikrotik.com/download
- Debian (for arx): https://www.debian.org/distrib/netinst
- Suricata documentation: https://docs.suricata.io/
