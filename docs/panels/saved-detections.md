# Saved detections

> Panel id: saved-detections. The name is a default a lab can rename in Vela.

## What this tool is

Searches your team turned into detections. Each one raises an alert when a new event matches, or when one address matches more often than a limit.

| Button | What it does |
|---|---|
| **New detection** | Write one. In the Event stream, **Save as detection** fills in the search |
| **Test on stored events** | Counts what it would have matched, and shows the addresses |
| The switch | On: it watches new events. Off: it keeps, but stays quiet |
| **Change**, **Delete** | Only for detections your team made |

One address raises at most one alert a minute per detection. The first row is the anomaly threshold; set it in the [Event rate](event-rate.md) panel. The search words are on the [Event stream](event-stream.md#searching) page.

## Manuals and references

- [Elastic Common Schema field reference](https://www.elastic.co/guide/en/ecs/current/ecs-field-reference.html)
- [MITRE ATT&CK: Enterprise techniques](https://attack.mitre.org/techniques/enterprise/)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 5.6 | Detecting attacks on data and applications |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | Skill 3.D | Detect and classify cyberattacks by analyzing digital evidence |
| [CompTIA Security+ SY0-701](https://www.comptia.org/en-us/certifications/security/) | 4.4 | Security alerting and monitoring |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Key terms

| Term | Meaning |
|---|---|
| Detection | A rule that turns matching events into an alert. |
| False positive | An alert about something harmless. |
| False negative | An attack that raised no alert. |
| Threshold | The count above which something normal becomes worth a look. |

## Questions to ask

- Could a normal customer set this off?
- What would an attacker change to slip past it?
- Which is worse for this company: a missed attack or a false alarm?

## Instructor notes

Have pairs test each other's detections on the stored events and argue over the false positives. A detection is saved for the whole class, so agree on names first.
