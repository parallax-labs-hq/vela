# Lab 17: Write the policy

> **Archived 2026-12-15: review material.** Now part of [Campaign 6: Harden the network](../project-06-harden-the-network.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.

A network is only as good as the rules its administrators follow.
Left Coast Boardshop has no written policy for its routers, switches, VPN and
Wi-Fi. The team **writes the policies**, then **audits the lab's own
gear** against them line by line, fixes every gap it finds, and proves
each fix. Allow two class periods (about 100 minutes).

Leans on College Board topic 3.2 (protecting networks: managerial
controls).

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE on the closed lab network |
| Team | Policy writers (2 to 3), auditors (2 to 3), red checker (1) |
| Devices | rsw-01, sw-01, ap-01, ops-01 (to sign in to the gear), sen-RT1, vela-01, analyst seats |

> **Authorization, isolation, consent.** Read-only audit first; changes
> only after the team agrees and saves a baseline. The red checker scans
> only rsw-01, sw-01 and ap-01 from sen-RT1. Keep the management rule
> that lets ops-01 and adm-01 in.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- What is the difference between a rule and a habit?
- Why might a router come from the factory with services switched on
  that nobody uses?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. What belongs in a network device policy, and why is each line there?
2. How do you audit real devices against a policy and prove every gap is
   closed?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../range-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Baselines | rsw-01, sw-01 and ap-01 configurations saved as **baseline-lab17** |
| Access | A made-up read-only account on each device for the auditors, and the team's admin account for fixes |

## What you learn

- **Managerial controls** for networks: router, switch, VPN and wireless
  policies.
- Typical lines: central or named admin accounts (no shared defaults),
  unneeded services disabled, management only from a management network,
  unused ports shut, port security, configuration backups, logging,
  firmware updates, strong wireless encryption.
- An **audit** compares policy to reality with evidence; every finding
  gets an owner and a fix.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.2.A, 3.1.B, 3.1.C, 2.1.F; Network+ 4.3; Security+ 4.5, 5.4.

## Part A: Write the policies (35 minutes)

1. **Write four short policies** (router, switch, wireless, VPN), five to
   eight lines each, every line testable. Example: "Only the WinBox,
   SSH and web services are enabled, and only from 10.44.0.0/24."
2. **For each line, write how you would check it** (a command, a screen,
   a scan).

## Part B: Audit (35 minutes)

3. **Read each device** with the read-only account (WinBox or WebFig →
   New Terminal), for example:

   ```
   /ip service print
   /user print
   /interface print
   /system package update print
   ```

4. **The red checker scans the gear** from sen-RT1:

   ```
   sudo nmap -sS -sV 10.44.0.1 10.44.0.2 10.44.0.3
   ```

5. **Fill the audit table:**

   | Policy line | Device | Compliant? | Evidence | Fix | Owner |
   |---|---|---|---|---|---|

## Part C: Fix and prove (30 minutes)

6. **Fix every gap** the team agrees on (for example, disable unused
   services with /ip service disable, set allowed addresses, shut unused
   ports, remove a default account). Write each command first.
7. **Prove it.** The red checker scans again; auditors re-read the
   settings.

   **You should see:** only the services your policy allows answer, and
   only from the management network.
8. **Write the exceptions**: any line you couldn't meet, why, and the risk
   you accept.

## Evidence of learning

- The four policies with their checks.
- The audit table with evidence, and the before and after scans.
- The exceptions list.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** What belongs in a network device policy, and
   why is each line there? Cite the evidence that proves your answer.
2. **Mission question 2.** How do you audit real devices against a policy
   and prove every gap is closed? Cite the evidence that proves your
   answer.
3. In Lab 13 you rated scan findings for a clinic. Which of today's
   policy lines would have prevented the worst finding there?

## Reset

Keep the improved configuration if the team agrees (save it as the new
baseline), or restore **baseline-lab17** on each device. Remove the
read-only accounts.

## Notes for parallax (draft only)

- The written policies become part of the team's documents and feed the
  Scenario 3 project and the capstone.
