# Station health

> Panel id: station-health. The name is a default a lab can rename in Vela.

## What this tool is

Whether each sensor is up, and how hard it is working. A sensor that is down cannot raise alerts, so silence is not the same as safety.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [Raspberry Pi documentation](https://www.raspberrypi.com/documentation/computers/raspberry-pi.html)

**Vela runbooks and docs**

- [Vela runbook: Phase 1 bring-up](../runbooks/phase-1-bring-up.md)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 1.1.B | Device performance (CPU and memory use) |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 4.5 | Monitoring and defending a large network |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 3.2 | Network monitoring technologies |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 5.4 | Troubleshooting common performance issues |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 4.4 | Function of SNMP in network operations |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Health signals

| | |
|---|---|
| Green | Reporting, normal load (demo threshold) |
| Amber | Reporting, high load or some drops |
| Red | Not reporting: check power, cable, then the service |

## Key terms

| Term | Meaning |
|---|---|
| Uptime | How long the device has run without a restart. |
| CPU load | How busy the processor is. |
| Packet drop | Traffic the sensor could not keep up with and did not inspect. |
| SNMP | A standard protocol for reading device health. |

## Questions to ask

- Is every sensor reporting?
- If a sensor drops packets, which attacks could it miss?
- What would you check first if a sensor goes quiet?

## Instructor notes

Links to the Pi benchmarks: a Raspberry Pi 5 has a ceiling, and students can see it here.
