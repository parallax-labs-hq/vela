# Show the real cables on the Network Map

The Network Map starts by guessing which cable goes where. This guide lets
Vela read the port tables of rsw-01 and sw-01, so the map shows which device
is on which port. Vela only reads. It cannot change a switch. Allow about 20
minutes.

> **Status: DRAFT, not yet run on real gear (2026-12-24).** Every step was
> tested on two virtual RouterOS 7.24.8 switches and a Debian 13 machine.

> **Only on a lab network you control.** Vela reads no switch outside the lab
> addresses (10.44.x.x). Never use this on a school network.

You need rsw-01, vela-01 and adm-01 built and connected. sw-01 is optional.

| Device | Address | px address (demo devices) |
|---|---|---|
| rsw-01 | 10.44.0.1 | 10.44.0.101 |
| sw-01 | 10.44.0.2 | 10.44.0.102 |
| vela-01 | 10.44.0.10 | 10.44.0.110 |

## Part A: get the files

### Step 1. Update vela-01

1. Put vela-01 on the **update network**: unplug the lab cable and plug in
   the USB adapter.
2. Log in at its keyboard and run the line for the way you installed it.

   Installed with the **auto-install USB**:

**Debian (vela-01)**

```
sudo vela-firstboot --update
```

   Installed **by hand**:

**Debian (vela-01)**

```
for s in vela-setup.sh vela-check.sh; do curl -fsSL -H "Accept: application/vnd.github.raw" -o $s https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts/$s; done; sudo bash vela-setup.sh --update
```

   **You should see:** **vela-wiring** in the list of commands near the end.

3. Unplug the USB adapter and plug the lab cable back in.

### Step 2. Download the switch script

On adm-01, joined to the update network, open **PowerShell** and run:

**PowerShell**

```powershell
cd $env:USERPROFILE\Downloads
```

**PowerShell**

```powershell
Invoke-WebRequest "https://api.github.com/repos/parallax-labs-hq/vela/contents/scripts/routeros/snmp-read.rsc" -Headers @{ Accept = "application/vnd.github.raw" } -OutFile snmp-read.rsc
```

**You should see:** **snmp-read.rsc** in Downloads. Put adm-01 back on the lab
network.

## Part B: let Vela read the switches

### Step 3. Make up a read key

The read key is a password that only Vela and the switches share. Use 12 to
64 letters, digits, dots, dashes or underscores, with no spaces. Use the same
key on every switch, and don't reuse another password. Keep it with the
range's other passwords.

### Step 4. Run the script on rsw-01

1. Open **WinBox** and connect to **10.44.0.1** (px: 10.44.0.101).
2. Click **Files** and drag **snmp-read.rsc** from Downloads into the Files
   window.
3. Click **New Terminal**. Type this line with your own key between the
   quotes:

**New Terminal (rsw-01)**

```
:global velaReadKey "YOUR-READ-KEY"
```

4. Then run:

**New Terminal (rsw-01)**

```
/import file-name=snmp-read.rsc
```

**You should see:** **OK rsw-01: vela-01 can read the port tables**.

### Step 5. Run the script on sw-01

Skip this step if your range has no sw-01.

1. In WinBox, connect to **10.44.0.2** (px: 10.44.0.102).
2. Click **Files** and drag **snmp-read.rsc** from Downloads into the Files
   window.
3. Click **New Terminal**. Type this line with the same key:

**New Terminal (sw-01)**

```
:global velaReadKey "YOUR-READ-KEY"
```

4. Then run:

**New Terminal (sw-01)**

```
/import file-name=snmp-read.rsc
```

**You should see:** **OK sw-01: vela-01 can read the port tables**.

## Part C: turn it on

### Step 6. Start reading

Log in to vela-01 and run the line for your switches:

| Option | Fill in | What it does |
|---|---|---|
| Addresses | 10.44.0.1 10.44.0.2 | The switches to read. Demo devices: 10.44.0.101 10.44.0.102. No sw-01: only the first address |

**Debian (vela-01)**

```
sudo vela-wiring on 10.44.0.1 10.44.0.2
```

It asks two questions:

| Question | Type |
|---|---|
| Type yes to confirm it is yours | **yes** |
| The read key you typed into snmp-read.rsc | Your read key. Nothing shows while you type |

**You should see:** an **OK** line for each switch and the number of cables
found. Vela reads the switches again every minute, also after a restart.

### Step 7. Look at the map

On adm-01, open the dashboard, **http://10.44.0.10:8040** (px:
http://10.44.0.110:8040), sign in if it asks, and click **Map**.

**You should see:** solid lines with port names, such as ether5 next to
vela-01. Click a line to see how Vela knows. Wi-Fi links are dotted. A dashed line is still a guess.

### Step 8. Check it with one cable

Move ep-01's cable to a free port on the same switch, and wait two minutes.

**You should see:** ep-01's line on the map now shows the new port. Put the
cable back.

## Turn it off

1. Log in to vela-01 and run:

**Debian (vela-01)**

```
sudo vela-wiring off
```

   **You should see:** **Off. The key is deleted here**. The map keeps the
   last cables it saw.

2. In WinBox, connect to each switch, click **New Terminal** and run these two
   lines:

**New Terminal**

```
:global velaReadAction "remove"
```

**New Terminal**

```
/import file-name=snmp-read.rsc
```

   **You should see:** **SNMP off, vela-read removed**.

## Troubleshooting

This shows the last read of each switch:

**Debian (vela-01)**

```
sudo vela-wiring status
```

This lists every cable:

**Debian (vela-01)**

```
sudo vela-wiring show
```

| You see | Do this |
|---|---|
| **FAIL** and **no answer** | Check the switch's cable. Then do step 4 or 5 again on that switch, and step 6, with the same key. A wrong key also looks like no answer |
| **command not found** | Do step 1 again |
| **the snmp tools are missing** | Do step 1 again. vela-01 was not on the update network |
| **Unplug and plug in again** | A device moved to the other switch, and the switches still list its old port. Unplug its cable, wait five seconds and plug it back in |
| **Unknown switch** on the map | Several devices share one port. There is a switch there that Vela can't read |
| A device is missing | It has not sent anything lately. Ping it from adm-01 and wait two minutes |
| A device shows as a MAC address | Vela has not heard its address yet. Ping it from adm-01 and wait two minutes |

## What this changes

| Where | What |
|---|---|
| Each switch | SNMP version 3 on, signed (SHA1) and encrypted (AES), for one user, **vela-read**, that can only read and answers only vela-01 (10.44.0.10 and 10.44.0.110). The factory **public** community is closed |
| vela-01 | The service **vela-wiring** runs under its own limited user. The key is in a file only root can open. It also listens for ARP, the messages devices use to find each other's address, to match addresses to ports |
| Cost on a Raspberry Pi 5 | One short read a minute per switch, about 20 MB of memory, under 1 MB of storage, and no heat you would notice (estimated from a test on a PC) |

## Official links

- [MikroTik: SNMP](https://help.mikrotik.com/docs/spaces/ROS/pages/8978519/SNMP)
- [MikroTik: Neighbor discovery](https://help.mikrotik.com/docs/spaces/ROS/pages/24805517/Neighbor+discovery)
- [Net-SNMP](http://www.net-snmp.org/)
