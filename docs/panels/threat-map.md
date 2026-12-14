# Threat map

> Panel id: threat-map. The name is a default a lab can rename in Vela.

## What this tool is

Where alerted traffic appears to come from. The location comes from a lookup of the source address, so it is a guess, not a fact.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Standards and references**

- [RFC 5737: IPv4 documentation address blocks](https://www.rfc-editor.org/rfc/rfc5737)
- [MITRE ATT&CK: Enterprise techniques](https://attack.mitre.org/techniques/enterprise/)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.1 | Network vulnerabilities and attacks |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.1.A | Identify common network attacks |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 4.5 | Monitoring and defending a large network |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 4.2 | Types of attacks and their impact on the network |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 5.1 | Key security concepts: threats, vulnerabilities, exploits, mitigation |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Why the map can mislead

| | |
|---|---|
| Proxies and VPNs | Traffic shows the proxy's location, not the attacker's. |
| Cloud hosting | Many attacks run from rented cloud servers in ordinary data centers. |
| Lookup tables | Address-to-location tables are often out of date or only country-level. |
| This demo | Uses documentation address ranges (RFC 5737) and made-up locations. |

## Key terms

| Term | Meaning |
|---|---|
| Source address | The address the traffic says it came from. |
| Geolocation | Matching an address to a country or city using a lookup table. |
| Spoofing | Faking the source address. |
| Proxy or VPN | A middle server that hides where traffic really started. |

## Questions to ask

- Why might an attacker's traffic appear to come from a country they are not in?
- Does blocking a whole country stop an attack? What does it cost?
- Which arcs are attacks, and which are normal traffic?

## Instructor notes

Good opener for attribution: the map is the most dramatic panel and the least reliable. Pair with the alert queue to show that the analyst works from evidence, not the map.
