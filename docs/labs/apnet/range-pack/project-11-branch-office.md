# Range pack: Project 11, Branch office

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 11: Branch office](../project-11-branch-office.md). Answer notes
> are in the instructor packet.

## Phase 1 range card: paths and failures

**Before class:** everything in the project's table: rtr-02 provisioned as
the branch router, ap-01 unplugged from rsw-01 ether6, the lab profile on
rsw-01 (still to build: rsw-lab net-4-4), ep-03 moved into the branch
(sudo vela-zone 10), saved settings on rsw-01 and rtr-02. Print the routing
table and the traceroute.

### A routing table to read (Part 0)

A made-up router's table. For each packet, say which route it takes, the
next hop, and the interface. If no route fits, say what happens.

```
Destination        Gateway          Interface   Type        Distance
0.0.0.0/0          203.0.113.1      ether1      static      1
10.44.0.0/24       -                bridge      connected   0
10.44.10.0/24      10.44.254.2      ether6      static      1
10.44.10.0/24      10.44.254.6      ether4      static      5
10.44.10.128/25    10.44.254.6      ether4      static      1
10.44.254.0/30     -                ether6      connected   0
10.44.254.4/30     -                ether4      connected   0
203.0.113.0/30     -                ether1      connected   0
```

1. A packet to 10.44.0.70
2. A packet to 10.44.10.63
3. A packet to 10.44.10.200
4. A packet to 198.51.100.25
5. A packet to 10.44.10.63 after ether6 goes down

### A traceroute to read (Part 0)

Find the hop where the delay starts, and say who probably runs that hop.

```
traceroute to shop.glitchandgrind.example (198.51.100.80), 30 hops max
 1  10.44.0.1        0.6 ms   0.5 ms   0.5 ms
 2  203.0.113.1      2.1 ms   2.3 ms   2.0 ms
 3  203.0.113.9      3.0 ms   2.8 ms   3.1 ms
 4  198.51.100.1    48.2 ms  51.7 ms  47.9 ms
 5  198.51.100.33   49.0 ms  50.3 ms  48.8 ms
 6  * * *
 7  198.51.100.80   50.1 ms  49.6 ms  51.2 ms
```

### The quieter failure (Part 2, step 11)

Breaks link A with the cable connected and the lights on, like a fault at
the provider. On rtr-02, New Terminal:

```
/ip firewall filter add chain=input in-interface=ether1 action=drop comment=lab-quiet-fail place-before=0
/ip firewall filter add chain=forward in-interface=ether1 action=drop comment=lab-quiet-fail place-before=0
```

Undo:

```
/ip firewall filter remove [find comment=lab-quiet-fail]
```

### OSPF field list (Part 4)

RouterOS 7, in WinBox (Routing, OSPF) or New Terminal. One template per
link, so a crew can change one link's cost.

On rsw-01:

```
/routing ospf instance add name=lab version=2 router-id=10.44.254.1
/routing ospf area add name=backbone area-id=0.0.0.0 instance=lab
/routing ospf interface-template add area=backbone networks=10.44.254.0/30 cost=10 comment=link-A
/routing ospf interface-template add area=backbone networks=10.44.254.4/30 cost=10 comment=link-B
/routing ospf interface-template add area=backbone networks=10.44.0.0/24 passive comment=hq-lan
```

On rtr-02:

```
/routing ospf instance add name=lab version=2 router-id=10.44.254.2
/routing ospf area add name=backbone area-id=0.0.0.0 instance=lab
/routing ospf interface-template add area=backbone networks=10.44.254.0/30 cost=10 comment=link-A
/routing ospf interface-template add area=backbone networks=10.44.254.4/30 cost=10 comment=link-B
/routing ospf interface-template add area=backbone networks=10.44.10.0/24 passive comment=branch-lan
```

Check: /routing ospf neighbor print shows each router as a neighbor on both
links (state Full), and IP, Routes shows routes marked o (OSPF).

**Change a cost** (to prefer link B): on both routers,
/routing ospf interface-template set [find comment=link-A] cost=100

**Put it back:** set link A's cost to 10 on both routers. At the end of the
part, remove OSPF from both routers so the next class starts clean:

```
/routing ospf interface-template remove [find]
/routing ospf area remove [find name=backbone]
/routing ospf instance remove [find name=lab]
```

**Reset (Phase 1):** run the lab profile's reset, restore rsw-01 and rtr-02
from their saved settings, sudo vela-zone 0 on ep-01 and ep-03, re-cable
ap-01 to rsw-01 ether6 and ep-01 to rsw-01 ether4, and run every check
script to READY.

## Phase 2 range card: built to last

**Before class:** bench in **TEST** mode; rtr-02's provisioned export saved
on ops-01 and rtr-02 unplugged from the bench. Load the IPv6 lab profile on
rsw-01 when the project says so (still to build: rsw-lab net-4-6). The crew
may reset and restore rtr-02 and add one Netwatch entry on rsw-01.

### Five IPv6 addresses to shorten (Part 0)

Write each in its shortest form, using both rules (drop leading zeros in a
group; replace one run of all-zero groups with ::).

```
1. 2001:0db8:0044:0000:0000:0000:0000:0001
2. 2001:0db8:0044:0000:0000:0000:0000:0062
3. fe80:0000:0000:0000:0a1b:2cff:fe3d:4e5f
4. 2001:0db8:0000:0044:0000:0000:00a0:0000
5. 2001:0db8:0044:0001:0000:0000:0000:0000
```

**Reset (Phase 2):** reset the IPv6 profile, remove the Netwatch entry
the crew added (by its comment or host) if the profile didn't, check rtr-02
against its export, and run the check scripts.
