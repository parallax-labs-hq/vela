# Discovered hosts

> Panel id: discovered-hosts. The name is a default a lab can rename in Vela.

## What this tool is

Every address the sensors have seen, learned only from traffic (nothing is scanned). Servers answer on services; endpoints only start conversations.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [Zeek documentation: logs](https://docs.zeek.org/en/master/logs/index.html)

**Standards and references**

- [RFC 5737: IPv4 documentation address blocks](https://www.rfc-editor.org/rfc/rfc5737)

**Vela runbooks and docs**

- [Vela reference lab](../reference-lab.md)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 2.2 | Documenting my network |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 3.6 | Documenting, diagnosing, and fixing a segmented LAN |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.1.B | How adversaries exploit network vulnerabilities (rogue devices, open ports) |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 1.2 | Networking appliances, applications, and functions |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 1.7 | IPv4 network addressing |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 3.2 | Network monitoring technologies |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 1.1 | Role and function of network components |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Server or endpoint?

| | |
|---|---|
| Answers on a port | Likely a server or network appliance |
| Only starts connections | Likely an endpoint |
| New and unexpected | Check the asset inventory: could be a rogue device |
| Many ports open | Check why: is each service needed? |

## Key terms

| Term | Meaning |
|---|---|
| Passive discovery | Learning what is on a network by listening, never by probing. |
| Asset inventory | The list of devices an organization owns and expects. |
| Rogue device | A device on the network that should not be there. |
| Service | A program answering on a port, like a web server on 443. |

## Questions to ask

- Which hosts are servers and which are endpoints?
- Is there any host you did not expect?
- Which services does each server offer, and should it?

## Instructor notes

Pairs with the network map: students match discovered hosts to the role codes, then look for anything not on the map.
