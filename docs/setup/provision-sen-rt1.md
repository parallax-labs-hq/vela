# Provision sen-RT1: the red-team workstation

sen-RT1 is the range's **red-team workstation**: the box an operator
attacks from, so that analysts on the other side of the range can
detect, investigate and respond. It carries the attack tools and nothing
else, and a **red-team guard** on the box itself lets it send traffic only
to the lab network. This guide builds it once, from a Debian 13 desktop
install to a checked workstation with its fixed lab address, and every
range then uses it as it is. Allow about an hour, most of it waiting for
the setup script.

> **Device names.** Every Vela device is named for its role, such as sen-RT1, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-sen-RT1 is 10.44.0.148. Type that name as the hostname and
> after **--name**; the script works out the address.

> **Authorized use only.** Attack tools are legal to own and illegal to
> point at systems you have no permission to test. sen-RT1 reaches only
> the closed lab network (hard rule 2): never connect it to a school,
> district or home network. Running it anywhere else needs the
> **Volenti** mark, the owner's written penetration-test authorization
> naming the targets, dates and times, allowed techniques and an
> emergency contact ([External networks](../external-networks.md)).
> Operators work under the administrator's supervision and the
> acceptable-use agreement in [Classroom use](../classroom-use.md).

> **First run.** The setup script has run on Debian 13 for the Vela server;
> the red-team role is new and its first run on real hardware is in
> progress. If what you see differs from a "You should see" line, report it.

