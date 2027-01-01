# Auto-install USB: build the drive

> **Tested on real gear (2026-12-31).** A drive made this way has installed
> vela-01, ep-10 and srv-01 on real mini PCs. The other boot menu entries
> have run on test machines only. If what you see differs from a "You should
> see" line, report it.

This guide makes **one USB drive** that installs Debian 13 and Vela's setup
on any lab PC by itself. You build it once. Raspberry Pis don't use it.

> **Device names.** Every Vela device is named for its role, such as ep-10, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-ep-10 is 10.44.0.170. Type that name on the installer's
> hostname screen; the setup works out the address.

**What you need:** a Windows PC with internet, a USB drive of **16 GB or
more** (everything on it is erased), about 4 GB of downloads, and **10 GB
free** on the PC. The computer you install later needs a **screen and a wired
USB keyboard** until it is done, even if it runs without them afterward.
A wireless one can stay dead until the login screen, so the
boot menu and BIOS keys do nothing.

<details>
<summary>What the scripts do</summary>

| Script | What it does |
|---|---|
| [scripts/make-auto-usb.sh](../../scripts/make-auto-usb.sh) | Downloads the official Debian 13 DVD 1 image, checks it against Debian's published checksum, and writes a copy with the Vela boot menu and installer answers added |
| [scripts/auto-usb/](../../scripts/auto-usb/) | The installer answers, the disk picker, the screen wording and **vela-firstboot**, which runs the setup at the first start |
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | The setup script every device guide uses |

The image is edited with xorriso, a Linux tool, so Windows runs it in WSL
(Debian as an app inside Windows; it does not change Windows or your files).
Microsoft's guide: https://learn.microsoft.com/windows/wsl/install

</details>

---

## Step 1. Set up Debian

Open **Windows PowerShell** (Start menu, type PowerShell) and check:

**PowerShell**

```powershell
wsl -l -v
```

**You should see:** a list with **Debian** in it. Then close PowerShell and go
to step 2.

**Not in the list, or an error:**

1. Open PowerShell **as administrator** (right-click Windows PowerShell,
   **Run as administrator**, **Yes**) and run:

**PowerShell (administrator)**

```powershell
wsl --install -d Debian
```

2. **It asks for a restart?** On a PC that never had WSL, this first run only
   turns WSL on. Debian is **not** installed yet. Restart Windows, open
   PowerShell as administrator, and run the same line **again**:

**PowerShell (administrator)**

```powershell
wsl --install -d Debian
```

3. Debian asks for a username (for example **labadmin**) and a password twice.
   Nothing shows while you type the password. Remember it: step 2 asks for it
   once.
4. When you see a prompt ending in **$**, type this and press **Enter** to
   close the window. You don't type anything else into Debian.

**Debian**

```
exit
```

5. Check that Debian is there now:

**PowerShell**

```powershell
wsl -l -v
```

**You should see:** **Debian** in the list. Not there? Run the install line
once more before you go on.

## Step 2. Build the image

1. Open **Windows PowerShell** (not as administrator).
2. Download the latest Vela files and open their folder:

**PowerShell**

```powershell
cd $HOME\Downloads; Invoke-WebRequest "https://parallax-labs.org/get/vela.zip?nocache=$(Get-Random)" -UseBasicParsing -OutFile vela.zip; Expand-Archive vela.zip . -Force; cd vela
```

3. Build the image. Fill in your Windows user folder name. Already have
   the Debian 13 DVD 1 image? Put it in Downloads first and the script uses
   it instead of downloading.

**PowerShell**

| Option | Fill in | What it does |
|---|---|---|
| **--out** | /mnt/c/Users/&lt;you&gt;/Downloads (required) | Where the image goes (your Downloads folder) |
| **--account** | labadmin | The administrator username on every device. The guides say labadmin: if you pick another, use yours there |
| **--timezone** | America/Los_Angeles | The devices' time zone |
| **--prefix** | smith | Optional name prefix (smith-ep-01). Leave it out and the script asks; press Enter for none |
| **--ask-password** | on or off | Don't store a password on the USB; each install asks for it |
| **--browser** | brave | The ops workstation's browser: brave, firefox or none |
| **--no-metasploit** | on or off | The red-team entry leaves out Metasploit (about 1 GB) |

```powershell
wsl -d Debian -- bash scripts/make-auto-usb.sh --out /mnt/c/Users/<you>/Downloads
```

4. Answer its questions:
   - **[sudo] password**: the Debian password from step 1 (first time only).
   - **Lab prefix**: press **Enter** for none, or type one such as **smith**.
   - **Password** and **Again**: the **labadmin** password for every device
     this USB installs. Nothing shows while you type.

**You should see:** **OK ... matches Debian's published SHA256**, then
**Done** and the image name, for example
**vela-auto-debian-13.8.0-amd64-DVD-1.iso** (the number follows Debian's
latest), in Downloads. Allow 10 to 30
minutes. A dropped connection resumes by itself; if the run still stops,
run the same line again and it continues.

## Step 3. Write the image to the USB drive

1. Download **Rufus** (the portable version needs no install):
   https://rufus.ie/
2. Plug in the USB drive and start Rufus. Choose **Yes** if Windows asks
   whether it may make changes, and **No** if Rufus asks about updates.
3. Set the fields, top to bottom:

| Rufus field | Set it to |
|---|---|
| Device | Your USB drive. Check its size and name so you don't erase the wrong drive |
| Boot selection | **Disk or ISO image**, then **SELECT** and choose **vela-auto-...-DVD-1.iso** from Downloads (not the plain Debian image) |
| Persistent partition size | **0 (No persistence)**, if Rufus shows it |
| Partition scheme | **MBR** |
| Target system | **BIOS or UEFI** |
| Show advanced drive properties | Closed, all three boxes **unticked** |
| Volume label | What Rufus fills in |
| File system | **FAT32** |
| Cluster size | The one marked **(Default)** |
| Quick format | **Ticked** |
| Create extended label and icon files | **Ticked** |
| Check device for bad blocks | **Unticked** |

4. Click **START**. Rufus asks how to write the image: choose **Write in
   DD Image mode** and click **OK**.
5. Rufus warns that everything on the drive is erased. Click **OK**.

**You should see:** Rufus says **READY**. Click **CLOSE**. If Windows asks
to format the drive, click **Cancel** (every time): the drive is fine.
Label it **Vela auto-install: erases disks**.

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

## What the drive checks first

Before it erases anything, the drive tests the computer's memory and reads
its internal drives, their own health reports and Linux's log. A healthy
computer shows nothing extra, except a black screen for some seconds at the
start. A loose or failing drive, or bad memory, stops on a screen that names
the part and says how to fix it.

It keeps watching during the install. If the drive drops out halfway, a
screen says so, instead of a bar that stands still.

A USB drive made before 2026-12-25 does not have this check: repeat steps 2
and 3 to add it.

## The hostname it suggests

Each boot menu entry fills in its own name (**ep-10** for the practice
target, plus your lab prefix if you set one). You can type another name on
the hostname screen, for example **ep-11**.

A USB drive made before 2026-12-27 can show the name of a device you
installed earlier, because the home router remembers the USB network adapter.
Type the right name, or repeat steps 2 and 3 to fix it.

## Good practice

- **Rebuild** (steps 2 and 3) when Debian has a new point release or
  Vela's setup changes.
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
