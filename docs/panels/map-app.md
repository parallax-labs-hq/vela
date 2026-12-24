# Network Map

> Panel id: map-app. The name is a default a lab can rename in Vela.

## What this tool is

Every device Vela has found, drawn as a map you can rearrange. The logical view shows how devices connect; the physical view shows which room or rack each one is in. A dashed link is a guess until someone confirms it, or until Vela reads the switches and sees the real cable.

The panel shows the [Network Map app](../../ui/map/README.md), which has its own releases and also opens on its own.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [MikroTik RouterOS documentation](https://help.mikrotik.com/docs/)

**Vela runbooks and docs**

- [Show the real cables on the Network Map](../setup/network-map-cables.md)
- [Monitoring an external network: discover and map](../external-networks.md)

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

## How a map gets made

1. Listen: note every address the sensors hear.
2. Sort: group addresses by network and guess each device's job from its traffic.
3. Trace the cables: check which switch port each device is on.
4. Walk the room: put each device where it really is.
5. Check: anything on the map that nobody can find, or in the room but not on the map?

## Key terms

| Term | Meaning |
|---|---|
| Logical map | How devices connect and which network each is on, wherever they are. |
| Physical map | Where each device really is: the room, desk or rack unit. |
| LLDP | Link Layer Discovery Protocol: network devices announce their name and port to the device at the other end of the cable. |
| MAC address table | A switch's list of which MAC address it has seen on which port. |
| Gateway | The router a device sends to when the destination is on another network. |

## Questions to ask

- Is every device on the map supposed to be there?
- Which links are guesses, and how would you confirm one?
- Which one device would cut off the most others if it failed?
- Send a test packet to another network: which device routes it?

## Instructor notes

Have students map a small network by hand first, then compare with this map. The differences (guessed links, devices nobody recognizes) are the lesson.
