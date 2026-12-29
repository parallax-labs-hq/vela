# Set up Animus on an endpoint

Vela looking inward at **one computer** instead of out at a network.
**ANIMUS** mode (Latin "mind, inner self") watches a machine from the
inside: what starts automatically, what runs as a service, which jobs are
scheduled, which user accounts exist and which programs are listening for
connections. It never captures network traffic.

In this guide a Raspberry Pi plays a **suspect endpoint**. You give it
Vela's host sensor, make harmless "suspicious" changes on it, and
investigate them from your admin console. Allow about 30 minutes once
ep-01 and adm-01 are provisioned.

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
| 1 | adm-01, Ethernet port | Ethernet | ep-01, Ethernet port | Step 2 |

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
<summary><b>What's real here.</b> Everything: real changes on a real machine, real detections.</summary>

The host sensor is **osquery**, an open-source
tool used across the industry that exposes a computer as database tables
(startup_items, systemd services, crontab, users, listening_ports). Every
minute Vela asks osquery five questions and compares the answers with the
first ones it got, called the **baseline**. Anything new raises an alert
with a plain-language explanation and its MITRE ATT&CK technique;
anything that disappears is recorded too. The practice changes in step 5
are real changes to ep-01, made harmless on purpose: a locked account, a
scheduled job that does nothing, and a tiny web server that only ep-01
itself can reach. Step 7 removes every one of them.

</details>

<details>
<summary><b>Choosing the hardware.</b> We use a Raspberry Pi 5 (4 GB) as the suspect; any 64-bit Debian-based machine you can wipe works.</summary>

We use a Raspberry Pi 5 (4 GB) as ep-01, the
same endpoint build every guide uses, so this ep-01 is ready
for other labs without reflashing. Any 64-bit Debian-based Linux machine
works if it has at least 4 GB of memory and a wired Ethernet port; Animus
itself needs only about 300 MB. Use a machine that holds nothing
you need: it is the suspect, and you will make changes to it. [Provision ep-01](provision-ep-01.md) is Raspberry Pi specific. adm-01 is never the watched machine: the
admin console only investigates. It can be any PC with a wired port and a
web browser (the address steps show Windows).

</details>

<details>
<summary><b>Choosing names.</b> The suspect is an endpoint, so it is ep-01; demo devices add the px prefix and 100 to their address.</summary>

A computer people use is an endpoint, so
the suspect machine is ep-01. If you keep demo devices on the same
network as student lab devices, add the px prefix to every name: px-ep-01
and px-adm-01. Use the prefixed name everywhere the guide shows the plain
one, including in the provisioning guides. Prefixed devices also add 100 to their lab
address, so px-ep-01 is 10.44.0.161 and px-adm-01 is 10.44.0.151.

</details>


<details>
<summary><b>Authorization.</b> Watch only a computer your organization owns, or one whose owner gave written consent.</summary>

