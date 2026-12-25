# Hardware check

> Panel id: hardware-check. The name is a default a lab can rename in Vela.

## What this tool is

Whether each device's own parts are healthy: drives, memory, temperature, free space and network ports. Every device checks itself once a day and at every start ([vela-hardware](../range-tools.md#vela-hardware-catch-hardware-trouble-early)).

## Manuals and references

**Tool manuals**

- [smartmontools](https://www.smartmontools.org/), which reads a drive's own health report

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 1.1 | Troubleshooting issues on my device |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 1.1.B | Device performance (CPU and memory use) |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 5.1 | Troubleshooting methodology |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 5.2 | Troubleshooting cabling and physical interface issues |

## What the words mean

| | |
|---|---|
| PASS | Healthy |
| WARN | Works today: look at it soon |
| FAIL | Fix it before the next class |
| OLD | No check for two days: the device is off, or not on the lab network |

## Key terms

| Term | Meaning |
|---|---|
| SMART | The health report a drive keeps about itself. |
| PCIe slot | The slot a fast drive or a card plugs into. A drive that sits loose in it drops out and comes back. |
| Preventive maintenance | Fixing a part when it starts to fail, before it stops the work. |
| Link speed | How fast a network port and the other end agreed to talk. A damaged cable makes them agree on less. |

## Questions to ask

- Which device needs attention first, and why?
- Is this a part that is broken, or one that may only be loose?
- What would stop working in the lab if this device failed today?

## Instructor notes

After a repair, run sudo vela-hardware fixed on the device. It forgets the old errors, checks again and clears the warning.
