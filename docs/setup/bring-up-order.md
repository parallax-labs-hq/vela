# Bring the range up, one device at a time

> **Tested on real gear (2026-12-31).** Every stop and the updates ran on a
> real range, and every device ended **READY**. If what you see differs from
> a "You should see" line, report it.

Use this when every device is **already built** and everything is unplugged:
after a move, a new cart or a clean-up. You plug in one device, check it, and
only then plug in the next. A problem is then always in the last thing you
touched. Allow about 5 minutes per device.

> **Device names.** Every Vela device is named for its role, such as vela-01,
> and this guide uses only those names. Running a second set of devices on the
> same network as a class? Put **px-** in front of the name and add 100 to the
> address: px-vela-01 is 10.44.0.110.

**Don't set up a screen or a keyboard.** You do everything from adm-01: sign in
to each lab computer with ssh, then **copy and paste** every line. Right-click
in the PowerShell window to paste. Only installing a computer again needs a
screen.

Signed in with another account than **labadmin**? Use yours in every line.

## The order

| Stop | Device | Cable | Address |
|---|---|---|---|
| 1 | adm-01 | None yet, Wi-Fi only | 10.44.0.51 |
| 2 | Auto-install USB | None | |
| 3 | rsw-01 | adm-01 to rsw-01 **ether2** | 10.44.0.1 |
| 4 | sw-01 | rsw-01 **ether8** to sw-01 **ether1** | 10.44.0.2 |
| 5 | vela-01 | rsw-01 **ether5** | 10.44.0.10 |
| 6 | ep-10 | sw-01 **ether5** | 10.44.0.70 |
| 7 | sen-RT1 | sw-01 **ether4** | 10.44.0.48 |
| 8 | srv-01 | rsw-01 **SFP cage**, through its RJ45 module | 10.44.0.11 |
| Later | ep-01 | rsw-01 **ether4** | 10.44.0.61 |
| Later | sen-N1 | rsw-01 **ether3**, and its capture adapter to **ether7** | 10.44.0.21 |
| Later | ap-01 | rsw-01 **ether6**, which also powers it | 10.44.0.3 |

- rsw-01 **ether1 stays empty**, always.
- On a computer, the lab cable goes in the **built-in** port, never in a USB
  adapter.
- **Is it on?** Many mini PCs have no clear power light. **On:** you hear the
  fan, or the drive light blinks. **Off:** the fan is quiet and the drive light
  has stopped. A lit network port says nothing: it can stay lit when the
  computer is off.
- **Check that before you press a power button.** Some computers
  start by themselves when they get power, and a press would turn them off.
- Lights: a good cable lights the small light at the port on **both** ends
  within 10 seconds. No light: push both ends in until they click, then try
  another cable.

---

## Stop 1. adm-01

Power and Wi-Fi only. **No lab cable yet.** Open **PowerShell**.

1. Get the newest Vela files:

**PowerShell**

```powershell
cd $HOME\Downloads; Invoke-WebRequest "https://parallax-labs.org/get/vela.zip?nocache=$(Get-Random)" -UseBasicParsing -OutFile vela.zip; Expand-Archive vela.zip . -Force; cd vela\scripts
```

2. Check adm-01:

**PowerShell**

```powershell
powershell -ExecutionPolicy Bypass -File .\adm-check.ps1
```

**You should see:** **Lab cable not plugged in yet**, and a last line that
starts with **READY**. One **SKIP** line, **Private-profile task**, is normal:
only a PowerShell window opened as administrator can check it.

## Stop 2. A new auto-install USB

Make it now, while only adm-01 is on:
[Auto-install USB](auto-install-usb.md). It rebuilds any lab computer that
fails a later stop. The first time on this PC, Windows restarts once, and you
run the Debian install line **again after the restart**. The build then takes
10 to 30 minutes.

**You should see:** Rufus says **READY**. Take the USB drive out and label it
**Vela auto-install: erases disks**.

## Stop 3. rsw-01

1. Plug in rsw-01's **power**. Leave every port empty. Wait 1 minute.
2. Cable adm-01's wired port to rsw-01 **ether2**.

**Lights:** ether2, at both ends.

3. Ask it to answer:

**PowerShell**

```powershell
ping 10.44.0.1
```

**You should see:** four lines that start with **Reply from 10.44.0.1**.

4. Open **WinBox**. In **Connect To** type **10.44.0.1**, log in as
   **admin**, and click **New Terminal**:

**New Terminal (WinBox)**

