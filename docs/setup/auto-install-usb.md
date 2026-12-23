# Auto-install USB: provision a PC lab device in one pass (DRAFT)

> **DRAFT for review (2026-12-16).** This guide and its scripts are new and
> have not run on real hardware yet. If what you see differs from a "You
> should see" line, report it, and the guide gets fixed.

This guide builds **one USB drive** that turns any 64-bit PC into a lab
device by itself. You pick the device's role in the USB's boot menu,
confirm the disk once, and walk away: the drive installs **Debian 13**, and
at the first start the computer runs the Vela setup script for that role
(the same script every device guide uses). One drive covers every PC role,
so you can provision a spare computer on the fly. Allow about 10 minutes of
your time per device; the computer then works by itself for 20 to 60
minutes.

Raspberry Pis do not use this drive. They start from an SD card flashed
with Raspberry Pi Imager, as their device guides show.

> **Two computers, and you never install Debian by hand.** This guide uses
> two machines, and every step says which one it happens on:
>
> | Machine | What it is | Steps |
> |---|---|---|
> | **Your Windows PC** | The computer you are reading this on, used for downloads and administration. It **builds the USB drive**. Windows stays as it is | 1, 2, 3 |
> | **The device** | The computer that becomes a lab device (for example the one that becomes px-vela-01). The USB drive **installs Debian on it by itself** | 4, 5, 6 |
>
> The Debian in step 1 is only a small app inside Windows (WSL), because
> the tool that adds Vela's answers to the Debian image runs on Linux. It
> does not touch the device, and you may already have it.

> **The drive erases the computer's internal disk.** Every Vela entry in
> its boot menu installs Debian over the computer's first internal disk.
> The installer stops once, on **Write the changes to disks?**, and names
> that disk before anything is erased (Yes is highlighted there, so read
> the disk name before you press Enter). A second internal drive is never
> touched. Keep the drive labeled and away from computers you do not mean
> to rebuild.

**What it builds**

| Boot menu entry | Role | Desktop | Device guide (for what comes after) |
|---|---|---|---|
| vela-01 Vela server, Arx build | Vela server (dedicated) | None | [Provision vela-01](provision-vela-01.md) |
| vela-01 Vela server, Capitolium build | The whole Vela stack on one box | Xfce | [Build a Capitolium range](capitolium-range.md) |
| ep-NN Endpoint | Endpoint | None | [Provision ep-01](provision-ep-01.md) |
| ep-10 Practice target | Endpoint with Juice Shop and DVWA (--targets) | None | [Provision ep-10](provision-ep-10.md) |
| sen-NN Network sensor | Network sensor | None | [Provision sen-N1](provision-sen-n1.md) |
| sen-Hn Honeypot | Honeypot: fake file server that reports every touch to Vela (draft) | None | [Provision sen-H1](provision-sen-h1.md) |
| sen-RTn Red-team workstation | Red-team workstation, with Metasploit unless the image was built with --no-metasploit | Xfce | [Provision sen-RT1](provision-sen-rt1.md) |
| ops-NN Ops workstation | Ops workstation with Brave (or the browser chosen with --browser) | Xfce | [Provision ops-01](provision-ops-01.md) |
| srv-NN Lab services server | Lab DNS for the lab network | None | [Provision srv-01](provision-srv-01.md) |

The installer asks for the **hostname**, filled in with the role's default
name (ep-01, sen-N1 and so on). Change the number for another device of the
same role (ep-03), or add **px-** for a demo device (px-ep-01). The setup
script reads the role and the fixed lab address from that name, exactly as
in the device guides.

**What you need**

- **Your Windows PC** (the one you use for downloads and administration),
  with internet. It builds the USB drive.
- One USB drive of **16 GB or more**. We use a Samsung USB flash drive;
  any USB drive works. **Everything on it is erased.**
- About 4 GB of downloads (the Debian image). On a metered connection,
  check your data plan first.
