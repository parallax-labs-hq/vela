# Getting software into a closed lab

A Vela lab is a **closed network**: the router's internet port stays empty,
and nothing on the lab network reaches the internet. Devices still need
software, security updates and fresh detection rules. This guide lists the
approved ways to bring them in, so the lab stays closed while it stays
current.

> **The rule.** The update network is for updates only. **It is never
> part of a lab.** Software comes in over a separate **update path**, never
> over the lab network. An update path is either a temporary connection to
> an **update network** (an internet connection that is not the lab and not
> a school or district network) or removable media.
>
> - Install and update **before or between** lab sessions, never during one.
> - While a device is on the update network, it is unplugged from the lab.
> - When the update is done, close the update path (Wi-Fi off, drive
>   removed) before the device goes back on the lab network.
> - No lab activity (dashboards, exercises, captures) ever runs over the
>   update network.

## 1. Choose an update path

| Option | Use it when | Devices | Main risk |
|---|---|---|---|
| A. Temporary update network (cable or Wi-Fi) | Quick installs and routine updates | sen-N1, vela-01 (USB adapter), adm-01 | A device sits on two networks at once |
| B. USB offline bundle | No update network is allowed, or the site is air-gapped | sen-N1, vela-01 | Removable media can carry malware |
| C. Vendor packages through adm-01 | Network gear firmware | rsw-01 and other MikroTik devices | Wrong package for the hardware |
| D. Local mirror on vela-01 (planned) | Many devices, one download | All Linux devices | vela-01 itself still needs option A or B |

Endpoints that exist only to be watched (ep-01 in the Reference range) do not need
updates during a lab. They stay on the lab network only.

## 2. Option A: temporary update network

Any internet connection the organization controls that is **not** the lab
and **not** a school or district network: for example a home or office
network, or a separate guest network at the administrator's own site. A
device joins it by cable (its built-in port or a USB Ethernet adapter) or
by Wi-Fi (built in or a USB Wi-Fi adapter), whichever it has.

**Set it up**

- **Raspberry Pi (sen-N1, vela-01):** in Raspberry Pi Imager, under OS
  customisation, enter the update network's name and password in
  **Wireless LAN**. The Pi joins it on first boot.
- **vela-01:** plug in the USB adapter when updating, and unplug it after.
  The adapter's settings live in vela-01's network configuration; see
  [runbook section 4](runbooks/phase-1-bring-up.md).
- **adm-01:** join the update network over Wi-Fi as usual.

**Install or update over it**

Unplug the device's lab Ethernet cable first, so the install uses the update
network and not the lab. Then run the install or update. Plug the cable back
in afterwards.

```
sudo apt update && sudo apt full-upgrade -y
```

Runs the operating system's updates on a Pi or on vela-01.

**Safety built into Vela, in case Wi-Fi is left on by mistake.** A sensor marks its Wi-Fi as the uplink
(VELA_UPLINK_IFACE=wlan0) and refuses to capture it in LIVE mode, so traffic
on the update network is never recorded. The lab router hands out no
gateway, so lab devices cannot reach the update network through the sensor.

**When done:** turn the device's Wi-Fi off (on a Pi: sudo nmcli radio wifi
off), turn the update network off, and only then plug the lab cable back
in.

## 3. Option B: USB offline bundle

Download everything once on a machine that has internet, carry it to the lab
on a USB drive, and install with no network at all.

**Build the bundle (on adm-01, at a site with internet):**

1. Install Docker Desktop and start it.
2. Format a USB drive as **exFAT** (the files are too big for FAT32).
3. Open PowerShell and run:

```powershell
cd $HOME\Downloads; Invoke-WebRequest "https://parallax-labs.org/get/vela.zip" -UseBasicParsing -OutFile vela.zip; Expand-Archive vela.zip . -Force; cd vela
powershell -ExecutionPolicy Bypass -File scripts\make-offline-bundle.ps1 -Out E:\vela-bundle
```

- The first line downloads the latest Vela and opens its folder.
- The script downloads Docker, builds the Vela images, saves current
  detection rules and copies Vela to the drive. Replace E: with
  the drive letter. Expect 1.5 to 2.5 GB.

**Install from it (on the device):**

```bash
lsblk
sudo mkdir -p /mnt/usb && sudo mount /dev/sda1 /mnt/usb
sudo bash /mnt/usb/vela-bundle/vela/scripts/vela-install.sh --role sensor --name sen-N1 --bundle /mnt/usb/vela-bundle
```

- lsblk lists drives; use the name it shows for the USB drive (often sda1).
- The second line mounts the drive at /mnt/usb.
- The third line installs Vela from the bundle. On vela-01, use
  --role server --name vela-01 --data /srv/vela instead.

For installing Debian itself with no network, plus Wi-Fi firmware and
Docker Engine, see [Offline Debian install USB](offline-debian-usb.md).

**Good practice:** keep one drive only for bundles, check the bundle's
SHA256SUMS file before installing, and rebuild the bundle when detection
rules are more than a few weeks old.

## 4. Option C: network gear firmware through adm-01

MikroTik routers and switches do not need internet to update. Download the
RouterOS package on adm-01 from MikroTik's official download page, then
upload it to the device from WinBox (**Files**, drag the .npk file in) and
reboot the device. Match the package to the device's architecture: the
RB5009 is **ARM 64**.

## 5. Option D: a local mirror on vela-01 (planned)

For classroom-scale labs, vela-01 can cache operating-system packages and Vela
images once and serve them to every device on the lab network (for example
apt-cacher-ng for packages and a local container registry for images). vela-01
still gets its own updates through option A or B. Not built yet.

## 6. What never counts as an update path

- **The lab router's internet port.** It stays empty.
- **A school or district network**, wired or Wi-Fi, without written
  permission from district IT (hard rule 1).
- **Bridging or sharing** a connection from adm-01 to the lab network.

## Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi OS updates: https://www.raspberrypi.com/documentation/computers/os.html
- Docker Desktop for Windows: https://docs.docker.com/desktop/setup/install/windows-install/
- Docker static binaries: https://download.docker.com/linux/static/stable/
- MikroTik downloads (RouterOS packages, WinBox): https://mikrotik.com/download
- RouterOS upgrading: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/
- Emerging Threats Open rules: https://rules.emergingthreats.net/open/
- apt-cacher-ng: https://www.unix-ag.uni-kl.de/~bloch/acng/
