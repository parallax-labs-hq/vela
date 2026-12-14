# Lab 0C: Hello, Vela! (Animus)

Vela looking inward at **one computer** instead of out at a network.
**ANIMUS** mode (Latin "mind, inner self") watches the machine itself: what
starts automatically, what runs as a service, which tasks are scheduled,
which user accounts exist and which programs are listening for
connections. It never captures network traffic, so this lab needs no lab
gear at all. Allow about 30 minutes.

> **First run.** This guide's first run on a real computer is in progress.
> If what you see differs from a "You should see" line, report it.

**Devices**

| Device | Role | Hardware | Qty | Notes |
|---|---|---|---|---|
| ep-01 | **Endpoint** under watch: runs Vela's host sensor, event store and dashboard | [PC](../pi-kit.md#pc) (Windows 10 or 11) | 1 | You need an administrator account on it |

**Connections:** none. Animus watches one computer from the inside.

**How the data flows:**

```flow
ep-01 | Watched machine              | endpoint  | does its normal work
ep-01 | Host sensor (Detego)         | appliance | asks osquery what changed, every minute
ep-01 | "This machine" view (Revelo) | server    | stores and shows the changes, on this computer only
note: Everything runs on the one computer being watched. No network traffic is captured, ever.
```

<details>
<summary><b>What's real in this lab.</b> Everything: every record comes from this computer.</summary>

The host sensor is **osquery**, an open-source tool that exposes the
computer as database tables (startup_items, services, scheduled_tasks,
users, listening_ports). Every minute Vela asks osquery five questions and
compares the answers with the first ones it got, called the **baseline**.
Anything new raises an alert with a plain-language explanation and its
MITRE ATT&CK technique. Anything that disappears is recorded too. Nothing
is simulated, and Vela never changes the computer: osquery only reads.

</details>

<details>
<summary><b>Choosing the hardware.</b> We use a Windows 11 PC; any Windows 10 or 11 PC you administer works.</summary>

We use a Windows 11 PC as ep-01. Any
Windows 10 or 11 PC works if you have an administrator account on it and
about 300 MB of free memory while Vela runs (osquery uses 50 to 150 MB
while it answers). Do not use your admin console: the admin console is
never a watched machine.

</details>

<details>
<summary><b>Choosing names.</b> The watched machine is an endpoint, so it is ep-01; demo devices add the px prefix.</summary>

This guide calls the watched machine
ep-01, because a computer people use is an endpoint. If you keep demo
devices alongside student devices, add the px prefix (px-ep-01) and type
that name wherever the guide shows ep-01. The name only labels the
dashboard; Animus does not change the computer's own name.

</details>

<details>
<summary><b>Before you start: software.</b> Git, osquery and Python, installed once over the computer's normal internet.</summary>

ep-01 needs three free programs: Git
(to download Vela), osquery (the host sensor) and Python (which runs
Vela). Steps 2 and 3 install them with **winget**, the package manager
built into Windows, using each project's official package. ep-01 stays on
its usual network the whole time: Animus captures no network traffic, and
its dashboard answers only on this computer.

</details>

<details>
<summary><b>Authorization.</b> Watch only a computer you own, or one whose owner gave written consent.</summary>

Animus records what is installed and
running on a computer. Monitor only computers your organization owns or
is authorized to monitor. A participant's own computer needs that
person's written consent (and a parent's where policy requires it), and
the participant can stop it at any time (step 10). Vela refuses to start
until you confirm this in step 5. Host data stays on the computer and
never goes into a repository ([classroom-use.md](../classroom-use.md)).

</details>

---

## Install the software

### Step 1. Open PowerShell as administrator (ep-01)

1. Click **Start** and type **PowerShell**.
2. Under **Windows PowerShell**, click **Run as administrator**.
3. Click **Yes** when Windows asks whether to allow changes.

**You should see:** a PowerShell window whose title starts with
**Administrator:**.

### Step 2. Download Vela

If Git is not installed yet, install it first (skip this if the command
git --version already prints a version):