```
/import file-name=rsw-check.rsc
```

**You should see:** a last line that starts with **READY**.

## Stop 4. sw-01

1. Plug in sw-01's **power**. Wait 1 minute.
2. Cable rsw-01 **ether8** to sw-01 **ether1**.

**Lights:** rsw-01 ether8 and sw-01 ether1.

3. Ask it to answer:

**PowerShell**

```powershell
ping 10.44.0.2
```

**You should see:** four lines that start with **Reply from 10.44.0.2**.

4. In **WinBox**, connect to **10.44.0.2** as **admin**, and click **New
   Terminal**:

**New Terminal (WinBox)**

```
/import file-name=sw-check.rsc
```

**You should see:** **rsw-01 (10.44.0.1) answers through the uplink**, and a
last line that starts with **READY**.

## Stop 5. vela-01

1. Cable rsw-01 **ether5** to vela-01's **built-in** port.
2. Plug in its power. Still off after 10 seconds? Press the power button once. Wait 3 minutes.

**Lights:** its drive light blinks, and ether5.

3. Sign in to it. Type **yes** if it asks about a fingerprint:

**PowerShell**

```powershell
ssh labadmin@10.44.0.10
```

4. Check it:

**Debian (vela-01)**

```
sudo vela-check
```

**You should see:** **Lab cable connected**, **Vela health ok**, and a last
line that starts with **READY**. Vela health failed? Vela needs 2 minutes
after a start: wait and run it again.

5. Leave it:

**Debian (vela-01)**

```
exit
```

6. In adm-01's browser, open https://10.44.0.10:8443. It warns about the
   certificate once: click **Advanced**, then proceed.

**You should see:** the Vela dashboard, or its sign-in page. The page doesn't
open? A vela-01 that isn't updated yet uses http://10.44.0.10:8040.

