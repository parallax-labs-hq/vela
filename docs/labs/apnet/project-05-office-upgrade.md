# Project 5: Office upgrade

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-05-office-upgrade.md).

Glitch & Grind, the gaming café in [Kestrel Bay](../kestrel-bay.md), is adding tables and staff, and
Ms. Zara Quill, a Foundry Tech High engineering teacher and the café's
other regular, has emailed Rosa a 40-page Wi-Fi plan for a 12-table café.
Your Tidewire crew's job is the plan that fits. The café wants an upgrade: better Wi-Fi, new
devices with addresses that never collide, and a media server so
everyone can share files from any room. Your team measures before it
spends, decides which devices get fixed addresses, asks an AI for a
design and finds what's wrong with it, then builds the media server for
real and proves it works from every room.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 13 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Is "more bars" the same as "faster"? Why or why not?
2. How do you decide whether an answer from an AI tool is right?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Which endpoints and which media (wired, Wi-Fi, fiber) fit each place and user, and what do your measurements say?
2. When should a device get a static address and when a dynamic one, and how do you prevent conflicts?
3. What makes a good prompt for a network design, what mistakes do AI designs make, and what does a reliable media server need?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [Upgrade the Wi-Fi](#phase-1-upgrade-the-wi-fi) | Topic 2.3 | 4 |
| 2. [Addresses for everyone](#phase-2-addresses-for-everyone) | Topic 2.3 | 3 |
| 3. [The media server](#phase-3-the-media-server) | Topic 2.4 | 6 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: bandwidth, signal, endpoints and media |
| 2 | Phase 1: Part 1. Measure |
| 3 | Phase 1: Part 2. Tune, add a feature, recommend |
| 4 | Phase 1: Part 3. Choose the endpoints and the media |
| 5 | Phase 2: Part 0. Learn it; Part 1. Watch DHCP hand out an address |
| 6 | Phase 2: Part 2. Static by hand, and a conflict on purpose |
| 7 | Phase 2: Part 3. The office address plan |
| 8 | Phase 3: Part 0. Learn it: prompts, design criteria, file sharing |
| 9 | Phase 3: Part 1. Prompt for a design |
| 10 | Phase 3: Part 2. Critique and fix the design |
| 11 | Phase 3: Part 3. Build the media server |
| 12 | Phase 3: Part 4. Verify from every room |
| 13 | Phase 3: Part 5. The other crew uses it from your guide |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 1.2, 2.3, 2.4 |
| CompTIA Network+ (N10-009) | 2.1, 2.3, 5.4, 3.4, 1.4 |
| Cisco CCNA (200-301) | 1.11, 1.10, 4.3 |
| AI Education | NET-2 |

## Phase 1: Upgrade the Wi-Fi

Users say the Wi-Fi is "fine near the door and useless at the back",
and one person's video upload makes everyone else crawl. Management will
pay for an upgrade, but only with numbers behind it. Your team measures
the Wi-Fi, tunes what can be tuned, adds one advanced feature that fixes
the "one user hogs it" problem, and writes an upgrade recommendation.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ap-01 | **The access point you tune** (SSID vela-lab) | 10.44.0.3 |
| ep-04 | **The Wi-Fi test client**: you carry it around the room | 10.44.0.64 |
| ep-10 | **Speed test server** (wired) | 10.44.0.70 |
| ep-01 | **The "heavy user"**: makes steady upload traffic when asked | 10.44.0.61 |
| rsw-01 | The router and switch: where the bandwidth limit goes | 10.44.0.1 |
| sen-N1, vela-01 | Watch the Wi-Fi traffic through the mirror port | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: WinBox, ssh, Vela | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode; ep-04 joined to vela-lab |
| Speed test | iperf3 server on ep-10 and the client on ep-01 and ep-04 (built into vela-setup) |
| Approved settings | School IT's approved channels and power for ap-01 are written on the board. Students change ap-01 only within that list |
| Saved settings | ap-01 and rsw-01 each have a saved copy of their provisioned settings |
| Room map | A floor plan of the room with 5 or 6 numbered test spots |
| ep-04 power | A USB-C power bank so ep-04 can move around the room |

At the end, restore ap-01 and rsw-01 from their saved settings and run
both check scripts to READY.

### What you learn

- **What limits Wi-Fi**: distance and walls (signal strength), the
  channel and its width, other networks on the same channel, and how
  many clients share the air.
- **Measure, change one thing, measure again.**
- **An advanced feature**: a bandwidth limit (a port rate limit) keeps
  one heavy user from starving everyone else.
- **Upgrade decisions** are a trade-off between performance, cost and
  what the building allows.

### Steps

#### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.3). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Bandwidth, throughput and latency: what each one measures
  - Signal strength and interference: bands (2.4, 5 and 6 GHz), channels, walls and distance
  - Endpoints for the job: computers, mobile devices, IoT, printers, VoIP phones, point-of-sale
  - Twisted pair (UTP and STP), coaxial and fiber: distance, speed, interference, cost
  - Wired or wireless: when each one is the better choice
- **Practice together:**
  - For each device on the bench, say whether it should be wired or Wi-Fi and why.
  - Look at the cables in the practice kit: find the category printed on the jacket and what it supports.
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. Measure

1. **Survey the air.** In WinBox on ap-01, open WiFi and run a **scan**
   on wifi1 for 30 seconds (clients drop briefly while it scans: warn
   the room). List the other networks you see: channel, signal. Which
   channels are busiest?
2. **Record ap-01's current settings**: band, channel, channel width,
   transmit power.
3. **Walk the room.** At each numbered spot, with ep-04:
   - in WinBox, ap-01's registration table: ep-04's **signal** (dBm)
     and **rates**
   - over ssh to ep-04: a 10-second speed test to the wired server

```
iperf3 -c 10.44.0.70 -t 10
```

   Mark signal and speed on the room map. Where does it fall off?
4. **The heavy user.** Leave ep-04 at a middle spot. Start a steady
   upload on ep-01:

```
iperf3 -c 10.44.0.70 -t 120
```

   While it runs, rerun ep-04's speed test and a ping to ep-10. Write
   down how much ep-04 lost. Find the heavy user in Vela's top talkers.

#### Part 2. Tune, add a feature, recommend

5. **Tune one setting at a time** (only within the approved list):
   channel, then channel width. After each change, rerun the test at
   your worst spot and your middle spot. Keep the best and log why.
6. **Add a bandwidth limit.** The heavy user and ep-04 share one path:
   ep-10's port. On rsw-01 in WinBox, open Switch, Port, select ep-01's
   port (ether4) and set an **ingress rate** your team chooses (for
   example 100M). The switch chip then drops ep-01's traffic above that
   rate, at full speed, without the router's processor. Rerun step 4.
   Did ep-04 get its speed back? What did the heavy user lose?
7. **Optional, with an approved AI tool:** ask for a Wi-Fi upgrade plan
   for a made-up room your size (no real names or addresses). Mark what
   you keep, change or reject based on your measurements.
8. **Write the upgrade recommendation** (one page): the heat map, the
   before-and-after numbers, the settings you kept, the rate limit, and what
   you would buy or change next (a second access point, its spot on the
   map, the channel plan) with the reason.

#### Part 3. Choose the endpoints and the media

- **Placement cards.** The [range pack](range-pack/project-05-office-upgrade.md) has six placement
  cards, for example: a register at the front counter, a camera across
  the parking lot, a printer by a motor-driven machine, a desk phone, a
  thermostat, a laptop cart. For each card, choose the endpoint and the
  connection (UTP, STP, coax, fiber or Wi-Fi) and give one reason from
  distance, speed, interference, installation or cost.
- **Defend one.** Crew A picks one of crew B's choices and argues for a
  different answer; crew B defends it. Then switch.
- **Tie it back** to your measurements: which bench device would you
  move from Wi-Fi to a cable, and what number from Part 1 supports it?

### Evidence of learning

- The room map with signal and speed at every spot.
- The change log with before-and-after numbers.
- The upgrade recommendation.

Review version of this phase: [Upgrade the Wi-Fi](archive/lab-2-3a-upgrade-the-wifi.md).

## Phase 2: Addresses for everyone

Glitch & Grind is adding a printer, two laptops and a new server. Someone
has to decide which devices get a fixed address and which get one
handed out automatically, then set both up and make sure no two
devices ever end up with the same address. That's your team.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| rsw-01 | **The DHCP server** (pool .200 to .254) | 10.44.0.1 |
| ep-03 | **The device you switch** between DHCP and static (sw-01 ether4) | changes |
| ep-02 | A device with a static address (sw-01 ether3) | 10.44.0.62 |
| ops-01 | **Your seat**: ssh, WinBox (read only), Wireshark | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-03 | In DHCP mode, as in the Missed connection phase of Campaign 4 **(vela-fault dhcp-no-answer)** |
| Access | The crew may change ep-03's address settings for this lab only |

At the end, set ep-03 back to its fixed address and run vela-check.

### What you learn

- **Dynamic addressing (DHCP)**: the device asks, the server offers a
  lease from a pool, with a mask, a gateway and an expiry time.
- **Static addressing**: set by hand, for devices others must always
  find (servers, printers, network gear).
- How to **configure both** and verify the address, mask and gateway.
- **Address conflicts**, and how a plan prevents them.

### Steps

#### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.3). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - the four DHCP messages: discover, offer, request, acknowledge
  - a lease: the address, mask, gateway, DNS server and expiry it carries
  - static addresses: who needs them, and what goes wrong without them
  - address conflicts: what each device sees when two share an address
- **Practice together:** sort ten office devices into static or DHCP and
  give the reason for each.

#### Part 1. Watch DHCP hand out an address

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

#### Part 2. Static by hand, and a conflict on purpose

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

#### Part 3. The office address plan

8. **Plan it.** For every device on the bench, plus the new printer, two
   laptops and the new server, decide static or DHCP. Give static
   devices addresses outside the pool, and write the reason for each.
9. **Swap and check.** The other crew checks your plan for overlaps,
   addresses inside the pool that are set by hand, and missing reasons.

### Evidence of learning

- The capture with all four DHCP messages marked.
- The conflict notes from step 5 and the arping results.
- The office address plan, after the other crew's check.

Review version of this phase: [Addresses for everyone](archive/lab-2-3b-addresses-for-everyone.md).

## Phase 3: The media server

A family running a small business from home wants two things: a better
home office network design, and a media server so everyone can watch
and share files from any room. Your team asks an AI for a design, finds
what's wrong with it, and fixes it. Then you build the media server for
real on a lab computer and prove it works from the other rooms.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ep-02 | **The media server** (sw-01 ether3) | 10.44.0.62 |
| ep-01 | The office computer (wired) | 10.44.0.61 |
| ep-04 | The laptop in another room (Wi-Fi) | 10.44.0.64 |
| ops-01 | **Your seat**: ssh, the file browser, Vela | 10.44.0.91 |
| vela-01 | Watches the file-sharing traffic | 10.44.0.10 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-02 | File sharing (Samba) installed but switched off, plus a folder of free sample media: [the media add-on](../../range-tools.md#add-ons-for-ep-02-clamav-and-file-sharing) |
| AI | An approved AI tool for the team, or the printed AI design from the [range pack](range-pack/project-05-office-upgrade.md) for the no-AI path |

At the end, switch file sharing off on ep-02 and remove the share.

### What you learn

- Writing a **detailed prompt** for a small office or home office
  (SOHO) design, and checking the answer for unrealistic devices,
  setups that are more complicated than needed, wrong IP addressing,
  and choices that are technically right but wrong for this network.
- Judging a design on **performance, ease of setup, wireless coverage
  and cost**.
- Configuring a **media server**: choose the host, enable file sharing,
  organize the files, give it a static address or a name, and verify
  from another device.

### Steps

#### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.4, and the course's [Lab 2 page](https://ap-networking.parallax-labs.org/unit-2/lab-2/)). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - what goes in a good design prompt: the people, the rooms, the devices, the budget, the limits
  - the four mistakes to look for in an AI design
  - the four ways to judge a design
  - file sharing: a share, its permissions, and how other devices find it
  - why a server needs a fixed address or a name
- **Practice together:** rewrite a vague prompt ("design my home
  network") into a detailed one, without naming any real place or person.

#### Part 1. Prompt for a design

1. **The brief.** The range card describes the family: a two-story
   house, four people, a home office, a TV room, a budget. Read it.
2. **Crew A prompts an approved AI tool** with a detailed prompt built
   from the brief. Crew B writes its own design by hand from the same
   brief, without AI. (No AI tool? Crew A uses the printed AI design.)
3. Log the prompt, the answer, and any follow-up prompts.

#### Part 2. Critique and fix the design

4. **Hunt the mistakes** in the AI design: unrealistic devices,
   overcomplicated setups, wrong addressing, right-but-wrong choices.
   Mark each one with why it's wrong for this family.
5. **Score both designs** (AI and hand-made) on performance, ease of
   setup, wireless coverage and cost, from 1 to 4 each, with a reason.
6. **One fixed design.** The two crews merge the best of both into one
   design and draw it.

#### Part 3. Build the media server

7. **Choose the host.** The design needs a media server. Our lab host is
   ep-02: say why a wired computer with a fixed address suits the job.
8. **Organize the files.** On ep-02, put the sample media into a folder
   structure the family would understand (movies, music, photos), with
   names that sort well.
9. **Enable file sharing.** Turn on the file-sharing service and add one
   read-only share for the media folder. The range card lists the exact
   settings and commands; log each change.
10. **Name and address.** ep-02 already has a fixed address. Check it,
    and check that its name resolves from ep-01:

```
ping -c 2 ep-02.local
```

    If the name doesn't resolve, note it: the address still works.

#### Part 4. Verify from every room

11. **From ep-01** (wired): list the share and copy one file. Time the
    copy.
12. **From ep-04** (Wi-Fi): do the same, from two places in the room.
    Compare the times with the wired copy.
13. **Read only means read only.** Try to delete a file over the share.
    What happens?
14. **In Vela**, find the file-sharing traffic. Which port did it use?

#### Part 5. The other crew uses it from your guide

15. **Write a one-page guide** for the family: how to reach the media
    server from a computer and from a laptop, and what to do if it
    doesn't show up.
16. **Swap.** The other crew follows your guide on a device they didn't
    set up. Note where they got stuck, and fix the guide.

### Evidence of learning

- The prompt and AI log, the mistake list, the scores, the merged design.
- The media server change log and the verification table.
- The family's guide, after the other crew's test.

Review version of this phase: [The media server](archive/lab-2-4-media-server.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### Upgrade recommendation

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Evidence | No numbers | Numbers without a map or before/after | Heat map and before-and-after for every change | Plus explains why the heavy user hurt everyone's Wi-Fi |
| Changes | Changed many things at once | One at a time, not logged | One at a time, logged, best kept with a reason | Plus what they rejected and why |
| Recommendation | "Buy better Wi-Fi" | A purchase without placement or reason | What to buy, where on the map, channel plan, reason | Plus cost and what it fixes for which users |
| Fairness | Not addressed | Mentions the heavy user | Rate limit with its effect on both users | Says the limit is a policy decision for management |

### AI critique and media server (NET-2)

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Prompt | Vague | Some details | People, rooms, devices, budget, limits; no real data | Plus a follow-up prompt that fixed a weak answer |
| Critique | Accepts the design | Finds one or two issues | All four mistake types, each with why | Plus a scored comparison with their own design |
| Build | Share not working | Works, not verified | Verified from wired and Wi-Fi, read only proven | Plus times compared and a fix for any problem found |
| Guide | Missing | Steps for one device | A family member can follow it on a computer and a laptop | Revised after the other crew got stuck |

## Safety

- Change ap-01 only within the channels and power school IT approved.
- ep-04 stays on vela-lab: it never joins another network.
- Only ep-03's address changes, and only while range control knows.
- Put every setting back before you leave.
- The share is read only, and only the sample media goes on it.
- Nothing about a real home, family or address goes into an AI tool.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. Which upgrade would you fund first, and which measurement supports it?
2. Which devices in your address plan got static addresses, and what do they have in common?
3. Which mistake in the AI design was hardest to spot, and what did you need to know to see it?
4. What three settings made the media server reachable and reliable for every device?
5. Anyone on the office network can now reach the media server. Who else might be on that network, and should they?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| Lab tools | iperf3 client on endpoints, iperf3 server on ep-10 | built into vela-setup 2026-12-15 |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |
| vela-fault dhcp-no-answer | Puts ep-03 on DHCP for the lab and back | built 2026-12-15 (not yet run on gear) |
| lab-read user | Read-only RouterOS sign-in (lab-read.rsc) | built (not yet run on gear) |
| arping | Duplicate address test (iputils-arping) | built into vela-setup 2026-12-29 |
| [Media add-on](../../range-tools.md#add-ons-for-ep-02-clamav-and-file-sharing) | Samba (off by default) and public-domain sample media on ep-02 | built 2026-12-29 (not yet run on gear) |
| Range pack | The family brief, the printed AI design, the share settings | drafted 2026-12-18: [range pack](range-pack/project-05-office-upgrade.md) |

## Open questions for parallax

1. **2.4 GHz.** ap-01 is provisioned with 2.4 GHz off. Allow students to
   switch it on to compare bands (needs it on the approved list)?
2. **Rate limit on rsw-01.** Traffic between two ports of rsw-01 is
   switched by the switch chip, so a router queue never sees it. The
   lab uses the switch chip's port ingress rate instead. MikroTik
   documents rate limiting for its switch chips; it still needs a test
   on the RB5009 (88E6393X) before this lab runs. If it fails there,
   the fallback is a limit on ep-01 itself (tc).
3. **Media server software.** A plain Samba share is enough for the
   course. A streaming server (for example Jellyfin) looks more like a
   real home setup but is heavier on a Pi. Which do you want?
