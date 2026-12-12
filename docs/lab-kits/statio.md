# Admin Guide: Statio ("Hello, World!")

The smallest Vela station: one network sensor (sen-N1), one watched
endpoint (ep-01), one router-and-switch (rsw-01) and your admin console
(adm-01). A **station** is the whole Vela setup, like a workbench; the
devices are the tools on it. Follow the steps in order. Each step says what
to do, the command to run, and what you should see.

| Device | Role | Hardware |
|---|---|---|
| sen-N1 | Network sensor: captures traffic, runs the Vela dashboard | Raspberry Pi 5, 4 GB |
| ep-01 | Endpoint: the machine being watched | A spare Raspberry Pi 5 (2 GB is fine) |
| rsw-01 | Router and switch in one box | MikroTik hAP ax³ |
| adm-01 | Admin console: you run everything from here; it is never watched | Your Windows PC |

> **Why this lab is wired.** A "home router" does three **jobs** in one box:
> **routing** (between networks), **switching** (between its own ports) and
> **wireless** (the access point). Most routers switch to some degree, and
> many switches route (Layer 3 switches), so think of these as roles, not
> separate boxes. rsw-01 keeps the routing and switching jobs. Step 8 strips
> the "home router" of one leg by turning its Wi-Fi off on purpose; not
> every router has wireless anyway. Later kits split the jobs into rtr-01
> (router) and sw-01 (switch), and add ap-01 (access point).

**You need:** the four devices above · Active Cooler, 27 W power supply and
a microSD card for each Pi · 3 Ethernet cables · your phone hotspot (for the
install only).

---

## Step 1. Flash the sensor's card (sen-N1)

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
- Wireless LAN: your **phone hotspot** name and password, country **US**
- Locale: time zone **America/Los_Angeles**, keyboard **us**
- Services tab: **Enable SSH**, use password authentication

Click **Save**, then **Yes** to write.

**You should see:** "Write Successful" after about 5 minutes.

## Step 2. Flash the endpoint's card (ep-01)

Put the second microSD card in adm-01 and repeat step 1 with two changes:

- Hostname: **ep-01**
- Wireless LAN: **leave it off** (the endpoint only ever uses the lab network)

**You should see:** "Write Successful".

## Step 3. First boot of sen-N1 (Ethernet unplugged)

Put the sen-N1 card in the 4 GB Pi. Fit the Active Cooler. **Do not plug in
an Ethernet cable yet.** Turn on your phone hotspot. Plug in the Pi's power.

Connect adm-01 to the same phone hotspot. Wait 3 minutes.

**You should see:** the Pi listed as a connected device on your phone's
hotspot screen.

## Step 4. Log in to sen-N1

On adm-01, open **PowerShell** and run:

```
ssh parallax@sen-N1.local
```

Type **yes** if it asks about a fingerprint, then your password.

**You should see:** a prompt ending in

```
parallax@sen-N1:~ $
```

## Step 5. Install Vela (one line)

In the same PowerShell window (you are now on sen-N1), run:

```
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role station --name sen-N1
```

Leave it running. It takes **20 to 30 minutes**. Do steps 6 to 8 while you
wait, then come back to this window.

**You should see at the end:** lines starting with "== 6/6" and no red
error, then the prompt again.

## Step 6. Get WinBox

On adm-01, download **WinBox** for Windows from
https://mikrotik.com/download and open it.

## Step 7. Connect adm-01 to the hAP ax³

1. Plug the hAP ax³ into power.
2. Plug an Ethernet cable from adm-01 into **port 2**. Leave **port 1**
   (the internet port) **empty**.

adm-01 stays on the hotspot Wi-Fi too; that's fine.

## Step 8. Set up rsw-01

1. In WinBox, open the **Neighbors** tab. Click the router that appears.
   Login: **admin**. Password: the one printed on the router's sticker.
   Click **Connect**.
2. When it asks, set a new admin password and write it down.
3. Click **New Terminal** in the left menu. Paste this one line and press
   Enter:

```
/system identity set name=rsw-01; /interface wifi disable [find]; /ip dhcp-server network set [find] gateway=""
```

**You should see:** the terminal prompt change to

```
[admin@rsw-01] >
```

That named the box rsw-01, turned its Wi-Fi off, and stopped it giving
anyone a route to the internet.

## Step 9. Check Vela is running (TEST mode)

Back in PowerShell on sen-N1 (after step 5 finished), run:

```
curl -s localhost:8040/api/health; echo
```

**You should see:** a line that contains

```
"ok": true
```

## Step 10. Cable the lab

1. Plug an Ethernet cable from sen-N1 into **port 3**.
2. Put the ep-01 card in the spare Pi, plug an Ethernet cable from it into
   **port 4**, and power it on.

adm-01 stays on port 2. All three now share the closed lab network. Wait 2
minutes for ep-01 to boot.

## Step 11. Open the dashboard: Hello, Vela

On adm-01, open a browser and go to:

```
http://sen-N1.local:8040
```

**You should see:**

- A **TEST · SANDBOX** banner with a dashed line under the top bar
- The story bar moving through Quiet, Recon, Password guessing, Web attack,
  Objective
- A new alert about every 40 seconds

**Hello, Vela works.** Vela is installed and running.