**Scripts** (from [parallax-labs.org/get](https://parallax-labs.org/get/))

| Script | What it does |
|---|---|
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | Names the device, sets its fixed lab address, keeps it from routing between networks, updates it, installs the attack tools and switches on the red-team guard. Safe to run again |
| [scripts/vela-check.sh](../../scripts/vela-check.sh) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide, including a test that the internet is out of reach, and ends with READY or NOT READY |

**What sen-RT1 ends up with**

| Setting | Value |
|---|---|
| Name | sen-RT1 |
| System | Debian 13 with the Xfce desktop, fully updated |
| Account | **labadmin**, an administrator (sudo), ssh with password; may capture with Wireshark without sudo |
| Lab port | The wired port: IPv4 **10.44.0.48**, subnet mask 255.255.255.0, no gateway, no DNS, IPv6 off, no automatic (DHCP) settings |
| Red-team guard | Service **vela-rt-guard**, on at every start: traffic out may go **only** to 10.44.0.0/16 on the lab port. The internet, the update network and any other network are dropped, and nothing is forwarded |
| Wi-Fi | Built-in Wi-Fi off in the firmware (BIOS). Updates use a USB Wi-Fi adapter that is unplugged afterwards |
| Tools | See [The tools](#the-tools) below. Metasploit Framework is optional |
| Data drive (optional) | A second SSD mounted at **/srv/redteam** for captures, word lists and results (step 2A) |
| Commands | **sudo vela-setup** (run the setup again, also to update) and **sudo vela-check** (check) |

<details>
<summary><b>Choosing the hardware.</b> We use an HP mini PC with 16 GB; any 64-bit PC with 8 GB, an SSD and a wired port works.</summary>

We use an HP G6 business mini PC (Intel Core i5, 16 GB
memory, SSD). Any 64-bit PC works if it has at least 8 GB of memory, an
SSD with 64 GB free and a wired Ethernet port. Password cracking (hashcat,
John the Ripper) is the heaviest job here and runs on the processor, so
more cores finish faster. Retired business mini PCs are the cheapest
source.

In the computer's firmware (BIOS) settings, turn the built-in **Wi-Fi
card off** and **booting from USB off**. sen-RT1 then reaches the update
network only through a USB Wi-Fi adapter that you plug in to update and
unplug afterwards, so it can never sit on two networks by accident.

</details>

<details>
<summary><b>Choosing names.</b> sen-RT1 and sen-RT2 take .48 and .49.</summary>

Red-team workstations take .48 and .49: sen-RT1 is 10.44.0.48 and sen-RT2
is 10.44.0.49 ([Range builds, section 2](../range-builds.md#2-lab-addresses)).

</details>

<details>
<summary><b>Before you start.</b> The offline Debian install USB, a USB Wi-Fi adapter and the update network.</summary>

- The **offline Debian install USB** from
  [Offline Debian install USB](../offline-debian-usb.md), Parts 1 and 2.
- A **USB Wi-Fi adapter** that Debian supports (step 2
  checks it), and the **update network** (a home or office network you control, by
  cable or Wi-Fi). See
  [Getting software into a closed lab](../closed-lab-updates.md), option A.
- A keyboard, mouse and screen for sen-RT1.

</details>

---

## Install Debian

> **Already installed?** If sen-RT1 already runs Debian 13 with the Xfce
> desktop, skip step 1: check that sudo whoami prints **root**, then go on
> with [step 2](#step-2-add-the-wi-fi-firmware). The setup script in step 4
> renames it, so the hostname you typed during the install does not matter.
> Already have the Wi-Fi firmware too? Jump to
> [step 3](#step-3-join-the-update-network).

### Install with the auto-install USB

The quickest way: the **auto-install USB** installs Debian and runs this
guide's install and setup steps by itself. No drive yet? Make it first on
your Windows PC with the [Auto-install USB](auto-install-usb.md) guide. It
**erases sen-RT1's internal disk**. Doing it by hand instead? Skip to step 1.

> **Rebuilding sen-RT1?** Everything on its first drive goes: settings,
> accounts, home folders and saved files. Copy your own files off first, then
> [make a backup](backup-restore-vela-01.md#make-a-backup) on another USB
> drive. A second drive is not touched if you choose
> **Leave it alone**.

You need a **screen and a wired USB keyboard** on sen-RT1 until the install is
done. A wireless one can stay dead until the login screen, so the
boot menu and BIOS keys do nothing.
If **starting from USB** is off in its BIOS (**F10** on HP business PCs),
turn it on for the install.

1. Plug in the **USB adapter** for the update network (USB Ethernet cabled
   to your router, or USB Wi-Fi). Leave the **built-in port empty**: it
   becomes the lab port.
2. Plug in the auto-install USB and turn sen-RT1 on. Open the one-time boot
   menu (**F9** on HP business PCs) and choose the USB entry that starts
   with **UEFI**.
3. Choose **Vela auto-install (erases the disk) ...** (the first line; the
   last line on a USB made before 2026-12-24), then
   **sen-RTn Red-team workstation (Xfce, Metasploit)**.
4. Answer the screens it shows:

| Installer screen | Choose or type |
|---|---|
| Wireless network and passphrase | USB Wi-Fi only: the update network's name and password |
| Hostname | Filled in from the menu line you picked: **sen-RT1**. Another number? Type it (for example **sen-RT2**). A USB drive made before 2026-12-27 can show another device's name here: type the right one. Then **Continue** |
| What should this computer do with its second drive? | Only with a second drive: press **Enter** on **Leave it alone**; set it up later with [step 2A](#step-2a-optional-a-second-drive-for-captures-and-word-lists) if you want it |
| This computer has a hardware problem | Only if the check before the install finds one: a loose or failing drive, or bad memory. Nothing is erased yet. Choose **Turn the computer off to fix it**, do what the screen says, and start again from the USB drive |
| Write the changes to disks? | Check that it names sen-RT1's internal disk, then **Yes** (highlighted). Wrong disk? **No**, and turn it off |
| Installation complete: take the USB drive out now | Before it, the bar can stand still for several minutes: wait. Then pull the USB drive out and choose **Continue** |
| VELA: this computer's drive is not answering | Only if the drive drops out during the install. Turn the computer off, unplug it, push the drive back in firmly, and start again from the USB drive |

5. After the restart, leave it on the update network. It sets itself up in
   20 to 40 minutes.

The graphical login appears before the setup is finished. Log in as
**labadmin**, open **Applications > Terminal Emulator** and run:

```
sudo tail -n 3 /var/log/vela-firstboot.log
```

**You should see:** **DONE: sen-RT1 is provisioned** on the last lines. Not
there yet? Wait a few minutes and run it again. Then go to [step 5](#step-5-close-the-update-path-restart-and-check).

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
| is not a role name this script provisions | The hostname was mistyped. Run it again with **--name sen-RT1** |

It also runs by itself at every start until it succeeds. To run it now:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | sen-RT1 | Use this role name (and rename the server) |
| **--lab-iface** | eno1 | The built-in wired port |

```
sudo vela-firstboot
```

</details>

### Step 1. Install Debian 13 with the Xfce desktop

sen-RT1 gets a desktop, because Wireshark and web testing are easier with one. Plug in the USB Wi-Fi adapter (or a USB Ethernet adapter on the update
network) before you start, so the installer can join the update network.

Plug the install USB in and turn the computer on. Open the one-time boot
menu (HP business PCs: press **F9** right after power-on) and choose the USB
entry that starts with **UEFI**. Answer each installer screen, in this
order (a screen that doesn't apply may not show):

| Installer screen | Choose or type |
|---|---|
| Installer menu | **Graphical install** |
| Language, Location, Keyboard | **English**, **United States**, **American English** |
| Primary network interface | The USB adapter on the update network (**wl...** for USB Wi-Fi, then its network name and password; **enx...** for USB Ethernet, or a name with **u** and a number near the end, such as **enp0s20f0u2**). Not the built-in port: it becomes the lab port |
| Network autoconfiguration failed | Only with no connection: check the cable or Wi-Fi password and choose **Retry** |
| Hostname | **sen-RT1** |
| Domain name | **home.arpa**, or your organization's own lab domain if it has one |
| Root password | Leave **both** boxes **empty** (so the next account gets administrator rights) |
| Full name and username | **labadmin** (or your own; then use it wherever this guide says labadmin) |
| User password | A strong password, typed twice. Record it |
| Time zone | Your time zone (for example **Pacific**) |
| Partitioning method | **Guided - use entire disk** |
| Disk to partition | The **internal** system disk (the NVMe drive). Not the USB drive, and not a second drive |
| Partitioning scheme | **All files in one partition** |
| Partition overview | **Finish partitioning and write changes to disk** |
| Write changes to disks? | **Yes** |
| Scan extra installation media? | **No** |
| Use a network mirror? | **No** |
| Package usage survey | **No** |
| Software selection | Untick **GNOME**. Tick **Debian desktop environment**, **Xfce**, **SSH server** and **standard system utilities**. Every other box unticked |
| Force GRUB to EFI removable path? | **No** |
| Installation complete | Take out the USB drive, then click **Continue** |

**You should see:** sen-RT1 starts to the Xfce login screen. Log in as
labadmin.

If sudo says you are not in the sudoers file, a root password was set:
install again with both root password boxes empty.

### Step 2. Add the Wi-Fi firmware

Plug the install USB back in and paste this line. It installs the Wi-Fi
firmware from the USB and tidies up:

```
D=$(lsblk -rpno NAME,FSTYPE | awk '$2=="iso9660"{print $1}' | tail -1); sudo mkdir -p /mnt/usb && sudo mount -o ro $D /mnt/usb && printf 'Types: deb\nURIs: file:/mnt/usb\nSuites: trixie\nComponents: main non-free-firmware\nTrusted: yes\n' | sudo tee /etc/apt/sources.list.d/usb-dvd.sources && sudo sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list; sudo apt update && sudo apt install -y firmware-linux firmware-misc-nonfree firmware-mediatek firmware-realtek firmware-atheros firmware-iwlwifi firmware-brcm80211 wpasupplicant iw wireless-regdb rfkill usbutils; sudo rm -f /etc/apt/sources.list.d/usb-dvd.sources; sudo umount /mnt/usb
```

Unplug the install USB and the Wi-Fi adapter, plug the adapter back in,
then list the ports:

```
ip -br link
```

**You should see:** ip -br link lists the adapter with a name starting
with **wl**.

### Step 2A. Optional: a second drive for captures and word lists

Skip this step if sen-RT1 has only one internal drive. A second SSD keeps
packet captures, word lists and results off the system drive. This step
mounts it at **/srv/redteam**, owned by labadmin. These commands assume the
second drive is **nvme0n1**; step 1 proves it.

1. List the drives:

```
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL
```

   Debian is on the drive that has a partition mounted at **/** (on a
   mini PC with one SATA SSD and one NVMe drive, often **sda**). The
   second drive is the **other** internal disk, with **nothing** under
   MOUNTPOINTS.

> **Stop if nvme0n1 shows / or /boot/efi under MOUNTPOINTS.** That is the
> system drive, and the next commands erase the whole drive you name. Use
> the other drive's name everywhere below instead, including the partition
> name (nvme0n1p1 becomes, for example, nvme1n1p1, or sdb1 for a SATA
> drive named sdb).

2. Erase any old partitions on it:

```
sudo wipefs --all /dev/nvme0n1
```

3. Make one partition that fills the drive:

```
printf 'label: gpt\n,,L\n' | sudo sfdisk /dev/nvme0n1
```

4. Format the partition:

```
sudo mkfs.ext4 /dev/nvme0n1p1
```

5. Make the folder it mounts on:

```
sudo mkdir -p /srv/redteam
```

6. Mount it at every start, by the partition's ID (UUID). The nofail
   option lets sen-RT1 still start if the drive is ever missing:

```
echo "UUID=$(sudo blkid -s UUID -o value /dev/nvme0n1p1) /srv/redteam ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab
```

7. Load the change, mount it now and give it to labadmin:

```
sudo systemctl daemon-reload
```

```
sudo mount /srv/redteam
```

```
sudo chown $USER:$USER /srv/redteam
```

8. Check it:

```
findmnt /srv/redteam
```

**You should see:** **/srv/redteam** on /dev/nvme0n1p1 with type
**ext4**. If it shows nothing, run cat /etc/fstab: the last line must
start with **UUID=** followed by letters and numbers. If the UUID is
empty, delete that line with sudo nano /etc/fstab, then repeat steps 6 to 8.

Save captures and results under /srv/redteam (for example
/srv/redteam/captures).

### Step 3. Join the update network

> **Joined the update network during the install?** Then it is already set
> up: skip to the ping at the end of this step. Do the rest only if the
> ping fails or you installed with no update network.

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

**You should see:** "successfully activated" after step 2 and three
replies after step 3.

<details>
<summary><b>Option: update over a wired network with a USB Ethernet adapter.</b> For a wired network you control; never the lab port.</summary>

A USB Ethernet adapter (or a USB hub or dock with an Ethernet port) works
as the update path instead of Wi-Fi. It must never be the lab port, and
it must never be a school or district network.

1. Unplug the cable from sen-RT1's built-in port (the future lab port).
   Plug the adapter into a network with internet, then list the ports:

```
ip -br link
```

   The built-in port starts with **en** (eno1 or enp0s31f6, for example):
   write it down, it is the **LAB-PORT** for step 4. The USB adapter starts
   with **enx** followed by 12 letters and numbers: that is **USB-PORT**.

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
because the adapter carries the update network; if it stops and asks, add
**--lab-iface LAB-PORT** to the setup line. When setup is done, unplug the adapter's
cable (a hub can stay for the keyboard and screen). The profile stays
saved for the next update, and the red-team guard blocks that port
whenever setup is not running.

</details>

## Set up sen-RT1

### Step 4. Get the scripts and run the setup

**Prompt:** sen-RT1:~$ (its keyboard, or ssh from adm-01)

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

3. Download the newest version of both scripts from Parallax Labs:

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done
```

4. Run the setup script.
   **--metasploit** is optional: it adds about 1 GB (see
   [The tools](#the-tools)). To store the name on the device's sticker,
   add **--asset** and that name (see the asset-name tip below). On the
   guides site, fill in the options below and the command updates to
   match:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | sen-RT1 (required) | The role name. |
| **--asset** | Diabolus | The name on the device's sticker. Stored as the pretty hostname; the hostname stays the role name |
| **--metasploit** | on or off | Also installs Metasploit Framework (about 1 GB) |
| **--lab-iface** | enp1s0 | The wired lab port. Only needed when sen-RT1 has more than one wired port |

```
sudo bash vela-setup.sh --name sen-RT1 --metasploit
```

   If sen-RT1 has more than one wired port, the script stops and lists
   them: run the line again with **--lab-iface** and the port's name (wired
   names start with **en**).

It takes 15 to 30 minutes: the system update, then the tools.

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, then **Done. sen-RT1 is provisioned.** and **Red-team guard on**.
A NOTE line listing tools "not in this system's package archive" is
information, not an error.

<details>
<summary><b>What the script sets, and how to see it.</b> Every setting, with the command that shows it.</summary>

| Script step | Value | See it with |
|---|---|---|
| 1. Name | sen-RT1, also in /etc/hosts; asset name as the pretty hostname | hostnamectl |
| 2. Account | labadmin in the sudo group; ssh server on | groups labadmin |
| 3. Lab address | NetworkManager profile **vela-lab** on the wired port: 10.44.0.48/24, no gateway, no DNS, IPv6 off; no other wired profile can start on that port | nmcli con show vela-lab |
| 4. Safety | IP forwarding off | sysctl net.ipv4.ip_forward |
| 5. Update and tools | Full system update; curl, ca-certificates, python3, openssh-server, iputils-ping, bind9-dnsutils, netcat-openbsd, ethtool, tcpdump, nano | apt list --installed |
| 6. Red-team tools and guard | The tools below; labadmin in the wireshark group; the guard rules in /etc/vela/rt-guard.nft and the service vela-rt-guard, enabled at boot | sudo nft list table inet vela_rt_guard |
| 7. Record | /etc/vela/lab-role; commands vela-setup, vela-check and vela-hardware; the daily hardware check | cat /etc/vela/lab-role |

</details>

### Step 5. Close the update path, restart and check

1. Turn Wi-Fi off and unplug the USB Wi-Fi adapter:

```
sudo nmcli radio wifi off
```

2. Restart sen-RT1:

```
sudo reboot
```

3. Log in again, open **Terminal Emulator** and run:

```
sudo vela-check
```

**You should see:** PASS lines, including **Red-team guard on** and
**Internet not reachable (as it should be)**, and a last line starting
with **READY**. One WARN is expected until sen-RT1 joins the range:
"Lab cable not connected".

## Join the range

sen-RT1 is ready. Cable its lab port to **sw-01 ether4** when a lab uses
it ([Provision sw-01](provision-sw-01.md)); in a range without sw-01,
use rsw-01's spare **ether8** (the
[rsw-01 port map](provision-rsw-01.md)). Once it is
cabled, sudo vela-check on sen-RT1 should still say READY, and this
should answer:

```
ping -c 3 10.44.0.1
```

> **px Hack: Keep targets on their own devices.** Practice targets such
> as OWASP Juice Shop (a deliberately insecure web store) and DVWA belong
> on a separate target device in the lab
> ([Provision ep-10](provision-ep-10.md)), never on the red-team
> workstation. An attack that runs from sen-RT1 to a target on the same
> box never crosses the network, so the sensors and analysts see nothing.
> Across the wire, every scan and exploit becomes evidence on the Vela
> dashboard, which is the half of the exercise the analysts are there for.

> **px Hack: Label it red.** Put a red "RED TEAM: LAB ONLY" label on
> sen-RT1 and an "UPDATE ONLY" label on its USB Wi-Fi adapter, and keep
> the adapter in a drawer. Anyone picking it up should know at a glance
> that it never joins another network.

> **px Hack: Asset names on the sticker, role names on the network.**
> The hostname is always the role name (sen-RT1), so every
> guide and script works the same in every lab. A sticker name is
> the **asset name**: it is stored as the pretty hostname
> with **--asset**, and recorded with the role in the gear inventory.

---

## Reference

### The tools

All tools except Metasploit come from Debian's own package archive and
update with the system. Tools Debian 13 does not carry are skipped and
listed by the setup script.

| Tool | Used for | Official page |
|---|---|---|
| Nmap and Ncat | Host discovery, port and service scans; a network Swiss army knife | https://nmap.org/ |
| Wireshark and tshark | Reading captured traffic, with a window or in the terminal | https://www.wireshark.org/ |
| tcpdump | Capturing traffic in the terminal | https://www.tcpdump.org/ |
| hping3, arp-scan, netdiscover, masscan | Crafted packets, local discovery, fast wide scans | https://packages.debian.org/trixie/hping3 |
| Hydra | Online password guessing against login services | https://github.com/vanhauser-thc/thc-hydra |
| John the Ripper, hashcat | Offline password cracking (on the processor) | https://www.openwall.com/john/ and https://hashcat.net/hashcat/ |
| crunch, CeWL | Building word lists | https://packages.debian.org/trixie/crunch |
| sqlmap | Finding and using SQL injection | https://sqlmap.org/ |
| gobuster, dirb, ffuf | Finding hidden web pages and folders | https://github.com/OJ/gobuster |
| WhatWeb | Identifying what a web server runs | https://github.com/urbanadventurer/WhatWeb |
| smbclient, Impacket, nbtscan, onesixtyone, snmp | Windows file sharing, Windows protocols, NetBIOS and SNMP | https://github.com/fortra/impacket |
| dsniff, Ettercap, bettercap | Person-in-the-middle on the lab network | https://www.bettercap.org/ |
| Metasploit Framework *(optional, --metasploit)* | Exploits and payloads, from Rapid7's official package repository | https://docs.metasploit.com/ |

Add a web testing proxy by hand if you want one: **OWASP ZAP**
(https://www.zaproxy.org/download/) or **Burp Suite Community Edition**
(https://portswigger.net/burp/communitydownload). Install it on the update
network, then run sudo vela-check again.

### How the red-team guard works

The guard is a firewall table (nftables) on sen-RT1 itself. Its rules, in
/etc/vela/rt-guard.nft, drop every packet going out except:

- traffic to the lab network 10.44.0.0/16 through the lab port,
- replies to connections that others opened to sen-RT1,
- local name announcements on the lab port (mDNS), and DHCP requests so
  the update network can hand the USB Wi-Fi adapter an address.

Nothing is forwarded between networks. The range's design keeps the lab
closed already (no gateway, no DNS, rsw-01's internet port off); the guard
is a second lock on the one device built to attack. sudo vela-setup pauses
it while it runs, so updates can download, and switches it back on when
it ends, even after an error.

### Updating sen-RT1 later

sen-RT1 needs no screen or keyboard for this. Sit at a computer that is cabled
to the lab and is also on your **update network** over Wi-Fi, such as adm-01.
Use a home or office network you control, never a school one. Copy and paste
every line: right-click in the PowerShell window to paste.

1. Leave sen-RT1's lab cable in. Plug the **USB network adapter** into sen-RT1
   and cable it to the update network. Wait a minute.

2. Sign in over the lab.

**PowerShell**

```
ssh labadmin@10.44.0.48
```

3. Ask for its addresses.

**ssh (sen-RT1)**

```
hostname -I
```

   **You should see:** 10.44.0.48 and a second address from your update
   network. Write the second one down. Ignore any that start with **172**.

   **Only 10.44.0.48, or one that starts with 169.254?** Common with an
   adapter sen-RT1 wasn't installed with. Check that the adapter's cable goes
   to a **LAN** port of your update network's router and has a light at both
   ends. Then paste this line. The second address shows at the end, after up to
   a minute.

```
for d in /sys/class/net/*; do readlink -f $d | grep -q /usb && P=${d##*/}; done; sudo nmcli device connect $P; hostname -I
```

4. Type **exit**. Now unplug sen-RT1's **lab cable**. Leave the USB adapter in.

5. Sign in again, over the update network. Put the address you wrote down in
   place of UPDATE-ADDRESS in both lines. The first line makes your computer
   forget the last device that used this adapter, because they all get the same
   address. "Not found" is fine.

**PowerShell**

```
ssh-keygen -R UPDATE-ADDRESS
```

```
ssh labadmin@UPDATE-ADDRESS
```

   Answer **yes** when it asks about the fingerprint.

   **You should see:** a prompt with the name **sen-RT1**.

6. Update. This takes about 5 to 20 minutes.

**ssh (sen-RT1)**

```
sudo systemctl stop vela-rt-guard; for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo systemctl start vela-rt-guard; sudo bash vela-setup.sh --update
```

   **You should see:** **Done. sen-RT1 is provisioned.** near the end.
   If the window closes or the network drops, sign in again as in step 5 and
   run the same line again. It is safe to repeat.

7. Type **exit**. Unplug the **USB adapter** and plug the **lab cable** back in.

8. Sign in over the lab and check.

**PowerShell**

```
ssh labadmin@10.44.0.48
```

**ssh (sen-RT1)**

```
sudo vela-check
```

   **You should see:** a last line that starts with **READY**. If it
   says a restart is pending, run **sudo reboot** and check again.

The line switches the red-team guard off for the download, because the guard
blocks it, then straight back on. The setup pauses it again while it runs and
switches it back on when it ends, even after an error. It updates
the system and every tool (Metasploit too, if installed). A first check with
the adapter still plugged in fails on purpose: sen-RT1 must not reach the
internet in the lab.


### Troubleshooting

| Problem | Fix |
|---|---|
| Vela shows **HARDWARE** at the top, or vela-check has a line that starts with **Hardware:** | The line says which part and what to do. See every check: sudo vela-hardware. After the repair, clear the old errors: sudo vela-hardware fixed |
| Step 3: "No Wi-Fi device found" | The adapter is not recognized or Wi-Fi is off: sudo nmcli radio wifi on, then step 2's firmware line |
| Step 3: ping fails after joining | The guard was already on from an earlier run and setup has not paused it yet. Run step 4 anyway: the script pauses the guard before it checks the internet |
| Step 4: "Package 'curl' has no installation candidate" | apt has not downloaded Debian's online list. Check ping -c 3 deb.debian.org (if it fails, redo step 3), check cat /etc/apt/sources.list.d/debian.sources shows the archive (if not, run part 1 again), then sudo apt update must end with no "Err" lines |
| Step 4: "the internet reaches this device through" the lab port | The update network must not use the lab port: step 3 of the script gives it the lab address and cuts that connection. Unplug the cable, join the update network with the USB Wi-Fi adapter (step 3), and run the line again |
| Step 4: "more than one wired port" | Run the line again with --lab-iface and the lab port's name |
| Step 4 stops with an error | Run the same line again; it is safe to repeat. The guard goes back on by itself |
| vela-check: "Red-team guard is OFF" | sudo systemctl start vela-rt-guard, then sudo vela-check |
| vela-check: "This device reached the internet" | sudo nmcli radio wifi off, unplug the USB Wi-Fi adapter, sudo systemctl start vela-rt-guard, then check again |
| Wireshark lists no interfaces | Log out and back in once after setup, so the wireshark group applies |

### Why sen-RT1 has no gateway and no DNS

The lab network never leads to the internet. A gateway would give sen-RT1
a path out, and a DNS server would send name lookups out. Targets are
reached by their fixed lab addresses.

### Authorization

sen-RT1 exists to attack, so the rules are strict (hard rule 2 in the
Vela repository's CLAUDE.md and [Classroom use](../classroom-use.md)):
only the closed lab network, or an external network carrying the Volenti
mark and then only the listed targets during the listed window. Never the
district or school network without district IT's written penetration-test
authorization. Captures made on sen-RT1 stay on it and never go into a
repository (hard rule 3).

### Official links

- Debian 13 (trixie): https://www.debian.org/releases/trixie/
- Debian package search (to see what Debian 13 carries): https://packages.debian.org/trixie/
- nftables: https://wiki.nftables.org/
- NetworkManager command line (nmcli): https://networkmanager.dev/docs/api/latest/nmcli.html
- Metasploit Framework installers: https://docs.metasploit.com/docs/using-metasploit/getting-started/nightly-installers.html
- OWASP Juice Shop: https://owasp.org/www-project-juice-shop/
