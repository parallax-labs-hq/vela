# Provision vela-01

vela-01 is the range's **Vela server**: it receives every sensor's
events, keeps them and serves the class dashboard. This is the **Arx
build**: a dedicated server fed by separate sensors. (The Capitolium build,
the whole stack on one box, has its own guide:
[Build a Capitolium range](capitolium-range.md).) This guide builds it once, from a
blank PC to a checked server with its fixed lab address. Every range
build and every lab then uses it as it is.

> **First run.** The setup script has run on Raspberry Pi OS; its first run
> on a Debian 13 PC is in progress. If what you see differs from a "You
> should see" line, report it.

**Scripts** (from the official Vela repository)

| Script | What it does |
|---|---|
| vela-setup.sh | Names the device, sets its lab address, switches off what a lab must not have, installs Vela as a server and records its role. Safe to run again |
| vela-check.sh | Checks everything the setup script set, read only, and ends with READY or NOT READY |

**What vela-01 ends up with**

| Setting | Value |
|---|---|
| Name | vela-01 (demo device: px-vela-01) |
| Account | parallax, with administrator (sudo) rights; ssh on |
| Lab port | The wired port cabled to rsw-01: 10.44.0.10/24 (px-vela-01: 10.44.0.110), no gateway, no DNS |
| Vela | Server role in /opt/vela, data on the second drive at /srv/vela, dashboard on port 8040 |
| Other networks | Wi-Fi only through a USB adapter plugged in for updates; IP forwarding blocked for anything but Vela's own containers |

<details>
<summary><b>Choosing the hardware.</b> We use an HP ProDesk 600 G4 mini PC with 16 GB and two SSDs; any 64-bit PC with 8 GB and a wired port works.</summary>

We use an HP ProDesk 600 G4 Desktop Mini (Intel Core i5, 16 GB memory,
two 256 GB SSDs) with a USB 3 Gigabit Ethernet adapter. Any 64-bit PC
works if it has at least 8 GB of memory, an SSD, and a wired Ethernet
port for the lab. A second drive for Vela's data is recommended, not
required. Retired business mini PCs are the cheapest source. Turn any
built-in Wi-Fi card **off** in the computer's firmware (BIOS) settings:
vela-01 joins the update network only through a USB Wi-Fi adapter that you
unplug afterwards, so it can never sit on two networks by accident.

</details>

<details>
<summary><b>Choosing names.</b> The server is always vela-01; a demo server is px-vela-01 and adds 100 to its address.</summary>

The server keeps the name vela-01 in every range. If you keep demo devices
on the same network as student lab devices, name the demo server px-vela-01:
use px-vela-01 wherever this guide shows vela-01, including the hostname in step
1 and the name in step 5. Its lab address is then 10.44.0.110.

</details>

<details>
<summary><b>Before you start.</b> The offline Debian install USB, a USB Wi-Fi adapter and the update network.</summary>

- The **offline Debian install USB** from
  [Offline Debian install USB](../offline-debian-usb.md), Parts 1 and 2.
- A **USB Wi-Fi adapter** that Debian supports (that guide's Part 8
  checks it), and the **update network** (a home or office network you control, by
  cable or Wi-Fi). See
  [Getting software into a closed lab](../closed-lab-updates.md), option A.
- A keyboard and screen for vela-01 for steps 1 to 3.

</details>

---

## Install Debian

### Step 1. Install Debian 13

Follow [Offline Debian install USB](../offline-debian-usb.md), **Part 3**,
with these values where it asks:

| Installer screen | Value |
|---|---|
| Primary network interface | The USB adapter on the update network (**wl...** for the USB Wi-Fi adapter, then its network name and password; **enx...** for a USB Ethernet adapter). Not the built-in port: it becomes the lab port (in the installer a USB adapter may instead show a name with **u** and a number near the end, such as **enp0s20f0u2**) |
| Hostname | **vela-01** (or px-vela-01) |
| Domain name | Your organization's lab domain (Parallax Labs uses **lab.parallax-labs.org**; without one, **home.arpa**) |
| Root password | Empty (so the next account gets administrator rights) |
| Full name and username | **parallax** |
| Password | A strong password. Record it |
| Software selection | Only **SSH server** and **standard system utilities** |

