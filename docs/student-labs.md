# Student labs

**Labs are for students.** Each one starts on a Vela station an
administrator has already built and checked
([Station builds](station-builds.md)), and asks students to use one tool
for one idea. Getting the station working is never a student's lab
(parallax, 2026-12-14).

> **Status: DRAFT (2026-12-14).** Lab 1 is an outline for review. The
> later labs are proposals: parallax sets the order and names.

## The progression

| Lab | Idea | Tool students use | Station it needs |
|---|---|---|---|
| **1. Hello, Vela!** *(outline)* | A SOC dashboard tells a story: alerts, severity, a timeline | The Vela dashboard, read only | Any station in TEST mode |
| 2. What one sensor sees *(proposed)* | A sensor sees only traffic that reaches its own port | Dashboard + one harmless test request from ep-01 | Reference station, LIVE |
| 3. Investigate a suspect machine *(proposed)* | Looking inside one computer: accounts, services, scheduled jobs, listening ports | "This machine" view, alert triage, the host report | Animus endpoint |
| 4. Between endpoints *(proposed)* | Mirror ports: seeing traffic that does not touch the sensor | Dashboard, event stream | Mirror port expansion |
| 5. Wireless *(proposed)* | What a wired sensor sees of Wi-Fi clients | Dashboard, network map | Wireless expansion |
| 6. Zones *(proposed)* | Traffic that crosses a zone boundary, and firewall rule mistakes | Dashboard, rule reports | Decouple and segment |

## Rules every lab follows

- **The station is already running.** The administrator provisions every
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
  on the station (hard rule 3).

## Lab guides

- [Lab 1: Hello, Vela!](labs/lab-01-hello-vela.md) (outline)

## AP Networking projects

> **Status: DRAFT (2026-12-15).** Thirteen projects that cover the whole
> AP Networking course in order, sized to the course's 175-day pacing,
> for a team of 5 to 8 students in two crews. Each project covers several
> course topics in phases on one lab setup. The day budget, crews and
> range control, and the order to build the bench are on the
> [AP Networking projects](labs/apnet/README.md) page. The 29 single-topic
> labs the projects were built from are kept for review:
> [review labs (archived)](labs/apnet/archive/README.md).

| Project | Unit | Days | What students do | Mode |
|---|---|---|---|---|
| [Project 1: Team launch](labs/apnet/project-01-team-launch.md) | 1 | 2 | Form the team, write the charter and data rule, tour the bench, sign in | TEST |
| [Project 2: Help desk](labs/apnet/project-02-help-desk.md) | 1 · Scenario 1A | 16 | Fix slow devices and connections with and without AI, then run a help desk shift and write a tested walkthrough | LIVE |
| [Project 3: Lock it down](labs/apnet/project-03-lock-it-down.md) | 1 | 10 | Try the classic weak spots on the practice store, then lock down an endpoint and an access point and prove it | LIVE |
| [Project 4: Small office rescue](labs/apnet/project-04-small-office-rescue.md) | 2 · Scenario 2A | 21 | Restore a small office network, document it from the router tables, then recover a lab with several faults and report | LIVE |
| [Project 5: Office upgrade](labs/apnet/project-05-office-upgrade.md) | 2 | 13 | Measure and upgrade the Wi-Fi, plan addresses, critique an AI design and build a media server | LIVE |
| [Project 6: Guard the office](labs/apnet/project-06-guard-the-office.md) | 2 | 9 | Audit a home router like an attacker, then build a guest network and test each other's guard | LIVE |
| [Project 7: Build the makerspace](labs/apnet/project-07-build-the-makerspace.md) | 3 | 18 | Plan a makerspace network with the client, learn switching on spare gear, then cable and build a LAN | TEST |
| [Project 8: Segment the office](labs/apnet/project-08-segment-the-office.md) | 3 | 15 | Split the office into VLAN zones, then fix and prove the firewall rules between them | LIVE |
| **[Project 9: Game Day network (capstone)](labs/apnet/project-09-game-day-network.md)** | 3 · Scenario 3A | 15 | Crews break and fix the zoned network, then build and run an event network that uses every box | LIVE |
| [Project 10: Read the wire](labs/apnet/project-10-read-the-wire.md) | 4 | 10 | Read protocols layer by layer, choose troubleshooting approaches, and work securely at the command line | LIVE |
| [Project 11: Branch office](labs/apnet/project-11-branch-office.md) | 4 | 10 | Route between two sites, measure failover, add NAT, OSPF and IPv6, and rehearse recovery | LIVE |
| [Project 12: Store downtime SOC](labs/apnet/project-12-store-downtime-soc.md) | 4 · Scenario 4A | 16 | Classify failures, read IDS logs on a day of attacks and glitches, then investigate a live store attack, red and blue | LIVE |
| [Project 13: Network jobs and AI](labs/apnet/project-13-network-jobs-and-ai.md) | 4 | 2 | Research one network job and how AI is changing it | TEST |

