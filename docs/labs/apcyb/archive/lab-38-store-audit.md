# Lab 38: Store audit

> **Archived 2026-12-15: review material.** Now part of [Project 14: Secure the store](../project-14-secure-the-store.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses the practice store (OWASP Juice Shop, shown as "Parallax Supply
> Co.") on ep-10, which is vulnerable on purpose.

Parallax Supply Co.'s owner hired the team to audit the online store
before the holiday rush. The red cell probes it from sen-RT1 for broken
access control and exposed data: pages that should need a sign-in, other
customers' baskets, files left where anyone can download them. The blue
cell turns every finding into a rule the store must follow and writes
the store's security policies. Allow three class periods (about 150
minutes).

Leans on College Board topics 5.1 (file and application vulnerabilities)
and 5.2 (access control and web application policies).

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | LIVE on the closed lab network |
| Team | Red cell (2, auditors in the browser on sen-RT1), blue cell (2 to 3, policy writers), audit lead (1, owns the report) |
| Devices | ep-10 (the store), sen-RT1, sen-N1, vela-01, analyst seats |

> **Authorization, isolation, consent.** The only target is the practice
> store at http://10.44.0.70:3000/, reachable only on the lab network, and
> tested only from sen-RT1. The owner's written scope is the practice
> card. Testing any other website, including your school's, is an attack
> on someone else's system: illegal, and against your lab agreement.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- On a shopping site, what should you be able to see about other
  customers? What should you never see?
- What's the difference between a locked door and a door with no handle
  on your side?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. What does broken access control look like in a web app, and how does
   an attacker find it?
2. Which policies and controls would stop each finding, and how would
   the store know they're being followed?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| The store | Reset to a clean start (range play **store-reset** *(to build)* restarts the vela-juice-shop container) |
| Practice card | The red cell has the Lab 38 practice card (instructor site): the audit scope and four starting hints, no answers |

## What you learn

- **Access control models**: discretionary, mandatory, role-based,
  attribute-based. **Least privilege**: each user gets only what the job
  needs.
- **Broken access control** is the top web app risk on the
  [OWASP Top 10](https://owasp.org/Top10/): changing a number in a link
  to see someone else's data, admin pages with no check, files served
  from the wrong folder.
- **Policies** for web apps: access reviews, secure configuration,
  data handling, encryption in transit, logging. A policy says what;
  controls make it so; monitoring proves it.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.1.A, 5.1.C, 5.2.B, 5.2.C; Security+ 2.3, 4.6.

## Part A: Audit (60 minutes)

1. **The red cell** registers a made-up customer account in the store
   from sen-RT1's browser and maps the site: every page, every link, and
   what changes in the address bar as you click.
2. **Test access control** with the four hints on the practice card. For
   each one, record:

   | Finding | Page or link | What you could see or do | Who should be allowed | Severity |
   |---|---|---|---|---|
   | | | | | |

3. **Blue watches** the audit in Vela at http://10.44.0.10:8040
   (**Event stream**, **Alert queue**, filtered to 10.44.0.70) and notes
   which findings left any trace at all.

## Part B: Turn findings into rules (50 minutes)

4. **For each finding**, the blue cell writes the rule that would stop
   it, the access control model it uses, and the role that owns it.
5. **Write the store's policies**, one page each, in plain language:
   - Access control policy (roles, least privilege, access reviews).
   - Data handling policy (what is confidential, where it may live).
   - Web application policy (secure configuration, changes, logging).

## Part C: The report (40 minutes)

6. **The audit lead** writes the report for the owner: a summary in
   three sentences, the findings table sorted by severity, the fix for
   each and the policy that covers it.
7. **Present** in five minutes. The rest of the team plays the owner and
   asks "what does this cost and what happens if we wait?"

## Evidence of learning

- The findings table.
- The three policies.
- The audit report.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** What does broken access control look like in
   a web app, and how does an attacker find it? Cite two findings.
2. **Mission question 2.** Which policies and controls would stop each
   finding, and how would the store know they're being followed? Cite
   your policies.
3. Look back: in Lab 34 you set file permissions on Linux by role. Which
   of today's findings is the same mistake in a web app?

## Reset

Run range play **store-reset** to restore the store for the next team.
Delete the made-up customer accounts you created if the reset didn't.

## Notes for parallax (draft only)

- Juice Shop challenges that fit: viewing another user's basket, the
  administration page, the exposed /ftp folder, and the confidential
  document. The practice card gives hints only; answers go on the
  instructor site.
- Range play store-reset *(to build)*: docker restart vela-juice-shop
  (Juice Shop resets its database on start).
