# Project 11: Branch office

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-11-branch-office.md).

**Glitch & Grind**, the gaming café in [Kestrel Bay](../kestrel-bay.md), has opened a second café,
**Glitch & Grind Eastside**, connected to the first over two
**Kestrel Fiber** links. Your Tidewire crew makes the sites reach each other, proves which path
traffic takes, breaks the main link on purpose and measures the outage,
then makes it better: NAT, dynamic routing, IPv6 beside IPv4, a restore
drill against the clock and an alert that fires before users call.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 10 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What does a router use to decide where to send a packet?
2. If the router died right now, how long would it take to get the network back?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How do routers choose a path with static routes, dynamic routing and NAT, and why must routes exist both ways?
2. How long is a site cut off when a link fails, and what makes recovery faster?
3. How does IPv6 write addresses, and which reliability changes would you fund first?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [Paths and failures](#phase-1-paths-and-failures) | Topic 4.4 | 6 |
| 2. [Built to last](#phase-2-built-to-last) | Topic 4.6 | 4 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: NAT, routing tables, metrics, traceroute |
| 2 | Phase 1: Part 1. Make the sites reach each other |
| 3 | Phase 1: Part 2. Break it and measure |
| 4 | Phase 1: Part 3. Translate the branch (NAT) |
| 5 | Phase 1: Part 4. Let the routers choose (dynamic routing) |
| 6 | Phase 1: Phase check: the mission questions so far, and practice questions |
| 7 | Phase 2: Part 0. Learn it; Part 1. IPv6 beside IPv4 |
| 8 | Phase 2: Part 2. The restore drill; Part 3. An alert before the call |
| 9 | Phase 2: Part 4. The reliability and growth plan |
| 10 | Phase 2: Part 5. Crews review each other's plans |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.1, 4.4, 4.6 |
| CompTIA Network+ (N10-009) | 2.1, 3.3, 1.7, 3.2 |
| Cisco CCNA (200-301) | 3.1, 3.3, 1.8, 1.9 |
| AP CS Principles | 4.2 |
| AI Education | NET-6 |

## Phase 1: Paths and failures

Glitch & Grind has opened a **branch**, Glitch & Grind Eastside. Its router connects to
the first café over two links: a main link and a backup. Your team makes
the two sites reach each other, proves which path traffic takes, then
**breaks the main link on purpose** and measures how long the branch is
cut off before the backup takes over. Then you recommend how to make it
better.

### Devices

| Device | Job in this phase | Network | Address |
|---|---|---|---|
| rsw-01 | **Headquarters router** | HQ, both links | 10.44.0.1; link A 10.44.254.1; link B 10.44.254.5 |
| rtr-02 | **Branch router** (today a MikroTik hEX S) | branch, both links | 10.44.10.1; link A 10.44.254.2; link B 10.44.254.6 |
| ep-01 | HQ computer (sw-01 ether3) | HQ | 10.44.0.61, gateway 10.44.0.1 |
| ep-03 | Branch computer (rtr-02 ether3) | branch | 10.44.10.63, gateway 10.44.10.1 |
| sen-N1, vela-01 | Watch link A (the sensor's mirror port copies it) | HQ | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: WinBox, ssh, Vela | HQ | 10.44.0.91 |

#### Links

| Link | From | To | Subnet |
|---|---|---|---|
| A, the main link | rsw-01 ether6 | rtr-02 ether1 | 10.44.254.0/30 |
| B, the backup link | rsw-01 ether4 | rtr-02 ether2 | 10.44.254.4/30 |

A /30 holds exactly two usable addresses: one for each router.

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode |
| rtr-02 | Provisioned as the branch router: name, 10.44.10.1 on its LAN ports, link addresses on ether1 and ether2, no routes ([Provision rtr-02](../../setup/provision-rtr-02.md)) |
| Cabling | ap-01 unplugged from rsw-01 ether6 and ep-01 moved to sw-01 ether3 for this lab; links A and B and ep-03 cabled as above |
| rsw-01 | The lab profile (rsw-lab net-4-4) takes ether6 and ether4 out of the bridge and gives them the link addresses; the mirror stays on ether6 (link A) |
| Endpoints | ep-01 given its gateway, ep-03 moved to the branch subnet **(vela-zone)** |
| Saved settings | rsw-01 and rtr-02 each have a saved copy of their provisioned settings |

At the end, run the profile's reset, restore both routers, move ep-01 and
ep-03 back to zone 0, re-cable ap-01 and ep-01, and run every check
script to READY.

### What you learn

- **Routing**: a router forwards a packet by looking up its destination
  in the **routing table**; with no matching route, the packet is
  dropped.
- **Both directions**: a reply needs a route back.
- **Static routes and distance**: two routes to the same place, the
  lower distance wins; the other waits.
- **Failure detection**: a router only moves to the backup when it knows
  the main path is down (check-gateway).
- **Reliability**: redundancy, the time to recover, and what a design
  for growth adds (dynamic routing, more links).

### Steps

#### Part 0. Learn it

Open Unit 4 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-4/) (topic 4.4). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - NAT: how many private addresses share one public one, and what the translation table keeps
  - Routing tables: connected, static and learned routes, and the default route
  - Hops: gateways and ISP routers between you and a website, and final delivery
  - Static routes and dynamic routing protocols, and how metrics pick a path
  - traceroute and tracepath: counting hops and finding delays and failures
- **Practice together:**
  - Read a printed routing table from the range card and say where five packets go.
  - Read a printed traceroute and find the hop where the delay starts.
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. Make the sites reach each other

Until the routes exist, ops-01 can't reach rtr-02. Open rtr-02 from the
branch side instead: ssh from ep-03 to 10.44.10.1, or WinBox on a laptop
plugged into rtr-02 ether5 (connect by its MAC address).

1. **Read the tables first.** In WinBox on both routers, open IP,
   Routes. Write every route you see and why it's there (hint: a
   connected network appears on its own).
2. **Try it.** From ep-01, ping ep-03 (10.44.10.63). What happens? Use
   the routing table to explain.
3. **Add the main routes.** On rsw-01, a route to 10.44.10.0/24 through
   10.44.254.2 with distance 1. On rtr-02, a route to 10.44.0.0/24
   through 10.44.254.1 with distance 1. Ping again.
4. **Add the backup routes** through link B (10.44.254.6 on rsw-01,
   10.44.254.5 on rtr-02) with **distance 2**, and turn on **check
   gateway: ping** for the main routes. Which routes are active now? How
   can you tell in WinBox?
5. **Follow the path** from ep-01:

```
tracepath -n 10.44.10.63
```

   Which router addresses does it pass through? Confirm in Vela that
   the traffic crosses link A.

#### Part 2. Break it and measure

6. **Predict.** How long will the branch be cut off if link A fails?
   Write your guess and why.
7. **Start a timed ping** from ep-01 (one ping every 0.2 seconds, each
   line stamped with the time):

```
ping -D -i 0.2 10.44.10.63
```

8. **Pull link A's cable** at rsw-01 ether6. Watch the ping. When it
   recovers, stop it with Ctrl+C and count the lost replies (the summary
   line shows them). Lost replies times 0.2 is the outage in seconds.
9. **Check the new path**: rerun tracepath and look at both routing
   tables. In Vela, the sensor watches two ports here: link A (ether6)
   and the uplink to sw-01 (ether8). Which one still shows the traffic
   after the failure, and which went quiet?
10. **Put link A back.** Does traffic return to it? How long does that
    take?
11. **A quieter failure.** Range control now breaks link A in a way
    that leaves the cable connected and the link lights on, like a fault
    at a service provider. Run the timed ping again and measure. Why is
    this outage longer than the cable pull?
12. **Try one improvement**: change the check-gateway interval, or the
    route settings your team researches, and measure again. Log each
    change and its result.
13. **Write the reliability memo** for Rosa Vance, Glitch & Grind's owner: the design, the
    measured outage before and after your change, what failed and how
    it was detected, and your recommendations for reliability and
    growth (for example a dynamic routing protocol, a third site, more
    links, monitoring alerts).

#### Part 3. Translate the branch (NAT)

- **Hide the branch.** On rtr-02, add a masquerade rule for traffic
  leaving toward link A, so the branch looks like one address to
  headquarters (log it, Safe Mode on).
- **See the translation.** On ep-01, capture the branch's pings:

```
sudo tcpdump -n -i eth0 icmp
```

  Ping ep-01 from ep-03. Which source address arrives? Open rtr-02's
  connection tracking (IP, Firewall, Connections) and find the
  translation.
- **Explain** why a home router does this for every device in the house,
  and what can't reach in because of it. Remove the rule when done.

#### Part 4. Let the routers choose (dynamic routing)

- **Replace the static routes** with OSPF on both routers: one instance,
  the backbone area, both links and each site's network added. Range
  card has the field list. Remove the static routes you added in Part 1.
- **Watch them learn.** Show the learned routes in IP, Routes (marked as
  OSPF) and their cost.
- **Fail it again.** Repeat the timed ping and the quieter failure from
  Part 2. Compare the outages with the static design in a table.
- **Change a cost** so traffic prefers link B, and prove it with
  tracepath. Then put everything back (range card).

### Evidence of learning

- The routing tables before and after, with each route explained.
- The tracepath results for both paths.
- The outage measurements and the reliability memo.

Review version of this phase: [Paths and failures](archive/lab-4-4-paths-and-failures.md).

## Phase 2: Built to last

Rosa Vance and her managers ask two questions about the network's
future: "Will we run out of addresses?" and "What happens when
something breaks at the worst moment?" Your team turns on the next
version of addressing alongside the current one, rehearses rebuilding a
router from its backup against the clock, sets up an alert that fires
before users call, and writes the plan for growth, including the AI
service the school wants to add.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| rsw-01 | **The router**: adds IPv6 to the lab network | 10.44.0.1; 2001:db8:44::1 |
| ep-01, ep-02, ep-10 | Endpoints that pick up IPv6 addresses | 10.44.0.61, .62, .70 |
| rtr-02 | **The router you rebuild** in the restore drill | 10.44.10.1 |
| ops-01 | **Your seat**: WinBox, ssh, Wireshark, Vela | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), TEST mode |
| IPv6 | The lab profile (rsw-lab net-4-6) adds a documentation IPv6 network (2001:db8:44::/64) to rsw-01 with router advertisements on |
| rtr-02 | Its provisioned export saved on ops-01; unplugged from the bench |
| Access | The crew may reset and restore rtr-02, and add one Netwatch entry on rsw-01 |