### The AP Networking bench

Every AP Networking lab starts from the same cabling: the
[reference station](setup/reference-station.md) with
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

rsw-01's provisioning copies ether8 as well as ether6 to the sensor. Traffic between two devices on
sw-01 never crosses ether8, so the sensor can't see it: several labs use
that blind spot on purpose.

### What the AP Networking projects need that isn't built yet

Built 2026-12-15 and not yet run on gear: [Provision ops-01](setup/provision-ops-01.md),
[Provision sw-01](setup/provision-sw-01.md), [Provision rtr-02](setup/provision-rtr-02.md),
the bench mirror of ether8, iperf3 and tcpdump on every endpoint (vela-setup), and
the [range tools](range-tools.md) vela-zone, vela-fault and rsw-fault.

| Item | Used by projects | What it is |
|---|---|---|
| Range pack | all | Public cards per lab: setup, faults to plant, user cards, resets (answer keys stay on the instructor site) |
| rsw-lab profiles | 6, 8, 9, 11 | One RouterOS profile per lab on top of provisioning, with a reset |
| More faults | 4, 9 | rsw-fault: shrunken pool, rule moved up, PoE cycling, ap-01 channel; vela-fault: wrong gateway, adapter off |
| lab-read user | 4, 5, 7, 12 | A read-only RouterOS user on rsw-01, sw-01 and ap-01 |
| ClamAV and media add-ons | 3, 5 | ClamAV on ep-02; Samba (off by default) and public-domain sample media on ep-02 |
| Hunt script, synthetic FTP capture | 10 | Builds the command line hunt on ep-02; a made-up FTP session to read in Wireshark |
| Event script | 12 | Timed attacks from sen-RT1 and harmless glitches on endpoints |
| Game Day kit | 9 | Match server, scoreboard and stream ingest on ep-10; player, stream and crowd clients |
| Incident script | 12 | The store incident, run from sen-RT1 on a timeline |
| Practice kit | 2, 3, 6, 7, 8 | A spare home Wi-Fi router, a spare switch, cable, plugs, crimper, tester |
| ep-04 | 2 and on | A fifth Pi 4GB kit for the Wi-Fi endpoint |
| Instructor packets | all | Answer notes and reference builds, sign-in only at instructor.parallax-labs.org/apnet/labs/ |

## AP Cybersecurity labs

> **Status: DRAFT (2026-12-15).** Forty-three hands-on labs that cover the
> whole AP Cybersecurity course as projects, in order, for a team of 5 to 8
> students. With the course's own projects and AI labs they fill every
> unit's days. The device range, team roles and tools still to build are
> on the [AP Cybersecurity labs](labs/apcyb/README.md) page.

