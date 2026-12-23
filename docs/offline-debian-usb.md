# Offline Debian install USB

Build one USB drive that installs **Debian 13** from the drive itself,
and that also carries the packages the installer does not add by itself:
every Wi-Fi and Bluetooth firmware package, wireless tools, and Docker
Engine. Connect the new computer to your **update network** (a home or
office network you control, by cable or Wi-Fi) before you start, so the
installer sets up that connection; and a USB Wi-Fi adapter plugged in
later just works.

> **Two computers.** Parts marked **(Windows)** happen on your Windows PC,
> which downloads and builds the drive. Parts marked **(on the new
> computer)** happen on the computer you are installing.

> **Provisioning a PC lab device?** The [Auto-install USB](setup/auto-install-usb.md)
> (draft) builds a drive that installs Debian and runs the device's setup by
> itself. This guide stays the manual path.

**What you need**

- A Windows PC with internet (the PC you use for downloads and administration).
- One USB drive of **16 GB or more**. We use a new Samsung USB flash
  drive; any USB drive works. **Everything on it is erased.**
- The computer you are installing: any 64-bit (amd64) PC that can boot
  from USB.
- About 5 GB of downloads. On a metered connection, check your data plan first.
- The **update network**: an internet connection you control that is not
  the lab and not a school or district network, reached by a network cable
  or by Wi-Fi ([Getting software into a closed lab](closed-lab-updates.md),
  option A).

**How the drive is laid out when you are done**

| Part | What it holds | Where it comes from |
|---|---|---|
| Installer | The full Debian 13 DVD 1 image: the installer, the base system, desktop and server packages, and all non-free firmware | debian.org |
| EXTRAS | Docker Engine for Debian 13, and the newest copy of every firmware package | download.docker.com and deb.debian.org |

Keyboards, mice, USB drives and most USB hubs need no extra packages: the
Linux kernel drives them out of the box. Wi-Fi and Bluetooth adapters are
different. Most need a **firmware** file, and the Debian installer only
installs firmware for hardware that is plugged in **during** the install.
Part 5 installs all of it, so later devices work too.

> **Why we write the image with Rufus in DD mode.** Debian publishes its
> install images as "hybrid" images that are meant to be copied to a USB
> drive byte for byte. Rufus is free, open source, signed, needs no
> installer, and offers exactly that byte-for-byte copy as **DD Image
> mode**. Rufus's other choice, ISO Image mode, rebuilds the drive as a
> Windows-style drive, and the Debian installer can then fail to find its
> own packages. balenaEtcher and Raspberry Pi Imager also copy byte for
> byte, but Etcher is a much larger download that sends usage data by
> default, and Imager is built for Raspberry Pi images.

---

## Part 1. Download Debian 13 and check it (Windows)

1. Open Debian's official DVD image folder:
   https://cdimage.debian.org/debian-cd/current/amd64/iso-dvd/
2. Download the file whose name ends in **amd64-DVD-1.iso** (about 4 GB;
   the numbers in the name change with each Debian point release).
3. From the same folder, download **SHA256SUMS**.
4. Open PowerShell and check the image. Replace the file name with the one
   you downloaded:

```powershell
cd $HOME\Downloads
```

```powershell
Get-FileHash .\debian-13.7.0-amd64-DVD-1.iso -Algorithm SHA256
```

```powershell
Select-String DVD-1 .\SHA256SUMS
```

- The first line moves into your Downloads folder.
- The second line prints the image's SHA256 checksum.
- The third line prints the checksum Debian published for it.

The two long codes must match exactly (letter case does not matter). If they
do not, delete the image and download it again. Debian's page on checking
images, including the optional signature check:
https://www.debian.org/CD/verify

## Part 2. Write the image to the USB drive (Windows)

1. Download **Rufus** from its official site (the portable version needs
   no install): https://rufus.ie/
2. Plug in the USB drive and start Rufus. If Windows asks whether Rufus may
   make changes, choose **Yes**. If Rufus asks whether to check online for
   updates, choose **No**.
3. Set every field in the Rufus window to these values, top to bottom:

