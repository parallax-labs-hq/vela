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

> **Device names.** Every Vela device is named for its role, such as sen-H1, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-sen-H1 is 10.44.0.145. Type that name as the hostname and
> after **--name**; the script works out the address.

Two scripts do the work:

| Script | What it does |
|---|---|
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | Names the device, sets its fixed lab address, updates it, moves admin ssh to port 2222, installs OpenCanary (the fake services) and vela-honeypot (the reporter), and starts both. Safe to run again. |
| [scripts/vela-check.sh](../../scripts/vela-check.sh) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |

**What sen-H1 ends up with**

| Item | Value |
|---|---|
| Name | sen-H1 (sen-H2 for a second one) |
| Hardware | Any 64-bit Debian 13 device with 2 GB or more: a Raspberry Pi 5 (2 GB is enough) or a mini PC |
| Lab port | IPv4 **10.44.0.45** (sen-H2 .46), no gateway, no DNS, IPv6 off |
| Fake services | On the lab address only: **SSH** (port 22), **FTP** (21, the "file share"), **telnet** (23) and a **web sign-in page** for a storage box (80). Every sign-in is refused, and every attempt is recorded |
| Admin ssh | **Port 2222** (ssh -p 2222 labadmin@10.44.0.45), because the fake SSH has port 22 |
| Reports to | The Vela server at 10.44.0.10, port 8040. If the server is away, touches are held and sent when it is back |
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

- **A mini PC:** use the auto-install USB, as below.
- **A Raspberry Pi:** open **Raspberry Pi: flash and first boot** below.

<details>
<summary><b>Raspberry Pi: flash and first boot.</b> Instead of the mini PC steps.</summary>

**Assemble.** Fit the Active Cooler and the case. Leave the power supply unplugged.

**Flash the card.** On adm-01, install **Raspberry Pi Imager** 2.0 or later from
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
| Hostname | Hostname | **sen-H1** |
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

**First boot.** Put the card in the Pi. **No Ethernet cable yet.** Turn on the update
network, plug in the power and wait 5 minutes (it restarts once).

**Log in.** On adm-01, on the same update network:

**PowerShell**

```
ssh labadmin@sen-H1.local
```

Type **yes** at the fingerprint question, then the password.

**Get the scripts.** Prompt: labadmin@sen-H1:~ $

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done
```

Then go to [step 2](#step-2-run-the-setup-script).

</details>

**Mini PC: install with the auto-install USB.**

The quickest way: the **auto-install USB** installs Debian and runs this
guide's install and setup steps by itself. No drive yet? Make it first on
your Windows PC with the [Auto-install USB](auto-install-usb.md) guide. It
**erases sen-H1's internal disk**. 

1. Plug in the **USB adapter** for the update network (USB Ethernet cabled
   to your router, or USB Wi-Fi). Leave the **built-in port empty**: it
   becomes the lab port.
2. Plug in the auto-install USB and turn sen-H1 on. Open the one-time boot
   menu (**F9** on HP business PCs) and choose the USB entry that starts
   with **UEFI**.
3. Choose **Vela auto-install (erases the disk) ...** (the first line; the
   last line on a USB made before 2026-12-24), then
   **sen-Hn Honeypot (fake file server, reports to Vela)**.
4. Answer the screens it shows:

| Installer screen | Choose or type |
|---|---|
| Wireless network and passphrase | USB Wi-Fi only: the update network's name and password |
| Hostname | Filled in from the menu line you picked: **sen-H1**. Another number? Type it (for example **sen-H2**). A USB drive made before 2026-12-27 can show another device's name here: type the right one. Then **Continue** |
| What should this computer do with its second drive? | Only with a second drive: press **Enter** on **Leave it alone** |
| This computer has a hardware problem | Only if the check before the install finds one: a loose or failing drive, or bad memory. Nothing is erased yet. Choose **Turn the computer off to fix it**, do what the screen says, and start again from the USB drive |
| Write the changes to disks? | Check that it names sen-H1's internal disk, then **Yes** (highlighted). Wrong disk? **No**, and turn it off |
| Installation complete: take the USB drive out now | Before it, the bar can stand still for several minutes: wait. Then pull the USB drive out and choose **Continue** |
| VELA: this computer's drive is not answering | Only if the drive drops out during the install. Turn the computer off, unplug it, push the drive back in firmly, and start again from the USB drive |

5. After the restart, leave it on the update network. It sets itself up in
   20 to 40 minutes.

**You should see:** at the login prompt, **Vela: sen-H1 is provisioned
(first-start setup done)**. Then go to [step 3](#step-3-restart-and-check).

A USB drive built before 2026-12-24 stops at **DONE: sen-H1 is provisioned**
instead. That is finished too: press **Enter** for the login prompt.

<details>
<summary><b>It says FAILED.</b> Read the record, fix, run it again.</summary>

Log in as **labadmin** (**parallax** if the USB drive was built before
2026-12-23) and read the end of the record:

```
sudo tail -30 /var/log/vela-firstboot.log
```

| Last line says | Fix |
|---|---|
| the internet reaches this device through ... the port that becomes the lab port | The update network used the built-in port. Plug the USB adapter into the update network, unplug the built-in port, and restart |
| more than one wired port | Run it again with **--lab-iface** and the built-in port's name (for example eno1) |
| is not a role name this script provisions | The hostname was mistyped. Run it again with **--name sen-H1** |

It also runs by itself at every start until it succeeds. To run it now:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | sen-H1 | Use this role name (and rename the server) |
| **--lab-iface** | eno1 | The built-in wired port |

```
sudo vela-firstboot
```

</details>

### Step 2. Run the setup script

On sen-H1, on the update network, run:

```
sudo bash vela-setup.sh --name sen-H1
```

It takes 10 to 20 minutes.
Admin ssh moves to port 2222 near the end: the session you are in stays
open, and from now on you log in with **ssh -p 2222 labadmin@sen-H1.local**.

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
2. Run **sudo vela-check** again (ssh -p 2222 labadmin@10.44.0.45 from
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
| Vela shows **HARDWARE** at the top, or vela-check has a line that starts with **Hardware:** | The line says which part and what to do. See every check: sudo vela-hardware. After the repair, clear the old errors: sudo vela-hardware fixed |
| vela-check: "Nothing on 10.44.0.45:22" | The lab cable is out or the lab address is not up. Plug it in; OpenCanary retries every 5 seconds |
| No alerts on the Vela wall | vela-check's "Vela server answers" line. If it warns, check vela-01 is on and cabled. Touches are held (up to 5,000) and sent when it is back. journalctl -u vela-honeypot shows "cannot reach" and "server reached again" |
| ssh to sen-H1 refused | Admin ssh is on port 2222: ssh -p 2222 labadmin@10.44.0.45 |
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
