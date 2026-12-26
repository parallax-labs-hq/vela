# DVWA

> Panel id: dvwa. The name is a default a lab can rename in Vela. It shows only when a device on the network runs this tool, and only to admins.

## What this tool is

Whether the class's DVWA (Damn Vulnerable Web Application) on ep-10 is running. DVWA keeps no score, so there is no progress to show. The report comes from [vela-instances](../range-tools.md#vela-instances-a-juice-shop-for-every-team) on ep-10 every 20 seconds.

## Manuals and references

**Tool manuals**

- [DVWA](https://github.com/digininja/DVWA)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 5.6 | Detecting attacks on data and applications |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 5.2.B | Managerial controls: cryptography and web application policies |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 4.3 | Network security features, defense techniques, and solutions |

## What the words mean

| | |
|---|---|
| UP | The site answers |
| STARTING | Running, not answering yet: give it a minute |
| STOPPED | Turned off on ep-10 |
| NO REPORT | ep-10 has been silent for over a minute: it is off, or not on the lab network |

## Key terms

| Term | Meaning |
|---|---|
| DVWA | A free practice site with short exercises, each at four security levels. |
| Security level | How well DVWA defends itself: low, medium, high or impossible. Each browser picks its own. |

## Questions to ask

- What changes in the page's code between low and impossible?
- How could you show that you finished an exercise, when the site keeps no score?

## Instructor notes

The whole class shares one DVWA. To clean it, open Setup / Reset DB in DVWA and select Create / Reset Database.
