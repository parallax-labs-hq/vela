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

> **Status: DRAFT (2026-12-15).** Hands-on labs for the AP Networking
> course, built on the College Board's four unit scenarios but done on
> the lab gear instead of on paper. Numbered within the course. Lab 12,
> the capstone, was written first so the full box list is visible while
> devices are provisioned. Every lab starts from provisioned devices and
> ends by putting them back.

| Lab | Unit and scenario | What students do | Boxes | Status |
|---|---|---|---|---|
| 1. The sluggish endpoint | 1 · Scenario 1A | Find and fix what makes ep-01 slow, with evidence | ep-01, rsw-01, vela-01, ops-01 | [draft](labs/apnet/lab-01-sluggish-endpoint.md) |
| 2. Lock down the endpoint | 1 | Find what ep-01 exposes, close it, prove it with a requested scan | ep-01, rsw-01, sen-N1, vela-01, ops-01, sen-RT1 | [draft](labs/apnet/lab-02-lock-down-the-endpoint.md) |
| 3. Map the shared network | 2 | Discover and document every device from the router's own tables | the reference station, ap-01, ep-04 | [draft](labs/apnet/lab-03-map-the-shared-network.md) |
| 4. Computer lab disconnected | 2 · Scenario 2A | Restore a lab with planted faults and write the incident report | the reference station, ap-01, ep-02, ep-04 | [draft](labs/apnet/lab-04-computer-lab-disconnected.md) |
| 5. Upgrade the Wi-Fi | 2 | Survey, tune and measure the lab Wi-Fi; limit a heavy user | ap-01, ep-04, ep-10 | [draft](labs/apnet/lab-05-upgrade-the-wifi.md) |
| 6. Guard the network | 2 | Filter traffic and protect the router; watch attempts fail in Vela | rsw-01, ep-01, ep-10, sen-RT1, vela-01 | [draft](labs/apnet/lab-06-guard-the-network.md) |
| 7. Plan and segment | 3 | Split the lab into VLANs and subnets with a router between them | rsw-01, sw-01, endpoints, vela-01 | [draft](labs/apnet/lab-07-plan-and-segment.md) |
| 8. Filter between zones | 3 | Ordered rules between zones; find a rule-order bug | rsw-01, sw-01, endpoints, ep-10 | [draft](labs/apnet/lab-08-filter-between-zones.md) |
| 9. Read the wire | 4 | Follow real protocols through the layers with capture and the CLI | sen-N1, vela-01, ep-01, ep-10, ops-01 | [draft](labs/apnet/lab-09-read-the-wire.md) |
| 10. Paths and failures | 4 | Route between two sites, break a link, measure recovery | rsw-01, a second router, endpoints | [draft](labs/apnet/lab-10-paths-and-failures.md) |
| 11. Store downtime, live | 4 · Scenario 4A | Investigate a live incident on the store server as the SOC | the full station, ep-10, sen-RT1 | [draft](labs/apnet/lab-11-store-downtime-live.md) |
| **12. Game Day network** | 3 and 4 · Scenario 3A (capstone) | Plan, build and run an event network that uses every box | every box | [draft](labs/apnet/lab-12-game-day-network.md) |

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

The sensor copying ether8 as well as ether6 is a small addition to
rsw-01's provisioning (**to build**). Traffic between two devices on
sw-01 never crosses ether8, so the sensor can't see it: several labs use
that blind spot on purpose.

### What the AP Networking labs need that isn't built yet

