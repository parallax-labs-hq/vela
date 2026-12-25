# Check that the lab is ready for class

One command on vela-01 checks the whole lab in about a minute. It ends with
**READY FOR CLASS** or **NOT READY**, and every problem comes with its fix.

> **Status: DRAFT, not yet run on real gear (2026-12-25).** Tested on two
> virtual MikroTik switches with a real sensor and planted faults.

> **Only on a lab network you control.** The check runs in LIVE mode only,
> out of the lab port only. It stops if the router is not the one you
> confirmed as your lab's. Never confirm a school or home network.

| It looks for | Example |
|---|---|
| Missing devices | ep-03 is off, or its cable is loose |
| Wrong or duplicate addresses | Two devices are both 10.44.0.61, or one was left in a lab zone |
| A stray router | A home router, or a laptop, is handing out addresses |
| The internet leaking in | A laptop on the lab network is sharing its other connection |
| Slow or faulty links | A bad cable drops traffic or runs at 100 Mbps |
| Blind sensors | sen-N1 is on, but its capture cable is out |

It changes nothing on any device.

## Set it up once

### Step 1. Update vela-01

1. Unplug vela-01's lab cable and plug in the USB adapter for the **update
   network**.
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

   **You should see:** **vela-ready** in the list of commands near the end.

3. Unplug the USB adapter and plug the lab cable back in.

### Step 2. Switch vela-01 to LIVE

LIVE needs your administrator's sign-off
([classroom use](../classroom-use.md)).

1. Open the settings file:

**Debian (vela-01)**

```
sudo nano /etc/vela/vela.env
```

2. Change the **VELA_MODE** line so it reads:

```
VELA_MODE=LIVE
```

3. Press **Ctrl+O**, **Enter**, then **Ctrl+X**.
4. Restart Vela and wait 30 seconds:

**Debian (vela-01)**

```
sudo systemctl restart vela
```

### Step 3. Save the devices your class needs

1. Turn on every device your class uses, and wait 2 minutes.
2. Run:

**Debian (vela-01)**

```
sudo vela-ready save
```

3. It asks if this is your lab. Type **yes** only if it is.

**You should see:** **Saved**, the number of devices, and their names. Check
that none is missing from the line. If one is, check its cable and run the
line again.

## Before class

Run:

**Debian (vela-01)**

```
sudo vela-ready
```

**You should see:** **READY FOR CLASS** as the last line.

| Line | Meaning |
|---|---|
| **PASS** | Good |
| **NOTE** | For your information |
| **WARN** | Works, but look at it |
| **FAIL** | Fix it before class. The **Fix** line under it says how |

After a fix, run it again.

> **px Hack: Run it while the room is empty.** Ten minutes before class is
> enough time to swap a cable. It is also a good last step after you
> move or add gear.

## Other commands

| To | Run |
|---|---|
| Check only this server (any mode, asks the network nothing) | sudo vela-ready --server-only |
| Show the saved devices | sudo vela-ready list |
| Take one device off the list | sudo vela-ready forget ep-03 |
| Save the list again after adding or replacing a device | sudo vela-ready save |
| Confirm a new or reset router | sudo vela-ready confirm |

## Also check the switch ports (optional)

With [real cables on the Network Map](network-map-cables.md) turned on,
vela-ready also reads the speed and the errors of every switch port. Without
it, vela-ready tests each link with pings and says that port speeds were not
checked.

## Troubleshooting

| You see | Do this |
|---|---|
| **command not found** | Do step 1 again |
| **Vela is in TEST mode here** | Do step 2 again |
| **the router here is not the one you confirmed** | Check that the cable goes to your own rsw-01. If you replaced or reset the router, run sudo vela-ready confirm |
| **the lab router does not answer** | Check that rsw-01 is on, and that vela-01's cable is in its port ether5 |
| **leads to the internet, so this looks like a home or school network** | Unplug that cable. The lab port only ever goes to rsw-01 |
| A device is **missing**, but it is on | Run sudo vela-check on that device |
| **used twice** during a lab about address attacks | The lab is still running. Clear it, then check again |
| **saw only the test traffic sent to itself** | Expected if sen-N1 has no capture adapter. With one, check its cable to rsw-01 ether7 |

## What it sends

| What | Why |
|---|---|
| ARP questions for every 10.44.0.x address and six common router addresses | To find devices, duplicates and stray routers |
| One request for an address (DHCP), sent twice; the address is not taken | To see who hands out addresses |
| 20 pings to each device | To find links that lose traffic |
| A name lookup with a made-up name to each device | The sensors must report it |
| A ping and a connection attempt to 1.1.1.1 and 9.9.9.9 through each device | In a closed lab they go nowhere. An answer means a way out |

Until the router proves to be yours, it sends only ARP questions for the
router's own address.

**Limits.** A device that forwards traffic but does not translate addresses
can lead out without being noticed. Devices with a lab zone's address that
stay silent show as missing. Vela stores the test lookups with its other
events.

**Cost on a Raspberry Pi 5 (estimate):** 20 MB of memory and a few seconds of
one core per run, a few kilobytes of storage, and no heat you would notice.
Nothing runs between checks.

## Official links

- [MikroTik: DHCP](https://help.mikrotik.com/docs/spaces/ROS/pages/24805500/DHCP)
- [Suricata: EVE JSON output](https://docs.suricata.io/en/latest/output/eve/eve-json-output.html)
