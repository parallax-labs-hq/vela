# Provision sen-H1: the honeypot (draft)

> **Draft (2026-12-19).** Built and tested in a lab copy (OpenCanary 0.9.10
> and a real Vela store); not yet run on lab hardware. Report anything that
> differs.

This guide builds **sen-H1**, the honeypot: a decoy that looks like a small
file server and has no real job. Nobody has a reason to touch it, so
**every touch is an alert**: a scan, a sign-in attempt, a web page opened.
It answers on the lab network only and sends each touch to the Vela server
(vela-01), where it shows with the other alerts. It is built **once** and
serves every lab that uses it (AP Cybersecurity Projects 4, 15 and 16).

Two scripts do the work:

| Script | What it does |
|---|---|
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | Names the device, sets its fixed lab address, updates it, moves admin ssh to port 2222, installs OpenCanary (the fake services) and vela-honeypot (the reporter), and starts both. Safe to run again. |
| [scripts/vela-check.sh](../../scripts/vela-check.sh) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |

**What sen-H1 ends up with**

| Item | Value |
|---|---|
| Name | sen-H1 (px-sen-H1 for a demo device; sen-H2 for a second one) |
| Hardware | Any 64-bit Debian 13 device with 2 GB or more: a Raspberry Pi 5 (2 GB is enough) or a mini PC |
| Lab port | IPv4 **10.44.0.45** (px: 10.44.0.145; sen-H2 .46), no gateway, no DNS, IPv6 off |
| Fake services | On the lab address only: **SSH** (port 22), **FTP** (21, the "file share"), **telnet** (23) and a **web sign-in page** for a storage box (80). Every sign-in is refused, and every attempt is recorded |
| Admin ssh | **Port 2222** (ssh -p 2222 parallax@10.44.0.45), because the fake SSH has port 22 |
| Reports to | The Vela server at 10.44.0.10 (px: 10.44.0.110), port 8040. If the server is away, touches are held and sent when it is back |
| Services | **vela-opencanary** (the fake services) and **vela-honeypot** (the reporter), both under their own account vela-honeypot, starting at boot |
| Commands | **sudo vela-setup** (run the setup again) and **sudo vela-check** (check) |

<details>
<summary><b>What students see.</b> One alert per touch, with who, what port and what they typed.</summary>

Each touch reaches Vela as an alert named **VELA HONEYPOT: ...** with the
visitor's address and port, the service, and what they typed:

| Touch | Alert | Severity | ATT&CK |
|---|---|---|---|
| Opening a connection (SSH, telnet, FTP) | ... connection to the honeypot | Medium | T1046 Network Service Discovery |
| Opening the web page | Web page opened on the honeypot | Medium | T1046 |
| Any sign-in attempt | ... sign-in attempt on the honeypot, with the user name and password tried | High | T1110 Brute Force |
| An unusual web request | Unusual web request to the honeypot | Medium | T1190 |

The passwords tried are shown on purpose: they are made up by the red
cell for the lab, and seeing a brute-force list arrive is the lesson.
Never use a real password against the honeypot.

</details>

<details>
<summary><b>Cost on a Raspberry Pi 5.</b> About 60 MB of memory, idle between touches, about 150 MB of disk.</summary>

OpenCanary is one Python process (about 50 MB of memory) and the reporter
another (a few MB). Both sleep until something touches the honeypot. The
software takes about 150 MB of disk; the touch log rotates daily and keeps
a week. A 2 GB Pi 5 is plenty, so a spare 2 GB Pi is a good honeypot.

</details>

## Build it

### Step 1. Install the system

- **A mini PC:** use the auto-install USB ([build the drive](auto-install-usb.md), then [install a device](auto-install-device.md)) and pick
  **sen-Hn Honeypot** in its menu. Type **sen-H1** (or px-sen-H1) as the
  hostname. The first start runs the setup by itself; go to step 3.
- **A Raspberry Pi:** follow [Provision sen-N1](provision-sen-n1.md)
  steps 1 to 5 (kit, Imager, first boot on the update network, log in,
  get the scripts) with the hostname **sen-H1**, then come back for step 2.

### Step 2. Run the setup script

On sen-H1, on the update network, run:

```
sudo bash vela-setup.sh --name sen-H1
```

For a demo device, use **--name px-sen-H1**. It takes 10 to 20 minutes.
Admin ssh moves to port 2222 near the end: the session you are in stays
open, and from now on you log in with **ssh -p 2222 parallax@sen-H1.local**.

**You should see:** seven sections, "== 1/7" to "== 7/7", then **Done.
sen-H1 is provisioned.** Step 6 shows "Honeypot on: fake SSH 22, FTP 21,
telnet 23 and a web sign-in page on 80".

### Step 3. Restart and check

```
sudo reboot
```

Log in again on port 2222 and run **sudo vela-check**. Before the lab
cable is in, the fake services show FAIL ("Nothing on 10.44.0.45:22"):
they wait for the lab address. That is expected.

## Connect to the lab and check

### Step 4. Cable and test

1. Plug sen-H1's lab port into rsw-01 (any lab port) or sw-01, and turn
   off the update network (unplug the USB Wi-Fi adapter on a PC, or
   **sudo nmcli radio wifi off** on a Pi).
2. Run **sudo vela-check** again (ssh -p 2222 parallax@10.44.0.45 from
   adm-01). **You should see:** READY, with "Vela server answers at
   http://10.44.0.10:8040".
3. Touch it from adm-01: open **http://10.44.0.45/** in a browser and sign
   in with any made-up name and password.

**You should see:** on the Vela wall, two alerts from sen-H1: "VELA
HONEYPOT: Web page opened on the honeypot" and "VELA HONEYPOT: Web
sign-in attempt on the honeypot" with the made-up name.

## Reference

### Troubleshooting

| Symptom | Fix |
|---|---|
| vela-check: "Nothing on 10.44.0.45:22" | The lab cable is out or the lab address is not up. Plug it in; OpenCanary retries every 5 seconds |
| No alerts on the Vela wall | vela-check's "Vela server answers" line. If it warns, check vela-01 is on and cabled. Touches are held (up to 5,000) and sent when it is back. journalctl -u vela-honeypot shows "cannot reach" and "server reached again" |
| ssh to sen-H1 refused | Admin ssh is on port 2222: ssh -p 2222 parallax@10.44.0.45 |
| You want to see the raw touches | sudo tail -f /var/log/vela-honeypot/opencanary.json |

### Files

| File | What it is |
|---|---|
| /etc/opencanaryd/opencanary.conf | The fake services (rewritten by vela-setup on every run) |
| /etc/vela/honeypot.env | The reporter's settings: name and the Vela server's address |
| /opt/vela-honeypot | OpenCanary (its own Python environment) and the reporter |
| /var/log/vela-honeypot/opencanary.json | Every touch, one line each; rotated daily, a week kept |

### Authorization

The honeypot only answers on the closed lab network and only records what
is sent to it. It never reaches out to anything except the Vela server.
Classroom use follows [Classroom use](../classroom-use.md).

### Official links

- OpenCanary: https://github.com/thinkst/opencanary
- OpenCanary documentation: https://opencanary.readthedocs.io/
