# Lab 3.5: Filter between zones

> **Archived 2026-12-15: review material.** Now part of [Campaign 8: Segment the office](../project-08-segment-the-office.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The office is split into zones (Lab 3.4), but the previous network administrator
left a firewall that "mostly works". Staff complain they can't reach the
store server, yet an audit says staff can reach things they shouldn't.
Your team documents what the rules really do, diagnoses why, and
rebuilds the policy so every zone reaches only what it needs.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 7 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What does "first match wins" mean in a list of firewall rules?
2. What is a default-deny policy?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What do the inherited rules really do, and which mistakes break the policy?
2. How does rule order change what the network allows?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: kinds of firewalls, rule order, MAC flooding |
| 2 | Part 1. What do the rules really do? |
| 3 | Part 2. Fix and prove |
| 4 | Part 3. A screened subnet, and proof the firewall is stateful |
| 5 | Part 4. MAC flooding and port limits |
| 6 | Part 4, continued: crews swap and test each other's rules |
| 7 | Debrief, then the unit's practice questions |

## Devices

The zones from Lab 3.4, rebuilt for this lab by range control:

| Zone | VLAN | Subnet | Devices |
|---|---|---|---|
| 0 Management | untagged | 10.44.0.0/24 | rsw-01 (.1), sw-01 (.2), vela-01 (.10), sen-N1 (.21), adm-01 (.51), ops-01 (.91) |
| 1 Staff | 10 | 10.44.1.0/24 | ep-01 (.61), ep-02 (.62), ep-03 (.63) |
| 2 Servers | 20 | 10.44.2.0/24 | ep-10 (.70): the web store on TCP 3000, an internal admin site on TCP 80, a database on TCP 3306 |

ops-01 is your seat: WinBox, ssh and Vela.

## Range control: before you start

| Item | Ready when |
|---|---|
| Zones | Built by the lab profile **(to build: rsw-lab net-3-5)**: the Lab 3.4 reference design on rsw-01 and sw-01, endpoints moved with vela-zone, and the mirror on the trunk |
| The inherited rules | Loaded by the same profile from the instructor packet: a short rule list with planted mistakes |
| Saved settings | rsw-01 and sw-01 each have a saved copy of their provisioned settings |
| Access | A full-access RouterOS user for the team |

At the end, run the profile's reset, restore rsw-01 and sw-01, move every
endpoint back to zone 0 **(vela-zone 0)**, and run every check script to
READY.

## What students learn

- **A policy comes first**: who needs what, written down, then rules.
- **Rules are read top to bottom**; the first match wins. A broad rule
  above a narrow one hides it.
- **Default deny**: allow what's needed, drop the rest, log the drops.
- **Rule counters** show which rules traffic actually hits: evidence,
  not guesses.
- **Diagnose, fix, document** a segmented network as one job.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 3.5, 3.6 |
| CompTIA Network+ (N10-009) | 4.3, 5.1, 5.3 |
| Cisco CCNA (200-301) | 5.6 |
| AP Cybersecurity | 3.3 |

## Steps

### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.5). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Stateless and stateful firewalls: what connection state adds
  - Where a firewall sits: perimeter, internal (including a screened subnet) and on the host
  - Ordered rules: direction, criteria, action, and first match wins
  - Closing unused and vulnerable ports, and verifying both allowed and blocked traffic
  - MAC flooding: what happens to a switch whose MAC table fills, and why limiting MACs per port helps
- **Practice together:**
  - Read the eight-rule list on the range card (to build) and predict what each of five test connections will do.
- **Briefing.** Answer the briefing questions on your own before Part 1.

### Part 1. What do the rules really do?

1. **Write the intended policy** from these requirements, as a table
   (from zone, to zone, service, allow or drop, why):
   - staff use the web store (TCP 3000); nothing else on the server
   - only management reaches the internal admin site (TCP 80)
   - nothing outside the server zone reaches the database (TCP 3306)
   - management reaches every zone; no zone starts connections into
     management
   - the servers never start connections into the staff zone
2. **Test the reality.** Fill in a reachability matrix: from ep-01 (zone
   1) and ops-01 (zone 0), try each server service. Use:

```
nc -zv -w 2 10.44.2.70 3000
nc -zv -w 2 10.44.2.70 80
nc -zv -w 2 10.44.2.70 3306
```

   Record **open**, **refused** or **timed out** for each. Mark every
   cell that breaks the policy.
3. **Read the inherited rules** in WinBox (IP, Firewall, Filter Rules).
   Write each one in plain English, in order. Then **reset the
   counters**, rerun step 2, and note which rule each test hit.
4. **Diagnose.** For each broken cell, name the rule responsible and the
   kind of mistake (wrong order, wrong address or mask, wrong port,
   wrong direction, missing rule).

### Part 2. Fix and prove

5. **Plan the new rule list** on paper, in order, from your policy.
   The network lead signs off before anyone changes the router.
6. **Build it** with Safe Mode on: disable the inherited rules (don't
   delete them; they're evidence), add yours in order, end with drop and
   log between zones.
7. **Prove it.** Rerun the matrix. Every cell must match the policy.
   Check the counters: does every allow rule have hits? Is anything
   landing on the final drop that shouldn't?
8. **Watch it in Vela.** Try a blocked service from ep-01 a few times.
   What does Vela show? What does the router's log show? Why might an
   analyst want both?
9. **Document**: the policy, the inherited rules with each mistake
   explained, your rules in order, the before-and-after matrix, and the
   counter evidence.

### Part 3. A screened subnet, and proof the firewall is stateful

- **Make zone 2 a screened subnet.** Zone 2 holds the one server that
  staff reach. Tighten its rules so zone 1 reaches only the web ports
  (TCP 80 and 3000), nothing reaches the database (TCP 3306) from
  outside zone 2, and ep-10 can't start a connection into zone 1 at all.
  Verify every allowed and every blocked connection with nc, both ways.
- **Prove it's stateful.** Disable the rule that accepts established and
  related traffic, then try the same web request. What breaks, and why?
  Turn it back on and explain the difference in one paragraph.

### Part 4. MAC flooding and port limits

This part runs on the practice switch from the practice kit (any spare
switch that shows its MAC table, with two endpoints from the range card),
never on the bench. The instructor must be present.

- **Watch it fill.** Ping between the two endpoints and note the MAC
  table. Range control then runs a MAC flood from sen-RT1, plugged into
  the practice switch only. Watch the table count climb. What happens
  to traffic between the two endpoints?
- **Limit it.** Set a limit on learned MAC addresses for sen-RT1's port
  (the range card has the setting for the practice switch's model) and
  run the flood again. Show the table stays small.
- **Day 6: swap.** Each crew writes a short rule set for the other's
  zone and hands over five connections to test. The other crew predicts
  each result, tests it, and reports any rule that didn't do what its
  author meant.

## Evidence of learning

- The policy table and the before-and-after reachability matrix.
- The diagnosis of every inherited rule.
- The new rule list and counter evidence.

## Safety

- Safe Mode before every change. Never disable the rule that keeps your
  own management access until its replacement is in place.

## Debrief

Answer on your own. Questions 1 and 2 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which inherited mistake was hardest to spot by reading, and what
   evidence finally exposed it?
2. Explain "first match wins" with an example from today where moving
   one rule up or down changed what the network did.
3. In Lab 2.6 you guarded a guest network with a few rules. What changed
   when there were three zones, and how did writing the policy first
   help?
4. The firewall decides who may connect. Once a connection is allowed,
   the packets still have to find their way, sometimes across many
   routers. What does each router along the way need to know?
5. When you turned off the established and related rule, what broke? What does that tell you about how a stateful firewall sees a conversation?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| rsw-lab net-3-5 | Lab profile: builds the zones and the inherited rules, and resets them | **to build** |
| vela-zone | Moves endpoints between zones | built 2026-12-15 (not yet run on gear) |
| ep-10 database port | Something answering on TCP 3306 on ep-10 (the target guard already allows it) | **to check** |
| [Provision ops-01](../../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **ep-10's database.** The target guard allows TCP 3306, which
   suggests DVWA's database. Confirm it answers on the lab port, or pick
   another "internal" service for the database row.
