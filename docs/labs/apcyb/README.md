# AP Cybersecurity labs

Hands-on labs for the AP Cybersecurity course, built on the College
Board's unit scenarios (Course and Exam Description, effective fall 2026)
but turned into work students **do**: they watch real attacks cross a
closed lab network, configure the defenses themselves and prove them with
evidence from Vela. Each lab names the scenario it leans on by topic; it
never copies College Board text.

> **Status: DRAFT for review (2026-12-15).** Every lab below is a full
> draft written for parallax to review one at a time. None has been run
> on real gear yet, so every "You should see" line needs a dry run.
> Tools marked *(to build)* do not exist yet; see
> [Tools to build](#tools-to-build).

## The labs

| Lab | Scenario it leans on | Students do | Mode |
|---|---|---|---|
| [1. Phish in the queue](lab-01-phish-in-the-queue.md) | 1A Detecting Phishing Messages | Triage reported messages, then find in Vela which endpoint followed the lure | LIVE |
| [2. Who's guessing?](lab-02-whos-guessing.md) | 1B Detecting Unauthorized Logins | Watch a password-guessing attack, read the login evidence, then beat it with passphrases | LIVE |
| [3. Twin networks](lab-03-twin-networks.md) | 1C Public Wi-Fi | Spot an evil twin in a Wi-Fi survey and see what an eavesdropper reads with and without encryption | LIVE |
| [4. Machine speed](lab-04-machine-speed.md) | 1D AI-Powered Cyberattacks, 1E AI-Powered Cyber Defense | Triage an automated attack by hand, then with an AI triage helper, verifying every call | LIVE |
| [5. The drop box](lab-05-the-drop-box.md) | 2A Securing Xtensr Labs (as Snapgram Labs) | Walk the lab space for physical weaknesses, then catch a rogue device someone plugged in | LIVE |
| [6. Scan before they do](lab-06-scan-before-they-do.md) | 3A Protecting Patient Medical Data (assessment) | Run an authorized vulnerability scan, rate each finding and watch the scan from the defender's side | LIVE |
| [7. On the path](lab-07-on-the-path.md) | 3.1 and 3.5 (network attacks) | Catch ARP poisoning in the router's ARP table and the capture, then lock it down | LIVE |
| [8. Three LANs, one hull](lab-08-three-lans-one-hull.md) | 3C Protecting a Network on a Naval Submarine | Split one network into three VLANs and prove the isolation | LIVE |
| [9. Two firewalls for the clinic](lab-09-two-firewalls.md) | 3A Protecting Patient Medical Data | Write ordered firewall rules from written requirements and test them with the red team | LIVE |
| [10. Shelter Wi-Fi](lab-10-shelter-wifi.md) | 3B Configuring a Secure Wireless Network | Configure ap-01 securely and place detective controls that catch a misbehaving guest | LIVE |
| [11. The connected tractor](lab-11-connected-tractor.md) | 4A Designing Secure Connected Farm Equipment | Assess an IoT controller, harden it and prove the fixes with a rescan | LIVE |
| [12. Lock the door](lab-12-lock-the-door.md) | 4B Configuring Authentication Settings | Set password and lockout policy to match a written policy, then let the red team test it | LIVE |
| [13. Read the logs](lab-13-read-the-logs.md) | 4C Analyzing Log Files for Indicators of Compromise | Investigate a compromised machine from the inside and report the indicators | ANIMUS |
| [14. Need to know](lab-14-need-to-know.md) | 5A Protecting Sensitive Data | Set Linux permissions and ACLs for made-up staff, then catch access to a honeypot file | LIVE |
| [15. Sealed messages](lab-15-sealed-messages.md) | 5B Sending Encrypted Messages | Exchange keys and encrypted files across the lab network and catch a tampered file by its hash | LIVE |
| [16. Clean the inputs](lab-16-clean-the-inputs.md) | 5.1, 5.5, 5.6 (application attacks) | Find SQL injection, XSS and traversal in web logs, then switch on input handling and attack again | LIVE |
| [17. Red vs Blue: Defend Snapgram](lab-17-red-vs-blue.md) | Units 1 to 5 together | Teams defend a whole station against a time-boxed red team and score detection coverage | LIVE |

Labs follow the course's units in order (Unit 1: labs 1 to 4, Unit 2:
lab 5, Unit 3: labs 6 to 10, Unit 4: labs 11 to 13, Unit 5: labs 14 to 16,
after the exam: lab 17). They start after [Lab 1: Hello, Vela!](../lab-01-hello-vela.md),
which every course shares.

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
- **The red team is a role, not a person.** In Unit 1 labs the
  administrator drives sen-RT1 as the red team. From Unit 3 on, students
  take turns at sen-RT1 under supervision, inside the scope the lab lists.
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

Every lab uses some of these devices. Each keeps its fixed lab address
([station builds, section 2](../../station-builds.md#2-lab-addresses)).
Labs that split the network into zones (labs 8 and 9) use 10.44.Z.0/24
and keep each device's last number.

| Device | Address | Job in these labs | Provisioned with |
|---|---|---|---|
| rsw-01 | 10.44.0.1 | Router, firewall and DHCP for the lab network | [Provision rsw-01](../../setup/provision-rsw-01.md) |
| sw-01 | 10.44.0.2 | 24-port switch; mirrors the ports labs watch to sen-N1 | *(guide to come; school purchase)* |
| ap-01 | 10.44.0.3 | Lab access point | [Provision ap-01](../../setup/provision-ap-01.md) |
| vela-01 | 10.44.0.10 | Vela server: stores events, serves the dashboard | [Provision vela-01](../../setup/provision-vela-01.md) |
| sen-N1 | 10.44.0.21 | Network sensor on the mirror port | [Provision sen-N1](../../setup/provision-sen-n1.md) |
| sen-H1 | 10.44.0.45 | Honeypot *(to build)* | |
| sen-RT1 | 10.44.0.48 | Red-team workstation, the only device that attacks | [Provision sen-RT1](../../setup/provision-sen-rt1.md) |
| adm-01 | 10.44.0.51 | Admin console and range control; never part of an exercise | [Provision adm-01](../../setup/provision-adm-01.md) |
| ep-01, ep-02, ep-03 | 10.44.0.61 to .63 | Endpoints: staff machines, servers and devices in each scenario | [Provision ep-01](../../setup/provision-ep-01.md) |
| ep-10 | 10.44.0.70 | Practice target: Parallax Supply Co. (Juice Shop) and DVWA | [Provision ep-10](../../setup/provision-ep-10.md) |
| ops-01 | 10.44.0.91 | Blue-team workstation for system administration tasks | *(guide to come)* |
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
| **Range plays** (vela-play on sen-RT1) | Runs a named, pre-scoped attack sequence (for example guess-ssh, scan-clinic, arp-path, web-attacks) with the standard tools already on sen-RT1. Refuses any target outside the lab's scope file and logs every run, so the red-team steps are the same every class | 2, 4, 6, 7, 9, 10, 11, 12, 13, 16, 17 |
| **Practice inbox** (vela-mail on vela-01) | A local-only web mail inbox (for example Mailpit, MIT license) loaded with made-up messages; nothing can leave the lab | 1 |
| **Lure page** (on ep-10) | A made-up Snapgram sign-in page served on the lab network, for the phishing lab; logs visits, stores nothing typed | 1 |
| **HTTPS on ep-10** | A TLS front (a local certificate authority) for one practice site, so students compare what an eavesdropper sees with and without encryption | 3, 15 |
| **AI triage helper** | Scores and summarizes alerts with a local model on the lab server, always showing its evidence and confidence; the analyst accepts or rejects every call | 4 |
| **Honeypot** (sen-H1, OpenCanary) | Fake services that alert the moment anyone touches them | 5, 17 |
| **IoT controller simulator** (on ep-03) | A made-up tractor controller with a web panel, Telnet and plain-text telemetry, default credentials on, resettable | 11 |
| **Animus file watch** | Adds watched files (a honeypot file, a key folder) to Animus's questions, so a read or change raises an alert | 14 |
| **Scoreboard** (detection coverage per team) | Turns the detection-coverage panel into a per-team score for red vs blue | 17 |
