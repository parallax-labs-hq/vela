# Auto-install USB: build the drive (DRAFT)

> **DRAFT for review (2026-12-16).** This guide and its scripts are new and
> have not run on real hardware yet. If what you see differs from a "You
> should see" line, report it, and the guide gets fixed.

This guide builds **one USB drive**, on your Windows PC, that installs
**Debian 13** and a lab device's Vela setup by itself. Everything here
happens on your Windows PC: you never install Debian by hand. One drive
covers every PC role (vela-01, endpoints, sensors, workstations), and you
build it once.

When the drive is ready, each PC's build guide shows how to install that
device with it, in its part **Install with the auto-install USB**.

Raspberry Pis do not use this drive. They start from an SD card flashed
with Raspberry Pi Imager, as their device guides show.

> **What "Debian" means in step 1.** Step 1 sets up Debian as a small app
> inside Windows (WSL), because the tool that adds Vela's answers to the
> Debian image runs on Linux. Windows and your files stay as they are, and
> you may already have it: step 1 starts with a check.

**What you need**

- **Your Windows PC** (the one you use for downloads and administration),
  with internet. Every step happens on it.
- One USB drive of **16 GB or more**. We use a Samsung USB flash drive;
  any USB drive works. **Everything on it is erased.**
- About 4 GB of downloads (the Debian image). On a metered connection,
  check your data plan first.

**Scripts** (from the official Vela repository)

| Script | What it does |
|---|---|
| [scripts/make-auto-usb.sh](../../scripts/make-auto-usb.sh) | Downloads the official Debian 13 DVD 1 image, checks it against Debian's published checksum, and writes a copy with the Vela boot menu and installer answers added. Runs in Debian on Windows (WSL) |
| [scripts/auto-usb/](../../scripts/auto-usb/) | The installer answers (preseed files), the disk picker, the after-install step, Vela's wording for the screens that still show (screens.sh) and **vela-firstboot**, which runs the setup script at the first start |
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | The setup script every device guide uses. vela-firstboot downloads its newest copy, or uses the copy on the USB |

---

## Step 1. Debian inside Windows: check, install only if missing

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

- **Debian is in the list:** you are done here. Close PowerShell and go
  to step 2.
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

**You should see:** a prompt ending in **$** (for example
**parallax@PC:~$**). That is the Debian window, and you are finished with
it: you never type commands into it. Leave it now:

5. In the Debian window, type this and press **Enter**. The window closes.

```
exit
```

6. Close the administrator PowerShell window too.

## Step 2. Build the image (on the Windows PC)

Run this once, and again whenever Debian releases a new point release or
Vela's setup changes (the image carries a copy of the setup script, but
each computer it installs downloads the newest one when it can).

Every command in this step goes in **Windows PowerShell**, never in a
Debian window. Debian needs no git and no copy of Vela of its own: the
build line below borrows Debian for one command and reads the Vela files
straight from your Windows folder.

1. Open a new **Windows PowerShell** (Start menu, type PowerShell, open
   **Windows PowerShell**; not as administrator). Its prompt starts with
   **PS C:\Users\**. If the prompt ends in **$** instead, you are in
   Debian: type **exit**, press **Enter**, and open PowerShell.
2. **In PowerShell**, get the latest Vela files:

```powershell
cd C:\Users\<you>\dev\vela
```

```powershell
git pull
```

- The first line moves into your copy of the Vela repository on Windows.
- git pull downloads the latest Vela, including the scripts.

   **"git is not recognized"** or **"Cannot find path ...\dev\vela"**:
   Windows has no Git or no copy of Vela yet. Do
   [Git on Windows: First time on a new machine](https://parallax-labs.org/guides/#git-on-windows/first-time-on-a-new-machine-clone-the-repos)
   (install Git for Windows, clone vela into C:\Users\&lt;you&gt;\dev), then
   run these two lines again.

3. **In PowerShell**, in the same vela folder, build the image. Fill in
   your Windows user folder name:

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

4. Answer its questions in the same PowerShell window:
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

Plug the USB drive into your Windows PC.

Write it with Rufus exactly as
[Offline Debian install USB, Part 2](../offline-debian-usb.md#part-2-write-the-image-to-the-usb-drive-windows)
shows, with one change: at **Boot selection**, click **SELECT** and choose
the **vela-auto-...-DVD-1.iso** file, not the plain Debian image. Choose
**Write in DD Image mode** when Rufus asks.

**You should see:** Rufus says **READY**. Click Cancel if Windows offers to
format the drive. The drive is ready; label it
**Vela auto-install: erases disks**.

> **The EXTRAS partition is not needed** for this drive: the installer adds
> the Wi-Fi firmware from the DVD part by itself. You can still add EXTRAS
> (Parts 4 and 6 of the Offline Debian install USB guide) for Docker and
> newer firmware.

**Next:** take the drive to the computer you are setting up and follow
its build guide's **Install with the auto-install USB** part:

| Boot menu entry | Build guide |
|---|---|
| vela-01 Vela server, Arx build | [Provision vela-01](provision-vela-01.md#install-with-the-auto-install-usb) |
| ep-10 Practice target (Juice Shop, DVWA) | [Provision ep-10](provision-ep-10.md#install-with-the-auto-install-usb) |
| sen-Hn Honeypot | [Provision sen-H1](provision-sen-h1.md#step-1-install-the-system) |
| sen-RTn Red-team workstation | [Provision sen-RT1](provision-sen-rt1.md#install-with-the-auto-install-usb) |
| ops-NN Ops workstation | [Provision ops-01](provision-ops-01.md#install-with-the-auto-install-usb) |
| srv-NN Lab services server | [Provision srv-01](provision-srv-01.md#step-1-install-debian-13-and-run-the-setup) |

The menu also has **vela-01 Capitolium build**, **ep-NN Endpoint** and
**sen-NN Network sensor** for PCs; their guides build them on a Raspberry
Pi, and the Pi steps after the install still apply.

## Good practice

- **Rebuild the image** (step 2) when Debian publishes a new point release:
  the same line downloads the new Debian image and builds a new drive image.
  Then write it to the drive again (step 3).
- **Keep one drive per site**, labeled, in the admin kit. It holds only a
  password hash, but it can erase any computer it boots: store it like a key.

## Official links

- Debian 13 DVD images (amd64): https://cdimage.debian.org/debian-cd/current/amd64/iso-dvd/
- Checking a Debian image: https://www.debian.org/CD/verify
- Debian 13 installation guide, automating the install (preseeding): https://www.debian.org/releases/trixie/amd64/apb.en.html
- Changing a Debian install image (Debian wiki): https://wiki.debian.org/RepackBootableISO
- xorriso (GNU): https://www.gnu.org/software/xorriso/
- WSL install (Microsoft): https://learn.microsoft.com/windows/wsl/install
- Rufus: https://rufus.ie/
