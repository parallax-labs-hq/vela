# Provision vela-01

vela-01 is the range's **Vela server**: it receives every sensor's
events, keeps them and serves the class dashboard. This is the **Arx
build**: a dedicated server fed by separate sensors. (The Capitolium build,
the whole stack on one box, has its own guide:
[Build a Capitolium range](capitolium-range.md).) This guide builds it once, from a
blank PC to a checked server with its fixed lab address. Every range
build and every lab then uses it as it is.

> **Device names.** Every Vela device is named for its role, such as vela-01, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-vela-01 is 10.44.0.110. Type that name as the hostname and
> after **--name**; the script works out the address.

> **You need no other lab gear yet.** vela-01 is built on the update network
> alone, so it can come before or after rsw-01. Its lab port stays empty
> until the last part, [Join the range](#join-the-range).

> **First run.** These steps have run on lab copies (virtual machines), not
> yet from start to finish on a real server. If what you see differs from a
> "You should see" line, report it.

**Scripts** (from [parallax-labs.org/get](https://parallax-labs.org/get/))

| Script | What it does |
|---|---|
| vela-setup.sh | Names the device, sets its lab address, switches off what a lab must not have, installs Vela as a server and records its role. Safe to run again |
| vela-check.sh | Checks everything the setup script set, read only, and ends with READY or NOT READY |

**What vela-01 ends up with**

| Setting | Value |
|---|---|
| Name | vela-01 |
| Account | labadmin, with administrator (sudo) rights; ssh on |
| Lab port | The wired port cabled to rsw-01: 10.44.0.10/24, no gateway, no DNS |
| Vela | Server role in /opt/vela, data on the second drive at /srv/vela, dashboard on port 8040, and over https on port 8443. CTFd on port 8444, once you turn it on ([scores, teams and challenges](../range-tools.md#vela-ctfd-scores-teams-and-your-own-challenges)) |
| Other networks | The update network only through a USB adapter (Wi-Fi or Ethernet) plugged in for updates; IP forwarding blocked for anything but Vela's own containers |

<details>
<summary><b>Choosing the hardware.</b> We use an HP G6 mini PC with 16 GB; any 64-bit PC with 8 GB and a wired port works.</summary>

We use an HP G6 mini PC with 16 GB of memory (our standby server is an HP
ProDesk 600 G4 Desktop Mini with two 256 GB SSDs). Any 64-bit PC works if it has at least 8 GB of memory, an SSD, and a wired Ethernet
port for the lab. A second drive for Vela's data is recommended, not
required. Retired business mini PCs are the cheapest source. The built-in
port becomes the lab port, and vela-01 joins the update network only
through a USB adapter that you unplug afterwards, so it can never sit on
two networks by accident.

</details>

<details>
<summary><b>Choosing names.</b> The server is always vela-01, at 10.44.0.10.</summary>

The server keeps the name vela-01 and the address 10.44.0.10 in every range
([Range builds, section 2](../range-builds.md#2-lab-addresses)).

</details>

<details>
<summary><b>Before you start.</b> An install USB, a USB network adapter and the update network. No lab gear.</summary>

- An **install USB**, one of the two in step 1.
- A **USB adapter for the update network**: USB Wi-Fi or USB Ethernet. The
  built-in port stays empty for the whole build.
- The **update network** itself: a home or office network you control, by
  cable or Wi-Fi. See
  [Getting software into a closed lab](../closed-lab-updates.md), option A.
- A **wired USB keyboard and a screen** for vela-01, for steps 1 to 3 and 7.
- **adm-01** on the same update network (on Wi-Fi is fine), to paste the
  long commands over ssh instead of typing them.
- **Not needed yet:** rsw-01, any other lab device, or a lab cable.

</details>

</details>

---

## Install Debian

> **The PC ran something before?** Installing erases its system drive. An
> older Vela server's events, cases and settings go with it. To keep them,
> first make a copy on a USB drive:
> [Make a backup](backup-restore-vela-01.md#make-a-backup). It covers what to
> do on an older server that does not have the command yet.

### Step 1. Choose an install USB and set the BIOS

**Pick one way:**

| Way | What it does | Go to |
|---|---|---|
| **A. Auto-install USB** (draft; least typing) | Installs Debian and runs this guide's steps 2 to 6 by itself | Do the BIOS part below, then [Install with the auto-install USB](#install-with-the-auto-install-usb) right after it |
| **B. By hand** | You answer the installer and paste each command | Everything below, in order. The USB is the [Offline Debian install USB](../offline-debian-usb.md), Parts 1 and 2 |

**Set the BIOS once** (both ways), before you install:

1. Turn the PC on and press the firmware key repeatedly (**F10** on HP
   business PCs) until the settings open.
2. Turn the built-in **Wi-Fi card off** if the PC has one, and check that
   **starting from USB** is allowed. Menu names differ by model; look under
   **Advanced** for the port and boot options.
3. Save and exit.

### Install with the auto-install USB

Way A only (way B: go on to step 2). You need the **auto-install USB**. No
drive yet? Make it first on your Windows PC with the
[Auto-install USB](auto-install-usb.md) guide. You never install Debian by
hand: the drive does it.

> **This erases vela-01's internal disk.** The installer stops once, on
> **Write the changes to disks?**, and names the disk first. Rebuilding a
> server that has Vela data? Make the backup at the top of this part first,
> and make the USB drive again if it is older than 2026-12-24: an older one
> can mix up two NVMe drives and offer to erase the one with the data.

1. Plug in the **USB adapter** for the update network: USB Ethernet cabled
   to your home or office router, or USB Wi-Fi. Leave the **built-in port
   empty**: it becomes the lab port.
2. Plug in the auto-install USB and turn vela-01 on. Open the one-time boot
   menu (**F9** right after power-on on HP business PCs) and choose the USB
   entry that starts with **UEFI**.
3. In the Debian menu, **Vela auto-install (erases the disk) ...** is the
   first line (on a USB made before 2026-12-24 it is the **last** line:
   don't press Enter on Graphical install). Choose it,
   then **vela-01 Vela server, Arx build**. (The first entry, **Read me
   first**, shows these steps on screen; **Esc** goes back.)
4. Answer the few screens it shows. It may skip any of them:

| Installer screen | Choose or type |
|---|---|
| Wireless network and passphrase | USB Wi-Fi only: the update network's name and password |
| Hostname | Filled in from the menu line you picked: **vela-01**. A USB drive made before 2026-12-27 can show another device's name here: type the right one. Then **Continue** |
| What should this computer do with its second drive? | Only with a second drive. Press **Enter** on the highlighted answer: **Vela data** for a blank drive, **Keep** for a drive that already has Vela data. A drive with something else on it highlights **Leave it alone**; to use it for Vela data anyway, choose **Vela data (erases the drive)** |
| This computer has a hardware problem | Only if the check before the install finds one: a loose or failing drive, or bad memory. Nothing is erased yet. Choose **Turn the computer off to fix it**, do what the screen says, and start again from the USB drive |
| Write the changes to disks? | The screen names the disk, for example **/dev/nvme0n1, Samsung SSD 980 500 GB**. If it is vela-01's internal disk, choose **Yes** (highlighted). If not, choose **No** and turn the PC off: nothing is erased yet |
| Installation complete: take the USB drive out now | Before it, the bar can stand still for several minutes: wait. Then pull the USB drive out and choose **Continue** |
| VELA: this computer's drive is not answering | Only if the drive drops out during the install. Turn the computer off, unplug it, push the drive back in firmly, and start again from the USB drive |

   The network port is picked by itself (the USB adapter). If
   **Network autoconfiguration failed** appears instead, check the
   adapter's cable and lights, choose **Go Back**, and pick the adapter:
   its name has a **u** and a number near the end (**enp0s20f0u2**) or
   starts with **enx**; USB Wi-Fi starts with **wl**.

5. After the restart, leave vela-01 on the update network. It sets itself
   up (this guide's steps 2 to 6) in 20 to 40 minutes; the screen shows
   **== vela-firstboot** and **== 1/7** to **== 7/7** lines.

**You should see:** at the login prompt, **Vela: vela-01 is provisioned
(first-start setup done)**.

A USB drive built before 2026-12-24 stops at **DONE: vela-01 is provisioned**
instead. That is finished too: press **Enter** for the login prompt.

6. Optional: give it the name on its sticker. Log in with the USB's
   account (**labadmin** unless you set **--account**; USB drives built
   before 2026-12-23 use **parallax**), at its keyboard (or
   ssh in from adm-01 as in [step 3](#step-3-check-the-update-network-and-move-to-adm-01))
   and run:

| Option | Fill in | What it does |
|---|---|---|
| **--asset** | Jupiter | The name on the server's sticker. Stored as the pretty hostname; the hostname stays vela-01 |

```
sudo vela-setup --asset Jupiter
```

Then go to [step 7](#step-7-close-the-update-path-restart-and-check).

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
| is not a role name this script provisions | The hostname was mistyped. Run it again with **--name vela-01** |

It also runs by itself at every start until it succeeds. To run it now:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | vela-01 | Use this role name (and rename the server) |
| **--lab-iface** | eno1 | The built-in wired port |

```
sudo vela-firstboot
```

</details>

<details>
<summary><b>Rebuilding with Keep.</b> The data drive keeps its data; settings come back from the backup.</summary>

Keep keeps Vela's store (events, cases, kept captures) on the second
drive, but Vela's settings (/etc/vela) and the nightly backups
(/var/backups/vela) live on the first drive, which the install erases. Make
the backup at the top of this part before you rebuild; after the
first-start setup finishes, put the settings back with
[vela-restore](backup-restore-vela-01.md#restore-after-a-rebuild).

</details>

### Step 2. Install Debian 13

Way B only.

1. Plug in the **USB adapter** now, before you start the installer. For USB
   Ethernet, cable it to your home or office router. Leave the **built-in
   port empty**.
2. Plug the install USB into vela-01 and turn it on. Open the one-time
   boot menu (HP business PCs: press **F9** right after power-on) and
   choose the USB entry that starts with **UEFI**.
3. Answer each installer screen, in this order. A screen that doesn't
   apply to your computer may not show; go on to the next row.

| Installer screen | Choose or type |
|---|---|
| Installer menu | **Graphical install** |
| Language, Location, Keyboard | **English**, **United States**, **American English** |
| Primary network interface | The USB adapter. USB Wi-Fi starts with **wl** (then its network name and password). USB Ethernet starts with **enx**, or has a **u** and a number near the end, such as **enp0s20f0u2**. Not the built-in port |
| Network autoconfiguration failed | Only with no connection: check the cable or Wi-Fi password and choose **Retry** |
| Hostname | **vela-01** |
| Domain name | **home.arpa**, or your organization's own lab domain if it has one |
| Root password | Leave **both** boxes **empty** (so the next account gets administrator rights) |
| Full name and username | **labadmin** (or your own; then use it wherever this guide says labadmin) |
| User password | A strong password, typed twice. Record it |
| Time zone | Your time zone (for example **Pacific**) |
| Partitioning method | **Guided - use entire disk** |
| Disk to partition | The **internal** system disk (the NVMe drive). Not the USB drive, and not a second data drive |
| Partitioning scheme | **All files in one partition** |
| Partition overview | **Finish partitioning and write changes to disk** |
| Write changes to disks? | **Yes** |
| Scan extra installation media? | **No** |
| Use a network mirror? | **No** |
| Package usage survey | **No** |
| Software selection | Untick **Debian desktop environment** and **GNOME**. Tick only **SSH server** and **standard system utilities** |
| Force GRUB to EFI removable path? | **No** |
| Installation complete | Take out the USB drive, then click **Continue** |

**You should see:** vela-01 starts to a text login. Log in as labadmin.

### Step 3. Check the update network and move to adm-01

1. On vela-01, test the internet:

```
ping -c 3 deb.debian.org
```

   **You should see:** three replies. No replies? Open **The update network
   is not up** below, then come back.

2. Show vela-01's address on the update network:

```
ip -br -4 addr
```

   It is the number next to the **wl** or **enx** name, before the slash.
   (**lo** 127.0.0.1 is not it.)

3. On **adm-01**, on the same network, open **PowerShell** and connect,
   with that address in place of ADDRESS:

```
ssh labadmin@ADDRESS
```

   Type **yes** at the fingerprint question, then the password. From here
   to step 7, paste every command into this window. No adm-01 at hand?
   Type them at vela-01's own keyboard.

<details>
<summary><b>The update network is not up.</b> Give the USB adapter its settings by hand.</summary>

Do this when the ping fails, or when Debian was installed with no network.

1. List the ports, with the USB adapter plugged in:

```
ip -br link
```

   Use the name starting with **enx** (USB Ethernet) or **wl** (USB Wi-Fi).
   If there is no **wl** name for a USB Wi-Fi adapter, it is missing its
   firmware. Plug the install USB back in and paste this line: it installs
   the Wi-Fi firmware from the USB and tidies up. Then unplug the adapter,
   plug it in again and run ip -br link.

```
D=$(lsblk -rpno NAME,FSTYPE | awk '$2=="iso9660"{print $1}' | tail -1); sudo mkdir -p /mnt/usb && sudo mount -o ro $D /mnt/usb && printf 'Types: deb\nURIs: file:/mnt/usb\nSuites: trixie\nComponents: main non-free-firmware\nTrusted: yes\n' | sudo tee /etc/apt/sources.list.d/usb-dvd.sources && sudo sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list; sudo apt update && sudo apt install -y firmware-linux firmware-misc-nonfree firmware-mediatek firmware-realtek firmware-atheros firmware-iwlwifi firmware-brcm80211 wpasupplicant iw wireless-regdb rfkill usbutils; sudo rm -f /etc/apt/sources.list.d/usb-dvd.sources; sudo umount /mnt/usb
```

2. **USB Ethernet:** paste or type this one line. It finds the enx name,
   writes the settings and starts the port:

```
P=$(ls /sys/class/net | grep '^enx'); printf 'allow-hotplug %s\niface %s inet dhcp\n' $P $P | sudo tee /etc/network/interfaces.d/vela-update; sudo ifup $P
```

3. **USB Wi-Fi:** open a settings file:

```
sudo nano /etc/network/interfaces.d/vela-update
```

   Type these four lines, with the adapter's name in place of WIFI-PORT and
   your update network's name and password:

```
allow-hotplug WIFI-PORT
iface WIFI-PORT inet dhcp
    wpa-ssid "UPDATE-NETWORK-NAME"
    wpa-psk "UPDATE-NETWORK-PASSWORD"
```

   Save with **Ctrl+O**, **Enter**, **Ctrl+X**, then start it:

```
sudo ifup WIFI-PORT
```

4. If ifup says there is **no DHCP client**, Debian was installed with no
   network. Plug the install USB back in, paste this line (it installs
   **dhcpcd-base** from the USB), then run ifup again:

```
D=$(lsblk -rpno NAME,FSTYPE | awk '$2=="iso9660"{print $1}' | tail -1); sudo mkdir -p /mnt/usb && sudo mount -o ro $D /mnt/usb && printf 'Types: deb\nURIs: file:/mnt/usb\nSuites: trixie\nComponents: main\nTrusted: yes\n' | sudo tee /etc/apt/sources.list.d/usb-dvd.sources && sudo sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list; sudo apt update && sudo apt install -y dhcpcd-base; sudo rm -f /etc/apt/sources.list.d/usb-dvd.sources; sudo umount /mnt/usb
```

Then repeat the ping. allow-hotplug starts the adapter whenever it is
plugged in, so the same file works for later updates. The lab port's
settings live in a separate file that the setup script writes.

</details>

### Step 4. Add the data drive (only with a second drive)

Skip this step if vela-01 has one internal drive. Otherwise the second
drive holds Vela's data (events, captures, logs), mounted at **/srv/vela**.

1. List the drives:

```
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS,MODEL
```

   Debian is on the drive with a partition mounted at **/** (often
   nvme0n1). The data drive is the **other** internal disk, with nothing
   under MOUNTPOINTS (often nvme1n1). The USB drive (sda) is not it.

2. **This erases the drive you name.** The line below uses nvme1n1. If
   yours has another name, change DISK; for a SATA drive such as sdb, also
   change p1 to 1. It erases the drive, makes one partition, names it
   **vela-data** and mounts it at every start:

```
DISK=/dev/nvme1n1; PART=${DISK}p1; sudo wipefs --all $DISK && printf 'label: gpt\n,,L\n' | sudo sfdisk $DISK && sudo mkfs.ext4 -F -L vela-data $PART && sudo mkdir -p /srv/vela && echo 'LABEL=vela-data /srv/vela ext4 defaults,nofail 0 2' | sudo tee -a /etc/fstab && sudo systemctl daemon-reload && sudo mount /srv/vela && findmnt /srv/vela
```

**You should see:** the last line shows **/srv/vela** on your partition
with type **ext4**.

## Set up vela-01

### Step 5. Get the scripts

**Prompt:** vela-01:~$ (the ssh window from step 3, or its keyboard)

1. Give apt Debian's online package archive. An install from the USB has
   none, so it cannot download anything yet:

```
printf 'Types: deb\nURIs: http://deb.debian.org/debian\nSuites: trixie trixie-updates\nComponents: main non-free-firmware\nSigned-By: /usr/share/keyrings/debian-archive-keyring.gpg\n\nTypes: deb\nURIs: http://security.debian.org/debian-security\nSuites: trixie-security\nComponents: main non-free-firmware\nSigned-By: /usr/share/keyrings/debian-archive-keyring.gpg\n' | sudo tee /etc/apt/sources.list.d/debian.sources
```

2. Turn off the installer's DVD entry. "No such file or directory" is fine
   here: there is no entry to turn off.

```
sudo sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list
```

3. Install curl, the download tool the next line uses:

```
sudo apt update && sudo apt install -y curl
```

4. Download the newest version of both scripts from Parallax Labs:

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done
```

**You should see:** both files listed when you run:

```
ls vela-*.sh
```

### Step 6. Run the setup script

**Prompt:** vela-01:~$

Run the line below. It works for most servers as it is: the script finds the
lab port (the built-in one) and a data drive at /srv/vela by itself. On the
guides site, fill in the options you need and the command updates to match:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | vela-01 (required) | The role name. |
| **--asset** | Jupiter | The name on the server's sticker (see the asset-name tip below). Stored as the pretty hostname; the hostname stays vela-01 |
| **--lab-iface** | eno1 | The built-in wired port, never the USB adapter. Only needed if the script stops and asks for it |
| **--data** | /srv/vela | Where Vela keeps its data. Only needed for a folder other than the data drive from step 4 |
| **--desktop** | on or off | Adds a desktop with a sign-in screen, for people who don't use the command line yet, or to present to a class. Leave it off for a normal server; you can [add it later](#optional-add-a-desktop) |
| **--student** | student | Adds a limited account for signing in at the server's own screen: no administrator rights. It asks for the password. You can [add it later](#optional-add-a-desktop) |
| **--lab-dns** | on or off | Small range without srv-01 only: vela-01 also answers lab DNS ([Provision srv-01](provision-srv-01.md#lab-dns-on-vela-01-small-ranges)) |

```
sudo bash vela-setup.sh --name vela-01
```

It takes 20 to 30 minutes: the system update, then Docker and Vela.

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, then **Done. vela-01 is provisioned.** Section 6 is the long one: it
prints its own "1/6" to "6/6" lines while it installs Vela. NOTE lines are
information, not errors.

<details>
<summary><b>What the script sets, and how to see it.</b> Every setting, with the command that shows it.</summary>

| Script step | Value | See it with |
|---|---|---|
| 1. Name | vela-01, also in /etc/hosts | hostname |
| 2. Account | labadmin in the sudo group; ssh server on | groups labadmin |
| 3. Lab address | /etc/network/interfaces.d/vela-lab: the lab port, static 10.44.0.10/24, no gateway, no DNS. Any installer lines for that port in /etc/network/interfaces are commented out with #vela# (the original is kept as /etc/network/interfaces.before-vela) | cat /etc/network/interfaces.d/vela-lab |
| 4. Safety | Docker manages forwarding for Vela's own containers only, with the FORWARD policy DROP, so vela-01 never routes between networks | sudo iptables -S FORWARD |
| 5. Update and tools | Full system update; curl, ca-certificates, python3, openssh-server, iputils-ping, bind9-dnsutils, netcat-openbsd, ethtool, tcpdump, nano | apt list --installed |
| 6. Vela | Docker from Debian, Vela server in /opt/vela, data in /srv/vela, service vela starting at boot, settings /etc/vela/vela.env | systemctl status vela |
| 7. Record | /etc/vela/lab-role; commands vela-setup, vela-check, vela-hardware, vela-backup and vela-restore; the daily hardware check; a first backup in /var/backups/vela | cat /etc/vela/lab-role |

</details>

### Step 7. Close the update path, restart and check

1. Restart vela-01. The ssh window closes; that is expected:

```
sudo reboot
```

2. Unplug the USB adapter (the update network) while it restarts. From here
   until it joins the range, vela-01 is on no network, so ssh cannot reach
   it. Use its keyboard and screen.
3. Log in as labadmin (or the account you logged in with above) and run:

```
sudo vela-check
```

**You should see:** PASS lines, including **Vela health ok** (Vela can take
2 minutes to start; if that line fails, wait and run the check again), and a
last line starting with **READY**. These WARN lines are expected:

- "Lab cable not connected", until vela-01 joins the range.
- "/srv/vela is not a separate disk", only if vela-01 has one drive.

vela-01 is ready. With no other lab gear yet, stop here: turn it off with
sudo poweroff, and go on to the next device
([Provision rsw-01](provision-rsw-01.md) if you have not built it).

## Optional: add a desktop

vela-01 starts to a text login, and most servers stay that way. Add a
desktop when a newer student will look around on the server itself, or when
you present from it on a screen or projector. You can add it at any time
after setup; nothing is reinstalled, and Vela keeps running.

1. Put vela-01 on the **update network**: unplug the lab cable if it is in,
   and plug in the USB adapter.
2. Log in at its keyboard and run the line for the way you installed it. It
   takes 5 to 15 minutes.

   Installed with the **auto-install USB**:

```
sudo vela-firstboot --desktop
```

   Installed **by hand** (steps 2 to 6):

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo bash vela-setup.sh --desktop
```

**You should see:** the sign-in screen, with the neon server racks behind it.

3. Sign in with the same account as before (**labadmin**, unless you chose
   another). **Applications** at the top left opens the menu; **File System**
   on the desktop shows the server's folders. For the Vela dashboard, open
   the browser and go to:

```
http://localhost:8040
```

4. Unplug the USB adapter, and plug the lab cable back in if vela-01 has
   joined the range. Then open **Applications**, **Terminal Emulator** and run:

```
sudo vela-check
```

   **You should see:** **READY**, with a **Desktop** section.

| Good to know | |
|---|---|
| Sleep and screen | The server never sleeps and the screen never turns itself off, so a projector or HDMI switch keeps its picture. **Log out** when you leave it |
| The account | labadmin can change anything on the server with sudo. Give students their own account (below) |
| Another background | Right-click the desktop, **Desktop Settings** |
| Memory | About 0.5 to 1 GB more while someone is signed in, most of it the browser |

**A student account.** It signs in at the server's screen and can look
around. It cannot use sudo or ssh, restart the server or change its network.
Run the line for the way you installed the server; it asks for the new
account's password near the start.

   Installed with the **auto-install USB**:

```
sudo vela-firstboot --student student
```

   Installed **by hand**:

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo bash vela-setup.sh --student student
```

   **You should see:** **Added student account student**, and later **Done.**
   To delete it: sudo deluser --remove-home student

Back to the text login (the desktop stays installed, ready for next time):

```
sudo vela-setup --no-desktop
```

## Optional: ask for a sign-in on the dashboard

Vela's dashboard is open to anyone on the lab network until you add the
first sign-in. After that, everyone signs in, and each sign-in has a level:

| Level | Can do |
|---|---|
| **viewer** | Look at everything, change nothing. For newer students and the class wall |
| **analyst** | Also triage alerts, work cases and keep captures. For labs that use them |
| **admin** | Also the Admin view and the instructor notes. For you |

Sensors keep reporting without a sign-in. These sign-ins are for the
dashboard only; they are separate from the accounts on the server itself.

1. Add yourself first, with your own name in place of **admin1**. It asks for
   a password (8 or more characters). It is sent over https, so nobody on the
   lab network can read it.

```
sudo vela-accounts add admin1 --level admin
```

   **You should see:** **Vela now asks everyone to sign in.**
   "Command not found" means Vela is older than this option: put
   vela-01 on the update network, run this line, then try again. Your events,
   cases and settings stay.

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo bash vela-setup.sh --update
```

2. Add the students, one of two ways. **One view-only sign-in for the class:**

```
sudo vela-accounts add class
```

   **Or one per student:** this makes student-01 to student-30 and shows
   their passwords once, so copy them before you clear the screen. Use seat
   numbers like these, not students' names.

| Option | Fill in | What it does |
|---|---|---|
| **--level** | analyst | What they may do: viewer (the default) or analyst |

```
sudo vela-accounts seats 30
```

3. Open the dashboard. The browser moves to an https address by itself and warns
   you the first time: [trust the certificate](#trust-the-certificate). Then
   sign in. Your name and **Sign out** are at the top right.

| To do this | Run |
|---|---|
| See every sign-in | sudo vela-accounts list |
| Set a new password | sudo vela-accounts password class |
| Let a student triage and work cases | sudo vela-accounts level student-01 analyst |
| Delete a sign-in | sudo vela-accounts remove student-01 |
| Stop asking for a sign-in | sudo vela-accounts off |

**Locked out?** These commands work at the server's own keyboard or over
ssh, whatever happens to the dashboard: set a new password, or turn sign-in
off.

### Trust the certificate

Browsers trust websites that a public authority vouches for. A closed lab has
none, so vela-01 vouches for itself, and each computer must be told once that
this is really vela-01. The certificate works for vela-01 only.

**On adm-01 (Windows).** Open **PowerShell** and copy the certificate from vela-01
over ssh:

```
scp labadmin@10.44.0.10:/etc/vela/tls/vela.crt $HOME\vela.crt
```

Then trust it, for your Windows account only. Windows asks if you are sure:
select **Yes**.

```
Import-Certificate -FilePath $HOME\vela.crt -CertStoreLocation Cert:\CurrentUser\Root
```

Close every browser window and open Vela again:

```
https://10.44.0.10:8443
```

**You should see:** the sign-in page, with no warning.

**On a computer where you can't change settings,** such as a school computer:

1. On vela-01, show the certificate's fingerprint:

```
sudo vela-https
```

2. In the browser, select **Not secure** next to the address, then the
   certificate details, and find the SHA-256 fingerprint of the certificate.
3. If the two match, select **Advanced**, then **Proceed**. If they don't, stop:
   something else is answering as vela-01.

> **px Hack: Make the warning a lesson.** Have students compare the fingerprint
> before they go on. Clicking past a warning without checking is how a fake
> site wins.

| To do this | Run on vela-01 |
|---|---|
| See if https is on, and the fingerprint | sudo vela-https |
| Make a new certificate, if the old key may have been copied | sudo vela-https new |
| Turn https off. Passwords can then be read on the network | sudo vela-https off |
| Turn it back on | sudo vela-https on |

> **Sensors have a dashboard too.** sen-N1 serves its own at port 8040, with
> its own sign-ins. To close it as well, turn https on there with sudo vela-https on,
> then run step 1 on sen-N1.

## Join the range

Do this part once rsw-01 is provisioned. adm-01 and rsw-01 are enough; the
sensor and endpoint can come later.

1. Plug rsw-01 into power and wait 1 minute.
   Cable vela-01's **lab port** (the built-in one) to rsw-01 **ether5**, and
   adm-01 to **ether2**. Nothing on adm-01 changes:
   the cable is the only new thing.
2. On adm-01, open **PowerShell** and connect to vela-01's lab address:

```
ssh labadmin@10.44.0.10
```

3. Check it again:

```
sudo vela-check
```

   **You should see:** **READY**, now with **Lab cable connected** and **Lab router ... answers ping**.

4. In adm-01's browser, open the dashboard:

```
http://10.44.0.10:8040
```

   **You should see:** the Vela dashboard with **VELA-01 · CLASS WALL** in the top bar. It
   shows no live sensor yet; that is normal until sen-N1 is connected.

The [Reference range](reference-range.md) guide adds the sensor and the
endpoint. Once the range is complete, one command checks the whole lab before
class: [Is the lab ready?](lab-ready-check.md)

> **px Hack: Label both ports.** vela-01 has two kinds of network port and
> only one of them may ever touch the lab. Put a "LAB" label next to the
> lab port and an "UPDATE ONLY" label on the USB adapter, and keep
> the adapter in a drawer, not in the PC. A server that can't reach the
> internet by accident is the whole point of a closed lab.

> **px Hack: Asset names on the sticker, role names on the network.**
> Hostnames are always role names (adm-01, ep-01, vela-01), so every
> guide, script and dashboard works the same in every lab. A favorite
> name on a sticker (Juno, Topaz) is an **asset name**: it says which
> physical box this is, not what job it does today. Add it to the setup
> line with **-AssetName Juno** (Windows) or **--asset Juno** (Linux) and
> it is stored as the Computer description or the pretty hostname, so the
> sticker and the device still match while the network sees only the
> role. Record both in the gear inventory.

---

## Reference

### Troubleshooting

| Problem | Fix |
|---|---|
| Vela shows **HARDWARE** at the top, or vela-check has a line that starts with **Hardware:** | The line says which part and what to do. See every check: sudo vela-hardware. After the repair, clear the old errors: sudo vela-hardware fixed |
| Step 3: ifup says "no such device" | The name is wrong or the adapter is not recognized: run ip -br link with the adapter plugged in; for USB Wi-Fi with no **wl** name, use the firmware line in step 3's **The update network is not up** |
| Step 3: still no ping replies | USB Wi-Fi: check the network's name and password in /etc/network/interfaces.d/vela-update (or /etc/network/interfaces, where the installer puts them), then sudo ifdown and sudo ifup with the adapter's name |
| Step 5: apt or curl cannot reach the internet | The update network dropped: repeat the ping in step 3 |
| Step 6: "the internet reaches this device through ... the port that becomes the lab port" | The update network is on the built-in port. Move it to the USB adapter, unplug the built-in port and run the line again |
| Step 6: "more than one wired port" | Run the line again with --lab-iface and the lab port's name |
| Desktop: "unknown option --desktop" | The vela-setup on the server is older than the desktop option. Use the line for your server in [Add a desktop](#optional-add-a-desktop): it fetches the newest script first |
| Step 6 stops with an error | Run the same line again; it is safe to repeat |
| vela-check: "/srv/vela is not a separate disk" | The data drive is not mounted: findmnt /srv/vela, then step 4 |
| vela-check: "vela-lab file has a gateway or DNS line" | Run sudo vela-setup again; it rewrites the lab port's settings |

### Updating vela-01 later

vela-01 needs no screen or keyboard for this. Sit at a computer that is cabled
to the lab and is also on your **update network** over Wi-Fi, such as adm-01.
Use a home or office network you control, never a school one. Copy and paste
every line: right-click in the PowerShell window to paste.

1. Leave vela-01's lab cable in. Plug the **USB network adapter** into vela-01
   and cable it to the update network. Wait a minute.

2. Sign in over the lab.

**PowerShell**

```
ssh labadmin@10.44.0.10
```

3. Ask for its addresses.

**ssh (vela-01)**

```
hostname -I
```

   **You should see:** 10.44.0.10 and a second address from your update
   network. Write the second one down. Ignore any that start with **172**.

   **Only 10.44.0.10, or one that starts with 169.254?** Common with an
   adapter vela-01 wasn't installed with. Check that the adapter's cable goes
   to a **LAN** port of your update network's router and has a light at both
   ends. Then paste this line. The second address shows at the end, after up to
   a minute. A message that the port isn't configured is fine.

```
for d in /sys/class/net/*; do readlink -f $d | grep -q /usb && P=${d##*/}; done; echo "iface $P inet dhcp" > /tmp/usb; sudo ifdown -i /tmp/usb $P; sudo ifup -i /tmp/usb $P; hostname -I
```

4. Type **exit**. Now unplug vela-01's **lab cable**. Leave the USB adapter in.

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

   **You should see:** a prompt with the name **vela-01**.

6. Update. This takes about 5 to 20 minutes.

**ssh (vela-01)**

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo bash vela-setup.sh --update
```

   **You should see:** **Done. vela-01 is provisioned.** near the end.
   If the window closes or the network drops, sign in again as in step 5 and
   run the same line again. It is safe to repeat.

7. Type **exit**. Unplug the **USB adapter** and plug the **lab cable** back in.

8. Sign in over the lab and check.

**PowerShell**

```
ssh labadmin@10.44.0.10
```

**ssh (vela-01)**

```
sudo vela-check
```

   **You should see:** a last line that starts with **READY**. If it
   says a restart is pending, run **sudo reboot** and check again.

Events, cases, settings, sign-ins and passwords stay. The first run on an older
vela-01 also adds what is new since it was built.


### Backups and a standby server

vela-01 backs itself up every night, onto its own disk. For a copy that
survives a rebuild, plug in a USB drive and run **sudo vela-backup --usb**.
**sudo vela-restore --usb** puts it back, on this server or on a standby. See
[Back up and restore a lab device](backup-restore-vela-01.md).

### Why vela-01 has no gateway and no DNS

The lab network never leads to the internet. A gateway would give every
device on it a path out, and a DNS server would send name lookups out.
vela-01 answers on its fixed address only, and every guide uses that address.

### Authorization

vela-01 stores what the range's sensors see. In LIVE mode that is real lab
traffic, which never leaves vela-01 and never goes into a repository (hard
rule 3). Never connect vela-01 to a school or district network
([classroom-use.md](../classroom-use.md)).

### Official links

- Debian 13 (trixie): https://www.debian.org/releases/trixie/
- Debian installation guide (amd64): https://www.debian.org/releases/trixie/amd64/
- Docker in Debian (docker.io): https://packages.debian.org/trixie/docker.io
- ifupdown and Wi-Fi (wpa-ssid, wpa-psk): https://wiki.debian.org/WiFi/HowToUse
