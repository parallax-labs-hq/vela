# Lab 9: Tailgate drill

> **Archived 2026-12-15: review material.** Now part of [Campaign 4: Secure the building](../project-04-secure-the-building.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.

Physical attacks rarely need tools: a held door, a glance at a screen, a
document in the recycling. The team turns a corner of the lab room into
Left Coast Boardshop's **"server room"** and runs a **consented drill**: the red cell
tries a set of physical attacks from cards, the blue cell guards with
controls it chose, and everyone scores which control caught which
attempt. Then the sides swap. Allow three class periods (about 150
minutes).

Leans on College Board topic 2.2 (physical vulnerabilities and attacks)
and the Unit 2 scenario.

| | |
|---|---|
| Unit | 2 · Securing Spaces |
| Mode | TEST (no network part) |
| Team | Red cell and blue cell (4v4, or 2v3 for smaller teams), swapping each round |
| Devices | None attacked. Props: tape, paper badges, a "secure" box, a staged screen on a spare endpoint with a made-up password, a recycling bin with made-up documents |

> **Authorization, isolation, consent.** Only teammates who agreed to the
> drill take part, only inside the marked area of the lab room, only
> during the lab. Never try any of this on anyone outside the team, in
> any other room, or on real badges, doors, screens or documents. No
> touching people or their belongings; no running. Anyone can say the
> stop word.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Have you ever held a door for someone you didn't know? What made it
  feel normal?
- Where have you seen a password written down?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. Which physical attacks work without any tools, and which human habits
   do they use?
2. Which controls stop or catch each attack, and how do you rate the risk
   when they are missing?

## Range setup: before you start

The team's **range lead** sets up the props. A **supervising adult**
approves the marked area and is present for the drill.

| Item | Ready when |
|---|---|
| Server room | A corner of the lab marked with tape, one "door" gap, a box labeled "SECURE" holding a made-up flag card |
| Badges | Paper badges for blue only; red gets none |
| Staged screen | A spare endpoint signed in as a made-up user, a sticky note with a made-up password nearby |
| Recycling | A bin with made-up documents, one of which lists a made-up door code |
| Attack cards | Six cards: tailgating, piggybacking (asking to be let in), shoulder surfing, dumpster diving, pretexting a visitor, a "cloned badge" (a photocopy of a blue badge) |

## What you learn

- **Physical attacks**: social engineering in person, piggybacking,
  tailgating, shoulder surfing, dumpster diving, card cloning.
- Threats (people and also fire, flood and power loss) exploit physical
  vulnerabilities to **get in, disrupt, steal or change** things.
- Physical risk is **high** when sensitive systems are exposed,
  **moderate** when an area could be a foothold, **low** when little of
  value is reachable.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 2.2.A, 2.2.B, 2.2.C, 2.3.B, 2.1.A; Security+ 2.2, 5.6; CCNA 5.2.

## Part A: Plan (30 minutes)

1. **Blue picks controls** (at most four, written down): for example a
   badge check at the door, a "no tailgating" rule, a locked screen,
   a shredder rule, a visitor log, a guard who challenges strangers.
2. **Red draws three attack cards** and plans each attempt within the
   rules (no touching, no leaving the room, stop word).
3. **Both sides predict**: which attempts will work?

## Part B: Round 1 (35 minutes)

4. **Red runs its three attempts**, one at a time, while one teammate
   from each side keeps the score sheet:

   | Attempt | Card | Worked? | Which control caught it, if any | Time |
   |---|---|---|---|---|

5. **After each attempt**, pause for one minute: red explains what it
   relied on (helpfulness, distraction, a written password), blue
   explains what it saw.

## Part C: Swap and round 2 (35 minutes)

6. **Swap sides.** The new blue team improves the controls using what it
   learned; the new red team draws three cards.
7. **Run and score** as in Part B.

## Part D: Rate and recommend (50 minutes)

8. **Rate the physical risk** of each successful attempt (high, moderate,
   low) with the reason, using the server room's contents.
9. **Recommend layered controls** for Left Coast Boardshop's real server room:
   physical (locks, mantraps, cameras), technical (badge readers that
   flag a badge used twice, screen locks) and managerial (training,
   visitor policy, clean desk). Say which attack each stops.
10. **Write a half-page awareness note** for Left Coast staff on the three
    habits that let the most attempts through.

## Evidence of learning

- Both teams' control plans and predictions.
- The score sheets.
- The risk ratings, the layered controls and the awareness note.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** Which physical attacks work without any
   tools, and which human habits do they use? Cite the score sheets.
2. **Mission question 2.** Which controls stop or catch each attack, and
   how do you rate the risk when they are missing? Cite the score sheets.
3. In Lab 7 you named social engineering tactics in a phone call. Which
   of those same tactics showed up in person today, and was it easier or
   harder to resist face to face?

## Reset

Remove the tape and props, shred the made-up documents, and sign the
spare endpoint out.

## Notes for parallax (draft only)

- The drill stays inside the team and the room on purpose; the
  supervising adult approves the area. Card texts and a scoring key go on
  the instructor site.
