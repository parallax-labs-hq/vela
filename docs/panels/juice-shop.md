# Juice Shop

> Panel id: juice-shop. The name is a default a lab can rename in Vela. It shows only when a device on the network runs this tool, and only to admins.

## What this tool is

The practice web stores on ep-10: which are running, and how many challenges each team has solved. Each team has a store of its own, so one team's work never changes another's. The report comes from [vela-instances](../range-tools.md#vela-instances-a-juice-shop-for-every-team) on ep-10 every 20 seconds.

## Manuals and references

**Tool manuals**

- [OWASP Juice Shop](https://owasp.org/www-project-juice-shop/)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 5.6 | Detecting attacks on data and applications |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 5.2.B | Managerial controls: cryptography and web application policies |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 4.3 | Network security features, defense techniques, and solutions |

## What the words mean

| | |
|---|---|
| UP | The store answers |
| STARTING | Running, not answering yet: give it a minute |
| STOPPED | Turned off on ep-10 |
| NO REPORT | ep-10 has been silent for over a minute: it is off, or not on the lab network |

## Key terms

| Term | Meaning |
|---|---|
| Juice Shop | A free training store from OWASP, built with security flaws on purpose. |
| Instance | One running copy of a program. Each team's store is an instance. |
| Score Board | The page inside the store that lists its challenges and marks the solved ones. |
| Reset | Replace the store with a clean one. The team's progress is saved first. |

## Questions to ask

- Which team has gone longest without solving anything?
- Why does each team get its own store instead of sharing one?
- What would Vela's sensors show while a team works on its store?

## Instructor notes

A signed-in admin gets Reset, Undo, Start and Stop buttons over https. The same works on ep-10 by hand: sudo vela-instances reset team-2. A store counts any solve, whoever made it, so a team that opens another team's address can solve challenges there.
