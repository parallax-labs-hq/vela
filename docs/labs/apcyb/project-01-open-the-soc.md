# Project 1: Open the SOC

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

**Seawall Security** is the firm companies in [Kestrel Bay](../kestrel-bay.md) call when someone attacks them, and it's opening a new security operations center (SOC). Marisol Tran, who runs the SOC, has hired your team as its interns, placed there by Mr. Theo Lindgren, who teaches cybersecurity at Kestrel Bay High. The first client is already on the phone: Priya Hale, security chief at **Left Coast Boardshop**, the online skate and snowboard company in the Foundry district. Before anyone touches an attack, the team sets its rules: who does what, what the law allows and what every member signs. Then the team learns who it is up against by profiling three made-up attacker groups (**Null Society**, **Static Gulls** and **Copperhand**) from evidence, and finishes by triaging an automated attack, first by hand and then with an AI triage helper that has to show its evidence for every call.

| | |
|---|---|
| Unit | 1 |
| Days | 6 (about 300 minutes) |
| Mode | TEST, LIVE |
| Team | The whole team: everyone takes a turn as range lead, analyst and scribe; roles are assigned in Mission A |
| Devices | vela-01, sen-N1, sen-RT1, ep-01, ep-02, ep-10, analyst seats |
| Missions | A. Rules of engagement (2 days); B. Threat brief (2 days); C. Machine speed (2 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p01), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- What is the difference between a hacker who gets paid by a company to break in and one who gets arrested for it?
- When an alarm goes off a hundred times a day, what happens to the people who are supposed to answer it?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. What rules and roles let a security team work fast without breaking the law or each other's trust?
2. Who attacks organizations, what do they want, and how does that change what a defender watches for?
3. When attacks arrive at machine speed, what can an AI helper take off the analyst, and what must a person still check?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Rules of engagement

| Item | Ready when |
|---|---|
| Range | vela-01 ends vela-check in **READY** and Vela is in **TEST** mode (practice traffic, no network watched) |
| Readings | The course's [attack-lab safety rules](https://ap-cybersecurity.parallax-labs.org/start/#attack-lab-safety) and [lab companies](https://ap-cybersecurity.parallax-labs.org/start/#our-lab-company) are open on every seat |
| Agreements | One printed lab agreement per student, with the family signature line |

### For Mission B: Threat brief

| Item | Ready when |
|---|---|
| Range | vela-01 ends vela-check in **READY**; Vela in **TEST** mode |
| Replays | Range play **threat-brief** loads three attack replays (A, B, C) into Vela's scenario list and puts the three case files on the team share |

### For Mission C: Machine speed

