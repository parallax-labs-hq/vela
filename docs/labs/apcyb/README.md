# AP Cybersecurity labs

Hands-on labs for the AP Cybersecurity course, built on the College
Board's unit scenarios (Course and Exam Description, effective fall 2026)
but turned into work students **do**: they watch real attacks cross a
closed lab network, configure the defenses themselves and prove them with
evidence from Vela. Each lab names the scenario it leans on by topic; it
never copies College Board text.

The labs cover the **whole course as projects** (parallax, 2026-12-15):
with the course's own projects and AI labs they fill every unit's days,
so a team of 5 to 8 students can learn AP Cybersecurity from these pages
in order, with no lecture needed.

> **Status: DRAFT for review (2026-12-15).** Every lab below is a full
> draft written for parallax to review one at a time. None has been run
> on real gear yet, so every "You should see" line needs a dry run.
> Tools marked *(to build)* do not exist yet; see
> [Tools to build](#tools-to-build).

## The labs

The full day-by-day path, with the course's own projects and AI labs in
between, is the course's [project path](https://github.com/parallax-labs-hq/apsec-course-repo/blob/main/course-guide/project-path.md).

| Lab | Unit | Days | Students do | Mode |
|---|---|---|---|---|
| [1. Rules of engagement](lab-01-rules-of-engagement.md) | 1 | 2 | Course launch as a project: form the team, assign roles, learn the law and ethics of security work, sign the lab agreement and tour a running station | TEST |
| [2. Phish in the queue](lab-02-phish-in-the-queue.md) | 1 | 2 | Triage reported messages, then find in Vela which endpoint followed the lure | LIVE |
| [3. Who's guessing?](lab-03-whos-guessing.md) | 1 | 2 | Watch a password-guessing attack, read the login evidence, then beat it with passphrases | LIVE |
| [4. Twin networks](lab-04-twin-networks.md) | 1 | 2 | Spot an evil twin in a Wi-Fi survey and see what an eavesdropper reads with and without encryption | LIVE |
| [5. Threat brief](lab-05-threat-brief.md) | 1 | 2 | Profile the adversaries behind three made-up campaigns by skill and motive, from evidence | TEST |
| [6. Machine speed](lab-06-machine-speed.md) | 1 | 2 | Triage an automated attack by hand, then with an AI triage helper, verifying every call | LIVE |
| [7. Anatomy of an attack](lab-07-anatomy-of-an-attack.md) | 2 | 3 | Replay a full attack in Vela and map every step to the phases of a cyberattack and the tactics behind it | TEST |
| [8. Risk register](lab-08-risk-register.md) | 2 | 4 | Inventory the station's assets, rate risks, choose strategies and layer controls in defense in depth | LIVE |
| [9. Tailgate drill](lab-09-tailgate-drill.md) | 2 | 3 | Run a consented physical-security drill in the lab room and score which controls caught each attempt | TEST |
| [10. The drop box](lab-10-the-drop-box.md) | 2 | 2 | Walk the lab space for physical weaknesses, then catch a rogue device someone plugged in | LIVE |
| [11. Guard the room](lab-11-guard-the-room.md) | 2 | 3 | Build and place detective controls for the lab room and train your peers to spot physical attacks | LIVE |
| [12. Badge trail](lab-12-badge-trail.md) | 2 | 3 | Investigate a week of made-up badge, door and camera logs to find tailgating, a cloned card and an after-hours visit | TEST |
| [13. Scan before they do](lab-13-scan-before-they-do.md) | 3 | 2 | Run an authorized vulnerability scan, rate each finding and watch the scan from the defender's side | LIVE |
| [14. On the path](lab-14-on-the-path.md) | 3 | 2 | Catch ARP poisoning in the address tables and the capture, then lock it down | LIVE |
| [15. Wrong answers](lab-15-wrong-answers.md) | 3 | 2 | Catch a rogue DHCP server and forged DNS answers, then switch on DHCP snooping | LIVE |
| [16. Flood tank](lab-16-flood-tank.md) | 3 | 3 | Watch MAC flooding and a broadcast ICMP surge in an isolated tank, then set the limits that stop them | LIVE |
| [17. Write the policy](lab-17-write-the-policy.md) | 3 | 2 | Write Snapgram's network device policies, audit the lab gear against them and fix the gaps | LIVE |
| [18. Shelter Wi-Fi](lab-18-shelter-wifi.md) | 3 | 3 | Configure ap-01 securely and place detective controls that catch a misbehaving guest | LIVE |
| [19. Remote door](lab-19-remote-door.md) | 3 | 2 | Build a VPN for a remote worker and prove what it protects and what it doesn't | LIVE |
| [20. Three LANs, one hull](lab-20-three-lans-one-hull.md) | 3 | 3 | Split one network into three VLANs and prove the isolation | LIVE |
| [21. Two firewalls for the clinic](lab-21-two-firewalls.md) | 3 | 3 | Write ordered firewall rules from written requirements and test them with the red team | LIVE |
| [22. Signature or anomaly](lab-22-signature-or-anomaly.md) | 3 | 3 | Write a signature rule and an anomaly threshold for the same attack and compare what each catches and misses | LIVE |
| [23. Device inventory](lab-23-device-inventory.md) | 4 | 2 | Find and classify every device on the station and rate each one's risk by criticality and data | LIVE |
| [24. Malware zoo](lab-24-malware-zoo.md) | 4 | 3 | Classify malware by behavior with harmless stand-ins and catch the antivirus test file with scheduled scans | LIVE |
| [25. The connected tractor](lab-25-connected-tractor.md) | 4 | 3 | Assess an IoT controller, harden it and prove the fixes with a rescan | LIVE |
| [26. Patch day](lab-26-patch-day.md) | 4 | 3 | Match outdated software to known flaws, patch it through the closed lab's update path and prove the fix | LIVE |
| [27. Harden the host](lab-27-harden-the-host.md) | 4 | 3 | Score a Linux endpoint with a hardening audit, close what it finds and score it again | LIVE |
| [28. Lock the door](lab-28-lock-the-door.md) | 4 | 3 | Set password and lockout policy to match a written policy, then let the red team test it | LIVE |
| [29. Second factor](lab-29-second-factor.md) | 4 | 3 | Add a one-time-code second factor to sign-in and watch a stolen password stop working | LIVE |
| [30. Endpoint watch](lab-30-endpoint-watch.md) | 4 | 3 | Choose detection for three different devices and measure speed, false alarms and blind spots | ANIMUS |
| [31. Read the logs](lab-31-read-the-logs.md) | 4 | 2 | Investigate a compromised machine from the inside and report the indicators | ANIMUS |
| [32. Lost laptop](lab-32-lost-laptop.md) | 5 | 3 | Read everything on an unencrypted drive, then encrypt files and a whole drive and try again | TEST |
| [33. Key length race](lab-33-key-length-race.md) | 5 | 2 | Brute-force tiny keys, time them, and work out why real keys are long | TEST |
| [34. Need to know](lab-34-need-to-know.md) | 5 | 3 | Set Linux permissions and ACLs for made-up staff, then catch access to a honeypot file | LIVE |
| [35. Breach response](lab-35-breach-response.md) | 5 | 3 | Run the response to a made-up store breach: scope the regulated data, contain it and write the notifications | LIVE |
| [36. Sealed messages](lab-36-sealed-messages.md) | 5 | 3 | Exchange keys and encrypted files across the lab network and catch a tampered file by its hash | LIVE |
| [37. Certificates](lab-37-certificates.md) | 5 | 3 | Run a lab certificate authority, put the store on HTTPS and see what an on-path attacker's fake certificate looks like | LIVE |
| [38. Store audit](lab-38-store-audit.md) | 5 | 3 | Audit Parallax Supply Co. for broken access control and exposed data, then write its security policies | LIVE |
| [39. Clean the inputs](lab-39-clean-the-inputs.md) | 5 | 3 | Find SQL injection, XSS and traversal in web logs, then switch on input handling and attack again | LIVE |
| [40. Secure by design sprint](lab-40-secure-by-design-sprint.md) | 5 | 3 | Fix a small vulnerable web app the right way, then hand it to the red team | LIVE |
| [41. Tripwires](lab-41-tripwires.md) | 5 | 3 | Deploy a honeypot and file-integrity checks, then measure how fast each catches the red team | LIVE |
| [42. Log hunt](lab-42-log-hunt.md) | 5 | 3 | Hunt a week of made-up web logs for injection, traversal and overflow attempts and write the detections | TEST |
| [43. Red vs Blue: Defend Snapgram](lab-43-red-vs-blue.md) | 6 | 4 | Capstone: harden and defend a whole station against a time-boxed red team and score detection coverage | LIVE |

Labs follow the course's units in order (Unit 1: labs 1 to 4, Unit 2:
lab 5, Unit 3: labs 6 to 10, Unit 4: labs 11 to 13, Unit 5: labs 14 to 16,
after the exam: lab 17). They start after [Lab 1: Hello, Vela!](../lab-01-hello-vela.md),
which every course shares.

## How a team works

| Role | Does | Rotates |
|---|---|---|
| **Range lead** | Gets the range ready from the setup guides and the lab's "Range setup" table, runs range plays, resets after the lab | Every lab |
| **Red cell** (up to 4) | Plays the attacker, only from sen-RT1, only inside the lab's scope | Every unit |
| **Blue cell** (up to 4) | Defends, configures and investigates; the SOC in Vela | Every unit |
| **Scribe** | Keeps the team's evidence log and AI-use log | Every lab |

A team of 8 splits 4v4 for red and blue labs; a team of 5 runs one red
operator and four defenders. Everyone answers the Briefing and the
Mission questions, and everyone writes their own Debrief.

## Rules every AP Cybersecurity lab follows

All the rules in [Student labs](../../student-labs.md#rules-every-lab-follows),
plus:

- **Authorization, isolation, consent** (the course's
  [attack-lab safety rules](https://github.com/parallax-labs-hq/apsec-course-repo/blob/main/course-guide/attack-lab-safety.md)).
  Every lab opens with them. Attacks run **only** from sen-RT1, **only**
  against the lab devices the lab names, on the closed lab network
  (hard rule 2). Every student has a signed lab agreement and the station
  has the administrator sign-off for LIVE mode
  ([classroom use](../../classroom-use.md)).
- **The red team is a role, not a person.** Early labs give the red side
  to the range lead running a range play; later labs give it to a red
  cell. Whoever sits at sen-RT1 stays inside the scope the lab lists.
- **A supervising adult** signs off LIVE mode and is in the room whenever
  sen-RT1 runs (hard rule 5). Everything else the team runs itself.
- **Hidden details stay hidden.** When a lab plants something for the
  analysts to find, the range play randomizes it and the range lead
  doesn't open the answer file; the range lead joins the red side or
  checks the team's work at the end.
- **Made-up everything.** Accounts, passwords, messages, staff, files and
  companies are invented. The course's lab companies are
  [Snapgram and WorstBuy](https://github.com/parallax-labs-hq/apsec-course-repo/blob/main/course-guide/lab-company.md);
  College Board settings that fit neither keep their setting with a
  made-up name.
- **Evidence or it didn't happen.** Every finding cites what proves it: an
  alert, a log line, a packet, a table entry, a hash.
- **Reset after every lab.** The administrator restores each device the
  lab changed (the "Reset" box in each lab), so the next class starts
  clean. Devices are built once and reused all year.
- **Briefing, Mission questions, Debrief** (parallax, 2026-12-15; a KWL
  chart in industry words). Every lab opens with a **Briefing** (one or
  two questions on what students already know) and **Mission questions**
  (the two or three things the team must answer by the end, kept in
  view). It closes with a **Debrief** that answers each mission question
  with evidence and adds one question that ties back to an earlier
  concept or hints at a coming one, without naming a later lab.
- **Answer keys stay private.** Expected findings and grading notes go on
  the instructor site, never in this repository.

## The AP Cybersecurity range

Every lab uses some of these devices. Each is built once for its role and
keeps its fixed lab address all year
([station builds, section 2](../../station-builds.md#2-lab-addresses)).
Labs that split the network into zones (labs 16, 19, 20 and 21) use
10.44.Z.0/24 and keep each device's last number.

| Device | Address | Job in these labs | Provisioned with |
|---|---|---|---|
| rsw-01 | 10.44.0.1 | Router, firewall and DHCP for the lab network | [Provision rsw-01](../../setup/provision-rsw-01.md) |
| sw-01 | 10.44.0.2 | 24-port switch; mirrors the ports labs watch to sen-N1 | [Provision sw-01](../../setup/provision-sw-01.md) |
| ap-01 | 10.44.0.3 | Lab access point | [Provision ap-01](../../setup/provision-ap-01.md) |
| ap-02 | 10.44.0.4 | The "twin" access point (any spare access point) | *(lab 4 setup table)* |
| fw-01 | 10.44.0.5 | Edge firewall for the two-firewall design (a hEX S in our lab) | *(lab 21 setup table)* |
| sw-02 | 10.44.40.2 | Small switch used only inside the flood tank | *(lab 16 setup table)* |
| vela-01 | 10.44.0.10 | Vela server: stores events, serves the dashboard | [Provision vela-01](../../setup/provision-vela-01.md) |
| sen-N1 | 10.44.0.21 | Network sensor on the mirror port | [Provision sen-N1](../../setup/provision-sen-n1.md) |
| sen-H1 | 10.44.0.45 | Honeypot *(to build)* | |
| sen-RT1 | 10.44.0.48 | Red-team workstation, the only device that attacks | [Provision sen-RT1](../../setup/provision-sen-rt1.md) |
| adm-01 | 10.44.0.51 | Admin console and range control; never part of an exercise | [Provision adm-01](../../setup/provision-adm-01.md) |
| ep-01 to ep-05 | 10.44.0.61 to .65 | Endpoints: staff machines, servers and devices in each scenario (ep-04 and ep-05 only in the flood tank) | [Provision ep-01](../../setup/provision-ep-01.md) |
| ep-10 | 10.44.0.70 | Practice target: Parallax Supply Co. (Juice Shop) and DVWA | [Provision ep-10](../../setup/provision-ep-10.md) |
| ops-01 | 10.44.0.91 | Blue-team workstation for system administration tasks | [Provision ops-01](../../setup/provision-ops-01.md) |
| Analyst seats | 10.44.0.200 and up | Students open Vela at http://10.44.0.10:8040 in Brave | Lab seats, or [classroom Wi-Fi](../../setup/classroom-wifi.md) |

**What sen-N1 sees.** A sensor sees only traffic copied to its capture
port. sw-01 mirrors the ports of sen-RT1, ep-10 and the endpoints to
sen-N1, so every attack in these labs crosses a watched port. Until sw-01
is in place, rsw-01's mirror covers one port; labs then put the target on
that port.

## Tools to build

Labs use these where marked *(to build)*. Each one stays inside the hard
rules and the closed lab network.

| Tool | What it does | Labs |
|---|---|---|
| **Range plays** (vela-play on sen-RT1 and the range lead's seat) | Runs a named, pre-scoped sequence (attacks such as guess-ssh, arp-path, flood, scan-variants, fake-cert; setups such as soft-host, legacy-app, file-server, store-breach) with tools already on the devices. Refuses any target outside the lab's scope file, logs every run and has an undo, so every team gets the same lab. **vela-play runner built 2026-12-15 ([range tools](../../range-tools.md)); the attack plays ship in the instructor play pack (not yet run on gear)** | 3, 5, 6, 12 to 16, 18 to 32, 34 to 38, 40 to 43 |
| **Data plays** (threat-brief, badge-week, web-week) | Generate made-up campaigns, a random week of physical logs and a random week of web logs, with the answers kept on the instructor site | 5, 12, 42 |
| **Practice inbox** (vela-mail on vela-01) | A local-only web mail inbox (for example Mailpit, MIT license) loaded with made-up messages; nothing can leave the lab | 2 |
| **Lure page** (on ep-10) | A made-up Snapgram sign-in page served on the lab network, for the phishing lab; logs visits, stores nothing typed | 2 |
| **HTTPS front door** (https-door on ep-10) | A TLS proxy in front of one practice site using a certificate the team issues | 4, 36, 37 |
| **AI triage helper** | Scores and summarizes alerts with a local model on the lab server, always showing its evidence and confidence; the analyst accepts or rejects every call | 6 |
| **Door and motion sensor** (vela-door on a Pi) | A magnetic door contact and a motion sensor on GPIO that send events to Vela | 11, 12 |
| **Lab DNS** (on vela-01) | A small DNS server for lab names, so rogue-answer attacks have something to fake *(design change: parallax to accept or veto)* | 15 |
| **Honeypot** (sen-H1, OpenCanary or Cowrie) | Fake services that alert the moment anyone touches them | 10, 41, 43 |
| **IoT controller simulator** (on ep-03) | A made-up tractor controller with a web panel, Telnet and plain-text telemetry, default credentials on, resettable | 25, 30 |
| **Package shelf** (on vela-01) | A local apt mirror filled over the update network before class, so patching happens on the closed lab network | 26 |
| **Ticket Desk** (made-up app, 1.0 and 1.1) | An outdated app with a made-up advisory, so every team has a finding to patch | 26 |
| **Supply Notes** (Flask app) | A small note app with five design flaws for the team to fix in code; reference fix on the instructor site | 40 |
| **Key race** (vela-race) | Brute-forces toy keys and factors tiny RSA moduli, with timings | 33 |
| **Malware zoo specimens** | Harmless scripts that behave like a worm, trojan, ransomware (rename only), spyware and logic bomb, inside one lab folder, with an undo | 24 |
| **Animus file watch** | Adds watched files (a honeypot file, a key folder) to Animus's questions, so a read or change raises an alert | 34, 41 |
| **Web log forwarding** (ep-10 to vela-01) | Sends the practice store's web logs to Vela | 30, 35 |
| **Vela detections from a search, and an anomaly threshold** | Saves a search or a rate threshold as a detection | 22, 42 |
| **Scoreboard** (detection coverage per team) | Turns the detection-coverage panel into a per-team score for red vs blue | 43 |
