# Provision rtr-02: the branch router

This guide builds **rtr-02**, the range's **branch router**. Labs that
join two sites use it as the second site: rsw-01 is headquarters, rtr-02
is the branch, and two cables between them are the main link and the
backup link. It is built **once** with its branch network, both link
addresses and **no routes**: the routes between the sites are what
participants build. Allow about 30 minutes.

Two RouterOS scripts do the work. RouterOS scripts end in .rsc; you upload
them to rtr-02 and run them there.

| Script | What it does |
|---|---|
| [scripts/routeros/rtr-setup.rsc](../../scripts/routeros/rtr-setup.rsc) | Names the router, takes the two link ports out of the bridge and gives them their link addresses, moves the branch network off the factory range to 10.44.10.1, sets DHCP to hand out branch addresses with no gateway and no DNS, removes the internet settings, labels every port and turns off unused services. Safe to run again. |
| [scripts/routeros/rtr-check.rsc](../../scripts/routeros/rtr-check.rsc) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |

**What rtr-02 ends up with**

| Item | Value |
|---|---|
| Name | rtr-02 |
| Branch network | **10.44.10.1**/24 on the bridge (ether3, ether4, ether5, sfp1); the factory 192.168.88.1 is gone |
| Link A (main) | ether1: **10.44.254.2**/30 |
| Link B (backup) | ether2: **10.44.254.6**/30 |
| DHCP | Hands out 10.44.10.200 to 10.44.10.254 on the branch with **no gateway and no DNS server** |
| Routes | **None** beyond its own three networks; no default route |
| Internet settings | Factory DHCP client and NAT removed; no port is an internet (WAN) port |
| Firewall | The factory rules, with both links counted as inside the lab, so WinBox, ssh and ping answer across them once routes exist |
| PoE out (ether5) | Off |
| Management | WinBox and ssh only; telnet, FTP, web and API off |
| RouterOS | Current stable release, firmware to match |

**Port map** (the script writes these labels on the ports)

| Port | Role | Cable when a lab uses rtr-02 |
|---|---|---|
| ether1 | **Link A**, the main link: 10.44.254.2/30 | rsw-01 ether6 (rsw-01 is 10.44.254.1) |
| ether2 | **Link B**, the backup link: 10.44.254.6/30 | rsw-01 ether4 (rsw-01 is 10.44.254.5) |
| ether3 | Branch: ep-03 | ep-03 |
| ether4 | Branch: spare | |
| ether5 | Branch: spare, management | A laptop here reaches rtr-02 by MAC address in WinBox |
| sfp1 | Spare | |

A /30 network holds exactly two usable addresses, one for the router at
each end of a link. rsw-01's side of each link (10.44.254.1 and
10.44.254.5) is added only for the lab that uses it, by that lab's
profile, and removed afterwards; rsw-01's provisioning does not change.

<details>
<summary><b>Choosing the hardware.</b> We use a MikroTik hEX S; any router with 5 wired ports and static routes works.</summary>

