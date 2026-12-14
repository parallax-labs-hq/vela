# Event stream

> Panel id: event-stream. The name is a default a lab can rename in Vela.

## What this tool is

Every event as it arrives, one line each. Every Vela event uses the same fields (based on the Elastic Common Schema) and carries its mode and source.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [Suricata user guide: EVE JSON output](https://docs.suricata.io/en/latest/output/eve/eve-json-format.html)

**Standards and references**

- [Elastic Common Schema field reference](https://www.elastic.co/guide/en/ecs/current/ecs-field-reference.html)
- [RFC 5424: the Syslog protocol](https://www.rfc-editor.org/rfc/rfc5424)

**Vela runbooks and docs**

- [Vela event schema](../event-schema.md)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 4.2 | Protocols and the OSI and TCP/IP models |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 1.1 | OSI reference model concepts |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 3.2 | Network monitoring technologies |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 4.5 | Syslog features, facilities, and levels |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Anatomy of an event

| | |
|---|---|
| @timestamp | When it happened |
| event.kind | event or alert |
| source.ip / destination.ip | Who talked to whom |
| network.protocol | Which protocol |
| vela.mode | TEST or LIVE |
| vela.source | Which sensor saw it |

## Key terms

| Term | Meaning |
|---|---|
| Log | A record of something that happened. |
| Field | One named piece of an event, like source.ip. |
| Syslog | A standard way devices send log messages, with a facility and a severity level. |
| Schema | The agreed list of fields every event uses. |

## Questions to ask

- Which OSI layer does this event describe?
- What happened just before the alert?
- Which fields would you search to find every event from one device?

## Instructor notes

Map fields to OSI layers on the board: IP addresses at layer 3, ports at layer 4, protocol names at layer 7.
