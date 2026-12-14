# Add classroom Wi-Fi to a station

Student workstations stay on the school network over Ethernet, for
internet and everything else students already use, and join a separate
**lab Wi-Fi** that reaches only Vela. Vela watches only the lab side.

> **Status: DRAFT, not yet run on hardware (2026-12-14).** Design record:
> [ADR 0004](../decisions/0004-classroom-wifi-lab.md) (proposed). Commands
> marked *(verify)* have not been tested on this exact gear. Do not use
> this guide with students until it has been run once end to end and this
> notice is removed.

This guide starts from a finished [Reference station](reference-station.md) reference
station: rsw-01, sen-N1, arx and adm-01 built and working in LIVE mode.

## Before you start: approvals

Get these **in writing** before any hardware goes into the classroom.
Keep the signed copies with the station's records.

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
| rsw-01 | **Router and switch**: the closed lab network | MikroTik RB5009UPr+S+IN | 1 | From the Reference station. Powers ap-01 over the cable (PoE) |
| ap-01 | **Access point**: the lab Wi-Fi | MikroTik [cAP ax](https://mikrotik.com/product/cap_ax) | 1 | Powered by rsw-01; no power supply needed |
| sen-N1 | **Sensor** | [Pi 4GB kit](../pi-kit.md) | 1 | From the Reference station guide, plus a USB Ethernet adapter |
| USB Ethernet adapter | sen-N1's capture port | USB 3, gigabit, Realtek RTL8153 or ASIX AX88179 chip | 1 | Both chips work in Raspberry Pi OS with no driver install |
| arx | **Server** | [PC](../pi-kit.md#pc) | 1 | From the Reference station |
| adm-01 | **Admin console** | [PC](../pi-kit.md#pc) (Windows) | 1 | From the Reference station. Never joins the lab Wi-Fi |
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
| 1 to 4 | Reference station's cables | Ethernet | rsw-01 ports 2 to 5 | Already connected |
| 5 | ap-01, Ethernet port (PoE in) | Ethernet | rsw-01 port 6 (ether6) | Step 5 |
| 6 | sen-N1, USB Ethernet adapter | Ethernet | rsw-01 port 7 (ether7) | Step 8 |
| 7 | Each student workstation | Wi-Fi | SSID **vela-lab** on ap-01 | Step 12 |
| none | Each student workstation, Ethernet | Ethernet | the school network, as today | not changed |
| none | rsw-01 port 1 (ether1, internet port) | none | **stays empty** | |

## Lab addresses

| Device | Lab address | Subnet mask | Gateway | Set in |
|---|---|---|---|---|
| rsw-01 | 10.44.0.1 | 255.255.255.0 (/24) | (it is the router) | Reference station |
| ap-01 | 10.44.0.3 | 255.255.255.0 (/24) | none | Step 6 |
| arx | 10.44.0.10 | 255.255.255.0 (/24) | none | Reference station |
| sen-N1 | 10.44.0.21 | 255.255.255.0 (/24) | none | Reference station |
| sen-N1 capture port | **no address** | | | Step 9 |
| adm-01 | 10.44.0.51 | 255.255.255.0 (/24) | none | Reference station |
| Student workstations | rsw-01 hands out 10.44.0.200 to .254 on the lab Wi-Fi | 255.255.255.0 (/24) | **none** | Steps 2 and 12 |

55 automatic addresses cover a class of up to 55 workstations.

## Part A: rsw-01

### Step 1. Sign in to rsw-01

1. Connect adm-01 to rsw-01 port 2, as in the Reference station.
2. Open **WinBox** on adm-01. In the **Connect To** box type
   10.44.0.1. **Login:** admin. **Password:** the admin password you
   set in the Reference station. Click **Connect**.
3. Click **New Terminal** in the left menu.

### Step 2. Lab DHCP: an address only, no gateway, no DNS

Paste this line and press Enter:

```
/ip dhcp-server network set [find] gateway="" dns-none=yes
```

This makes rsw-01 hand out lab addresses with **no gateway and no DNS
server**, so a workstation's internet and name lookups stay on its school
Ethernet. *(verify: a workstation's route table in step 12 shows no
default route on Wi-Fi.)*

### Step 3. Free port 7 for the sensor's capture cable

```
/interface bridge port remove [find interface=ether7]
```

Port 7 leaves the lab bridge, so it carries only the mirror copy.

### Step 4. Mirror ap-01's port to port 7

```
/interface ethernet switch set switch1 mirror-source=ether6 mirror-target=ether7
```

Every frame in and out of port 6 (ap-01) is copied to port 7 (sen-N1's
capture port). *(verify: both directions appear in step 11.)*

**You should see:** both commands return to the prompt with no message.

## Part B: ap-01

### Step 5. Connect ap-01

1. Plug a cable from ap-01's Ethernet port into rsw-01 **port 6**. rsw-01
   powers ap-01 through the cable.
2. Wait 2 minutes, until ap-01's light stays on.

### Step 6. Reset ap-01 and set it up as a plain access point

1. In WinBox, click **Neighbors**. Click the row for the cAP ax (Identity
   **MikroTik**, Board **cAP ax**). **Login:** admin. **Password:** the
   one printed on ap-01's sticker. Click **Connect**.
2. If asked, set a new admin password and write it down.
3. Click **New Terminal** and run:

```
/system reset-configuration no-defaults=yes skip-backup=yes
```

4. Type **y** to confirm. ap-01 restarts with no settings. Wait 2 minutes.
5. In **Neighbors**, click ap-01's row again and connect with **Login:**
   admin and the same password as before *(verify)*.
6. Click **New Terminal** and paste these lines, one at a time. Replace
   LAB-WIFI-KEY with a key of 16 or more characters that you write down
   for the class (never commit it anywhere):

```
/system identity set name=ap-01
/interface bridge add name=bridge auto-mac=no
/interface bridge port add bridge=bridge interface=ether1
/interface bridge port add bridge=bridge interface=wifi1
/ip address add address=10.44.0.3/24 interface=bridge
/interface wifi set wifi1 configuration.mode=ap configuration.ssid=vela-lab configuration.country="United States" security.authentication-types=wpa2-psk,wpa3-psk security.passphrase=LAB-WIFI-KEY datapath.client-isolation=yes disabled=no
/interface wifi set wifi2 disabled=yes
```

| Setting | Value | Why |
|---|---|---|
| Identity | ap-01 | Role name |
| Bridge members | ether1 and wifi1 | Wi-Fi clients reach the wired lab through rsw-01 |
| ap-01's address | 10.44.0.3/24, no gateway | Same address in every lab |
| wifi1 (5 GHz) | mode ap, SSID vela-lab, country United States | One lab SSID |
| Security | WPA2-PSK and WPA3-PSK, the class key | Works with every current Windows PC |
| Client isolation | yes | Workstations can't reach each other over the lab Wi-Fi |
| wifi2 (2.4 GHz) | disabled | Less interference with the school's own Wi-Fi |
| DHCP server on ap-01 | none | rsw-01 hands out every lab address |

**You should see:** the prompt change to [admin@ap-01] >.

### Step 7. Check channel and power with school IT

In WinBox, open **WiFi → wifi1 → Channel**. Set **Frequency** to the
channel school IT approved, then **OK**. If school IT named a transmit
power, set it on the **Configuration** tab, **Tx Power** field.

## Part C: sen-N1's capture port

### Step 8. Plug in the adapter

1. Plug the USB Ethernet adapter into one of sen-N1's **blue** USB 3 ports.
2. Plug a cable from the adapter into rsw-01 **port 7**.

### Step 9. Bring the capture port up with no address

From adm-01, open PowerShell and sign in to sen-N1:

```
ssh parallax@10.44.0.21
```

Find the adapter's name (it starts with **enx** or **eth1**):

```
ip -br link
```

Create a connection that brings it up with no address. Replace
ADAPTER with the name from the last command:

```
sudo nmcli con add type ethernet ifname ADAPTER con-name vela-mirror ipv4.method disabled ipv6.method disabled
```

### Step 10. Point Vela at the capture port

```
sudo nano /etc/vela/vela.env
```

Change this line so it reads exactly (ADAPTER as above):

```
VELA_CAPTURE_IFACE=ADAPTER
```

Leave the other LIVE lines from the Reference station as they are written there:
VELA_MODE=LIVE, VELA_LIVE_ACK=lab-network-only, VELA_LAB_GATEWAY=no.
Save: **Ctrl+O**, **Enter**, **Ctrl+X**. Then:

```
sudo systemctl restart vela
```

### Step 11. Check the mirror

On adm-01, open http://10.44.0.10:8040. Join one test laptop (not a
student workstation) to **vela-lab** and open the same address on it.

**You should see:** events from the laptop's address (10.44.0.2xx) to
10.44.0.10 in **Event stream**, in both directions.

## Part D: student workstations

### Step 12. Join the lab Wi-Fi and run the two-network check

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
students' browser sessions to arx and any lab exercise traffic. Traffic
between two workstations never reaches the wire (client isolation), and
nothing on the school Ethernet is ever seen. Vela will also record each
workstation's own background chatter on the lab Wi-Fi, such as Windows
name-lookup broadcasts that carry device names. That is LIVE data: it
stays on arx and never goes into a repository.

## Troubleshooting

| Problem | Fix |
|---|---|
| Workstation loses internet after joining vela-lab | Step 12's route check shows a default route on Wi-Fi. Disconnect from vela-lab, re-run step 2 on rsw-01, reconnect |
| No events from Wi-Fi clients | On rsw-01: /interface ethernet switch print should show mirror-source ether6 and mirror-target ether7. On sen-N1: ip -br link shows the adapter UP |
| Workstation can't open 10.44.0.10:8040 | ipconfig: Wi-Fi must show 10.44.0.2xx. If it shows 169.254.x.x, rsw-01's DHCP server didn't answer: check ap-01's cable is in port 6 |
| ap-01 doesn't appear in Neighbors | Check the cable is in port 6 and ap-01's light is on. On rsw-01: /interface ethernet poe print should show ether6 powered-on |
