# Lab 3.3: Cable and build a LAN

> **Archived 2026-12-15: review material.** Now part of [Campaign 7: Build the makerspace](../project-07-build-the-makerspace.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The makerspace's first room is ready for its network, and you're the
installers. You make and test the cables yourselves, set up the switch,
the router and the Wi-Fi, address every device, and open a guest
Wi-Fi that reaches the Internet but nothing inside. Then you prove each
piece works, from cable to guest. Everything is built on practice gear,
so it can be torn down and rebuilt by the next crew.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 7
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Inside a network cable there are eight small wires. Why would their order matter?
2. Two computers have the addresses 10.44.30.62 and 10.44.31.62. Are they on the same network? What else would you need to know?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How do you make and prove a working network cable?
2. How do you tell whether two devices are on the same network, using binary and CIDR?
3. What has to be set on the switch, the router, the access point and each endpoint for a LAN and a guest network to work, and how do you verify each?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: cabling standards, CIDR, LAN settings |
| 2 | Part 1. Make and test the cables |
| 3 | Part 2. Same network or not? |
| 4 | Part 3. Build the wired LAN |
| 5 | Part 4. The Wi-Fi: inside and guest |
| 6 | Part 5. Verify everything, then break and fix, crews swapped |
| 7 | Part 6. Document and tear down; debrief |

## Devices

All of this lab runs on practice gear that never touches the bench or
the school network.

| Device | Job in this lab | Address |
|---|---|---|
| Practice router | **The room's router and Wi-Fi** (any spare home Wi-Fi router with a guest network) | LAN 10.44.30.1/24; Internet side 10.44.31.1/24 |
| rtr-02 | **The room's managed switch** (a MikroTik hEX S, used as a switch today) | 10.44.30.2/24 |
| ep-02 | A wired desk computer, on rtr-02 ether4 | 10.44.30.62/24, static |
| ep-04 | A laptop on the inside Wi-Fi, then the guest Wi-Fi | from DHCP |
| ep-03 | **"The Internet"**: a small website on the router's Internet port | 10.44.31.63/24 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Practice kit | Bulk Cat 6 (or Cat 5e) cable, RJ45 plugs, a crimper, a cable tester, a wiring chart for T568A and T568B |
| Practice router | Factory reset; its model's guide on the range card |
| rtr-02 | Reset to a blank switch (range card has the one-line reset) and unplugged from everything |
| ep-02, ep-03, ep-04 | Taken off the bench for the lab; their lab settings set by the crew |

At the end, factory reset the practice router, restore rtr-02 from its
provisioned export, put ep-02, ep-03 and ep-04 back on the bench with
their fixed addresses, and run vela-check.

## What students learn

- **Cabling**: T568A and T568B wiring, straight-through cables, crimping
  and testing.
- **Addressing**: configure static and DHCP addresses and a DHCP pool;
  verify the address, mask, gateway and MAC address.
- **Same network or not**: compare the network bits in binary, using
  CIDR notation.
- **A LAN**: the switch's management address and password, the router
  as default gateway, the access point, and the endpoints; verify with
  ping (ICMP).
- **A guest network** with limits, which reaches the Internet but not
  inside devices.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 3.3 |
| CompTIA Network+ (N10-009) | 1.5, 2.3, 3.4, 5.2 |
| Cisco CCNA (200-301) | 1.3, 1.6, 4.3 |

## Steps

### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.3, and the course's [Lab 3A page](https://ap-networking.parallax-labs.org/unit-3/lab-3a/)). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - T568A and T568B: the color order, and when each is used
  - CIDR notation: what /24, /25 and /26 mean in binary
  - comparing network bits to decide "same network"
  - what each LAN device needs: address, mask, gateway, management password
  - a guest network: isolation and limits
- **Practice together:** for six pairs of addresses with masks on the
  range card, decide same network or not, in binary.

### Part 1. Make and test the cables

1. **Each person makes two cables** to T568B on both ends: strip,
   untwist no more than needed, order the wires, trim, push, crimp.
2. **Test each one** with the cable tester. Record pass or fail and the
   pair that failed. Remake every failed cable.
3. **Find the fault.** Range control hands each crew a cable with one
   pair swapped. Use the tester to find which pair, then fix it.

### Part 2. Same network or not?

4. **On paper first.** For each pair of addresses on the range card,
   write both in binary, draw the line where the mask ends, and decide.
5. **Prove two of them.** Give ep-02 and ep-03 the addresses from two of
   the pairs (one same, one different) on a direct cable, and ping. Did
   the result match your binary answer?

### Part 3. Build the wired LAN

Use your own cables. Log every setting.

6. **The router.** On the practice router's page: set its inside (LAN)
   address to 10.44.30.1/24 and its DHCP pool to 10.44.30.100 to
   10.44.30.199. Set its Internet (WAN) port to a static address of
   10.44.31.1/24. Change its admin password (range card only).
7. **The switch.** On rtr-02 (WinBox on a laptop by MAC, or the range
   card's console steps): one bridge with every port, a management
   address of 10.44.30.2/24 on the bridge, and a new admin password.
   Cable rtr-02 ether3 to a practice router LAN port.
8. **The wired endpoint.** Plug ep-02 into rtr-02 ether4 and set it by
   hand: 10.44.30.62/24, gateway 10.44.30.1. Verify:

```
ip -br addr
ip -br link
ip route
ping -c 4 10.44.30.1
ping -c 4 10.44.30.2
```

   Write ep-02's MAC address and check it appears in rtr-02's Bridge,
   Hosts and the router's client list.
9. **The Internet.** Cable ep-03 to the practice router's Internet port
   and give it 10.44.31.63/24 with gateway 10.44.31.1. Start a small
   website on it:

```
mkdir -p ~/site && echo "You reached the Internet" > ~/site/index.html
cd ~/site && python3 -m http.server 8000
```

   From ep-02, open http://10.44.31.63:8000 with curl. Does it work?

### Part 4. The Wi-Fi: inside and guest

10. **Inside Wi-Fi.** Set the practice router's main Wi-Fi: a unique
    name, WPA3 or WPA2 (AES), a long passphrase. Join ep-04 and verify
    its address came from the pool, its gateway, and that it can reach
    ep-02.
11. **Guest Wi-Fi.** Turn on the guest network with a different name
    and passphrase, isolation from the inside network on, and a speed
    or device limit if the router offers one. Move ep-04 to it.
12. **Prove the guest rules.** From ep-04 on the guest network: the
    "Internet" site (curl http://10.44.31.63:8000) works; ep-02 and the
    router's admin page do not. Record each result.

### Part 5. Verify, then break and fix

13. **The verification table**: every device, its address, mask,
    gateway and MAC, and a ping or curl result to each other device and
    the "Internet". Mark what should and shouldn't work.
14. **Swap and break.** Each crew secretly makes two changes from the
    fault list on the range card in the other crew's build (for example
    a wrong mask, a missing gateway, a bad cable, the guest isolation
    off). The other crew finds and fixes them using the verification
    table.

### Part 6. Document and tear down

15. **Document**: a physical diagram (cables and ports) and a logical
    diagram (both networks, every address, the gateway), plus the
    settings log with passwords replaced by placeholders.
16. **Tear down** with range control and put the bench back.

## Evidence of learning

- The cable test results and the swapped-pair finding.
- The binary worksheet and the two ping proofs.
- The settings log, the verification table, the break-and-fix notes.
- Both diagrams.

## Safety

- Crimpers and cable ends are sharp: cut away from your body.
- The practice gear never connects to the bench, the school network or
  the real Internet.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which of your cables failed the test, why, and how did you know which pair was wrong?
2. Show in binary why one pair from Part 2 was on the same network and one wasn't.
3. List what you set on each device for the LAN and the guest network, and which test proved each one.
4. In Lab 2.5 you turned on a guest network on a home router. What did you check today that you didn't check then?
5. The guest network kept one group of devices away from another. What if a building has six groups that must stay apart on the same switches?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Practice kit | Cable, plugs, crimper, tester, practice router | have; check the tester |
| rtr-02 | Used as a managed switch, then restored | built ([Provision rtr-02](../../../setup/provision-rtr-02.md)) |
| Range pack | Address pairs, fault list, router guide | **to build** |

## Open questions for parallax

1. **rtr-02 reset.** Students wipe rtr-02 to a blank switch here and
   range control restores its export afterward. Is that OK under "build
   once", or should this lab use a separate practice switch?
