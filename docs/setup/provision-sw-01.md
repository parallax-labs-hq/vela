# Provision sw-01: the second switch

This guide builds **sw-01**, the range's second switch. It plugs into
rsw-01's **ether8** and gives the team seat, the extra endpoints and the
practice target their own ports, so a range has room to grow. It is
built **once** as a plain switch: every port in one network, the lab
address 10.44.0.2, and nothing that routes, hands out addresses or
leads out of the lab. Labs that split the network into zones add their
settings on top and put it back afterwards. Allow about 30 minutes.

> **Device names.** Every Vela device is named for its role, such as sw-01, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-sw-01 is 10.44.0.102. On the device, run this line once, just before the
> setup script in step 6. The scripts do the rest.
>
> ```
> :global velaName "px-sw-01"
> ```

Two RouterOS scripts do the work. RouterOS scripts end in .rsc; you upload
them to sw-01 and run them there.

| Script | What it does |
|---|---|
| [scripts/routeros/sw-setup.rsc](../../scripts/routeros/sw-setup.rsc) | Names the switch, puts every port (the factory internet port too) in one bridge, moves it off its factory range to 10.44.0.2, removes the factory DHCP server, DHCP client and NAT, labels every port and turns off unused services. Safe to run again. |
| [scripts/routeros/sw-check.rsc](../../scripts/routeros/sw-check.rsc) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |

**What sw-01 ends up with**

