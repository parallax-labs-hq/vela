# Lab 2.3b: Addresses for everyone

> **Archived 2026-12-15: review material.** Now part of [Project 5: Office upgrade](../project-05-office-upgrade.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The office is adding a printer, two laptops and a new server. Someone
has to decide which devices get a fixed address and which get one
handed out automatically, then set both up and make sure no two
devices ever end up with the same address. That's your team.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 3
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Where does your phone get its address when it joins a Wi-Fi network?
2. Why might a printer need an address that never changes?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. When should a device get a static address, and when a dynamic one from DHCP?
2. How do you set up each kind, and verify it?
3. What happens when two devices have the same address, and how do you prevent it?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it; Part 1. Watch DHCP hand out an address |
| 2 | Part 2. Static by hand, and a conflict on purpose |
| 3 | Part 3. The office address plan; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| rsw-01 | **The DHCP server** (pool .200 to .254) | 10.44.0.1 |
| ep-03 | **The device you switch** between DHCP and static (sw-01 ether4) | changes |
| ep-02 | A device with a static address (sw-01 ether3) | 10.44.0.62 |
| ops-01 | **Your seat**: ssh, WinBox (read only), Wireshark | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-03 | In DHCP mode, as in Lab 2.1 **(vela-fault dhcp-no-answer)** |
| Access | The crew may change ep-03's address settings for this lab only |

At the end, set ep-03 back to its fixed address and run vela-check.

## What students learn

- **Dynamic addressing (DHCP)**: the device asks, the server offers a
  lease from a pool, with a mask, a gateway and an expiry time.
- **Static addressing**: set by hand, for devices others must always
  find (servers, printers, network gear).
- How to **configure both** and verify the address, mask and gateway.
- **Address conflicts**, and how a plan prevents them.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 2.3 |
| CompTIA Network+ (N10-009) | 3.4 |
| Cisco CCNA (200-301) | 1.10, 4.3 |

## Steps

### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.3). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - the four DHCP messages: discover, offer, request, acknowledge
  - a lease: the address, mask, gateway, DNS server and expiry it carries
  - static addresses: who needs them, and what goes wrong without them
  - address conflicts: what each device sees when two share an address
- **Practice together:** sort ten office devices into static or DHCP and
  give the reason for each.

### Part 1. Watch DHCP hand out an address

1. **Capture it.** On ep-03, start a capture of DHCP traffic:

```
sudo tcpdump -n -i eth0 port 67 or port 68
```

2. In a second ssh window, make ep-03 give up and ask again (range card
   has the exact commands for its network manager). Find all four DHCP
   messages in the capture. Which ones were broadcasts?
3. **Read the lease.** In WinBox, IP, DHCP Server, Leases: find ep-03's
   lease and its expiry. In IP, DHCP Server, Networks: find the gateway
   and DNS server the router hands out.

### Part 2. Static by hand, and a conflict on purpose

4. **Set a static address** on ep-03 by hand, with the settings on the
   range card (an unused address outside the pool, the mask, no
   gateway). Verify with:

```
ip -br addr
ip route
ping -c 4 10.44.0.1
```

5. **Make a conflict.** With range control watching, change ep-03's
   static address to ep-02's address, 10.44.0.62. From ops-01, ping
   10.44.0.62 and check which MAC answers:

```
ping -c 4 10.44.0.62
ip neigh show 10.44.0.62
```

   Run it a few times. What does ops-01 see? What would a user on ep-02
   notice?
6. **Detect it before it happens.** Put ep-03 back to its Part 4
   address. Before using any new address, test it first:

```
sudo arping -D -c 3 -I eth0 10.44.0.62
```

   What does arping report for a used address and for a free one?
7. **Back to DHCP.** Switch ep-03 back to DHCP and confirm it gets a
   lease again.

### Part 3. The office address plan

8. **Plan it.** For every device on the bench, plus the new printer, two
   laptops and the new server, decide static or DHCP. Give static
   devices addresses outside the pool, and write the reason for each.
9. **Swap and check.** The other crew checks your plan for overlaps,
   addresses inside the pool that are set by hand, and missing reasons.

## Evidence of learning

- The capture with all four DHCP messages marked.
- The conflict notes from step 5 and the arping results.
- The office address plan, after the other crew's check.

## Safety

- Only ep-03's address changes, and only while range control knows.
- Put every setting back before you leave.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which devices in your plan got static addresses, and what do they have in common?
2. What did you have to set by hand for the static address that DHCP handed out for you?
3. During the conflict, what did ops-01 see, and how does a plan prevent it?
4. In Lab 2.1, a device showed 169.254. Which of today's four DHCP messages never arrived?
5. The router hands out a gateway in every lease. When would a device need one, and when wouldn't it?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| vela-fault dhcp-no-answer | Puts ep-03 on DHCP for the lab and back | built 2026-12-15 (not yet run on gear) |
| lab-read user | Read-only RouterOS sign-in | **to build** |
| arping | Duplicate address test (iputils-arping) | check it's on the endpoints |

## Open questions for parallax

None yet.