| Rufus field | Set it to |
|---|---|
| Device | The Samsung USB drive. Check its size and name so you do not erase the wrong drive. |
| Boot selection | **Disk or ISO image**, then click **SELECT** and choose the DVD-1 .iso file |
| Persistent partition size | **0 (No persistence)**. Rufus shows this slider only for some images; if it is not there, go on. |
| Partition scheme | **MBR** |
| Target system | **BIOS or UEFI** |
| Show advanced drive properties | Closed. Its three boxes (List USB Hard Drives, Add fixes for old BIOSes, Use Rufus MBR with BIOS ID) are all **unticked** |
| Volume label | The Debian name Rufus fills in from the image (starts with **Debian 13**) |
| File system | **FAT32** |
| Cluster size | The size marked **(Default)** |
| Quick format | **Ticked** |
| Create extended label and icon files | **Ticked** |
| Check device for bad blocks | **Unticked** |

> **Why MBR, and why it does not matter here.** Partition scheme, Target
> system, File system and the format options only apply when Rufus builds
> the drive itself (ISO Image mode). In the next step you choose **DD Image
> mode**, which copies Debian's own layout onto the drive byte for byte.
> That layout is MBR with a built-in UEFI boot partition, so the drive
> boots on UEFI computers (including HP business PCs) and on older BIOS
> computers. If you chose GPT on an earlier drive, set it to MBR here so
> your screen matches this guide; the result is the same either way.

4. Click **START**.
5. Rufus says the image is an **ISOHybrid** image and asks how to write it.
   Choose **Write in DD Image mode**, then click **OK**.
6. Rufus warns that all data on the drive will be destroyed. Click **OK**.
7. Wait until the bar says **READY**, then click **CLOSE**.

Windows may now say it needs to **format** the drive, or that it cannot read
it. **Click Cancel every time.** Windows cannot read Debian's disc format;
the drive is fine.

