# Add classroom Wi-Fi to a range

Student workstations stay on the school network over Ethernet, for
internet and everything else students already use, and join a separate
**lab Wi-Fi** that reaches only Vela. Vela watches only the lab side.

> **Device names.** Every Vela device is named for its role, such as ap-01, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-ap-01 is 10.44.0.103. Do the same wherever this guide shows a
> name or an address.

> **Status: DRAFT, not yet run on hardware (2026-12-14).** Design record:
> [ADR 0004](../decisions/0004-classroom-wifi-lab.md) (design accepted
> 2026-12-16; school IT's written approvals still needed). Commands
> marked *(verify)* have not been tested on this exact gear. Do not use
> this guide with students until it has been run once end to end and this
> notice is removed.

This guide starts from a finished [Reference range](reference-range.md) reference
range: rsw-01, sen-N1, vela-01 and adm-01 built and working in LIVE mode.

## Before you start: approvals

Get these **in writing** before any hardware goes into the classroom.
Keep the signed copies with the range's records.

| Approval | From | What it must say |
|---|---|---|
| Lab access point in the room | School or district IT | ap-01 may broadcast one lab SSID in the named room, on the named channel, at low power |
| School workstations join the lab SSID | School or district IT | The named workstations may join the lab SSID while staying on the school network over Ethernet; the lab Wi-Fi gives no gateway, so nothing routes between the two networks |
| What Vela watches | School or district IT | Vela captures only the lab network (10.44.0.0/24) through a mirror port on the lab router; it never captures the school network |
| LIVE monitoring | School administration | Sign-off per [classroom use](../classroom-use.md) |
| Acceptable use | Each student | The student acceptable-use agreement per [classroom use](../classroom-use.md) |

If school IT does not approve the workstations joining a second network,
stop here. The workstations can instead join the lab Wi-Fi with their
Ethernet unplugged for the length of the lab.

## Devices

| Device | Role | Hardware | Qty | Notes |
|---|---|---|---|---|
| rsw-01 | **Router and switch**: the closed lab network | MikroTik RB5009UPr+S+IN | 1 | From the Reference range. Powers ap-01 over the cable (PoE) |
| ap-01 | **Access point**: the lab Wi-Fi | MikroTik [cAP ax](https://mikrotik.com/product/cap_ax) | 1 | Powered by rsw-01; no power supply needed |
| sen-N1 | **Sensor** | [Pi 4GB kit](../pi-kit.md) | 1 | From the Reference range guide, plus a USB Ethernet adapter |
| USB Ethernet adapter | sen-N1's capture port | USB 3, gigabit, Realtek RTL8153 or ASIX AX88179 chip | 1 | Both chips work in Raspberry Pi OS with no driver install |
| vela-01 | **Server** | [PC](../pi-kit.md#pc) | 1 | From the Reference range |
| adm-01 | **Admin console** | [PC](../pi-kit.md#pc) (Windows) | 1 | From the Reference range. Never joins the lab Wi-Fi |
| Student workstations | **Workstations**: where students use Vela; their lab Wi-Fi traffic is watched | School-managed Windows PCs with Ethernet and Wi-Fi | one per seat | Keep their school names and their school Ethernet |

> **Choosing the hardware.** Any access point that can bridge one SSID to
> its Ethernet port, isolate wireless clients from each other and take
> power over Ethernet works. Any router-and-switch that can mirror one port
> to another works for rsw-01. The USB adapter needs a chip with an
> in-kernel Linux driver.

## Connections

Ethernet cables added in this guide: 2, Cat 6, 1 to 3 m.

| Link | From | Type | To | Connected at |
|---|---|---|---|---|
| 1 to 4 | Reference range's cables | Ethernet | rsw-01 ports 2 to 5 | Already connected |
| 5 | ap-01, Ethernet port (PoE in) | Ethernet | rsw-01 port 6 (ether6) | Step 2 |
| 6 | sen-N1, USB Ethernet adapter | Ethernet | rsw-01 port 7 (ether7) | Step 5 |
| 7 | Each student workstation | Wi-Fi | SSID **vela-lab** on ap-01 | Step 10 |
| none | Each student workstation, Ethernet | Ethernet | the school network, as today | not changed |
| none | rsw-01 port 1 (ether1, internet port) | none | **stays empty** | |

## Lab addresses

| Device | Lab address | Subnet mask | Gateway | Set in |
|---|---|---|---|---|
| rsw-01 | 10.44.0.1 | 255.255.255.0 (/24) | (it is the router) | Reference range |
| ap-01 | 10.44.0.3 | 255.255.255.0 (/24) | none | [Provision ap-01](provision-ap-01.md) |
| vela-01 | 10.44.0.10 | 255.255.255.0 (/24) | none | Reference range |
| sen-N1 | 10.44.0.21 | 255.255.255.0 (/24) | none | Reference range |
| sen-N1 capture port | **no address** | | | Step 6 |
| adm-01 | 10.44.0.51 | 255.255.255.0 (/24) | none | Reference range |
| Student workstations | rsw-01 hands out 10.44.0.200 to .254 on the lab Wi-Fi | 255.255.255.0 (/24) | **none** | Steps 1 and 10 |

55 automatic addresses cover a class of up to 55 workstations.

## Part A: rsw-01

### Step 1. Check rsw-01 is ready for Wi-Fi

[Provision rsw-01](provision-rsw-01.md) already set rsw-01 up for this
guide, so there is nothing to change: lab DHCP hands out an address with
no gateway and no DNS server (a workstation's internet and name lookups
stay on its school Ethernet), port 7 is out of the lab bridge, every frame
in and out of port 6 (ap-01) is copied to port 7 (sen-N1's capture
port), and port 6 powers ap-01 (PoE).

1. Connect adm-01 to rsw-01 port 2, as in the Reference range.
2. Open **WinBox** on adm-01. In the **Connect To** box type
   10.44.0.1. **Login:** admin. **Password:** the admin password you
   set when you provisioned rsw-01. Click **Connect**.
3. Click **New Terminal** in the left menu and run the check:

```
/import file-name=rsw-check.rsc
```

**You should see:** a last line starting with **READY**. If it says NOT
READY, run the setup script again as in
[Provision rsw-01](provision-rsw-01.md), step 6, and check again.

## Part B: ap-01

### Step 2. Connect ap-01

1. Plug a cable from ap-01's Ethernet port into rsw-01 **port 6**. rsw-01
   powers ap-01 through the cable.
2. Wait 2 minutes, until ap-01's light stays on.

### Step 3. Check ap-01

ap-01 is provisioned once with [Provision ap-01](provision-ap-01.md): a
plain access point at 10.44.0.3 with the SSID vela-lab, WPA2/WPA3 with
the class key, client isolation on, the 2.4 GHz radio off and no DHCP
server of its own.

1. In WinBox, click **Neighbors** and connect to **ap-01** by its MAC
   address (Login admin, the password you set when you provisioned it).
2. Click **New Terminal** and run:

```
/import file-name=ap-check.rsc
```

**You should see:** a last line starting with **READY**.

### Step 4. Check channel and power with school IT

In WinBox, open **WiFi → wifi1 → Channel**. Check **Frequency** is the
channel school IT approved (set in [Provision ap-01](provision-ap-01.md),
step 7). If school IT named a transmit power, check the **Configuration**
tab, **Tx Power** field.

## Part C: sen-N1's capture port

### Step 5. Plug in the adapter

1. Plug the USB Ethernet adapter into one of sen-N1's **blue** USB 3 ports.
2. Plug a cable from the adapter into rsw-01 **port 7**.

### Step 6. Check the capture port has no address

Provisioning gave sen-N1 a connection called **vela-mirror** that brings
any USB Ethernet adapter up with no address, so it only listens.

From adm-01, open PowerShell and sign in to sen-N1:

```
ssh labadmin@10.44.0.21
```

Find the adapter's name (it starts with **enx** or **eth1**):

```
ip -br link
```

Then run the check:

```
sudo vela-check
```

**You should see:** a **PASS** line saying the capture adapter is up with
no address, and a last line starting with **READY**.

### Step 7. Point Vela at the capture port

```
sudo nano /etc/vela/vela.env
```

Change this line so it reads exactly (ADAPTER as above):

```
VELA_CAPTURE_IFACE=ADAPTER
```

Leave the other LIVE lines from the Reference range as they are written there:
VELA_MODE=LIVE, VELA_LIVE_ACK=lab-network-only, VELA_LAB_GATEWAY=no.
Save: **Ctrl+O**, **Enter**, **Ctrl+X**. Then:

```
sudo systemctl restart vela
```

### Step 8. Check the mirror

On adm-01, open http://10.44.0.10:8040. Join one test laptop (not a
student workstation) to **vela-lab** and open the same address on it.

**You should see:** events from the laptop's address (10.44.0.2xx) to
10.44.0.10 in **Event stream**, in both directions.

## Part D: the school guard

### Step 9. Turn on the school guard

The school guard is a set of rules on rsw-01 and ap-01. With it on, a
workstation on the lab Wi-Fi reaches only the Vela server and the practice
target (ep-10), and nothing else in the range reaches the workstation. That
includes the red-team workstation, sen-RT1.

1. On adm-01, joined to the update network, open **PowerShell** and run:

**PowerShell**

```powershell
cd $env:USERPROFILE\Downloads
```

**PowerShell**

```powershell
Invoke-WebRequest "https://parallax-labs.org/get/school-guard.rsc" -UseBasicParsing -OutFile school-guard.rsc
```

2. In WinBox, connect to **ap-01** first. Click **Files** and drag
   **school-guard.rsc** from Downloads into the Files window. Click **New
   Terminal** and run:

**New Terminal (ap-01)**

```
:global velaGuard "on"
```

**New Terminal (ap-01)**

```
/import file-name=school-guard.rsc
```

   **You should see:** **School guard is ON on ap-01.**

3. In WinBox, connect to **rsw-01**. Drag **school-guard.rsc** into its
   Files window too, click **New Terminal** and run the same two lines:

**New Terminal (rsw-01)**

```
:global velaGuard "on"
```

**New Terminal (rsw-01)**

```
/import file-name=school-guard.rsc
```

   **You should see:** **School guard is ON on rsw-01**, with the two
   addresses workstations can reach.

4. On the test laptop from step 8, still on vela-lab, open **PowerShell**
   and run these two lines:

**PowerShell (test laptop)**

```powershell
Test-NetConnection 10.44.0.10 -Port 8040
```

**PowerShell (test laptop)**

```powershell
Test-NetConnection 10.44.0.1 -Port 8291
```

   **You should see:** **TcpTestSucceeded : True** for the first and
   **False** for the second.

5. Reload the dashboard on the test laptop. On adm-01, **Event stream**
   still shows the laptop's address in both directions, so the sensor still
   sees the lab Wi-Fi.

The guard stays on after a restart. **Turn it off** for a lab that puts a
lab device (such as ep-04) on the lab Wi-Fi, or anything other than ap-01 on
rsw-01 port 6: run the same lines with "off" in place of "on". Turn it back
on before school workstations join again.

While the guard is on, WinBox **Neighbors** on adm-01 no longer lists ap-01.
Type its address, **10.44.0.3**, in **Connect To**
instead.

## Part E: student workstations

**Stop here if step 9 did not pass.** School workstations join only with the
school guard on.

### Step 10. Join the lab Wi-Fi and run the two-network check

On each workstation, with its Ethernet still connected to the school
network:

1. Click the network icon in the taskbar, choose **vela-lab**, tick
   **Connect automatically** only if school IT allowed it, click
   **Connect** and type the class key.
2. Open **PowerShell** (not as administrator) and run the three checks
   below.

Default routes (exactly one, on Ethernet):

```
Get-NetRoute -DestinationPrefix 0.0.0.0/0 | Format-Table InterfaceAlias, NextHop
```

IP forwarding (should list nothing):

```
Get-NetIPInterface -AddressFamily IPv4 | Where-Object Forwarding -eq Enabled
```

Network bridge (should list nothing):

```
Get-NetAdapter | Where-Object InterfaceDescription -like "*Bridge*"
```

| Check | Pass |
|---|---|
| Default routes | One row, InterfaceAlias is the Ethernet adapter |
| IP forwarding | No rows |
| Mobile hotspot | Settings → Network & internet → Mobile hotspot shows **Off** |
| Network bridge | No rows |
| Wi-Fi address | ipconfig shows 10.44.0.2xx on Wi-Fi, Default Gateway blank |

Any failure: disconnect the workstation from vela-lab and report it to
school IT before the class uses the lab. Run the check again after every
school image update.

3. Open http://10.44.0.10:8040 in the browser. Students open Vela by
   address; there is no lab DNS.

## What's real in this lab

sen-N1 captures a real copy of everything ap-01 passes to the wired lab:
students' browser sessions to vela-01 and any lab exercise traffic. Traffic
between two workstations never reaches the wire (client isolation), and
nothing on the school Ethernet is ever seen. Vela will also record each
workstation's own background chatter on the lab Wi-Fi, such as Windows
name-lookup broadcasts that carry device names. That is LIVE data: it
stays on vela-01 and never goes into a repository.

## Troubleshooting

| Problem | Fix |
|---|---|
| Workstations stopped reaching the dashboard after step 9 | vela-01 must be in rsw-01 **port 5**: the guard lets the Vela server through on that port only |
| A workstation can't open a practice target other than ep-10 | Turn the guard on again with a list. On rsw-01, run :global velaTargets "10.44.0.70,10.44.0.71" (your addresses) before the two lines in step 9 |
| "a lab profile is still on" in step 9 | Reset the lab's profile first ([range tools](../range-tools.md)), then turn the guard on |
| Workstation loses internet after joining vela-lab | Step 10's route check shows a default route on Wi-Fi. Disconnect from vela-lab, run rsw-check on rsw-01 (step 1) and fix what it reports, reconnect |
| No events from Wi-Fi clients | On rsw-01: run rsw-check (step 1); its mirror lines must PASS. On sen-N1: sudo vela-check; the capture adapter line must PASS |
| Workstation can't open 10.44.0.10:8040 | ipconfig: Wi-Fi must show 10.44.0.2xx. If it shows 169.254.x.x, rsw-01's DHCP server didn't answer: check ap-01's cable is in port 6 |
| ap-01 doesn't appear in Neighbors | With the school guard on this is normal: connect to 10.44.0.3 by address. Guard off: check the cable is in port 6 and ap-01's light is on. On rsw-01: /interface ethernet poe print should show ether6 powered-on |

## What the school guard does not cover

It goes by address and port. A device on another lab port that takes the
practice target's address is let through to the workstations, so do not run
the arp-path play against ep-10 while school workstations are joined. A
device that pretends to be vela-01 is blocked, because the guard accepts
vela-01 only on port 5.
