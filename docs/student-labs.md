# Student labs

**Labs are for students.** Each one starts on a Vela range an
administrator has already built and checked
([Range builds](range-builds.md)), and asks students to use one tool
for one idea. Getting the range working is never a student's lab
(parallax, 2026-12-14).

> **Status: DRAFT (2026-12-14).** Lab 1 is an outline for review. The
> later labs are proposals: parallax sets the order and names.

## The progression

| Lab | Idea | Tool students use | Range it needs |
|---|---|---|---|
| **1. Hello, Vela!** *(outline)* | A SOC dashboard tells a story: alerts, severity, a timeline | The Vela dashboard, read only | Any range in TEST mode |
| 2. What one sensor sees *(proposed)* | A sensor sees only traffic that reaches its own port | Dashboard + one harmless test request from ep-01 | Reference range, LIVE |
| 3. Investigate a suspect machine *(proposed)* | Looking inside one computer: accounts, services, scheduled jobs, listening ports | "This machine" view, alert triage, the host report | Animus endpoint |
| 4. Between endpoints *(proposed)* | Mirror ports: seeing traffic that does not touch the sensor | Dashboard, event stream | Mirror port expansion |
| 5. Wireless *(proposed)* | What a wired sensor sees of Wi-Fi clients | Dashboard, network map | Wireless expansion |
| 6. Zones *(proposed)* | Traffic that crosses a zone boundary, and firewall rule mistakes | Dashboard, rule reports | Decouple and segment |

## Rules every lab follows

- **The range is already running.** The administrator provisions every
  device and runs each check script to READY before students arrive.
  The lab guide lists what must be READY in an "Administrator: before
  class" box, never as student steps.
- **One tool, one idea.** Students learn the idea with the simplest tool
  that shows it.
- **Look back, never ahead.** A lab may cite an earlier lab, never a later
  one.
- **Authorization first.** LIVE labs need the administrator sign-off and
  each student's acceptable-use agreement
  ([classroom-use.md](classroom-use.md)). TEST labs watch no network.
- **Tagged with objectives.** Every lab lists the course and
  certification objectives it meets (AP CSP, AP Networking, AP
  Cybersecurity, Network+, CCNA, Security+) in
  [labs/labs.json](labs/labs.json). The codes come from
  ui/learn/standards.js, the same list the dashboard's learning panel
  uses, so a future page of all labs can filter by them (parallax,
  2026-12-14).
- **Briefing, mission questions, debrief** (parallax, 2026-12-15). Every
  lab opens with a **Briefing** (one or two questions on what students
  already know) and **Mission questions** (the two or three things the
  team must answer by the end), and closes with a **Debrief** that
  answers the mission questions, looks back at the briefing, and may tie
  to an earlier concept or hint at one coming up (without naming a
  later lab).
- **No student data in repositories:** notes, screenshots and reports stay
  on the range (hard rule 3).

## Lab guides

- [Lab 1: Hello, Vela!](labs/lab-01-hello-vela.md) (outline)

## AP Networking campaigns

> **Status: DRAFT (2026-12-15).** Thirteen campaigns that cover the whole
> AP Networking course in order, sized to the course's 175-day pacing,
> for a team of 5 to 8 students in two crews. Each campaign covers several
> course topics in phases on one lab setup. The day budget, crews and
> range control, and the order to build the bench are on the
> [AP Networking campaigns](labs/apnet/README.md) page. The 29 single-topic
> labs the campaigns were built from are kept for review:
> [review labs (archived)](labs/apnet/archive/README.md).

