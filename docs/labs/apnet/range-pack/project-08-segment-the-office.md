# Range pack: Project 8, Segment the office

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 8: Segment the office](../project-08-segment-the-office.md). The
> inherited rule list with its planted mistakes, and every answer, are in
> the instructor packet.

## Phase 1 range card: segment and subnet

**Before class:** bench as the project's table says, rsw-01 and sw-01 with
saved copies of their provisioned settings. Print the subnet drills.

### Subnet drills (Part 0)

For each host count, find the smallest subnet that fits: the prefix
(/NN), the mask, and the usable range if the subnet starts at
10.44.20.0.

| # | Hosts needed |
|---|---|
| 1 | 2 (a link between two routers) |
| 2 | 5 |
| 3 | 12 |
| 4 | 14 |
| 5 | 25 |
| 6 | 30 |
| 7 | 31 |
| 8 | 60 |
| 9 | 100 |
| 10 | 200 |

### The /27 moves (Part 4)

Range control approves zone 2 going from /24 to /27 (10.44.2.0/27, gateway
10.44.2.1) before the crew changes the router.

**Move ep-10 inside the /27.** Its usual 10.44.2.70 is outside. On ep-10's
own screen and keyboard (an ssh session drops when the address changes):

```
sudo nmcli connection modify vela-lab ipv4.addresses 10.44.2.20/27 ipv4.gateway 10.44.2.1
sudo nmcli connection up vela-lab
```

**The test address just outside:** 10.44.2.40/27, same way.

**Put it back** when the crew has restored zone 2 to /24:

```
sudo vela-zone 2
```

(vela-zone puts ep-10 back at 10.44.2.70/24 with gateway 10.44.2.1.)

**Reset (Phase 1):** restore rsw-01 and sw-01 from their saved settings,
sudo vela-zone 0 on every endpoint, and run the check scripts.

## Phase 2 range card: filter between zones

**Before class**

- Load the zones lab profile (still to build: rsw-lab net-3-5) with the
  instructor packet's inherited rules, and move the endpoints with
  vela-zone as the project's table says.
- Add the team's full-access RouterOS user.
- For Part 4: the practice switch from the practice kit (any spare switch
  that shows its MAC table and can limit learned MACs per port), two
  endpoints and sen-RT1, **cabled to nothing else**. The instructor is
  present for the flood.
- Print the eight-rule practice list.

### Eight-rule practice list (Part 0)

A made-up router's forward rules, read top to bottom; the first rule that
matches decides. Zone 1 is staff (10.44.1.0/24), zone 2 is servers
(10.44.2.0/24), zone 4 is guests (10.44.4.0/24).

| # | From | To | Protocol, port | Connection state | Action |
|---|---|---|---|---|---|
| 1 | any | any | any | established, related | accept |
| 2 | any | any | any | invalid | drop |
| 3 | zone 4 | zone 1 | any | new | drop |
| 4 | zone 1 | zone 2 | TCP 3000 | new | accept |
| 5 | zone 1 | 10.44.2.70 | TCP 22 | new | accept |
| 6 | zone 4 | zone 2 | TCP 3000 | new | accept |
| 7 | zone 1 | zone 2 | any | new | drop |
| 8 | any | any | any | any | drop |

Predict what happens to each connection, and which rule decides it:

1. A staff computer, 10.44.1.61, opens the store at 10.44.2.70 port 3000.
2. The same staff computer opens ssh to 10.44.2.70.
3. A guest phone, 10.44.4.210, opens the store at 10.44.2.70 port 3000.
4. The same guest phone tries ssh to the staff computer 10.44.1.61.
5. The store's reply to connection 1 travels back to 10.44.1.61.

### MAC limit setting (Part 4)

Write your practice switch's model and the exact setting here before
class: ____________________________________________

Common places to find it, by kind of switch:

- **Smart (web-managed) switches**: Security, Port Security, a "max
  learned MAC addresses" field per port.
- **Cisco IOS**: on the port, switchport mode access, switchport
  port-security, switchport port-security maximum 2.
- **MikroTik**: check the model's switch-chip documentation for a learned
  MAC limit on the port; not every model has one.

Set the limit on **sen-RT1's port only**, to 2.

**Reset:** remove the MAC limit and factory reset the practice switch if it
was reconfigured, restore rsw-01 and sw-01 from their saved settings,
sudo vela-zone 0 on every endpoint, remove the team's RouterOS user, and
run every check script to READY.
