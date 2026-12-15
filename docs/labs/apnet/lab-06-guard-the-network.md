# Lab 6: Guard the network

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The office (the lab) has added a **guest network** for visitors: guest
Wi-Fi, and a guest port in the lobby. Right now a guest can reach
everything: the office computers, the store server, even the router's
settings. Today a "visitor" will try. Your team writes the firewall
rules that keep guests on their side, protects the router itself, and
watches the attempts fail in Vela.

Teams of 3 or 4, two class periods.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What does a firewall do, in one sentence?
2. Why do businesses give visitors a separate guest network instead of the office one?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Why does the order of firewall rules matter?
2. What does a firewall show you that a monitoring system like Vela doesn't, and the other way around?
3. How is guarding a whole network at the router different from guarding one device?

## Devices

| Device | Job in this lab | Network | Address |
|---|---|---|---|
| rsw-01 | **The office router**: your firewall goes here | both | 10.44.0.1 and 10.44.4.1 |
| ep-01 | An office computer | office | 10.44.0.61 |
| ep-10 | **The office server**: the web store guests are allowed to use (TCP 3000), and an internal site they are not (TCP 80) | office | 10.44.0.70 |
| ep-04 | **A guest laptop** on guest Wi-Fi (SSID vela-guest) | guest | 10.44.4.64 |
| sen-RT1 | **The "visitor"** on the lobby guest port (rsw-01 ether4), run by the administrator | guest | 10.44.4.48 |
| ap-01 | Office and guest Wi-Fi | office | 10.44.0.3 |
| sen-N1, vela-01 | Watch the guest port and the Wi-Fi | office | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: WinBox, Vela | office | 10.44.0.91 |

## Administrator: before class

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode, except: ep-01 moves to sw-01 ether3 and sen-RT1 plugs into rsw-01 ether4, the lobby guest port |
| Guest network | Added by the lab profile **(to build: rsw-lab net-06)**: guest subnet 10.44.4.0/24 on VLAN 40 with DHCP .200 to .254 and gateway 10.44.4.1; rsw-01 ether4 is the lobby guest port; ap-01 adds SSID vela-guest on VLAN 40; the sensor's mirror also covers ether4. No firewall rules yet |
| Moved devices | sen-RT1 (10.44.4.48) and ep-04 (10.44.4.64, joined to vela-guest) moved into the guest subnet with gateway 10.44.4.1 **(vela-zone)** |
| Visitor script | The instructor packet's "visitor" steps, run from sen-RT1 at the times the packet gives |
| Saved settings | rsw-01 and ap-01 each have a saved copy of their provisioned settings |
| Authorization | sen-RT1 runs only from adm-01's instructions, inside the closed lab ([classroom use](../../classroom-use.md)) |

At the end, restore rsw-01 and ap-01 from their saved settings, move
sen-RT1 and ep-04 back to zone 0, and run every check script to READY.

## What students learn

- **Threats to a shared network**: an untrusted device inside, scanning,
  password guessing, reaching a device's management page.
- **A firewall reads rules from the top** and stops at the first match;
  the last rule drops everything not allowed.
- **Three directions**: traffic to the router itself (input), traffic
  through the router between networks (forward), and replies to
  connections that are already allowed (established, related).
- **Detection and prevention work together**: the firewall blocks, Vela
  shows who tried.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 2.5, 2.6 |
| CompTIA Network+ (N10-009) | 4.1, 4.2, 4.3 |
| Cisco CCNA (200-301) | 5.1, 5.6 |
| AP Cybersecurity | 3.1.A |

## Steps

### Period 1. See the problem

1. **Map the two networks.** In WinBox on rsw-01, find the office and
   guest addresses (IP, Addresses) and the guest DHCP pool. Draw both
   networks and where rsw-01 sits between them.
2. **Test as a guest.** Sign in to ep-04 on vela-guest from ops-01
   (ssh 10.44.4.64; it works before the rules are on), then try:

| Try | Command on ep-04 | Should a guest reach it? |
|---|---|---|
| The web store | curl -s -o /dev/null -w "%{http_code}\n" http://10.44.0.70:3000 | Yes |
| The internal site | curl -s -o /dev/null -w "%{http_code}\n" http://10.44.0.70/ | No |
| An office computer | ping -c 3 10.44.0.61 | No |
| The router's settings | nc -zv 10.44.4.1 8291 | No |

   Record what happens today. A number like 200 means the page answered.
3. **The visitor arrives.** The administrator starts the visitor's first
   moves from sen-RT1. Watch Vela: what does the visitor try, against
   which addresses, and how severe are the alerts?
4. **Write the policy** as a table before you touch the router: from,
   to, service, allow or drop, why. Include the router itself.

### Period 2. Build the guard

5. **Build the rules on rsw-01** (IP, Firewall, Filter Rules), in this
   order, with **Safe Mode** on. Log each one.
   1. forward: accept established and related
   2. forward: accept guest to ep-10, TCP 3000
   3. forward: drop guest to anywhere else, and log it
   4. input: accept established and related
   5. input: accept management (TCP 8291 and 22) from ops-01 and adm-01
   6. input: accept DHCP and ping from the guest network
   7. input: drop everything else from the guest network, and log it
6. **Retest** the table from step 2. Every row must match the policy.
   If one doesn't, look for a rule that's in the wrong place.
7. **The visitor tries again.** Watch Vela and the router's log (Log in
   WinBox; your logged rules write there). What does each one show that
   the other doesn't?
8. **Write the guard report**: the policy table, the rules in order, the
   before-and-after test table, what the visitor tried and what stopped
   it, and one risk your rules don't cover.

## Evidence of learning

- The policy table and the rules as built, in order.
- The before-and-after test table.
- The guard report, with Vela and router log evidence.

## Safety

- Turn on Safe Mode before every rule. Rule 5 keeps your own access:
  build it before rule 7.
- Only the administrator runs sen-RT1.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Rule order mattered. Describe one way your rules could have been in
   the right list but the wrong order, and what would have happened.
2. The firewall blocked the visitor and Vela showed what was tried.
   Why does an organization want both, instead of only blocking?
3. In Lab 2 you protected one device with a host firewall. Today you
   protected a whole network at the router. Give one threat each one
   stops that the other can't.
4. The guest network was one group with its own subnet. Think of three
   other groups in a real business that shouldn't share a network.
   How would you keep all of them apart?
5. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| rsw-lab net-06 | Lab profile: adds the guest VLAN, subnet, DHCP, lobby port, guest SSID and the mirror for this lab; the reset removes them | **to build** |
| vela-zone | Moves a provisioned device to another lab subnet and back | built 2026-12-15 (not yet run on gear) |
| Provision ops-01 | The team seat | **to build** |

## Open questions for parallax

1. **Guest SSID approval.** A second SSID (vela-guest) needs school IT's
   approval like vela-lab. Or run this lab with the lobby port only.