```
winget install --id Git.Git --exact --source winget --accept-package-agreements --accept-source-agreements
```

Then close the window and open a new administrator PowerShell (step 1)
so Windows finds Git.

Download Vela into a dev folder in your user folder:

```
mkdir $env:USERPROFILE\dev -Force
```

```
cd $env:USERPROFILE\dev
```

```
git clone https://github.com/parallax-labs-hq/vela
```

```
cd vela
```

If you already have a copy of Vela in that folder, run these two lines
instead of the clone line (they move into it and fetch the latest
version):

```
cd $env:USERPROFILE\dev\vela
```

```
git pull
```

**You should see:** the prompt ending in **\dev\vela>**.

### Step 3. Install osquery and Python

In the same window, run:

```
powershell -ExecutionPolicy Bypass -File scripts\vela-animus.ps1 install
```

It installs osquery (winget package osquery.osquery) and Python 3.13
(winget package Python.Python.3.13) if they are missing. It takes about
5 minutes.

**You should see:** lines starting with **==**, ending with
**== Install step done.**

If it says to close the window: close it, open a new administrator
PowerShell (step 1), and run:

```
cd $env:USERPROFILE\dev\vela
```

## Start Animus

### Step 4. Check what will be watched

Run:

```
powershell -ExecutionPolicy Bypass -File scripts\vela-animus.ps1 status
```

**You should see:**

```
== Not running.
```

```
== osquery: C:\Program Files\osquery\osqueryi.exe
```

### Step 5. Start Vela in ANIMUS mode

Only on a computer you own, or whose owner gave written consent, run:

```
powershell -ExecutionPolicy Bypass -File scripts\vela-animus.ps1 start -Ack owner-or-consent -Name ep-01
```

What each part means:

- **start**: start the host sensor and the dashboard.
- **-Ack owner-or-consent**: your confirmation that this computer is
  yours or its owner consented. Vela will not start without it.
- **-Name ep-01**: the name the dashboard shows for this computer.

**You should see:** a line starting **vela-host: ok. osquery**, then
**== Vela ANIMUS is running as ep-01**, and your web browser opens the
dashboard.

## Hello, Vela!

### Step 6. Open the dashboard

If the browser did not open by itself, open it and go to:

```
http://127.0.0.1:8040/#machine
```

**You should see:**

- The **ANIMUS · THIS MACHINE** banner with a ring symbol, and a dotted
  line under the top bar.
- **EP-01 · WATCHED MACHINE** next to the Vela name.
- Two views only: **This machine** and **Analyst**.
- In the **This machine** panel, within one minute: the system, processor,
  memory, time since restart, number of processes and free disk space,
  and under **What changed**: "No changes since the baseline yet."

**Vela works.** The first answers are the baseline, so nothing is an
alert yet.

### Step 7. Make a harmless change

In PowerShell, run this one line. It creates a scheduled task called
vela-hello that would print "Hello, Vela!" at the next sign-in:

```
schtasks /Create /TN "vela-hello" /TR "cmd.exe /c echo Hello, Vela!" /SC ONLOGON /F
```

**You should see:** "SUCCESS: The scheduled task "vela-hello" has
successfully been created."

Wait up to one minute and watch the dashboard.

**You should see:**

- In **What changed**: a **+ NEW** line, **Scheduled task vela-hello**.
- In the **Alert queue**: a **HIGH** alert, **VELA ANIMUS new scheduled
  task**.
- In **ATT&CK techniques**: **T1053 Scheduled Task/Job**.

### Step 8. Read and triage the alert

1. Click the alert in the **Alert queue**.
2. Read **What happened**, **Why it matters** and **Check next**.
3. Answer the first "Check next" question for yourself: you created this
   task in step 7.
4. In the note box, type: **Lab 0C test task, created on purpose.**
5. Click **Resolve: benign**.

**You should see:** the alert's triage changes to **Resolved**, and it
leaves the OPEN list.

### Step 9. Remove the change

