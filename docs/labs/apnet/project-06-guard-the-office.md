# Project 6: Guard the office

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-06-guard-the-office.md).

Someone set the café's **Glowly** smart lights to "admin / admin". Mr. Gary Pendergast, a Kestrel Bay High teacher and Glitch & Grind regular, swears it wasn't him. It was him. At **Glitch & Grind**, the
gaming café in [Kestrel Bay](../kestrel-bay.md), gamers, smart devices and staff all share one
network, and the router has never been touched since the day it was installed.
Rosa Vance, the café's owner, calls Tidewire.
Your Tidewire crew audits a home-style router the way an attacker would, shows
how one weak device can reach another, closes the gaps, and then builds a
guarded guest network on the real office router and tests the other
crew's guard.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 9 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Why would a smart light bulb on the same Wi-Fi as a laptop be a risk?
2. What does a firewall do, in your own words?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What harm can default settings, old firmware and untrusted devices do, and how does an attacker move from one device to another?
2. How do firewall rules and segments create zones, and how do you group devices into them?
3. How do you prove a guard works, and find what it misses?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [Find the weak spots](#phase-1-find-the-weak-spots) | Topic 2.5 | 4 |
| 2. [Guard the network](#phase-2-guard-the-network) | Topic 2.6 | 5 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: SOHO vulnerabilities and controls |
| 2 | Phase 1: Part 1. The audit |
| 3 | Phase 1: Part 2. One weak device reaches another; Part 3. Close the gaps |
| 4 | Phase 1: Part 4. Crews swap and re-audit |
| 5 | Phase 2: Part 0. Learn it: firewalls, zones and grouping devices |
| 6 | Phase 2: Part 1. See the problem |
| 7 | Phase 2: Part 2. Build the guard |
| 8 | Phase 2: Part 3. Group the devices, then test each other's guard |
| 9 | Phase 2: Phase check: the mission questions so far, and practice questions |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 2.5, 2.6 |
| CompTIA Network+ (N10-009) | 4.1, 4.3, 4.2 |
| Cisco CCNA (200-301) | 5.1, 5.7, 5.6 |
| AI Education | NET-3 |
| AP Cybersecurity | 3.1.A |

## Phase 1: Find the weak spots

A family business runs on an ordinary home router: the one the Internet
company handed over years ago, never touched since. A smart device and
visitors' phones share the same network as the work computer. Your team
audits the router the way an attacker would look at it, shows how one
weak device can reach another, then closes every gap you found and
proves it.

### Devices

All of this lab runs on the **practice router's own network**. Nothing
here touches the bench or the school network.

| Device | Job in this phase | Address |
|---|---|---|
| Practice router | **The family's router**: any spare home Wi-Fi router, factory reset | its default |
| ep-03 | **The work computer**, cabled to the practice router (moved from sw-01 for this lab) | from the practice router |
| ep-04 | **The smart device, then the visitor's phone**, on the practice router's Wi-Fi | from the practice router |
| A crew laptop or ops-01 | The auditor's computer, cabled to the practice router | from the practice router |

### Range control: before you start

| Item | Ready when |
|---|---|
| Practice router | Factory reset, default admin login, WPS on, its default Wi-Fi name and password; not connected to any other network |
| ep-03 | Moved from sw-01 ether4 to the practice router; set to DHCP **(vela-fault dhcp-no-answer)** |
| ep-04 | Forgotten from vela-lab, ready to join the practice router |

At the end, factory reset the practice router, move ep-03 back to
sw-01 ether4 with its fixed address, rejoin ep-04 to vela-lab, and run
vela-check on both.

### What you learn

- **Impacts** of SOHO weak spots: unauthorized changes through default
  credentials and settings; data loss or malware from outdated firmware
  or untrusted devices; lateral movement through insecure smart (IoT)
  or guest devices.
- **Controls**: change default credentials, use WPA2 or WPA3, turn off
  WPS, update firmware, isolate IoT devices, add a separate guest
  network.

### Steps

#### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.5). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - default credentials and settings, and why attackers try them first
  - firmware: what an update fixes and why routers are rarely updated
  - WPS: what it was for and why it's a weak spot
  - IoT and guest devices, and lateral movement
  - the guest network: what it isolates
- **Practice together:** for each weak spot, write who could exploit it:
  someone in the house, a neighbor in Wi-Fi range, or anyone on the
  Internet.

#### Part 1. The audit

1. **Sign in like an attacker.** On the auditor's computer, open the
   router's page. Use the login printed on its label or in the maker's
   manual. Write how long it took.
2. **Fill in the audit sheet** ([range pack](range-pack/project-06-guard-the-office.md)) from the router's
   pages: admin password changed? Wi-Fi security type? WPS on? Remote
   management on? UPnP on? Guest network? Firmware version and date?
3. **Firmware.** Look up the maker's newest firmware for this model on
   the maker's own support site, from a school computer (the lab has no
   Internet). How old is the router's version? Find one fix in the
   newer version's release notes.
4. **List the devices.** From the router's client list, which devices
   are connected, and could you tell what each one is from its name?

#### Part 2. One weak device reaches another

5. **The smart device.** Join ep-04 to the router's Wi-Fi with the
   default password. Pretend it's a cheap smart plug that nobody
   updates.
6. **Can it reach the work computer?** From ep-04, find ep-03's address
   in the router's client list, then test which services answer:

```
ping -c 3 <ep-03's address>
nc -zv <ep-03's address> 22
```

   Anything a smart device can reach, an attacker who takes over that
   device can reach too. Write what ep-04 could reach.

#### Part 3. Close the gaps

7. **Fix every finding** from the audit and log each change:

| Setting | Value |
|---|---|
| Admin password | A new, long passphrase (range card only) |
| Wireless security | WPA3-Personal, or WPA2-Personal (AES) if WPA3 isn't offered |
| Wi-Fi name and passphrase | A unique name that doesn't name the family or the model; a passphrase of 16 characters or more |
| WPS | Off |
| Remote management and UPnP | Off |
| Guest network | On, with "isolate guests" or "allow guests to see each other and access my local network" set to isolate |
| Firmware | Note the update you would install (the lab doesn't load firmware) |

8. **Move the smart device** (ep-04) to the guest network. Repeat step 6.
   What answers now?
9. **Verify the rest:** the old admin login fails, the old Wi-Fi
   password fails, WPS is off on the router's page.

#### Part 4. Crews swap and re-audit

10. **Swap.** Range control resets the router for the other crew, who
    repeats Parts 1 to 3. Then each crew audits the other crew's
    finished router with a fresh audit sheet. Anything missed goes on
    the sheet with how to fix it.
11. **Write the family's one-page report**: what was wrong, what you
    changed, what to do every six months.

### Evidence of learning

- Both audit sheets (before and after), and the swap audit.
- The ep-04 reachability notes, before and after the guest network.
- The family's report.

Review version of this phase: [Find the weak spots](archive/lab-2-5-find-the-weak-spots.md).

## Phase 2: Guard the network

Glitch & Grind (the lab) has added a **guest network** for gamers and visitors: guest
Wi-Fi, and a guest port by the counter. Right now a guest can reach
everything: the office computers, the G&G Shop server, even the router's
settings. Today a "visitor" will try. Your team writes the firewall
rules that keep guests on their side, protects the router itself, and
watches the attempts fail in Vela.

### Devices

| Device | Job in this phase | Network | Address |
|---|---|---|---|
| rsw-01 | **The office router**: your firewall goes here | both | 10.44.0.1 and 10.44.4.1 |
| ep-01 | An office computer | office | 10.44.0.61 |
| ep-10 | **The office server**: the web store guests are allowed to use (TCP 3000), and an internal site they are not (TCP 80) | office | 10.44.0.70 |
| ep-04 | **A guest laptop** on guest Wi-Fi (SSID vela-guest) | guest | 10.44.4.64 |
| sen-RT1 | **The "visitor"** on the lobby guest port (rsw-01 ether4), run by range control | guest | 10.44.4.48 |
| ap-01 | Office and guest Wi-Fi | office | 10.44.0.3 |
| sen-N1, vela-01 | Watch the guest port and the Wi-Fi | office | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: WinBox, Vela | office | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode, except: ep-01 moves to sw-01 ether3 and sen-RT1 plugs into rsw-01 ether4, the lobby guest port |
| Guest network | Added by the lab profile (rsw-lab net-2-6): guest subnet 10.44.4.0/24 on VLAN 40 with DHCP .200 to .254 and gateway 10.44.4.1; rsw-01 ether4 is the lobby guest port; ap-01 adds SSID vela-guest on VLAN 40; the sensor's mirror also covers ether4. No firewall rules yet |
| Moved devices | sen-RT1 (10.44.4.48) and ep-04 (10.44.4.64, joined to vela-guest) moved into the guest subnet with gateway 10.44.4.1 **(vela-zone)** |
| Visitor script | The instructor packet's "visitor" steps, run from sen-RT1 at the times the packet gives |
| Saved settings | rsw-01 and ap-01 each have a saved copy of their provisioned settings |
| Authorization | sen-RT1 runs only from adm-01's instructions, inside the closed lab ([classroom use](../../classroom-use.md)) |

At the end, restore rsw-01 and ap-01 from their saved settings, move
sen-RT1 and ep-04 back to zone 0, and run every check script to READY.

### What you learn

- **Threats to a shared network**: an untrusted device inside, scanning,
  password guessing, reaching a device's management page.
- **A firewall reads rules from the top** and stops at the first match;
  the last rule drops everything not allowed.
- **Three directions**: traffic to the router itself (input), traffic
  through the router between networks (forward), and replies to
  connections that are already allowed (established, related).
- **Detection and prevention work together**: the firewall blocks, Vela
  shows who tried.

### Steps

#### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.6). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - A firewall rule: source, destination, port, protocol and action
  - Security zones and lateral movement: why one breached device shouldn't reach everything
  - Grouping devices by role, risk, performance needs and type of user
  - A guest network: what guests get (the Internet) and what they don't (everything else)
- **Practice together:**
  - Write three rules in plain words for a home with a guest network, then in the router's terms (source, destination, port, action).
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. See the problem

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
3. **The visitor arrives.** Range control starts the visitor's first
   moves from sen-RT1. Watch Vela: what does the visitor try, against
   which addresses, and how severe are the alerts?
4. **Write the policy** as a table before you touch the router: from,
   to, service, allow or drop, why. Include the router itself.

#### Part 2. Build the guard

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

#### Part 3. Group the devices, then test each other's guard

- **Group them.** Put every bench device, plus this home list, into
  segments, and give the reason for each (role, risk, performance or
  user): a work laptop, a game console, a smart TV, a thermostat, a
  doorbell camera, a visitor's phone, a home file server.
- **Test the other crew's guard.** Crew B sits at the lobby port (ep-01
  on rsw-01 ether4) and tries to reach the main network's services with
  the everyday tools from Part 1 (ping, curl and nc only). Crew A watches
  in Vela and in the firewall counters, and closes anything that
  answers. Then swap.
- Evidence: the grouping table, and each crew's list of what got through
  and the rule that stopped it.

### Evidence of learning

- The policy table and the rules as built, in order.
- The before-and-after test table.
- The guard report, with Vela and router log evidence.

Review version of this phase: [Guard the network](archive/lab-2-6-guard-the-network.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### The family's report

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| What was wrong | A list of settings | Findings with some impacts | Every finding with what it could lead to | Plus who could exploit each (house, neighbor, Internet) |
| What changed | Missing | Some changes | Every change, and proof it works | Plus the lateral movement test before and after |
| Maintenance | Missing | "Check it sometimes" | A six-month checklist | Checklist with how to do each item and why |
| For the family | Jargon | Partly clear | A non-expert can follow it | Plus what the swap audit caught and how it was fixed |

### The guard report

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Policy | Missing | Rules with no policy | Policy table before building, including the router | Plus why each row exists |
| Rules | Wrong order or missing default drop | Works, order not explained | Rules in order, logged, match the policy | Explains first-match and the default-rule placement problem |
| Proof | None | After test only | Before and after table, every row matches | Plus Vela and log evidence for each visitor move |
| What it misses | Missing | "Nothing" | One real risk not covered | A risk plus the rule or control that would cover it |

## Safety

- The practice router never connects to the bench, the school network or
  the Internet.
- Only the practice router's own devices are tested, with ping and nc.
- Turn on Safe Mode before every rule. Rule 5 keeps your own access:
  build it before rule 7.
- Only range control runs sen-RT1.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. Describe how the smart device could reach the work computer before your fixes, and what stopped it after.
2. Which control was the hardest to prove, and what was your proof?
3. How did you group the devices, and what reason decided the hardest one?
4. What got through the other crew's guard, and what does that say about testing your own rules?
5. The guest network kept one group away from another. What if a building has six groups that must stay apart on the same switches?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| Practice router | Any spare home Wi-Fi router with a guest network | have |
| vela-fault dhcp-no-answer | Puts ep-03 on DHCP for the lab and back | built 2026-12-15 (not yet run on gear) |
| Range pack | Audit sheet | drafted 2026-12-18: [range pack](range-pack/project-06-guard-the-office.md) |
| rsw-lab net-2-6 | Lab profile: adds the guest VLAN, subnet, DHCP, lobby port, guest SSID and the mirror for this lab; the reset removes them | built (not yet run on gear) |
| vela-zone | Moves a provisioned device to another lab subnet and back | built 2026-12-15 (not yet run on gear) |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **Practice router models.** Labs work best if every team's practice
   router has a guest network with isolation. Do your spare routers all
   have one?
2. **Guest SSID approval.** A second SSID (vela-guest) needs school IT's
   approval like vela-lab. Or run this lab with the lobby port only.
