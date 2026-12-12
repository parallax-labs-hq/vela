# Admin Guide: Statio, the single-station kit ("Hello, World!")

The smallest Vela deployment: **one Vela station and one endpoint.** Statio
proves that Vela is installed correctly and that it can see the lab network
it sits on, before any larger kit is built. Every other kit reuses this
station unchanged.

> **Status:** kit name **Statio** is a proposal (Latin "post, outpost";
> [names-to-confirm.md](../names-to-confirm.md)). The steps match the
> [Phase 1 bring-up runbook](../runbooks/phase-1-bring-up.md) and the
> one-line installer. The Pi's built-in access point is not automated yet,
> so this guide uses a wired lab link.

## 1. Outcomes

| Stage | Proof of success | Time |
|---|---|---|
| **Hello, Vela** (TEST mode) | Dashboard loads with the TEST banner; synthetic alerts arrive every 40 seconds | ~45 min (mostly install) |
| **Hello, network** (LIVE mode, own lab) | Three alerts appear that the endpoint caused, showing the endpoint's lab address | ~15 min |
| **First exercise** | Analysts explain what one sensor can and cannot see | 30–45 min |

## 2. Bill of materials

| Item | Specification | Notes | Official link |
|---|---|---|---|
| Vela station (vigil-01) | Raspberry Pi 5, 8 GB reference | 4 GB under evaluation (SPEC Q21); the vigil-01 benchmark decides. 2 GB is too small | [Raspberry Pi 5](https://www.raspberrypi.com/products/raspberry-pi-5/) |
| Cooling | Raspberry Pi Active Cooler | Required; the Pi throttles at 80–85 °C | [Active Cooler](https://www.raspberrypi.com/products/active-cooler/) |
| Power | Official 27 W USB-C supply | Under-powered Pis throttle and drop packets | [27W power supply](https://www.raspberrypi.com/products/27w-power-supply/) |
| Storage | microSD 32 GB+, or NVMe on M.2 HAT+ (reference) | microSD is fine for Statio | [M.2 HAT+](https://www.raspberrypi.com/products/m2-hat-plus/) |
| Endpoint | Any laptop or desktop with a browser and an Ethernet port (or USB Ethernet adapter) | Serves as admin console **and** the monitored endpoint | |
| Lab link | One Ethernet cable (layout A), or a small router with switch ports (layout B) | Layout B: any router with DHCP and its Wi-Fi off. Tonight's build uses a MikroTik hAP ax³ as castor | [hAP ax³](https://mikrotik.com/product/hap_ax3) |
| Install path (one of) | Internet via phone hotspot, or the USB offline bundle | Only during installation | [Runbook section 1](../runbooks/phase-1-bring-up.md) |
| Imaging tool | Raspberry Pi Imager on the endpoint | | [Raspberry Pi Imager](https://www.raspberrypi.com/software/) |

Approximate cost: one station (~$290–315, see [reference-lab.md](../reference-lab.md))
plus an endpoint the organization already owns.

## 3. Topology

**Layout A: direct cable (true minimum).** No network gear at all.

```
 phone hotspot (install only) ~~ Wi-Fi ~~ [vigil-01] eth0 ===== Ethernet ===== [endpoint]
                                          (uplink: wlan0)  (lab link: link-local addresses)
```

**Layout B: through a lab router (castor).** One extra device; matches
tonight's build and grows into Turma and Castra.

```
 phone hotspot (install only) ~~ Wi-Fi ~~ [vigil-01] eth0 ---+
                                                            [castor]  (Wi-Fi off, WAN port empty)
                                          [endpoint] -------+
```

In both layouts the lab link has **no route to the internet or to any school
network**. The station's only way out is its Wi-Fi uplink to the hotspot,
used for installation, and Vela never captures the uplink.

## 4. Authorization

The lab link is a network the organization fully controls (hard rule 1).
Record the administrator's sign-off before LIVE use in a program with
participants ([classroom-use.md](../classroom-use.md)). Never connect either
layout to a school or district wall jack, switch or Wi-Fi.

## 5. Build

### 5.1 Image the station

In Raspberry Pi Imager on the endpoint: device **Raspberry Pi 5**, OS
**Raspberry Pi OS (other) → Raspberry Pi OS Lite (64-bit)**, storage: your
card. When asked about OS customisation, choose to edit settings:

- Hostname: vigil-01
- Username: parallax, with a password you keep off any repo
- Wi-Fi: the phone hotspot (install only), with your country code
- Time zone and keyboard
- Services: SSH on, password login

Write the card (about 5 minutes), insert it, fit the cooler, and power on
with the Ethernet cable **unplugged** so the Pi joins the hotspot. (If it
is also wired to castor, the wired route wins and the install has no
internet.) Allow
2–3 minutes for first boot.

### 5.2 Install Vela (one line)

From the endpoint (also on the hotspot), connect over SSH:

```
ssh parallax@vigil-01.local
```

Answer yes to the fingerprint question the first time, then enter the
password.

Then on vigil-01:

```
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role station --name vigil-01
```

The installer adds Docker, builds the Vela containers on the Pi (20–30
minutes the first time), writes the settings file in TEST mode and starts
Vela. No internet? Use the USB bundle instead (runbook section 3A).
**Layout B:** set up castor (section 5.3) while this runs.

### 5.3 Connect the lab link

**Layout A (direct cable).** On vigil-01, give the Ethernet port a
link-local address so the two devices find each other with no router:

```
sudo nmcli con add type ethernet ifname eth0 con-name vela-lab ipv4.method link-local ipv6.method link-local autoconnect-priority 10
```

Plug the cable between vigil-01 and the endpoint. Windows and macOS assign
themselves a link-local address automatically when no router answers (allow
about a minute). Name resolution by vigil-01.local works across the cable.

**Layout B (castor).** Configure castor first, from the endpoint:

1. Install WinBox (official link below). Plug the endpoint into a LAN port
   (port 2 on the hAP ax³); leave the internet (WAN) port **empty**.
2. In WinBox, open **Neighbors**, select the router, log in as admin with
   the password printed on the device label, and set a new password when
   prompted.
3. Open **New Terminal** and paste this one line (RouterOS 7, hAP ax³):

```
/system identity set name=castor; /interface wifi disable [find]; /ip dhcp-server network set [find] gateway=""
```

   It names the router castor, turns both radios off, and stops castor
   handing out a default gateway, so lab devices never route through it.
   castor keeps MikroTik's default lab addressing and DHCP.

Then plug vigil-01's Ethernet port into another LAN port.

## 6. Hello, Vela (TEST mode)

On vigil-01:

```
curl -s localhost:8040/api/health; echo
```

Expected: a line containing "ok": true and an events_stored count that grows.

On the endpoint, open:

```
http://vigil-01.local:8040
```

Success looks like:

- The **TEST · SANDBOX** banner and dashed rule under the top bar
- The story bar stepping through scenario 001 (Quiet, Recon, Password
  guessing, Web attack, Objective)
- A new alert roughly every 40 seconds in the alert queue
- Station health for vigil-01 showing CPU, memory and temperature

TEST mode reads synthetic packet files; it touches no network. If this
works, Vela is installed correctly.

## 7. Hello, network (LIVE mode on the lab link)

Switch vigil-01 to watch the lab link. Edit the settings file:

```
sudo nano /etc/vela/vela.env
```

Set these lines (the rest stay as they are):

```
VELA_MODE=LIVE
VELA_CAPTURE_IFACE=eth0
VELA_UPLINK_IFACE=wlan0
VELA_LIVE_ACK=lab-network-only
VELA_LAB_GATEWAY=no
```

Delete the line COMPOSE_PROFILES=test (it starts the synthetic replay), save,
and restart:

```
sudo systemctl restart vela
sudo docker logs vela-vela-sensor-1 | tail -3
```

Expected: "vela-sensor: LIVE mode on lab interface eth0". If the log starts
with REFUSING, the message names the safety check that stopped it (most
often: eth0 carries the default route; see section 9).

Now generate three harmless test signatures **from the endpoint** toward the
station. On Windows, open PowerShell and run each line (curl.exe ships with
Windows 10 and 11):

```
curl.exe -A "nmap-test" http://vigil-01.local:8040/
curl.exe "http://vigil-01.local:8040/?q=1'%20or%201=1"
curl.exe -d "user=demo&password=demo" http://vigil-01.local:8040/login
```

On macOS or Linux, use curl without the .exe.

Within a few seconds the alert queue shows, with the endpoint's lab address
as the source:

| Alert | Teaching rule |
|---|---|
| VELA Web scanner user-agent seen | 1100004 |
| VELA SQL injection attempt in a web request | 1100005 |
| VELA Password sent over plain HTTP | 1100006 |

The banner now shows **LIVE** with the pulsing dot. That is Hello, World:
the endpoint did something, and Vela saw it on the wire.

These requests carry known test strings only; they exploit nothing. They are
the lab equivalent of an IDS "test my sensor" check.

## 8. First exercise: what can one sensor see?

Goal: analysts discover that a sensor sees only traffic that reaches its own
port, which is why later kits use mirror ports.

1. **Predict.** Analysts write down which of these vigil-01 will alert on or
   show: (a) the endpoint browsing to vigil-01, (b) the endpoint pinging
   castor, (c) the endpoint opening castor's web page.
2. **Test (a).** Repeat one curl line from section 7. Alert appears.
3. **Test (b) and (c), layout B only.** From the endpoint:

```
ping castor
```

   and open castor's web page in a browser. Nothing appears in Vela.
4. **Explain.** castor's switch sends unicast traffic only to the port it is
   addressed to, so vigil-01 never receives it. (In layout A everything the
   endpoint sends on the cable reaches vigil-01, which is why layout A sees
   more with less gear.)
5. **Connect to industry.** How does a real SOC see traffic between other
   devices? Answer: a mirror (SPAN) port or a network tap feeding the sensor;
   see the [Admin Guide: Vela on an existing network](../existing-network.md)
   section 3. Note for tonight's gear: the hAP ax³ cannot mirror ports in
   hardware; the reference lab's CRS326 switch can.

Deliverable: a one-paragraph incident note per alert from section 7 (what,
source, rule, ATT&CK technique shown in the alert, recommended action).

## 9. Troubleshooting

| Symptom | Likely cause and fix |
|---|---|
| vigil-01.local does not resolve | Use the station's address: run hostname -I on vigil-01 and browse to that address on port 8040 |
| REFUSING: eth0 carries the default route | The lab link handed vigil-01 a gateway. Layout B: run the castor one-liner in section 5.3, then unplug and replug vigil-01. Do not set VELA_LAB_GATEWAY=yes unless castor is the station's intended gateway on a network you control |
| REFUSING: LIVE needs VELA_LIVE_ACK | The acknowledgement line is missing or misspelled |
| No alerts in LIVE after the curl lines | Confirm the requests went to vigil-01 (not castor) and that the sensor log says LIVE on eth0 |
| Alerts show wrong times | No internet, no clock: set it with sudo date -s "YYYY-MM-DD HH:MM" |
| Install slow or stuck building | First build on the Pi takes 20–30 minutes; keep the hotspot connected |

## 10. Return to TEST mode

```
sudo nano /etc/vela/vela.env
```

Set VELA_MODE=TEST, clear VELA_CAPTURE_IFACE and VELA_LIVE_ACK, add back
COMPOSE_PROFILES=test, then:

```
sudo systemctl restart vela
```

## 11. Next kit

**Turma** adds two to three more stations on a shared switch, so analysts can
compare what each station sees.

## Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi OS: https://www.raspberrypi.com/software/operating-systems/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- Active Cooler: https://www.raspberrypi.com/products/active-cooler/
- 27W USB-C power supply: https://www.raspberrypi.com/products/27w-power-supply/
- M.2 HAT+: https://www.raspberrypi.com/products/m2-hat-plus/
- MikroTik hAP ax³: https://mikrotik.com/product/hap_ax3
- WinBox (MikroTik configuration app): https://mikrotik.com/download/winbox
- Suricata documentation: https://docs.suricata.io/
- curl for Windows (built in; docs): https://curl.se/windows/
