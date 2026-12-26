# Provision rsw-01: a MikroTik router-and-switch

This guide builds **rsw-01**, the router-and-switch that makes a Vela
range's closed lab network. It is built **once**, with every port set
for every range that uses it: the admin console, sensor, endpoint and
server ports, a powered port for an access point, an uplink port for the
second switch (sw-01), and a mirror port that copies the access point's
and the second switch's traffic to the sensor. Allow about 45 minutes.

> **What has to exist first:** only adm-01, on Wi-Fi. No other lab device is
> needed. Steps 1 and 2 download files with **no lab cable**; the first
> cable goes in at step 3.

Two RouterOS scripts do the work. RouterOS scripts end in .rsc; you upload
them to rsw-01 and run them there.

| Script | What it does |
|---|---|
| [scripts/routeros/rsw-setup.rsc](../../scripts/routeros/rsw-setup.rsc) | Names the router, moves it off its factory range to 10.44.0.1, sets DHCP to hand out lab addresses with no gateway and no DNS, switches the internet port off, labels every port, mirrors the access point's port and the second switch's uplink to the sensor's capture port and turns off unused services. Safe to run again. |
| [scripts/routeros/rsw-check.rsc](../../scripts/routeros/rsw-check.rsc) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |

**What rsw-01 ends up with**

| Item | Value |
|---|---|
| Name | rsw-01 (px-rsw-01 for a demo device) |
| Lab address | **10.44.0.1**/24 on the bridge (px: 10.44.0.101); the factory 192.168.88.1 is gone |
| DHCP | Hands out 10.44.0.200 to 10.44.0.254 with **no gateway and no DNS server** |
| DNS | Answers no lookups; router.lan points at its own address |
| Internet port (ether1) | **Switched off**, DHCP client off, no default route |
| Ports | See the port map below |
| Mirror | Every frame in and out of ether6, ether8 and sfp-sfpplus1 copied to ether7 |
| PoE | ether6 powers a device that asks for it (an access point) |
| Management | WinBox and ssh only; telnet, FTP, web and API off |
| RouterOS | Current stable release, firmware to match |

**Port map** (the same in every range; the script writes these labels
on the ports)

| Port | Role | Notes |
|---|---|---|
| ether1 | Internet port | **Stays empty**: switched off |
| ether2 | adm-01, admin console | |
| ether3 | sen-N1, sensor | The sensor's own port: its address, and events to the server |
| ether4 | ep-01, endpoint | |
| ether5 | Vela server (vela-01) | |
| ether6 | ap-01, access point | PoE power out; mirrored to ether7 |
| ether7 | sen-N1 capture port | Not in the bridge: carries only the mirror copy of ether6, ether8 and sfp-sfpplus1 |
| ether8 | sw-01, the second switch (its ether1) | Mirrored to ether7. A spare lab port in a range without sw-01 ([Provision sw-01](provision-sw-01.md)) |
| sfp-sfpplus1 | srv-01, lab services (lab DNS) | Through a MikroTik **S-RJ01** module (SFP to RJ45, 1 Gbit/s). Mirrored to ether7, so the sensor sees every lab DNS question and answer ([Provision srv-01](provision-srv-01.md)) |

<details>
<summary><b>Choosing the hardware.</b> We use a MikroTik RB5009UPr+S+IN; any router with a switch chip that mirrors ports, at least 7 ports and PoE out works.</summary>

