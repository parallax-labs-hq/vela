# AP Cybersecurity campaigns

Hands-on campaigns for the AP Cybersecurity course, built on the College
Board's unit scenarios (Course and Exam Description, effective fall 2026)
but turned into work students **do**: they watch real attacks cross a
closed lab network, configure the defenses themselves and prove them with
evidence from Vela. Each mission names the scenario or topic it leans
on; nothing copies College Board text.

The course runs as **16 campaigns** (parallax, 2026-12-15). Each campaign
lasts one to two weeks, runs on one range setup and one storyline, and
covers several standards through two to four **missions**. With the
course's own projects and AI labs they fill every unit's days, so a team
of 5 to 8 students can learn AP Cybersecurity from these pages in order,
with no lecture needed.

> **Status: DRAFT for review (2026-12-15).** Every campaign below is a
> full draft for parallax to review one at a time. None has been run on
> real gear yet, so every "You should see" line needs a dry run. Tools
> marked *(to build)* do not exist yet; see [Tools to build](#tools-to-build).

## The campaigns

The full day-by-day path, with the course's own projects and AI labs in
between, is the course's [project path](https://parallax-labs.org/ai-edu/ap-cybersecurity-course/course-guide/project-path/).

| Campaign | Unit | Days | What the team does | Missions (archived review labs) | Mode |
|---|---|---|---|---|---|
| [1. Open the SOC](project-01-open-the-soc.md) | 1 | 6 | Launch the team's security operations center: rules and roles, who attacks and why, and triage at machine speed with an AI helper | [1. Rules of engagement](archive/lab-01-rules-of-engagement.md), [5. Threat brief](archive/lab-05-threat-brief.md), [6. Machine speed](archive/lab-06-machine-speed.md) | TEST + LIVE |
| [2. Left Coast's bad week](project-02-left-coasts-bad-week.md) | 1 | 6 | One week of attacks on Left Coast Boardshop staff: a phishing lure, password guessing and an evil-twin Wi-Fi network, each found in Vela and stopped | [2. Phish in the queue](archive/lab-02-phish-in-the-queue.md), [3. Who's guessing?](archive/lab-03-whos-guessing.md), [4. Twin networks](archive/lab-04-twin-networks.md) | LIVE |
| [3. Kill chain and risk](project-03-kill-chain-and-risk.md) | 2 | 7 | Replay a full attack step by step, then turn what it reached into a risk register with layered controls | [7. Anatomy of an attack](archive/lab-07-anatomy-of-an-attack.md), [8. Risk register](archive/lab-08-risk-register.md) | TEST + LIVE |
| [4. Secure the building](project-04-secure-the-building.md) | 2 | 11 | Test the lab room's physical security with a consented drill and a planted drop box, build detective controls, then investigate a week of badge logs | [9. Tailgate drill](archive/lab-09-tailgate-drill.md), [10. The drop box](archive/lab-10-the-drop-box.md), [11. Guard the room](archive/lab-11-guard-the-room.md), [12. Badge trail](archive/lab-12-badge-trail.md) | TEST + LIVE |
| [5. Attacks on the wire](project-05-attacks-on-the-wire.md) | 3 | 9 | Scan the network, poison its address tables, answer with a rogue DHCP and DNS server and flood a switch, catching and stopping each one | [13. Scan before they do](archive/lab-13-scan-before-they-do.md), [14. On the path](archive/lab-14-on-the-path.md), [15. Wrong answers](archive/lab-15-wrong-answers.md), [16. Flood tank](archive/lab-16-flood-tank.md) | LIVE |
| [6. Harden the network](project-06-harden-the-network.md) | 3 | 7 | Write the network policies, then secure the Wi-Fi and build a VPN for remote work, auditing every device against the policy | [17. Write the policy](archive/lab-17-write-the-policy.md), [18. Shelter Wi-Fi](archive/lab-18-shelter-wifi.md), [19. Remote door](archive/lab-19-remote-door.md) | LIVE |
| [7. Segment and detect](project-07-segment-and-detect.md) | 3 | 9 | Split the network into VLANs, write ordered firewall rules for a clinic, then write signature and anomaly detections for what gets through | [20. Three LANs, one hull](archive/lab-20-three-lans-one-hull.md), [21. Two firewalls for the clinic](archive/lab-21-two-firewalls.md), [22. Signature or anomaly](archive/lab-22-signature-or-anomaly.md) | LIVE |
| [8. Know your devices](project-08-know-your-devices.md) | 4 | 8 | Inventory every device and rate its risk, classify malware by behavior with harmless stand-ins, then assess and harden an IoT controller | [23. Device inventory](archive/lab-23-device-inventory.md), [24. Malware zoo](archive/lab-24-malware-zoo.md), [25. The connected tractor](archive/lab-25-connected-tractor.md) | LIVE |
| [9. Patch and harden](project-09-patch-and-harden.md) | 4 | 6 | Find and patch outdated software through the lab's own package shelf, then audit and harden a Linux host, proving each step with the red cell's scans | [26. Patch day](archive/lab-26-patch-day.md), [27. Harden the host](archive/lab-27-harden-the-host.md) | LIVE |
| [10. Prove who you are](project-10-prove-who-you-are.md) | 4 | 6 | Set password and lockout policy from a written policy, let the red cell crack and guess, then add a second factor and watch a stolen password fail | [28. Lock the door](archive/lab-28-lock-the-door.md), [29. Second factor](archive/lab-29-second-factor.md) | LIVE |
| [11. Watch the endpoints](project-11-watch-the-endpoints.md) | 4 | 5 | Choose and measure detection for three different devices, then investigate a compromised machine from the inside | [30. Endpoint watch](archive/lab-30-endpoint-watch.md), [31. Read the logs](archive/lab-31-read-the-logs.md) | LIVE + ANIMUS |
| [12. Data at rest](project-12-data-at-rest.md) | 5 | 8 | Read a lost drive, encrypt files and a whole drive, race tiny keys to see why real keys are long, then set least-privilege file permissions with a honeypot file | [32. Lost laptop](archive/lab-32-lost-laptop.md), [33. Key length race](archive/lab-33-key-length-race.md), [34. Need to know](archive/lab-34-need-to-know.md) | TEST + LIVE |
| [13. Trust on the wire](project-13-trust-on-the-wire.md) | 5 | 6 | Exchange keys and encrypted files and catch a tampered file by its hash, then run a lab certificate authority and spot an on-path attacker's fake certificate | [36. Sealed messages](archive/lab-36-sealed-messages.md), [37. Certificates](archive/lab-37-certificates.md) | LIVE |
| [14. Secure the store](project-14-secure-the-store.md) | 5 | 9 | Audit WorstBuy's web store for broken access control, attack and fix injection flaws, then fix a small app the right way and hand it to the red cell | [38. Store audit](archive/lab-38-store-audit.md), [39. Clean the inputs](archive/lab-39-clean-the-inputs.md), [40. Secure by design sprint](archive/lab-40-secure-by-design-sprint.md) | LIVE |
| [15. Catch and respond](project-15-catch-and-respond.md) | 5 | 9 | Set honeypots and hash checks and time them against the red cell, hunt a week of web logs, then run the response to a store breach end to end | [41. Tripwires](archive/lab-41-tripwires.md), [42. Log hunt](archive/lab-42-log-hunt.md), [35. Breach response](archive/lab-35-breach-response.md) | LIVE + TEST |
| [16. Red vs Blue: Defend Left Coast Boardshop](project-16-red-vs-blue.md) | 6 | 4 | Capstone: harden and defend a whole range against a time-boxed red team and score detection coverage | [43. Red vs Blue: Defend Left Coast Boardshop](archive/lab-43-red-vs-blue.md) | LIVE |

**Review labs.** The 43 single-topic labs the campaigns were built from
are kept in [archive/](archive/) as review material: each still has its
own Briefing, Mission questions and Debrief, so a student can revisit one
topic on its own. Teams run the campaigns.

**New to the practice store?** [Store warm-up](juice-shop-warm-up.md) is a
five-day first week with Juice Shop, before Campaign 14.

**New to the command line?** [The Open Door](the-open-door.md) is Null
Society's own game: 32 short puzzles, any time after Lab 1.

Campaigns follow the course's units in order and start after
[Lab 1: Hello, Vela!](../lab-01-hello-vela.md), which every course shares.

## How campaigns are scored

Every campaign is scored on its evidence, its Debrief answers and its
deliverable, at four levels. Where a mission also produces evidence for
an AI target (SEC-1 to SEC-7), your teacher may score it on that
target's [AP Cybersecurity rubric](https://parallax-labs.org/ai-edu/rubrics-ap-cybersecurity/) too.

| Level | Evidence | Debrief answers | Deliverable |
|---|---|---|---|
| Beginning | Little or none logged; screenshots without notes | Restate the question or give opinions | Missing parts |
| Developing | Logged, but some claims have no evidence behind them | Answer the question, citing evidence once or twice | Complete but generic; could be about any company |
| Proficient | Every claim points to a log line, alert, capture or test | Answer every mission question with evidence, naming the mission it came from | Complete, specific to the company in the story, usable by the person it's for |
| Advanced | Also shows what was ruled out, and why | Connect missions to each other and to earlier campaigns | Ranked, tested or reused by others (for example, a playbook another team could follow) |

## How a team works

| Role | Does | Rotates |
|---|---|---|
| **Range lead** | Gets the range ready from the setup guides and the campaign's "Range setup" table, runs range plays, resets after each mission | Every mission |
| **Red cell** (up to 4) | Plays the attacker, only from sen-RT1, only inside the campaign's scope | Every unit |
| **Blue cell** (up to 4) | Defends, configures and investigates; the SOC in Vela | Every unit |
| **Scribe** | Keeps the team's evidence log and AI-use log | Every mission |

A team of 8 splits 4v4 for red and blue missions; a team of 5 runs one red
operator and four defenders. Everyone answers the Briefing and the
Mission questions, and everyone writes their own Debrief.

## Rules every AP Cybersecurity campaign follows

All the rules in [Student labs](../../student-labs.md#rules-every-lab-follows),
plus:

- **Authorization, isolation, consent** (the course's
  [attack-lab safety rules](https://ap-cybersecurity.parallax-labs.org/start/#attack-lab-safety)).
  Every mission opens with them. Attacks run **only** from sen-RT1, **only**
  against the lab devices the mission names, on the closed lab network
  (hard rule 2). Every student has a signed lab agreement and the range
  has the administrator sign-off for LIVE mode
  ([classroom use](../../classroom-use.md)).
- **The red team is a role, not a person.** Early campaigns give the red side
  to the range lead running a range play; later campaigns give it to a red
  cell. Whoever sits at sen-RT1 stays inside the scope the lab lists.
- **A supervising adult** signs off LIVE mode and is in the room whenever
  sen-RT1 runs (hard rule 5). Everything else the team runs itself.
- **Hidden details stay hidden.** When a lab plants something for the
  analysts to find, the range play randomizes it and the range lead
  doesn't open the answer file; the range lead joins the red side or
  checks the team's work at the end.
- **Made-up everything.** Accounts, passwords, messages, staff, files and
  companies are invented. Every campaign happens in
  [Kestrel Bay](../kestrel-bay.md), a made-up harbor city. Students are
  interns in the SOC at **Seawall Security**, a firm other companies hire.
  Its main clients are the course's lab companies,
  [Left Coast Boardshop and WorstBuy](https://ap-cybersecurity.parallax-labs.org/start/#our-lab-company);
  College Board settings that fit neither keep their setting with a
  made-up Kestrel Bay name (Harbor Point Clinic, the Eastside Community
  Shelter, the submarine Deep Lantern). The practice store on ep-10 runs
  as WorstBuy's web store (vela-setup --store worstbuy).
- **Evidence or it didn't happen.** Every finding cites what proves it: an
  alert, a log line, a packet, a table entry, a hash.
- **Reset after every mission.** The range lead restores each device the
  mission changed (the "Reset" section of each campaign), so the next class starts
  clean. Devices are built once and reused all year.
- **Briefing, Mission questions, Debrief** (parallax, 2026-12-15; a KWL
  chart in industry words), once per campaign. Every campaign opens with a **Briefing** (one or
  two questions on what students already know) and **Mission questions**
  (the two or three things the team must answer by the end, kept in
  view). It closes with a **Debrief** that answers each mission question
  with evidence and adds one question that ties back to an earlier
  concept or hints at a coming one, without naming a later campaign.
- **Answer keys stay private.** Expected findings and grading notes go on
  the instructor site, never in this repository.

## The AP Cybersecurity range

Every campaign uses some of these devices. Each is built once for its role and
keeps its fixed lab address all year
([range builds, section 2](../../range-builds.md#2-lab-addresses)).
Labs that split the network into zones (Campaigns 5, 6 and 7) use
10.44.Z.0/24 and keep each device's last number.

| Device | Address | Job in these labs | Provisioned with |
|---|---|---|---|
| rsw-01 | 10.44.0.1 | Router, firewall and DHCP for the lab network | [Provision rsw-01](../../setup/provision-rsw-01.md) |
| sw-01 | 10.44.0.2 | 24-port switch; mirrors the ports labs watch to sen-N1 | [Provision sw-01](../../setup/provision-sw-01.md) |
| ap-01 | 10.44.0.3 | Lab access point | [Provision ap-01](../../setup/provision-ap-01.md) |
| ap-02 | 10.44.0.4 | The "twin" access point (any spare access point) | *(lab 4 setup table)* |
| fw-01 | 10.44.0.5 | Edge firewall for the two-firewall design (a hEX S in our lab) | *(lab 21 setup table)* |
| sw-02 | 10.44.40.2 | Small switch used only inside the flood tank (approved for the gear plan 2026-12-16) | *(lab 16 setup table)* |
| vela-01 | 10.44.0.10 | Vela server: stores events, serves the dashboard | [Provision vela-01](../../setup/provision-vela-01.md) |
| srv-01 | 10.44.0.11 | Lab services server: lab DNS (big labs; a small range runs it on vela-01) | [Provision srv-01](../../setup/provision-srv-01.md) (draft) |
| sen-N1 | 10.44.0.21 | Network sensor on the mirror port | [Provision sen-N1](../../setup/provision-sen-n1.md) |
| sen-H1 | 10.44.0.45 | Honeypot *(to build)* | |
| sen-RT1 | 10.44.0.48 | Red-team workstation, the only device that attacks | [Provision sen-RT1](../../setup/provision-sen-rt1.md) |
| adm-01 | 10.44.0.51 | Admin console and range control; never part of an exercise | [Provision adm-01](../../setup/provision-adm-01.md) |
| ep-01 to ep-05 | 10.44.0.61 to .65 | Endpoints: staff machines, servers and devices in each scenario (ep-04 and ep-05 only in the flood tank) | [Provision ep-01](../../setup/provision-ep-01.md) |
| ep-10 | 10.44.0.70 | Practice target: WorstBuy's web store (Juice Shop, vela-setup --store worstbuy) and DVWA | [Provision ep-10](../../setup/provision-ep-10.md) |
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

| Tool | What it does | Campaigns |
|---|---|---|
| **Range plays** (vela-play on sen-RT1 and the range lead's seat) | Runs a named, pre-scoped sequence (attacks such as guess-ssh, arp-path, flood, port-scan, fake-cert; setups such as soft-host, legacy-app, file-server, store-breach) with tools already on the devices. Refuses any target outside the lab's scope file, logs every run and has an undo, so every team gets the same lab. **Built 2026-12-15 ([range tools](../../range-tools.md)): the runner and the plays accounts, clinic-server, drop-server, office-traffic, guess-ssh, port-scan, scan-versions, arp-path, rogue-dhcp, noisy-guest, auto-campaign and flood (2026-12-19), and (2026-12-22) legacy-app, soft-host, research-lab34, file-server, store-reset, tractor, https-door, lost-laptop, quiet-three and fake-cert, and (2026-12-29, draft) store-breach, supply-notes, lure-page, asset-sheet, zoo, scan-variants, guess-variants, stray, web-week, badge-week, threat-brief, pretext, state-rules, weblog-forward and leftcoast-day. The plays are public; the instructor play pack adds only the keys (account and word lists). Not yet run on gear.** | 1, 2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16 |
| **Data plays** (threat-brief, badge-week, web-week) | Generate made-up campaigns, a random week of physical logs and a random week of web logs, with the answers kept on the instructor site. **web-week, badge-week and threat-brief built 2026-12-29 (draft)** | 1, 4, 15 |
| **Practice inbox** (vela-mail on vela-01) | A local-only web mail inbox (for example Mailpit, MIT license) loaded with made-up messages; nothing can leave the lab. **Built 2026-12-22 (draft): the `vela-mail` unit on vela-01, web inbox on port 8025; uses Mailpit if installed, else a built-in inbox. The message set and its answer key ship in the instructor pack** | 2 |
| **Lure page** (on ep-10) | A made-up Left Coast Boardshop sign-in page served on the lab network, for the phishing lab; logs visits, stores nothing typed. **Built 2026-12-29 (draft): range play `lure-page` on ep-10 (`--start`, `--stop`, `--visits`), serving :8081** | 2 |
| **HTTPS front door** (https-door on ep-10) | A TLS proxy in front of one practice site using a certificate the team issues. **Built 2026-12-22 (draft): range play `https-door` on ep-10 (`--start --cert --key [--port]`, `--off`)** | 2, 13 |
| **AI triage helper** | Scores and summarizes alerts with a local model on the lab server, always showing its evidence and confidence; the analyst accepts or rejects every call. **Built 2026-12-29 (draft): `vela-helper` on vela-01 and the AI triage helper panel; [ADR 0011](../../decisions/0011-ai-triage-helper.md) is waiting for parallax** | 1 |
| **Door and motion sensor** (vela-door on a Pi) | A magnetic door contact and a motion sensor on GPIO that send events to Vela. **Built 2026-12-22 (draft): the `vela-door` unit on ep-03 (gpiozero; events `vela.physical.door` / `vela.physical.motion`); a simulator runs it with no hardware for testing** | 4 |
| **Lab DNS** (on srv-01; vela-01 on a small range) | A small DNS server for lab names, so rogue-answer attacks have something to fake (parallax, 2026-12-16: its own box in big labs). **Built (draft): [Provision srv-01](../../setup/provision-srv-01.md), vela-setup --lab-dns** | 5 |
| **Honeypot** (sen-H1, OpenCanary or Cowrie) | Fake services that alert the moment anyone touches them. **Built (draft): OpenCanary on sen-H1, [Provision sen-H1](../../setup/provision-sen-h1.md)** | 4, 15, 16 |
| **IoT controller simulator** (on ep-03) | A made-up tractor controller with a web panel, Telnet and plain-text telemetry, default credentials on, resettable. **Built 2026-12-22 (draft): range play `tractor` on ep-03 (`--reset` starts it as shipped; the panel changes the password, requires a key for remote stop and turns on encrypted telemetry; Telnet is the unit `tractor-telnet`)** | 8, 11 |
| **Package shelf** (on vela-01) | A local apt mirror filled over the update network before class, so patching happens on the closed lab network. **Built 2026-12-29 (draft): `vela-shelf` on vela-01 (apt-cacher-ng on :8041; `setup`, `fill`, `close`, `open`, `client`, `status`). The live fill needs the update network** | 9 |
| **Ticket Desk** (made-up app, 1.0 and 1.1) | An outdated app with a made-up advisory, so every team has a finding to patch. **Built 2026-12-22 (draft): range play `legacy-app` on ep-02 (`--install` 1.0, `--upgrade` 1.1, `--reset`); it is the app itself, so the patch is `legacy-app --upgrade` until the package shelf and a real .deb exist** | 9 |
| **Supply Notes** (Flask app) | A small note app with five design flaws for the team to fix in code; reference fix on the instructor site. **Built 2026-12-29 (draft): range play `supply-notes --install` on ep-02 (:5000); five flaws tested; reference fix on the instructor site** | 14 |
| **Key race** (vela-race) | Brute-forces toy keys and factors tiny RSA moduli, with timings. **Built 2026-12-22: `vela-race --bits N` / `--rsa N` on the analyst seats and ops-01** | 12 |
| **Malware zoo specimens** | Harmless scripts that behave like a worm, trojan, ransomware (rename only), spyware and logic bomb, inside one lab folder, with an undo. **Built 2026-12-29 (draft): range play `zoo` (`--release N`, `--release-all`, `--target`, `--order`, `--undo`); releases to ep-01/ep-02 over SSH into ~/zoo-lab; EICAR fetched at release time, never in the repo. Plus `asset-sheet` for the inventory half (Mission A)** | 8 |
| **Animus file watch** | Adds watched files (a honeypot file, a key folder) to Animus's questions, so a read or change raises an alert. **Built 2026-12-29 (draft): `vela-watch`** | 12, 15 |
| **Web log forwarding** (ep-10 to vela-01) | Sends the practice store's web logs to Vela | 11, 15 |
| **Vela detections from a search, and an anomaly threshold** | Saves a search or a rate threshold as a detection. **Built 2026-12-29 (draft): the Hunt view (Event stream search, Saved detections) and Event rate** | 7, 15 |
| **Scoreboard** (detection coverage per team) | Keeps a score and the detection coverage per team for red vs blue. **Built 2026-12-29 (draft): the Red vs blue view** | 16 |
