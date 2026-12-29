# This machine

> Panel id: this-machine. The name is a default a lab can rename in Vela. Shown in ANIMUS mode only.

## What this tool is

One computer, watched from the inside. Animus takes a baseline of what starts automatically, what runs as a service, which tasks are scheduled, which accounts exist and which ports are open, then shows every change. The top of the panel lists the machine's system facts: operating system, processor, memory, time since restart, number of running processes and free disk space.

Animus never captures network traffic. The listening-ports question reads the computer's own list of open ports, not packets.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [osquery documentation](https://osquery.readthedocs.io/en/stable/)
- [osquery schema (tables and columns)](https://osquery.io/schema/)

**Standards**

- [MITRE ATT&CK: Persistence tactic](https://attack.mitre.org/tactics/TA0003/)

**Vela runbooks and docs**

- [ADR 0005: Animus host sensor](../decisions/0005-animus-host-sensor.md)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 4.1 | Device vulnerabilities and attacks |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 4.4 | Detecting attacks on devices |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | Skill 3.D | Detect and classify cyberattacks by analyzing digital evidence |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 2.1.F | Security controls, including detective controls (IDS, SIEM) |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

Below the facts, **Host report** opens a Markdown report of the machine and every change with its triage and analyst notes, for the end of an investigation.

## What Animus watches

| Question | What a new row means | ATT&CK |
|---|---|---|
| Startup items | A program will now start at boot or logon | [T1547](https://attack.mitre.org/techniques/T1547/) Boot or Logon Autostart Execution |
| Services | A background program was installed | [T1543](https://attack.mitre.org/techniques/T1543/) Create or Modify System Process |
| Scheduled tasks | A command will run on a timer or event | [T1053](https://attack.mitre.org/techniques/T1053/) Scheduled Task/Job |
| User accounts | A new local account exists | [T1136](https://attack.mitre.org/techniques/T1136/) Create Account |
| Listening ports | A program now accepts connections | none |
| Watched files | Someone read or changed a file on the watch list, or it is gone | [T1005](https://attack.mitre.org/techniques/T1005/), [T1565](https://attack.mitre.org/techniques/T1565/), [T1070](https://attack.mitre.org/techniques/T1070/) |

A new row raises an alert (marked + NEW). A row that disappears is recorded as an event (marked − GONE).

Files are watched only when you ask for it: [watch a file](../setup/animus-endpoint.md#optional-watch-a-file). They show as ◉ READ, ≠ CHANGED, − GONE or + NEW, and all four raise an alert. Animus knows when a file was read, not who read it.

## Key terms

| Term | Meaning |
|---|---|
| Endpoint | A computer people use: a laptop, desktop or server, as opposed to network gear. |
| Baseline | A record of how the machine looked at the start, so changes stand out. |
| Persistence | A trick that keeps an attacker's program running after a restart, such as a startup item or service. |
| Host sensor | Software on the computer itself that reports what happens there. Animus uses osquery. |
| Listening port | A port a program has opened to accept connections from other computers. |

## Questions analysts ask

- Which change on this list would you look at first, and why?
- Could an installer or update explain this change?
- Which of these changes would survive a restart?
- Which program owns the new listening port, and should it accept connections from other computers?
