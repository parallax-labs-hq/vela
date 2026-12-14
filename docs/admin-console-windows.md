# Provision adm-01: a Windows 11 admin console

This guide turns a Windows 11 laptop into **adm-01**, the admin console an
administrator runs every Vela lab from. adm-01 is **never watched**: it
controls the lab, so it stays outside what analysts investigate, as in a
real SOC ([why](lab-kits/lab-0b.md#why-adm-01-is-never-the-watched-endpoint)).
Windows 11 **Home** is enough; every step also works on Pro. Allow about
two hours, most of it waiting for updates.

Two scripts do most of the work:

| Script | What it does |
|---|---|
| [scripts/adm-setup.ps1](../scripts/adm-setup.ps1) | Names the PC, creates the local administrator account, sets the lab address, keeps the lab network Private, sets the firewall and power, and installs the apps. Safe to run again. |
| [scripts/adm-check.ps1](../scripts/adm-check.ps1) | Changes nothing. Prints PASS, WARN or FAIL for every item in this guide and ends with READY or NOT READY. |

**What adm-01 ends up with**

| Item | Value |
|---|---|
| Computer name | adm-01 (px-adm-01 for a demo device) |
| Account | Local administrator account **parallax** (no Microsoft account) |
| Lab adapter | Wired Ethernet, IPv4 **10.44.0.51** (px: 10.44.0.151), subnet mask 255.255.255.0, no gateway, no DNS |
| Lab network profile | Private |
| Wi-Fi | Used only for the temporary update network; off while a lab runs |
| Windows Firewall | On for Domain, Private and Public; inbound blocked by default; three narrow lab rules |
| Lid and sleep | Plugged in: closing the lid does nothing, never sleeps |
| Tools | Microsoft Edge (built in), Firefox, OpenSSH client (built in), WinBox, Wireshark |

<details>
<summary><b>Choosing the hardware.</b> We use a Dell laptop (Core i7-9750H, 16 GB); any Windows 11 laptop with a wired port works.</summary>

We use a Dell laptop with an Intel Core i7-9750H and 16 GB of memory.
Any laptop or desktop PC that runs Windows 11 and has a wired Ethernet
port works; a USB Ethernet adapter counts. 8 GB of memory is enough for a
browser, ssh and WinBox. adm-01 is a [PC](pi-kit.md#pc) in lab device
tables.

</details>

<details>
<summary><b>Choosing names.</b> Role name adm-01; a demo device adds px and 100 to its address.</summary>

This guide uses the role name adm-01 and its lab address 10.44.0.51.
Admin consoles take .51 to .59 (adm-02 is 10.44.0.52), as in
[All labs, section 2](lab-kits.md). A demo or model device that shares a
network with participant devices adds the prefix px and 100 to its
address, so px-adm-01 is 10.44.0.151, as in
[Lab 0A, "Choosing names"](lab-kits/lab-0a.md). Use the prefixed name and
address everywhere this guide shows the plain ones, and pass the name to
both scripts (for example -Name px-adm-01): they work out the address
from it.

</details>

<details>
<summary><b>Before you start.</b> A temporary update network, the laptop's power supply, and the lab cable unplugged.</summary>

- **An update network:** any internet connection the organization controls
  that is not the lab and not a school or district network, such as a
  phone hotspot ([option A](closed-lab-updates.md)). adm-01 joins it over
  Wi-Fi.
- **The laptop's power supply,** plugged in for the whole guide.
- **No Ethernet cable** in adm-01 until step 7.
- A place to record the account password and security answers (the
  organization's password manager or sealed record).

</details>

---

## Set up Windows

### Step 1. Run Windows setup with a local account

Start from a new PC or a reset one (**Settings → System → Recovery →
Reset this PC → Remove everything**).

> **px Hack: Switch off the maker's apps when you reset.** A retired or
> refurbished PC still carries its maker's extra software, and a plain
> reset puts it all back. In **Reset this PC → Remove everything**, on the
> **Additional settings** screen click **Change settings** and set
> **Restore preinstalled apps?** to **No**, then continue. Windows comes
> back without the extras. The option only appears on PCs that shipped
> with them.

Windows setup then asks the following. Keep Ethernet unplugged and do not
join Wi-Fi yet.

1. **Is this the right country or region?** Choose **United States**
   (or the organization's country). Click **Yes**.
2. **Is this the right keyboard layout or input method?** Choose **US**
   (or the organization's layout). Click **Yes**.
3. **Want to add a second keyboard layout?** Click **Skip**.
4. **Let's connect you to a network.** Press **Shift+F10** (on some
   laptops **Fn+Shift+F10**). A command window opens. Click inside it and
   run these two lines, one at a time:

```
reg add HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\OOBE /v BypassNRO /t REG_DWORD /d 1 /f
```

```
shutdown /r /t 0
```

   The PC restarts and asks questions 1 to 3 again. Answer them the same way.
5. **Let's connect you to a network.** Click **I don't have internet**.
   On the next screen click **Continue with limited setup**.
6. **Who's going to use this device?** Type **parallax**. Click **Next**.
7. **Create a super memorable password.** Type a strong password and
   click **Next**. Type it again and click **Next**.
8. **Create security questions for this account.** Choose three questions
   and answer each. Record the answers with the password.
9. **Choose privacy settings for your device.** Set every item to **No**
   (Location, Find my device, Inking and typing, Tailored experiences,
   Advertising ID) and **Diagnostic data** to **Required only**. Click
   **Accept**.
10. **Let's name your device** (only some Windows versions ask). Type
    **adm-01**. Click **Next**.
11. Any other screen that offers an extra service (phone link, backup,
    Microsoft 365, Game Pass): choose **Skip**, **No** or **Decline**.

**You should see:** the Windows desktop, signed in as parallax.

<details>
<summary><b>If setup insists on a Microsoft account.</b> Sign in with one, then the setup script adds the local account.</summary>

Microsoft changes setup from time to time, and on some versions step 4
or step 5 does not offer a way past the network screen. In that case
join a Wi-Fi network at step 5, sign in with any Microsoft account the
organization controls, and finish setup. In step 5 of this guide the
setup script creates the local administrator account **parallax**; step 6
removes the Microsoft account. Microsoft's own account options are
described in
[Manage user accounts in Windows](https://support.microsoft.com/windows/manage-user-accounts-in-windows-104dc19f-6430-4b49-6a2b-e4dbd1dcdf32).

</details>

### Step 2. Join the update network

1. Plug in the laptop's power supply.
2. Open **Settings → Network & internet → Wi-Fi**. Turn **Wi-Fi** **On**.
3. Click **Show available networks** and choose the update network.
   Clear the **Connect automatically** box, click **Connect** and type its
   password.
4. If Windows asks whether to make the PC discoverable, click **No**.

**You should see:** the update network listed as **Connected, secured**.

### Step 3. Install every update

1. Open **Settings → Windows Update → Advanced options** and set:
   - **Receive updates for other Microsoft products:** On
   - **Get me up to date:** Off
   - **Download updates over metered connections:** On (phone hotspots
     usually count as metered)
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
foreach ($s in "adm-setup.ps1","adm-check.ps1") { Invoke-WebRequest "https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/$s" -OutFile $s; Unblock-File $s }
```

The first line moves to the Downloads folder. The second downloads both
scripts from the official Vela repository and marks them as trusted
local files. If the repository is already cloned on this PC, the same
files are in its scripts folder.

**You should see:** both files listed when you run dir adm-*.

### Step 5. Run the setup script

1. Close PowerShell. Open it again as administrator: Start, type
   PowerShell, right-click **Windows PowerShell**, click **Run as
   administrator**, click **Yes**.
2. Run:

```
cd $env:USERPROFILE\Downloads
```

```
powershell -ExecutionPolicy Bypass -File .\adm-setup.ps1 -Name adm-01
```

   For a demo device, use **-Name px-adm-01** instead. If the PC has more
   than one wired adapter (for example a built-in port and a USB adapter),
   the script lists them and asks you to run it again with **-Adapter**
   and the name of the one the lab cable will use.
3. If it asks for a password for the local account **parallax**, type the
   one you recorded in step 1 (or a new one if setup used a Microsoft
   account). The script asks only when the account does not exist yet.

**You should see:** eight sections, "== 1/8" to "== 8/8", each with OK
lines, then "Done. Restart now".

<details>
<summary><b>What the script sets, and where to see it in Settings.</b> Every setting by hand, for review or a PC where scripts are not allowed.</summary>

| Script step | Where to see or set it by hand | Value |
|---|---|---|
| 1. Name | Settings → System → About → **Rename this PC** | adm-01 |
| 2. Account | Settings → Accounts → Other users → **Add account** → **I don't have this person's sign-in information** → **Add a user without a Microsoft account**; then the account → **Change account type** | Name parallax; account type **Administrator** |
| 3. Lab address | As in [Lab 0A, step 6](lab-kits/lab-0a.md#step-6-cable-the-lab-and-give-adm-01-its-lab-address) | 10.44.0.51, 255.255.255.0, gateway and DNS empty |
| 3. DNS registration | Control Panel → Network and Sharing Center → Change adapter settings → the Ethernet adapter → Properties → Internet Protocol Version 4 → Properties → Advanced → DNS | **Register this connection's addresses in DNS:** off |
| 4. Profile | Settings → Network & internet → Ethernet → **Network profile type** | **Private network**. Windows resets an "Unidentified network" (no gateway) to Public on each reconnect, so the script adds the scheduled task **Vela lab - keep lab network Private** to set it back |
| 5. Firewall | Settings → Privacy & security → Windows Security → **Firewall & network protection** | Domain, Private and Public network: **On** |
| 5. Sharing | Settings → Network & internet → Advanced network settings → **Advanced sharing settings** → Private networks | **Network discovery:** Off; **File and printer sharing:** Off |
| 5. Lab rules | Windows Defender Firewall with Advanced Security → Inbound Rules | **Vela lab - ping (ICMPv4-In)**: from 10.44.0.0/24; **Vela lab - WinBox discovery (UDP 5678-In)**; **Vela lab - WinBox MAC connect (UDP 20561-In)**. All three: lab adapter only, Private profile only |
| 6. Lid | Settings → System → Power & battery → **Lid, power & sleep button controls** → Closing the lid will make my PC | Plugged in: **Do nothing**; On battery: **Sleep** |
| 6. Sleep | Settings → System → Power & battery → **Screen, sleep, & hibernate timeouts** | Plugged in: turn off my screen after **30 minutes**, make my device sleep after **Never**; On battery: make my device sleep after **30 minutes** |
| 6. USB power | Control Panel → Power Options → Change plan settings → Change advanced power settings → USB settings → **USB selective suspend setting** | Plugged in: **Disabled** (keeps a USB Ethernet adapter awake) |
| 7. SSH | Settings → System → **Optional features** | **OpenSSH Client** listed as installed |
| 8. Apps | Official downloads: Firefox (https://www.mozilla.org/firefox/new/), WinBox (https://mikrotik.com/download/winbox), Wireshark (https://www.wireshark.org/download.html) | Installed |

</details>

<details>
<summary><b>Why these apps.</b> Two browsers, ssh, WinBox for the MikroTik gear, Wireshark to read saved captures only.</summary>

- **Microsoft Edge and Firefox:** the Vela dashboard is checked in two
  browser engines, so a display problem can be told apart from a Vela
  problem.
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

### Step 6. Restart and sign in as parallax

1. Restart the PC (Start → Power → **Restart**).
2. Sign in as **parallax**.
3. Only if setup used a Microsoft account: open **Settings → Accounts →
   Other users**, click that account, click **Remove**, then **Delete
   account and data**. Its files on this PC are deleted.

**You should see:** Settings → System → About shows **Device name adm-01**.

## Connect to the lab and check

### Step 7. Plug in the lab cable

Plug the lab Ethernet cable into adm-01's wired port, with the other end in
the lab device each lab names (for example the router-and-switch's port 2
in [Lab 0B](lab-kits/lab-0b.md)). The address is already set: when a lab's
step asks you to give adm-01 its lab address, check that the Ethernet page
shows 10.44.0.51 and continue.

### Step 8. Run the check script

In PowerShell (administrator not needed), run:

```
cd $env:USERPROFILE\Downloads
```

```
powershell -ExecutionPolicy Bypass -File .\adm-check.ps1 -Name adm-01
```

For a demo device, use **-Name px-adm-01**.

**You should see:** PASS lines and a last line starting with **READY**.
Two WARN lines are expected at this point: "Vela server ... does not
answer ping" (until a lab's Vela server is on) and "Wi-Fi is connected
while the lab cable is in" (until step 9).

### Step 9. Close the update path

When adm-01 is on the lab, Wi-Fi stays off. Each lab says when its update
path closes; from then on:

1. Open **Settings → Network & internet → Wi-Fi** and set **Wi-Fi** to
   **Off**.
2. Run the check script again.

**You should see:** **Wi-Fi not connected** and a last line starting with
**READY**.

adm-01 is ready. Run the check script at the start of any lab session to
confirm nothing has changed.

---

## Reference

### Troubleshooting

| Problem | Fix |
|---|---|
| Shift+F10 opens nothing in step 1 | Try Fn+Shift+F10. If neither works, follow the fold "If setup insists on a Microsoft account" |
| "I don't have internet" is missing after the restart | Setup on this version blocks it. Follow the fold "If setup insists on a Microsoft account" |
| "running scripts is disabled on this system" | Start the script with the exact line in step 5 or 8 (powershell -ExecutionPolicy Bypass -File ...). It changes the policy for that one run only |
| Setup script: "Run PowerShell as Administrator" | Close PowerShell and reopen it with **Run as administrator** (step 5) |
| Setup script: "No wired Ethernet adapter found" | Plug in the USB Ethernet adapter (if the PC uses one) and run it again |
| Setup script: "winget is not ready yet" | Do step 3, item 7 (Microsoft Store → Downloads → Get updates), then run the script again. It skips everything already done |
| Check: "Lab network profile is Public" | Unplug the lab cable, wait 10 seconds, plug it back in, wait 30 seconds and check again. Still Public: run the setup script again |
| Check: "Lab adapter has a gateway" or "DNS servers" | Run the setup script again, or clear them by hand as in Lab 0A, step 6 |
| Lab addresses stop working while adm-01 is also on another network | That network probably uses 10.44.0.x too. Disconnect from it and try again |
| The lab cable was moved to a different port or USB adapter | Run the setup script again with -Adapter and that adapter's name. Find names with Get-NetAdapter |

### Why the admin console has no gateway and no DNS

The lab network is closed. A gateway or DNS server on the lab adapter would
tell Windows to send internet traffic into the lab, where there is no
internet, and would make the lab look like a path out. With neither,
adm-01 reaches only the lab addresses over the cable and everything else
over the update network, and never forwards traffic between the two.
Bridging or sharing a connection into the lab is never an update path
([Getting software into a closed lab, section 6](closed-lab-updates.md)).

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
Device encryption on Home stores its recovery key in a Microsoft account,
so with a local account it stays off; keep adm-01 physically secured like
any admin workstation.

### Updating adm-01 later

Unplug the lab cable, turn Wi-Fi on, join the update network, then run
Windows Update, the maker's update app, Microsoft Store **Get updates**, and
in PowerShell:

```
winget upgrade --all --accept-package-agreements --accept-source-agreements
```

Updates every app winget installed. Then turn Wi-Fi off, plug the lab cable
back in and run the check script.

### Authorization

adm-01 controls lab networks the organization owns. Never plug its lab
adapter into a school or district wall jack, switch or Wi-Fi. Classroom use
follows [classroom-use.md](classroom-use.md).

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
- Firefox: https://www.mozilla.org/firefox/new/
- WinBox: https://mikrotik.com/download/winbox
- Wireshark: https://www.wireshark.org/download.html
