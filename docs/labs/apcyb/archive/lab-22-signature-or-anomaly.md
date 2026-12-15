# Lab 22: Signature or anomaly

> **Archived 2026-12-15: review material.** Now part of [Project 7: Segment and detect](../project-07-segment-and-detect.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses Vela's local rule file and a threshold panel setting *(to build)*.

There are two ways to catch an attack: **know what it looks like**
(signature) or **know what normal looks like** and flag the difference
(anomaly). The team writes one of each for the same attack, then the red
cell tries to slip past both: slower, quieter, a little different. The
team scores what each method caught, missed and falsely flagged, and
picks a method for three different organizations. Allow three class
periods (about 150 minutes).

Leans on College Board topic 3.5 (detecting network attacks: methods and
their impact).

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE on the closed lab network |
| Team | Signature writers (2), anomaly tuners (2), red cell (1 to 2), scorekeeper |
| Devices | sen-N1, vela-01, sen-RT1, ep-01, ep-10, analyst seats |

> **Authorization, isolation, consent.** The red cell scans and guesses
> only against ep-01 and ep-10 through range plays, in the lab. Rule
> changes go only in Vela's local rule file, with a copy saved first.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- How does a store's alarm know a shoplifter from a shopper?
- Is it worse to miss a real attack, or to raise ten false alarms? Does
  your answer change for a hospital?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How do signature and anomaly detection each decide that something is
   an attack, and what does each miss?
2. How do you choose a detection method for an organization, weighing
   speed, cost, false positives and false negatives?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Rule file | A copy of sen-N1's local rules saved (sudo cp /etc/vela/rules/vela-local.rules ~/vela-local.rules.bak) |
| Normal traffic | Range play **office-traffic** running on ep-01 for the whole lab, so there is a "normal" |
| Red | Range plays **scan-variants** (fast, slow and randomized-order port scans) and **guess-variants** (fast and slow SSH guessing) ready on sen-RT1 |

## What you learn

- **Detection tools**: log analysis, NIDS (detect and alert), NIPS
  (detect and block), SIEM (collect, correlate and alert analysts).
- **Signature** detection matches known patterns: precise, fast, blind
  to new or disguised attacks. **Anomaly** detection flags departures
  from normal: catches new things, raises more false alarms. **Hybrid**
  uses both.
- Choice depends on traffic **volume, consistency and sensitivity**;
  every method trades speed, cost, false positives (alert fatigue) and
  false negatives.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.5.A, 3.5.B, 3.5.C, 3.5.D, 3.5.E, skill 3.D; Network+ 3.2; Security+ 4.4.

## Part A: Write the detections (50 minutes)

1. **Signature.** Read one existing rule in the local rule file
   (VELA Port scan) and explain each part. Then write your own rule for
   the slow scan (for example, connections to more than 20 ports from one
   address within 10 minutes). Official manual:
   [Suricata rules](https://docs.suricata.io/en/latest/rules/index.html).
2. **Load it** and restart the sensor:

   ```
   sudo nano /etc/vela/rules/vela-local.rules
   sudo systemctl restart vela
   ```

3. **Anomaly.** In Vela at http://10.44.0.10:8040, watch Event rate and
   Top talkers for 10 minutes of normal traffic. Set an anomaly threshold
   in the Event rate panel's settings *(to build)*: alert when one
   address sends more than N new connections a minute. Write N and why.

## Part B: The red cell tries to slip past (50 minutes)

4. **Run each variant** one at a time while the scorekeeper fills the
   table:

   | Variant | Signature alerted? | Anomaly alerted? | Time to alert | False alarms in the same window |
   |---|---|---|---|---|
   | Fast scan | | | | |
   | Slow scan | | | | |
   | Random-order scan | | | | |
   | Fast SSH guessing | | | | |
   | Slow SSH guessing | | | | |
   | Normal traffic only (no attack) | | | | |

5. **Tune once.** Change one rule or the threshold to catch a variant you
   missed. Record what it cost in false alarms.

## Part C: Choose (50 minutes)

6. **Pick a method** (signature, anomaly or hybrid) for three made-up
   organizations, with the evidence from your table:
   - a small dentist's office with steady, low traffic and patient
     records,
   - a busy online game server with wild traffic swings,
   - a power utility's control network where any outage is dangerous.
7. **Say NIDS or NIPS** for each: would you let the tool block on its
   own? What happens when it is wrong?

## Evidence of learning

- Your signature rule and anomaly threshold, with reasons.
- The scored variant table, before and after tuning.
- The three recommendations.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How do signature and anomaly detection each
   decide that something is an attack, and what does each miss? Cite the
   variant table.
2. **Mission question 2.** How do you choose a detection method for an
   organization, weighing speed, cost, false positives and false
   negatives? Cite the evidence that proves your answer.
3. Think ahead: today the "normal" was a network. Every computer also has
   its own normal (its accounts, services and programs). What would an
   anomaly on one machine look like?

## Reset

Restore the rule file and restart the sensor, then stop the plays:

```
sudo cp ~/vela-local.rules.bak /etc/vela/rules/vela-local.rules
sudo systemctl restart vela
```

Run **office-traffic --stop** and reset the Event rate threshold.

## Notes for parallax (draft only)

- The rule file path and service name are placeholders: match them to
  the sensor's real layout (detego/sensor/rules/vela-local.rules in the
  repo).
- An anomaly threshold setting in the Event rate panel is *(to build)*.
- Follows naturally into the course's AI lab "Set the threshold".
