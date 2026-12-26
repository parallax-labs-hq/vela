# Provision ap-01: a MikroTik access point

This guide builds **ap-01**, the access point that gives a Vela range
its lab Wi-Fi. It is built **once** as a plain access point: one lab
network name (SSID) **vela-lab**, no internet, no DHCP server of its own,
and Wi-Fi clients kept apart from each other. Allow about 30 minutes.

> **First run.** These scripts have not yet run on a real cAP ax. If what
> you see differs from a "You should see" line, report it.

> **Approvals first.** A lab Wi-Fi network in a school needs school IT's
> written approval for the network name, channel and power before it is
> switched on in a classroom. See
> [Add classroom Wi-Fi to a range](classroom-wifi.md), "Before you
> start: approvals". You can provision ap-01 before then; keep it on the
> bench until the approval arrives.

Two RouterOS scripts do the work.

| Script | What it does |
|---|---|
| [scripts/routeros/ap-setup.rsc](../../scripts/routeros/ap-setup.rsc) | Names the access point, bridges its cable port and its 5 GHz radio, gives it 10.44.0.3 with no gateway, sets the SSID vela-lab with WPA2/WPA3 and client isolation, switches the 2.4 GHz radio off and turns off unused services. Safe to run again. |
| [scripts/routeros/ap-check.rsc](../../scripts/routeros/ap-check.rsc) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |

**What ap-01 ends up with**

| Item | Value |
|---|---|
| Name | ap-01 (px-ap-01 for a demo device) |
| Lab address | **10.44.0.3**/24 on the bridge (px: 10.44.0.103), no gateway, no DHCP client |
| Bridge | ether1 (cable to rsw-01 port 6, powered by it) and wifi1 |
| Wi-Fi | wifi1 (5 GHz): SSID **vela-lab**, WPA2-PSK and WPA3-PSK with the class key, **client isolation** on; wifi2 (2.4 GHz) off |
| DHCP | None on ap-01: rsw-01 hands every Wi-Fi client an address with no gateway and no DNS |
| Management | WinBox and ssh only; answers no DNS lookups |
| RouterOS | Current stable release with the wifi-qcom package, firmware to match |

<details>
<summary><b>Choosing the hardware.</b> We use a MikroTik cAP ax; any access point that can run as a plain bridge with client isolation works.</summary>

