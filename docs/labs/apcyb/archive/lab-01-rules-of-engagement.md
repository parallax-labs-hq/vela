# Lab 1: Rules of engagement

> **Archived 2026-12-15: review material.** Now part of [Campaign 1: Open the SOC](../project-01-open-the-soc.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.

Before any security team touches a network, it agrees on **who does
what, what is allowed, and what the law says**. In this lab the team
forms itself, works through three real-world style cases about the law
and ethics of security work, writes its own rules of engagement, signs
the lab agreement and then takes its first look at the range it will
defend all year. Allow two class periods (about 100 minutes).

Course launch for Unit 1 (the course's Lesson 1.0 as a project).

| | |
|---|---|
| Unit | 1 · Introduction to Security |
| Mode | TEST (practice traffic only) |
| Team | The whole team, 5 to 8 students |
| Devices | vela-01 (TEST mode), analyst seats |

> **Authorization, isolation, consent.** Nothing is attacked today. The
> cases are made up. The lab agreement you sign today is what makes
> every later hands-on lab allowed: no signature, no lab.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Is it ever OK to test whether a website's password page can be
  tricked? Who would have to say yes?
- Think of a team you have been on. What made it work, or not?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. What makes security testing legal and ethical, and what turns the
   same action into a crime?
2. How will your team divide the work and keep everyone safe and
   accountable all year?

## Range setup: before you start

The team's **range lead** (a rotating role; pick the first one in Part
A, so a volunteer does this table) gets the range ready with the
[setup guides](../../../range-builds.md). A **supervising adult** is
present and keeps the signed agreements.

| Item | Ready when |
|---|---|
| Range | vela-01 ends vela-check in **READY** and Vela is in **TEST** mode (practice traffic, no network watched) |
| Readings | The course's [attack-lab safety rules](https://github.com/parallax-labs-hq/apsec-course-repo/blob/main/course-guide/attack-lab-safety.md) and [lab companies](https://github.com/parallax-labs-hq/apsec-course-repo/blob/main/course-guide/lab-company.md) are open on every seat |
| Agreements | One printed lab agreement per student, with the family signature line |

## What you learn

- Security work is legal only with **written authorization** that names
  the systems, the time and the techniques; the same action without it
  is unauthorized access.
- Professionals follow **codes of ethics** and laws about data (personal,
  health, student and payment card data).
- A security team runs on **roles, rules of engagement and evidence**.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 2.1.B, 2.1.F; Security+ 1.1, 5.6.

## Part A: Form the team (20 minutes)

1. **Pick roles for this lab**: range lead, scribe, and everyone else
   blue. Read the role table on the
   [AP Cybersecurity labs](../README.md#how-a-team-works) page.
2. **Write the team charter** (half a page): your team name, how you
   decide when you disagree, how roles rotate, how you share evidence
   (one shared evidence log), and what happens if someone breaks a rule.

## Part B: Three cases (40 minutes)

Read each made-up case, decide as a team, and write your reasoning.

| Case | What happened | Your questions |
|---|---|---|
| 1. The helpful hacker | A student finds that the school's lunch-payment page shows other students' balances by changing a number in the address. They try 50 numbers "to prove it" and post a screenshot | Legal? Ethical? What should they have done instead? |
| 2. The contractor | Left Coast Boardshop hires a firm to test its web store. The contract lists the store, two weekends and "no denial of service". A tester also scans Left Coast's email server "because it was right there" | Which part was authorized? What is the harm in the rest? |
| 3. The curious admin | An IT administrator at WorstBuy can read every customer's loyalty record and looks up a neighbor's purchases | Is having access the same as being allowed? Which laws or policies apply? |

3. **For each case** write: what was authorized, what wasn't, who could
   be harmed, and the right action.
4. **Read the attack-lab safety rules** together and find the rule that
   each case breaks.

## Part C: Your rules of engagement (20 minutes)

5. **Write the team's rules of engagement** for this course: which
   systems you may attack (only lab systems a lab names), from where
   (only sen-RT1), when (only during the lab), what is never allowed, and
   the stop word anyone can say to freeze an exercise.
6. **Sign the lab agreement.** Each student signs; the supervising adult
   collects them with the family signatures.

## Part D: First look at the range (20 minutes)

7. **Open Vela** at http://10.44.0.10:8040. Find the TEST banner and the
   dashed line. Name the panels you already know from
   [Lab 1: Hello, Vela!](../../lab-01-hello-vela.md).
8. **Draw the range**: every device on the
   [range table](../README.md#the-ap-cybersecurity-range), its address and
   its job. Mark the one device that is allowed to attack.

## Evidence of learning

- The team charter and the three case write-ups.
- The team's rules of engagement and the signed agreements (kept by the
  supervising adult, never in a repository).
- The range drawing.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** What makes security testing legal and
   ethical, and what turns the same action into a crime? Cite the cases
   that prove your answer.
2. **Mission question 2.** How will your team divide the work and keep
   everyone safe and accountable all year? Cite your charter and rules.
3. Think ahead: one device on your drawing is allowed to attack. What
   would have to be true about the network around it so that an attack
   can never leak out of the lab?

## Reset

Nothing to reset. File the team charter and rules of engagement in the
team's shared folder.

## Notes for parallax (draft only)

- Replaces the course's Lesson 1.0 as a team project; the lesson stays as
  reading.
- The three cases are made up; real-world equivalents can be cited by the
  team as research, not copied in.
