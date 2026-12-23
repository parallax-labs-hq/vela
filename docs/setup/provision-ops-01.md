# Provision ops-01: the team seat

ops-01 is the range's **ops workstation**: the seat a team works from
inside a lab. From it the team configures the network gear in WinBox,
signs in to endpoints over ssh, captures traffic with Wireshark, runs
speed tests, and watches Vela in the browser. It is a full desktop with
the tools a network engineer and an analyst use, and nothing that
attacks. This guide builds it once, from a Debian 13 desktop install to
a checked workstation with its fixed lab address, and every lab then uses
it as it is. Allow about 45 minutes, most of it waiting for the setup
script.

> **ops-01 or adm-01?** adm-01 is the administrator's console: range
> control, never part of an exercise. ops-01 is the team's own seat,
> inside the lab. Keep them on separate computers, so a team never works
> from the console that runs the exercise.

**Scripts** (from the official Vela repository)

| Script | What it does |
|---|---|
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | Names the device, sets its fixed lab address, keeps it from routing between networks, updates it and installs WinBox, the browser, Wireshark and the network tools. Safe to run again |
| [scripts/vela-check.sh](../../scripts/vela-check.sh) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY |

**What ops-01 ends up with**

| Setting | Value |
|---|---|
| Name | ops-01 (more seats: ops-02 to ops-09; demo device: px-ops-01) |
| System | Debian 13 with the Xfce desktop, fully updated |
| Account | **parallax**, an administrator (sudo), ssh with password; may capture with Wireshark without sudo |
| Lab port | The wired port: IPv4 **10.44.0.91** (px-ops-01: 10.44.0.191), subnet mask 255.255.255.0, no gateway, no DNS, IPv6 off, no automatic (DHCP) settings |
| WinBox | MikroTik's WinBox 4 for Linux in /opt/winbox, in the Applications menu |
| Browser | **Brave**, from Brave's official package repository (or Firefox ESR, or none) |
| Network tools | Wireshark and tshark, tcpdump, iperf3, tracepath, traceroute, mtr, ping, dig, netcat, ssh |
| Wi-Fi | Built-in Wi-Fi off in the firmware (BIOS). Updates use a USB Wi-Fi adapter that is unplugged afterwards |
| Commands | **sudo vela-setup** (run the setup again, also to update) and **sudo vela-check** (check) |

<details>
<summary><b>Choosing the hardware.</b> We use an HP mini PC with 16 GB; any 64-bit Intel or AMD PC with 8 GB, an SSD and a wired port works.</summary>

We use an HP ProDesk 600 G4 Desktop Mini (Intel Core i5, 16 GB memory,
SSD), with a monitor, keyboard and mouse. Any 64-bit PC works if it has
an **Intel or AMD** processor (WinBox for Linux runs on those only), at
least 8 GB of memory, an SSD with 32 GB free and a wired Ethernet port.
Wireshark and a browser with Vela open are the heaviest jobs here; a
bigger screen helps more than a faster processor. Retired business mini
PCs are the cheapest source.

In the computer's firmware (BIOS) settings, turn the built-in **Wi-Fi
card off**. ops-01 then reaches the update network only through a USB
Wi-Fi adapter that you plug in to update and unplug afterwards, so it is
never on two networks by accident.

</details>

<details>
<summary><b>Choosing names.</b> ops-01 to ops-09 take .91 to .99; a demo device adds px and 100 to its address.</summary>

