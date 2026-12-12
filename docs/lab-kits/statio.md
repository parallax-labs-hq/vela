# Admin Guide: Statio ("Hello, World!")

One Vela station (vigil-N1) and one endpoint (your PC), on a closed lab
router (janus). Follow the steps in order. Each step says what to do, the
command to run, and what you should see.

> **Sensor and endpoint.** In Statio, vigil-N1 is **both**: it is the
> **sensor** (it captures traffic and runs the Vela dashboard) and the
> **endpoint** being watched (your PC sends its test traffic to it in step
> 11). Your PC is the admin console. In larger kits the roles split:
> sensors sit on switch mirror ports and watch many separate endpoints.
>
> **Why this lab is wired.** A "home router" does three **jobs** in one box:
> **routing** (between networks), **switching** (between its own ports) and
> **wireless** (the access point). Most routers switch to some degree, and
> many switches route (Layer 3 switches), so think of these as roles, not
> separate boxes. The hAP ax³ here is **janus**, the default name for one box
> doing both routing and switching (Janus, the Roman god of gateways, has two
> faces: one box, two jobs). Step 6 strips the "home router" of one leg by
> turning its Wi-Fi off on purpose; not every router has wireless anyway.
> When a kit splits the jobs across two boxes, they are **castor** (router)
> and **pollux** (switch). The access point (specula) returns as its own
> role in a later kit.

**You need:** Raspberry Pi 5 (4 GB) with Active Cooler, 27 W power supply
and microSD card · MikroTik hAP ax³ · 2 Ethernet cables · your Windows PC ·
your phone hotspot (for the install only).

---

## Step 1. Flash the Pi's card