Animus records what is installed and
running on a computer. Monitor only computers your organization owns or
is authorized to monitor; a person's own computer needs their written
consent (and a parent's where policy requires it). Vela will not start
until you confirm this in step 3. Host data stays on ep-01 and never goes
into a repository ([classroom-use.md](../classroom-use.md)).

</details>


<details>
<summary><b>What stays on ep-01 afterwards.</b> Animus is installed but stopped; ep-01 is a plain endpoint again.</summary>

Step 8 stops Animus and removes every
practice change, so ep-01 goes back to being an ordinary endpoint with its
lab address. osquery and Vela stay installed (in /opt/vela, with the
services switched off) so a later Animus session needs only the start line
from step 3. Nothing needs reflashing.

</details>

---

## Get the devices ready

### Step 1. Provision ep-01 and adm-01 (once)

Both devices are built once for their role and then reused by every
guide and lab, so most of the time this step is already done.

- **ep-01:** follow [Provision ep-01](provision-ep-01.md). It installs
  osquery and Vela's ANIMUS services (stopped), gives ep-01 its lab
  address 10.44.0.61 and ends with sudo vela-check showing READY.
- **adm-01:** follow [Provision adm-01](provision-adm-01.md). It gives
  adm-01 its lab address 10.44.0.51 and installs Brave.

**Already provisioned?** Skip to step 2. Do not reflash.

**You should see:** both provisioning guides finished, with READY at the
end of each check.

### Step 2. Cable ep-01 to adm-01 and check it

1. Plug the Ethernet cable into ep-01 and into adm-01. No switch, no
   router.
   First time adm-01 goes on a lab cable? Nothing on adm-01 changes:
   its lab address is already saved.
2. On adm-01, open **PowerShell** and log in to ep-01 over the cable:

```
ssh labadmin@10.44.0.61
```

   Type **yes** if it asks about a fingerprint, then your password.

3. Run the check:

```
sudo vela-check
```

**You should see:** the prompt ending in labadmin@ep-01:~ $, then a
last line starting with **READY**. ep-01's Wi-Fi is off and adm-01 and
ep-01 talk only over the lab cable. If the check says NOT READY, fix the
FAIL lines it lists (the provisioning guide's troubleshooting table
covers each one) before you go on.

## Start Animus

### Step 3. Start Vela in ANIMUS mode

Only on a computer your organization owns, or whose owner gave written
consent, run:

```
sudo vela-animus start --ack owner-or-consent
```

What each part means:

- **start**: start the host sensor and the dashboard.
- **--ack owner-or-consent**: your confirmation that ep-01 is yours or its
  owner consented. Vela will not start without it.

Provisioning already told the dashboard to answer only on ep-01's lab
address (10.44.0.61), so adm-01 can reach it over the lab cable and
nothing else can.

**You should see:**

```
== Vela ANIMUS is running as ep-01.
```

```
== Dashboard: http://10.44.0.61:8040/#machine
```

## Hello, Vela!

### Step 4. Open the dashboard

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

### Step 5. Plant the suspicious changes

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

### Step 6. Investigate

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

### Optional: watch a file

Animus can raise an alert when someone reads, changes or deletes a file. On
ep-01, run:

```
sudo vela-watch add FILE
```

**You should see:** **OK watching** and the file's name. Wait one minute, open
the file, and **What changed** shows **◉ READ** within a minute.

| Command | What it does |
|---|---|
| sudo vela-watch add FOLDER | Watches every file directly in the folder, and new ones |
| sudo vela-watch | Shows the list |
| sudo vela-watch arm | Catches the next read again. After one read, Linux often skips the next ones for a day |
| sudo vela-watch remove FILE | Stops watching it. Use all instead of a file to empty the list |

- Animus says when a file was read, not who read it.
- Backups, virus scans and hash checks read files too.

### Step 7. Clean up

In PowerShell (on ep-01), run:

```
sudo vela-practice clean
```

**You should see:** **== cleaned: every vela-practice change is gone.**
Within one minute, **What changed** shows a **− GONE** line for each
change (click **Check now** to see them sooner). A removal is recorded,
not alerted. Resolve each alert with
**Resolve: true positive** and the note **Removed in step 7.**

Then, in the **This machine** panel, click **Host report**.

**You should see:** a new browser tab with the host report: ep-01's
facts, then a table of every change with its severity, ATT&CK technique,
triage and your notes. Save it with **Ctrl+S**; it is the write-up an
analyst hands over at the end of an investigation.

### Step 8. Stop Animus and hand ep-01 back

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
| Step 2: ssh to 10.44.0.61 times out | Check the cable is in both devices and that adm-01's Ethernet shows 10.44.0.51 (run adm-check on adm-01). On ep-01 (keyboard and screen), run sudo vela-check: it names the problem |
| Step 2: vela-check says osquery or vela-animus is missing | ep-01 was provisioned before Animus was part of the endpoint build. Over the update path, run sudo vela-setup --update, then check again |
| Step 3: "the host sensor check failed" | The line above it says why. Report it with that line |
| Step 4: the browser can't open the dashboard | Check step 2 works first (ssh over the cable), then run sudo vela-animus status on ep-01: both services should say active |
| Step 5: "this is not an ANIMUS practice machine" | Do step 3 first |
| No alerts a minute after step 5 | Run sudo vela-practice status (all three should say planted), then sudo journalctl -u vela-animus-host -n 20 |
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
sudo vela-animus start --ack owner-or-consent
```

### Updating ep-01 later

Updates use the update path again, never the lab cable. See
[Getting software into a closed lab](../closed-lab-updates.md), option A:
unplug the lab cable, run sudo nmcli radio wifi on, then sudo vela-setup
--update, then sudo nmcli radio wifi off and plug the cable back in
([Provision ep-01](provision-ep-01.md), "Updating ep-01"). An update can change services or files,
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
