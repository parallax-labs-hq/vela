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

## AP Networking labs

> **Status: DRAFT (2026-12-15).** Twenty-nine hands-on labs and projects
> that cover the whole AP Networking course in order, sized to the
> course's 175-day pacing, for a team of 5 to 8 students in two crews.
> Each unit ends with a project inspired by that unit's College Board
> scenario. The day budget, crews and range control, and the order to
> build the bench are on the [AP Networking labs](labs/apnet/README.md)
> page.

| Lab | Unit | Days | What students do | Mode |
|---|---|---|---|---|
| [1.0 Team launch](labs/apnet/lab-1-0-team-launch.md) | 1 | 2 | Form the team, write the charter and data rule, tour the bench, sign in | TEST |
| [1.1 The sluggish endpoint](labs/apnet/lab-1-1-sluggish-endpoint.md) | 1 · Scenario 1A | 5 | Find and fix what makes ep-01 slow, with evidence; again with and without AI | LIVE |
| [1.2 Get the most from the connection](labs/apnet/lab-1-2-get-the-most-from-the-connection.md) | 1 | 4 | Join the real Wi-Fi beside a lookalike, measure bandwidth and signal, advise users | TEST |
| [1.3 What could go wrong](labs/apnet/lab-1-3-what-could-go-wrong.md) | 1 | 4 | Try four classic weak spots on the practice store, choose controls with and without AI | TEST |
| [1.4 Lock down the endpoint](labs/apnet/lab-1-4-lock-down-the-endpoint.md) | 1 | 6 | Close what ep-01 exposes, stop a password-guessing attack, secure an access point | LIVE |
| [Project 1: Help desk shift](labs/apnet/project-1-help-desk-shift.md) | 1 · Scenario 1A | 7 | Run the help desk for a week, crews swapped, and write a tested recovery walkthrough | TEST |
| [2.1 Missed connection](labs/apnet/lab-2-1-missed-connection.md) | 2 | 5 | Fix a small office network from lights, ping and address settings, APIPA included | TEST |
| [2.2 Map the shared network](labs/apnet/lab-2-2-map-the-shared-network.md) | 2 | 8 | Read MAC and IPv4 addresses, map every device from the router tables, document with AI safely | LIVE |
| [2.3a Upgrade the Wi-Fi](labs/apnet/lab-2-3a-upgrade-the-wifi.md) | 2 | 4 | Measure and tune the Wi-Fi, then choose endpoints and media for placement cards | LIVE |
| [2.3b Addresses for everyone](labs/apnet/lab-2-3b-addresses-for-everyone.md) | 2 | 3 | Watch DHCP work, set a static address, cause and prevent a conflict, plan addresses | TEST |
| [2.4 The media server](labs/apnet/lab-2-4-media-server.md) | 2 | 6 | Prompt for and critique an AI home design, then build and verify a media server | TEST |
| [2.5 Find the weak spots](labs/apnet/lab-2-5-find-the-weak-spots.md) | 2 | 4 | Audit a home router like an attacker, show lateral movement, close the gaps | TEST |
| [2.6 Guard the network](labs/apnet/lab-2-6-guard-the-network.md) | 2 | 5 | Add a guest network and firewall rules, group devices, test each other's guard | LIVE |
| [Project 2: Computer lab disconnected](labs/apnet/project-2-computer-lab-disconnected.md) | 2 · Scenario 2A | 8 | Restore a lab with planted faults, design an incident for the other crew, report | LIVE |
| [3.1 Plan the network](labs/apnet/lab-3-1-plan-the-network.md) | 3 | 5 | Interview the client, measure real gear, plan devices, ports, Wi-Fi and an AI service | TEST |
| [3.2 Switches, loops and topologies](labs/apnet/lab-3-2-switches-loops-topologies.md) | 3 | 6 | Follow a packet, watch a switch learn, make and stop a loop, check an AI config | TEST |
| [3.3 Cable and build a LAN](labs/apnet/lab-3-3-cable-and-build-a-lan.md) | 3 | 7 | Crimp and test cables, build a LAN with inside and guest Wi-Fi on practice gear | TEST |
| [3.4 Segment and subnet](labs/apnet/lab-3-4-segment-and-subnet.md) | 3 | 8 | Plan, build and verify VLANs and subnets, then right-size one and close gaps | LIVE |
| [3.5 Filter between zones](labs/apnet/lab-3-5-filter-between-zones.md) | 3 | 7 | Fix rule order, build a screened subnet, prove statefulness, stop MAC flooding | LIVE |
| [3.6 Swap and fix](labs/apnet/lab-3-6-swap-and-fix.md) | 3 | 5 | Document the zoned network, then crews plant and fix pool, gateway, rule, Wi-Fi and power faults | TEST |
| [**Project 3: Game Day network (capstone)**](labs/apnet/project-3-game-day-network.md) | 3 · Scenario 3A | 10 | Plan, build and run an event network that uses every box; two game days | LIVE |
| [4.1 When networks fail](labs/apnet/lab-4-1-when-networks-fail.md) | 4 | 4 | Investigate three live events as C, I or A, and cost the same outage for three sectors | LIVE |
| [4.2 Read the wire](labs/apnet/lab-4-2-read-the-wire.md) | 4 | 5 | Follow protocols through the layers, then pick a troubleshooting approach per fault | LIVE |
| [4.3 Command line operator](labs/apnet/lab-4-3-command-line-operator.md) | 4 | 5 | Command line scavenger hunt, SFTP get and put, and why plain FTP leaks | TEST |
| [4.4 Paths and failures](labs/apnet/lab-4-4-paths-and-failures.md) | 4 | 6 | Route between two sites, measure failover, add NAT, switch to OSPF | LIVE |
| [4.5 Watch the network](labs/apnet/lab-4-5-watch-the-network.md) | 4 | 7 | Read IDS logs on a day of attacks and glitches, walk for physical gaps, write a VLAN procedure | LIVE |
| [4.6 Built to last](labs/apnet/lab-4-6-built-to-last.md) | 4 | 4 | Add IPv6 beside IPv4, rebuild a router from backup on the clock, alert before the call | TEST |
| [4.7 Network jobs and AI](labs/apnet/lab-4-7-network-jobs-and-ai.md) | 4 | 2 | Research one network job and how AI is changing it, against your year on the bench | TEST |
| [Project 4: Store downtime, live](labs/apnet/project-4-store-downtime-live.md) | 4 · Scenario 4A | 5 | Investigate a live store incident, then red and blue, four on four | LIVE |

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

