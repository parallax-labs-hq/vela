# Provision srv-01: the lab services server (DRAFT)

> **DRAFT for review.** Installed with the auto-install USB on a real HP mini
> PC on 2026-12-31, cabled to the range, and its check passed with no warnings.
> Not confirmed on real hardware yet: the **nslookup** line from another
> device ([Join the range](#join-the-range)). If what you see
> differs from a "You should see" line, report it, and the guide gets fixed.

srv-01 is the range's **lab services server**. Its one job today is **lab
DNS**: it answers "where is this name?" for the lab network, so a device can
reach **vela-01** or **leftcoastboardshop.example** by name instead of by
address. Labs about name lookups (and attacks that fake the answers) need a
real DNS server to compare against. A big range gives srv-01 its own box,
because every box has one job; a small range may skip it.

> **Device names.** Every Vela device is named for its role, such as srv-01, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-srv-01 is 10.44.0.111. Type that name as the hostname and
> after **--name**; the script works out the address.

This guide builds srv-01 once, from a Debian 13 server install to a checked
DNS server with its fixed lab address, and every range then uses it as it
is. Allow about 30 minutes, most of it waiting for the install and the
setup script.

**Scripts** (from [parallax-labs.org/get](https://parallax-labs.org/get/))

| Script | What it does |
|---|---|
| [scripts/vela-setup.sh](../../scripts/vela-setup.sh) | Names the device, sets its fixed lab address, keeps it from routing between networks, updates it, and sets up the lab DNS server (dnsmasq) on the lab port only. Safe to run again |
| [scripts/vela-check.sh](../../scripts/vela-check.sh) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide, including that the lab DNS answers, and ends with READY or NOT READY |

**What srv-01 ends up with**

| Setting | Value |
|---|---|
| Name | srv-01 |
| System | Debian 13 with no desktop (a server install), fully updated |
| Lab address | **10.44.0.11**, subnet mask 255.255.255.0, no gateway, no DNS |
| Lab DNS | **dnsmasq** from Debian, on the lab port only, port 53. It never forwards a question to the internet (the lab is closed) and never hands out addresses (rsw-01 does that) |
| Names it answers | Every role name in the [address plan](../range-builds.md), short and under the lab domain (**vela-01** and **vela-01.home.arpa** (your lab domain) are 10.44.0.10), and **leftcoastboardshop.example**, **store.lab.example**, **store.worstbuy.example** and **shop.glitchandgrind.example** for the practice store on ep-10 (10.44.0.70) |
| Your own names | **/etc/vela/lab-names**: one line per name, which the setup script never changes |
| Other names | Refused or "no such name". srv-01 knows lab names only |

**Parts.** A MikroTik **S-RJ01** module for rsw-01's SFP+ cage (about
$20), and one Ethernet cable.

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

**A. With the auto-install USB (fastest).**

The quickest way: the **auto-install USB** installs Debian and runs this
guide's install and setup steps by itself. No drive yet? Make it first on
your Windows PC with the [Auto-install USB](auto-install-usb.md) guide. It
**erases srv-01's internal disk**, with any older system on it. Doing it by
hand instead? Use way B.

Connect a **screen and a wired USB keyboard** first: the install asks a few
questions. After step 3 srv-01 runs without them.
A wireless one can stay dead until the login screen, so the
boot menu and BIOS keys do nothing.

**Set the BIOS once.** Turn the computer on and press the firmware key
repeatedly (**F10** on HP business PCs) until the settings open. Under
**Advanced** (names differ by model): check that **starting from USB** is
allowed, turn the built-in **Wi-Fi card off** if there is one, and set
**After Power Loss** to **Power On**, so srv-01 starts without anyone pressing
its button. Save and exit.

1. Plug in the **USB adapter** for the update network (USB Ethernet cabled
   to your router, or USB Wi-Fi). Leave the **built-in port empty**: it
   becomes the lab port.
2. Plug in the auto-install USB and turn srv-01 on. Open the one-time boot
   menu (**F9** on HP business PCs) and choose the USB entry that starts
   with **UEFI**.
3. Choose **Vela auto-install (erases the disk) ...** (the first line; the
   last line on a USB made before 2026-12-24), then
   **srv-NN Lab services server (lab DNS)**.
4. Answer the screens it shows:

| Installer screen | Choose or type |
|---|---|
| Wireless network and passphrase | USB Wi-Fi only: the update network's name and password |
| Hostname | Filled in from the menu line you picked: **srv-01**. A USB drive made before 2026-12-27 can show another device's name here: type the right one. Then **Continue** |
| What should this computer do with its second drive? | Only with a second drive: press **Enter** on **Leave it alone** (srv-01 doesn't need it, and what is on it stays). To erase an old drive and use it, choose **Extra storage at /srv/data (erases the drive)** |
| This computer has a hardware problem | Only if the check before the install finds one: a loose or failing drive, or bad memory. Nothing is erased yet. Choose **Turn the computer off to fix it**, do what the screen says, and start again from the USB drive |
| Write the changes to disks? | Check that it names srv-01's internal disk, then **Yes** (highlighted). Wrong disk? **No**, and turn it off |
| Installation complete: take the USB drive out now | Before it, the bar can stand still for several minutes: wait. Then pull the USB drive out and choose **Continue** |
| VELA: this computer's drive is not answering | Only if the drive drops out during the install. Turn the computer off, unplug it, push the drive back in firmly, and start again from the USB drive |

5. After the restart, leave it on the update network. It sets itself up in
   20 to 40 minutes.

**You should see:** at the login prompt, **Vela: srv-01 is provisioned
(first-start setup done)**.

A USB drive built before 2026-12-24 stops at **DONE: srv-01 is provisioned**
instead. That is finished too: press **Enter** for the login prompt.

6. Optional: give it the name on its sticker. Log in with the USB's account
   (**labadmin** unless you set **--account**) and run:

| Option | Fill in | What it does |
|---|---|---|
| **--asset** | Minerva | The name on the device's sticker. Stored as the pretty hostname; the hostname stays the role name |

```
sudo vela-setup --asset Minerva
```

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
| is not a role name this script provisions | The hostname was mistyped. Run it again with **--name srv-01** |

It also runs by itself at every start until it succeeds. To run it now:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | srv-01 | Use this role name (and rename the server) |
| **--lab-iface** | eno1 | The built-in wired port |

```
sudo vela-firstboot
```

</details>

Then go to [step 3](#step-3-close-the-update-path-restart-and-check).

**B. By hand.** Connect the **update network** with a USB Ethernet
adapter first (srv-01's built-in port becomes its lab port), and a screen
and a **wired** USB keyboard. Plug the install USB in and turn the computer on. Open the one-time boot
menu (HP business PCs: press **F9** right after power-on) and choose the USB
entry that starts with **UEFI**. Answer each installer screen, in this
order (a screen that doesn't apply may not show):

| Installer screen | Choose or type |
|---|---|
| Installer menu | **Graphical install** |
| Language, Location, Keyboard | **English**, **United States**, **American English** |
| Primary network interface | The USB adapter: the name that starts with **enx** (or a name with **u** and a number near the end, such as **enp0s20f0u2**). Not the built-in port |
| Network autoconfiguration failed | Only with no connection: check the cable or Wi-Fi password and choose **Retry** |
| Hostname | **srv-01** |
| Domain name | **home.arpa**, or your organization's own lab domain if it has one |
| Root password | Leave **both** boxes **empty** (so the next account gets administrator rights) |
| Full name and username | **labadmin** (or your own; then use it wherever this guide says labadmin) |
| User password | A strong password, typed twice. Record it |
| Time zone | Your time zone (for example **Pacific**) |
| Partitioning method | **Guided - use entire disk** |
| Disk to partition | The **internal** system disk. Not the USB drive |
| Partitioning scheme | **All files in one partition** |
| Partition overview | **Finish partitioning and write changes to disk** |
| Write changes to disks? | **Yes** |
| Scan extra installation media? | **No** |
| Use a network mirror? | **No** |
| Package usage survey | **No** |
| Software selection | Untick **Debian desktop environment** and **GNOME**. Tick only **SSH server** and **standard system utilities**. No **web server** |
| Force GRUB to EFI removable path? | **No** |
| Installation complete | Take out the USB drive, then click **Continue** |

Then go on to step 2.

## Step 2. Get the scripts and run the setup (by hand only)

Skip this step if you used the auto-install USB.

1. **Prompt:** srv-01:~$ (its keyboard, or ssh from adm-01). Log in as
   **labadmin**. Give apt Debian's online package archive and
   install curl, the download tool the next line uses:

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

2. Download the newest version of both scripts from Parallax Labs:

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done
```

3. Run the setup script. On the guides site, fill in the options below and
   the command updates to match:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | srv-01 (required) | The role name. |
| **--asset** | Minerva | The name on the device's sticker. Stored as the pretty hostname; the hostname stays the role name |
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

3. Log in again as **labadmin** and run:

```
sudo vela-check
```

**You should see:** PASS lines including **Lab DNS running** and **Lab
DNS settings: lab port ... only, never forwards questions**, and a last
line starting with **READY**. Until srv-01 is cabled to the range, one
WARN is expected: **Lab cable not connected**. A second one, **Lab DNS not
tested**, can appear too while the lab address waits for the cable.

A line that starts with **Hardware:** names a part that needs attention and
what to do. See every check with sudo vela-hardware. After the repair, clear
the old errors with sudo vela-hardware fixed.

## Join the range

srv-01 has its own port on rsw-01: **sfp-sfpplus1**, the router's SFP+
cage, through a **MikroTik S-RJ01** module (it turns the cage into a normal
1 Gbit/s RJ45 port). rsw-01 copies that port to the sensor's capture port,
so every lab DNS question and answer shows up in Vela.

1. If rsw-01 was set up before srv-01 existed, run its setup script once
   more ([Provision rsw-01](provision-rsw-01.md), the step that imports
   rsw-setup.rsc). It labels sfp-sfpplus1 for srv-01 and adds the mirror;
   it changes nothing else.
2. Push the S-RJ01 module into rsw-01's **sfp-sfpplus1** cage until it
   clicks.
3. Cable srv-01's lab port to the module.
4. On srv-01, check again:

```
sudo vela-check
```

**You should see:** **Lab cable connected**, **Lab DNS answers: vela-01
is 10.44.0.10**, and **READY**. From adm-01 (in PowerShell) or any Linux
device on the range, ask srv-01 directly:

```
nslookup vela-01 10.44.0.11
```

**You should see:** **Address: 10.44.0.10**. (This line is not confirmed on
real hardware yet.)

## Hand out lab DNS for a lab

rsw-01 normally hands out addresses with **no DNS server**, so a device
only asks srv-01 when you name it, as above. A lab about names (for example
spotting a fake DNS server) needs the devices that get their address from
rsw-01 to use srv-01 by themselves. Switch it on for that lab, and off
again afterward. Devices with a fixed lab address (every provisioned role)
keep no DNS server either way; only DHCP devices (addresses .200 and up)
change.

In WinBox on adm-01, connect to rsw-01, open **New Terminal**, and paste
one line:

**On** (DHCP names srv-01 as the DNS server):

```
/ip dhcp-server network set [find address="10.44.0.0/24"] dns-none=no dns-server=10.44.0.11
```

**Off** (back to no DNS server, as rsw-setup leaves it):

```
/ip dhcp-server network set [find address="10.44.0.0/24"] dns-server="" dns-none=yes
```

A device picks up the change when it next asks for an address (within an
hour, or at once when its cable is unplugged and plugged back in).
rsw-check passes either way: it reports **lab DNS on** or **lab DNS off**,
and fails only if DHCP names any other DNS server.

## Lab DNS on vela-01 (small ranges)

A small range without srv-01 can run the same lab DNS on vela-01: same
names, lab port only, never forwarding. On vela-01, on the update network:

```
sudo vela-setup --lab-dns
```

**You should see:** a line **Lab DNS on: ... lab names**, and sudo
vela-check on vela-01 shows a **Lab DNS (--lab-dns)** section. To hand it
out for a lab, use the **On** line above with **10.44.0.10** instead of 10.44.0.11. To turn lab DNS off on vela-01
again:

```
sudo vela-setup --no-lab-dns
```

On a Raspberry Pi 5 running the Capitolium build, lab DNS adds about 10 MB of
memory and no measurable processor load or heat.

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
- MikroTik S-RJ01 module: https://mikrotik.com/product/S-RJ01
- RouterOS DHCP server (DHCP networks): https://help.mikrotik.com/docs/spaces/ROS/pages/24805500/DHCP
- Reserved example domains (RFC 2606): https://www.rfc-editor.org/rfc/rfc2606
