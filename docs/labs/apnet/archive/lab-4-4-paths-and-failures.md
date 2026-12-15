# Lab 4.4: Paths and failures

> **Archived 2026-12-15: review material.** Now part of [Project 11: Branch office](../project-11-branch-office.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The organization has opened a **branch office**. Its router connects to
headquarters over two links: a main link and a backup. Your team makes
the two sites reach each other, proves which path traffic takes, then
**breaks the main link on purpose** and measures how long the branch is
cut off before the backup takes over. Then you recommend how to make it
better.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 6 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What does a router use to decide where to send a packet?
2. What does "redundant" mean for a network, and why pay for it?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How does a router decide which path a packet takes, and why must routes exist in both directions?
2. How long is the branch cut off when the main link fails, and why that long?
3. Which services can live with that outage, and which can't?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: NAT, routing tables, metrics, traceroute |
| 2 | Part 1. Make the sites reach each other |
| 3 | Part 2. Break it and measure |
| 4 | Part 3. Translate the branch (NAT) |
| 5 | Part 4. Let the routers choose (dynamic routing) |
| 6 | Debrief, then the unit's practice questions |

## Devices

| Device | Job in this lab | Network | Address |
|---|---|---|---|
| rsw-01 | **Headquarters router** | HQ, both links | 10.44.0.1; link A 10.44.254.1; link B 10.44.254.5 |
| rtr-02 | **Branch router** (today a MikroTik hEX S) | branch, both links | 10.44.10.1; link A 10.44.254.2; link B 10.44.254.6 |
| ep-01 | HQ computer (sw-01 ether3) | HQ | 10.44.0.61, gateway 10.44.0.1 |
| ep-03 | Branch computer (rtr-02 ether3) | branch | 10.44.10.63, gateway 10.44.10.1 |
| sen-N1, vela-01 | Watch link A (the sensor's mirror port copies it) | HQ | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: WinBox, ssh, Vela | HQ | 10.44.0.91 |

### Links

| Link | From | To | Subnet |
|---|---|---|---|
| A, the main link | rsw-01 ether6 | rtr-02 ether1 | 10.44.254.0/30 |
| B, the backup link | rsw-01 ether4 | rtr-02 ether2 | 10.44.254.4/30 |

A /30 holds exactly two usable addresses: one for each router.

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench) runs in LIVE mode |
| rtr-02 | Provisioned as the branch router: name, 10.44.10.1 on its LAN ports, link addresses on ether1 and ether2, no routes ([Provision rtr-02](../../../setup/provision-rtr-02.md)) |
| Cabling | ap-01 unplugged from rsw-01 ether6 and ep-01 moved to sw-01 ether3 for this lab; links A and B and ep-03 cabled as above |
| rsw-01 | The lab profile takes ether6 and ether4 out of the bridge and gives them the link addresses; the mirror stays on ether6 (link A) **(to build: rsw-lab net-4-4)** |
| Endpoints | ep-01 given its gateway, ep-03 moved to the branch subnet **(vela-zone)** |
| Saved settings | rsw-01 and rtr-02 each have a saved copy of their provisioned settings |

At the end, run the profile's reset, restore both routers, move ep-01 and
ep-03 back to zone 0, re-cable ap-01 and ep-01, and run every check
script to READY.

## What students learn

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

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.1, 4.4, 4.6 |
| CompTIA Network+ (N10-009) | 2.1, 3.3 |
| Cisco CCNA (200-301) | 3.1, 3.3 |
| AP Computer Science Principles | 4.2 |

## Steps

### Part 0. Learn it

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

### Part 1. Make the sites reach each other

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

### Part 2. Break it and measure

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
13. **Write the reliability memo** for the organization: the design, the
    measured outage before and after your change, what failed and how
    it was detected, and your recommendations for reliability and
    growth (for example a dynamic routing protocol, a third site, more
    links, monitoring alerts).

### Part 3. Translate the branch (NAT)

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

### Part 4. Let the routers choose (dynamic routing)

- **Replace the static routes** with OSPF on both routers: one instance,
  the backbone area, both links and each site's network added. Range
  card has the field list. Remove the static routes you added in Part 1.
- **Watch them learn.** Show the learned routes in IP, Routes (marked as
  OSPF) and their cost.
- **Fail it again.** Repeat the timed ping and the quieter failure from
  Part 2. Compare the outages with the static design in a table.
- **Change a cost** so traffic prefers link B, and prove it with
  tracepath. Then put everything back (range card).

## Evidence of learning

- The routing tables before and after, with each route explained.
- The tracepath results for both paths.
- The outage measurements and the reliability memo.

## Safety

- Pull only the cable the step names. Unplug and plug at the router end.
- Safe Mode before every router change.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. ep-01 could ping its own router but not ep-03 until you added a
   route. Explain why, using the routing table.
2. Why did both routers need a route? What would ep-03's reply have
   done without one?
3. Your measured outage was some number of seconds. For which services
   in a real organization would that be fine, and for which would it be
   a disaster?
4. When link A failed, one of the sensor's watched ports went quiet
   while the traffic kept flowing. What does that teach you about where
   sensors sit? How would you watch both links?
5. Today you broke something on purpose and measured it. When a real
   outage hits, the cause is unknown and someone may have caused it
   deliberately. What evidence would you want to have been collecting
   all along?
6. Compare the outage with OSPF and with static routes. Which was shorter, and what were the routers doing during it?
7. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| [Provision rtr-02](../../../setup/provision-rtr-02.md) | The branch router: name, branch subnet, link addresses, saved settings | built 2026-12-15 (not yet run on gear) |
| rsw-lab net-4-4 | Lab profile: link ports on rsw-01, and the reset | **to build** |
| vela-zone | Sets an endpoint's subnet and gateway, and puts it back | built 2026-12-15 (not yet run on gear) |
| [Provision ops-01](../../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **rtr-02.** The first hEX S as the branch router (the name rtr-01
   stays reserved for the router in a split router-and-switch build).
   OK, or another name?
2. **ap-01 off for the lab.** Link A uses ap-01's port because that port
   is mirrored. Fine to unplug ap-01 for this lab?
