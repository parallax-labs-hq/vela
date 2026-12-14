# Action toolkit

> Panel id: toolkit-panel. The name is a default a lab can rename in Vela.

## What this tool is

The Instruo toolkit: tools the class can switch on, each with its purpose and the network it is allowed to touch.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [Nmap reference guide](https://nmap.org/book/man.html)
- [Wireshark user guide](https://www.wireshark.org/docs/wsug_html_chunked/)

**Vela runbooks and docs**

- [Vela tools inventory](../tools-inventory.md)
- [Vela classroom use and acceptable use](../classroom-use.md)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 4.3 | Using the CLI |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.1.C | Assess and document risks from network vulnerabilities |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 5.5 | Using the right tool or protocol to solve networking issues |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 4.3 | Network security features, defense techniques, and solutions |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Before you switch a tool on

1. Confirm the mode: RED tools run in TEST only.
2. Confirm the target is inside the sandbox.
3. Note the time, so you can find the traffic in the event stream.
4. Switch it off when the exercise ends.

## Key terms

| Term | Meaning |
|---|---|
| Scanner | A tool that checks devices for open ports or known weaknesses. |
| Packet capture | Saving traffic to study it later. |
| Honeypot | A decoy device that exists to be attacked and watched. |
| Authorized use | Only on networks you own or have written permission to test. |

## Questions to ask

- What does this tool do, and what network may it touch?
- What would the sensors see when this tool runs?
- Who must approve this tool before it is used?

## Instructor notes

Ties to the acceptable-use agreement. RED tooling never leaves the sandbox, enforced by the network design, not by this switch.