We use a MikroTik hEX S: five gigabit ports and an SFP cage, a small router
built for exactly this kind of branch office. Both models work with this
guide: the [hEX S (2025)](https://mikrotik.com/product/hex_s_2025)
(E60iUGS) and the earlier [hEX S](https://mikrotik.com/product/hex_s)
(RB760iGS). Any router works if it has at least
5 wired ports, lets two ports be routed separately from the others, and
has static routes with a distance and a gateway check (for the backup
link). These scripts are MikroTik RouterOS 7; on another brand, set the
values in "What rtr-02 ends up with" in its admin page.

</details>

<details>
<summary><b>Choosing names.</b> rtr-02 is the branch router at 10.44.10.1; rtr-01 stays reserved.</summary>

The name **rtr-01** is reserved for the main router of a range that
splits rsw-01 into a separate router and switch, where it takes the
gateway address 10.44.0.1. The branch router is **rtr-02**. Its own
network is the branch, **10.44.10.0/24**, where it keeps the gateway
number .1; the two links use **10.44.254.0/30** and **10.44.254.4/30**
([Range builds, section 2](../range-builds.md#2-lab-addresses)).

</details>

<details>
<summary><b>Before you start.</b> adm-01 provisioned, a temporary update network, one Ethernet cable, the password sticker.</summary>

- **adm-01,** provisioned with [Provision adm-01](provision-adm-01.md),
  which installs WinBox.
- **An update network** for adm-01 only, to download RouterOS and the
  scripts ([Getting software into a closed lab](../closed-lab-updates.md),
  option C: firmware through adm-01). rtr-02 itself never goes online.
- **One Ethernet cable** (Cat 6, 1 to 2 m).
- **The password sticker** on the bottom of rtr-02, if it has one. A hEX S
  made before 2021 has no sticker: its admin password is empty.
- A place to record the new admin password.

</details>

---

## Get the files

### Step 1. Download the scripts on adm-01

On adm-01, joined to the update network, open **PowerShell** and run
these two lines:

```
cd $env:USERPROFILE\Downloads
```

```
foreach ($s in "rtr-setup.rsc","rtr-check.rsc") { Invoke-WebRequest "https://parallax-labs.org/get/$s" -UseBasicParsing -OutFile $s }
```

The second line downloads the newest version of both scripts from Parallax Labs.

**You should see:** both files listed when you run dir rtr-*.

### Step 2. Download RouterOS for rtr-02

1. Turn rtr-02 over and read the model on its sticker. It decides which
   file you need:

   | Sticker says | Model | File to download |
   |---|---|---|
   | **E60iUGS** | hEX S (2025) | **arm** |
   | **RB760iGS** | hEX S, the earlier model | **mmips** |

   Can't read the sticker? Look for a microSD card slot: only the earlier
   model, RB760iGS, has one.
2. In Brave on adm-01, open https://mikrotik.com/download.
3. In the **RouterOS** list, find the row for your file, **ARM** or
   **MMIPS**, and the **Stable** version. ARM and ARM64 are different: the
   hEX S never takes the ARM64 file.
4. Click **Main package** to download it to Downloads.

**You should see:** in Downloads, a file named routeros-7.x.x-arm.npk or
routeros-7.x.x-mmips.npk (the x's are the version).

## Set up rtr-02

### Step 3. Connect adm-01 to rtr-02

1. Plug rtr-02 into its power supply. Wait 1 minute.
2. Plug the Ethernet cable into adm-01's lab port and into rtr-02
   **ether3**. Use ether3, not ether1 or ether2: those two become the
   link ports, and the script takes them off the network you connect
   through.
   First time adm-01 goes on a lab cable? Nothing on adm-01 changes:
   its lab address is already saved.
3. On adm-01, open **WinBox** and click the **Neighbors** tab. In the row
   for the router, click its **MAC Address** (six pairs of letters and
   numbers, such as 00:00:5E:00:53:03), not its IP address. Connecting by
   MAC address keeps WinBox connected while the router's addresses change.
4. **Login:** admin. **Password:** the one on the sticker (empty on a
   hEX S with no sticker). Click **Connect**.
5. A **RouterOS Default Configuration** window opens. Click **OK**, not
   **Remove Configuration**. The setup script needs the default
   configuration and turns it into the lab setup itself. (No window? The
   router was opened before: go on.)
6. If it asks, set a new admin password and record it.

**You should see:** the WinBox window for the router. The title bar shows
its identity, **MikroTik** on a new router.

<details>
<summary><b>Router used before?</b> Reset it to the factory default configuration first.</summary>

The setup script starts from MikroTik's default configuration. If rtr-02
was used before (for example as a home router), reset it: click **New
Terminal**, run the line below, type **y**, and wait 2 minutes.

```
/system reset-configuration skip-backup=yes
```

Then connect again as in step 3, parts 3 to 6. The password is the
sticker one (or empty) again.

</details>

### Step 4. Update RouterOS and the firmware

1. Click **Files** in the left menu. Drag the RouterOS file you downloaded
   (it ends in -arm.npk or -mmips.npk) from Downloads into the Files window
   and wait for the upload to finish.
2. Click **New Terminal** and run:

```
/system reboot
```

   Type **y**. rtr-02 installs the update while it restarts (about 3
   minutes). Connect again as in step 3, parts 3 and 4.
3. Update the firmware to match. In **New Terminal**, run:

```
/system routerboard upgrade
```

   Type **y**, then restart again:

```
/system reboot
```

   Type **y**, wait 2 minutes and connect again.

**You should see:** in **New Terminal**, /system resource print shows
**version** with the release you downloaded.

### Step 5. Upload the scripts

Click **Files**. Drag **rtr-setup.rsc** and **rtr-check.rsc** from
Downloads into the Files window.

**You should see:** both files in the Files list.

### Step 6. Run the setup script

In **New Terminal**, run:

```
/import file-name=rtr-setup.rsc
```

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, then **Done. rtr-02 is provisioned: branch 10.44.10.1, links
10.44.254.2 and 10.44.254.6.** The terminal prompt changes to
[admin@rtr-02] >.

<details>
<summary><b>What the script sets, and where to see it in WinBox.</b> Every setting, for review or a router where scripts are not allowed.</summary>

| Script step | Where in WinBox | Value |
|---|---|---|
| 1. Name | System → Identity | rtr-02 |
| 2. Ports | Bridge → Ports; Interfaces → Ethernet → Comment | ether3, ether4, ether5 and sfp1 in **bridge**; ether1 and ether2 not in it; each port labelled as in the port map |
| 3. Addresses | IP → Addresses | 10.44.10.1/24 on bridge (network 10.44.10.0); 10.44.254.2/30 on ether1 (network 10.44.254.0); 10.44.254.6/30 on ether2 (network 10.44.254.4); nothing else |
| 4. DHCP | IP → Pool; IP → DHCP Server → DHCP / Networks / Leases | Pool default-dhcp 10.44.10.200-10.44.10.254; server defconf on bridge; one network 10.44.10.0/24 with Gateway empty, DNS Servers empty, **DNS None** on |
| 5. Routes, NAT, DNS | IP → Routes; IP → Firewall → NAT; IP → DHCP Client; IP → DNS | Only the three connected routes (marked DAc); no NAT rules; no DHCP client; **Allow Remote Requests** off; router.lan = 10.44.10.1 |
| 6. Links and PoE | Interfaces → Interface List; Interfaces → ether5 → PoE | ether1 and ether2 in the **LAN** list, in no WAN list; **PoE Out** off on ether5 |
| 7. Services | IP → Services | telnet, ftp, www, www-ssl, api, api-ssl disabled; ssh and winbox enabled |
| 7. Clock | System → Clock | Time zone autodetect off; time zone America/Los_Angeles |

</details>

### Step 7. Run the check script

In **New Terminal**, run:

```
/import file-name=rtr-check.rsc
```

**You should see:** PASS lines, including **Link A not cabled**, and a
last line starting with **READY**. A WARN about firmware means step 4,
part 3 was skipped.

### Step 8. Save a copy of the settings

In **New Terminal**, run:

```
/export file=rtr-02-provisioned
```

It saves the settings (without passwords) as rtr-02-provisioned.rsc in
**Files**. Drag it from the Files window to adm-01's Downloads and keep it
with the range's records. Labs that add routes to rtr-02 end by putting
these settings back (Reference, below).

rtr-02 is ready. Unplug its power to put it away; it keeps every
setting. Run the check script whenever a lab uses it.

> **px Hack: Colour the links.** Use one cable colour for link A and
> another for link B, and label both ends ("LINK A: rsw-01 ether6 to
> rtr-02 ether1"). When a lab pulls a link to test the backup, everyone
> should know at a glance which cable is which.

---

## Reference

### When a lab uses rtr-02

The lab's own page gives the full setup. In short: cable link A, link B
and the branch devices as in the port map, run the lab's profile on
rsw-01 (it gives rsw-01 its side of each link), and run rtr-check. With a
link cabled and the profile on, the check's last line reads **rsw-01
answers across link A**.

Before routes exist, rtr-02 can be managed only from its own branch: a
device on ether3 to ether5 reaches it at 10.44.10.1 (ssh) or by MAC
address in WinBox. Once both sites have routes to each other, a device
at headquarters with its gateway set reaches it at 10.44.10.1 too.

### Putting the provisioned settings back after a lab

The simplest way, which also clears every route the lab added: in **New
Terminal**, run

```
/system reset-configuration no-defaults=yes skip-backup=yes run-after-reset=rtr-02-provisioned.rsc
```

Type **y**. rtr-02 restarts with no settings and then loads the saved
file. Wait 2 minutes, connect by MAC address from a branch port (the admin
password is empty until you set it again: the export holds no
passwords), set the admin password, and run the check script. Or reset
to factory defaults as in step 3 and run steps 6 and 7 again: the result
is the same.

### Troubleshooting

| Problem | Fix |
|---|---|
| Step 3: the router is not in Neighbors | Check the cable is in ether3 and the lights are on. Wait 1 more minute and click **Refresh** |
| Step 3: "wrong username or password" | Use the sticker password, or an empty password on a hEX S with no password sticker. If it was changed and lost, reset it with its reset button as the user manual shows |
| Step 4: the version did not change | The file was for the other model. In **New Terminal** on rtr-02, run /system resource print and read **architecture-name**: arm or mmips. Download that Main package (step 2) and repeat step 4 |
| Step 3: you clicked **Remove Configuration** | Nothing is broken, but the router has no address or settings now. In **Neighbors**, connect by its **MAC Address** (password: the one you set, else the sticker one, else empty). Do the "Router used before?" reset in step 3, connect again and click **OK** this time |
| Step 6: "No bridge named 'bridge'" | The router is not on the factory default configuration (**Remove Configuration** was clicked, or it was set up by hand). Do the "Router used before?" reset in step 3 |
| Step 6: WinBox disconnects | You are on ether1 or ether2. Move the cable to ether3, connect by **MAC Address** in Neighbors, and run step 6 again: it is safe to repeat |
| Check: "Static routes are present" | A lab's routes are still on rtr-02. Put the provisioned settings back (above) |
| Check: "A link is not in the LAN list" | Run step 6 again. Without it the factory firewall refuses WinBox and ssh across the links |

### Why rtr-02 starts with no routes

A router knows only the networks plugged into it (its connected routes)
until someone tells it about the rest. Starting from that state lets
participants read the routing table, see why the other site is
unreachable, and add the routes themselves, in both directions. There is
no default route because the lab has no way out.

### Why DHCP hands out no gateway

Every lab network follows the same rule as rsw-01: devices that need a
fixed address and a gateway set them themselves (provisioned devices and
the labs' own tools do). DHCP on the branch is only for a guest device,
which then talks to the branch and nothing else.

### Updating rtr-02 later

On adm-01, on the update network, download the newest Main package for
your model (step 2), then repeat steps 3 and 4 (cable to ether3, connect by MAC
address) and run the check script. Settings stay as they are.

### Authorization

rtr-02 is part of a network the organization controls. Never connect any
port to a school or district wall jack, switch or Wi-Fi.

### Official links

- hEX S (2025), E60iUGS: https://mikrotik.com/product/hex_s_2025
- hEX S, RB760iGS: https://mikrotik.com/product/hex_s
- RouterOS and WinBox downloads: https://mikrotik.com/download
- WinBox: https://mikrotik.com/download/winbox
- RouterOS upgrading and installation: https://help.mikrotik.com/docs/spaces/ROS/pages/328142/Upgrading+and+installation
- DHCP server: https://help.mikrotik.com/docs/spaces/ROS/pages/24805500/DHCP
- RouterOS scripting: https://help.mikrotik.com/docs/spaces/ROS/pages/47579229/Scripting
- Configuration export and reset: https://help.mikrotik.com/docs/spaces/ROS/pages/328155/Configuration+Management