| Item | Value |
|---|---|
| Name | sw-01 |
| Lab address | **10.44.0.2**/24 on the bridge; the factory 192.168.88.1 is gone |
| Ports | All five ports and the SFP cage in one bridge; see the port map below |
| DHCP | **No DHCP server** (rsw-01 is the lab's only one) and no DHCP client |
| Routing | None: no NAT, no default route; answers no DNS lookups |
| PoE out (ether5) | Off |
| Management | WinBox and ssh only; telnet, FTP, web and API off |
| RouterOS | Current stable release, firmware to match |

**Port map** (the script writes these labels on the ports)

| Port | Device | Notes |
|---|---|---|
| ether1 | **Uplink** to rsw-01 ether8 | The factory internet port, now a plain switch port |
| ether2 | ops-01, the team seat | |
| ether3 | ep-02, endpoint | |
| ether4 | ep-03, endpoint, or sen-RT1 when a lab uses it | |
| ether5 | ep-10, practice target | PoE out switched off |
| sfp1 | Spare | |

Traffic between two devices on sw-01 stays inside sw-01: it never crosses
the uplink, so the sensor (which copies rsw-01's ether8) does not see it.
That blind spot is real network behavior, and some labs use it on purpose.

<details>
<summary><b>Choosing the hardware.</b> We use a MikroTik hEX S; any managed switch with 5 ports, VLAN support and a management address works.</summary>

We use a MikroTik hEX S: five gigabit ports, an SFP cage and a switch chip
that passes traffic between its ports in hardware. Both models work with
this guide: the [hEX S (2025)](https://mikrotik.com/product/hex_s_2025)
(E60iUGS) and the earlier [hEX S](https://mikrotik.com/product/hex_s)
(RB760iGS). It is sold as a small router; this guide turns it into a plain
switch. Any managed switch works
if it has at least 5 ports, a management address you can set, and 802.1Q
VLANs (labs that split the network into zones use them). A larger switch
with more ports, such as a MikroTik CRS326-24G-2S+RM, takes the same role
and address later. These scripts are MikroTik RouterOS 7; on another
brand, set the values in "What sw-01 ends up with" in its admin page.

</details>

<details>
<summary><b>Choosing names.</b> sw-01 is always 10.44.0.2.</summary>

The first switch is always .2
([Range builds, section 2](../range-builds.md#2-lab-addresses)).

</details>

<details>
<summary><b>Before you start.</b> adm-01 provisioned, a temporary update network, one Ethernet cable, the password sticker.</summary>

- **adm-01,** provisioned with [Provision adm-01](provision-adm-01.md),
  which installs WinBox.
- **An update network** for adm-01 only, to download RouterOS and the
  scripts ([Getting software into a closed lab](../closed-lab-updates.md),
  option C: firmware through adm-01). sw-01 itself never goes online.
- **One Ethernet cable** (Cat 6, 1 to 2 m).
- **The password sticker** on the bottom of sw-01, if it has one. A hEX S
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
foreach ($s in "sw-setup.rsc","sw-check.rsc") { Invoke-WebRequest "https://parallax-labs.org/get/$s" -UseBasicParsing -OutFile $s }
```

The second line downloads the newest version of both scripts from Parallax Labs.

**You should see:** both files listed when you run dir sw-*.

### Step 2. Download RouterOS for sw-01

1. Turn sw-01 over and read the model on its sticker. It decides which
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

## Set up sw-01

### Step 3. Connect adm-01 to sw-01

1. Plug sw-01 into its power supply. Wait 1 minute.
2. Plug the Ethernet cable into adm-01's lab port and into sw-01
   **ether2**. Leave every other port empty for now.
   First time adm-01 goes on a lab cable? Nothing on adm-01 changes:
   its lab address is already saved.
3. On adm-01, open **WinBox** and click the **Neighbors** tab. In the row
   for the switch, click its **MAC Address** (six pairs of letters and
   numbers, such as 00:00:5E:00:53:02), not its IP address. Connecting by
   MAC address keeps WinBox connected while the switch's address changes.
4. **Login:** admin. **Password:** the one on the sticker (empty on a
   hEX S with no sticker). Click **Connect**.
5. A **RouterOS Default Configuration** window opens. Click **OK**, not
   **Remove Configuration**. The setup script needs the default
   configuration and turns it into the lab setup itself. (No window? The
   switch was opened before: go on.)
6. If it asks, set a new admin password and record it.

**You should see:** the WinBox window for the switch. The title bar shows
its identity, **MikroTik** on a new device.

<details>
<summary><b>Device used before?</b> Reset it to the factory default configuration first.</summary>

The setup script starts from MikroTik's default configuration. If sw-01
was used before (for example as a home router, or in an earlier lab),
reset it: click **New Terminal**, run the line below, type **y**, and
wait 2 minutes.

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

   Type **y**. sw-01 installs the update while it restarts (about 3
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

Click **Files**. Drag **sw-setup.rsc** and **sw-check.rsc** from
Downloads into the Files window.

**You should see:** both files in the Files list.

### Step 6. Run the setup script

In **New Terminal**, run:

```
/import file-name=sw-setup.rsc
```

**You should see:** seven sections, "== 1/7" to "== 7/7", each with OK
lines, then **Done. sw-01 is provisioned at 10.44.0.2.** The terminal
prompt changes to [admin@sw-01] >. If WinBox disconnects while ether1
joins the bridge, connect again by MAC address and run the line again:
it is safe to repeat.

<details>
<summary><b>What the script sets, and where to see it in WinBox.</b> Every setting, for review or a switch where scripts are not allowed.</summary>

| Script step | Where in WinBox | Value |
|---|---|---|
| 1. Name | System → Identity | sw-01 |
| 2. Ports | Bridge → Ports; Bridge → Bridge → VLAN; Interfaces → Ethernet → Comment; Interfaces → Interface List | ether1 to ether5 and sfp1 in **bridge**, Hardware Offload on; **VLAN Filtering** off; ether1 removed from the WAN list; each port labelled as in the port map |
| 3. Lab address | IP → Addresses | 10.44.0.2/24 on bridge, network 10.44.0.0; nothing else |
| 4. DHCP | IP → DHCP Server; IP → Pool; IP → DHCP Client | No DHCP server, no DHCP network, no pool default-dhcp; no DHCP client |
| 5. Routing and DNS | IP → Firewall → NAT; IP → Routes; IP → DNS | No NAT rules; no default route; **Allow Remote Requests** off; the factory router.lan entry removed |
| 6. PoE | Interfaces → ether5 → PoE | **PoE Out:** off |
| 7. Services | IP → Services | telnet, ftp, www, www-ssl, api, api-ssl disabled; ssh and winbox enabled |
| 7. Clock | System → Clock | Time zone autodetect off; time zone America/Los_Angeles |

The factory firewall rules stay: they protect the switch itself and let
everything on the bridge manage it.

</details>

### Step 7. Run the check script

In **New Terminal**, run:

```
/import file-name=sw-check.rsc
```

**You should see:** PASS lines and a last line starting with **READY**.
One WARN is expected until sw-01 joins the bench: **Uplink (ether1) not
connected**. A WARN about firmware means step 4, part 3 was skipped.

On a hEX S (2025) you also see a NOTE that the uplink goes through the
processor. That is how this model is built: there is nothing to fix.

### Step 8. Save a copy of the settings

In **New Terminal**, run:

```
/export file=sw-01-provisioned
```

It saves the settings (without passwords) as sw-01-provisioned.rsc in
**Files**. Drag it from the Files window to adm-01's Downloads and keep it
with the range's records. Labs that change sw-01 end by putting these
settings back (Reference, below).

## Join the range

1. Cable sw-01 **ether1** to rsw-01 **ether8**.
2. Move adm-01's cable back to rsw-01 **ether2**.
3. Cable the devices as in the port map. Each provisioned device already
   has its fixed lab address, so nothing else changes.
4. On adm-01, open WinBox, type **10.44.0.2** in **Connect To**, log in,
   and run the check again in **New Terminal**:

```
/import file-name=sw-check.rsc
```

**You should see:** **READY**, now with **rsw-01 (10.44.0.1) answers
through the uplink**.

rsw-01 copies everything that crosses ether8 to the sensor's capture
port, so Vela sees sw-01's devices talking to the rest of the range
([Provision rsw-01](provision-rsw-01.md), step 6, mirror). Run
rsw-check on rsw-01 once: its line **ether8 (sw-01 uplink) is mirrored to
ether7** should read PASS.

> **px Hack: Label both ends of the uplink.** Put "sw-01 UPLINK" on the
> cable at sw-01 ether1 and at rsw-01 ether8, and label sw-01's ports
> with the port map. The uplink is the one cable that takes four devices
> off the network when it is pulled, so make it the one nobody borrows.

---

## Reference

### Troubleshooting

| Problem | Fix |
|---|---|
| Step 3: the switch is not in Neighbors | Check the cable is in ether2 and the lights are on. Wait 1 more minute and click **Refresh** |
| Step 3: "wrong username or password" | Use the sticker password, or an empty password on a hEX S with no password sticker. If it was changed and lost, reset it with its reset button as the user manual shows |
| Step 4: the version did not change | The file was for the other model. In **New Terminal** on sw-01, run /system resource print and read **architecture-name**: arm or mmips. Download that Main package (step 2) and repeat step 4 |
| Step 3: you clicked **Remove Configuration** | Nothing is broken, but the switch has no address or settings now. In **Neighbors**, connect by its **MAC Address** (password: the one you set, else the sticker one, else empty). Do the "Device used before?" reset in step 3, connect again and click **OK** this time |
| Step 6: "No bridge named 'bridge'" | The switch is not on the factory default configuration (**Remove Configuration** was clicked, or it was set up by hand). Do the "Device used before?" reset in step 3 |
| Step 6: WinBox disconnects | Connect again by **MAC Address** in Neighbors and run step 6 again: it is safe to repeat |
| Check: "sw-01 runs a DHCP server" | Run step 6 again. Two DHCP servers on one network hand out clashing addresses |
| Check: "VLAN filtering is on" | A lab's settings are still on sw-01. Put the provisioned settings back (below) |
| After joining: devices on sw-01 can't reach rsw-01 | The uplink is not in ether1, or not in rsw-01 ether8. Run sw-check: the uplink line names the problem |

### Putting the provisioned settings back after a lab

Labs that change sw-01 (zones, VLANs, a lab user) end by restoring
**sw-01-provisioned.rsc**. The simplest way, which also clears anything
the lab added: in **New Terminal**, run

```
/system reset-configuration no-defaults=yes skip-backup=yes run-after-reset=sw-01-provisioned.rsc
```

Type **y**. sw-01 restarts with no settings and then loads the saved file.
Wait 2 minutes, connect by MAC address (the admin password is empty
until you set it again: the export holds no passwords), set the admin
password, and run the check script. Or reset to factory defaults as in
step 3 and run steps 6 and 7 again: the result is the same.

### Why sw-01 has no DHCP server and no routing

rsw-01 is the range's router: the gateway address, the DHCP server and
the firewall all live there. A switch passes frames along; a second DHCP
server on the same network would answer devices first half the time and
hand out the wrong addresses. Keeping sw-01 a plain switch also keeps
the lab closed: it has no internet port, no default route and no NAT.

### Updating sw-01 later

On adm-01, on the update network, download the newest Main package for
your model (step 2), then repeat step 4 (connect to 10.44.0.2 or by MAC address)
and run the check script. Settings stay as they are.

### Authorization

sw-01 is part of a network the organization controls. Never connect any
port to a school or district wall jack, switch or Wi-Fi.

### Official links

- hEX S (2025), E60iUGS: https://mikrotik.com/product/hex_s_2025
- hEX S, RB760iGS: https://mikrotik.com/product/hex_s
- RouterOS and WinBox downloads: https://mikrotik.com/download
- WinBox: https://mikrotik.com/download/winbox
- RouterOS upgrading and installation: https://help.mikrotik.com/docs/spaces/ROS/pages/328142/Upgrading+and+installation
- Switch chip features: https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features
- RouterOS scripting: https://help.mikrotik.com/docs/spaces/ROS/pages/47579229/Scripting
- Configuration export and reset: https://help.mikrotik.com/docs/spaces/ROS/pages/328155/Configuration+Management