| Lab | Unit | Days | What students do | Mode |
|---|---|---|---|---|
| [1. Rules of engagement](labs/apcyb/lab-01-rules-of-engagement.md) | 1 | 2 | Course launch as a project: form the team, assign roles, learn the law and ethics of security work, sign the lab agreement and tour a running station | TEST |
| [2. Phish in the queue](labs/apcyb/lab-02-phish-in-the-queue.md) | 1 | 2 | Triage reported messages, then find in Vela which endpoint followed the lure | LIVE |
| [3. Who's guessing?](labs/apcyb/lab-03-whos-guessing.md) | 1 | 2 | Watch a password-guessing attack, read the login evidence, then beat it with passphrases | LIVE |
| [4. Twin networks](labs/apcyb/lab-04-twin-networks.md) | 1 | 2 | Spot an evil twin in a Wi-Fi survey and see what an eavesdropper reads with and without encryption | LIVE |
| [5. Threat brief](labs/apcyb/lab-05-threat-brief.md) | 1 | 2 | Profile the adversaries behind three made-up campaigns by skill and motive, from evidence | TEST |
| [6. Machine speed](labs/apcyb/lab-06-machine-speed.md) | 1 | 2 | Triage an automated attack by hand, then with an AI triage helper, verifying every call | LIVE |
| [7. Anatomy of an attack](labs/apcyb/lab-07-anatomy-of-an-attack.md) | 2 | 3 | Replay a full attack in Vela and map every step to the phases of a cyberattack and the tactics behind it | TEST |
| [8. Risk register](labs/apcyb/lab-08-risk-register.md) | 2 | 4 | Inventory the station's assets, rate risks, choose strategies and layer controls in defense in depth | LIVE |
| [9. Tailgate drill](labs/apcyb/lab-09-tailgate-drill.md) | 2 | 3 | Run a consented physical-security drill in the lab room and score which controls caught each attempt | TEST |
| [10. The drop box](labs/apcyb/lab-10-the-drop-box.md) | 2 | 2 | Walk the lab space for physical weaknesses, then catch a rogue device someone plugged in | LIVE |
| [11. Guard the room](labs/apcyb/lab-11-guard-the-room.md) | 2 | 3 | Build and place detective controls for the lab room and train your peers to spot physical attacks | LIVE |
| [12. Badge trail](labs/apcyb/lab-12-badge-trail.md) | 2 | 3 | Investigate a week of made-up badge, door and camera logs to find tailgating, a cloned card and an after-hours visit | TEST |
| [13. Scan before they do](labs/apcyb/lab-13-scan-before-they-do.md) | 3 | 2 | Run an authorized vulnerability scan, rate each finding and watch the scan from the defender's side | LIVE |
| [14. On the path](labs/apcyb/lab-14-on-the-path.md) | 3 | 2 | Catch ARP poisoning in the address tables and the capture, then lock it down | LIVE |
| [15. Wrong answers](labs/apcyb/lab-15-wrong-answers.md) | 3 | 2 | Catch a rogue DHCP server and forged DNS answers, then switch on DHCP snooping | LIVE |
| [16. Flood tank](labs/apcyb/lab-16-flood-tank.md) | 3 | 3 | Watch MAC flooding and a broadcast ICMP surge in an isolated tank, then set the limits that stop them | LIVE |
| [17. Write the policy](labs/apcyb/lab-17-write-the-policy.md) | 3 | 2 | Write Snapgram's network device policies, audit the lab gear against them and fix the gaps | LIVE |
| [18. Shelter Wi-Fi](labs/apcyb/lab-18-shelter-wifi.md) | 3 | 3 | Configure ap-01 securely and place detective controls that catch a misbehaving guest | LIVE |
| [19. Remote door](labs/apcyb/lab-19-remote-door.md) | 3 | 2 | Build a VPN for a remote worker and prove what it protects and what it doesn't | LIVE |
| [20. Three LANs, one hull](labs/apcyb/lab-20-three-lans-one-hull.md) | 3 | 3 | Split one network into three VLANs and prove the isolation | LIVE |
| [21. Two firewalls for the clinic](labs/apcyb/lab-21-two-firewalls.md) | 3 | 3 | Write ordered firewall rules from written requirements and test them with the red team | LIVE |
| [22. Signature or anomaly](labs/apcyb/lab-22-signature-or-anomaly.md) | 3 | 3 | Write a signature rule and an anomaly threshold for the same attack and compare what each catches and misses | LIVE |
| [23. Device inventory](labs/apcyb/lab-23-device-inventory.md) | 4 | 2 | Find and classify every device on the station and rate each one's risk by criticality and data | LIVE |
| [24. Malware zoo](labs/apcyb/lab-24-malware-zoo.md) | 4 | 3 | Classify malware by behavior with harmless stand-ins and catch the antivirus test file with scheduled scans | LIVE |
| [25. The connected tractor](labs/apcyb/lab-25-connected-tractor.md) | 4 | 3 | Assess an IoT controller, harden it and prove the fixes with a rescan | LIVE |
| [26. Patch day](labs/apcyb/lab-26-patch-day.md) | 4 | 3 | Match outdated software to known flaws, patch it through the closed lab's update path and prove the fix | LIVE |
| [27. Harden the host](labs/apcyb/lab-27-harden-the-host.md) | 4 | 3 | Score a Linux endpoint with a hardening audit, close what it finds and score it again | LIVE |
| [28. Lock the door](labs/apcyb/lab-28-lock-the-door.md) | 4 | 3 | Set password and lockout policy to match a written policy, then let the red team test it | LIVE |
| [29. Second factor](labs/apcyb/lab-29-second-factor.md) | 4 | 3 | Add a one-time-code second factor to sign-in and watch a stolen password stop working | LIVE |
| [30. Endpoint watch](labs/apcyb/lab-30-endpoint-watch.md) | 4 | 3 | Choose detection for three different devices and measure speed, false alarms and blind spots | ANIMUS |
| [31. Read the logs](labs/apcyb/lab-31-read-the-logs.md) | 4 | 2 | Investigate a compromised machine from the inside and report the indicators | ANIMUS |
| [32. Lost laptop](labs/apcyb/lab-32-lost-laptop.md) | 5 | 3 | Read everything on an unencrypted drive, then encrypt files and a whole drive and try again | TEST |
| [33. Key length race](labs/apcyb/lab-33-key-length-race.md) | 5 | 2 | Brute-force tiny keys, time them, and work out why real keys are long | TEST |
| [34. Need to know](labs/apcyb/lab-34-need-to-know.md) | 5 | 3 | Set Linux permissions and ACLs for made-up staff, then catch access to a honeypot file | LIVE |
| [35. Breach response](labs/apcyb/lab-35-breach-response.md) | 5 | 3 | Run the response to a made-up store breach: scope the regulated data, contain it and write the notifications | LIVE |
| [36. Sealed messages](labs/apcyb/lab-36-sealed-messages.md) | 5 | 3 | Exchange keys and encrypted files across the lab network and catch a tampered file by its hash | LIVE |
| [37. Certificates](labs/apcyb/lab-37-certificates.md) | 5 | 3 | Run a lab certificate authority, put the store on HTTPS and see what an on-path attacker's fake certificate looks like | LIVE |
| [38. Store audit](labs/apcyb/lab-38-store-audit.md) | 5 | 3 | Audit Parallax Supply Co. for broken access control and exposed data, then write its security policies | LIVE |
| [39. Clean the inputs](labs/apcyb/lab-39-clean-the-inputs.md) | 5 | 3 | Find SQL injection, XSS and traversal in web logs, then switch on input handling and attack again | LIVE |
| [40. Secure by design sprint](labs/apcyb/lab-40-secure-by-design-sprint.md) | 5 | 3 | Fix a small vulnerable web app the right way, then hand it to the red team | LIVE |
| [41. Tripwires](labs/apcyb/lab-41-tripwires.md) | 5 | 3 | Deploy a honeypot and file-integrity checks, then measure how fast each catches the red team | LIVE |
| [42. Log hunt](labs/apcyb/lab-42-log-hunt.md) | 5 | 3 | Hunt a week of made-up web logs for injection, traversal and overflow attempts and write the detections | TEST |
| [43. Red vs Blue: Defend Snapgram](labs/apcyb/lab-43-red-vs-blue.md) | 6 | 4 | Capstone: harden and defend a whole station against a time-boxed red team and score detection coverage | LIVE |