| Campaign | Unit | Days | What students do | Mode |
|---|---|---|---|---|
| [Campaign 1: Team launch](labs/apnet/project-01-team-launch.md) | 1 | 2 | Form the team, write the charter and data rule, tour the bench, sign in | TEST |
| [Campaign 2: Help desk](labs/apnet/project-02-help-desk.md) | 1 · Scenario 1A | 16 | Fix slow devices and connections with and without AI, then run a help desk shift and write a tested walkthrough | LIVE |
| [Campaign 3: Lock it down](labs/apnet/project-03-lock-it-down.md) | 1 | 10 | Try the classic weak spots on the practice store, then lock down an endpoint and an access point and prove it | LIVE |
| [Campaign 4: Small office rescue](labs/apnet/project-04-small-office-rescue.md) | 2 · Scenario 2A | 21 | Restore a small office network, document it from the router tables, then recover a lab with several faults and report | LIVE |
| [Campaign 5: Office upgrade](labs/apnet/project-05-office-upgrade.md) | 2 | 13 | Measure and upgrade the Wi-Fi, plan addresses, critique an AI design and build a media server | LIVE |
| [Campaign 6: Guard the office](labs/apnet/project-06-guard-the-office.md) | 2 | 9 | Audit a home router like an attacker, then build a guest network and test each other's guard | LIVE |
| [Campaign 7: Build the makerspace](labs/apnet/project-07-build-the-makerspace.md) | 3 | 18 | Plan a makerspace network with the client, learn switching on spare gear, then cable and build a LAN | TEST |
| [Campaign 8: Segment the office](labs/apnet/project-08-segment-the-office.md) | 3 | 15 | Split the office into VLAN zones, then fix and prove the firewall rules between them | LIVE |
| **[Campaign 9: Game Day network (capstone)](labs/apnet/project-09-game-day-network.md)** | 3 · Scenario 3A | 15 | Crews break and fix the zoned network, then build and run an event network that uses every box | LIVE |
| [Campaign 10: Read the wire](labs/apnet/project-10-read-the-wire.md) | 4 | 10 | Read protocols layer by layer, choose troubleshooting approaches, and work securely at the command line | LIVE |
| [Campaign 11: Branch office](labs/apnet/project-11-branch-office.md) | 4 | 10 | Route between two sites, measure failover, add NAT, OSPF and IPv6, and rehearse recovery | LIVE |
| [Campaign 12: Store downtime SOC](labs/apnet/project-12-store-downtime-soc.md) | 4 · Scenario 4A | 16 | Classify failures, read IDS logs on a day of attacks and glitches, then investigate a live store attack, red and blue | LIVE |
| [Campaign 13: Network jobs and AI](labs/apnet/project-13-network-jobs-and-ai.md) | 4 | 2 | Research one network job and how AI is changing it | TEST |

### The AP Networking bench

Every AP Networking lab starts from the same cabling: the
[reference range](setup/reference-range.md) with
[classroom Wi-Fi](setup/classroom-wifi.md), plus sw-01 on rsw-01's spare
port so the team seat, the server and the extra endpoints have ports.
A lab says when it moves a cable for the day.

| Port | Device |
|---|---|
| rsw-01 ether2 | adm-01, range control (never part of a lab) |
| rsw-01 ether3 | sen-N1's own port |
| rsw-01 ether4 | ep-01 |
| rsw-01 ether5 | vela-01 |
| rsw-01 ether6 | ap-01 (powered); its Wi-Fi carries ep-04 on vela-lab |
| rsw-01 ether7 | sen-N1's capture port: a copy of ether6 and ether8 |
| rsw-01 ether8 | sw-01 ether1 |
| sw-01 ether2 | ops-01, the team seat |
| sw-01 ether3 | ep-02 |
| sw-01 ether4 | ep-03, or sen-RT1 when a lab uses it |
| sw-01 ether5 | ep-10 |

