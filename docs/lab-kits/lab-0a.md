# Lab 0A: Hello, Vela! (standalone Pi)

The fastest way to see Vela working: **one Raspberry Pi runs the whole
stack**, and you watch it from your own PC's web browser. Allow under an
hour, most of it waiting for the install.

> **Honest note.** This is Vela squeezed into one box. The sensor, the event
> store and the dashboard all share one Pi, and it watches a recorded
> practice attack (**TEST** mode), not a real network. That is perfect for
> learning the dashboard. Real deployments give each job its own box.

**Devices**

| Device | Role | Hardware | Qty | Notes |
|---|---|---|---|---|
| vela-01 | **Standalone Vela**: sensor, event store and dashboard in one box | Raspberry Pi 5, 4 GB or larger | 1 | [Raspberry Pi 5](https://www.raspberrypi.com/products/raspberry-pi-5/) |
| adm-01 | **Admin console**: you run everything from here | A Windows PC | 1 | Your own PC with Wi-Fi and a web browser |

**Parts**

| Part | For | Qty | Notes |
|---|---|---|---|
| Pi power supply | vela-01 | 1 | Official 27 W USB-C. [Product page](https://www.raspberrypi.com/products/27w-power-supply/) |
| Active Cooler | vela-01 | 1 | Official cooler for Pi 5. [Product page](https://www.raspberrypi.com/products/active-cooler/) |
| microSD card | vela-01 | 1 | 32 GB or larger, A2 class |
| Update network | vela-01, adm-01 | 1 | Wi-Fi for the install. See [Getting software into a closed lab](../closed-lab-updates.md) |

No Ethernet cables and no network gear: the Pi and adm-01 meet on the
update network's Wi-Fi.

**How the data flows:**

```flow
vela-01 | Practice traffic (TEST) | server    | plays a recorded attack story
vela-01 | Sensor (Detego)         | appliance | spots the attack
vela-01 | Dashboard (Revelo)      | server    | stores and shows it
adm-01  | Admin console           | endpoint  | views it in a web browser
note: Everything except adm-01 runs inside one Pi. In TEST mode Vela watches no real traffic.
```

---

## Build it

### Step 1. Flash the card (vela-01)

On adm-01, open **Raspberry Pi Imager**
(get it from https://www.raspberrypi.com/software/). Put the microSD card in
adm-01.

Choose:

- Device: **Raspberry Pi 5**
- OS: **Raspberry Pi OS (other) → Raspberry Pi OS Lite (64-bit)**
- Storage: the microSD card

When it asks about OS customisation, click **Edit settings** and fill in:

- Hostname: **vela-01**
- Username: **parallax**, and a password you will remember
- Wireless LAN: your **update network** name and password, country **US**
- Locale: time zone **America/Los_Angeles**, keyboard **us**
- Services tab: **Enable SSH**, use password authentication

Click **Save**, then **Yes** to write.

**You should see:** "Write Successful" after about 5 minutes.

### Step 2. First boot

Put the card in the Pi. Fit the Active Cooler. Turn on your update network.
Plug in the Pi's power.

Connect adm-01 to the same update network. Wait 3 minutes.

**You should see:** the Pi listed as a connected device on your update
network.

### Step 3. Log in to vela-01

On adm-01, open **PowerShell** and run:

```
ssh parallax@vela-01.local
```

Type **yes** if it asks about a fingerprint, then your password.

**You should see:** a prompt ending in

```
parallax@vela-01:~ $
```

### Step 4. Install Vela (one line)

In the same PowerShell window (you are now on vela-01), run:

```
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role station --name vela-01
```

(In the installer, "--role station" installs the sensor together with its
own event store and dashboard, which is exactly the standalone stack.
Renaming that option is an open item.)

It takes **20 to 30 minutes**.

**You should see at the end:** lines starting with "== 6/6" and no red
error, then the prompt again.

### Step 5. Check Vela is running

In the same window, run:

```
curl -s localhost:8040/api/health; echo
```

**You should see:** a line that contains both of these:

```
"ok": true
```

```
"mode": "TEST"
```

### Step 6. Open the dashboard: Hello, Vela!

On adm-01, open a web browser and go to:

```
http://vela-01.local:8040
```

**You should see:** the Vela dashboard with the **TEST** banner and a
dashed line under the top bar. The story bar at the top walks through a
practice attack, one step about every 40 seconds: **Quiet**, **Recon**,
**Password guessing**, **Web attack**, **Objective reached**. Alerts appear
as each step plays. Then the story starts again.

**Vela works.**

### Step 7. First exercise: read the story

1. Wait for the story bar to show **Quiet**.
2. Watch one full loop (about 4 minutes) without clicking anything.
3. Write down which step produces the **first alert that is not LOW**, and
   what that alert says.
4. Read the hint under each step in the story bar. Did the alerts match
   the hint?

**You should see:** only LOW alerts during Quiet, and stronger alerts once
the attacker starts working.

## Done

Lab 0A is complete. To shut the Pi down safely, in PowerShell on vela-01
run:

```
sudo shutdown -h now
```

---

## Reference

### If something goes wrong

| Problem | Fix |
|---|---|
| ssh can't find vela-01.local | Wait 2 more minutes. Still failing: on your update network's list of connected devices, find the Pi's address and use ssh parallax@ followed by that address |
| The install stops with an error | Run the same install line again; it is safe to repeat |
| Step 5 prints nothing | Vela is still starting. Wait 2 minutes, then run sudo systemctl status vela and check it says "active" |
| The browser can't open vela-01.local | Check adm-01 is on the same update network. Try http:// followed by the Pi's address and :8040 |
| The story bar never moves | Run sudo systemctl restart vela and reload the page after 2 minutes |

### Why TEST mode only

TEST mode plays recorded, made-up traffic inside the Pi and captures nothing
from any network, so it is safe on any update network. Watching real
traffic (LIVE mode) needs a closed lab network that your organization
controls, with written authorization (hard rule 1 in
[SPEC.md](../../SPEC.md)).

### Authorization

Vela is for authorized educational networks only. This lab watches no
network at all. Classroom use still follows
[classroom-use.md](../classroom-use.md).

### Official links

- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- Active Cooler: https://www.raspberrypi.com/products/active-cooler/
- 27W USB-C power supply: https://www.raspberrypi.com/products/27w-power-supply/
- Raspberry Pi documentation: https://www.raspberrypi.com/documentation/computers/getting-started.html
