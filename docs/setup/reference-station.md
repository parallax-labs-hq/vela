# Build the reference station

The smallest complete Vela station built the way a real SOC is built:
every box has **one job**. An endpoint, a sensor, a router-and-switch, the
Vela server and the admin console, on a closed lab network. Every device
is provisioned first, once; this guide cables them together, switches the
sensor to LIVE and proves the whole flow. Allow about an hour once the
devices are provisioned.

**Devices**

| Device | Role | Hardware | Qty | Provisioned with |
|---|---|---|---|---|
| ep-01 | **Endpoint**: the machine being watched | [Pi 4GB kit](../pi-kit.md) | 1 | [Provision ep-01](provision-ep-01.md) |
| rsw-01 | **Router and switch** in one box: the closed lab network | MikroTik RB5009UPr+S+IN | 1 | [Provision rsw-01](provision-rsw-01.md) |
| sen-N1 | **Sensor**: sees the traffic and sends it to arx | [Pi 4GB kit](../pi-kit.md) | 1 | [Provision sen-N1](provision-sen-n1.md) |
| arx | **Server**: stores and analyzes events, serves the dashboard | [PC](../pi-kit.md#pc) (the Vela server) | 1 | Steps 6 to 8 of this guide. See [reference lab](../reference-lab.md) |
| adm-01 | **Admin console**: you run everything from here; never watched | [PC](../pi-kit.md#pc) (Windows) | 1 | [Provision adm-01](provision-adm-01.md) |

**Connections** (Ethernet cables: 4, Cat 6, 1 to 2 m)

| Link | From | Type | To | Connected at |
|---|---|---|---|---|
| 1 | adm-01, Ethernet port | Ethernet | rsw-01 port 2 (ether2) | Step 2 |
| 2 | sen-N1, Ethernet port | Ethernet | rsw-01 port 3 (ether3) | Step 2 |
| 3 | ep-01, Ethernet port | Ethernet | rsw-01 port 4 (ether4) | Step 2 |
| 4 | arx, lab port | Ethernet | rsw-01 port 5 (ether5) | Step 7 |
| none | rsw-01 port 1 (ether1, internet port) | none | **stays empty** (switched off) | |

A **Pi kit** or **PC** means a complete working computer, with everything it needs to run ([what's included](../pi-kit.md)). Guides count only Ethernet cables, because the network connections are what Vela monitors.

**Lab addresses** (fixed; each device sets its own)

| Device | Lab address | Subnet mask | Gateway | Set by |
|---|---|---|---|---|
| rsw-01 | 10.44.0.1 | 255.255.255.0 (/24) | (it is the router) | Its provisioning |
| arx | 10.44.0.10 | 255.255.255.0 (/24) | none | Step 8 |
| sen-N1 | 10.44.0.21 | 255.255.255.0 (/24) | none | Its provisioning |
| adm-01 | 10.44.0.51 | 255.255.255.0 (/24) | none | Its provisioning |
| ep-01 | 10.44.0.61 | 255.255.255.0 (/24) | none | Its provisioning |
| Anything else | rsw-01 hands out 10.44.0.200 to .254 | | none | Its provisioning |

The router is always .1, the Vela server .10, the first sensor .21, the
first admin console .51 and the first endpoint .61, in every station.
Fixed addresses stay below .100 and rsw-01's automatic addresses (DHCP)
start at .200, so the two never clash.

<details>
<summary><b>What's real here.</b> Real packets, real detection on the closed lab; two panels are demo.</summary>

sen-N1 captures real packets on its lab
port and analyzes them with a real intrusion detection engine (Suricata,
with the ET Open rules and Vela's teaching rules). vela-store keeps the
events, streams them to the dashboard and, in Part B, forwards them to
arx. Every alert comes from traffic on this closed lab network. Two dashboard panels
are demo content: the **world threat map** (always pretend, and labeled
so) and the **toolkit** switches (Instruo is not built yet; they only
change the page). The **network map** shows a default layout until it is
configured. This guide's first run on real hardware is in progress, so if
what you see differs from a "You should see" line, report it.

</details>

<details>
<summary><b>Choosing the hardware.</b> What we use for each role; each provisioning guide lists what a replacement needs.</summary>

The guide calls every device by its role name. The Devices table shows what
we use; each provisioning guide's "Choosing the hardware" note lists what
any replacement must do. arx is any 64-bit PC that runs Debian 13 with at
least 8 GB of memory, an SSD and a wired port free for the lab (a USB
Ethernet adapter adds one).

</details>

<details>
<summary><b>Choosing names.</b> Role names like sen-N1; demo devices add the px prefix and 100 to their address.</summary>

This guide uses role names (arx, rsw-01, sen-N1, ep-01, adm-01). Demo or
model devices that share a network with participant devices carry the
prefix px and add 100 to their lab address (px-arx is 10.44.0.110,
px-sen-N1 is 10.44.0.121, and so on); their provisioning guides set this
from the name. Use the prefixed names and addresses everywhere this guide
shows the plain ones.

When the Debian installer on arx asks for a **domain name**, use a
subdomain of a domain your organization owns (we use
lab.parallax-labs.org). If you don't own one, use home.arpa, which is
reserved for home and lab networks (RFC 8375).

</details>

<details>
<summary><b>Before you start: provision every device.</b> Each one built once, each check READY.</summary>

Build each device with its provisioning guide and run its check script to
**READY** before this guide: adm-01, rsw-01, sen-N1 and ep-01 (the
Devices table links each guide). Provisioning uses a temporary update
network; this guide never does. arx needs Debian 13 and Vela installed
before Part B (step 6 shows the install line, run on arx's own update
path).

</details>

> **px Hack: Keep Minerva and arx on separate machines.** If you built a
> [Minerva station](minerva-station.md), leave it as it is and build arx on
> a different computer. You keep a working demo station while you build
> this one, and either can be rebuilt without touching the other. Retired
> office PCs are the easy source for both, and for spare endpoints:
> the business mini and small-form-factor PCs that organizations replace
> every few years (4 cores, 8 to 16 GB, an SSD) make good servers. Ask your
> IT department for its surplus; in schools, that's the district's retired
> PCs.

**How the data flows:**

```flow
ep-01  | Watched machine | endpoint  | does something
rsw-01 | Router + switch | appliance | carries the traffic
sen-N1 | Sensor          | appliance | sees it
arx    | Vela server     | server    | stores and analyzes it
adm-01 | Admin console   | endpoint  | views it on arx's dashboard
note: All five sit on the closed lab network that rsw-01 provides.
```

**Two sittings.** Part A (steps 1 to 5) needs no arx: you cable the
station and prove the sensor works. Part B (steps 6 to 13) connects arx
and proves the whole flow. A **station** is Vela's three layers working
together on one network: **Detego** (the sensors that watch), **Revelo**
(the views arx serves) and **Instruo** (the tools arx provides). arx is
the citadel at its center.

---

## Part A: cable the station and prove the sensor (no arx)

### Step 1. Check the provisioned devices

Every device should have passed its check script when it was provisioned.
If any has been changed or updated since, run its check again first
(sudo vela-check on the Pis, the rsw-check.rsc import on rsw-01,
adm-check.ps1 on adm-01).

### Step 2. Cable the station

1. Plug rsw-01 into power.
2. Plug Ethernet cables from adm-01 into **port 2** (ether2), from sen-N1
   into **port 3** (ether3) and from ep-01 into **port 4** (ether4). Leave
   **port 1** (ether1, the internet port) **empty**.
3. Power on sen-N1 and ep-01. Wait 2 minutes.

**You should see:** the lights on ports 2, 3 and 4 on.

### Step 3. Check every device on the station

1. On adm-01, open **PowerShell** and log in to sen-N1:

```
ssh parallax@10.44.0.21
```

   Type **yes** if it asks about a fingerprint, then the password. Run:

```
sudo vela-check
```

   **You should see:** a last line starting with **READY**, and now
   **Lab router 10.44.0.1 answers ping**.

2. Open a **second** PowerShell window and do the same on ep-01:

```
ssh parallax@10.44.0.61
```

```
sudo vela-check
```

   Keep this window open for step 5.

3. In WinBox on adm-01, connect to **10.44.0.1** (Login admin, the
   password from rsw-01's provisioning). Click **New Terminal** and run:

```
/import file-name=rsw-check.rsc
```

**You should see:** **READY** from all three.

### Step 4. Switch the sensor to LIVE

In the first PowerShell window (on sen-N1), open the settings file:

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

### Step 5. Sensor self-check

In the second PowerShell window (logged in to ep-01 from step 3), run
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

Bring the whole station (rsw-01, sen-N1, ep-01, cables) to arx. **Plug
nothing into the school or district network.** arx's lab port connects
only to rsw-01.

### Step 6. Check Vela on arx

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

### Step 7. Power up the station and plug in arx

1. Power on rsw-01, sen-N1 and ep-01, cabled as in step 2.
2. Plug an Ethernet cable from arx's **lab port** into **port 5** of
   rsw-01.

### Step 8. Give arx its lab address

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

### Step 9. Tell arx to expect sen-N1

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

### Step 10. Point sen-N1 at arx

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

### Step 11. Open arx's dashboard

On adm-01, open **Brave** (or any current browser) and go to:

```
http://10.44.0.10:8040
```

**You should see:** the top bar says **ARX**, and sen-N1 appears in
station health within a few seconds.

### Step 12. The whole flow

On ep-01 (ssh parallax@10.44.0.61), run the three lines from step 5
again.

**You should see on arx's dashboard:** the three alerts, with ep-01 as the
source and **sen-N1** as the sensor that saw them.

**The whole flow works.** ep-01 did something, sen-N1 saw it, arx stored
and analyzed it, and you viewed it from adm-01. That is a SOC pipeline, end
to end.

### Step 13. Check what one sensor sees

1. On ep-01, run:

```
ping -c 4 10.44.0.1
```

2. Look at arx's dashboard.

**You should see:** nothing new. rsw-01's switch sends ep-01's traffic only
to rsw-01, never to sen-N1's port, so the sensor never sees it. A sensor sees only the traffic that reaches
its own switch port.

## Done

The reference station is built: every device provisioned, the sensor in
LIVE mode on the closed lab network, and arx collecting its events. Run
each device's check script at the start of every session.

---

## Reference

Background and options. You don't need this to finish the steps above.

### If something goes wrong

| Problem | Fix |
|---|---|
| ssh to 10.44.0.21 or .61 times out | Check the cable is in the right port and adm-01's Ethernet shows 10.44.0.51. On that Pi (keyboard and screen), run sudo nmcli con up vela-lab |
| The install stops with an error | Run the same install line again; it is safe to repeat |
| Browser can't open 10.44.0.21:8040 | On sen-N1, run hostname -I: it should list 10.44.0.21. If not, run sudo nmcli con up vela-lab |
| Sensor log starts with REFUSING | Read the message: it names the safety check. "eth0 carries the default route" means rsw-01 is still handing out a gateway; run rsw-01's check script, fix what it reports, then unplug and replug sen-N1's cable |
| No alerts after step 5 | Check step 4's log says LIVE on eth0, and that you ran the curl lines on ep-01 (the prompt shows parallax@ep-01) |
| Step 8: no lab port shows UP | Check the cable from arx's lab port into rsw-01 port 5. Both ends' lights should be on |
| Step 8: the address is missing after the restart | Run sudo ifup LAB-PORT and read the error. "Unknown interface" means a typo in the port name in /etc/network/interfaces.d/vela-lab |
| arx has a desktop (NetworkManager) and step 8 did nothing | Instead, run: sudo nmcli con add type ethernet ifname LAB-PORT con-name vela-lab ipv4.method manual ipv4.addresses 10.44.0.10/24 connection.autoconnect-priority 10 |
| arx shows no sen-N1 after step 11 | On sen-N1, check the VELA_FORWARD_URL line reads http://10.44.0.10:8040/api/ingest, then sudo systemctl restart vela. From sen-N1, ping -c 2 10.44.0.10 should answer |
| Lab addresses stop working while adm-01 is also on another network | That network probably uses 10.44.0.x too. Disconnect adm-01 from it and try again |
| Alert times are wrong | The Pi has no clock without internet: sudo date -s "2026-12-13 19:00" with the real time |

### Why the sensor has its own dashboard at all

Today's sensor software keeps a short-term copy of its events so it can run
alone. This guide uses it only for the Part A self-check; arx is the
place analysts work. A sensor-only build (no local dashboard) is an open
item.

### Back to TEST mode

On sen-N1: sudo nano /etc/vela/vela.env, set VELA_MODE=TEST, empty
VELA_CAPTURE_IFACE and VELA_LIVE_ACK, add the line COMPOSE_PROFILES=test
back, save, and run sudo systemctl restart vela.

### Why adm-01 is never the watched endpoint

The admin console is where you control the lab, so it stays outside what
analysts investigate, as in a real SOC. ep-01 is the machine under watch.

### Authorization

The lab network here is one you own and control (hard rule 1). In a program
with participants, record the administrator sign-off first
([classroom-use.md](../classroom-use.md)). Never connect this station to a
school or district wall jack, switch or Wi-Fi.

### Other ways to build the reference station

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