At the end, reset the IPv6 profile, remove the Netwatch entry, check
rtr-02 against its export, and run the check scripts.

### What you learn

- **IPv6**: 128-bit addresses in eight groups of four hex digits
  (hextets), rules for shortening them, a huge address space, and
  simpler headers and routing.
- **Reliability and availability**: redundancy (backup power, backup
  links and devices), monitoring and alerting, security controls, and
  documented updates and patches.
- **Planning for an AI service** on a school network, in the cloud or
  local.

### Steps

#### Part 0. Learn it

Open Unit 4 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-4/) (topic 4.6). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - IPv6 hextets and the two shortening rules
  - why IPv4 ran out, and what IPv6's simpler header changes
  - redundancy: power, links, devices
  - monitoring and alerting, and documented updates
  - what a cloud AI and a local AI each need from a school network
- **Practice together:** shorten five IPv6 addresses from the range card
  and expand five shortened ones back to full length.

#### Part 1. IPv6 beside IPv4

1. **Look before.** On ep-01, list its addresses:

```
ip -br addr
```

   Which IPv6 address does it already have (starting with fe80)? What is
   it for?
2. **Range control turns on the lab IPv6 network.** Wait a minute and
   list again. Which new address appeared, and how did ep-01 get it
   without DHCP? (Look at IP, IPv6, ND on rsw-01 in WinBox.)