On your PC, open **Raspberry Pi Imager**
(get it from https://www.raspberrypi.com/software/). Put the microSD card in
your PC.

Choose:

- Device: **Raspberry Pi 5**
- OS: **Raspberry Pi OS (other) → Raspberry Pi OS Lite (64-bit)**
- Storage: your microSD card

When it asks about OS customisation, click **Edit settings** and fill in:

- Hostname: **vigil-N1**
- Username: **parallax**, and a password you will remember
- Wireless LAN: your **phone hotspot** name and password, country **US**
- Locale: time zone **America/Los_Angeles**, keyboard **us**
- Services tab: **Enable SSH**, use password authentication

Click **Save**, then **Yes** to write.

**You should see:** "Write Successful" after about 5 minutes.

*Already flashed it as vigil-01?* Keep going. After step 3 (log in with
vigil-01.local that one time), run this on the Pi, then log in again as
vigil-N1.local:

```
sudo raspi-config nonint do_hostname vigil-N1 && sudo reboot
```

## Step 2. First boot (Ethernet unplugged)

Put the card in the Pi. Fit the Active Cooler. **Do not plug in an Ethernet
cable yet.** Turn on your phone hotspot. Plug in the Pi's power.

Connect your PC to the same phone hotspot. Wait 3 minutes.

**You should see:** the Pi listed as a connected device on your phone's
hotspot screen.

## Step 3. Log in to the Pi from your PC

On your PC, open **PowerShell** and run:

```
ssh parallax@vigil-N1.local
```

Type **yes** if it asks about a fingerprint, then your password.

**You should see:** a prompt ending in

```
parallax@vigil-N1:~ $
```

## Step 4. Install Vela (one line)

In the same PowerShell window (you are now on the Pi), run:

```
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role station --name vigil-N1
```

Leave it running. It takes **20 to 30 minutes**. Do steps 5 and 6 while you
wait, then come back to this window.

**You should see at the end:** lines starting with "== 6/6" and no red
error, then the prompt again.

## Step 5. Get WinBox

On your PC, download **WinBox** for Windows from
https://mikrotik.com/download and open it.

## Step 6. Set up janus (the hAP ax³)

1. Plug the hAP ax³ into power.
2. Plug an Ethernet cable from your PC into **port 2** of the hAP ax³.
   Leave **port 1** (the internet port) **empty**.
3. In WinBox, open the **Neighbors** tab. Click the router that appears.
   Login: **admin**. Password: the one printed on the router's sticker.
   Click **Connect**.
4. When it asks, set a new admin password and write it down.
5. Click **New Terminal** in the left menu. Paste this one line and press
   Enter:

```
/system identity set name=janus; /interface wifi disable [find]; /ip dhcp-server network set [find] gateway=""
```

**You should see:** the terminal prompt change to

```
[admin@janus] >
```

That named the router janus, turned its Wi-Fi off, and stopped it giving
anyone a route to the internet.

## Step 7. Check Vela is running (TEST mode)

Back in PowerShell on the Pi (after step 4 finished), run:

```
curl -s localhost:8040/api/health; echo
```

**You should see:** a line that contains

```
"ok": true
```

## Step 8. Plug the Pi into janus

Plug an Ethernet cable from the Pi into **port 3** of the hAP ax³.

Your PC stays on port 2. Your PC and the Pi now share the closed lab
network. The Pi still uses the hotspot Wi-Fi as its only way out.

## Step 9. Open the dashboard: Hello, Vela

On your PC, open a browser and go to:

```
http://vigil-N1.local:8040
```

**You should see:**

- A **TEST · SANDBOX** banner with a dashed line under the top bar
- The story bar moving through Quiet, Recon, Password guessing, Web attack,
  Objective
- A new alert about every 40 seconds

**Hello, Vela works.** Vela is installed and running.

## Step 10. Switch to LIVE mode

In PowerShell on the Pi, open the settings file:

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

## Step 11. Hello, network

Open a **second** PowerShell window on your PC (not on the Pi). Run these
three lines one at a time:

```
curl.exe -A "nmap-test" http://vigil-N1.local:8040/
```

```
curl.exe "http://vigil-N1.local:8040/?q=1'%20or%201=1"
```

```
curl.exe -d "user=demo&password=demo" http://vigil-N1.local:8040/login
```

Look at the dashboard in your browser.

**You should see:** the banner now says **LIVE** with a pulsing dot, and
three new alerts from your PC's lab address:

- VELA Web scanner user-agent seen
- VELA SQL injection attempt in a web request
- VELA Password sent over plain HTTP

**Hello, network works.** Your PC did something on the lab network, and
Vela saw it on the wire. (The three lines only send harmless test text. They
attack nothing.)

## Step 12. First exercise: what can one sensor see?

1. Write down a guess: will Vela alert when your PC talks to **janus**
   instead of the Pi?
2. In the second PowerShell window, run:

```
ping janus
```

3. Look at the dashboard.

**You should see:** nothing new. janus's switch sends your PC's traffic only
to janus, never to the Pi's port, so the Pi never sees it.

Real security teams solve this with a **mirror port** that copies traffic to
the sensor. The hAP ax³ can't mirror ports in hardware, so that comes with a
later kit.

## Done

Statio is complete. To put the Pi back in TEST mode, see "Back to TEST mode"
in the reference below.

---

## Reference

Background and options. You don't need this to finish the steps above.

### If something goes wrong

| Problem | Fix |
|---|---|
| ssh says it can't find vigil-N1.local | Wait 2 more minutes. Still failing: on your phone's hotspot screen, find the Pi's address and use ssh parallax@ followed by that address |
| The install stops with an error | Run the same install line again; it is safe to repeat |
| Browser can't open vigil-N1.local:8040 | On the Pi, run hostname -I and use the first address it prints, with :8040 after it |
| Sensor log starts with REFUSING | Read the message: it names the safety check. "eth0 carries the default route" means janus is still handing out a gateway; repeat step 6 part 5, then unplug and replug the Pi's cable |
| No alerts after step 11 | Check step 10's log says LIVE on eth0, and that your PC's cable is in janus |
| ping janus says it can't find janus | Expected on some PCs; the exercise still works. Use janus's address from WinBox (IP → Addresses) instead |
| Alert times are wrong | The Pi has no clock without internet: sudo date -s "2026-12-13 19:00" with the real time |

### Back to TEST mode

Open the settings file with sudo nano /etc/vela/vela.env, set
VELA_MODE=TEST, empty VELA_CAPTURE_IFACE and VELA_LIVE_ACK, add the line
COMPOSE_PROFILES=test back, save, and run sudo systemctl restart vela.

### Why the Ethernet cable stays out until step 8

If the Pi is wired to janus during the install, it may try to reach the
internet through janus, which has no internet. The install then fails.

### Authorization

The lab network here is one you own and control (hard rule 1). In a program
with participants, record the administrator sign-off first
([classroom-use.md](../classroom-use.md)). Never connect this kit to a school
or district wall jack, switch or Wi-Fi.

### Other ways to build Statio

- **Direct cable, no router:** Pi and PC joined by one Ethernet cable. On
  the Pi, give eth0 a link-local address with
  sudo nmcli con add type ethernet ifname eth0 con-name vela-lab ipv4.method link-local ipv6.method link-local autoconnect-priority 10
  then plug in the cable. The PC gives itself an address automatically.
  Everything the PC sends on that cable reaches the Pi.
- **Pi 5 8 GB** is the reference station. 4 GB is being benchmarked (SPEC
  Q21). 2 GB is too small.
- **NVMe on an M.2 HAT+** instead of microSD: faster and longer-lasting;
  see [reference-lab.md](../reference-lab.md).
- **No hotspot:** install from the USB offline bundle
  ([runbook section 3A](../runbooks/phase-1-bring-up.md)).

### About this kit

Statio is the smallest Vela kit (name proposed: Latin "post, outpost").
Every larger kit reuses this station. Next kit: **Turma**, two to four
stations on one switch. Full list: [lab-kits.md](../lab-kits.md).

### Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- Active Cooler: https://www.raspberrypi.com/products/active-cooler/
- 27W USB-C power supply: https://www.raspberrypi.com/products/27w-power-supply/
- MikroTik hAP ax³: https://mikrotik.com/product/hap_ax3
- WinBox and RouterOS downloads: https://mikrotik.com/download
- Suricata documentation: https://docs.suricata.io/
