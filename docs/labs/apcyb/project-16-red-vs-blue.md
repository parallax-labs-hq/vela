# Project 16: Red vs Blue: Defend Left Coast Boardshop

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Scoring uses the **Red vs blue** view in Vela.

The whole year in one exercise, set in [Kestrel Bay](../kestrel-bay.md). Left Coast Boardshop has hired
Seawall Security, the firm you work for, to defend its network for the day. The network runs on the full
range: staff computers, a file server, the web store, a Wi-Fi network
and Vela watching it all. The **blue team** has one period to harden and
watch it. Then a **red team** of classmates, playing one of the year's attacker groups (Null Society, the Static Gulls or Copperhand), gets a **time-boxed,
written scope** and tries to reach a goal. Both sides score: red for
every objective reached, blue for every step detected and every
objective stopped. Allow four class periods (about 200 minutes).

Brings together Units 1 to 5 and the course capstone, Secure it, end to
end.

| | |
|---|---|
| Unit | 6 · After the Exam |
| Mode | LIVE on the closed lab network |
| Teams | Blue teams of four (network, hosts, applications, SOC), a red cell of three that rotates each round, and the range lead as **white team** (range control and referee) |
| Devices | rsw-01, sw-01, ap-01, vela-01, sen-N1, sen-H1, sen-RT1, adm-01 (white team only), ep-01, ep-02, ep-03, ep-10, ops-01, analyst seats |

> **Authorization, isolation, consent.** The red cell attacks only the
> targets and the techniques in the signed **rules of engagement** below,
> only from sen-RT1, and only during the round. The white team can stop
> the exercise at any moment with the word **"freeze"**: everyone takes
> their hands off the keyboard. adm-01 is never a target. Every account
> and file is made up.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- Think back over the year: which control did you trust most, and why?
- What do you expect to see first in Vela when an attack starts?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. Which layers of defense actually stop or slow a determined red team?
2. Where are the gaps in detection coverage, and how would you close them?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Baselines | rsw-01, sw-01 and ap-01 configurations saved as **baseline-lab43**; range play **leftcoast-day** restores every endpoint to its starting state |
| Starting weaknesses | leftcoast-day leaves known weaknesses for the blue team to find: weak made-up passwords on ep-01, an open file listing on ep-02, DVWA at **low** on ep-10, no firewall rules between staff and servers, an unused switch port enabled |
| Honeypot | sen-H1 ([Provision sen-H1](../../setup/provision-sen-h1.md), draft) running fake services on the lab network |
| Scoreboard | Vela's **Red vs blue** view. The white team signs in as an admin, the blue team as analysts. Sign-in must be **on**, or blue sees every red step |
| Rules of engagement | Printed and signed by every red cell member and the white team |
| Paperwork | LIVE sign-off and lab agreements on file |

### Rules of engagement (red cell)

| Item | Value |
|---|---|
| Targets | ep-01 (10.44.0.61), ep-02 (10.44.0.62), ep-10 (10.44.0.70), sen-H1 (10.44.0.45). Nothing else |
| Window | The 30-minute round the white team announces; nothing before or after |
| Allowed | Scanning, password guessing at no more than one try per second, web attacks on ep-10, signing in with credentials found during the round |
| Not allowed | Denial of service or flooding, attacking Vela, sensors, network gear or adm-01, changing or deleting blue team data, anything on a device outside the lab |
| Objectives | O1: list every service on the targets. O2: sign in to any staff account. O3: read the file "q3-roadmap.txt" on ep-02. O4: read the users table from DVWA on ep-10 (the white team may add the WorstBuy store on port 3000 and says so before round 1) |
| Evidence | Each objective counts only with a screenshot and the time, given to the white team |
| Emergency | Say "freeze". The white team's decision is final |

## What students learn

- **Defense in depth** in practice: no single control stops everything;
  layers slow, detect and contain.
- **Detection coverage**: an attack step nobody saw is a gap, even if the
  attack failed.
- How a real engagement runs: **scope, rules of engagement, a time
  window, a referee, a report**.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 2.1.C, 2.1.G, 3.1,
3.4.D, 3.5, 4.4, 5.6, skill 3.D; Security+ 4.4, 4.8; Network+ 4.3.