### What the AP Networking labs need that isn't built yet

Built 2026-12-15 and not yet run on gear: [Provision ops-01](setup/provision-ops-01.md),
[Provision sw-01](setup/provision-sw-01.md), [Provision rtr-02](setup/provision-rtr-02.md),
the bench mirror of ether8, iperf3 and tcpdump on every endpoint (vela-setup), and
the [range tools](range-tools.md) vela-zone, vela-fault and rsw-fault.

| Item | Used by labs | What it is |
|---|---|---|
| Range pack | all | Public cards per lab: setup, faults to plant, user cards, resets (answer keys stay on the instructor site) |
| rsw-lab profiles | 2.6, 3.4 to 3.6, 4.4, 4.6, P3 | One RouterOS profile per lab on top of provisioning, with a reset |
| More faults | 2.1, 3.6 | rsw-fault: shrunken pool, rule moved up, PoE cycling, ap-01 channel; vela-fault: wrong gateway, adapter off |
| lab-read user | 2.1, 2.2, 2.3b, 3.1, 4.1 | A read-only RouterOS user on rsw-01, sw-01 and ap-01 |
| ClamAV and media add-ons | 1.3, 2.4 | ClamAV on ep-02; Samba (off by default) and public-domain sample media on ep-02 |
| Hunt script, synthetic FTP capture | 4.3 | Builds the command line hunt on ep-02; a made-up FTP session to read in Wireshark |
| Event script | 4.5 | Timed attacks from sen-RT1 and harmless glitches on endpoints |
| Game Day kit | P3 | Match server, scoreboard and stream ingest on ep-10; player, stream and crowd clients |
| Incident script | P4 | The store incident, run from sen-RT1 on a timeline |
| Practice kit | 1.2, 1.4, 2.5, 3.2, 3.3, 3.5 | A spare home Wi-Fi router, a spare switch, cable, plugs, crimper, tester |
| ep-04 | 1.2 and on | A fifth Pi 4GB kit for the Wi-Fi endpoint |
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