Ops workstations take .91 to .99: ops-01 is 10.44.0.91, ops-02 is
10.44.0.92 ([Range builds, section 2](../range-builds.md#2-lab-addresses)).
A demo device that shares a network with participant devices adds the
prefix px and 100 to its address: px-ops-01 is 10.44.0.191. Use your
device's name everywhere this guide shows ops-01, including the hostname
in step 1 and the name in step 4.

</details>

<details>
<summary><b>Before you start.</b> The offline Debian install USB, a USB Wi-Fi adapter and the update network.</summary>

- The **offline Debian install USB** from
  [Offline Debian install USB](../offline-debian-usb.md), Parts 1 and 2.
- A **USB Wi-Fi adapter** that Debian supports (that guide's Part 8
  checks it), and the **update network** (a home or office network you
  control, by cable or Wi-Fi). See
  [Getting software into a closed lab](../closed-lab-updates.md), option A.
- A keyboard, mouse and screen for ops-01.

</details>

---

## Install Debian

> **Already installed?** If ops-01 already runs Debian 13 with the Xfce
> desktop (the same graphical install as a Capitolium mini PC, from
> [Offline Debian install USB](../offline-debian-usb.md#part-3-install-debian-on-the-new-computer),
> Part 3), skip step 1: check that sudo whoami prints **root**, then go on
> with [step 2](#step-2-add-the-wi-fi-firmware). The setup script in step 4
> renames it, so the hostname you typed during the install does not matter.
> Already on the update network? Jump to
> [step 4](#step-4-get-the-scripts-and-run-the-setup).

### Install with the auto-install USB

The quickest way: the **auto-install USB** installs Debian and runs this
guide's install and setup steps by itself. No drive yet? Make it first on
your Windows PC with the [Auto-install USB](auto-install-usb.md) guide. It
**erases ops-01's internal disk**. Doing it by hand instead? Skip to step 1.

1. Plug in the **USB adapter** for the update network (USB Ethernet cabled
   to your router, or USB Wi-Fi). Leave the **built-in port empty**: it
   becomes the lab port.
2. Plug in the auto-install USB and turn ops-01 on. Open the one-time boot
   menu (**F9** on HP business PCs) and choose the USB entry that starts
   with **UEFI**.
3. Choose **Vela auto-install (erases the disk) ...**, then
   **ops-NN Ops workstation (Xfce, Brave)**.
4. Answer the screens it shows:

| Installer screen | Choose or type |
|---|---|
| Wireless network and passphrase | USB Wi-Fi only: the update network's name and password |
| Hostname | Filled in: **ops-01** (or px-ops-01). Change only the number if needed, then **Continue** |
| What should this computer do with its second drive? | Only with a second drive: press **Enter** on **Leave it alone** |
| Write the changes to disks? | Check that it names ops-01's internal disk, then **Yes** (highlighted). Wrong disk? **No**, and turn it off |
| Installation complete: take the USB drive out now | Pull the USB drive out, then **Continue** |

5. After the restart, leave it on the update network. It sets itself up in
   20 to 40 minutes.

**You should see:** at the login prompt, **Vela: ops-01 is provisioned
(first-start setup done)**. FAILED instead? See
[It says FAILED](provision-vela-01.md#install-with-the-auto-install-usb)
in Provision vela-01 (same fixes). Then go to [step 5](#step-5-close-the-update-path-restart-and-check).

### Step 1. Install Debian 13 with the Xfce desktop

Follow [Offline Debian install USB](../offline-debian-usb.md), **Part 3**,
with these values where it asks. They differ from that guide in one row:
ops-01 gets a desktop, because WinBox, Wireshark and the browser need one.
Plug in the USB Wi-Fi adapter (or a USB Ethernet adapter on the update
network) before you start, so the installer can join the update network.

| Installer screen | Value |
|---|---|
| Primary network interface | The USB adapter on the update network (**wl...** for the USB Wi-Fi adapter, then its network name and password; **enx...** for a USB Ethernet adapter). Not the built-in port: it becomes the lab port (in the installer a USB adapter may instead show a name with **u** and a number near the end, such as **enp0s20f0u2**) |
| Hostname | **ops-01** (or px-ops-01) |
| Domain name | Your organization's lab domain (Parallax Labs uses **lab.parallax-labs.org**; without one, **home.arpa**) |
| Root password | Empty (so the next account gets administrator rights) |
| Full name and username | **parallax** |
| Password | A strong password. Record it |
| Software selection | Tick **Debian desktop environment**, **Xfce**, **SSH server** and **standard system utilities**. Untick **GNOME** and every other box |

**You should see:** ops-01 starts to the Xfce login screen. Log in as
parallax.

If sudo whoami says you are not in the sudoers file, follow the box at
the end of Part 3 of the Debian guide.

### Step 2. Add the Wi-Fi firmware

Skip this step if the installer joined the update network over the USB
Wi-Fi adapter (it found the firmware), or if you update over a USB
Ethernet adapter. Otherwise follow
[Offline Debian install USB](../offline-debian-usb.md) **Part 5** (Wi-Fi
firmware from the DVD), then **Part 8** to check the USB Wi-Fi adapter.

**You should see:** ip -br link lists the adapter with a name starting
with **wl**.

### Step 3. Join the update network

> **Joined the update network during the install?** Then it is already set
> up: skip to the ping at the end of this step. Do the rest only if the
> ping fails.

The lab cable stays **unplugged** for this step. Plug in the USB Wi-Fi
adapter, turn on the update network and open **Terminal Emulator**.

1. Turn Wi-Fi on and list the networks it can see:

```
sudo nmcli radio wifi on
```

```
nmcli device wifi list
```

2. Join the update network. Type its name in place of UPDATE-NETWORK; it
   asks for the password:

```
sudo nmcli --ask device wifi connect "UPDATE-NETWORK"
```

3. Check the internet answers:

```
ping -c 3 deb.debian.org
```

**You should see:** "successfully activated" after part 2 and three
replies after part 3.

<details>
<summary><b>Option: update over a wired network with a USB Ethernet adapter.</b> For a wired network you control; never the lab port.</summary>

A USB Ethernet adapter (or a USB hub or dock with an Ethernet port) works
as the update path instead of Wi-Fi. It must never be the lab port, and
it must never be a school or district network.

1. Unplug the cable from ops-01's built-in port (the future lab port).
   Plug the adapter into a network with internet, then list the ports:

```
ip -br link
```

   The built-in port starts with **en** (eno1 or enp0s31f6, for example):
   write it down, it is the **LAB-PORT** for step 4. The USB adapter starts
   with **enx** followed by 12 letters and numbers.

2. Save an update profile on the adapter and start it. This line finds
   the enx name by itself (exactly one USB adapter plugged in), so there
   is no long name to type:

```
sudo nmcli con add type ethernet ifname $(ls /sys/class/net | grep '^enx') con-name vela-update ipv4.method auto ipv6.method disabled
```

```
sudo nmcli con up vela-update
```

3. Check the internet answers:

```
ping -c 3 deb.debian.org
```

In step 4 the script picks the built-in port as the lab port by itself,
because the adapter carries the update network; if it stops and asks,
fill in **--lab-iface** with LAB-PORT. When setup is done, unplug the
adapter's cable. The profile stays saved for the next update.

</details>

## Set up ops-01

> **Tip: work from another computer.** Every line below can be pasted
> over ssh instead of typed at ops-01: from adm-01 or any computer on the
> update network, run ssh parallax@ and ops-01's update-network address
> (ip -br addr on ops-01 shows it).

### Step 4. Get the scripts and run the setup

**Where:** on ops-01 itself, logged in as **parallax**: at its keyboard, or
in an ssh window from adm-01. The prompt ends in **ops-01:~$** (or the
install's hostname). Not a PowerShell prompt (**PS C:\...**).

1. Give apt Debian's online package archive. An install from the DVD or
   USB with no network mirror has none, so apt cannot download anything
   yet. These two lines add it (skip them if /etc/apt/sources.list already
   lists deb.debian.org):

```
printf 'Types: deb\nURIs: http://deb.debian.org/debian\nSuites: trixie trixie-updates\nComponents: main non-free-firmware\nSigned-By: /usr/share/keyrings/debian-archive-keyring.gpg\n\nTypes: deb\nURIs: http://security.debian.org/debian-security\nSuites: trixie-security\nComponents: main non-free-firmware\nSigned-By: /usr/share/keyrings/debian-archive-keyring.gpg\n' | sudo tee /etc/apt/sources.list.d/debian.sources
```

```
sudo sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list
```

   The second line turns off the installer's DVD entry. If it says "No such
   file or directory", that is fine: there is no entry to turn off.

2. Refresh the package list and install curl, the download tool the next
   line uses. You do not need to run a full upgrade here: the setup script
   updates the whole system in its step 5.

```
sudo apt update
```

```
sudo apt install -y curl
```

   **You should see:** apt update ends without "Err" lines, and curl
   --version prints a version.

3. Download both scripts from the official Vela repository through
   GitHub's API, which always serves the newest version:

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -H "Accept: application/vnd.github.raw" -o $s https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts/$s; done
```

4. Run the setup script. Use **--name px-ops-01** for a demo device and
   ops-02 and up for more seats. **--browser** picks the browser: brave
   (the default), firefox, or none. To store the name on the device's
   sticker, add **--asset** and that name (see the asset-name tip below).
   On the guides site, fill in the options below and the command updates
   to match:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | ops-01 (required) | The role name. px-ops-01 for a demo device, ops-02 and up for more seats |
| **--asset** | Vesta | The name on the device's sticker. Stored as the pretty hostname; the hostname stays the role name |
| **--browser** | brave | brave (Brave's official repository), firefox (Firefox ESR from Debian) or none |
| **--lab-iface** | enp1s0 | The wired lab port. Only needed when ops-01 has more than one wired port |

```
sudo bash vela-setup.sh --name ops-01 --browser brave
```

   If ops-01 has more than one wired port, the script stops and lists
   them: run the line again with **--lab-iface** and the port's name
   (wired names start with **en**).

It takes 10 to 20 minutes: the system update, then the tools.

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, including **WinBox** and **Browser: Brave**, then **Done. ops-01
is provisioned.**

<details>
<summary><b>What the script sets, and how to see it.</b> Every setting, with the command that shows it.</summary>

| Script step | Value | See it with |
|---|---|---|
| 1. Name | ops-01, also in /etc/hosts; asset name as the pretty hostname | hostnamectl |
| 2. Account | parallax in the sudo group; ssh server on | groups parallax |
| 3. Lab address | NetworkManager profile **vela-lab** on the wired port: 10.44.0.91/24, no gateway, no DNS, IPv6 off; no other wired profile can start on that port | nmcli con show vela-lab |
| 4. Safety | IP forwarding off | sysctl net.ipv4.ip_forward |
| 5. Update and tools | Full system update; curl, ca-certificates, python3, openssh-server, openssh-client, iputils-ping, iputils-tracepath, bind9-dnsutils, netcat-openbsd, ethtool, nano, tcpdump, iperf3, wireshark, tshark, mtr-tiny, traceroute, unzip. Debian's own iperf3 server stays off | apt list --installed |
| 6. Desktop applications | Brave from https://brave-browser-apt-release.s3.brave.com (keyring in /usr/share/keyrings, source in /etc/apt/sources.list.d/brave-browser-release.sources); WinBox from MikroTik's download page in /opt/winbox with a menu entry; parallax in the wireshark group | ls /opt/winbox |
| 7. Record | /etc/vela/lab-role (with BROWSER); commands vela-setup and vela-check | cat /etc/vela/lab-role |

</details>

### Step 5. Close the update path, restart and check

1. Turn Wi-Fi off and unplug the USB Wi-Fi adapter (or unplug the USB
   Ethernet adapter's cable):

```
sudo nmcli radio wifi off
```

2. Restart ops-01:

```
sudo reboot
```

3. Log in again, open **Terminal Emulator** and run:

```
sudo vela-check
```

**You should see:** PASS lines, including **WinBox installed**,
**Browser: Brave** and **parallax may capture with Wireshark**, and a last
line starting with **READY**. One WARN is expected until ops-01 joins the
range: "Lab cable not connected".

## Join the range

ops-01 is ready. Cable its lab port to **sw-01 ether2**, the team seat's
port ([Provision sw-01](provision-sw-01.md)). Once it is cabled, sudo
vela-check on ops-01 should still say READY, with **Lab router 10.44.0.1
answers ping**. Then try each tool once:

1. **WinBox:** open it from the Applications menu, under Internet. Type
   **10.44.0.1** in **Connect To** and log in to rsw-01.
2. **Vela:** open Brave and go to **http://10.44.0.10:8040**.
3. **Wireshark:** open it from the Applications menu, pick the wired lab
   port and start a capture. Stop it after a few seconds.

**You should see:** rsw-01's WinBox window, the Vela dashboard, and a
few captured packets. Captures stay on ops-01 and never go into a
repository.

> **px Hack: One seat, one screen setup.** Give ops-01 the biggest screen
> in the room and pin WinBox, Brave, Wireshark and Terminal Emulator to
> the panel at the bottom of the Xfce desktop (right-click an
> application in the menu, Add to Panel). A team that finds its tools in
> the same place every lab spends its time on the network, not on the
> desktop.

> **px Hack: Asset names on the sticker, role names on the network.**
> The hostname is always the role name (ops-01, px-ops-01), so every
> guide and script works the same in every lab. A sticker name is the
> **asset name**: it is stored as the pretty hostname with **--asset**,
> and recorded with the role in the gear inventory.

---

## Reference

### The tools

All tools except WinBox and Brave come from Debian's own package archive
and update with the system.

| Tool | Used for | Official page |
|---|---|---|
| WinBox | Configuring MikroTik routers, switches and access points | https://mikrotik.com/download/winbox |
| Brave | Vela's dashboard and every web page in the lab | https://brave.com/linux/ |
| Wireshark and tshark | Capturing and reading traffic, with a window or in the terminal | https://www.wireshark.org/ |
| tcpdump | Capturing traffic in the terminal | https://www.tcpdump.org/ |
| iperf3 | Speed tests against the practice target's speed test server (iperf3 -c 10.44.0.70) | https://software.es.net/iperf/ |
| tracepath, traceroute, mtr | Following the path packets take, hop by hop | https://packages.debian.org/trixie/mtr-tiny |
| ping, dig, netcat | Reachability, name lookups and raw connections | https://packages.debian.org/trixie/netcat-openbsd |
| ssh | Signing in to endpoints and routers | https://www.openssh.com/ |

ops-01 has no attack tools on purpose. Scans and attacks come from the
red-team workstation ([Provision sen-RT1](provision-sen-rt1.md)) when a
lab asks for them, so the team's own traffic is easy to tell apart from
an attacker's in Vela.

### Updating ops-01 later

Updates use the update path, never the lab cable: unplug the lab cable,
plug in the USB Wi-Fi adapter, do step 3, then run:

```
sudo vela-setup
```

It updates the system, Brave and every tool, and downloads the newest
WinBox. Then do step 5 again and plug the lab cable back in. See
[Getting software into a closed lab](../closed-lab-updates.md).

### Troubleshooting

| Problem | Fix |
|---|---|
| Step 3: "No Wi-Fi device found" | The adapter is not recognized or Wi-Fi is off: sudo nmcli radio wifi on, then Part 8 of [Offline Debian install USB](../offline-debian-usb.md) |
| Step 4: "Package 'curl' has no installation candidate" | apt has not downloaded Debian's online list. Check ping -c 3 deb.debian.org (if it fails, redo step 3), check cat /etc/apt/sources.list.d/debian.sources shows the archive (if not, run part 1 again), then sudo apt update must end with no "Err" lines |
| Step 4: "the internet reaches this device through" the lab port | The update network must not use the lab port: step 3 of the script gives it the lab address and cuts that connection. Unplug the cable, join the update network with the USB adapter (step 3), and run the line again |
| Step 4: "more than one wired port" | Run the line again with --lab-iface and the lab port's name |
| Step 4: a NOTE "Could not download WinBox" | MikroTik's download site did not answer. Run the same line again later; it is safe to repeat |
| Step 4: a NOTE "these libraries are missing" | WinBox needs a library the desktop install left out. Install the package the NOTE names with sudo apt install, then run the setup line again |
| Step 4 stops with an error | Run the same line again; it is safe to repeat |
| vela-check: "WinBox needs a 64-bit Intel or AMD computer" | WinBox for Linux has no build for ARM computers such as a Raspberry Pi. Use an Intel or AMD PC for ops-01, or WinBox on adm-01 |
| WinBox finds no routers under Neighbors | Normal before ops-01 is cabled. Once cabled, type the address (10.44.0.1) in **Connect To** |
| Wireshark lists no interfaces | Log out and back in once after setup, so the wireshark group applies |

### Why ops-01 has no gateway and no DNS

The lab network never leads to the internet. Every lab device is reached
by its fixed lab address, so ops-01 needs neither. A lab that splits the
network into zones gives the devices that need one a gateway inside the
lab for that lab only.

### Authorization

ops-01 is part of a network the organization controls. Never connect its
lab port to a school, district or home network. Captures made on ops-01
cover the lab network only, stay on it and never go into a repository
(hard rule 3).

### Official links

- Debian 13 (trixie): https://www.debian.org/releases/trixie/
- Debian package search: https://packages.debian.org/trixie/
- WinBox downloads: https://mikrotik.com/download/winbox
- WinBox manual: https://manual.mikrotik.com/docs/management-tools/winbox/
- Brave for Linux: https://brave.com/linux/
- Wireshark: https://www.wireshark.org/docs/
- iperf3: https://software.es.net/iperf/
- NetworkManager command line (nmcli): https://networkmanager.dev/docs/api/latest/nmcli.html
- GitHub API, repository contents: https://docs.github.com/rest/repos/contents