- For **each device** you install: the **update network** (a home or office network you
  control, not the lab and not a school or district network), reached by a
  **USB Ethernet adapter** or a **USB Wi-Fi adapter**. The computer's
  built-in port becomes its lab port, so it stays unplugged during the
  install.

**Scripts** (from the official Vela repository)

| Script | What it does |
|---|---|
| [scripts/make-auto-usb.sh](../../scripts/make-auto-usb.sh) | Downloads the official Debian 13 DVD 1 image, checks it against Debian's published checksum, and writes a copy with the Vela boot menu and installer answers added. Runs in Debian on Windows (WSL) |
| [scripts/auto-usb/](../../scripts/auto-usb/) | The installer answers (preseed files), the disk picker, the after-install step, Vela's wording for the screens that still show (screens.sh) and **vela-firstboot**, which runs the setup script at the first start |
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | The setup script every device guide uses. vela-firstboot downloads its newest copy, or uses the copy on the USB |

**What the drive answers for you**

| Installer screen | Answer |
|---|---|
| Language, location, keyboard | English, United States, American English |
| Network | The first port with a cable plugged in (the USB adapter), or the Wi-Fi adapter; DHCP on the update network |
| Domain name | **lab.parallax-labs.org** |
| Root password | None, so the administrator gets sudo |
| Administrator | Full name **Lab administrator**, username **parallax**, the password you choose in step 2 |
| Time zone | **America/Los_Angeles** (Pacific) |
| Disk | The first internal disk (NVMe before SATA, never a USB drive): **All files in one partition** |
| Network mirror and package survey | **No** and **No** |
| Software | **SSH server** and **standard system utilities**; the Xfce desktop for vela-01 Capitolium, sen-RTn and ops-NN |
| Firmware | Every Wi-Fi and Bluetooth firmware package and the wireless tools on the DVD (the same list as Part 5 of the [Offline Debian install USB](../offline-debian-usb.md)) |

---

## Step 1. Debian inside Windows: check, install only if missing

**Where: your Windows PC.** Nothing here touches the device.

The image is built with **xorriso**, the standard Linux tool for editing
Debian's install images. Windows runs it in **WSL** (Windows Subsystem for
Linux), Microsoft's built-in way to run Debian as an app inside Windows. It
does not replace Windows or change your files. You set it up once, and
later USB builds on the same PC reuse it. Microsoft's guide:
https://learn.microsoft.com/windows/wsl/install

**First check whether you already have it.** Open PowerShell (Start menu,
type PowerShell, open **Windows PowerShell**) and list the Linux apps
installed:

```powershell
wsl -l -v
```

- **Debian is in the list:** you are done here. Go to step 2.
- **Debian is not in the list, or you get an error:** install it:

1. Open **PowerShell as administrator**: Start menu, type PowerShell,
   right-click **Windows PowerShell**, choose **Run as administrator**,
   and choose **Yes**.
2. Install WSL with Debian:

```powershell
wsl --install -d Debian
```

3. Restart Windows when it asks.
4. After the restart a **Debian** window opens by itself (if not, open
   **Debian** from the Start menu). It asks for two things:

| Prompt | Type |
|---|---|
| Enter new UNIX username | A short lower-case name, for example **parallax** |
| New password, Retype new password | A password for Debian on this PC. You need it when the script installs its tools |

**You should see:** a prompt ending in **$**. Close the Debian window.

## Step 2. Build the image (on the Windows PC)

**Where: your Windows PC.** The device stays off until step 4.

Run this once, and again whenever Debian releases a new point release or
Vela's setup changes (the image carries a copy of the setup script, but
each device downloads the newest one when it can).

