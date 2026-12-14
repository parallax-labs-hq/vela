# Class network

> Panel id: network-map. The name is a default a lab can rename in Vela.

## What this tool is

The devices on the lab network and how they connect. Each box is a role (router, switch, sensor, endpoint), not a hardware model. Any computer can fill a role if it is set up for it.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [MikroTik RouterOS documentation](https://help.mikrotik.com/docs/)

**Standards and references**

- [RFC 5737: IPv4 documentation address blocks](https://www.rfc-editor.org/rfc/rfc5737)

**Vela runbooks and docs**

- [Vela reference lab](../reference-lab.md)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 2.2 | Documenting my network |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 3.2 | Switching and topologies |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 3.6 | Documenting, diagnosing, and fixing a segmented LAN |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.3 | Protecting networks: segmentation |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 1.2 | Networking appliances, applications, and functions |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 1.6 | Network topologies, architectures, and types |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 1.7 | IPv4 network addressing |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 1.1 | Role and function of network components |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 1.2 | Network topology architectures |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 1.6 | IPv4 addressing and subnetting |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Reading the role codes

| | |
|---|---|
| RTR | Router: connects networks and picks paths. |
| SW | Switch: connects devices on one network. |
| RSW | Router and switch in one box (like most home routers). |
| AP | Access point: adds Wi-Fi. |
| SEN | Sensor: watches traffic. N network, S scanner, H honeypot. |
| EP | Endpoint: a device people use. |
| ADM | Admin console: manages the lab, never watched. |

## Key terms

| Term | Meaning |
|---|---|
| Endpoint | A device people use: a laptop, desktop or phone. |
| Network appliance | A device that runs the network: router, switch, access point, sensor. |
| Topology | The shape of the connections: star, mesh, and so on. |
| Mirror port | A switch port that copies traffic to a sensor so it can watch without being in the path. |
| Subnet | A group of addresses that can reach each other without a router. |

## Questions to ask

- Which devices are endpoints and which are network appliances?
- What topology is this network?
- Where does the sensor sit, and what traffic can it see?
- Which device would an attacker want to reach first?

## Instructor notes

Ask students to redraw the map with the home router split into its parts (router, switch, access point). This is the endpoint versus appliance distinction the lab series builds on.