Run:

```
schtasks /Delete /TN "vela-hello" /F
```

**You should see:** "SUCCESS: The scheduled task "vela-hello" was
successfully deleted." Within one minute, **What changed** shows a
**− GONE** line for **Scheduled task vela-hello**. A removal is recorded,
not alerted.

## Done

### Step 10. Stop Animus

Run:

```
powershell -ExecutionPolicy Bypass -File scripts\vela-animus.ps1 stop
```

**You should see:** **== Stopped. The baseline is kept in
C:\ProgramData\Vela\host.** The next start compares against the same
baseline, so changes made while Vela was stopped appear as soon as it
starts again.

Lab 0C is complete.

---

## Reference

### If something goes wrong

| Problem | Fix |
|---|---|
| "open PowerShell with 'Run as administrator'" | Close the window and do step 1 again; the title must start with Administrator: |
| "running scripts is disabled on this system" | Type the whole line exactly as shown, starting with powershell -ExecutionPolicy Bypass -File |
| winget is not recognized | Install **App Installer** from the Microsoft Store, then repeat the step |
| Step 3 finishes but step 4 says osquery: not installed | Download the Windows installer (.msi) from https://osquery.io/downloads/official, run it, then repeat step 4 |
| Step 5 says Python is not installed right after step 3 | Close the window, open a new administrator PowerShell, cd $env:USERPROFILE\dev\vela, then repeat step 5 |
| Step 5: "the host sensor check failed" | The line above it says why. Report it with that line |
| The dashboard says OFFLINE or will not load | Run the status line from step 4. If it says Not running, repeat step 5. Logs are in C:\ProgramData\Vela\logs |
| No alert after step 7 | Wait a full minute. Still nothing: check the task exists with schtasks /Query /TN vela-hello, then look in C:\ProgramData\Vela\logs\vela-host.err.txt |
| Many alerts right after start | Changes made since the last baseline. To start over with a fresh baseline: vela-animus.ps1 reset, then step 5 |

### What Animus watches

| Question (osquery table) | A new row means | ATT&CK technique |
|---|---|---|
| Startup items (startup_items) | A program will start at boot or sign-in | T1547 Boot or Logon Autostart Execution |
| Services (services) | A background program was installed | T1543 Create or Modify System Process |
| Scheduled tasks (scheduled_tasks) | A command will run on a timer or event | T1053 Scheduled Task/Job |
| User accounts (users) | A new local account exists | T1136 Create Account |
| Listening ports (listening_ports) | A program now accepts connections | none |

### Why no network capture

Animus reads the computer's own records. The listening-ports question
reads the computer's own list of open ports, not packets. The computer may
sit on a home, school or district network, and Animus never watches that
network. Watching network traffic is LIVE mode, which needs a closed lab
network your organization controls (hard rule 1 in
[SPEC.md](../../SPEC.md)).

### Where the data is

Everything stays on ep-01, in C:\ProgramData\Vela: the event store, the
baseline (host\baseline.json) and the logs. The dashboard answers only at
127.0.0.1, so other computers cannot open it. To delete all of it, run:

```
powershell -ExecutionPolicy Bypass -File scripts\vela-animus.ps1 reset
```

Never copy this folder into a repository (hard rule 3).

### Full design

[ADR 0005: Animus host sensor](../decisions/0005-animus-host-sensor.md)
and [SPEC.md section 3](../../SPEC.md).

### Official links

- osquery: https://osquery.io/
- osquery downloads: https://osquery.io/downloads/official
- osquery documentation: https://osquery.readthedocs.io/en/stable/
- Python for Windows: https://www.python.org/downloads/windows/
- Git for Windows: https://git-scm.com/download/win
- winget (Windows Package Manager): https://learn.microsoft.com/windows/package-manager/winget/
- schtasks command: https://learn.microsoft.com/windows-server/administration/windows-commands/schtasks
- MITRE ATT&CK T1053 Scheduled Task/Job: https://attack.mitre.org/techniques/T1053/