The school guard ([classroom Wi-Fi, step 9](setup/classroom-wifi.md#step-9-turn-on-the-school-guard))
must be **off** for this bench: ep-04 is a lab device on the lab Wi-Fi, and some labs
move another device to ether6. Turn it on again before school workstations join.

rsw-01's provisioning copies ether8 as well as ether6 to the sensor. Traffic between two devices on
sw-01 never crosses ether8, so the sensor can't see it: several labs use
that blind spot on purpose.

### What the AP Networking campaigns need that isn't built yet

Built 2026-12-15 and not yet run on gear: [Provision ops-01](setup/provision-ops-01.md),
[Provision sw-01](setup/provision-sw-01.md), [Provision rtr-02](setup/provision-rtr-02.md),
the bench mirror of ether8, iperf3 and tcpdump on every endpoint (vela-setup), and
the [range tools](range-tools.md) vela-zone, vela-fault and rsw-fault.

Built 2026-12-22 and not yet run on live gear: the [range tools](range-tools.md)
rsw-lab (the lab profiles net-2-6, net-3-5, net-4-4 and net-4-6 for campaigns 6, 8,
9 and 11), lab-read (the read-only RouterOS user), and the new rsw-fault faults
pool-shrink, rule-up, poe-cycle and ap-channel. Built and tested in the sandbox:
vela-hunt (the Campaign 10 hunt on ep-02), the vela-fault adapter-off fault, the
Game Day kit (gameday.play), the net-event and net-incident plays in the instructor
pack, and the synthetic FTP capture for Campaign 10.

| Item | Used by campaigns | What it is |
|---|---|---|
| Range pack | all | Public cards per lab: setup, faults to plant, user cards, resets (answer keys stay on the instructor site). AP Networking: [drafted 2026-12-18](labs/apnet/range-pack/README.md), not yet run on gear |
| [ClamAV and media add-ons](range-tools.md#add-ons-for-ep-02-clamav-and-file-sharing) | 3, 5 | ClamAV on ep-02; Samba (off by default) and public-domain sample media on ep-02. Built 2026-12-29, not yet run on gear |
| Practice kit | 2, 3, 6, 7, 8 | A spare home Wi-Fi router, a spare switch, cable, plugs, crimper, tester |
| ep-04 | 2 and on | A fifth Pi 4GB kit for the Wi-Fi endpoint |
| Instructor packets | all | Answer notes and reference builds, sign-in only at instructor.parallax-labs.org/apnet/labs/ |

## AP Cybersecurity campaigns

> **Status: DRAFT (2026-12-15).** Sixteen campaigns that cover the whole AP
> Cybersecurity course, in order, for a team of 5 to 8 students. With the
> course's own projects and AI labs they fill every unit's days. Each
> campaign is a set of missions on one range setup; the single-topic labs
> they came from are kept as review material in
> [archive](labs/apcyb/archive/). The device range, team roles and tools
> still to build are on the [AP Cybersecurity campaigns](labs/apcyb/README.md) page.

| Campaign | Unit | Days | What the team does | Missions (archived review labs) | Mode |
|---|---|---|---|---|---|
| [1. Open the SOC](labs/apcyb/project-01-open-the-soc.md) | 1 | 6 | Launch the team's security operations center: rules and roles, who attacks and why, and triage at machine speed with an AI helper | [1. Rules of engagement](labs/apcyb/archive/lab-01-rules-of-engagement.md), [5. Threat brief](labs/apcyb/archive/lab-05-threat-brief.md), [6. Machine speed](labs/apcyb/archive/lab-06-machine-speed.md) | TEST + LIVE |
| [2. Left Coast's bad week](labs/apcyb/project-02-left-coasts-bad-week.md) | 1 | 6 | One week of attacks on Left Coast Boardshop staff: a phishing lure, password guessing and an evil-twin Wi-Fi network, each found in Vela and stopped | [2. Phish in the queue](labs/apcyb/archive/lab-02-phish-in-the-queue.md), [3. Who's guessing?](labs/apcyb/archive/lab-03-whos-guessing.md), [4. Twin networks](labs/apcyb/archive/lab-04-twin-networks.md) | LIVE |
| [3. Kill chain and risk](labs/apcyb/project-03-kill-chain-and-risk.md) | 2 | 7 | Replay a full attack step by step, then turn what it reached into a risk register with layered controls | [7. Anatomy of an attack](labs/apcyb/archive/lab-07-anatomy-of-an-attack.md), [8. Risk register](labs/apcyb/archive/lab-08-risk-register.md) | TEST + LIVE |
| [4. Secure the building](labs/apcyb/project-04-secure-the-building.md) | 2 | 11 | Test the lab room's physical security with a consented drill and a planted drop box, build detective controls, then investigate a week of badge logs | [9. Tailgate drill](labs/apcyb/archive/lab-09-tailgate-drill.md), [10. The drop box](labs/apcyb/archive/lab-10-the-drop-box.md), [11. Guard the room](labs/apcyb/archive/lab-11-guard-the-room.md), [12. Badge trail](labs/apcyb/archive/lab-12-badge-trail.md) | TEST + LIVE |
| [5. Attacks on the wire](labs/apcyb/project-05-attacks-on-the-wire.md) | 3 | 9 | Scan the network, poison its address tables, answer with a rogue DHCP and DNS server and flood a switch, catching and stopping each one | [13. Scan before they do](labs/apcyb/archive/lab-13-scan-before-they-do.md), [14. On the path](labs/apcyb/archive/lab-14-on-the-path.md), [15. Wrong answers](labs/apcyb/archive/lab-15-wrong-answers.md), [16. Flood tank](labs/apcyb/archive/lab-16-flood-tank.md) | LIVE |
| [6. Harden the network](labs/apcyb/project-06-harden-the-network.md) | 3 | 7 | Write the network policies, then secure the Wi-Fi and build a VPN for remote work, auditing every device against the policy | [17. Write the policy](labs/apcyb/archive/lab-17-write-the-policy.md), [18. Shelter Wi-Fi](labs/apcyb/archive/lab-18-shelter-wifi.md), [19. Remote door](labs/apcyb/archive/lab-19-remote-door.md) | LIVE |
| [7. Segment and detect](labs/apcyb/project-07-segment-and-detect.md) | 3 | 9 | Split the network into VLANs, write ordered firewall rules for a clinic, then write signature and anomaly detections for what gets through | [20. Three LANs, one hull](labs/apcyb/archive/lab-20-three-lans-one-hull.md), [21. Two firewalls for the clinic](labs/apcyb/archive/lab-21-two-firewalls.md), [22. Signature or anomaly](labs/apcyb/archive/lab-22-signature-or-anomaly.md) | LIVE |
| [8. Know your devices](labs/apcyb/project-08-know-your-devices.md) | 4 | 8 | Inventory every device and rate its risk, classify malware by behavior with harmless stand-ins, then assess and harden an IoT controller | [23. Device inventory](labs/apcyb/archive/lab-23-device-inventory.md), [24. Malware zoo](labs/apcyb/archive/lab-24-malware-zoo.md), [25. The connected tractor](labs/apcyb/archive/lab-25-connected-tractor.md) | LIVE |
| [9. Patch and harden](labs/apcyb/project-09-patch-and-harden.md) | 4 | 6 | Find and patch outdated software through the lab's own package shelf, then audit and harden a Linux host, proving each step with the red cell's scans | [26. Patch day](labs/apcyb/archive/lab-26-patch-day.md), [27. Harden the host](labs/apcyb/archive/lab-27-harden-the-host.md) | LIVE |
| [10. Prove who you are](labs/apcyb/project-10-prove-who-you-are.md) | 4 | 6 | Set password and lockout policy from a written policy, let the red cell crack and guess, then add a second factor and watch a stolen password fail | [28. Lock the door](labs/apcyb/archive/lab-28-lock-the-door.md), [29. Second factor](labs/apcyb/archive/lab-29-second-factor.md) | LIVE |
| [11. Watch the endpoints](labs/apcyb/project-11-watch-the-endpoints.md) | 4 | 5 | Choose and measure detection for three different devices, then investigate a compromised machine from the inside | [30. Endpoint watch](labs/apcyb/archive/lab-30-endpoint-watch.md), [31. Read the logs](labs/apcyb/archive/lab-31-read-the-logs.md) | LIVE + ANIMUS |
| [12. Data at rest](labs/apcyb/project-12-data-at-rest.md) | 5 | 8 | Read a lost drive, encrypt files and a whole drive, race tiny keys to see why real keys are long, then set least-privilege file permissions with a honeypot file | [32. Lost laptop](labs/apcyb/archive/lab-32-lost-laptop.md), [33. Key length race](labs/apcyb/archive/lab-33-key-length-race.md), [34. Need to know](labs/apcyb/archive/lab-34-need-to-know.md) | TEST + LIVE |
| [13. Trust on the wire](labs/apcyb/project-13-trust-on-the-wire.md) | 5 | 6 | Exchange keys and encrypted files and catch a tampered file by its hash, then run a lab certificate authority and spot an on-path attacker's fake certificate | [36. Sealed messages](labs/apcyb/archive/lab-36-sealed-messages.md), [37. Certificates](labs/apcyb/archive/lab-37-certificates.md) | LIVE |
| [14. Secure the store](labs/apcyb/project-14-secure-the-store.md) | 5 | 9 | Audit WorstBuy's web store for broken access control, attack and fix injection flaws, then fix a small app the right way and hand it to the red cell | [38. Store audit](labs/apcyb/archive/lab-38-store-audit.md), [39. Clean the inputs](labs/apcyb/archive/lab-39-clean-the-inputs.md), [40. Secure by design sprint](labs/apcyb/archive/lab-40-secure-by-design-sprint.md) | LIVE |
| [15. Catch and respond](labs/apcyb/project-15-catch-and-respond.md) | 5 | 9 | Set honeypots and hash checks and time them against the red cell, hunt a week of web logs, then run the response to a store breach end to end | [41. Tripwires](labs/apcyb/archive/lab-41-tripwires.md), [42. Log hunt](labs/apcyb/archive/lab-42-log-hunt.md), [35. Breach response](labs/apcyb/archive/lab-35-breach-response.md) | LIVE + TEST |
| [16. Red vs Blue: Defend Left Coast Boardshop](labs/apcyb/project-16-red-vs-blue.md) | 6 | 4 | Capstone: harden and defend a whole range against a time-boxed red team and score detection coverage | [43. Red vs Blue: Defend Left Coast Boardshop](labs/apcyb/archive/lab-43-red-vs-blue.md) | LIVE |