We use a MikroTik [cAP ax](https://mikrotik.com/product/cap_ax): a
ceiling or wall access point with 2.4 and 5 GHz Wi-Fi 6 radios, powered
over its Ethernet cable (PoE) from rsw-01 port 6. Any access point works
if it can run as a **plain bridge** (no router, no DHCP server, no
internet), turn on **client isolation**, and take a fixed management
address. These scripts are MikroTik RouterOS 7; on another brand, set the
values in "What ap-01 ends up with" in its admin page.

</details>

<details>
<summary><b>Choosing names.</b> ap-01 is always 10.44.0.3; a demo device is px-ap-01 at 10.44.0.103.</summary>

Access points use .3 ([Range builds, section 2](../range-builds.md#2-lab-addresses)).
A demo access point that shares a network with participant devices is
px-ap-01 at 10.44.0.103. Tell the setup script the name before you run it
(step 6); the check script reads it from the access point. The SSID stays vela-lab on both.

</details>

<details>
<summary><b>Before you start.</b> rsw-01 and adm-01 provisioned, the update network for adm-01, the password sticker, a class Wi-Fi key.</summary>

- **rsw-01,** provisioned with [Provision rsw-01](provision-rsw-01.md):
  its port 6 powers ap-01.
- **adm-01,** provisioned with [Provision adm-01](provision-adm-01.md),
  which installs WinBox.
- **An update network** for adm-01 only, to download RouterOS and the
  scripts. ap-01 itself never goes online.
- **Two Ethernet cables** (Cat 6): adm-01 to rsw-01, and ap-01 to rsw-01.
- **The password sticker** on ap-01.
- **A class Wi-Fi key** of 16 or more characters. Record it with the
  range's records. Never put it in a file, a repository or a screenshot.

</details>

---

## Get the files

### Step 1. Download the scripts on adm-01

On adm-01, joined to the update network, open **PowerShell** and run:

```
cd $env:USERPROFILE\Downloads
```

```
foreach ($s in "ap-setup.rsc","ap-check.rsc") { Invoke-WebRequest "https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts/routeros/$s" -Headers @{ Accept = "application/vnd.github.raw" } -OutFile $s }
```

**You should see:** both files listed when you run dir ap-*.

### Step 2. Download RouterOS for ap-01

1. In Brave on adm-01, open https://mikrotik.com/download.
2. In the **RouterOS** table, find the **ARM64** row (the cAP ax is an
   ARM64 device) and the **Stable** column.
3. Click **Main package** to download routeros-7.x.x-arm64.npk.
4. In the same row and column, click **Extra packages** to download the
   zip, open it, and copy **wifi-qcom-7.x.x-arm64.npk** (the same version)
   to Downloads. The cAP ax needs it for its Wi-Fi.

**You should see:** two files in Downloads, one starting **routeros-7**
and one starting **wifi-qcom-7**, both ending **-arm64.npk** with the
same version.

## Set up ap-01

### Step 3. Connect ap-01 and reset it

1. Plug rsw-01 into power. Cable adm-01's lab port to rsw-01 **port 2**.
   First time adm-01 goes on a lab cable? Nothing on adm-01 changes:
   its lab address is already saved.
2. Cable ap-01's Ethernet port to rsw-01 **port 6**. rsw-01 powers ap-01
   through the cable. Wait 2 minutes, until ap-01's light stays on.
3. On adm-01, open **WinBox** and click **Neighbors**. In the row for the
   cAP ax (Identity **MikroTik**, Board **cAP ax**), click its **MAC
   Address**, not its IP address.
4. **Login:** admin. **Password:** the one on ap-01's sticker. Click
   **Connect**. If a **RouterOS Default Configuration** window opens, click
   **OK**: the next part clears the settings. If it asks, set a new admin
   password and record it.
5. Click **New Terminal** and run:

```
/system reset-configuration no-defaults=yes skip-backup=yes
```

   Type **y**. ap-01 restarts with no settings at all (no factory Wi-Fi,
   no 192.168.88.1). Wait 2 minutes, then connect again by MAC address as
   in parts 3 and 4.

**You should see:** the WinBox window for ap-01, identity **MikroTik**.

### Step 4. Update RouterOS and the firmware

1. Click **Files**. Drag **both** .npk files from Downloads into the Files
   window and wait for both uploads to finish.
2. In **New Terminal**, run:

```
/system reboot
```

   Type **y**. ap-01 installs both while it restarts (about 3 minutes).
   Connect again by MAC address.
3. Update the firmware to match:

```
/system routerboard upgrade
```

   Type **y**, then:

```
/system reboot
```

   Type **y**, wait 2 minutes and connect again.

**You should see:** /system package print lists **routeros** and
**wifi-qcom** with the release you downloaded.

### Step 5. Upload the scripts

Click **Files**. Drag **ap-setup.rsc** and **ap-check.rsc** from Downloads
into the Files window.

**You should see:** both files in the Files list.

### Step 6. Run the setup script

In **New Terminal**, for a demo device only, first run:

```
:global velaName "px-ap-01"
```

Then type the class Wi-Fi key, replacing THE-CLASS-WIFI-KEY with it (keep
the quotes):

```
:global velaWifiKey "THE-CLASS-WIFI-KEY"
```

Then run the setup script:

```
/import file-name=ap-setup.rsc
```

**You should see:** six sections, "== 1/6" to "== 6/6", each with OK
lines, then **Done. ap-01 is provisioned.** The prompt changes to
[admin@ap-01] >.

<details>
<summary><b>What the script sets, and where to see it in WinBox.</b> Every setting, for review or an access point where scripts are not allowed.</summary>

| Script step | Where in WinBox | Value |
|---|---|---|
| 1. Name | System → Identity | ap-01 |
| 2. Bridge | Bridge → Bridge; Bridge → Ports | bridge (Auto MAC off) with ether1 and wifi1; no DHCP server |
| 3. Lab address | IP → Addresses; IP → DHCP Client; IP → Routes | 10.44.0.3/24 on bridge and nothing else; no DHCP client; no default route |
| 4. Wi-Fi | WiFi → wifi1 → Configuration, Security, Datapath | Mode **ap**, SSID **vela-lab**, Country **United States**; Authentication Types **WPA2 PSK** and **WPA3 PSK**, Passphrase the class key; Client Isolation **on**; wifi1 enabled. wifi2 disabled |
| 5. Management | IP → Services; IP → DNS; System → Clock | telnet, ftp, www, www-ssl, api, api-ssl disabled; Allow Remote Requests off; time zone America/Los_Angeles |
| 6. Key | System → Scripts → Environment | velaWifiKey removed |

</details>

### Step 7. Set the channel and power, then check

1. In WinBox, open **WiFi → wifi1 → Channel**. Set **Frequency** to the
   5 GHz channel school IT approved, then **OK**. If school IT named a
   transmit power, set it on the **Configuration** tab, **Tx Power**
   field. On the bench before approval, leave the channel on automatic.
2. In **New Terminal**:

```
/import file-name=ap-check.rsc
```

**You should see:** PASS lines and a last line starting with **READY**.

### Step 8. Save a copy of the settings

```
/export file=ap-01-provisioned
```

It saves the settings as ap-01-provisioned.rsc in **Files** (MikroTik
hides the Wi-Fi key in exports). Drag it to adm-01's Downloads and keep it
with the range's records.

ap-01 is ready. Unplug it from rsw-01 to put it away; it keeps every
setting. Run the check script whenever it joins a range.

> **px Hack: Switch the radio off between classes.** An access point
> that is only needed during a lab doesn't need to broadcast all week.
> Unplug ap-01's cable from rsw-01 port 6 after class: no power, no
> signal, nothing for anyone to find. It comes back in two minutes with
> every setting when you plug it in again.

---

## Reference

### Troubleshooting

| Problem | Fix |
|---|---|
| Step 3: ap-01 is not in Neighbors | Check ap-01's cable is in rsw-01 port 6 and its light is on. rsw-01 must be provisioned (port 6 PoE on). Click **Refresh** |
| Step 4: no wifi-qcom in the package list | Upload wifi-qcom-...-arm64.npk of the **same version** as RouterOS and reboot again |
| Step 6: "Type the class Wi-Fi key first" | Run the :global velaWifiKey line, then the import again. The key needs 16 or more characters |
| Step 6: "No wifi1 interface" | The wifi-qcom package is missing (step 4), or this is not a cAP ax |
| Check: "A DHCP server is on" | Run step 6 again. Two DHCP servers on one lab hand out conflicting answers |
| Check: "Could not read wifi1's settings" | Open WiFi → wifi1 in WinBox and compare with the table in step 6 |
| Workstations can see each other on the lab Wi-Fi | Client isolation is off: run step 6 again |

### Why ap-01 has no DHCP server and no gateway

rsw-01 hands out every lab address (with no gateway and no DNS), so a
student workstation's internet and name lookups stay on its school
Ethernet. One DHCP server per network is the rule; a second would hand
out conflicting answers.

### Updating ap-01 later

On adm-01, on the update network, download the newest ARM64 main package
**and** the matching wifi-qcom package (step 2), then repeat steps 3
(parts 1 to 4 only, no reset) and 4, and run the check script.

### Authorization

ap-01 broadcasts a network the organization controls. Switch it on in a
school only with school IT's written approval of its name, channel and
power ([classroom-use.md](../classroom-use.md)). Never connect it to a
school or district network.

### Official links

- cAP ax: https://mikrotik.com/product/cap_ax
- cAP ax user manual: https://help.mikrotik.com/docs/spaces/UM/pages/183369729/cAP+ax
- RouterOS and WinBox downloads: https://mikrotik.com/download
- WinBox: https://mikrotik.com/download/winbox
- RouterOS WiFi (wifi-qcom): https://help.mikrotik.com/docs/spaces/ROS/pages/224559120/WiFi
- RouterOS upgrading and installation: https://help.mikrotik.com/docs/spaces/ROS/pages/328142/Upgrading+and+installation
- RouterOS scripting: https://help.mikrotik.com/docs/spaces/ROS/pages/47579229/Scripting
