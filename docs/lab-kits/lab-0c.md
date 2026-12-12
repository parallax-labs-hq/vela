# Lab 0C: Hello, Vela! (Animus)

> **Planned. Not yet available.** Animus, Vela's personal-machine mode, is
> designed but not built. This page describes the intended setup so
> administrators can plan for it. There are no steps to run yet; nothing
> here installs anything.

Vela looking inward at **one computer** instead of out at a network.
Animus (Latin "mind, inner self") watches the machine itself: its
processes, logins, services, startup items, disk, CPU and temperature. It
never captures network traffic, so it needs no lab gear at all.

**Devices (planned)**

| Device | Role | Hardware | Qty | Notes |
|---|---|---|---|---|
| The watched machine | **Endpoint** under watch, running Vela's host sensor | A Windows, macOS or Linux computer you own or are authorized to monitor | 1 | Host sensor uses roughly 50 to 150 MB of memory |

**How the data will flow (planned):**

```flow
this machine | Watched machine     | endpoint | does its normal work
host sensor  | Host sensor (Detego) | appliance | records what the machine does
this machine | "This machine" view (Revelo) | server | shows health, changes and alerts
note: Planned. Everything runs on the one computer being watched. No network capture, ever.
```

## Intended setup (outline)

1. Install Vela on the machine in **ANIMUS** mode (setting name
   VELA_MODE=ANIMUS is proposed).
2. Vela adds a host sensor: osquery on any system, optionally the Wazuh
   agent, and Sysmon on Windows. The choice is open (SPEC question 16).
3. Open the **This machine** view in a web browser on the same computer.
4. Hello, Vela!: the view shows the machine's health and its recent
   changes, and raises an alert for a harmless test change.

## Rules that will apply

- **Monitor only machines you own or are authorized to monitor.** A
  participant's own machine needs that person's written consent (and a
  parent's where policy requires it).
- **No network capture.** Animus watches the machine, never the network it
  sits on, which may be a home, school or district network.
- **No RED tooling**, ever.
- **Host data never enters a repository** (hard rule 3).

Full design: [SPEC.md section 3, "Planned third mode: ANIMUS"](../../SPEC.md).

## Official links

- osquery: https://osquery.io/
- Wazuh agent: https://documentation.wazuh.com/current/installation-guide/wazuh-agent/index.html
- Sysmon: https://learn.microsoft.com/sysinternals/downloads/sysmon