**You should see:** vela-01 starts to a text login. Log in as parallax.

### Step 2. Add the data drive and the Wi-Fi tools

1. If vela-01 has a second drive, follow Part 3A of the same guide: it labels
   the drive **vela-data** and mounts it at **/srv/vela**.
2. Follow **Part 5** (Wi-Fi firmware and tools from the DVD), then
   **Part 8** to check the USB Wi-Fi adapter.

**You should see:** findmnt /srv/vela shows the data drive (if you have
one), and ip -br link lists the adapter with a name starting with **wl**.

### Step 3. Join the update network

> **Joined the update network during the install?** Then it is already set
> up: skip to the ping at the end of this step. Do the rest only if the
> ping fails or you installed with no update network.

1. Find the Wi-Fi adapter's name (it starts with **wl**):

```
ip -br link
```

2. Create its settings file:

```
sudo nano /etc/network/interfaces.d/vela-update
```

   Type these four lines, with the adapter's name in place of WIFI-PORT
   and your update network's name and password:

```
allow-hotplug WIFI-PORT
iface WIFI-PORT inet dhcp
    wpa-ssid "UPDATE-NETWORK-NAME"
    wpa-psk "UPDATE-NETWORK-PASSWORD"
```

   Save: **Ctrl+O**, **Enter**, **Ctrl+X**.

3. Bring it up and test it:

```
sudo ifup WIFI-PORT
```

```
ping -c 3 deb.debian.org
```

**You should see:** three replies. **Do not plug in the lab cable yet.**

<details>
<summary><b>Why allow-hotplug.</b> The adapter joins only while it is plugged in.</summary>

allow-hotplug brings the Wi-Fi up when the adapter is plugged in and
drops it when it is unplugged, so the update network exists only while
you are updating. The file stays on vela-01 for the next update. The lab
port's settings live in a separate file the setup script writes.

</details>

## Set up vela-01

