# Offline Debian install USB

Build one USB drive that installs **Debian 13** on a PC with **no network
at all**, and that also carries the packages the installer does not add by
itself: every Wi-Fi and Bluetooth firmware package, wireless tools, and
Docker Engine. With it, a new Debian computer never needs Wi-Fi or a
hotspot to get going, and a USB Wi-Fi adapter plugged in later just works.

**What you need**

- A Windows PC with internet (adm-01, or any PC you use for downloads).
- One USB drive of **16 GB or more**. We use a new Samsung USB flash
  drive; any USB drive works. **Everything on it is erased.**
- The computer you are installing (for example arx): any 64-bit (amd64)
  PC that can boot from USB.
- About 5 GB of downloads. On a phone hotspot, check your data plan first.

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
2. Plug in the USB drive and start Rufus. Allow it to make changes when
   Windows asks.
3. **Device:** pick the USB drive. Check the size and name so you do not
   erase the wrong drive.
4. **Boot selection:** click **SELECT** and choose the DVD-1 .iso file.
5. Leave the other settings as Rufus fills them in, and click **START**.
6. Rufus says the image is an **ISOHybrid** image. Choose
   **Write in DD Image mode**, then click **OK**.
7. Rufus warns that all data on the drive will be destroyed. Click **OK**.
8. Wait for **READY**, then close Rufus.

Windows may now say it needs to **format** the drive, or that it cannot read
it. **Click Cancel every time.** Windows cannot read Debian's disc format;
the drive is fine.

**The drive can install Debian now.** Parts 3 to 5 add the EXTRAS
partition. You can stop here and come back to them later.

## Part 3. Install Debian (on the new computer)

1. Plug the USB drive into the computer and turn it on. Open the one-time
   boot menu (on HP business PCs, press **F9** right after power-on) and
   choose the USB drive.
2. Choose **Install** (text mode) or **Graphical install**.
3. Work through the installer. The choices that matter here:
   - **Configure the network:** if no network cable is connected, choose
     **Do not configure the network at this time**.
   - **Hostname:** the device's name (see your lab guide for naming).
   - **Root password:** leave it **empty**. The user you create next then
     gets administrator rights with sudo.
   - **Scan extra installation media:** No.
   - **Use a network mirror:** No.
   - **Software selection:** for a server, tick only **SSH server** and
     **standard system utilities**.
4. When the installer finishes, remove the USB drive and let the computer
   restart.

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

1. Mount the DVD part of the drive (read-only):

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