3. **Use it.** Ping ep-02's IPv6 address from ep-01:

```
ping -6 -c 4 <ep-02's 2001:db8:44 address>
```

4. **Compare the headers.** Capture an IPv4 ping and an IPv6 ping on
   ep-02 and open both in Wireshark. Count the fields in each header.
   Which IPv4 fields are gone in IPv6?
5. **Count it.** Write how many addresses one /64 network holds, as a
   power of two, and compare with all of IPv4.

#### Part 2. The restore drill

6. **Predict** how long it would take to rebuild rtr-02 from its backup.
7. **The drill.** One crew resets rtr-02 to a blank state (range card has
   the one-line reset); the other crew restores it from its saved export
   with a timer running. Verify it matches the export.
8. **Swap** and try to beat the time. What slowed you down? What would
   make it faster in a real outage (labels, a printed procedure, a
   spare unit)?

#### Part 3. An alert before the call

9. **Set up a watch** on rsw-01: a Netwatch entry that checks the store
   (10.44.0.70) every ten seconds and writes a log line when it goes
   down and comes back.
10. **Test it.** Range control stops the store for one minute. How long
    until your log line appeared? Would that have beaten a user's call?

#### Part 4. The reliability and growth plan

11. **Write the plan** for Glitch & Grind:
    - addressing: when and how to add IPv6 alongside IPv4
    - redundancy: which single failures your bench can't survive today,
      and the fix for each (a UPS, a second link, a spare router)
    - monitoring and alerting: what you'd watch and who gets told
    - updates and patches: how they're scheduled and recorded
    - the AI service: for a school adding an AI tutor for every
      student, the bandwidth, server and security needs of a cloud
      option and a local option, and your recommendation

