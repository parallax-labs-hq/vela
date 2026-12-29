# Event rate

> Panel id: event-rate. The name is a default a lab can rename in Vela.

## What this tool is

How many events and alerts the sensors record each second. The useful skill is knowing what normal looks like, so a change stands out.

## The anomaly threshold

Under the chart, open **Anomaly threshold**, type a number and press **Turn on**. Vela raises an alert when one address opens more connections than that in one minute.

- Watch normal traffic for ten minutes first, then pick a number above it.
- The alert can come about a minute late: the sensor reports a connection when it ends.
- Each address raises at most one alert a minute.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [Suricata user guide: EVE JSON output](https://docs.suricata.io/en/latest/output/eve/eve-json-format.html)
- [Zeek documentation: logs](https://docs.zeek.org/en/master/logs/index.html)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 4.5 | Monitoring and defending a large network |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 4.1 | What happens when networks break or fail? |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 3.2 | Network monitoring technologies |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 5.4 | Troubleshooting common performance issues |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 4.5 | Syslog features, facilities, and levels |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Reading the chart

| | |
|---|---|
| Flat and low | A quiet network, or a sensor that stopped sending. Check sensor health. |
| Regular waves | Scheduled jobs, class periods, backups. |
| Sudden spike | A scan, a flood, or a big download. Check top talkers. |
| Events up, alerts flat | Busy but not suspicious. |

## Key terms

| Term | Meaning |
|---|---|
| Baseline | What normal activity looks like over time. |
| Anomaly | Activity that breaks from the baseline. |
| Spike | A short, sharp jump in the rate. |
| Event | Anything a sensor logged: a connection, a DNS lookup, an alert. |

## Questions to ask

- What is the normal rate on this network?
- What could cause a spike that is not an attack?
- Did the alert rate rise at the same time as the event rate?

## Instructor notes

Have students sketch a baseline before the scenario starts, then compare during the scenario.