**READY?** Update vela-01 now, before the next stop:
[Update a computer](#update-a-computer-without-a-screen).

## Stop 6. ep-10

1. Cable sw-01 **ether5** to ep-10's **built-in** port.
2. Plug in its power. Still off after 10 seconds? Press the power button once. Wait 3 minutes.

**Lights:** its drive light blinks, and sw-01 ether5.

3. Sign in to it:

**PowerShell**

```powershell
ssh labadmin@10.44.0.70
```

4. Check it:

**Debian (ep-10)**

```
sudo vela-check
```

**You should see:** **Target guard on**, and a last line that starts with
**READY**. One **WARN** about Docker on the system drive is fine.

5. Leave it:

**Debian (ep-10)**

```
exit
```

6. In adm-01's browser, open http://10.44.0.70:3000

**You should see:** the practice store.

**READY?** Update ep-10 now, before the next stop:
[Update a computer](#update-a-computer-without-a-screen).

## Stop 7. sen-RT1

1. Cable sw-01 **ether4** to sen-RT1's **built-in** port. No USB network
   adapter in it.
2. Plug in its power. Still off after 10 seconds? Press the power button once. Wait 3 minutes. Don't
   sign in at its desktop.

**Lights:** its drive light blinks, and sw-01 ether4.

3. Sign in to it from adm-01:

**PowerShell**

```powershell
ssh labadmin@10.44.0.48
```

4. Check it:

**Debian (sen-RT1)**

```
sudo vela-check
```

**You should see:** **Red-team guard starts at boot**, no line that says it
reached the internet, and a last line that starts with **READY**.

**One FAIL that says NetworkManager does not manage the port, and
"(connected)"?** That is a mistake in an older check. Go on to the update,
which fixes it.

5. Leave it:

**Debian (sen-RT1)**

```
exit
```

**READY?** Update sen-RT1 now, before the next stop:
[Update a computer](#update-a-computer-without-a-screen).

## Stop 8. srv-01

**Already built?** Start at 1. **Building it again?** Install it first with
[Provision srv-01](provision-srv-01.md#step-1-install-debian-13-and-run-the-setup).
The install is the one job here that needs a **screen and a wired USB
keyboard** (a wireless one can stay dead until the login screen): connect
them until it says **srv-01 is provisioned**. Check first that the
screen's cable fits: many mini PCs have only DisplayPort.

1. Push the RJ45 module into rsw-01's **SFP cage** until it clicks.
2. Cable the module to srv-01's **built-in** port. Take out any USB network
   adapter.
3. Plug in its power. Still off after 10 seconds? Press the power button once. Wait 2 minutes.

**Lights:** its drive light blinks, and the port at srv-01's end.

4. Only after a new install: make adm-01 forget the old one. "Not found" is
   fine:

**PowerShell**

```powershell
ssh-keygen -R 10.44.0.11
```

5. Sign in to it:

**PowerShell**

```powershell
ssh labadmin@10.44.0.11
```

6. Check it:

**Debian (srv-01)**

```
sudo vela-check
```

**You should see:** **Lab DNS running**, and a last line that starts with
**READY**.

7. Leave it, then ask it for a name:

**Debian (srv-01)**

```
exit
```

**PowerShell**

```powershell
nslookup vela-01 10.44.0.11
```

**You should see:** **Address: 10.44.0.10**.

---

## Update a computer without a screen

For vela-01, ep-10 and sen-RT1, one at a time. You need the **USB network
adapter** and adm-01 on Wi-Fi. Use a home or office network you control, never
a school one. The lines show vela-01: for another device, change the address.
On ep-10, an update keeps solved challenges but erases the accounts and orders
made in the store.

1. Leave the lab cable in. Plug the USB adapter into the computer, and cable it
   to your home or office router. Wait 1 minute.
2. Ask the computer for its addresses:

**PowerShell**

```powershell
ssh labadmin@10.44.0.10 hostname -I
```

**You should see:** the lab address and a **second** one. Write the second one
down. Ignore any that start with **172**.

**No second address, or one that starts with 169.254?** Common, and easy to
fix. A computer often gives no address to an adapter it wasn't installed with.

- Check the adapter's cable: its other end goes in a **LAN** port of your home
  or office router, not in rsw-01 or sw-01 and not in the port marked Internet.
  Look for a light at both ends.
- Sign in over the lab:

**PowerShell**

```powershell
ssh labadmin@10.44.0.10
```

- Paste the line for that computer. It can take a minute. A message that the
  port isn't configured is fine. The second address is at the end:

**Debian (vela-01 or ep-10)**

```
for d in /sys/class/net/*; do readlink -f $d | grep -q /usb && P=${d##*/}; done; echo "iface $P inet dhcp" > /tmp/usb; sudo ifdown -i /tmp/usb $P; sudo ifup -i /tmp/usb $P; hostname -I
```

**Debian (sen-RT1)**

```
for d in /sys/class/net/*; do readlink -f $d | grep -q /usb && P=${d##*/}; done; sudo nmcli device connect $P; hostname -I
```

- Write the second address down, then type **exit**.

3. Unplug the computer's **lab cable**. Leave the USB adapter in.
4. Put the second address in place of UPDATE-ADDRESS in both lines. The address
   belongs to the adapter, so **every computer gets the same one**. The first
   line makes adm-01 forget the last computer that had it. "Not found" is fine:

**PowerShell**

```powershell
ssh-keygen -R UPDATE-ADDRESS
```

   Then sign in over Wi-Fi, and type **yes** when it asks about a fingerprint:

**PowerShell**

```powershell
ssh labadmin@UPDATE-ADDRESS
```

**You should see:** a prompt with the name of the computer you are updating.
Another name? Type **exit** and check which computer has the adapter.

5. Run the update. It takes about 5 to 20 minutes.

**Debian (vela-01 or ep-10)**

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo bash vela-setup.sh --update
```

**Debian (sen-RT1)**: its guard blocks downloads, so it has its own line.

```
sudo systemctl stop vela-rt-guard; for s in vela-setup.sh vela-check.sh; do curl -fsSL -o $s https://parallax-labs.org/get/$s; done; sudo systemctl start vela-rt-guard; sudo bash vela-setup.sh --update
```

**You should see:** **Done**, and the device's name, near the end. If the window
closes, sign in again as in 4 and run the same line again. It is safe to repeat.

6. Type **exit**. Take the USB adapter **out**, then plug the lab cable back
   in.
7. Sign in over the lab and check:

**PowerShell**

```powershell
ssh labadmin@10.44.0.10
```

**Debian**

```
sudo vela-check
```

**You should see:** a last line that starts with **READY**. A restart is
pending? Run **sudo reboot**, wait 3 minutes and check again.

**Missing from the dashboard's Hardware check panel?** Run **sudo
vela-hardware** on it, now that the lab cable is back in.

## Turn a computer off without a screen

**From adm-01 (always works).** Put the device's address in the line. It asks
for the password twice: once to sign in, once to turn it off.

**PowerShell**

```powershell
ssh -t labadmin@10.44.0.10 sudo poweroff
```

Wait until its **fan is quiet and its drive light has stopped**, usually under
a minute. Only then pull the plug.

**With the power button.** Press it once, short, and don't hold it. Then wait
for the same two signs.

| Device | A short press |
|---|---|
| vela-01, ep-10, srv-01 | Shuts it down cleanly |
| sen-RT1, nobody signed in at its desktop | Shuts it down cleanly |
| sen-RT1, someone signed in at its desktop | **Does nothing.** Use the line above from adm-01 |

Holding the button in is the same as pulling the plug.

## Check the range

One command on adm-01 runs every device's own check, before a class or after a
move. It changes nothing.

**The first time only**, get the script and make its two short commands,
**lab-check** and **lab-off**.
Your account on the lab computers isn't **labadmin**? Put yours in:

**PowerShell**

```powershell
mkdir $HOME\vela-tools -Force; cd $HOME\vela-tools; Invoke-WebRequest "https://parallax-labs.org/get/adm-range-off.ps1?nocache=$(Get-Random)" -UseBasicParsing -OutFile adm-range-off.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File .\adm-range-off.ps1 -Setup -Account labadmin
```

**You should see:** a line that starts with **READY**.

**Every time:**

1. Check them all:

**PowerShell**

```powershell
lab-check
```

2. Type the passwords when it asks: **admin**'s once for each MikroTik device,
   and yours twice for each computer.

**Same password on all of them?** Run **lab-check -Same** and type it once. It
is kept only while the command runs, never in a file. A device with another
password asks for its own, and so does one this PC has never signed in to.

**You should see:** one line per device under **Summary**, and a last line that
starts with **READY**.

| A device says | Do this |
|---|---|
| **NOT READY** | Its FAIL lines, higher up, each name their fix |
| **NO ANSWER** | It was checked before and is missing now. Check its power and its lab cable |
| **NOT CHECKED** | The same line says why |

Taken a device out of the range for good? Run **lab-check -Forget ep-10**, with
its name.

## Turn the range off

One script on adm-01 turns off every lab computer that is on, one at a time,
vela-01 last. It skips computers that are off or missing.

Its command, **lab-off**, comes with **lab-check**: see
[Check the range](#check-the-range) for the one-time setup.

**Every time:**

1. Turn them off:

**PowerShell**

```powershell
lab-off
```

2. Type each computer's password twice when it asks: once to sign in, once to
   turn it off. Same password on all of them? Run **lab-off -Same** instead, and
   type it once.
3. Wait. After each **OFF** line it gives that computer 30 seconds to finish,
   then goes on to the next.

**You should see:** a last part that starts with **DONE**. **NOT DONE**? The
**LEFT ON** lines say why. Fix that and run it again.

4. Check that every computer's fan is quiet and its drive light has stopped.
5. Unplug the power of sw-01, then rsw-01. They have no shutdown. Leave the lab
   cables in.
6. Shut adm-01 down from the Start menu.

Only want to see what is on? Run **lab-off -List**. It turns nothing off.

## A plug came out by accident

Turn the computer on again and wait 3
minutes. Linux repairs small leftovers as it starts. Then run its check, which
also reads the drive's own health report. A line that starts with
**Hardware:** names a part that needs attention.

## If a stop fails

| You see | Do this |
|---|---|
| No light at a port | Other cable first, then check the port number against the table |
| **Destination host unreachable** | The new device isn't answering yet. Wait 2 more minutes, then check its cable is in its **built-in** port |
| **Request timed out** or **General failure** | Check adm-01's own cable first: it belongs in rsw-01 **ether2** |
| **Connection refused** or **Connection timed out** from ssh | It is still starting: wait 1 minute and try again. During an update, also check that the adapter's port has a light and adm-01 is on the same home or office network |
| **Permission denied** from ssh | Wrong account name or password for that device |
| **REMOTE HOST IDENTIFICATION HAS CHANGED** | Normal after a rebuild, and when the USB adapter moves to the next computer. Run **ssh-keygen -R** and the address you typed, then sign in again |
| **NOT READY** | Each FAIL line names its fix. Don't go on to the next stop |
| WinBox: no such file rsw-check.rsc or sw-check.rsc | Upload it again: [Provision rsw-01](provision-rsw-01.md#step-1-download-the-scripts-on-adm-01), steps 1 and 5, or [Provision sw-01](provision-sw-01.md#step-1-download-the-scripts-on-adm-01), steps 1 and 5 |
| A computer that never answers | Connect a screen to it, or rebuild it with the auto-install USB |