We use a MikroTik
[RB5009UPr+S+IN](https://mikrotik.com/product/rb5009upr_s_in): eight
gigabit ports with PoE out, a 10-gigabit SFP+ cage, no Wi-Fi, and a
Marvell 88E6393X switch chip that copies (mirrors) one port's traffic to
another in hardware. The RB5009UG+S+IN is the same router without PoE;
with it, power the access point from its own supply. Any router works if
it has a built-in switch with **hardware port mirroring**, at least 7
wired ports, a DHCP server you can set to hand out **no gateway**, and
runs normally with its internet port unplugged. These scripts are
MikroTik RouterOS 7; on another brand, set the values in
"What rsw-01 ends up with" in its admin page.

</details>

<details>
<summary><b>Choosing names.</b> rsw-01 is always 10.44.0.1; a demo device is px-rsw-01 at 10.44.0.101.</summary>

The router that is the lab's gateway is always .1
([Range builds, section 2](../range-builds.md#2-lab-addresses)). A
demo router that shares a network with participant devices is px-rsw-01
at 10.44.0.101. Tell the setup script the name before you run it (step
6); the check script reads it from the router.

</details>

<details>
<summary><b>Before you start.</b> adm-01 provisioned, a temporary update network, one Ethernet cable, the password sticker.</summary>

- **adm-01,** provisioned with [Provision adm-01](provision-adm-01.md),
  which installs WinBox.
- **An update network** for adm-01 only (its Wi-Fi is fine, and can stay on
  for this whole guide), to download RouterOS and the
  scripts ([Getting software into a closed lab](../closed-lab-updates.md),
  option C: firmware through adm-01). rsw-01 itself never goes online.
- **One Ethernet cable** (Cat 6, 1 to 2 m).
- **The password sticker** on the bottom of rsw-01 (MikroTik routers made
  since 2021 ship with a unique admin password).
- A place to record the new admin password.

</details>

---

## Get the files

### Step 1. Download the scripts on adm-01

On adm-01, joined to the update network, open **PowerShell** and run
these lines:

**PowerShell**

```powershell
cd $env:USERPROFILE\Downloads
```

**PowerShell**

```powershell
foreach ($s in "rsw-setup.rsc","rsw-check.rsc") { Invoke-WebRequest "https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts/routeros/$s" -Headers @{ Accept = "application/vnd.github.raw" } -OutFile $s }
```

The second line downloads both scripts from the official Vela repository
through GitHub's API, which always serves the newest version.

Check they are there:

**PowerShell**

```powershell
dir rsw-*
```

**You should see:** rsw-check.rsc and rsw-setup.rsc.

### Step 2. Download RouterOS for rsw-01

1. In Brave on adm-01, open https://mikrotik.com/download.
2. In the **RouterOS** table, find the **ARM64** row (the RB5009 is an
   ARM64 router) and the **Stable** column.
3. Click **Main package** to download routeros-7.x.x-arm64.npk (the x's are
   the version) to Downloads.

**You should see:** a file starting **routeros-7** and ending
**-arm64.npk** in Downloads.

## Set up rsw-01

### Step 3. Connect adm-01 to rsw-01

1. Plug rsw-01 into power. Wait 1 minute.
2. Plug the Ethernet cable into adm-01's lab port and into rsw-01
   **ether2**. Leave **ether1** (the internet port) **empty**.
   First time adm-01 goes on a lab cable? Nothing on adm-01 changes:
   its lab address is already saved.
3. On adm-01, open **WinBox** and click the **Neighbors** tab. While Wi-Fi
   is on, the list can also show MikroTik gear on your home or office
   network. **Pick the row whose Board is RB5009** (RB5009UPr+S+IN), never
   another one. In that row, click the **MAC Address** (six pairs of letters and
   numbers, such as 00:00:5E:00:53:01), not its IP address. Connecting by
   MAC address keeps WinBox connected while the router's address changes.
4. **Login:** admin. **Password:** the one on the sticker. Click
   **Connect**.
5. A **RouterOS Default Configuration** window opens. Click **OK**, not
   **Remove Configuration**. The setup script needs the default
   configuration and turns it into the lab setup itself. (No window? The
   router was opened before: go on.)
6. If it asks, set a new admin password and record it.

**You should see:** the WinBox window for the router. The title bar shows
its identity, **MikroTik** on a new router.

<details>
<summary><b>Router used before?</b> Reset it to the factory default configuration first.</summary>

The setup script starts from MikroTik's
default configuration. If the sticker password does not work, or rsw-01 was used before (for example set up by
hand in an earlier version of a guide), reset it: click **New Terminal**,
run the line below, type **y**, and wait 2 minutes.

**New Terminal (WinBox)**

```
/system reset-configuration skip-backup=yes
```

Then connect again as in step 3, parts 3 to 6. The password is the
sticker one again. Cannot log in at all? Reset it with its reset button, as
the [user manual](https://help.mikrotik.com/docs/spaces/UM/pages/141197359/RB5009UPr+S+IN)
shows.

</details>

### Step 4. Update RouterOS and the firmware

1. Click **Files** in the left menu. Drag the routeros-7...-arm64.npk file
   from Downloads into the Files window and wait for the upload to finish.
2. Click **New Terminal** in the left menu and run:

**New Terminal (WinBox)**

```
/system reboot
```

   Type **y**. rsw-01 installs the update while it restarts, and WinBox
   disconnects. Wait 3 minutes and connect again as in step 3, parts 3
   and 4.
3. Update the firmware to match. Click **New Terminal** again and run:

**New Terminal (WinBox)**

```
/system routerboard upgrade
```

   Type **y**, then restart again:

**New Terminal (WinBox)**

```
/system reboot
```

   Type **y**, wait 2 minutes and connect again.
4. Click **New Terminal** and check the version:

**New Terminal (WinBox)**

```
/system resource print
```

**You should see:** the **version** line shows the release you downloaded.

### Step 5. Upload the scripts

Click **Files**. Drag **rsw-setup.rsc** and **rsw-check.rsc** from
Downloads into the Files window.

**You should see:** both files in the Files list.

### Step 6. Run the setup script

**Demo device (px-rsw-01) only:** run this line first. The router then
keeps the name, so you never need the line again. For a normal rsw-01, skip
it.

**New Terminal (WinBox)**

```
:global velaName "px-rsw-01"
```

**Every router:**

**New Terminal (WinBox)**

```
/import file-name=rsw-setup.rsc
```

**You should see:** eight sections, "== 1/8" to "== 8/8", each with OK
lines, then **Done. rsw-01 is provisioned at 10.44.0.1.** (px-rsw-01:
10.44.0.101). The terminal prompt changes to [admin@rsw-01] >. NOTE lines
are information, not errors.

<details>
<summary><b>What the script sets, and where to see it in WinBox.</b> Every setting, for review or a router where scripts are not allowed.</summary>

| Script step | Where in WinBox | Value |
|---|---|---|
| 1. Name | System → Identity | rsw-01 |
| 2. Ports | Bridge → Ports; Interfaces → Ethernet → Comment | ether2 to ether6, ether8 and sfp-sfpplus1 in **bridge** (the script adds sfp-sfpplus1 if it is missing); ether7 not in it; each port labelled as in the port map |
| 3. Lab address | IP → Addresses | 10.44.0.1/24 on bridge, network 10.44.0.0; nothing else |
| 4. DHCP | IP → Pool; IP → DHCP Server → DHCP / Networks / Leases | Pool default-dhcp 10.44.0.200-10.44.0.254; server defconf on bridge; one network 10.44.0.0/24 with Gateway empty, DNS Servers empty, **DNS None** on; old leases removed |
| 5. DNS | IP → DNS; IP → DNS → Static | **Allow Remote Requests** off, no servers; router.lan = 10.44.0.1 |
| 6. Internet port | Interfaces → ether1; IP → DHCP Client | ether1 **disabled**; its DHCP client disabled |
| 7. Mirror | Switch → Port → ether6, ether8 and sfp-sfpplus1; Switch → switch1 | ether6, ether8 and sfp-sfpplus1: **Mirror Ingress** and **Mirror Egress** on, **Mirror Ingress Target** ether7; switch1: **Mirror Egress Target** ether7 |
| 7. PoE | Interfaces → ether6 → PoE | **PoE Out:** auto on |
| 8. Services | IP → Services | telnet, ftp, www, www-ssl, api, api-ssl disabled; ssh and winbox enabled |
| 8. Clock | System → Clock | Time zone autodetect off; time zone America/Los_Angeles |

</details>

### Step 7. Run the check script

**New Terminal (WinBox)**

```
/import file-name=rsw-check.rsc
```

**You should see:** PASS lines and a last line starting with **READY**.
Nothing else has to be plugged in: the check looks at the settings, not at
the empty ports. A WARN about firmware means step 4, part 3 was skipped.
The NOTE that the **school guard is off** is normal: the guard is for a
range with [classroom Wi-Fi](classroom-wifi.md).

### Step 8. Save a copy of the settings

**New Terminal (WinBox)**

```
/export file=rsw-01-provisioned
```

It saves the settings (without passwords) as rsw-01-provisioned.rsc in
**Files**. Drag it from the Files window to adm-01's Downloads and keep it
with the range's records.

rsw-01 is ready.

- **vela-01 already built:** leave rsw-01 on and adm-01 in ether2, and go to
  [Join the range](provision-vela-01.md#join-the-range).
- **vela-01 not built yet:** unplug rsw-01's power to put it away; it keeps
  every setting. Next is usually [vela-01](provision-vela-01.md).

Run the check script whenever it joins a range.

> **px Hack: Label the ports.** Print the port map and stick a label
> under each port: adm-01, sen-N1, ep-01, vela-01, ap-01, CAPTURE, sw-01, and
> a red DO NOT USE on ether1. The script labels the ports in WinBox, but
> a cart of cables is wired by what is printed on the box. Colour-coded
> cables help too: one colour for the capture cable, because nothing else
> belongs in ether7.

---

## Reference

### Troubleshooting

| Problem | Fix |
|---|---|
| Step 3: the router is not in Neighbors | Check the cable is in ether2 (not ether1) and the router's lights are on. Wait 1 more minute and click **Refresh** |
| Step 3: "wrong username or password" | Use the sticker password. If it was changed and lost, reset the router with its reset button as the user manual shows |
| Step 4: the version did not change | The .npk was for another architecture. Download the **ARM64** main package and repeat step 4 |
| Step 6: "This router ... has no port ..., so it is not rsw-01" | WinBox is connected to a different MikroTik, such as one on your home network. Nothing was changed. Connect to the RB5009 (step 3, part 3) and upload the scripts there |
| Step 3: you clicked **Remove Configuration** | Nothing is broken, but the router has no address or settings now. In **Neighbors**, connect by its **MAC Address** (password: the one you set, else the sticker one, else empty). Do the "Router used before?" reset in step 3, connect again and click **OK** this time |
| Step 6: "No bridge named 'bridge'" | The router is not on the factory default configuration (**Remove Configuration** was clicked, or it was set up by hand). Do the "Router used before?" reset in step 3 |
| Step 6: WinBox disconnects | You connected by IP address. In Neighbors, connect again by **MAC Address** and run step 6 again: it is safe to repeat |
| Step 6: the name came out as rsw-01, but it is a demo device | The velaName line was skipped. Run it, then run the setup script again: the name and address change to px-rsw-01 and 10.44.0.101 |
| Step 6: "velaName must be rsw-01 ..." | The name has a typing mistake. Nothing was changed. Run the velaName line again exactly as shown, then the setup script |
| Step 6 or 7 stops at a line ending in **in:** | This RouterOS does not know a port mirror setting. Press **Enter** until the script goes on, then check step 4 was done and run step 6 again |
| Step 6: a NOTE about the mirror | This router's switch chip did not take the mirror settings, or mirrors one port only. Set port mirroring by hand for that model (Switch chip features, below) |
| Check: "ether8 is not mirrored to ether7" | rsw-01 was provisioned before the second switch was added to its mirror. Run step 6 again: it is safe to repeat and changes nothing else |
| Check: "School guard is damaged" | Something changed ether6 after the guard was turned on (a lab profile, for example). Turn it on again: [classroom Wi-Fi](classroom-wifi.md#step-9-turn-on-the-school-guard) |
| Check: "The router has other addresses" | The factory address is still there. Run step 6 again |
| Check: "DHCP hands out the gateway" | Run step 6 again. Devices that already took a lease: unplug and replug their cables |
| After setup, WinBox by IP fails | Use 10.44.0.1 (px-rsw-01: 10.44.0.101), not 192.168.88.1, and check adm-01's Ethernet shows 10.44.0.51 (px-adm-01: 10.44.0.151) |

### Several ports into one capture port

ether6, ether8 and sfp-sfpplus1 (with srv-01's 1 Gbit/s module) are each
gigabit ports, and so is ether7. When two are busy at once (two speed tests at full rate, for example) their copies add
up to more than ether7 can carry, and the switch drops the extra copies.
The traffic itself is never slowed; only the sensor misses part of it,
and Vela's capture counters show the gap. Everyday lab traffic is far
below that.

### Why the internet port is off

A Vela range is a closed network (hard rule 1). Leaving ether1 empty is
the rule; switching it off makes the rule hold even if someone plugs a
cable into it. RouterOS updates come through adm-01 as in step 4, never
through ether1.

### Why DHCP hands out no gateway and no DNS

A gateway tells a device "send internet traffic here"; a lab has no
internet, and a gateway would make the lab look like a way out. Devices
that need a fixed address set their own (every provisioned device does);
DHCP is only for guests and student workstations, which keep their own
internet on another network.

### Updating rsw-01 later

On adm-01, on the update network, download the newest ARM64 main package
(step 2), then repeat steps 3 to 4 and run the check script. Settings
stay as they are.

### Authorization

rsw-01 makes a network the organization controls. Never connect any port
to a school or district wall jack, switch or Wi-Fi.

### Official links

- RB5009UPr+S+IN: https://mikrotik.com/product/rb5009upr_s_in
- RB5009UPr+S+IN user manual: https://help.mikrotik.com/docs/spaces/UM/pages/141197359/RB5009UPr+S+IN
- RouterOS and WinBox downloads: https://mikrotik.com/download
- WinBox: https://mikrotik.com/download/winbox
- RouterOS upgrading and installation: https://help.mikrotik.com/docs/spaces/ROS/pages/328142/Upgrading+and+installation
- Switch chip features (port mirroring): https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features
- DHCP server: https://help.mikrotik.com/docs/spaces/ROS/pages/24805500/DHCP
- RouterOS scripting: https://help.mikrotik.com/docs/spaces/ROS/pages/47579229/Scripting
- Configuration export: https://help.mikrotik.com/docs/spaces/ROS/pages/328155/Configuration+Management
- GitHub API, repository contents: https://docs.github.com/rest/repos/contents
