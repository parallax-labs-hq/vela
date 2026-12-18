# AP Networking range pack

> **Status: DRAFT for review (2026-12-18).** Written to fill the "range pack
> (to build)" items in the 13 projects. Nothing here has been run on gear yet.

The range pack is everything a crew needs to **run** a project's phase as
range control, plus the printed cards the projects hand out: data cards,
symptom cards, practice emails, placement cards, client cards, drills, event
cards and so on. It is **public** (parallax, 2026-12-15). What stays private
on the sign-in-only instructor site
([instructor packets](https://instructor.parallax-labs.org/apnet/labs/)):

- which faults each team gets, and the answer notes for every card and drill
- the passwords range control sets for practice accounts
- the incidents and injects range control keeps secret until game day
- the scoring keys

So a card here never says which answer is right. Where a project asks
students to sort, rate or predict, the answers are in the instructor packet.

## How to use a range card

1. Read the project's **Range control: before you start** table. It says
   what must be ready; the range card says how.
2. Print the cards the phase needs (each card section is one page or less).
3. Plant, run and reset with the [range tools](../../../range-tools.md):
   vela-fault on endpoints, rsw-fault on rsw-01, sw-01 and ap-01,
   vela-zone to move devices between zones, vela-play for setup plays.
4. **Reset** with the steps at the end of the card, then run every check
   script that card names to **READY**.

Two jobs always need the instructor, whatever the card says: anything run
from **sen-RT1**, and switching Vela to **LIVE**
([classroom use](../../../classroom-use.md)).

## The cards

| Project | Range pack | What's in it |
|---|---|---|
| 1 | [Team launch](project-01-team-launch.md) | Twelve data cards, the charter page |
| 2 | [Help desk](project-02-help-desk.md) | Symptom cards, the lookalike network, the help desk fault deck with user cards |
| 3 | [Lock it down](project-03-lock-it-down.md) | Default-login source, three practice emails, passphrase card, EICAR card, ten sample passwords, weak-account and scan ticket |
| 4 | [Small office rescue](project-04-small-office-rescue.md) | Round one and round two cards, user cards, the design-an-incident fault list |
| 5 | [Office upgrade](project-05-office-upgrade.md) | Placement cards, the family brief, the printed AI design, the share settings |
| 6 | [Guard the office](project-06-guard-the-office.md) | The audit sheet |
| 7 | [Build the makerspace](project-07-build-the-makerspace.md) | Client role cards, AI service figures, three sites, segmentation needs, address pairs, rtr-02 steps, the build fault list |
| 8 | [Segment the office](project-08-segment-the-office.md) | Subnet drills, the /27 moves, the eight-rule practice list, the MAC limit setting |
| 9 | [Game Day network](project-09-game-day-network.md) | The fault deck with symptom cards, the inject list for game day 2 |
| 10 | [Read the wire](project-10-read-the-wire.md) | Fault cards for the swap, five prompts, the scavenger hunt layout |
| 11 | [Branch office](project-11-branch-office.md) | Routing table and traceroute to read, the OSPF field list, put-it-back steps |
| 12 | [Store downtime SOC](project-12-store-downtime-soc.md) | Twelve event cards, the three events, the practice file, three organizations, twelve evidence cards, events crews may stage |
| 13 | [Network jobs and AI](project-13-network-jobs-and-ai.md) | Job cards and the source checklist |

Every address here is from the lab block 10.44.0.0/16, every domain ends in
.example, and every person and company is made up (most from
[Kestrel Bay](../../kestrel-bay.md)).
