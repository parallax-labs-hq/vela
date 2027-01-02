# Project 7: Segment and detect

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Two made-up clients in [Kestrel Bay](../kestrel-bay.md) bring Seawall Security, the firm you work for, the same problem: **Harbor Point Clinic** and the submarine ***Deep Lantern***, based at the Kestrel Bay Naval Yard. A flat network lets one infected laptop reach everything. Your team splits the network into zones that can't see each other, puts firewalls between them from Harbor Point Clinic's written requirements, and then accepts that some attacks will still get through: so you write detections for them, one by signature and one by anomaly, and let the red cell try to slip past both.

| | |
|---|---|
| Unit | 3 |
| Days | 9 (about 450 minutes) |
| Mode | LIVE |
| Team | Network engineers (2 to 3), firewall crew (2), detection writers (2), red cell (1 to 2) |
| Devices | rsw-01, sw-01, vela-01, sen-N1, sen-RT1, ep-01, ep-02, ep-03, ops-01, fw-01, ep-10, analyst seats |
| Missions | A. Three LANs, one hull (3 days); B. Two firewalls for the clinic (3 days); C. Signature or anomaly (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p07), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Why does a hospital keep visitors out of the pharmacy even though they're already inside the building?
- Is it worse to miss a real attack or to raise ten false alarms?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. How do segmentation and firewall rules limit what an attacker can reach, and how do you prove it?
2. Why does rule order matter, and how do you turn written requirements into rules?
3. When prevention fails, how do signature and anomaly detection each catch what got through?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Three LANs, one hull

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Baseline | sw-01 and rsw-01 each have a saved configuration named **baseline-lab20** (System → Backup) |
| Zone addresses | On each endpoint, ops-01 and sen-RT1, **sudo vela-zone Z** (Z = its zone's VLAN number in the table below) moves it into its zone address, keeping its last number, with 10.44.Z.1 as the gateway. **sudo vela-zone 0** puts it back |
| Switch access | Each group signs in to sw-01's web page (WebFig) from ops-01 with the made-up group account; the management port stays on VLAN 1 |
| Paperwork | LIVE sign-off and lab agreements on file |

### The zones

| Zone | VLAN | Network | Devices (address) |
|---|---|---|---|
| Management | 1 (untagged) | 10.44.0.0/24 | rsw-01 (.1), sw-01 (.2), vela-01 (.10), sen-N1 (.21), adm-01 (.51) |
| Weapons | 11 | 10.44.11.0/24 | ep-01 (10.44.11.61) |
| Operations | 12 | 10.44.12.0/24 | ep-02 (10.44.12.62), ops-01 (10.44.12.91) |
| Crew recreation | 13 | 10.44.13.0/24 | ep-03 (10.44.13.63), sen-RT1 (10.44.13.48) |

### For Mission B: Two firewalls for the clinic

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| fw-01 | A MikroTik hEX S (any RouterOS router with three or more ports works) between the outside zone and the DMZ, with the lab's management rule first and **no other filter rules**; baseline saved as **baseline-lab21** |
| rsw-01 | Routes between the DMZ and the internal zone with **no filter rules** except the management rule; baseline saved as **baseline-lab21** |
| Zones | **sudo vela-zone Z** on each device in the zones table below (Z = the third number of its address). In the outside zone add **--gateway 10.44.30.5** (fw-01) |
| Clinic services | Range play **clinic-server** on ep-02 (records listing on port 8000, SSH on 22); ep-10's portal on port 3000 |
| Paperwork | LIVE sign-off and lab agreements on file |

### The zones

| Zone | Network | Devices (address) |
|---|---|---|
| Outside (the internet) | 10.44.30.0/24 | sen-RT1 (10.44.30.48), ep-03 (10.44.30.63), fw-01 (10.44.30.5) |
| DMZ (screened subnet) | 10.44.20.0/24 | fw-01 (10.44.20.5), ep-10 portal (10.44.20.70), rsw-01 (10.44.20.1) |
| Internal | 10.44.21.0/24 | rsw-01 (10.44.21.1), ep-02 records (10.44.21.62), ep-01 staff (10.44.21.61) |
| Management | 10.44.0.0/24 | vela-01, sen-N1, adm-01 (unchanged) |

### The clinic's requirements

| # | Requirement |
|---|---|
| R1 | Anyone outside may open the portal's web page (TCP 3000). Nothing else outside may reach the DMZ or the internal zone |
| R2 | The portal may reach the records server only on TCP 8000 (it fetches bills) |
| R3 | Staff computers may reach the portal (TCP 3000) and the records server (TCP 8000 and SSH 22) |
| R4 | The records server starts no connection to any other zone |
| R5 | Replies to allowed connections are always allowed |
| R6 | Everything else is dropped and counted |

### For Mission C: Signature or anomaly

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Rule file | A copy of sen-N1's local rules saved (sudo cp /opt/vela/detego/sensor/rules/vela-local.rules ~/vela-local.rules.bak) |
| Normal traffic | Range play **office-traffic** running on ep-01 for the whole lab, so there is a "normal" |
| Red | Range plays **scan-variants** (fast, slow and randomized-order port scans) and **guess-variants** (fast and slow SSH guessing) ready on sen-RT1 |

## What you learn

### Mission A: Three LANs, one hull

- **Segmentation** contains an attack: a device can only attack what it
  can reach.
- A **VLAN** splits one switch into separate networks; each port belongs
  to one (access port) or carries several, labeled (tagged trunk).
- Segments get **different policies**: the weapons LAN talks to nothing,
  operations reaches only what it needs, crew gets the least trust.

### Mission B: Two firewalls for the clinic

- Firewall types: **stateless** (looks at each packet's header),
  **stateful** (tracks connections, so replies are allowed),
  **next-generation** (adds inspection and application rules).
- An **ACL** is an ordered list: **first match wins**, each rule has a
  direction, a criterion and an action, and the last rule drops
  everything left.
- **Placement**: a firewall at the edge and one in front of each zone
  with its own security level, a screened subnet (DMZ) for anything the
  public touches.

### Mission C: Signature or anomaly

- **Detection tools**: log analysis, NIDS (detect and alert), NIPS
  (detect and block), SIEM (collect, correlate and alert analysts).
- **Signature** detection matches known patterns: precise, fast, blind
  to new or disguised attacks. **Anomaly** detection flags departures
  from normal: catches new things, raises more false alarms. **Hybrid**
  uses both.
- Choice depends on traffic **volume, consistency and sensitivity**;
  every method trades speed, cost, false positives (alert fatigue) and
  false negatives.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 3.1.B, 3.2.A, 3.3, 3.3.A, 3.3.B, 3.4.A, 3.4.B, 3.4.C, 3.4.D, 3.5.A, 3.5.B, 3.5.C, 3.5.D, 3.5.E, skill 3.D; Security+ 3.2, 4.4, 4.5; Network+ 3.2, 4.3; CCNA 5.1, 5.6.

## Mission A: Three LANs, one hull (3 days)

The submarine ***Deep Lantern*** (made up) carries three networks in one
hull: **weapons systems**, **secure operations** and **crew recreation**.
A crew member's infected laptop must never reach the other two. Students
turn the lab's one flat network into **three VLANs** on the lab switch,
then put the red team on the crew network and prove what it can and
cannot reach. Allow three class periods (about 150 minutes).

Leans on College Board Scenario 3C, Protecting a Network on a Naval
Submarine.

**Roles for this mission:** Groups of three or four; one group at a time configures the switch while the others design and review.

> **Authorization, isolation, consent.** Changes go only on sw-01 and
> rsw-01, and only after the range lead saves a baseline you can
> restore. sen-RT1 scans only the lab addresses this mission lists. Keep the
> management rule first: never lock adm-01 out of the switch.

### Part A: Design on paper (35 minutes)

1. **Draw the hull's network**: three zones plus management, every device
   with its address, and every switch port with its VLAN. Use the zones
   table.
2. **Write the policy for each zone**: what it may reach, what may reach
   it, and why. Weapons: nothing in or out except the sensor seeing it.
   Operations: may reach Vela for alerts. Crew: nothing but itself.
3. **Predict.** From sen-RT1 on the crew LAN, list which addresses a scan
   should find once your design is in place.

### Part B: Build the VLANs (55 minutes)

Official manual: [MikroTik Bridge VLAN Table](https://help.mikrotik.com/docs/spaces/ROS/pages/28606465/Bridge+VLAN+Table) and [Bridging and Switching](https://help.mikrotik.com/docs/spaces/ROS/pages/328068/Bridging+and+Switching).

4. **Before any change:** the range lead confirms the baseline is
   saved. Write the restore steps on your sheet.
5. **Assign access ports.** In WebFig, Bridge → Ports, set each
   endpoint's port **PVID** to its zone's VLAN, and **Frame Types** to
   **admit only untagged and priority tagged**. Example for ep-01's
   port: PVID **11**.
6. **Add the VLAN table.** In Bridge → VLANs, add one entry per zone
   (VLAN IDs 11, 12, 13) with its access ports as **Untagged** and the
   uplink to rsw-01 as **Tagged**.
7. **Turn on filtering last.** Bridge → Bridge → bridge1 → VLAN
   Filtering **on**. If you lose the page, stop and call the
   range lead.
8. **The range lead runs zones lab20**, which moves every endpoint to
   its zone address.

   **You should see:** each endpoint answering only on its zone address.

### Part C: Prove it (40 minutes)

9. **The infected crew laptop scans.** The red operator on sen-RT1:

   ```
   sudo nmap -sn 10.44.11.0/24 10.44.12.0/24 10.44.13.0/24 10.44.0.0/24
   ```

10. **Compare with your prediction.** Fill the reachability table:

    | From sen-RT1 (crew) to | Predicted | Result | Evidence |
    |---|---|---|---|
    | ep-03 (crew) | | | |
    | ep-02 (operations) | | | |
    | ep-01 (weapons) | | | |
    | vela-01 (management) | | | |

11. **Watch it in Vela.** Open the Alert queue and Discovered hosts at
    http://10.44.0.10:8040.

    **You should see:** a ping sweep alert from 10.44.13.48 and only the
    crew zone's hosts answering it.
12. **Find the leak, if there is one.** If any other zone answered, find
    the port or VLAN entry that let it through, fix it, and scan again.

### Part D: Recommend (20 minutes)

13. For each zone, list the security features you would add beyond
    VLANs (for example: firewall rules between zones, port security,
    disabling unused ports, no wireless on the weapons LAN, monitoring
    on the operations uplink), and redraw the diagram with them.

### Evidence from Mission A

- The design diagram and the zone policies.
- The exact settings you changed (port, PVID, VLAN table rows).
- The reachability table with scan output and Vela evidence.
- The recommended features and final diagram.

Review material: the archived lab [Three LANs, one hull](archive/lab-20-three-lans-one-hull.md) has its own briefing and debrief questions for practice.

## Mission B: Two firewalls for the clinic (3 days)

**Harbor Point Clinic** (made up) has a public portal for appointments
and bills and an internal file server for patient records. Its network
already routes, but nothing filters. The clinic bought **two
firewalls**: one at the edge, one in front of the records. Students turn
the clinic's written requirements into **ordered firewall rules** on both,
then hand the network to the red team and prove every rule with
evidence. Allow three class periods (about 150 minutes).

Leans on College Board Scenario 3A, Protecting Patient Medical Data.

**Roles for this mission:** Groups of three or four: rule writers, testers (sen-RT1), and evidence (Vela).

> **Authorization, isolation, consent.** The clinic is made up and so
> are its records. Rules go only on fw-01 and rsw-01, after the
> range lead saves a baseline. Testing runs from sen-RT1 and ep-03
> only, to the addresses in the zones table. Keep the management rule
> first on both firewalls.

### Part A: Write the rules on paper (40 minutes)

Official manuals: [RouterOS firewall filter](https://help.mikrotik.com/docs/display/ROS/Filter)
and [Building your first firewall](https://help.mikrotik.com/docs/spaces/ROS/pages/250708066/Building+Your+First+Firewall).

1. **Place the requirements.** For each of R1 to R6, write which
   firewall enforces it (fw-01, rsw-01 or both) and why.
2. **Write each firewall's forward chain** as an ordered table:

   | Order | Chain | Source | Destination | Protocol and port | Connection state | Action | Requirement |
   |---|---|---|---|---|---|---|---|

   The first row on both is "established, related: accept" (R5). The
   last row is "drop, log" (R6).
3. **Check the order.** Swap two rows on purpose and predict what breaks.
   Then put them back. The range lead signs off the tables before
   anything is typed.

### Part B: Apply (40 minutes)

4. **Type each row in order** in the router's terminal (WinBox or
   WebFig → New Terminal). One example row, for R1 on fw-01:

   ```
   /ip firewall filter add chain=forward action=accept protocol=tcp dst-address=10.44.20.70 dst-port=3000 in-interface=OUTSIDE-PORT comment="R1 portal web"
   ```

   Replace OUTSIDE-PORT with fw-01's outside port name. Every rule gets a
   comment that names its requirement.
5. **List the result** and compare with your paper table:

   ```
   /ip firewall filter print
   ```

### Part C: Test like an attacker (40 minutes)

6. **From the internet.** At sen-RT1:

   ```
   sudo nmap -sS -p 1-10000 10.44.20.70 10.44.21.62 10.44.21.61
   ```

   **You should see:** only 10.44.20.70 port 3000 open; everything else
   filtered.
7. **As a patient.** At ep-03, open http://10.44.20.70:3000. It should
   load. Then try http://10.44.21.62:8000. It should not.
8. **As staff.** At ep-01, open both pages and ssh to 10.44.21.62. All
   three should work.
9. **Read the counters.** On each firewall:

   ```
   /ip firewall filter print stats
   ```

   Write which rule counted each test.
10. **Watch it in Vela** at http://10.44.0.10:8040.

    **You should see:** the port scan alert from 10.44.30.48, and no
    traffic from the outside zone reaching the internal zone.
11. **Fill the proof table:** each requirement, the test, the expected
    result, the actual result and the evidence (scan line, counter,
    alert).

### Part D: The red team's turn (30 minutes)

12. **One group's tester attacks another group's design** (after the
    range lead restores that group's rules), using only the scans and
    page requests above. Report any path that breaks a requirement.
13. **Fix and retest** anything the red team found.

### Evidence from Mission B

- Both rule tables, signed off, and the printed rules.
- The proof table with evidence for R1 to R6.
- The red team's report and your fixes.

Review material: the archived lab [Two firewalls for the clinic](archive/lab-21-two-firewalls.md) has its own briefing and debrief questions for practice.

## Mission C: Signature or anomaly (3 days)

There are two ways to catch an attack: **know what it looks like**
(signature) or **know what normal looks like** and flag the difference
(anomaly). The team writes one of each for the same attack, then the red
cell tries to slip past both: slower, quieter, a little different. The
team scores what each method caught, missed and falsely flagged, and
picks a method for three different organizations. Allow three class
periods (about 150 minutes).

Leans on College Board topic 3.5 (detecting network attacks: methods and
their impact).

**Roles for this mission:** Signature writers (2), anomaly tuners (2), red cell (1 to 2), scorekeeper.

> **Authorization, isolation, consent.** The red cell scans and guesses
> only against ep-01 and ep-10 through range plays, in the lab. Rule
> changes go only in Vela's local rule file, with a copy saved first.

### Part A: Write the detections (50 minutes)

1. **Signature.** Read one existing rule in the local rule file
   (VELA Port scan) and explain each part. Then write your own rule for
   the slow scan (for example, connections to more than 20 ports from one
   address within 10 minutes). Official manual:
   [Suricata rules](https://docs.suricata.io/en/latest/rules/index.html).
2. **Load it** and restart the sensor:

   ```
   sudo nano /opt/vela/detego/sensor/rules/vela-local.rules
   sudo systemctl restart vela
   ```

3. **Anomaly.** In Vela at http://10.44.0.10:8040, watch Event rate and
   Top talkers for 10 minutes of normal traffic. Set an anomaly threshold
   under the **Event rate** chart (**Anomaly threshold**, then **Turn on**): alert
   when one address opens more than N connections in a minute. Write N and why.
   The alert can come about a minute late, because the sensor reports a
   connection when it ends.

### Part B: The red cell tries to slip past (50 minutes)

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

### Part C: Choose (50 minutes)

6. **Pick a method** (signature, anomaly or hybrid) for three made-up
   organizations, with the evidence from your table:
   - a small dentist's office with steady, low traffic and patient
     records,
   - a busy online game server with wild traffic swings,
   - a power utility's control network where any outage is dangerous.
7. **Say NIDS or NIPS** for each: would you let the tool block on its
   own? What happens when it is wrong?

### Evidence from Mission C

- Your signature rule and anomaly threshold, with reasons.
- The scored variant table, before and after tuning.
- The three recommendations.

Review material: the archived lab [Signature or anomaly](archive/lab-22-signature-or-anomaly.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The segmented design (zones, VLANs, rule set) with red-cell test results, and the detection scorecard comparing signature and anomaly.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** How do segmentation and firewall rules limit what an attacker can reach, and how do you prove it? Cite the evidence that proves your answer.
2. **Mission question 2.** Why does rule order matter, and how do you turn written requirements into rules? Cite the evidence that proves your answer.
3. **Mission question 3.** When prevention fails, how do signature and anomaly detection each catch what got through? Cite the evidence that proves your answer.
4. Think ahead: the network is now zoned and watched. But every zone still holds computers and devices. What could an attacker do on one machine that the network would never see?

## Reset

### After Mission A

Run **sudo vela-zone 0** on every device you moved, then restore
**baseline-lab20** on sw-01 and rsw-01. Every endpoint returns to its 10.44.0.x address.

### After Mission B

Restore **baseline-lab21** on fw-01 and rsw-01, then run range plays
**clinic-server --stop**, then **sudo vela-zone 0** on every device you moved.

### After Mission C

Restore the rule file and restart the sensor, then stop the plays:

```
sudo cp ~/vela-local.rules.bak /opt/vela/detego/sensor/rules/vela-local.rules
sudo systemctl restart vela
```

Run **office-traffic --stop** and turn the anomaly threshold off (**Event rate**).

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 20, 21, 22 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Without sw-01, the same lab runs on rsw-01's bridge (it supports VLAN
  filtering); fewer ports means ep-03 and sen-RT1 share the crew zone
  through the access point or a small switch.
- Zones: **sudo vela-zone Z** already does this (changes each endpoint's lab
  address to 10.44.Z.N; **vela-zone 0** puts it back), so no separate play is
  needed (decided 2026-12-29, easy to change). A vela-setup --zone Z option
  could fold it into build-once later if wanted.
- One switch shared by a class means groups take turns; RouterOS Cloud
  Hosted Router VMs are the fallback for parallel work.

### From Mission B

- New role name **fw-01** (a dedicated firewall, address 10.44.0.5 in
  the flat network, the "spare network gear" range). Logged in
  names-to-confirm.md for your veto. A hEX S you already own fits.
- Without fw-01, rsw-01 can play both firewalls with two rule groups,
  but the placement lesson is weaker.
- The internal zone's ep-01 and ep-02 need sw-01 or spare rsw-01 ports.

### From Mission C

- Rule file path and service checked 2026-12-20: sen-N1 runs Vela from
  /opt/vela, the sensor container mounts detego/sensor/rules, and
  sudo systemctl restart vela reloads the rules. vela-setup --update
  replaces /opt/vela, so the backup/restore steps matter.
- Anomaly threshold in the Event rate panel: **built 2026-12-29 (draft)**. It
  counts per address and per clock minute, and works for students with an
  analyst sign-in.
- Range plays **scan-variants** and **guess-variants** are **built**
  (2026-12-29, draft): timed variants (fast, slow and randomized-order) of the
  built **port-scan** and **guess-ssh** plays, so the detection scorecard in
  Part B can compare speeds. scan-variants has `--fast`, `--slow`, `--random`;
  guess-variants has `--fast`, `--slow`. The single-speed port-scan and
  guess-ssh plays stay for the first contact; these cover the slow and random variants the
  scorecard measures.
- Follows naturally into the course's AI lab "Set the threshold".