> **Back to your guide.** Came here from the
> [Auto-install USB](setup/auto-install-usb.md#step-3-write-the-image-to-the-usb-drive-windows)
> guide? Return to it now.

**The drive can install Debian now.** Parts 4 to 7 add the firmware, the
EXTRAS partition and Docker. You can stop after Part 3 and come back to them
later.

## Part 3. Install Debian (on the new computer)

1. Connect the computer to the **update network** first: a network cable, or
   a USB Wi-Fi adapter. If your device guide says the built-in port becomes
   the lab port, leave that port empty and use a USB adapter (USB Wi-Fi or
   USB Ethernet).
2. Plug the USB drive into the computer and turn it on. Open the one-time
   boot menu (on HP business PCs, press **F9** right after power-on) and
   choose the entry for the USB drive that starts with **UEFI**.
3. Answer each installer screen with the value below, in this order. The
   installer may skip a screen that does not apply to your computer; just
   go on to the next row.

| Installer screen | Choose or type |
|---|---|
| Installer menu | **Graphical install** |
| Language | **English** |
| Location | **United States** |
| Keyboard | **American English** |
| Primary network interface | The port on the update network: **en...** for the built-in port, **enx...** for a USB Ethernet adapter, **wl...** for Wi-Fi (in the installer a USB adapter may instead show a name with **u** and a number near the end, such as **enp0s20f0u2**) |
| Wireless network and passphrase | Wi-Fi only: the update network's name and password |
| Network autoconfiguration failed | Appears only when the port has no connection. Check the cable or the Wi-Fi password and choose **Retry**. With no update network at all, choose **Continue**, then **Do not configure the network at this time**: Debian still installs, but you then need the fixes in the box below this table |
| Hostname | The device's name (see your lab guide for naming) |
| Domain name | Your organization's lab domain. Parallax Labs uses **lab.parallax-labs.org**; without one, use **home.arpa** |
| Root password | **Leave BOTH boxes EMPTY** (the password box and the re-enter box), then choose Continue. Do not type a password here. With no root password, the user you create next gets administrator rights through sudo, which every command in this guide uses. |
| Full name | The administrator's name |
| Username | The administrator's username |
| User password | A strong password, typed in both boxes |
| Time zone | Your time zone (for example **Pacific**) |
| Partitioning method | **Guided - use entire disk** |
| Disk to partition | The computer's **internal** disk (on an HP Mini, the NVMe drive). Not the USB drive. |
| Partitioning scheme | **All files in one partition** |
| Partition overview | **Finish partitioning and write changes to disk** |
| Write changes to disks? | **Yes** |
| Scan extra installation media? | **No** |
| Use a network mirror? | **No** |
| Package usage survey | **No** |
| Software selection | Untick **Debian desktop environment** and **GNOME**. Tick **SSH server** and **standard system utilities**. Every other box unticked. |
| Force GRUB to EFI removable path? | **No** (the full question: force GRUB installation to the EFI removable media path) |
| Installation complete | Remove the USB drive, then click **Continue** |

The computer restarts into Debian. Log in with the username and password
you created.

> **Installed with no update network?** Then Debian has no DHCP client
> (the program that gets an address from a router), so the update
> connection cannot start until you add one from this USB. Your device
> guide's update step shows how; a server guide such as
> [Provision ep-10](setup/provision-ep-10.md) has it as one line.

> **If sudo says you are not in the sudoers file** (or **sudo: command not
> found**: then the install left sudo out entirely; the Provision ep-10
> guide's step 1 has a one-line fix from this USB). A root password was set
> during the install, so your user did not get administrator rights. Fix it
> once with the commands below, then continue with the guide.
>
> 1. Become root. Type the **root** password you set during the install:
>
> ```bash
> su -
> ```
>
> 2. Give your user administrator rights. Replace parallax with your username:
>
> ```bash
> usermod -aG sudo parallax
> ```
>
> 3. Leave root:
>
> ```bash
> exit
> ```
>
> 4. Log out completely and log back in (or restart the computer). The new
>    rights apply only after you log in again. Then check them:
>
> ```bash
> sudo whoami
> ```
>
> It prints **root**.

> **Back to your guide.** Came here from a device guide? Return to it:
> [Provision vela-01, step 3](setup/provision-vela-01.md#step-3-check-the-update-network-and-move-to-adm-01),
> [Provision sen-RT1, step 2](setup/provision-sen-rt1.md#step-2-add-the-wi-fi-firmware)
> or [Provision ep-10, step 2](setup/provision-ep-10.md#step-2-optional-add-a-second-drive-for-the-targets).

## Part 3A. Optional: a second drive for Vela data

Skip this part if the computer has only one internal drive. If it has a
second internal SSD, use it for Vela's data (events, captures and logs), so
the data never fills the system drive. This suits any computer that will
run Vela, as an Arx build (a dedicated server) or as a Capitolium build
(the whole Vela stack on one box).

1. List the drives:

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINTS,MODEL
```

   Find the second internal drive. Debian is on the drive that has a
   partition mounted at **/** (often nvme0n1). The second drive is the
   **other** internal disk of the size you expect, with **nothing** under
   MOUNTPOINTS (often nvme1n1). The USB drive (sda) is not it.

> **Check the device name twice before the next steps.** They erase the
> whole drive you name. The commands below use nvme1n1; if your second drive
> has another name, use that name everywhere instead, including the
> partition name (nvme1n1p1 becomes, for example, sdb1 for a SATA drive
> named sdb).

2. Erase any old partitions on it:

```bash
sudo wipefs --all /dev/nvme1n1
```

3. Make one partition that fills the drive:

```bash
printf 'label: gpt\n,,L\n' | sudo sfdisk /dev/nvme1n1
```

4. Format the partition and name it vela-data:

```bash
sudo mkfs.ext4 -L vela-data /dev/nvme1n1p1
```

5. Make the folder it mounts on:

```bash
sudo mkdir -p /srv/vela
```

6. Mount it at every start, by its name. The nofail option lets the
   computer still start if the drive is ever missing:

```bash
echo 'LABEL=vela-data /srv/vela ext4 defaults,nofail 0 2' | sudo tee -a /etc/fstab
```

7. Load the change and mount it now:

```bash
sudo systemctl daemon-reload
```

```bash
sudo mount /srv/vela
```

8. Check it:

```bash
findmnt /srv/vela
```

   It shows **/srv/vela** on /dev/nvme1n1p1 (your partition name) with type
   **ext4**. If it shows nothing, check the line you added with the next
   command, fix any typing mistake, and repeat steps 7 and 8:

```bash
cat /etc/fstab
```

The Vela setup script finds a drive mounted at /srv/vela by itself on an
Arx build (a dedicated server) and keeps Vela's data there.

> **Back to your guide.** Came here from
> [Provision vela-01, step 4](setup/provision-vela-01.md#step-4-add-the-data-drive-only-with-a-second-drive)?
> Return to it now.

## Part 4. Add the EXTRAS partition (on the new computer, once per drive)

The image you wrote in Part 2 fills only the first 4 GB of the drive. This
part turns the rest of the drive into a second partition named **EXTRAS**
that Windows and Linux can both read and write. You do this **once**; the
installer on the drive keeps working afterward.

1. Log in, and plug the USB drive back in.
2. List the drives:

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MODEL
```

   Find the USB drive by its size and model. It is usually **sda**; the
   computer's own disk is usually **nvme0n1**. In every command below,
   replace sda with your drive's name if it differs. **Getting this wrong
   erases the wrong disk.**

3. Check the drive's partition table:

```bash
sudo sfdisk --list /dev/sda
```

   It must say **Disklabel type: dos** and list two partitions (sda1 and
   sda2). If it shows anything else, stop and ask before going on.

4. Add the new partition in the free space after the image:

```bash
echo ',,c' | sudo sfdisk --append /dev/sda
```

   This adds partition 3 (sda3) using all the free space, marked as a FAT32
   data partition. It leaves partitions 1 and 2, the installer, untouched.

5. Format it and name it EXTRAS:

```bash
sudo mkfs.vfat -F 32 -n EXTRAS /dev/sda3
```

6. Check that it is there:

```bash
lsblk -o NAME,SIZE,FSTYPE,LABEL /dev/sda
```

   sda3 shows **vfat** with label **EXTRAS**.

## Part 5. Install every Wi-Fi and Bluetooth firmware package (from the DVD)

This uses the Debian DVD on the USB drive as the package source, so it needs
no network. Do it on every computer you install, right after the install.

1. Plug the install USB back in (you took it out at the end of the install),
   then mount its DVD part, read-only. The commands assume the drive is
   **sda**; if lsblk shows it under another name, use that:

```bash
sudo mkdir -p /mnt/usb
```

```bash
sudo mount -o ro /dev/sda1 /mnt/usb
```

2. Tell apt to use it. This writes one small settings file:

```bash
printf 'Types: deb\nURIs: file:/mnt/usb\nSuites: trixie\nComponents: main non-free-firmware\nTrusted: yes\n' | sudo tee /etc/apt/sources.list.d/usb-dvd.sources
```

   Trusted: yes tells apt to accept the DVD without a signature check. That
   is safe here because you checked the whole image's SHA256 in Part 1.

3. Turn off the installer's own "cdrom" entry, which otherwise makes apt ask
   you to insert a disc:

```bash
sudo sed -i 's/^deb cdrom:/# deb cdrom:/' /etc/apt/sources.list
```

   If it says **No such file or directory**, skip this step.

4. Read the package list from the DVD:

```bash
sudo apt update
```

   Warnings about internet addresses that cannot be reached are normal with
   no network.

5. Install the firmware and wireless tools:

```bash
sudo apt install firmware-linux firmware-misc-nonfree firmware-mediatek firmware-realtek firmware-atheros firmware-iwlwifi firmware-brcm80211 firmware-libertas firmware-ti-connectivity firmware-intel-misc firmware-intel-sound wpasupplicant iw wireless-regdb rfkill usbutils
```

   What these cover:
   - **firmware-mediatek**: MediaTek and Ralink USB Wi-Fi (RT2870, RT3070,
     RT5370, MT7601U, MT76xx). Many low-cost USB Wi-Fi adapters.
   - **firmware-realtek**: Realtek USB Wi-Fi, Bluetooth and Ethernet adapters.
   - **firmware-atheros, firmware-iwlwifi, firmware-brcm80211,
     firmware-libertas, firmware-ti-connectivity**: Qualcomm Atheros, Intel,
     Broadcom, Marvell and Texas Instruments Wi-Fi and Bluetooth.
   - **firmware-linux, firmware-misc-nonfree, firmware-intel-misc,
     firmware-intel-sound**: graphics, sound and everything else Debian ships.
   - **wpasupplicant, iw, wireless-regdb, rfkill**: the tools that join and
     manage Wi-Fi networks. **usbutils** gives lsusb, which lists USB devices.

   If apt says **Unable to locate package** for a name, remove that name from
   the line and run it again; Part 7 installs every firmware package from
   EXTRAS.

6. Unmount the drive:

```bash
sudo umount /mnt/usb
```

## Part 6. Fill EXTRAS with Docker and fresh firmware (Windows, with internet)

1. Plug the USB drive into the Windows PC. Windows may ask to format one of
   its parts: **click Cancel**. The **EXTRAS** drive appears in File
   Explorer with its own drive letter. Note the letter (for example E:).
2. Get the latest Vela files (see
   [Git on Windows](https://parallax-labs.org/guides/#git-on-windows)), then
   run the download script. Replace E: with the EXTRAS letter:

```powershell
cd C:\Users\<you>\dev\vela
```

```powershell
git pull
```

```powershell
powershell -ExecutionPolicy Bypass -File scripts\make-usb-extras.ps1 -Out E:\
```

- The first line moves into your copy of the Vela repository.
- git pull downloads the latest Vela, including the script.
- The script downloads, from the official sites only:
  - **docker folder**: Docker Engine for Debian 13 (containerd.io, docker-ce,
    docker-ce-cli, docker-buildx-plugin, docker-compose-plugin) from
    download.docker.com, the newest version of each.
  - **firmware folder**: every firmware package in Debian 13's non-free-firmware
    section, plus bluez-firmware, from deb.debian.org.
  - **SHA256SUMS**: a checksum for every file.

  It checks each file against the SHA256 listed in the vendor's own package
  index before it keeps it, and stops with an error if any file does not
  match. Expect 0.5 to 1 GB. Running it again later refreshes EXTRAS and
  skips files that are already current.

3. When it says **Done**, eject the drive in File Explorer before you
   unplug it.

## Part 7. Install from EXTRAS (on the new computer, no network)

1. Plug the USB drive in and mount both parts:

```bash
sudo mkdir -p /mnt/usb /mnt/extras
```

```bash
sudo mount -o ro /dev/sda1 /mnt/usb
```

```bash
sudo mount /dev/sda3 /mnt/extras
```

2. Check every file on EXTRAS against its checksum:

```bash
cd /mnt/extras && sha256sum -c --quiet SHA256SUMS && echo ALL OK
```

   It must end with **ALL OK**. If any file says FAILED, run Part 6 again.

3. Install every firmware package:

```bash
sudo apt install /mnt/extras/firmware/*.deb
```

   A few older adapters' firmware (Intel PRO/Wireless 2100, 2200 and 2915,
   and Hauppauge ivtv TV cards) shows a license screen. Read it and choose
   **Yes** to accept.

4. Install Docker Engine:

```bash
sudo apt install /mnt/extras/docker/*.deb
```

   apt pulls anything Docker depends on from the DVD.

5. Check Docker:

```bash
sudo docker version
```

   It prints a **Client** and a **Server** section. (The usual hello-world
   test downloads an image from the internet, so it is not part of an
   offline check.)

6. Unmount the drive:

```bash
cd ~ && sudo umount /mnt/extras /mnt/usb
```

## Part 8. Check a USB Wi-Fi adapter

Plug the adapter in, wait a few seconds, then:

```bash
lsusb
```

```bash
ip -br link
```

```bash
sudo dmesg | grep -i firmware
```

- lsusb lists the adapter by maker and chip.
- ip -br link lists network interfaces. A USB Wi-Fi adapter shows up as a
  name starting with **wl** (often wlx followed by its hardware address).
- The dmesg line shows the firmware the adapter loaded. Lines that say
  **failed to load** name the missing file; tell us, and we will add its
  package to this guide.

Joining a Wi-Fi network is configured per device; see
[Getting software into a closed lab](closed-lab-updates.md).

> **Back to your guide.** Came here from a device guide? Return to it:
> [Provision vela-01, step 3](setup/provision-vela-01.md#step-3-check-the-update-network-and-move-to-adm-01)
> or [Provision sen-RT1, step 3](setup/provision-sen-rt1.md#step-3-join-the-update-network).

## Good practice

- **Keep the drive for installs only.** Label it, and do not use it to carry
  other files.
- **Refresh EXTRAS** with Part 6 before each new install day, so firmware
  and Docker are current.
- **New Debian point release?** Writing a new image with Rufus (Part 2)
  erases EXTRAS. Repeat Parts 4 and 6 afterward.
- **When the drive is unplugged**, apt update on the installed computer
  warns that the file:/mnt/usb source is missing. That is harmless. To
  remove the source for good:

```bash
sudo rm /etc/apt/sources.list.d/usb-dvd.sources
```

## Official links

- Debian 13 DVD images (amd64): https://cdimage.debian.org/debian-cd/current/amd64/iso-dvd/
- Checking a Debian image: https://www.debian.org/CD/verify
- Debian 13 installation guide (amd64): https://www.debian.org/releases/trixie/amd64/
- Debian firmware: https://wiki.debian.org/Firmware
- Rufus: https://rufus.ie/
- Docker Engine on Debian, install from a package: https://docs.docker.com/engine/install/debian/#install-from-a-package
- Docker's Debian 13 packages: https://download.docker.com/linux/debian/dists/trixie/pool/stable/amd64/
- Debian 13 firmware packages: https://deb.debian.org/debian/dists/trixie/non-free-firmware/
