# Lab 5: Threat brief

> **Archived 2026-12-15: review material.** Now part of [Campaign 1: Open the SOC](../project-01-open-the-soc.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> The three campaign replays come from range play threat-brief *(to
> build)*.

Left Coast Boardshop's leaders want to know **who** is coming after them, not just
what happened. Three made-up attack campaigns replay in Vela, each with a
case file of extra clues (forum posts, a ransom note, a leaked chat). The
team profiles each adversary by **skill level and motive**, ties the
profile to evidence, and briefs leadership on which one worries them
most. Allow two class periods (about 100 minutes).

Leans on College Board topic 1.3 (adversary types) and the Unit 1
scenarios.

| | |
|---|---|
| Unit | 1 · Introduction to Security |
| Mode | TEST (replayed practice traffic) |
| Team | Three pairs or trios, one campaign each, then the whole team |
| Devices | vela-01 (TEST mode, replays), analyst seats |

> **Authorization, isolation, consent.** The campaigns, groups, posts and
> notes are made up and replayed as synthetic traffic. Don't research or
> visit real criminal forums or leak sites.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Why would someone attack a company they have never heard of?
- Is a teenager with a downloaded tool as dangerous as a government
  team? Why or why not?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How can you tell an adversary's skill level from the evidence they
   leave?
2. How does knowing an adversary's motive change what a defender
   protects first?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../range-builds.md). No supervising adult is needed
for TEST mode.

| Item | Ready when |
|---|---|
| Range | vela-01 ends vela-check in **READY**; Vela in **TEST** mode |
| Replays *(to build)* | Range play **threat-brief** loads three campaign replays (A, B, C) into Vela's scenario list and puts the three case files on the team share |

## What you learn

- **Adversary types**: script kiddies (bought or borrowed tools),
  hacktivists (a cause), insiders (access they already have), organized
  criminals (money), nation-state and cyberterrorist groups (politics,
  disruption, new tools and zero-days).
- **Skill shows in evidence**: noisy known tools and copied commands vs.
  quiet, custom, patient work.
- Motive predicts the **target**: data to sell, a message to post, a
  system to break, a grudge.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 1.3.A, 2.1.B, 2.1.C, skill 3.D; Security+ 2.1.

## Part A: Work your campaign (45 minutes)

1. **Play your campaign.** In Vela at http://10.44.0.10:8040, open the
   scenario list, start your campaign (A, B or C) and watch it once
   without clicking.
2. **Collect the evidence.** Fill the table from the Alert queue, Event
   stream and ATT&CK techniques panels:

   | Clue | Where (panel or case file) | What it suggests about skill | What it suggests about motive |
   |---|---|---|---|

   Look at: the tools named in alerts (a scanner's name in the
   user-agent is a known tool), how fast and how noisy each step is,
   what the attacker went after, and what the case file says.
3. **Profile the adversary**: type, skill (low, medium, high), motive,
   and your confidence, with the three clues that convinced you most.

## Part B: Brief leadership (40 minutes)

4. **Each group presents** its profile in three minutes. Others
   challenge one claim with "what's the evidence?"
5. **Rank the threats together**: which adversary is most likely to
   come back, which could do the most harm, and why.
6. **Write the one-page threat brief** for Left Coast Boardshop: the three
   adversaries, what each wants, and the top defense against each.

## Evidence of learning

- Each group's evidence table and profile.
- The team's ranking and the threat brief.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How can you tell an adversary's skill level
   from the evidence they leave? Cite the evidence that proves your
   answer.
2. **Mission question 2.** How does knowing an adversary's motive change
   what a defender protects first? Cite the evidence that proves your
   answer.
3. In Lab 3 the password attack used a word list built from a profile
   page. Which adversary type from today's brief would most likely do
   that, and what does that tell you about who to train first?

## Reset

Remove the three replays from the scenario list (range play
**threat-brief --remove**).

## Notes for parallax (draft only)

- Range play threat-brief *(to build)*: three synthetic campaigns with
  the scenario engine (noisy kiddie with a scanner, hacktivist defacing
  the store, quiet insider exporting data at night), plus made-up case
  files. Profiles and expected rankings go on the instructor site.