| Item | Used by labs | What it is |
|---|---|---|
| Provision ops-01 | all | The team's engineering and analyst seat: Debian 13 with Xfce, WinBox, Brave, Wireshark, at 10.44.0.91 |
| Provision sw-01 | all | The bench's second switch at 10.44.0.2 (a MikroTik hEX S until a larger switch arrives) |
| Bench mirror | all | rsw-01 copies ether8 as well as ether6 to the sensor's capture port |
| Provision rtr-02 | 10 | The branch router (the other hEX S) |
| Lab tools add-on | 1, 5, 7, 12 | iperf3 on endpoints and an iperf3 server on ep-10 (TCP 5201); tcpdump on endpoints |
| vela-zone | 6, 7, 8, 10, 12 | Moves an endpoint to zone Z (10.44.Z.<its number>, gateway 10.44.Z.1) and back to zone 0 |
| vela-fault | 1, 2, 4 | Plants and clears named, harmless faults on an endpoint |
| rsw-fault | 4 | Plants named faults on rsw-01 or ap-01 |
| rsw-lab profiles | 6, 8, 10 | One RouterOS profile per lab that adds that lab's settings on top of provisioning, and a reset that removes them |
| lab-read user | 3 | A read-only RouterOS user on rsw-01 and ap-01 |
| Game Day kit | 12 | Match server, scoreboard and stream ingest on ep-10; player, stream and crowd clients on endpoints |
| Incident script | 11 | The store incident, run from sen-RT1 on a timeline |
| Instructor packets | all | Planted faults, injects, reference builds and answer notes: written, on the instructor site (sign-in only), instructor.parallax-labs.org/apnet/labs/ |

## AP Cybersecurity labs

> **Status: DRAFT (2026-12-15).** Seventeen hands-on labs for the AP
> Cybersecurity course, one per College Board unit scenario plus network
> attacks, web attacks and a red vs blue capstone. Each turns the
> scenario into work students do on the lab network. Numbered within the
> course. The full list, the device range they draw from and the tools
> still to build are on the [AP Cybersecurity labs](labs/apcyb/README.md)
> page.

| Lab | Unit and scenario | What students do | Status |
|---|---|---|---|
| [1. Phish in the queue](labs/apcyb/lab-01-phish-in-the-queue.md) | 1 · Scenario 1A | Triage reported messages and find who clicked | draft |
| [2. Who's guessing?](labs/apcyb/lab-02-whos-guessing.md) | 1 · Scenario 1B | Watch a password attack, then beat it | draft |
| [3. Twin networks](labs/apcyb/lab-03-twin-networks.md) | 1 · Scenario 1C | Spot an evil twin; HTTP vs HTTPS on it | draft |
| [4. Machine speed](labs/apcyb/lab-04-machine-speed.md) | 1 · Scenarios 1D, 1E | Triage an automated attack by hand and with AI | draft |
| [5. The drop box](labs/apcyb/lab-05-the-drop-box.md) | 2 · Scenario 2A | Walk the space; catch a rogue device | draft |
| [6. Scan before they do](labs/apcyb/lab-06-scan-before-they-do.md) | 3 · Scenario 3A | Authorized scan, rated findings | draft |
| [7. On the path](labs/apcyb/lab-07-on-the-path.md) | 3 · Topics 3.1, 3.5 | Catch and stop ARP poisoning | draft |
| [8. Three LANs, one hull](labs/apcyb/lab-08-three-lans-one-hull.md) | 3 · Scenario 3C | Build three VLANs and prove isolation | draft |
| [9. Two firewalls for the clinic](labs/apcyb/lab-09-two-firewalls.md) | 3 · Scenario 3A | Ordered rules on two firewalls, tested by red | draft |
| [10. Shelter Wi-Fi](labs/apcyb/lab-10-shelter-wifi.md) | 3 · Scenario 3B | Secure the AP; detect a noisy guest | draft |
| [11. The connected tractor](labs/apcyb/lab-11-connected-tractor.md) | 4 · Scenario 4A | Assess and harden an IoT controller | draft |
| [12. Lock the door](labs/apcyb/lab-12-lock-the-door.md) | 4 · Scenario 4B | Set sign-in policy; test online and offline | draft |
| [13. Read the logs](labs/apcyb/lab-13-read-the-logs.md) | 4 · Scenario 4C | Investigate a compromised machine | draft |
| [14. Need to know](labs/apcyb/lab-14-need-to-know.md) | 5 · Scenario 5A | Permissions, ACLs and a honeypot file | draft |
| [15. Sealed messages](labs/apcyb/lab-15-sealed-messages.md) | 5 · Scenario 5B | Keys, encryption, hashes and signatures | draft |
| [16. Clean the inputs](labs/apcyb/lab-16-clean-the-inputs.md) | 5 · Topics 5.1, 5.5, 5.6 | Web attacks, their logs, and the fix | draft |
| [17. Red vs Blue: Defend Snapgram](labs/apcyb/lab-17-red-vs-blue.md) | 6 · Capstone | Harden, defend and score detection | draft |
