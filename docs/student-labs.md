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
| 1. The sluggish endpoint | 1 · Scenario 1A | Find and fix what makes ep-01 slow, with evidence | ep-01, rsw-01, vela-01, ops-01 | to write |
| 2. Lock down the endpoint | 1 | Find what ep-01 exposes, close it, prove it with a requested scan | ep-01, rsw-01, sen-N1, vela-01, ops-01, sen-RT1 | to write |
| 3. Map the shared network | 2 | Discover and document every device from the router's own tables | the reference station, ap-01, ep-04 | to write |
| 4. Computer lab disconnected | 2 · Scenario 2A | Restore a lab with planted faults and write the incident report | the reference station, ap-01, ep-02, ep-04 | to write |
| 5. Upgrade the Wi-Fi | 2 | Survey, tune and measure the lab Wi-Fi; add a guest network | ap-01, ep-04, ep-10 | to write |
| 6. Guard the network | 2 | Filter traffic and protect the router; watch attempts fail in Vela | rsw-01, ep-01, ep-10, sen-RT1, vela-01 | to write |
| 7. Plan and segment | 3 | Split the lab into VLANs and subnets with a router between them | rsw-01, sw-01, endpoints, vela-01 | to write |
| 8. Filter between zones | 3 | Ordered rules between zones; find a rule-order bug | rsw-01, sw-01, endpoints, ep-10 | to write |
| 9. Read the wire | 4 | Follow real protocols through the layers with capture and the CLI | sen-N1, vela-01, ep-01, ep-10, ops-01 | to write |
| 10. Paths and failures | 4 | Route between two sites, break a link, measure recovery | rsw-01, a second router, endpoints | to write |
| 11. Store downtime, live | 4 · Scenario 4A | Investigate a live incident on the store server as the SOC | the full station, ep-10, sen-RT1 | to write |
| **12. Game Day network** | 3 · Scenario 3A (capstone) | Plan, build and run an event network that uses every box | every box | [draft](labs/apnet/lab-12-game-day-network.md) |