1. Open PowerShell (not as administrator) and get the latest Vela files (see
   [Git on Windows](https://parallax-labs.org/guides/#git-on-windows)):

```powershell
cd C:\Users\<you>\dev\vela
```

```powershell
git pull
```

- The first line moves into your copy of the Vela repository.
- git pull downloads the latest Vela, including the scripts.

2. Build the image. Fill in your Windows user folder name:

| Option | Fill in | What it does |
|---|---|---|
| **--out** | /mnt/c/Users/&lt;you&gt;/Downloads (required) | Where the images go: your Windows Downloads folder as Debian sees it. A Debian 13 DVD 1 image already there (from the Offline Debian install USB guide) is checked and reused instead of downloaded again |
| **--account** | parallax | The administrator username on every device |
| **--timezone** | America/Los_Angeles | The devices' time zone |
| **--prefix** | smith | Lab prefix in front of every hostname (smith-ep-01): 1 to 8 letters and digits. It changes only the names, not the addresses; px also adds 100 to each address. Leave it out and the script asks; press Enter for none |
| **--ask-password** | on or off | Do not store a password on the USB: the installer asks for it on each device instead |
| **--browser** | brave | The ops workstation entry's browser: brave, firefox or none |
| **--no-metasploit** | on or off | The red-team entry leaves out Metasploit (about 1 GB) |

```powershell
wsl -d Debian -- bash scripts/make-auto-usb.sh --out /mnt/c/Users/<you>/Downloads
```

3. Answer its questions:
   - **[sudo] password**: the Debian password from step 1 (only the first
     time, when it installs xorriso).
   - **Lab prefix**: press **Enter** for plain role names (ep-01,
     vela-01), or type a short prefix such as **smith** to get smith-ep-01,
     smith-vela-01. Addresses stay the same either way.
   - **Password** and **Again**: the password for the **parallax** account
     on every device this USB installs. Nothing shows while you type. The
     USB stores only its SHA-512 hash, never the password itself.

**You should see:** **OK ... matches Debian's published SHA256**, then
**Done** and the image's name, for example
**vela-auto-debian-13.2.0-amd64-DVD-1.iso**, in your Downloads folder. The
download takes 10 to 30 minutes; writing the image a few more.

## Step 3. Write the image to the USB drive (Windows)

**Where: your Windows PC**, with the USB drive plugged into it.

Write it with Rufus exactly as
[Offline Debian install USB, Part 2](../offline-debian-usb.md#part-2-write-the-image-to-the-usb-drive-windows)
shows, with one change: at **Boot selection**, click **SELECT** and choose
the **vela-auto-...-DVD-1.iso** file, not the plain Debian image. Choose
**Write in DD Image mode** when Rufus asks.

**You should see:** Rufus says **READY**. Click Cancel if Windows offers to
format the drive. The drive is ready for every device; label it
**Vela auto-install: erases disks**.

> **The EXTRAS partition is not needed** for this drive: the installer adds
> the Wi-Fi firmware from the DVD part by itself. You can still add EXTRAS
> (Parts 4 and 6 of the Offline Debian install USB guide) for Docker and
> newer firmware.

## Step 4. Install a device

**Where: the device**, the computer that becomes the lab device. From here
on you work at the device, not the Windows PC. Move the USB drive over to
it. You do not install Debian yourself: the drive does it.

1. Check the device's guide (table above) for hardware and BIOS settings,
   such as the built-in Wi-Fi turned off.
   A computer that ran something before is erased: copy off what you want to
   keep first.
2. Connect the **update network** with a USB Ethernet adapter (plugged into
   your home or office router) or a USB Wi-Fi adapter. Leave the built-in
   network port unplugged. No lab gear is needed for any of this.
3. Plug in the USB drive and turn the computer on. Open the one-time boot
   menu (on HP business PCs, press **F9** right after power-on) and choose
   the entry for the USB drive that starts with **UEFI**.
4. In the Debian menu, choose **Vela auto-install (erases the disk) ...**.
   The first entry, **Read me first: what to plug in, what it asks**, is
   highlighted: press **Enter** to read a one-page summary of this step on
   the screen, then **Esc** to go back. Then choose the device's role.
5. Answer the few screens the installer shows (the disk screen and the
   last screen also say on screen what to do). It may skip any of them:

| Installer screen | Choose or type |
|---|---|
| Wireless network and passphrase | USB Wi-Fi only: the update network's name and password |
| Hostname: change only the number | The role name, filled in for you with the USB's lab prefix if it has one (for example **ep-01** or **px-ep-01**). Change only the number if needed (ep-03). Then **Continue** |
| What should this computer do with its second drive? | Only with a second internal drive. **New or blank drive:** the highlighted answer suits the role, so press **Enter**. **Drive used before:** **Leave it alone** is highlighted, so nothing is erased by accident. To use the drive, choose the answer that ends in **(erases the drive)**, for example **Vela data at /srv/vela** for vela-01 (see Second drives below) |
| Write the changes to disks? | The screen names the disk the USB picked, for example **/dev/nvme0n1, Samsung SSD 980 500 GB**. It must be the computer's **internal** disk with the model and size you expect, never the USB drive. Then choose **Yes** (it is highlighted) and **Continue**. If it is the wrong disk, choose **No** and turn the computer off: nothing has been erased yet |
| Installation complete: take the USB drive out now | Pull the USB drive out, then choose **Continue** |

The drive picks the network port by itself: the first port with a cable
plugged in (your USB Ethernet adapter, since the built-in port is
unplugged), or the Wi-Fi adapter when no port has a cable. It waits up to
10 seconds for a USB adapter's link.

If **Network autoconfiguration failed** appears, the adapter had no link
or no address when the installer looked. Check the adapter's cable and
lights, choose **Go Back**, and on **Primary network interface** pick the
USB adapter: in the installer its name has a **u** and a number near the
end (for example **enp0s20f0u2**) or starts with **enx**; USB Wi-Fi starts
with **wl**. Names without the **u**, such as **enp1s0** or **eno1**, are
built-in ports.

If any other screen appears, the drive had no answer for it: choose the
highlighted answer, and report the screen so the drive gets one.

**You should see:** the installer works for 10 to 20 minutes by itself
after the disk screen, then the **Installation complete** screen.

## Step 5. First start: the device sets itself up

**Where: the device.** You only watch.

After the restart, keep the update network connected. **vela-firstboot**
runs once, by itself:

1. It waits for the update network (up to 3 minutes).
2. It downloads the newest setup script from GitHub (or uses the USB's copy).
3. It runs the setup script for the role in the hostname, with the role's
   options from the boot menu.

The screen shows its progress in lines starting with **== vela-firstboot**
and the setup script's **== 1/7** to **== 7/7** lines. It takes 10 to 40
minutes (the red-team workstation's Metasploit adds more). Desktop roles
show their login screen when it is done.

**You should see:** at the console login prompt (or after logging in), the
line **Vela: ep-01 is provisioned (first-start setup done)** with your
device's name. The full record is in /var/log/vela-firstboot.log.

> **If it says FAILED**, log in as **parallax** and read the end of the record:
>
> ```bash
> sudo tail -30 /var/log/vela-firstboot.log
> ```
>
> The setup script's last line says what to fix. The common ones:
>
> | Last line says | Fix |
> |---|---|
> | the internet reaches this device through ... the port that becomes the lab port | The update network used the built-in port. Plug a USB Ethernet or Wi-Fi adapter into the update network, unplug the built-in port, and restart |
> | no internet and no offline bundle | The device did not reach the update network. Check the USB adapter's cable or Wi-Fi, then restart. The record also says **update network: not reached** |
> | more than one wired port | Run it again naming the lab port, as below with **--lab-iface** |
> | is not a role name this script provisions | The hostname was mistyped. Run it again with the right name, as below with **--name** |
>
> Then run it again (it also runs by itself at every start until it succeeds):
>
> | Option | Fill in | What it does |
> |---|---|---|
> | **--name** | ep-03 | Use this role name (and rename the device) |
> | **--lab-iface** | enp2s0 | The wired lab port, when the computer has more than one |
>
> ```bash
> sudo vela-firstboot
> ```

## Step 6. Finish in the device's guide

**Where: the device**, at its console, or over SSH from your Windows PC.

The device is now where its own guide is after its setup-script step.

**Per-device options.** The boot menu sets each role's options (Capitolium
build, practice targets, Metasploit, browser). Options that differ from one
device to the next are added afterward: log in (or connect with SSH) and run
the setup script again with them. It keeps everything else as it is:

| Option | Fill in | What it does |
|---|---|---|
| **--asset** | Jupiter | The name on the device's sticker. Stored as the pretty hostname; the hostname stays the role name |
| **--lab-iface** | enp1s0 | The wired lab port, when the computer has more than one |

```bash
sudo vela-setup --asset Jupiter
```

This is quickest before you close the update path, over ssh from adm-01.

Then finish in the device's guide.
Open its guide from the table at the top and go to the step named
**Close the update path, restart and check** (on a Capitolium build or other
Pi-first guides, **Restart and check**), and continue from there. Skip the
guide's install, firmware, update network and script steps: the drive did
them.

> **Second drives.** Debian always goes on the first internal drive. When
> the computer has a second internal drive, the installer asks what to do
> with it. On a blank drive the answer for the role is already highlighted:
> press **Enter** to take it. Answers that say "erases the drive" format it. "Keep"
> appears when a Vela install already set the drive up (a rebuilt vela-01
> keeps its data that way). The drive is mounted by its label at every
> start.
>
> When the drive already holds something that does not match the role (an
> old Windows drive, or another role's Vela drive), **Leave it alone** is
> highlighted instead, so Enter never erases data. To use the drive anyway,
> choose its "erases the drive" answer yourself.
>
> **Rebuilding vela-01 with Keep:** the drive keeps Vela's store (events,
> cases, kept captures), but Vela's settings (/etc/vela) and the nightly
> backups (/var/backups/vela) live on the first drive, which the install
> erases. Before you rebuild, make a backup on a USB drive, as in
> [Make a backup](backup-restore-vela-01.md#make-a-backup) (the **sudo
> vela-backup --to /mnt** lines).
>
> After the first-start setup finishes, put the settings back with
> [vela-restore](backup-restore-vela-01.md#restore-onto-the-standby-neptune-takes-over).
>
> The "Write the changes to disks?" screen lists only the first drive: an
> erase answer formats the second drive near the end of the install.
>
> | Role | Suggested answer | Label, folder |
> |---|---|---|
> | vela-01, Arx build | Vela data (or Keep, if it has Vela data already) | vela-data, /srv/vela |
> | vela-01, Capitolium build | Docker data | vela-docker, /var/lib/docker |
> | ep-10 practice target | Practice targets | vela-targets, /var/lib/docker |
> | Every other role | Leave it alone (Extra storage is offered) | vela-extra, /srv/data |

## Good practice

- **Rebuild the image** (step 2) when Debian publishes a new point release:
  the same line downloads the new Debian image and builds a new drive image.
  Then write it to the drive again (step 3).
- **Keep one drive per site**, labeled, in the admin kit. It holds only a
  password hash, but it can erase any computer it boots: store it like a key.
- **Change the password** on a device later with:

```bash
passwd
```

## Official links

- Debian 13 DVD images (amd64): https://cdimage.debian.org/debian-cd/current/amd64/iso-dvd/
- Checking a Debian image: https://www.debian.org/CD/verify
- Debian 13 installation guide, automating the install (preseeding): https://www.debian.org/releases/trixie/amd64/apb.en.html
- Debian 13 example preseed file: https://www.debian.org/releases/trixie/example-preseed.txt
- Changing a Debian install image (Debian wiki): https://wiki.debian.org/RepackBootableISO
- xorriso (GNU): https://www.gnu.org/software/xorriso/
- WSL install (Microsoft): https://learn.microsoft.com/windows/wsl/install
- Rufus: https://rufus.ie/