## Step 12. Switch to LIVE mode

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

## Step 13. Hello, network

Open a **second** PowerShell window on adm-01 and log in to the endpoint:

```
ssh parallax@ep-01.local
```

On ep-01, run these three lines one at a time:

```
curl -A "nmap-test" http://sen-N1.local:8040/
```

```
curl "http://sen-N1.local:8040/?q=1'%20or%201=1"
```

```
curl -d "user=demo&password=demo" http://sen-N1.local:8040/login
```

Look at the dashboard in your browser.

**You should see:** the banner now says **LIVE** with a pulsing dot, and
three new alerts with **ep-01's** lab address as the source:

- VELA Web scanner user-agent seen
- VELA SQL injection attempt in a web request
- VELA Password sent over plain HTTP

**Hello, network works.** The endpoint did something on the lab network,
and the sensor saw it on the wire. (The three lines only send harmless test
text. They attack nothing.)

## Step 14. First exercise: what can one sensor see?

1. Write down a guess: will Vela alert when ep-01 talks to **rsw-01**
   instead of sen-N1?
2. On ep-01, run:

```
ping -c 4 rsw-01
```

3. Look at the dashboard.

**You should see:** nothing new. rsw-01's switch sends ep-01's traffic only
to rsw-01, never to sen-N1's port, so the sensor never sees it.

Real security teams solve this with a **mirror port** that copies traffic
to the sensor. The hAP ax³ can't mirror ports in hardware, so that comes
with a later kit and its own switch (sw-01).

## Done

Statio is complete. To put sen-N1 back in TEST mode, see "Back to TEST
mode" in the reference below.

---

## Reference

Background and options. You don't need this to finish the steps above.

### If something goes wrong

| Problem | Fix |
|---|---|
| ssh can't find sen-N1.local | Wait 2 more minutes. Still failing: on your phone's hotspot screen, find the Pi's address and use ssh parallax@ followed by that address |
| ssh can't find ep-01.local | Check ep-01's cable is in port 4 and wait 2 more minutes. Still failing: in WinBox, open IP → DHCP Server → Leases and use ep-01's address |
| The install stops with an error | Run the same install line again; it is safe to repeat |
| Browser can't open sen-N1.local:8040 | On sen-N1, run hostname -I and use the first address it prints, with :8040 after it |
| Sensor log starts with REFUSING | Read the message: it names the safety check. "eth0 carries the default route" means rsw-01 is still handing out a gateway; repeat step 8 part 3, then unplug and replug sen-N1's cable |
| No alerts after step 13 | Check step 12's log says LIVE on eth0, and that you ran the curl lines on ep-01 (the prompt shows parallax@ep-01) |
| ping can't find rsw-01 | Use rsw-01's address from WinBox (IP → Addresses) instead |
| Alert times are wrong | The Pi has no clock without internet: sudo date -s "2026-12-13 19:00" with the real time |

### Back to TEST mode

Open the settings file with sudo nano /etc/vela/vela.env, set
VELA_MODE=TEST, empty VELA_CAPTURE_IFACE and VELA_LIVE_ACK, add the line
COMPOSE_PROFILES=test back, save, and run sudo systemctl restart vela.

### Why the Ethernet cable stays out until step 10

If sen-N1 is wired to rsw-01 during the install, it may try to reach the
internet through rsw-01, which has no internet. The install then fails.

### Why adm-01 is never the watched endpoint

The admin console is where you control the lab, so it stays outside what
analysts investigate, as in a real SOC. ep-01 is the machine under watch.

### Authorization

The lab network here is one you own and control (hard rule 1). In a program
with participants, record the administrator sign-off first
([classroom-use.md](../classroom-use.md)). Never connect this kit to a school
or district wall jack, switch or Wi-Fi.

### Other ways to build Statio

- **No spare Pi for ep-01:** any laptop on port 4 works as the endpoint;
  run the step 13 curl lines there (on Windows, type curl.exe).
- **Direct cable, no router:** sen-N1 and one endpoint joined by one
  Ethernet cable. On sen-N1, give eth0 a link-local address with
  sudo nmcli con add type ethernet ifname eth0 con-name vela-lab ipv4.method link-local ipv6.method link-local autoconnect-priority 10
  then plug in the cable.
- **Pi 5 8 GB** is the reference sensor. 4 GB is being benchmarked (SPEC
  Q21). 2 GB is too small for a sensor but fine for an endpoint.
- **NVMe on an M.2 HAT+** instead of microSD: faster and longer-lasting;
  see [reference-lab.md](../reference-lab.md).
- **No hotspot:** install from the USB offline bundle
  ([runbook section 3A](../runbooks/phase-1-bring-up.md)).

### About this kit

Statio is the smallest Vela kit (name proposed). Every larger kit reuses
this sensor build. Next kit: **Turma**, two to four network sensors on one
switch. Full list: [lab-kits.md](../lab-kits.md).

### Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- Active Cooler: https://www.raspberrypi.com/products/active-cooler/
- 27W USB-C power supply: https://www.raspberrypi.com/products/27w-power-supply/
- MikroTik hAP ax³: https://mikrotik.com/product/hap_ax3
- WinBox and RouterOS downloads: https://mikrotik.com/download
- Suricata documentation: https://docs.suricata.io/