### Step 4. Get the scripts

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -H "Accept: application/vnd.github.raw" -o $s https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts/$s; done
```

It downloads both scripts from the official Vela repository through
GitHub's API, which always serves the newest version.

**You should see:** both files listed when you run:

```
ls vela-*.sh
```

### Step 5. Run the setup script

1. Find the **lab port**: the wired port you will cable to rsw-01. Wired
   names start with **en** (enp1s0, for example, or enx followed by 12
   letters and numbers for a USB Ethernet adapter):

```
ip -br link
```

2. Run the setup script, with that name in place of LAB-PORT. On the
   guides site, fill in the options below and the command updates to
   match:

| Option | Fill in | What it does |
|---|---|---|
| **--name** | vela-01 (required) | The role name. px-vela-01 for a demo server |
| **--lab-iface** | enp1s0 | The lab port you found in step 1. Untick it if vela-01 has only one wired port |
| **--data** | /srv/vela | Where Vela keeps its data. Untick it if vela-01 has no second drive (data then goes in /var/lib/vela) |
| **--asset** | Jupiter | The name on the server's sticker (see the asset-name tip below). Stored as the pretty hostname; the hostname stays vela-01 |
| **--lab-dns** | on or off | Small range without srv-01 only: vela-01 also answers lab DNS ([Provision srv-01](provision-srv-01.md#lab-dns-on-vela-01-small-ranges)) |

```
sudo bash vela-setup.sh --name vela-01 --lab-iface LAB-PORT --data /srv/vela
```

   For a demo server, use **--name px-vela-01**. Leave out **--data
   /srv/vela** if vela-01 has no second drive (Vela then keeps its data in
   /var/lib/vela). If vela-01 has only one wired port, **--lab-iface** can be
   left out too.

It takes 20 to 30 minutes: the system update, then Docker and Vela.

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, then **Done. vela-01 is provisioned.** NOTE lines are information,
not errors.

<details>
<summary><b>What the script sets, and how to see it.</b> Every setting, with the command that shows it.</summary>

| Script step | Value | See it with |
|---|---|---|
| 1. Name | vela-01, also in /etc/hosts | hostname |
| 2. Account | parallax in the sudo group; ssh server on | groups parallax |
| 3. Lab address | /etc/network/interfaces.d/vela-lab: the lab port, static 10.44.0.10/24, no gateway, no DNS. Any installer lines for that port in /etc/network/interfaces are commented out with #vela# (the original is kept as /etc/network/interfaces.before-vela) | cat /etc/network/interfaces.d/vela-lab |
| 4. Safety | Docker manages forwarding for Vela's own containers only, with the FORWARD policy DROP, so vela-01 never routes between networks | sudo iptables -S FORWARD |
| 5. Update and tools | Full system update; curl, ca-certificates, python3, openssh-server, iputils-ping, bind9-dnsutils, netcat-openbsd, ethtool, tcpdump, nano | apt list --installed |
| 6. Vela | Docker from Debian, Vela server in /opt/vela, data in /srv/vela, service vela starting at boot, settings /etc/vela/vela.env | systemctl status vela |
| 7. Record | /etc/vela/lab-role; commands vela-setup and vela-check | cat /etc/vela/lab-role |

</details>

### Step 6. Unplug the update path, restart and check

1. Unplug the USB Wi-Fi adapter.
2. Restart vela-01:

```
sudo reboot
```

3. Log in again and run:

```
sudo vela-check
```

**You should see:** PASS lines and a last line starting with **READY**,
including **Vela health ok** and **Data disk mounted at /srv/vela** (if
you added one). One WARN is expected until vela-01 joins the range: "Lab
cable not connected".

## Join the range

vela-01 is ready. The [Reference range](reference-range.md) guide cables
it to rsw-01 port 5. Once it is cabled, sudo vela-check on vela-01 should
still say READY, and ping 10.44.0.1 (rsw-01) should answer.

> **px Hack: Label both ports.** vela-01 has two kinds of network port and
> only one of them may ever touch the lab. Put a "LAB" label next to the
> lab port and an "UPDATE ONLY" label on the USB Wi-Fi adapter, and keep
> the adapter in a drawer, not in the PC. A server that can't reach the
> internet by accident is the whole point of a closed lab.

> **px Hack: Asset names on the sticker, role names on the network.**
> Hostnames are always role names (adm-01, ep-01, px-vela-01), so every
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
| Step 3: ifup says "no such device" | The name is wrong or the adapter is not recognized: run [Offline Debian install USB](../offline-debian-usb.md) Part 8 |
| Step 3: no ping replies | Check the update network's name and password in /etc/network/interfaces.d/vela-update, then sudo ifdown WIFI-PORT and sudo ifup WIFI-PORT |
| Step 5: "more than one wired port" | Run the line again with --lab-iface and the lab port's name |
| Step 5 stops with an error | Run the same line again; it is safe to repeat |
| vela-check: "/srv/vela is not a separate disk" | The data drive is not mounted: findmnt /srv/vela, then Part 3A of the Debian guide |
| vela-check: "vela-lab file has a gateway or DNS line" | Run sudo vela-setup again; it rewrites the lab port's settings |

### Updating vela-01 later

Updates use the update path, never the lab cable: unplug vela-01's lab cable,
plug in the USB Wi-Fi adapter, run:

```
sudo vela-setup --update
```

then unplug the adapter, plug the lab cable back in and run sudo
vela-check. See [Getting software into a closed lab](../closed-lab-updates.md).

### Backups and a standby server

vela-setup also installs **vela-backup** (a nightly copy runs by itself)
and **vela-restore**, so a standby server can take over in minutes. See
[Back up and restore vela-01](backup-restore-vela-01.md).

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
