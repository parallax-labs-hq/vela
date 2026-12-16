# Provision srv-01: the lab services server (DRAFT)

> **DRAFT for review (2026-12-16).** The srv-01 role in the setup script is
> new and has not run on real hardware yet. If what you see differs from a
> "You should see" line, report it, and the guide gets fixed.

srv-01 is the range's **lab services server**. Its one job today is **lab
DNS**: it answers "where is this name?" for the lab network, so a device can
reach **vela-01** or **store.snapgram.example** by name instead of by
address. Labs about name lookups (and attacks that fake the answers) need a
real DNS server to compare against. A big range gives srv-01 its own box,
because every box has one job; a small range may skip it.

This guide builds srv-01 once, from a Debian 13 server install to a checked
DNS server with its fixed lab address, and every range then uses it as it
is. Allow about 30 minutes, most of it waiting for the install and the
setup script.

**Scripts** (from the official Vela repository)

| Script | What it does |
|---|---|
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | Names the device, sets its fixed lab address, keeps it from routing between networks, updates it, and sets up the lab DNS server (dnsmasq) on the lab port only. Safe to run again |
| [scripts/vela-check.sh](../../scripts/vela-check.sh) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide, including that the lab DNS answers, and ends with READY or NOT READY |

**What srv-01 ends up with**

| Setting | Value |
|---|---|
| Name | srv-01 (demo device: px-srv-01) |
| System | Debian 13 with no desktop (a server install), fully updated |
| Lab address | **10.44.0.11**, subnet mask 255.255.255.0, no gateway, no DNS (demo device: 10.44.0.111) |
| Lab DNS | **dnsmasq** from Debian, on the lab port only, port 53. It never forwards a question to the internet (the lab is closed) and never hands out addresses (rsw-01 does that) |
| Names it answers | Every role name in the [address plan](../range-builds.md), short and under the lab domain (**vela-01** and **vela-01.lab.parallax-labs.org** are 10.44.0.10; **px-** names are 100 higher), and **store.snapgram.example** and **store.lab.example** for the practice store on ep-10 (10.44.0.70) |
| Your own names | **/etc/vela/lab-names**: one line per name, which the setup script never changes |
| Other names | Refused or "no such name". srv-01 knows lab names only |

**Hardware.** We use an HP ProDesk mini PC. Any 64-bit computer with a
wired network port works; lab DNS needs almost nothing (dnsmasq uses about
10 MB of memory and no measurable processor time), so a **Raspberry Pi 5
2GB** works too. On a Pi, follow
[Provision ep-01](provision-ep-01.md) steps 1 to 6 with **--name srv-01**
instead of ep-01, then come back for step 3 here.

> **Authorized use only.** srv-01 belongs on the closed lab network only.
> Never connect its lab port to a school, district or home network, where
> a second DNS server would confuse real devices.

---

## Step 1. Install Debian 13 and run the setup

Choose one way. The auto-install USB does steps 1 and 2 by itself.

**A. With the auto-install USB (fastest).** Follow
[Auto-install USB](auto-install-usb.md) steps 4 and 5: in its boot menu
choose **srv-NN Lab services server (lab DNS)** and keep the hostname
**srv-01** (or type **px-srv-01** for a demo device). When the device says
it is provisioned, go to **step 3** of this guide.

**B. By hand.** Install Debian 13 from the
[Offline Debian install USB, Part 3](../offline-debian-usb.md#part-3-install-debian-on-the-new-computer)
with these values, then come back here for step 2:

| Installer screen | Choose or type |
|---|---|
| Before you start | Connect the **update network** with a USB Ethernet adapter. srv-01's built-in port becomes its lab port |
| Hostname | **srv-01** (demo device: **px-srv-01**) |
| Software selection | Only **SSH server** and **standard system utilities**. No desktop and no **web server** |

## Step 2. Get the scripts and run the setup (by hand only)

Skip this step if you used the auto-install USB.

1. Log in as **parallax**. Give apt Debian's online package archive and
   install curl, the download tool the next line uses. These lines are the
   same as [Provision ep-10, step 4](provision-ep-10.md#step-4-get-the-scripts-and-run-the-setup),
   items 1 and 2:

```
printf 'Types: deb\nURIs: http://deb.debian.org/debian\nSuites: trixie trixie-updates\nComponents: main non-free-firmware\nSigned-By: /usr/share/keyrings/debian-archive-keyring.gpg\n\nTypes: deb\nURIs: http://security.debian.org/debian-security\nSuites: trixie-security\nComponents: main non-free-firmware\nSigned-By: /usr/share/keyrings/debian-archive-keyring.gpg\n' | sudo tee /etc/apt/sources.list.d/debian.sources
```

```
sudo sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list
```

```
sudo apt update
```

```
sudo apt install -y curl
```

2. Download both scripts from the official Vela repository through
   GitHub's API, which always serves the newest version:

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -H "Accept: application/vnd.github.raw" -o $s https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts/$s; done
```

3. Run the setup script. On the guides site, fill in the options below and
   the command updates to match:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | srv-01 (required) | The role name. px-srv-01 for a demo device |
| **--asset** | Janus | The name on the device's sticker. Stored as the pretty hostname; the hostname stays the role name |
| **--lab-iface** | enp1s0 | The wired lab port. Only needed when srv-01 has more than one wired port |

```
sudo bash vela-setup.sh --name srv-01
```

**You should see:** steps **1/7** to **7/7**, a line **Lab DNS on:
enp1s0 only, 173 lab names** (your port name),
and at the end **Done. srv-01 is provisioned**.

## Step 3. Close the update path, restart and check

1. Unplug the USB Ethernet adapter (the update network).
2. Restart srv-01:

```
sudo reboot
```

3. Log in again as **parallax** and run:

```
sudo vela-check
```

**You should see:** PASS lines including **Lab DNS running** and **Lab
DNS settings: lab port ... only, never forwards questions**, and a last
line starting with **READY**. Until srv-01 is cabled to the range, one
WARN is expected: **Lab cable not connected**. A second one, **Lab DNS not
tested**, can appear too while the lab address waits for the cable.

## Join the range

Plug srv-01's lab port into the range when a lab uses it; that lab names
the switch port. Once it is cabled, sudo vela-check on srv-01 tests the
DNS answers too, and any lab device can ask it directly. From adm-01 (in
PowerShell) or any Linux device on the range:

```
nslookup vela-01 10.44.0.11
```

**You should see:** **Address: 10.44.0.10**.

> **Lab devices do not use srv-01 by themselves.** rsw-01 hands out
> addresses with no DNS server on purpose, so a device only asks srv-01
> when you name it, as above. A lab that needs every device to use lab DNS
> tells you how to switch it on in rsw-01 for that lab, and how to switch
> it off again afterward.

## Add your own lab names

To add a name, for example a second web server for a lab, log in to
srv-01 and add a line to /etc/vela/lab-names (address, then the name):

```
echo '10.44.0.70 shop.lab.example' | sudo tee -a /etc/vela/lab-names
```

```
sudo systemctl restart dnsmasq
```

Use only lab addresses (10.44.0.x) and names that end in **.example** or
the lab domain, so a lab name can never shadow a real website.

## Official links

- dnsmasq: https://thekelleys.org.uk/dnsmasq/doc.html
- dnsmasq in Debian 13: https://packages.debian.org/trixie/dnsmasq
- Debian 13 installation guide (amd64): https://www.debian.org/releases/trixie/amd64/
- Reserved example domains (RFC 2606): https://www.rfc-editor.org/rfc/rfc2606