## Part A: Harden and watch (blue, 50 minutes)

The red cell reads its rules of engagement and plans, at sen-RT1, with
no traffic sent.

1. **Split the work** across the four blue roles:

   | Role | Owns | Starts with |
   |---|---|---|
   | Network | rsw-01 and sw-01 firewall and ports | Rules between staff and servers; disable the unused port |
   | Hosts | ep-01 and ep-02 | Passwords, lockout, permissions, closing the open file listing |
   | Applications | ep-10 | DVWA security level, anything else exposed |
   | SOC | Vela | Which alerts to watch, who calls what |

2. **Write every change** in the team's change log (device, change, time,
   who) before you make it. Changes go only on your own team's devices.
3. **Prove each change** with a quick test (as in your earlier labs) and
   note the evidence.

## Part B: The rounds (two rounds of 30 minutes)

4. **The white team opens round 1** in the **Red vs blue** view (**Start the
   round**) and logs every red step there as it happens. The red cell works its objectives
   inside the rules of engagement.
5. **The SOC calls what it sees.** For every attack step, the SOC writes
   the time, the alert or evidence, and its guess at the red cell's
   goal. Type it into **Call it** in the **Red vs blue** view, which stamps the
   time. The white team matches each call to a step in the red cell's log.
6. **Blue may respond** during the round with changes in the change log
   (for example, blocking sen-RT1's address on rsw-01 after a confirmed
   attack). A response the white team judges disproportionate (cutting
   off a whole zone of users) costs points.
7. **The white team closes the round** with "freeze" (**End the round**), sets
   the result of each objective, restores
   leftcoast-day if needed, and a new red cell takes sen-RT1 for round 2.

## Part C: Score and report (60 minutes)

8. **Open the Red vs blue view.** Vela adds up the points per team and shows
   each gap. **Report for the write-up** has the tables for step 9.

   | Score | Points |
   |---|---|
   | Red: each objective reached, with evidence | 3 |
   | Blue: each red step detected and called within 5 minutes | 1 |
   | Blue: each objective the red cell attempted and did not reach | 2 |
   | Blue: a gap (red step with no detection) | 0, and goes in the report |

9. **Write the joint report** (red and blue together), in the shape of a
   real penetration-test report: scope and rules, what red tried and
   achieved, what blue detected and when, the gaps, and the top five
   fixes for Left Coast Boardshop in priority order with the space each protects
   (physical, network, device, application and data).
10. **Present** in five minutes per team: one control that worked, one
    gap, and the fix.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

- The change log with proof for each change.
- The SOC's call log and the red cell's evidence.
- The score, the joint report and the presentation.

## Debrief

What you learned. Answer each mission question with evidence from this campaign, then the last question.

1. **Mission question 1.** Which layers of defense actually stop or slow a determined red team? Cite the evidence that proves your answer.
2. **Mission question 2.** Where are the gaps in detection coverage, and how would you close them? Cite the evidence that proves your answer.
3. Look back at the year: which earlier lab's evidence (a scan, an ARP table, a log line, a hash) did you lean on most today, and why does that kind of evidence matter in a real incident?

## Reset

Restore **baseline-lab43** on rsw-01, sw-01 and ap-01, run range play
**leftcoast-day --reset**, clear the exercise's alerts (**Admin**, **Action toolkit**, **Clear it**), and file the
signed rules of engagement.

## Notes for parallax (draft only)

- Needs most of the range: sw-01 (ports and mirror) and sen-H1 are the open items.
- Scoreboard: **built 2026-12-29 (draft)**, the Red vs blue view.
- Range play leftcoast-day is **built** (2026-12-29, draft): run on each
  endpoint, it plants that endpoint's starting weakness (ep-01 weak staff
  passwords, ep-02 an open file listing with q3-roadmap.txt, ep-10 DVWA at low)
  and --reset puts it back. The two network weaknesses (W4 firewall, W5 switch
  port) come with the switch/router baseline (baseline-lab43). The weakness
  list and scoring key are on the instructor site.
- For a class with several blue teams on one range, teams take turns
  defending; a second range makes it parallel.
