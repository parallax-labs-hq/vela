# Provision ep-10: the practice target

ep-10 is the range's **practice target**: an endpoint that runs two
deliberately insecure web applications for the red team to attack.
The **store** is OWASP Juice Shop, a web store full of planted
security flaws, dressed as one of three made-up
[Kestrel Bay](../labs/kestrel-bay.md) stores: **the G&G Shop**
(Glitch & Grind's merch store, for AP Networking), **WorstBuy**'s web
store (for AP Cybersecurity) or **Left Coast Boardshop** (skateboards and
snowboards; no campaign needs it yet). **DVWA** (Damn Vulnerable Web
Application) is a classic set of beginner web exercises. Because the target
sits on its own device, every attack from the red-team workstation
([sen-RT1](provision-sen-rt1.md)) crosses the lab network, where Vela's
sensors and analysts can see it, and ep-10 is also a normal Vela endpoint
(osquery and Animus installed). This guide builds it once, from a Debian 13
server install to a checked target with its fixed lab address, and every
range then uses it as it is. Allow about 45 minutes, most of it waiting
for the setup script.

> **Device names.** Every Vela device is named for its role, such as ep-10, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-ep-10 is 10.44.0.170. Type that name as the hostname and
> after **--name**; the script works out the address.

> **Authorized use only.** ep-10 is vulnerable on purpose. It belongs on
> the closed lab network only (hard rule 2): never connect its lab port to
> a school, district or home network. The setup script also keeps both
> applications off every port except the lab port, so they stay hidden
> while ep-10 is on the update network. Attack it only from the lab, under
> the administrator's supervision and the acceptable-use agreement in
> [Classroom use](../classroom-use.md).

> **First run.** The target option of the setup script is new and its
> first run on real hardware is in progress. If what you see differs from
> a "You should see" line, report it.

**Scripts** (from [parallax-labs.org/get](https://parallax-labs.org/get/))

| Script | What it does |
|---|---|
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | Names the device, sets its fixed lab address, keeps it from routing between networks, updates it, installs the endpoint tools, starts both targets and the speed test server and switches on the target guard. Safe to run again |
| [scripts/vela-check.sh](../../scripts/vela-check.sh) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide, including that both targets answer, and ends with READY or NOT READY |

**What ep-10 ends up with**

| Setting | Value |
|---|---|
| Name | ep-10 |
| System | Debian 13 with no desktop (a server install), fully updated |
| Account | **labadmin**, an administrator (sudo), ssh with password |
| Lab port | The built-in wired port: IPv4 **10.44.0.70**, subnet mask 255.255.255.0, no gateway, no DNS, no automatic (DHCP) settings |
| Store | OWASP Juice Shop as **the G&G Shop** (default), **WorstBuy** or **Left Coast Boardshop**, at **http://10.44.0.70:3000** |
| Team stores (optional) | Up to 12 more stores, one per team, on ports 3001 to 3012: [a Juice Shop for every team](../range-tools.md#vela-instances-a-juice-shop-for-every-team) |
| Terminal game (optional) | The Open Door, Null Society's command-line game, on ports 2200 to 2260: [how to put it on](../range-tools.md#vela-trials-the-open-door-null-societys-game) |
| DVWA | At **http://10.44.0.70/**, security level **low** to start |
| Speed test server | iperf3 at **10.44.0.70**, port 5201 (service vela-iperf3): every lab device with iperf3 measures its speed to ep-10 |
| Target guard | Service **vela-target-guard**, on at every start: ports 80, 2200 to 2260, 3000 to 3012, 3306 and 5201 answer **only** on the lab port |
| Vela endpoint | osquery and Vela Animus installed, not started (the [Animus endpoint](animus-endpoint.md) guide starts it) |
| Target drive (optional) | A second SSD, if ep-10 has one, holds the targets' containers and data at **/var/lib/docker** (step 2). With one drive they live on the system drive |
| Update path | A USB Ethernet adapter (or a USB hub with an Ethernet port) on a network you control, plugged in only to update |
| Commands | **sudo vela-setup** (run the setup again, also to update) and **sudo vela-check** (check) |

<details>
<summary><b>Choosing the hardware.</b> We use an HP mini PC with 16 GB and two SSDs; any 64-bit PC with 8 GB, an SSD and a wired port works.</summary>

We use an HP ProDesk 600 G4 Desktop Mini (Intel Core i5, 16 GB memory, two
SSDs) and a USB hub with an Ethernet port for updates. Any 64-bit PC
works if it has at least 8 GB of memory, an SSD with 32 GB free and a wired
Ethernet port. Juice Shop needs about 500 MB of memory and DVWA with its
database about 300 MB, so the rest is room for Animus and for many
attackers at once. A second SSD is recommended, not required: it keeps the
targets apart from the system, so a broken target can be wiped without
reinstalling Debian. Retired business mini PCs are the cheapest source.

In the computer's firmware (BIOS) settings, turn any built-in **Wi-Fi card
off** and **booting from USB off** once Debian is installed. ep-10 then
reaches the update network only through the USB adapter that you plug in
to update.

</details>

<details>
<summary><b>Choosing names.</b> Any endpoint name works; we use ep-10 (.70).</summary>

The target is an endpoint, so it takes an endpoint name and address:
ep-01 to ep-29 are 10.44.0.61 to .89
([Range builds, section 2](../range-builds.md#2-lab-addresses)).
We use **ep-10** (10.44.0.70) so the target keeps the same address in
every range, clear of the everyday endpoints that start at ep-01.

</details>

<details>
<summary><b>Before you start.</b> The offline Debian install USB, a USB Ethernet adapter or hub, and a network with internet.</summary>

- The **offline Debian install USB** from
  [Offline Debian install USB](../offline-debian-usb.md), Parts 1 and 2.
- A **USB Ethernet adapter**, or a USB hub or dock with an Ethernet port,
  and a cable to a **wired network with internet that you control** (a
  home router works). Never a school or district network. See
  [Getting software into a closed lab](../closed-lab-updates.md).
- A keyboard and screen for ep-10 for steps 1 to 4.

</details>

---

## Install Debian

> **Already installed?** If ep-10 already runs Debian 13 with no desktop
> (only **SSH server** and **standard system utilities** ticked), skip
> step 1: check that sudo whoami prints **root**, then go on with
> [step 2](#step-2-optional-add-a-second-drive-for-the-targets). The setup script in step 4
> renames it, so the hostname you typed during the install does not
> matter.

### Install with the auto-install USB

The quickest way: the **auto-install USB** installs Debian and runs this
guide's install and setup steps by itself. No drive yet? Make it first on
your Windows PC with the [Auto-install USB](auto-install-usb.md) guide. It
**erases ep-10's internal disk**. Doing it by hand instead? Skip to step 1.

> **Rebuilding ep-10?** Everything on its first drive goes: settings,
> accounts, home folders and saved files. Copy your own files off first, then
> [make a backup](backup-restore-vela-01.md#make-a-backup) on another USB
> drive. A second drive with the practice targets is kept if you
> choose **Keep**.

You need a **screen and a wired USB keyboard** on ep-10 until the install is
done. A wireless one can stay dead until the login screen, so the
boot menu and BIOS keys do nothing.
If **starting from USB** is off in its BIOS (**F10** on HP business PCs),
turn it on for the install.

1. Plug in the **USB adapter** for the update network (USB Ethernet cabled
   to your router, or USB Wi-Fi). Leave the **built-in port empty**: it
   becomes the lab port.
2. Plug in the auto-install USB and turn ep-10 on. Open the one-time boot
   menu (**F9** on HP business PCs) and choose the USB entry that starts
   with **UEFI**.
3. Choose **Vela auto-install (erases the disk) ...** (the first line; the
   last line on a USB made before 2026-12-24), then
   **ep-10 Practice target (Juice Shop, DVWA)**.
4. Answer the screens it shows:

| Installer screen | Choose or type |
|---|---|
| Wireless network and passphrase | USB Wi-Fi only: the update network's name and password |
| Hostname | Filled in from the menu line you picked: **ep-10**. Another number? Type it (for example **ep-11**). A USB drive made before 2026-12-27 can show another device's name here: type the right one. Then **Continue** |
| What should this computer do with its second drive? | Only with a second drive: press **Enter** on **Practice targets** (or **Keep** if it already holds them). It does step 2 for you |
| This computer has a hardware problem | Only if the check before the install finds one: a loose or failing drive, or bad memory. Nothing is erased yet. Choose **Turn the computer off to fix it**, do what the screen says, and start again from the USB drive |
| Write the changes to disks? | Check that it names ep-10's internal disk, then **Yes** (highlighted). Wrong disk? **No**, and turn it off |
| Installation complete: take the USB drive out now | Before it, the bar can stand still for several minutes: wait. Then pull the USB drive out and choose **Continue** |
| VELA: this computer's drive is not answering | Only if the drive drops out during the install. Turn the computer off, unplug it, push the drive back in firmly, and start again from the USB drive |

5. After the restart, leave it on the update network. It sets itself up in
   20 to 40 minutes.

**You should see:** at the login prompt, **Vela: ep-10 is provisioned
(first-start setup done)**. Then go to [step 5](#step-5-close-the-update-path-restart-and-check).

A USB drive built before 2026-12-24 stops at **DONE: ep-10 is provisioned**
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
| is not a role name this script provisions | The hostname was mistyped. Run it again with **--name ep-10** |

It also runs by itself at every start until it succeeds. To run it now:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | ep-10 | Use this role name (and rename the server) |
| **--lab-iface** | eno1 | The built-in wired port |

```
sudo vela-firstboot
```

</details>

### Step 1. Install Debian 13 with no desktop

Before you start, plug the USB Ethernet adapter (or hub) into ep-10 and
cable it to your network with internet. The installer then sets up that
port and installs a DHCP client, and step 3 shrinks to a ping.

Plug the install USB in and turn the computer on. Open the one-time boot
menu (HP business PCs: press **F9** right after power-on) and choose the USB
entry that starts with **UEFI**. Answer each installer screen, in this
order (a screen that doesn't apply may not show):

| Installer screen | Choose or type |
|---|---|
| Installer menu | **Graphical install** |
| Language, Location, Keyboard | **English**, **United States**, **American English** |
| Primary network interface | The USB adapter: the name that starts with **enx** (or a name with **u** and a number near the end, such as **enp0s20f0u2**). Not the built-in port |
| Network autoconfiguration failed | Only with no connection: check the cable or Wi-Fi password and choose **Retry** |
| Hostname | **ep-10** |
| Domain name | **home.arpa**, or your organization's own lab domain if it has one |
| Root password | Leave **both** boxes **empty** (so the next account gets administrator rights) |
| Full name and username | **labadmin** (or your own; then use it wherever this guide says labadmin) |
| User password | A strong password, typed twice. Record it |
| Time zone | Your time zone (for example **Pacific**) |
| Partitioning method | **Guided - use entire disk** |
| Disk to partition | The **NVMe** drive. Leave the other SSD alone: step 2 uses it |
| Partitioning scheme | **All files in one partition** |
| Partition overview | **Finish partitioning and write changes to disk** |
| Write changes to disks? | **Yes** |
| Scan extra installation media? | **No** |
| Use a network mirror? | **No** |
| Package usage survey | **No** |
| Software selection | Untick **Debian desktop environment** and **GNOME**. Tick only **SSH server** and **standard system utilities**. No **web server**: the targets bring their own |
| Force GRUB to EFI removable path? | **No** |
| Installation complete | Take out the USB drive, then click **Continue** |

**You should see:** ep-10 starts to a text login. Log in as labadmin.

<details>
<summary><b>sudo: command not found, or not in the sudoers file?</b> A root password was set during the install. One line fixes it.</summary>

With a root password, the installer leaves sudo out (or leaves labadmin
out of it). Fix it from the install USB, which also gives ep-10 the DHCP
client step 3 needs. Plug the install USB in, become root with the root
password you set:

```
su -
```

then paste this line. It installs sudo and dhcpcd-base from the USB, gives
labadmin administrator rights and tidies up:

```
D=$(lsblk -rpno NAME,FSTYPE | awk '$2=="iso9660"{print $1}' | tail -1); mkdir -p /mnt/usb && mount -o ro $D /mnt/usb && printf 'Types: deb\nURIs: file:/mnt/usb\nSuites: trixie\nComponents: main\nTrusted: yes\n' > /etc/apt/sources.list.d/usb-dvd.sources && sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list; apt update && apt install -y sudo dhcpcd-base && usermod -aG sudo labadmin; rm -f /etc/apt/sources.list.d/usb-dvd.sources; umount /mnt/usb
```

Type exit twice to log out completely, log back in as labadmin, and check
that sudo whoami prints **root**. Step 3's part 2 is then already done.

</details>

### Step 2. Optional: add a second drive for the targets

Skip this step if ep-10 has only one internal drive: everything works the
same, and vela-check shows one expected WARN about it. To add a drive
later, see [Adding a second drive later](#adding-a-second-drive-later). This step gives the
second SSD to Docker, which keeps the targets' containers and data on it,
by mounting it at **/var/lib/docker** before Docker is installed. The
commands assume the second drive is **sda**; step 1 proves it.

1. Unplug the install USB if it is still in, then list the drives:

```
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL
```

   Debian is on the drive that has a partition mounted at **/** (on an HP
   mini PC with an NVMe drive and a SATA SSD, often **nvme0n1**). The
   second drive is the **other** internal disk, with **nothing** under
   MOUNTPOINTS.

> **Stop if sda shows / or /boot/efi under MOUNTPOINTS.** That is the
> system drive, and the next commands erase the whole drive you name. Use
> the other drive's name everywhere below instead, including the partition
> name (sda1 becomes, for example, nvme1n1p1 for an NVMe drive named
> nvme1n1).

2. Erase any old partitions on it:

```
sudo wipefs --all /dev/sda
```

3. Make one partition that fills the drive:

```
printf 'label: gpt\n,,L\n' | sudo sfdisk /dev/sda
```

4. Format the partition and name it vela-targets:

```
sudo mkfs.ext4 -L vela-targets /dev/sda1
```

5. Make the folder it mounts on:

```
sudo mkdir -p /var/lib/docker
```

6. Mount it at every start, by its name. The nofail option lets ep-10
   still start if the drive is ever missing:

```
echo 'LABEL=vela-targets /var/lib/docker ext4 defaults,nofail 0 2' | sudo tee -a /etc/fstab
```

7. Load the change and mount it now:

```
sudo systemctl daemon-reload
```

```
sudo mount /var/lib/docker
```

8. Check it:

```
findmnt /var/lib/docker
```

**You should see:** **/var/lib/docker** on /dev/sda1 (your partition name)
with type **ext4**. If it shows nothing, check the line you added with cat
/etc/fstab, fix any typing mistake with sudo nano /etc/fstab, and repeat
steps 7 and 8.

### Step 3. Join the update network over USB Ethernet

The lab cable stays **unplugged** for this step. ep-10 has no desktop and
no NetworkManager, so the update connection is a small settings file.

> **Installed with the update cable in (step 1)?** The installer already
> set up the enx port. Skip to part 4 and test the internet. If the ping
> fails, run sudo ifup with the enx name (type enx and press **Tab**).

1. Plug the USB Ethernet adapter (or the hub) into ep-10 and cable it to
   your network with internet. Then list the ports:

```
ip -br link
```

   The built-in port starts with **en** and has no x after it (eno1, for
   example). The USB adapter starts with **enx** followed by 12 letters and
   numbers. Both show **DOWN** for now, even with a cable in: that is
   normal on a server install, which brings up only the ports it has
   settings for. Check that exactly **one** name starts with enx; if a
   second USB adapter is plugged in, unplug it.

2. Install a DHCP client from the install USB. An install with no network
   leaves none, and the update connection needs one to get an address from
   your router. Plug the install USB back in, then paste this line. It finds
   the USB's DVD part, installs **dhcpcd-base** from it, and tidies up:

```
D=$(lsblk -rpno NAME,FSTYPE | awk '$2=="iso9660"{print $1}' | tail -1); sudo mkdir -p /mnt/usb && sudo mount -o ro $D /mnt/usb && printf 'Types: deb\nURIs: file:/mnt/usb\nSuites: trixie\nComponents: main\nTrusted: yes\n' | sudo tee /etc/apt/sources.list.d/usb-dvd.sources && sudo sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list; sudo apt update && sudo apt install -y dhcpcd-base; sudo rm -f /etc/apt/sources.list.d/usb-dvd.sources; sudo umount /mnt/usb
```

   **You should see:** apt ends with "Setting up dhcpcd-base". Warnings
   about internet addresses that cannot be reached are normal here. Unplug
   the install USB. (Skip this part if dhcpcd --version already prints a
   version.)

3. Give the USB adapter its update settings and bring it up. This one line
   finds the enx name by itself, writes the settings file
   /etc/network/interfaces.d/vela-update and starts the port, so there is
   no long name to type:

```
P=$(ls /sys/class/net | grep '^enx'); printf 'allow-hotplug %s\niface %s inet dhcp\n' $P $P | sudo tee /etc/network/interfaces.d/vela-update; sudo ifup $P
```

   **You should see:** the two settings lines printed back, starting with
   allow-hotplug enx, then a few dhcpcd lines ending with "leased" and an
   address.

4. Test the internet:

```
ping -c 3 deb.debian.org
```

**You should see:** three replies. **Do not plug in the lab cable yet.**

> **px Hack: Paste the rest over ssh.** Typing long commands at the
> console is slow and error-prone. Once the update network works, show
> ep-10's address on it:
>
> ```
> ip -br -4 addr show $P
> ```
>
> Then, on adm-01 or any computer on the same network, open a terminal
> (PowerShell on Windows) and connect with that address in place of
> ADDRESS. Every command from step 4 on can then be copied from this guide
> and pasted:
>
> ```
> ssh labadmin@ADDRESS
> ```
>
> The ssh session ends when ep-10 restarts in step 5; do step 5's check at
> the console or ssh in again before you unplug the update cable.

<details>
<summary><b>Why a separate file and allow-hotplug.</b> The update port is never the lab port.</summary>

allow-hotplug brings the adapter up when it is plugged in, and it asks the
network for an address (DHCP), so it works on any router you control. The
file stays on ep-10 for the next update. The lab port's settings live in a
separate file that the setup script writes, with a fixed address and no
gateway. The target guard keeps Juice Shop and DVWA from answering on the
USB adapter, so the targets never show up on the update network.

</details>

## Set up ep-10

### Step 4. Get the scripts and run the setup

**Prompt:** ep-10:~$ (its keyboard, or ssh from adm-01)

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
   **--targets** adds the practice targets and is what makes this endpoint
   the target. **--store** picks which made-up store Juice Shop plays:
   gg (the G&G Shop) for AP Networking, worstbuy for AP Cybersecurity,
   leftcoast (Left Coast Boardshop) to try that store.
   To switch later, run the setup again with another one; every store
   starts clean when it switches. The script picks the built-in port as the lab port by
   itself, because the USB adapter carries the update network; give
   **--lab-iface** only if it stops and asks for it. To store
   the name on the device's sticker, add **--asset** and that name. On the
   guides site, fill in the options below and the command updates to
   match:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | ep-10 (required) | The role name. |
| **--targets** | on or off (required) | Runs the store (Juice Shop) and DVWA, reachable on the lab port only |
| **--store** | gg | Which store Juice Shop plays: gg (the G&G Shop, AP Networking), worstbuy (WorstBuy's web store, AP Cybersecurity) or leftcoast (Left Coast Boardshop; no campaign needs it yet). Later runs keep the last one |
| **--lab-iface** | eno1 | The built-in wired port, never the USB adapter. Only needed if the script stops and asks for it |
| **--asset** | Mercurius | The name on the device's sticker. Stored as the pretty hostname; the hostname stays the role name |

```
sudo bash vela-setup.sh --name ep-10 --targets --store gg
```

It takes 10 to 25 minutes: the system update, osquery and Animus, then
Docker and the three target images (about 1 GB in all).

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, including **Target guard on** and **the G&G Shop answers** (or **WorstBuy's web store answers**, or **Left Coast Boardshop answers**),
then **Done. ep-10 is provisioned.** and the two target addresses.

<details>
<summary><b>What the script sets, and how to see it.</b> Every setting, with the command that shows it.</summary>

| Script step | Value | See it with |
|---|---|---|
| 1. Name | ep-10, also in /etc/hosts; asset name as the pretty hostname | hostnamectl |
| 2. Account | labadmin in the sudo group; ssh server on | groups labadmin |
| 3. Lab address | /etc/network/interfaces.d/vela-lab on the lab port: 10.44.0.70/24, no gateway, no DNS | cat /etc/network/interfaces.d/vela-lab |
| 4. Safety | IP forwarding off | sysctl net.ipv4.ip_forward |
| 5. Update and tools | Full system update; curl, ca-certificates, python3, openssh-server, iputils-ping, bind9-dnsutils, netcat-openbsd, ethtool, nano, tcpdump, iperf3, iputils-tracepath, docker.io, nftables | apt list --installed |
| 6. Endpoint and targets | osquery and Vela Animus (not started); Docker set never to forward; branding in /etc/vela/targets; the target guard in /etc/vela/target-guard.nft and the service vela-target-guard; containers **vela-juice-shop**, **vela-dvwa** and **vela-dvwa-db**, all on the host network and restarted at every start; the speed test server, service **vela-iperf3** (iperf3 on port 5201, no rights of its own) | sudo docker ps; systemctl status vela-iperf3 |
| 7. Record | /etc/vela/lab-role (with TARGETS=yes); commands vela-setup, vela-check and vela-hardware; the daily hardware check | cat /etc/vela/lab-role |

</details>

### Step 5. Close the update path, restart and check

1. Unplug the network cable from the USB adapter. A hub can stay plugged
   in for the keyboard.

2. Restart ep-10:

```
sudo reboot
```

3. Log in again and run:

```
sudo vela-check
```

**You should see:** PASS lines, including **The store (Juice
Shop) answers on port 3000**, **DVWA answers on port 80**, **Speed test
server answers on port 5201**, **Target guard on** and **Target data on its own drive** (with one drive, a WARN instead), and a last line starting with
**READY**. One WARN is expected until ep-10 joins the range: "Lab cable
not connected". Juice Shop takes about a minute to start after a restart;
if its line fails, wait and run the check again.

## Join the range

ep-10 is ready. Cable its built-in port to **sw-01 ether5**, the practice
target's port ([Provision sw-01](provision-sw-01.md)); in a range
without sw-01, use a free lab port on rsw-01 (see the
[rsw-01 port map](provision-rsw-01.md)). Once it is cabled, sudo
vela-check on ep-10 should still say READY, and this should answer:

```
ping -c 3 10.44.0.1
```

Then, from sen-RT1 or adm-01, open the targets in a browser:

| Target | Address | First sign-in |
|---|---|---|
| The store (G&G Shop, WorstBuy or Left Coast) | http://10.44.0.70:3000 | None needed: register a customer account, or find a way in. That is the exercise |
| DVWA | http://10.44.0.70/ | Username **admin**, password **password** (DVWA's published default). On the first visit, click **Create / Reset Database** at the bottom of the setup page, then sign in |

### Resetting the targets between classes

- **The store** keeps its progress until you reset it. The reset saves the
  progress first, so a wrong one can be undone:

```
sudo vela-instances reset store
```

- **DVWA** keeps its database. In DVWA, open **Setup / Reset DB** and click
  **Create / Reset Database**.

> **px Hack: Keep the target and the attacker on different boxes.** An
> attack that runs from sen-RT1 to a target on the same box never crosses
> the network, so the sensors and analysts see nothing. With ep-10 on its
> own port, every scan, login guess and injection is a real packet on the
> lab network: evidence for the analysts' half of the exercise.

> **px Hack: Label it.** Put a "TARGET: LAB ONLY" label on ep-10 and an
> "UPDATE ONLY" label on the USB adapter's cable. A deliberately
> vulnerable web store must never end up on a school or home network
> because someone grabbed the nearest box.

> **px Hack: Asset names on the sticker, role names on the network.**
> The hostname is always the role name (ep-10), so every guide
> and script works the same in every lab. A sticker name is the **asset
> name**: it is stored as the pretty hostname with **--asset**, and
> recorded with the role in the gear inventory.

---

## Reference

### The targets

| Target | What it is | Official page |
|---|---|---|
| OWASP Juice Shop (shown as **the G&G Shop**, **WorstBuy** or **Left Coast Boardshop**) | A modern web store with over 100 planted flaws across the OWASP Top 10, a built-in score board and hints. The store's name, logo, theme and welcome banner come from Juice Shop's own customization settings; the flaws and challenges are unchanged, so the official companion guide still applies | https://owasp.org/www-project-juice-shop/ |
| DVWA | Damn Vulnerable Web Application: short exercises (brute force, command injection, SQL injection, cross-site scripting and more), each at four security levels, low to impossible | https://github.com/digininja/DVWA |

Both run from their projects' official container images: Juice Shop from
Docker Hub (bkimminich/juice-shop), DVWA from the project's GitHub
container registry (ghcr.io/digininja/dvwa), and DVWA's database from
the official MariaDB image. The branding files are
[deploy/targets/juice-shop-gg.yml](../../deploy/targets/juice-shop-gg.yml) and
[deploy/targets/juice-shop-worstbuy.yml](../../deploy/targets/juice-shop-worstbuy.yml).
They hold each store's name, products and prices. The page look and the
pictures are in the
[deploy/targets/look](../../deploy/targets/look) folder, which each store
opens read-only. The look adds two style sheets and one script to the page,
all from that folder, so it needs no internet. It adds about 0.4 MB of
files on ep-10 and no extra program. The four products that challenges
depend on keep their names and places.

### How the target guard works

The guard is a firewall table (nftables) on ep-10 itself. Its rule, in
/etc/vela/target-guard.nft, drops connections to ports 80 (DVWA), 3000
(Juice Shop), 3306 (DVWA's database) and 5201 (the speed test server)
that arrive on any port other than the lab port. It also covers 3001 to
3012, the team stores. DVWA's database also listens only inside ep-10. Everything
else, such as ssh, works as on any endpoint. The containers use ep-10's
own network (host networking), so Docker never forwards traffic and IP
forwarding stays off.

### Updating ep-10 later

ep-10 needs no screen or keyboard for this. Sit at a computer that is cabled
to the lab and is also on your **update network** over Wi-Fi, such as adm-01.
Use a home or office network you control, never a school one. Copy and paste
every line: right-click in the PowerShell window to paste.

1. Leave ep-10's lab cable in. Plug the **USB network adapter** into ep-10
   and cable it to the update network. Wait a minute.

2. Sign in over the lab.

**PowerShell**

```
ssh labadmin@10.44.0.70
```

3. Ask for its addresses.

**ssh (ep-10)**

```
hostname -I
```

   **You should see:** 10.44.0.70 and a second address from your update
   network. Write the second one down. Ignore any that start with **172**.

   **Only 10.44.0.70, or one that starts with 169.254?** Common with an
   adapter ep-10 wasn't installed with. Check that the adapter's cable goes
   to a **LAN** port of your update network's router and has a light at both
   ends. Then paste this line. The second address shows at the end, after up to
   a minute. A message that the port isn't configured is fine.

```
for d in /sys/class/net/*; do readlink -f $d | grep -q /usb && P=${d##*/}; done; echo "iface $P inet dhcp" > /tmp/usb; sudo ifdown -i /tmp/usb $P; sudo ifup -i /tmp/usb $P; hostname -I
```

4. Type **exit**. Now unplug ep-10's **lab cable**. Leave the USB adapter in.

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

   **You should see:** a prompt with the name **ep-10**.

6. Update. This takes about 5 to 20 minutes.

**ssh (ep-10)**

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo bash vela-setup.sh --update
```

   **You should see:** **Done. ep-10 is provisioned.** near the end.
   If the window closes or the network drops, sign in again as in step 5 and
   run the same line again. It is safe to repeat.

7. Type **exit**. Unplug the **USB adapter** and plug the **lab cable** back in.

8. Sign in over the lab and check.

**PowerShell**

```
ssh labadmin@10.44.0.70
```

**ssh (ep-10)**

```
sudo vela-check
```

   **You should see:** a last line that starts with **READY**. If it
   says a restart is pending, run **sudo reboot** and check again.

It remembers this device's name and store. It updates the system, downloads
the newest store look and the newest DVWA and MariaDB images, and restarts
the targets.


### Adding a second drive later

ep-10 built with one drive can take a second SSD at any time. Moving the
targets onto it takes about 15 minutes and one setup run on the update
network, which downloads the targets again. DVWA starts
fresh afterwards; the stores keep their progress.

1. Shut ep-10 down (sudo poweroff), fit the second SSD and start it again.
2. Stop Docker, so nothing writes to its folder while it moves:

```
sudo systemctl stop docker.socket docker
```

3. Delete Docker's old data on the system drive. This removes the target
   containers and images only; the setup run in step 6 brings them back:

```
sudo rm -rf /var/lib/docker
```

4. Follow [step 2](#step-2-optional-add-a-second-drive-for-the-targets)
   from its part 1 to the end. Its part 5 makes the folder again.
5. Join the update network: [step 3](#step-3-join-the-update-network-over-usb-ethernet),
   the line in part 3 (safe to run again).
6. Run the setup again. It starts Docker on the new drive, downloads the
   three images and starts the targets:

```
sudo vela-setup
```

7. Do [step 5](#step-5-close-the-update-path-restart-and-check) again.

**You should see:** vela-check now shows **Target data on its own drive
(/var/lib/docker)** as a PASS instead of the WARN.

### Troubleshooting

| Problem | Fix |
|---|---|
| Vela shows **HARDWARE** at the top, or vela-check has a line that starts with **Hardware:** | The line says which part and what to do. See every check: sudo vela-hardware. After the repair, clear the old errors: sudo vela-hardware fixed |
| Step 3: ifup says "no such device" or prints its usage | No enx port was found, or two were: run ip -br link, plug in exactly one USB adapter, and run the line again |
| Step 3: ifup says no DHCP client is installed | Part 2 did not finish: check the install USB is plugged in (lsblk lists it with type iso9660), run part 2 again, then part 3 |
| Step 3: no ping replies | Check the cable goes to a network with internet, then sudo ifdown $P and sudo ifup $P (in a new terminal, run the step 3 line again) |
| Step 4: "Package 'curl' has no installation candidate" | apt has not downloaded Debian's online list. Check ping -c 3 deb.debian.org (if it fails, redo step 3), check cat /etc/apt/sources.list.d/debian.sources shows the archive (if not, run part 1 again), then sudo apt update must end with no "Err" lines |
| Step 4: "more than one wired port" | The script could not tell which port is the lab port (usually because the update network is not up). Check step 3, or add --lab-iface and the built-in port's name (the en name without an x, from ip -br link) |
| Step 4: "the internet reaches this device through" the lab port | The internet cable is in the built-in port. Move it to the USB adapter (step 3) and run the line again |
| Step 4: "could not download" an image | Docker Hub or GitHub's registry did not answer. Wait a few minutes and run the same line again; it is safe to repeat |
| vela-check: "The store (Juice Shop) does not answer" | Juice Shop takes about a minute to start. Wait, check again; if it still fails, sudo docker logs vela-juice-shop shows why |
| vela-check: "Target guard is OFF" | sudo systemctl start vela-target-guard, then sudo vela-check |
| vela-check: "/var/lib/docker is on the system drive" | Fine with one drive. With two, findmnt /var/lib/docker, then step 2 |
| DVWA says "Could not connect to the database" | Its database is still starting: wait 30 seconds and reload. Then click **Create / Reset Database** |

### Why ep-10 has no gateway and no DNS

The lab network never leads to the internet. A gateway would give ep-10 a
path out, and a DNS server would send name lookups out. Attackers reach
the targets by their fixed lab addresses.

### Authorization

ep-10 is built to be attacked, inside the closed lab only (hard rules 1
and 2 in the Vela repository's CLAUDE.md, and
[Classroom use](../classroom-use.md)). Never cable its lab port to a
school, district or home network, and never forward its ports to the
internet. Anything participants type into the targets (accounts, reviews,
uploaded files) stays on ep-10 and never goes into a repository (hard
rule 3).

### Official links

- Debian 13 (trixie): https://www.debian.org/releases/trixie/
- Docker in Debian (docker.io): https://packages.debian.org/trixie/docker.io
- OWASP Juice Shop: https://owasp.org/www-project-juice-shop/
- Juice Shop customization (the branding settings): https://pwning.owasp-juice.shop/companion-guide/latest/part4/customization.html
- Juice Shop container image: https://hub.docker.com/r/bkimminich/juice-shop
- DVWA: https://github.com/digininja/DVWA
- MariaDB container image: https://hub.docker.com/_/mariadb
- nftables: https://wiki.nftables.org/
- ifupdown network settings (interfaces file): https://manpages.debian.org/trixie/ifupdown/interfaces.5.en.html
