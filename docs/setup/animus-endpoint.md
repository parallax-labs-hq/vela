# Set up Animus on an endpoint

Vela looking inward at **one computer** instead of out at a network.
**ANIMUS** mode (Latin "mind, inner self") watches a machine from the
inside: what starts automatically, what runs as a service, which jobs are
scheduled, which user accounts exist and which programs are listening for
connections. It never captures network traffic.

In this lab a Raspberry Pi plays a **suspect endpoint**. You give it
Vela's host sensor, make harmless "suspicious" changes on it, and
investigate them from your admin console. Allow about an hour, most of it
waiting for the install.

> **First run.** This guide's first run on real hardware is in progress.
> If what you see differs from a "You should see" line, report it.

**Devices**

| Device | Role | Hardware | Qty | Notes |
|---|---|---|---|---|
| ep-01 | **Endpoint** under watch: the suspect machine, running Vela in ANIMUS mode | [Pi 4GB kit](../pi-kit.md) | 1 | A larger kit works too |
| adm-01 | **Admin console**: you investigate from here | [PC](../pi-kit.md#pc) (Windows) | 1 | Needs an Ethernet port; a USB Ethernet adapter works too |

**Connections** (Ethernet cables: 1, Cat 6, 1 to 2 m)

| Link | From | Type | To | Connected at |
|---|---|---|---|---|
| 1 | adm-01, Ethernet port | Ethernet | ep-01, Ethernet port | Step 6 |

A **Pi kit** or **PC** means a complete working computer, with everything it needs to run ([what's included](../pi-kit.md)). Labs count only Ethernet cables.

**The lab network** is a single Ethernet cable between adm-01 and ep-01.
No switch, no router, no internet. It carries only your view of the
dashboard; Animus does not watch it.

**Lab addresses** (fixed; each device sets its own)

| Device | Lab address | Subnet mask | Gateway |
|---|---|---|---|
| ep-01 | 10.44.0.61 | 255.255.255.0 (/24) | none |
| adm-01 | 10.44.0.51 | 255.255.255.0 (/24) | none |

These are the addresses every Vela lab gives these roles: the first
endpoint is always .61 and the admin console is always .51.

**How the data flows:**

```flow
ep-01  | Suspect machine              | endpoint  | gets harmless practice changes
ep-01  | Host sensor (Detego)         | appliance | asks osquery what changed, every minute
ep-01  | "This machine" view (Revelo) | server    | stores the changes and raises alerts
adm-01 | Admin console                | endpoint  | investigates over the lab cable
note: Animus reads ep-01's own records. No network traffic is captured, ever.
```

<details>
<summary><b>What's real in this lab.</b> Everything: real changes on a real machine, real detections.</summary>

The host sensor is **osquery**, an open-source
tool used across the industry that exposes a computer as database tables
(startup_items, systemd services, crontab, users, listening_ports). Every
minute Vela asks osquery five questions and compares the answers with the
first ones it got, called the **baseline**. Anything new raises an alert
with a plain-language explanation and its MITRE ATT&CK technique;
anything that disappears is recorded too. The practice changes in step 10
are real changes to ep-01, made harmless on purpose: a locked account, a
scheduled job that does nothing, and a tiny web server that only ep-01
itself can reach. Step 12 removes every one of them.

</details>

<details>
<summary><b>Choosing the hardware.</b> We use a Raspberry Pi 5 (4 GB) as the suspect; any 64-bit Debian-based machine you can wipe works.</summary>

We use a Raspberry Pi 5 (4 GB) as ep-01, the
same endpoint build Parallax Labs uses everywhere, so this ep-01 is ready
for other labs without reflashing. Any 64-bit Debian-based Linux machine
works if it has at least 4 GB of memory and a wired Ethernet port; Animus
itself needs only about 300 MB. Use a machine that holds nothing
you need: it is the suspect, and you will make changes to it. Steps 1 and
2 are Raspberry Pi specific. adm-01 is never the watched machine: the
admin console only investigates. It can be any PC with a wired port and a
web browser (the address steps show Windows).

</details>

<details>
<summary><b>Choosing names.</b> The suspect is an endpoint, so it is ep-01; demo devices add the px prefix and 100 to their address.</summary>

A computer people use is an endpoint, so
the suspect machine is ep-01. If you keep demo devices on the same
network as student lab devices, add the px prefix to every name: px-ep-01
and px-adm-01. Use the prefixed name everywhere the guide shows the plain
one, including the hostname in step 1, the name in the install line and
the .local address in step 3. Prefixed devices also add 100 to their lab
address, so px-ep-01 is 10.44.0.161 and px-adm-01 is 10.44.0.151.

</details>

<details>
<summary><b>Before you start: software.</b> Installed once over a temporary update network that step 7 closes.</summary>

ep-01 needs its software installed once:
osquery (from its official releases) and Vela. Installing is not part of
the lab: it uses a temporary update path that is closed again before the
lab begins (see [Getting software into a closed lab](../closed-lab-updates.md)).
Steps 1 to 4 install over a temporary Wi-Fi update network; step 7 closes
it.

</details>

<details>
<summary><b>Authorization.</b> Watch only a computer your organization owns, or one whose owner gave written consent.</summary>

Animus records what is installed and
running on a computer. Monitor only computers your organization owns or
is authorized to monitor; a person's own computer needs their written
consent (and a parent's where policy requires it). Vela will not start
until you confirm this in step 8. Host data stays on ep-01 and never goes
into a repository ([classroom-use.md](../classroom-use.md)).

</details>

<details>
<summary><b>Already built ep-01?</b> Keep it: skip steps 1, 2 and 5, and use the update path for step 4 only.</summary>

ep-01 is built the same way in every Vela
lab guide (Raspberry Pi OS Lite 64-bit, user parallax, hostname ep-01,
lab address 10.44.0.61 in the NetworkManager connection vela-lab). If you
built it for the Reference station guide, do not reflash it:

1. Skip steps 1 and 2. Plug ep-01 straight into adm-01 with the lab cable
   (step 6) and log in with ssh parallax@10.44.0.61.
2. For step 4 only, give ep-01 the update network: run sudo nmcli radio
   wifi on, then sudo nmcli dev wifi connect "UPDATE-NETWORK-NAME"
   password "UPDATE-NETWORK-PASSWORD" with your update network's name and
   password. Run the step 4 install line, then sudo nmcli radio wifi off.
3. Skip step 5 (the lab address is already set) and continue at step 8.

</details>

<details>
<summary><b>What stays on ep-01 afterwards.</b> Animus is installed but stopped; ep-01 is a plain endpoint again.</summary>

Step 13 stops Animus and removes every
practice change, so ep-01 goes back to being an ordinary endpoint with its
lab address. osquery and Vela stay installed (in /opt/vela, with the
services switched off) so a later Animus session needs only the start line
from step 8. Nothing needs reflashing.

</details>

---

## Install the software

### Step 1. Flash the card (ep-01)

On adm-01, open **Raspberry Pi Imager**
(get it from https://www.raspberrypi.com/software/). Put the microSD card in
adm-01.

Choose:

- Device: **Raspberry Pi 5**
- OS: **Raspberry Pi OS (other) → Raspberry Pi OS Lite (64-bit)**
- Storage: the microSD card

When it asks about OS customisation, click **Edit settings** and fill in:

- Hostname: **ep-01**
- Username: **parallax**, and a password you will remember
- Wireless LAN: your **update network** name and password, country **US**
  (for the install only)
- Locale: time zone **America/Los_Angeles**, keyboard **us**
- Services tab: **Enable SSH**, use password authentication
- Options tab: **Eject media when finished** ticked; **Play sound when finished** and **Enable telemetry** unticked

Click **Save**, then **Yes** to write.

**You should see:** "Write Successful" after about 5 minutes.

### Step 2. First boot

Put the card in ep-01's Pi 4GB kit. **Do not plug in the Ethernet cable
yet.** Turn on your update network. Plug in the Pi's power.

Connect adm-01 to the same update network. Wait 3 minutes.

**You should see:** the Pi listed as a connected device on your update
network.

### Step 3. Log in to ep-01

On adm-01, open **PowerShell** and run:

```
ssh parallax@ep-01.local
```

Type **yes** if it asks about a fingerprint, then your password.

**You should see:** a prompt ending in

```
parallax@ep-01:~ $
```

### Step 4. Install Vela in ANIMUS mode (one line)

In the same PowerShell window (you are now on ep-01), run:

```
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role animus --name ep-01
```

It installs osquery and Vela, and sets up Vela's two services without
starting them. It takes about **5 minutes**.

**You should see at the end:**

```
== Installed. Not started: Animus starts only after you confirm ownership or consent:
```

## Build the lab

### Step 5. Give ep-01 its lab address

Still on ep-01, run this one line:

```
sudo nmcli con add type ethernet ifname eth0 con-name vela-lab ipv4.method manual ipv4.addresses 10.44.0.61/24 connection.autoconnect-priority 10
```

It gives ep-01's Ethernet port the fixed lab address 10.44.0.61 and makes
that the setting the port always uses. No gateway: the lab cable never
leads to the internet.

**You should see:** a line saying the connection "vela-lab" was added.

### Step 6. Cable the lab and give adm-01 its lab address

1. Plug the Ethernet cable into ep-01 and into adm-01.
2. On adm-01, open **Settings → Network & internet → Ethernet**.
3. Next to **IP assignment**, click **Edit**, choose **Manual**, turn on
   **IPv4**, and fill in:
   - IP address: **10.44.0.51**
   - Subnet mask: **255.255.255.0**
   - Gateway: **empty**
   - Preferred DNS: **empty**, and its DNS over HTTPS: **Off**
   - Alternate DNS: **empty**, and its DNS over HTTPS: **Off**

   Leave the **IPv6** switch **off**.
4. Click **Save**.

**You should see:** the Ethernet page shows the IPv4 address 10.44.0.51.

### Step 7. Log in over the lab cable and close the update path

1. In PowerShell, type **exit** to leave the old session.
2. Disconnect adm-01 from the update network and turn the update network
   off.
3. Log in again, this time over the lab cable:

```
ssh parallax@10.44.0.61
```

   Type **yes** if it asks about a fingerprint, then your password.

4. Turn ep-01's Wi-Fi off, so it stays off the update network:

```
sudo nmcli radio wifi off
```

**You should see:** the prompt ending in parallax@ep-01:~ $ again. From
now on adm-01 and ep-01 talk only over the lab cable.

## Start Animus

### Step 8. Start Vela in ANIMUS mode

Only on a computer your organization owns, or whose owner gave written
consent, run:

```
sudo vela-animus start --ack owner-or-consent --bind 10.44.0.61
```

What each part means:

- **start**: start the host sensor and the dashboard.
- **--ack owner-or-consent**: your confirmation that ep-01 is yours or its
  owner consented. Vela will not start without it.
- **--bind 10.44.0.61**: the dashboard answers only on ep-01's lab
  address, so adm-01 can reach it over the lab cable.

**You should see:**

```
== Vela ANIMUS is running as ep-01.
```

```
== Dashboard: http://10.44.0.61:8040/#machine
```

## Hello, Vela!

### Step 9. Open the dashboard

On adm-01, open **Brave** (or any current browser) and go to:

```
http://10.44.0.61:8040/#machine
```

**You should see:**

- The **ANIMUS · THIS MACHINE** banner with a ring symbol, and a dotted
  line under the top bar.
- **EP-01 · WATCHED MACHINE** next to the Vela name.
- Two views only: **This machine** and **Analyst**.
- In the **This machine** panel, within one minute: the system, processor,
  memory, time since restart, number of processes, CPU, memory used,
  temperature and free disk space,
  and under **What changed**: "No changes since the baseline yet."

**Vela works.** The first answers are the baseline, so nothing is an
alert yet.

### Step 10. Plant the suspicious changes

In PowerShell (on ep-01), run:

```
sudo vela-practice plant all
```

It makes three harmless changes, all named vela-practice: a locked local
account with no login shell, a scheduled job that runs a command that does
nothing, and a service running a tiny web server that only ep-01 itself
can reach.

**You should see:** three lines starting **== planted:**.

Watch the dashboard on adm-01. Animus checks once a minute; to see the
changes straight away, click **Check now** in the **This machine** panel.
Within one minute (about 5 seconds after Check now):

- **Alert queue:** **CRIT** VELA ANIMUS new local account, **HIGH** VELA
  ANIMUS new scheduled task, **HIGH** VELA ANIMUS new service and **MED**
  VELA ANIMUS new listening port. A **HIGH** new startup item may also
  appear, because the service is set to start at boot.
- **This machine → What changed:** a **+ NEW** line for each one.
- **ATT&CK techniques:** T1136 Create Account, T1053 Scheduled Task/Job
  and T1543 Create or Modify System Process.

### Step 11. Investigate

For each alert, in the **Alert queue**:

1. Click the alert and read **What happened**, **Why it matters** and
   **Check next**.
2. Open **Raw event (JSON)** and find **osquery.row**: the exact row
   osquery reported (the account name, the job's command, the service
   file, or the program and port).
3. Write one line in the note box: what it is, and whether it would
   survive a restart.
4. Click **Investigate**.

Then answer for yourself: which of the four changes would you remove
first on a real machine, and why?

**You should see:** each alert's triage shows **Investigating**.

### Step 12. Clean up

In PowerShell (on ep-01), run:

```
sudo vela-practice clean
```

**You should see:** **== cleaned: every vela-practice change is gone.**
Within one minute, **What changed** shows a **− GONE** line for each
change (click **Check now** to see them sooner). A removal is recorded,
not alerted. Resolve each alert with
**Resolve: true positive** and the note **Removed in step 12.**

Then, in the **This machine** panel, click **Host report**.

**You should see:** a new browser tab with the host report: ep-01's
facts, then a table of every change with its severity, ATT&CK technique,
triage and your notes. Save it with **Ctrl+S**; it is the write-up an
analyst hands over at the end of an investigation.

### Step 13. Stop Animus and hand ep-01 back

In PowerShell on ep-01, run:

```
sudo vela-animus stop
```

```
sudo vela-practice status
```

**You should see:** **== Stopped. The baseline is kept in
/var/lib/vela/host.**, then account, cron and service each followed by
**-** (nothing planted). ep-01 is a plain endpoint again, keeping its
name, its lab address and its software.

To shut ep-01 down safely, run:

```
sudo shutdown -h now
```

## Done

Animus on ep-01 is done; ep-01 is a plain endpoint again.

---

## Reference

### If something goes wrong

| Problem | Fix |
|---|---|
| Step 3: ssh can't find ep-01.local | Wait 2 more minutes. Still failing: on your update network's list of connected devices, find the Pi's address and use ssh parallax@ followed by that address |
| Step 4: "could not find the osquery package" | Check the update network has internet, then run the same line again; it is safe to repeat |
| Step 7: ssh to 10.44.0.61 times out | Check the cable is in both devices and that adm-01's Ethernet shows 10.44.0.51. On ep-01 (keyboard and screen), run nmcli con up vela-lab |
| Step 8: "the host sensor check failed" | The line above it says why. Report it with that line |
| Step 9: the browser can't open the dashboard | Check step 7 works first (ssh over the cable), then run sudo vela-animus status on ep-01: both services should say active |
| Step 10: "this is not an ANIMUS practice machine" | Do step 8 first |
| No alerts a minute after step 10 | Run sudo vela-practice status (all three should say planted), then sudo journalctl -u vela-animus-host -n 20 |
| Alerts you did not cause | Something else changed on ep-01 (an update, for example). Investigate it like the others: that is the job |

### What Animus watches

| Question (osquery table) | A new row means | ATT&CK technique |
|---|---|---|
| Startup items (startup_items) | A program will start at boot or sign-in | T1547 Boot or Logon Autostart Execution |
| Services (systemd unit files, via the file table) | A background program was installed | T1543 Create or Modify System Process |
| Scheduled jobs (crontab) | A command will run on a timer | T1053 Scheduled Task/Job |
| User accounts (users) | A new local account exists | T1136 Create Account |
| Listening ports (listening_ports) | A program now accepts connections | none |

### Why no network capture

Animus reads ep-01's own records. The listening-ports question reads
ep-01's own list of open ports, not packets. Watching network traffic is
LIVE mode, which needs a closed lab network your organization controls
(hard rule 1 in [SPEC.md](../../SPEC.md)).

### Starting over

To take a fresh baseline (for the next class), run on ep-01:

```
sudo vela-animus reset
```

```
sudo vela-animus start --ack owner-or-consent --bind 10.44.0.61
```

### Updating ep-01 later

Updates use the update path again, never the lab cable. See
[Getting software into a closed lab](../closed-lab-updates.md), option A:
unplug the lab cable, run sudo nmcli radio wifi on, update, then turn Wi-Fi
off and plug the cable back in. An update can change services or files,
so expect alerts afterwards, or reset the baseline.

### Where the data is

Everything stays on ep-01: settings in /etc/vela/animus.env, records and
the baseline in /var/lib/vela. Never copy them into a repository (hard
rule 3).

### Full design

[ADR 0005: Animus host sensor](../decisions/0005-animus-host-sensor.md)
and [SPEC.md section 3](../../SPEC.md).

### Official links

- osquery: https://osquery.io/
- osquery downloads: https://osquery.io/downloads/official
- osquery releases on GitHub: https://github.com/osquery/osquery/releases
- osquery documentation: https://osquery.readthedocs.io/en/stable/
- Raspberry Pi Imager: https://www.raspberrypi.com/software/
- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- MITRE ATT&CK techniques: https://attack.mitre.org/techniques/enterprise/