| Item | Ready when |
|---|---|
| Range | Every listed device ends vela-check in **READY**; Vela in **LIVE** mode |
| Red team | Range play **auto-campaign** ready on sen-RT1: a ping sweep, a port scan, a web scanner and SQL injection against ep-10, then SSH guessing on whichever endpoint answered, all in about 4 minutes. Run it twice: once for Round 1, once for Round 2 |
| AI triage helper | Installed on vela-01 ([how](../../range-tools.md#vela-helper-the-ai-triage-helper)), and switched **off** for Round 1 and **on** for Round 2. In Vela, an admin opens **Admin**, then **Action toolkit**, then **Classroom controls** |
| Timer | A 10-minute timer on the projector for each round |
| Paperwork | LIVE sign-off and lab agreements on file |

## What you learn

### Mission A: Rules of engagement

- Security work is legal only with **written authorization** that names
  the systems, the time and the techniques; the same action without it
  is unauthorized access.
- Professionals follow **codes of ethics** and laws about data (personal,
  health, student and payment card data).
- A security team runs on **roles, rules of engagement and evidence**.

### Mission B: Threat brief

- **Adversary types**: script kiddies (bought or borrowed tools),
  hacktivists (a cause), insiders (access they already have), organized
  criminals (money), nation-state and cyberterrorist groups (politics,
  disruption, new tools and zero-days).
- **Skill shows in evidence**: noisy known tools and copied commands vs.
  quiet, custom, patient work.
- Motive predicts the **target**: data to sell, a message to post, a
  system to break, a grudge.

### Mission C: Machine speed

- Automated and AI-driven attacks are **fast, broad and adaptive**: they
  try many targets at once and change course when something fails.
- Defenders use AI to **sort, score and summarize** more alerts than a
  person can read, which buys time.
- AI output is a **lead, not a verdict**: an analyst checks its evidence,
  catches its mistakes and makes the call.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 1.3.A, 1.4.A, 1.5, 1.5.A, 1.5.B, 2.1.B, 2.1.C, 2.1.F, 3.5.B, skill 3.D; Security+ 1.1, 2.1, 4.4, 4.7, 5.6.

## Mission A: Rules of engagement (2 days)

Before any security team touches a network, it agrees on **who does
what, what is allowed, and what the law says**. In this mission the team
forms itself, works through three real-world style cases about the law
and ethics of security work, writes its own rules of engagement, signs
the lab agreement and then takes its first look at the range it will
defend all year. Allow two class periods (about 100 minutes).
Course launch for Unit 1 (the course's Lesson 1.0 as a campaign).

**Roles for this mission:** The whole team, 5 to 8 students.

> **Authorization, isolation, consent.** Nothing is attacked today. The
> cases are made up. The lab agreement you sign today is what makes
> every later hands-on lab allowed: no signature, no lab.

### Part A: Form the team (20 minutes)

1. **Pick roles for this mission**: range lead, scribe, and everyone else
   blue. Read the role table on the
   [AP Cybersecurity labs](README.md#how-a-team-works) page.
2. **Write the team charter** (half a page): your team name, how you
   decide when you disagree, how roles rotate, how you share evidence
   (one shared evidence log), and what happens if someone breaks a rule.

### Part B: Three cases (40 minutes)

Read each made-up case, decide as a team, and write your reasoning.

| Case | What happened | Your questions |
|---|---|---|
| 1. The helpful hacker | A student finds that the school's lunch-payment page shows other students' balances by changing a number in the address. They try 50 numbers "to prove it" and post a screenshot | Legal? Ethical? What should they have done instead? |
| 2. The contractor | Last year, before it called Seawall, Left Coast Boardshop hired another firm to test its web store. The contract listed the store, two weekends and "no denial of service". A tester also scanned Left Coast's email server "because it was right there" | Which part was authorized? What is the harm in the rest? |
| 3. The curious admin | An IT administrator at WorstBuy can read every customer's loyalty record and looks up a neighbor's purchases | Is having access the same as being allowed? Which laws or policies apply? |

3. **For each case** write: what was authorized, what wasn't, who could
   be harmed, and the right action.
4. **Read the attack-lab safety rules** together and find the rule that
   each case breaks.

### Part C: Your rules of engagement (20 minutes)

5. **Write the team's rules of engagement** for this course: which
   systems you may attack (only lab systems a lab names), from where
   (only sen-RT1), when (only during the lab), what is never allowed, and
   the stop word anyone can say to freeze an exercise.
6. **Sign the lab agreement.** Each student signs; the supervising adult
   collects them with the family signatures.

### Part D: First look at the range (20 minutes)

7. **Open Vela** at http://10.44.0.10:8040. Find the TEST banner and the
   dashed line. Name the panels you already know from
   [Lab 1: Hello, Vela!](../lab-01-hello-vela.md).
8. **Draw the range**: every device on the
   [range table](README.md#the-ap-cybersecurity-range), its address and
   its job. Mark the one device that is allowed to attack.

### Evidence from Mission A

- The team charter and the three case write-ups.
- The team's rules of engagement and the signed agreements (kept by the
  supervising adult, never in a repository).
- The range drawing.

Review material: the archived lab [Rules of engagement](archive/lab-01-rules-of-engagement.md) has its own briefing and debrief questions for practice.

## Mission B: Threat brief (2 days)

Left Coast Boardshop's leaders have asked Seawall **who** is coming after them, not just
what happened. Three made-up attacks replay in Vela: A is
**Null Society**, an organized criminal group that talks like a
movement ("You are nothing to them") and is after money; B is the **Static
Gulls**, hacktivists angry that Left Coast now sells its limited boards to paying
**Early Tide** members first; C is **Copperhand**, a quiet insider after
Left Coast's secret board designs. Each comes with a
case file of extra clues (forum posts, a ransom note, a leaked chat). The
team profiles each adversary by **skill level and motive**, ties the
profile to evidence, and briefs leadership on which one worries them
most. Allow two class periods (about 100 minutes).

Leans on College Board topic 1.3 (adversary types) and the Unit 1
scenarios.

**Roles for this mission:** Three pairs or trios, one attack each, then the whole team.

> **Authorization, isolation, consent.** The attacks, groups, posts and
> notes are made up and replayed as synthetic traffic. Don't research or
> visit real criminal forums or leak sites.

### Part A: Work your attack (45 minutes)

1. **Play your attack.** In Vela at http://10.44.0.10:8040, open the
   scenario list, start your attack (A, B or C) and watch it once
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

### Part B: Brief leadership (40 minutes)

4. **Each group presents** its profile in three minutes. Others
   challenge one claim with "what's the evidence?"
5. **Rank the threats together**: which adversary is most likely to
   come back, which could do the most harm, and why.
6. **Write the one-page threat brief** for Left Coast: the three
   adversaries, what each wants, and the top defense against each.

### Evidence from Mission B

- Each group's evidence table and profile.
- The team's ranking and the threat brief.

Review material: the archived lab [Threat brief](archive/lab-05-threat-brief.md) has its own briefing and debrief questions for practice.

## Mission C: Machine speed (2 days)

Attackers now use automation and AI to scan, guess and adapt faster than
any person could. Defenders answer with automation and AI of their own,
with a person checking every call. In this mission an **automated attack**
hits the lab network, and students triage it twice: first by hand, then
with an **AI triage helper**, verifying everything it says. Allow two
class periods (about 100 minutes).

Leans on College Board Scenarios 1D, AI-Powered Cyberattacks, and 1E,
AI-Powered Cyber Defense.

**Roles for this mission:** Pairs.

> **Authorization, isolation, consent.** The attack targets only ep-01,
> ep-02 and ep-10, from sen-RT1, on the closed lab network. The AI helper
> sees only this mission's alerts, which contain no personal data.

### Round 1: By hand (30 minutes)

1. **Open Vela** at http://10.44.0.10:8040, LIVE banner showing. Open
   the Alert queue and the ATT&CK techniques panel.
2. **The attack runs.** Start the 10-minute timer when the
   range lead starts auto-campaign.
3. **Triage by hand.** In 10 minutes, fill as many rows as you can:

   | Time | Alert | Source → destination | Attack stage (recon, access, action) | Priority 1 to 3 |
   |---|---|---|---|---|

4. **Stop at the timer.** Count your rows and the alerts left untouched
   in the queue. Write the time you first knew which endpoint the
   attacker got furthest with (or "not yet").

### Round 2: With the AI helper (35 minutes)

5. **The helper is on.** The range lead switches on the AI triage
   helper and runs auto-campaign again.
6. **Read the helper's summary.** For each group of alerts, it gives a
   stage, a priority, a confidence and the evidence it used.
7. **Verify five calls.** Pick five of its calls, including the one it
   is most sure of and the one it is least sure of. For each, open the
   alerts it cites and decide: **agree**, **disagree** or **can't tell**.
   Write the proof.
8. **Find its mistake.** At least one call in every run is wrong or
   overconfident. Find it and say what the helper missed.
9. **Stop at the timer** and record the same numbers as step 4.

### Part C: Compare and decide (25 minutes)

10. **Fill the comparison:**

    | | Round 1 (by hand) | Round 2 (helper plus you) |
    |---|---|---|
    | Alerts triaged in 10 minutes | | |
    | Time to know the attacker's furthest point | | |
    | Mistakes caught | | |

11. **Signs of automation.** List three things in the evidence that show
    the attacker was a program, not a person typing (for example, the
    time between steps, how many targets at once, how it reacted when a
    login failed).
12. **Where the person stays in the loop.** Write two decisions at
    Left Coast Boardshop the helper should never make alone, and why.

### Evidence from Mission C

- Both triage tables and the comparison.
- The five verified calls with proof, and the helper's mistake.
- The signs of automation and the two human-only decisions.

Review material: the archived lab [Machine speed](archive/lab-06-machine-speed.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The team's signed rules of engagement, three adversary profiles and a one-page triage playbook that says what the AI helper may and may not decide.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** What rules and roles let a security team work fast without breaking the law or each other's trust? Cite the evidence that proves your answer.
2. **Mission question 2.** Who attacks organizations, what do they want, and how does that change what a defender watches for? Cite the evidence that proves your answer.
3. **Mission question 3.** When attacks arrive at machine speed, what can an AI helper take off the analyst, and what must a person still check? Cite the evidence that proves your answer.
4. Think ahead: today the attacks came to the team. Most real attacks start with one person clicking, typing or connecting to the wrong thing. Which person on your team would an attacker pick first, and why?

## Reset

### After Mission A

Nothing to reset. File the team charter and rules of engagement in the
team's shared folder.

### After Mission B

Remove the three replays from the scenario list (range play
**threat-brief --remove**).

### After Mission C

Clear both runs' alerts from the Alert queue (Admin view, Classroom
settings) and switch the AI triage helper off.

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 1, 5, 6 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Replaces the course's Lesson 1.0 as a team campaign; the lesson stays as
  reading.
- The three cases are made up; real-world equivalents can be cited by the
  team as research, not copied in.

### From Mission B

- Range play threat-brief is **built** (2026-12-29, draft): three synthetic attacks with
  the scenario engine (Null Society's newest recruit with a noisy
  scanner, the Static Gulls defacing the store, Copperhand exporting
  data at night), plus made-up case
  files. Profiles and expected rankings go on the instructor site.

### From Mission C

- AI triage helper: **built 2026-12-29 (draft)**, a local open-weight model on
  vela-01 that reads only Vela alerts ([ADR 0011](../../decisions/0011-ai-triage-helper.md),
  waiting for your OK). Its own mistakes count first. If it makes none, Vela
  turns one call into a wrong one, a different one each run, and only a
  signed-in admin sees which.
- The College Board AP Classroom AI lab may cover the same goal: use it
  instead if it does (course rule).
