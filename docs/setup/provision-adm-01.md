# Provision adm-01: a Windows 11 admin console

This guide turns a Windows 11 laptop into **adm-01**, the admin console an
administrator runs every Vela lab from. adm-01 is **never watched**: it
controls the lab, so it stays outside what analysts investigate, as in a
real SOC ([why](reference-range.md#why-adm-01-is-never-the-watched-endpoint)).
Windows 11 **Home** is enough; every step also works on Pro. Allow about
two hours, most of it waiting for updates.

Two scripts do most of the work, and a third checks the backup USB:

| Script | What it does |
|---|---|
| [scripts/adm-setup.ps1](../../scripts/adm-setup.ps1) | Names the PC, creates the local administrator account, sets the lab address, keeps the lab network Private, sets the firewall and power, and installs the apps. Safe to run again. |
| [scripts/adm-check.ps1](../../scripts/adm-check.ps1) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |
| [scripts/adm-usb-check.ps1](../../scripts/adm-usb-check.ps1) | Changes nothing. Checks the admin console's [backup and extras USB](provision-adm-01.md#the-admin-consoles-backup-and-extras-usb) and ends with READY or NOT READY. |

**What adm-01 ends up with**

| Item | Value |
|---|---|
| Computer name | adm-01 (px-adm-01 for a demo device) |
| Account | Local administrator account **labadmin** (no Microsoft account) |
| Lab adapter | Wired Ethernet, IPv4 **10.44.0.51** (px: 10.44.0.151), subnet mask 255.255.255.0, no gateway, no DNS |
| Lab network profile | Private |
| Wi-Fi | Setup, downloads and updates over the update network; stays set up beside the lab port, and is off while a lab runs |
| Windows Firewall | On for Domain, Private and Public; inbound blocked by default; three narrow lab rules |
| Lid and sleep | Plugged in: closing the lid does nothing, never sleeps |
| Tools | Brave (the standard browser in these guides), Microsoft Edge (built in), OpenSSH client (built in), WinBox, Wireshark |

<details>
<summary><b>Choosing the hardware.</b> We use a Dell laptop (Core i7-9750H, 16 GB); any Windows 11 laptop with a wired port works.</summary>

We use a Dell laptop with an Intel Core i7-9750H and 16 GB of memory.
Any laptop or desktop PC that runs Windows 11 and has a wired Ethernet
port works; a USB Ethernet adapter counts. 8 GB of memory is enough for a
browser, ssh and WinBox. adm-01 is a [PC](../pi-kit.md#pc) in lab device
tables.

</details>

<details>
<summary><b>Choosing names.</b> Role name adm-01; a demo device adds px and 100 to its address.</summary>

This guide uses the role name adm-01 and its lab address 10.44.0.51.
Admin consoles take .51 to .59 (adm-02 is 10.44.0.52), as in
[All labs, section 2](../range-builds.md). A demo or model device that shares a
network with participant devices adds the prefix px and 100 to its
address, so px-adm-01 is 10.44.0.151, as in
[the Capitolium range guide, "Choosing names"](capitolium-range.md). Use the prefixed name and
address everywhere this guide shows the plain ones, and pass the name to
both scripts (for example -Name px-adm-01): they work out the address
from it.

</details>

<details>
<summary><b>Before you start.</b> A temporary update network, the laptop's power supply, and the lab cable unplugged.</summary>

- **An update network:** any internet connection the organization controls
  that is not the lab and not a school or district network, such as a
  home or office network, by cable or Wi-Fi ([option A](../closed-lab-updates.md)). adm-01 joins it over
  Wi-Fi.
- **The laptop's power supply,** plugged in for the whole guide.
- **No Ethernet cable** in adm-01. The lab cable goes in later, when the
  first lab device is ready ([Join the lab](#join-the-lab-later)).
- A place to record the account password and security answers (the
  organization's password manager or sealed record).

</details>

---

## Set up Windows

### Step 1. Run Windows setup and create the account

Start from a new PC or a reset one (**Settings → System → Recovery →
Reset this PC → Remove everything**). Keep Ethernet unplugged. Windows
setup needs internet, so join the update network over Wi-Fi when it asks.

1. **Is this the right country or region?** Choose **United States**
   (or the organization's country). Click **Yes**.
2. **Is this the right keyboard layout or input method?** Choose **US**
   (or the organization's layout). Click **Yes**.
3. **Want to add a second keyboard layout?** Click **Skip**.
4. **Let's connect you to a network.** Choose the update network, type
   its password and click **Next**. Setup may download updates and
   restart.
5. **Let's name your device** (only some versions ask). Type **adm-01**.
   Click **Next**.
6. Create the account. The screens differ by edition:
   - **Windows 11 Pro:** at **How would you like to set up this device?**
     choose **Set up for work or school** and click **Next**. On the
     sign-in screen click **Sign-in options**, then **Domain join
     instead**. At **Who's going to use this device?** type **labadmin**
     and click **Next**. Type a strong password twice, then choose and
     answer three security questions. Record the password and answers.
   - **Windows 11 Home** (or Pro without **Domain join instead**): sign in
     with a Microsoft account the organization controls and set a PIN when
     asked. The setup script (step 5) creates the local administrator
     account **labadmin**, and step 6 removes the Microsoft account.
7. **Choose privacy settings for your device.** Set every item to **No**
   (Location, Find my device, Inking and typing, Tailored experiences,
   Advertising ID) and **Diagnostic data** to **Required only**. Click
   **Accept**.
8. Any other screen that offers an extra service (restore from another PC,
   phone link, OneDrive backup, Microsoft 365, Game Pass): choose
   **Skip**, **No**, **Not now** or **Decline**.

**You should see:** the Windows desktop.

<details>
<summary><b>Why not skip the internet requirement?</b> Microsoft has closed the shortcuts; the steps above are the reliable routes.</summary>

Windows 11 setup requires internet and, on Home, a Microsoft account.
Older shortcuts that skipped this from a command window (Shift+F10 with
oobe\bypassnro, the BypassNRO registry value or start ms-cxh:localonly)
no longer work on current Windows 11 releases, and Microsoft has not
documented them, so this guide does not rely on them. Signing in once
with an organization-controlled Microsoft account and then moving to a
local administrator account is the route that works on every edition.
Microsoft's account options are described in
[Manage user accounts in Windows](https://support.microsoft.com/windows/manage-user-accounts-in-windows-104dc19f-6430-4b49-6a2b-e4dbd1dcdf32).

</details>

### Step 2. Join the update network

1. Plug in the laptop's power supply.
2. Open **Settings → Network & internet → Wi-Fi**. Turn **Wi-Fi** **On**.
3. Click **Show available networks** and choose the update network.
   Clear the **Connect automatically** box, click **Connect** and type its
   password.
4. If Windows asks whether to make the PC discoverable, click **No**.

If setup already joined the update network, check it is listed and go on.

**You should see:** the update network listed as **Connected, secured**.

### Step 3. Install every update

1. Open **Settings → Windows Update → Advanced options** and set:
   - **Receive updates for other Microsoft products:** On
   - **Get me up to date:** Off
   - **Download updates over metered connections:** On (so updates still download if the
     update network is marked as metered)
   - **Notify me when a restart is required to finish updating:** On
   - **Active hours:** Manually, **7:00 AM** to **7:00 PM**
2. Go back to **Windows Update**. Set **Get the latest updates as soon as
   they're available** to **Off**.
3. Click **Check for updates**, then **Download & install all**. When it
   asks, click **Restart now**.
4. After the restart, open **Settings → Windows Update → Advanced options
   → Optional updates**. Open **Driver updates**, tick every item and
   click **Download & install**. Restart if asked.
5. Repeat **Check for updates** until the page says **You're up to date**.
6. Install the PC maker's update app from the maker's own support site and
   install every BIOS, firmware and driver update it offers: for a Dell,
   **Dell Command | Update**
   (https://www.dell.com/support/kbdoc/000177325/dell-command-update);
   for an HP, **HP Support Assistant** (https://support.hp.com/drivers);
   for a Lenovo, **Lenovo System Update** (https://pcsupport.lenovo.com).
   Keep the power supply plugged in during BIOS updates.
7. Open **Microsoft Store**, click **Downloads** (bottom left), then **Get
   updates**. This also updates **App Installer**, which provides winget,
   the Windows package manager the setup script uses.

**You should see:** **You're up to date** on the Windows Update page, and
no updates left in the maker's app.

### Step 4. Get the scripts

Still on the update network, open **PowerShell** (Start, type
PowerShell, click **Windows PowerShell**) and run these two lines:

```
cd $env:USERPROFILE\Downloads
```

```
foreach ($s in "adm-setup.ps1","adm-check.ps1","adm-usb-check.ps1") { Invoke-WebRequest "https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts/$s`?ref=main&nocache=$(Get-Random)" -Headers @{ Accept = "application/vnd.github.raw"; "Cache-Control" = "no-cache" } -UseBasicParsing -OutFile $s; Unblock-File $s }; Select-String -Path adm-*.ps1 -Pattern '^\$VelaVersion'
```

The first line moves to the Downloads folder. The second downloads the
scripts from the official Vela repository through GitHub's API, asking
every cache on the way (including Windows' own) for a fresh copy, marks
them as trusted local files, and prints the version of each. Run it again
whenever this guide says a script changed, or before running a script you
downloaded on an earlier day. If the repository is already cloned on this
PC, the same files are in its scripts folder.

**You should see:** three lines ending in the same version, such as
adm-setup.ps1:...:$VelaVersion = "2026-12-22.4". Each script also prints
its version on its first line when it runs, and the check warns if the
setup script beside it is a different version. A red error instead means
the download failed: check the update network and run the line again.

### Step 5. Run the setup script

1. Close PowerShell. Open it again as administrator: Start, type
   PowerShell, right-click **Windows PowerShell**, click **Run as
   administrator**, click **Yes**.
2. Run:

```
cd $env:USERPROFILE\Downloads
```

   On the guides site, fill in the options you need and the command
   updates to match:

| Option | Fill in | What it does |
|---|---|---|
| **-Name** | adm-01 (required) | The role name. px-adm-01 for a demo device |
| **-AssetName** | Juno | The name on the PC's sticker. It becomes the Computer description; the computer name stays adm-01 |
| **-Adapter** | Ethernet 2 | The wired adapter the lab cable uses. Only needed when the PC has more than one |
| **-Browser** | Brave | The standard browser to install: Brave (default), Firefox or None |
| **-SkipApps** | on or off | Skips the apps step (browser, WinBox, Wireshark), so no internet is needed |

```
powershell -ExecutionPolicy Bypass -File .\adm-setup.ps1 -Name adm-01
```

   For a demo device, use **-Name px-adm-01** instead. If the PC has more
   than one wired adapter (for example a built-in port and a USB adapter),
   the script lists them and asks you to run it again with **-Adapter**
   and the name of the one the lab cable will use. To keep a sticker or
   asset-tag name with the PC, add **-AssetName** and the name (for
   example -AssetName Juno): it becomes the Computer description, and the
   computer name stays adm-01.
3. If setup used a Microsoft account, the script asks for a password for
   the new local account **labadmin**: type a strong one twice and record
   it. It asks only when the account does not exist yet.

**You should see:** eight sections, "== 1/8" to "== 8/8", each with OK
lines, then "Done. Restart now".

<details>
<summary><b>What the script sets, and where to see it in Settings.</b> Every setting by hand, for review or a PC where scripts are not allowed.</summary>

| Script step | Where to see or set it by hand | Value |
|---|---|---|
| 1. Name | Settings → System → About → **Rename this PC** | adm-01 |
| 2. Account | Settings → Accounts → Other users → **Add account** → **I don't have this person's sign-in information** → **Add a user without a Microsoft account**; then the account → **Change account type** | Name labadmin; account type **Administrator** |
| 3. Lab address | Settings → Network & internet → Ethernet → **IP assignment** → **Edit** → **Manual**, **IPv4** On | IP address 10.44.0.51 (px: 10.44.0.151), Subnet mask 255.255.255.0, Gateway empty, Preferred DNS empty |
| 3. DNS registration | Control Panel → Network and Sharing Center → Change adapter settings → the Ethernet adapter → Properties → Internet Protocol Version 4 → Properties → Advanced → DNS | **Register this connection's addresses in DNS:** off |
| 4. Profile | Settings → Network & internet → Ethernet → **Network profile type** | **Private network**. Windows resets an "Unidentified network" (no gateway) to Public on each reconnect, so the script adds the scheduled task **Vela lab - keep lab network Private** to set it back |
| 5. Firewall | Settings → Privacy & security → Windows Security → **Firewall & network protection** | Domain, Private and Public network: **On** |
| 5. Sharing | Settings → Network & internet → Advanced network settings → **Advanced sharing settings** → Private networks | **Network discovery:** Off; **File and printer sharing:** Off |
| 5. Lab rules | Windows Defender Firewall with Advanced Security → Inbound Rules | **Vela lab - ping (ICMPv4-In)**: from 10.44.0.0/24; **Vela lab - WinBox discovery (UDP 5678-In)**; **Vela lab - WinBox MAC connect (UDP 20561-In)**. All three: lab adapter only, Private profile only |
| 6. Lid | Settings → System → Power & battery → **Lid, power & sleep button controls** → Closing the lid will make my PC | Plugged in: **Do nothing**; On battery: **Sleep** |
| 6. Sleep | Settings → System → Power & battery → **Screen, sleep, & hibernate timeouts** | Plugged in: turn off my screen after **30 minutes**, make my device sleep after **Never**; On battery: make my device sleep after **30 minutes** |
| 6. USB power | Control Panel → Power Options → Change plan settings → Change advanced power settings → USB settings → **USB selective suspend setting** | Plugged in: **Disabled** (keeps a USB Ethernet adapter awake) |
| 7. SSH | Settings → System → **Optional features** | **OpenSSH Client** listed as installed |
| 8. Apps | Official downloads: Brave (https://brave.com/download/), WinBox (https://mikrotik.com/download/winbox), Wireshark (https://www.wireshark.org/download.html) | Installed |

</details>

<details>
<summary><b>Why these apps.</b> Brave as the standard browser, ssh, WinBox for the MikroTik gear, Wireshark to read saved captures only.</summary>

- **Brave:** the standard browser in these guides. Its Shields block ads and
  trackers by default on every site, with no private window needed. It is
  built on Chromium, so its developer tools match the Chrome DevTools
  steps in most web-security walkthroughs. **Microsoft Edge** stays
  installed as the fallback. An organization with a different standard
  runs the setup script with **-Browser Firefox** or **-Browser None**
  (and passes the same option to the check script).
- **OpenSSH client:** built into Windows 11; every lab logs in to its Linux
  devices with ssh.
- **WinBox:** MikroTik's Windows app for configuring the lab's MikroTik
  router-and-switch. Labs on another brand use that brand's admin page
  instead.
- **Wireshark:** opens packet captures that Vela saves, for analysis.
  adm-01 never captures traffic itself, because it is never watched, so
  it does not need the Npcap capture driver. If the Wireshark installer
  offers Npcap, leave it unticked.

</details>

> **px Hack: Shields down for the lab, not the web.** Brave's Shields can
> blank a page or break a training challenge that loads scripts from
> several places. On the Vela dashboard (for example http://10.44.0.10:8040) or a CTF
> challenge site, click the **Brave Shields** lion icon at the right of the
> address bar and switch **Shields** to **Down** for that site only;
> everywhere else they stay up. To inspect a page, right-click it and
> choose **Inspect**: it is the same tool as Chrome DevTools, so Chrome
> walkthroughs apply step for step.

### Step 6. Restart and sign in as labadmin

1. Restart the PC (Start → Power → **Restart**).
2. Sign in as **labadmin**.
3. Only if setup used a Microsoft account: open **Settings → Accounts →
   Other users**, click that account, click **Remove**, then **Delete
   account and data**. Its files on this PC are deleted.

**You should see:** Settings → System → About shows **Device name adm-01**.

## Check adm-01

### Step 7. Run the check script

adm-01 is still on Wi-Fi with no lab cable, and that is how it should be:
it is usually the first device built, before any lab gear exists to plug
a cable into. In PowerShell (administrator not needed), run:

```
cd $env:USERPROFILE\Downloads
```

```
powershell -ExecutionPolicy Bypass -File .\adm-check.ps1
```

The check reads the computer's own name (adm-01, or px-adm-01 for a demo
device) and works out the lab address from it, so no -Name is needed.

**You should see:** PASS lines, including "Lab cable not plugged in yet"
and "Wi-Fi connected and lab cable out", and a last line starting with
**READY**. The lab address is already saved on the wired port; it comes
up by itself the first time the lab cable goes in.

**If you see FAIL lines,** fix them in this order:

1. **Get the current scripts.** Do [step 4](#step-4-get-the-scripts) again
   (the scripts are improved often, and an older copy can report problems
   that are already fixed).
2. **Run the setup script again,** exactly as in [step 5](#step-5-run-the-setup-script)
   (PowerShell as administrator). It skips everything already done and
   fixes the rest. If it ends with "Restart now", restart and sign in as
   **labadmin**.
3. **Run the check again** (the line above, in a normal PowerShell
   window).
4. Any FAIL line still there: find it in
   [Troubleshooting](#troubleshooting) below. Each FAIL line also says
   what it expected.

adm-01 is ready. Keep it on Wi-Fi and go on to the next device's guide
(usually [Provision rsw-01](provision-rsw-01.md)). That guide tells you
when to plug in the lab cable; then do the part below.

## Join the lab (later)

Do this part the first time a guide asks you to plug adm-01 into a lab
device, for example the router-and-switch in
[Provision rsw-01, step 3](provision-rsw-01.md#step-3-connect-adm-01-to-rsw-01),
or vela-01 directly in a Capitolium range. Nothing on adm-01 needs to
change: the cable is the only new thing.

### Step 8. Plug in the lab cable

Plug the lab Ethernet cable into adm-01's wired port, with the other end in
the lab device the guide names (for example the router-and-switch's port 2
in [Reference range](reference-range.md)). Wi-Fi can stay on for now. When
a lab's step asks you to give adm-01 its lab address, check that the
Ethernet page shows 10.44.0.51 (px-adm-01: 10.44.0.151) and continue.

Run the check script again (the same line as step 7).

**You should see:** a last line starting with **READY** and "Lab network
profile is Private". Two WARN lines are expected now: "Vela server ...
does not answer ping" (until a lab's Vela server is on) and "Wi-Fi is
connected while the lab cable is in" (fine during setup; step 9 turns
Wi-Fi off while a lab runs).

### Step 9. Wi-Fi off while a lab runs

adm-01 keeps both connections set up side by side: **Wi-Fi** for setup,
downloads and updates, and the **wired port** for the lab. They never mix,
because the lab port has no gateway and no DNS. The one rule is isolation:
**while a lab is running, Wi-Fi is off**, so the console that controls the
lab is never on another network at the same time. Each lab says when it
starts. Then:

1. Open **Settings → Network & internet → Wi-Fi** and set **Wi-Fi** to
   **Off**.
2. Run the check script again.

**You should see:** **Wi-Fi not connected** and a last line starting with
**READY**. Run the check script at the start of any lab session to
confirm nothing has changed. Between labs, turn Wi-Fi back on for
downloads and updates; the lab cable can stay plugged in
([Updating adm-01 later](#updating-adm-01-later)).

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
| Setup says it needs internet to continue | Join the update network at step 1, item 4. Setup cannot finish without it |
| Pro setup has no **Domain join instead** | Use the Home route in step 1, item 6: sign in with a Microsoft account, then steps 5 and 6 move to the local account |
| "running scripts is disabled on this system" | Start the script with the exact line in step 5 or 8 (powershell -ExecutionPolicy Bypass -File ...). It changes the policy for that one run only |
| Setup script: "Run PowerShell as Administrator" | Close PowerShell and reopen it with **Run as administrator** (step 5) |
| Setup script: "No wired Ethernet adapter found" | Plug in the USB Ethernet adapter (if the PC uses one) and run it again |
| Setup script: "winget is not ready yet" | Do step 3, item 7 (Microsoft Store → Downloads → Get updates), then run the script again. It skips everything already done |
| Setup: "winget could not install WinBox" | The script then installs WinBox itself, from a WinBox_Windows.zip in the script's folder, Downloads or the root of any drive (the backup USB), or else from MikroTik's download page, into C:\\Program Files\\WinBox with a Start menu shortcut. To name the zip, add -WinBoxZip and its path. If that fails too, unzip WinBox_Windows.zip from https://mikrotik.com/download/winbox into that folder by hand |
| Check: "Closing the lid on power is 'Sleep'" (or another value) | Run the setup script again. If it prints "Windows kept a different lid setting", set it by hand: **Settings → System → Power & battery → Lid, power & sleep button controls** → **Closing the lid will make my PC**, **Plugged in:** **Do nothing**. Then run the check again |
| Check: "WinBox missing" | Run the setup script again (it adds WinBox for every account in C:\\Program Files\\WinBox when this account has no copy, even if winget installed one for another account). Still missing: unzip WinBox_Windows.zip from https://mikrotik.com/download/winbox (or the backup USB) into C:\\Program Files\\WinBox so that C:\\Program Files\\WinBox\\WinBox.exe exists, then run the check again |
| Check: "No adapter has the lab address" | Run the setup script again (step 5). On a demo device the address is 10.44.0.151: the computer must be named px-adm-01 (check: Settings → System → About) |
| Check: "Lab network profile is Public" | Unplug the lab cable, wait 10 seconds, plug it back in, wait 30 seconds and check again. Still Public: run the setup script again |
| Check: "Lab adapter has a gateway" or "DNS servers" | Run the setup script again, or clear them by hand (Settings → Network & internet → Ethernet → **IP assignment** → **Edit**, as in the table under step 5) |
| Lab addresses stop working while adm-01 is also on another network | That network probably uses 10.44.0.x too. Disconnect from it and try again |
| The console needs a different name (for example adm-01 to px-adm-01) | Run the setup script again with the new -Name, then restart. It renames the PC and moves the lab address (px-adm-01 gets 10.44.0.151) |
| The lab cable was moved to a different port or USB adapter | Run the setup script again with -Adapter and that adapter's name. Find names with Get-NetAdapter |

### Why the admin console has no gateway and no DNS

The lab network is closed. A gateway or DNS server on the lab adapter would
tell Windows to send internet traffic into the lab, where there is no
internet, and would make the lab look like a path out. With neither,
adm-01 reaches only the lab addresses over the cable and everything else
over the update network, and never forwards traffic between the two.
Bridging or sharing a connection into the lab is never an update path
([Getting software into a closed lab, section 6](../closed-lab-updates.md)).

### Why the lab network is Private and the firewall still blocks inbound

Windows applies the Public firewall profile to networks it cannot identify,
and a network with no gateway is one. Marking the lab Private tells Windows
it is a trusted, organization-controlled network. Inbound connections stay
blocked by default on every profile anyway: adm-01 starts connections (ssh,
browser, WinBox) and accepts only ping from the lab range and the two
WinBox discovery ports, on the lab adapter alone.

### Windows 11 Home and Pro

Everything in this guide works on Home. Pro adds tools adm-01 does not
need (BitLocker management, Group Policy Editor, Remote Desktop host).
Device encryption on Home stores its recovery key in a Microsoft account.
If setup used one, check **Settings → Privacy & security → Device
encryption**: when it is **On**, the recovery key stays in that Microsoft
account (listed at https://account.microsoft.com/devices/recoverykey), so
keep that account's sign-in in the organization's records before step 6
removes it from this PC. Either way, keep adm-01 physically secured like
any admin workstation.

### The admin console's backup and extras USB

Keep one USB drive (64 GB or more) with adm-01 holding everything an
administrator may need with no internet: offline installers, the files for
every lab device, and the guides. It is not Windows installation media; it
assumes Windows 11 is already on the PC. Download each file from its
official page, and use the full (offline or standalone) installer, not the
small one that downloads the rest during setup.

| Group | File | Official download |
|---|---|---|
| Console apps | Brave standalone installer (BraveBrowserStandaloneSetup.exe) | https://github.com/brave/brave-browser/releases |
| Console apps | WinBox 4 for Windows | https://mikrotik.com/download/winbox |
| Console apps | Wireshark (64-bit installer) | https://www.wireshark.org/download.html |
| Console apps | PuTTY (64-bit MSI) | https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html |
| Console apps | 7-Zip (64-bit) | https://www.7-zip.org |
| Console apps | Git for Windows (64-bit) | https://git-scm.com/download/win |
| Console apps | Text editors: VS Code (User Installer x64), Notepad++ (x64), Geany | https://code.visualstudio.com, https://notepad-plus-plus.org, https://www.geany.org/download/releases/ |
| Console apps | Python, full Windows installer (64-bit), not the Python install manager | https://www.python.org/downloads/windows/ |
| Console apps | GIMP and Inkscape (images for lab handouts) | https://www.gimp.org/downloads/, https://inkscape.org/release/ |
| Troubleshooting | nmap and iperf3 for Windows (for fixing the lab network only; adm-01 is never part of an exercise) | https://nmap.org/download, https://iperf.fr/iperf-download.php |
| Windows | Microsoft Defender offline definitions | https://www.microsoft.com/wdsi/defenderupdates |
| Windows | The PC maker's driver tool (Dell Command \| Update) and drivers for any USB Ethernet adapter | https://www.dell.com/support/kbdoc/000177325/dell-command-update |
| MikroTik | RouterOS Main package, current stable: **arm64** (RB5009 rsw-01, cAP ax ap-01) and **mmips** (hEX S sw-01) | https://mikrotik.com/download |
| MikroTik | **wifi-qcom** arm64 package, same version, from the arm64 "Extra packages" zip (cAP ax only; never install the old wireless package with it) | https://mikrotik.com/download |
| MikroTik | SwOS for the CSS106 (swos-css106-...bin) | https://mikrotik.com/download |
| MikroTik | Netinstall for Windows (recovers a MikroTik that will not start), plus btest and The Dude if wanted | https://mikrotik.com/download |
| Linux devices | Debian 13 amd64 DVD-1 ISO and its SHA256SUMS | https://www.debian.org/CD/http-ftp/ |
| Linux devices | Rufus (portable) | https://rufus.ie |
| Linux devices | Raspberry Pi Imager and Raspberry Pi OS Lite (64-bit) | https://www.raspberrypi.com/software/ |
| Linux devices | WSL (wsl....x64.msi) and Debian for WSL (Debian_WSL_AMD64_....wsl), only to build the [auto-install USB](auto-install-usb.md) from adm-01 | https://github.com/microsoft/WSL/releases, https://learn.microsoft.com/windows/wsl/install-manual |
| Vela | A zip of the Vela repository (scripts and guides) | https://github.com/parallax-labs-hq/vela/archive/refs/heads/main.zip |
| Vela | The offline guides file (one HTML page that opens in any browser with no internet) | Built from the parallax-labs.org repository (scripts/build-offline-guides.py) |
| Vela | Geany color schemes Vela Dark and Vela Light: copy into %APPDATA%\\geany\\colorschemes, then View → Change Color Scheme | [docs/brand/geany](../brand/geany/) |

#### Check the drive

The script [scripts/adm-usb-check.ps1](../../scripts/adm-usb-check.ps1)
changes nothing. It lists what is on the drive and prints PASS, WARN or FAIL
for every row of the table above, then READY or NOT READY. It fails on a
missing required file, on RouterOS packages of different versions, and on
an installer that would need internet to install (the small Brave
installer, the Python install manager). It warns about recommended files
that are missing, second copies with (1) in the name, files no lab device
uses (the old wireless package, RouterOS .iso images) and files that look
like plain-text passwords.

Copy it to the drive (it is in the Vela scripts folder), open PowerShell on
the drive and run:

```
powershell -ExecutionPolicy Bypass -File .\adm-usb-check.ps1
```

It checks the drive it sits on. Add **-Path E:\\** (the drive letter) to
check a drive from elsewhere, and **-Hash** to also check the Debian DVD
against SHA256SUMS (about a minute).

**You should see:** a last line starting with **READY**. Run it again after
every refresh of the drive.

To install WSL with no internet, run these as administrator, restart, run
the .msi, then install Debian from the file:

```
dism /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
```

```
dism /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
```

```
wsl --install --from-file .\Debian_WSL_AMD64_v1.26.0.0.wsl
```

Virtualization must be on in the PC's firmware settings (BIOS). Refresh the
drive whenever a new RouterOS stable or Debian point release comes out, and
never store passwords or Wi-Fi keys on it in plain text.

### Updating adm-01 later

Between labs (never while a lab is running), turn Wi-Fi on and join the
update network. The lab cable can stay plugged in: the lab port has no
gateway, so nothing from the lab goes out over Wi-Fi. Then run Windows
Update, the maker's update app, Microsoft Store **Get updates**, and in
PowerShell:

```
winget upgrade --all --accept-package-agreements --accept-source-agreements
```

Updates every app winget installed. Before the next lab starts, turn
Wi-Fi off and run the check script.

### Authorization

adm-01 controls lab networks the organization owns. Never plug its lab
adapter into a school or district wall jack, switch or Wi-Fi. Classroom use
follows [classroom-use.md](../classroom-use.md).

### Official links

- Windows 11 setup and Reset this PC: https://support.microsoft.com/windows/recovery-options-in-windows-31ce2444-7de3-818c-d626-e3b5a3024da5
- Install Windows updates: https://support.microsoft.com/windows/update-windows-3c5ae7fc-9fb6-9af1-1984-b5e0412c556a
- Manage user accounts in Windows: https://support.microsoft.com/windows/manage-user-accounts-in-windows-104dc19f-6430-4b49-6a2b-e4dbd1dcdf32
- WinGet (Windows Package Manager): https://learn.microsoft.com/windows/package-manager/winget/
- App Installer: https://learn.microsoft.com/windows/msix/app-installer/install-update-app-installer
- OpenSSH for Windows: https://learn.microsoft.com/windows-server/administration/openssh/openssh_install_firstuse
- Windows Firewall: https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/
- Dell Command | Update: https://www.dell.com/support/kbdoc/000177325/dell-command-update
- HP drivers and HP Support Assistant: https://support.hp.com/drivers
- Lenovo support and System Update: https://pcsupport.lenovo.com
- Brave: https://brave.com/download/
- Brave Shields: https://brave.com/shields/
- WinBox: https://mikrotik.com/download/winbox
- Wireshark: https://www.wireshark.org/download.html