#### Part 5. Crews review each other's plans

12. **Swap plans.** Each crew plays the leadership team: three questions
    and the one change they'd fund first. Authors answer in writing.

### Evidence of learning

- The IPv6 notes, header comparison and address count.
- The restore drill times and what slowed you down.
- The Netwatch log lines.
- The plan, with the other crew's questions and your answers.

Review version of this phase: [Built to last](archive/lab-4-6-built-to-last.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### Reliability memo

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Design | Missing | Lists the links | Both links, both routes, distances, check-gateway | Plus a diagram with every address |
| Measurement | No numbers | One outage, no method | Both outages before and after, with lost replies and interval | Plus repeated runs or a range |
| Detection | Missing | "The backup took over" | What failed, how the router knew, and why the two failures differ | Plus why Vela's view proves the path change |
| Recommendations | None or generic | One idea | Two or more, each tied to a measured weakness | Prioritized with cost and what it fixes for growth |

### Reliability and growth plan

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Addressing | Missing | "Add IPv6" | Dual stack beside IPv4, how devices get addresses, when | Plus prefix choice (documentation vs unique local vs provider) |
| Redundancy | Generic list | Names some single failures | Each single failure on the bench with a fix | Ranked by risk and cost, tied to the drill time |
| Monitoring and updates | Missing | One of the two | What's watched, who's told, how updates are scheduled and recorded | Plus how the alert was tested and its measured time |
| AI service | Missing | One option described | Cloud and local compared on bandwidth, server and security, with a pick | Numbers worked out for the school's size |
| Review | No answers | Short answers | Each question answered in writing | Plan changed because of the review, and says so |

## Safety

- Pull only the cable the step names. Unplug and plug at the router end.
- Safe Mode before every router change.
- IPv6 uses the documentation range in the closed lab only.
- Only rtr-02 is reset; rsw-01 gets one Netwatch entry and nothing else.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. Compare the outage with OSPF and with static routes. Which was shorter, and what were the routers doing during it?
2. With NAT, headquarters saw one address for the whole branch. What does that hide, and what does it break?
3. Write one of your IPv6 addresses in full and shortened, and explain how the device got it.
4. Which reliability change would you fund first, and what did your drill or alert prove about it?
5. Which tasks in this campaign do you think AI tools will take over first, and which will stay with people?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| [Provision rtr-02](../../setup/provision-rtr-02.md) | The branch router: name, branch subnet, link addresses, saved settings | built 2026-12-15 (not yet run on gear) |
| rsw-lab net-4-4 | Lab profile: link ports on rsw-01, and the reset | built (not yet run on gear) |
| vela-zone | Sets an endpoint's subnet and gateway, and puts it back | built 2026-12-15 (not yet run on gear) |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |
| rsw-lab net-4-6 | Adds and removes the lab IPv6 network on rsw-01 | built (not yet run on gear) |
| rtr-02 export | The saved provisioned settings | built ([Provision rtr-02](../../setup/provision-rtr-02.md)) |

## Open questions for parallax

1. **rtr-02.** The first hEX S as the branch router (the name rtr-01
   stays reserved for the router in a split router-and-switch build).
   OK, or another name?
2. **ap-01 off for the lab.** Link A uses ap-01's port because that port
   is mirrored. Fine to unplug ap-01 for this lab?
3. **IPv6 prefix.** The repo's data rules use 2001:db8::/32 for examples,
   so the lab uses 2001:db8:44::/64. A real private network would use a
   unique local prefix (fd00::/8 with a random part). Keep the
   documentation prefix for the lab?
