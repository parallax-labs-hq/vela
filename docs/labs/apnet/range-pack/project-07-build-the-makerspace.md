# Range pack: Project 7, Build the makerspace

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 7: Build the makerspace](../project-07-build-the-makerspace.md).
> Answer notes (the address pairs, topology picks) are in the instructor
> packet.

## Phase 1 range card: plan the network

**Before class:** bench in **TEST** mode, iperf3 on the endpoints. Print the
five role cards (one set per crew) and the AI service card.

### Client role cards (Part 1)

The Tinker Yard is moving into the Old Ferry Terminal. Each card is one
person the crew interviews. The crew playing the client answers in
character and may add details that fit the card; nothing on a card is a
real person.

**The director.** Runs The Tinker Yard. Cares about cost, safety and
members coming back. Uses a laptop for the budget and the member list.
"Member data must stay private. I want a network we don't have to babysit,
and I don't want to buy it twice. We'll double in size in two years."

**The workshop lead.** Runs the wood and metal shop, two laser cutters and
three 3D printers. "The printers and cutters take jobs from a computer by
the wall. If a job drops halfway through, I lose material and an hour. The
machines are loud and the motors are big. Nobody should be able to start
a laser from their phone."

**The teacher.** Runs after-school classes for 15 to 25 students, some
from Gullwing Middle School. "Every student has a school laptop or a
tablet. We stream short videos and use a cloud coding site. Students must
not see the members' files, and I need to know what they're connected to."

**The front desk.** Signs members in, sells snacks, answers questions.
"The sign-in tablet and the card reader are the only things I use, but if
they're down, the line goes out the door. Visitors always ask for the
Wi-Fi."

**A member.** A hobbyist who comes three nights a week. "I bring a laptop,
a phone and sometimes a Raspberry Pi project. I upload big CAD files and
3D models, 200 MB or more, to the shared machines. I'd love to try the AI
assistant everyone's talking about."

### AI service card (Part 2, step 8)

**Classroom planning estimates, not measurements.** Range control refreshes
these each fall from the providers' published figures (see the project's
open question 1). Write the date you used them: ________

| | Option A: cloud AI | Option B: local model in the building |
|---|---|---|
| Upload per question | about 5 KB of text; a photo adds 0.5 to 3 MB | about 5 KB of text, inside the building only |
| Download per answer | about 10 to 50 KB of text | about 10 to 50 KB of text, inside the building only |
| Delay | 50 to 150 ms round trip to the provider, plus 2 to 10 s to write the answer | 1 to 2 ms on the LAN, plus 5 to 20 s to write the answer on a small server |
| What it needs | Internet bandwidth, and the Internet must be up | One server with a large graphics card (16 to 24 GB of memory on the card), a wired gigabit port, power and cooling |
| Cost | A monthly fee per member or per question | Buying the server once, plus power |

For 30 members asking 10 questions an hour, the crew estimates the traffic
per hour for each option, with and without photos.

## Phase 2 range card: switches, loops and topologies

**Before class**

- rtr-02 built from [Provision rtr-02](../../../setup/provision-rtr-02.md),
  its link ports (ether1, ether2) unplugged.
- Move ep-02 to rtr-02 ether4 and ep-03 to rtr-02 ether3, and into the
  branch network: sudo vela-zone 10 on each (10.44.10.62 and .63).
- From the practice kit: an unmanaged switch and three short patch cables.
- The crew may change rtr-02's bridge settings for this lab only.
- Print the three sites, the segmentation needs and the requirements card.

### Three sites (Part 4, step 10)

1. **The Glitch & Grind office**: one floor, 12 wired devices and the
   guest Wi-Fi, one network closet, a small budget.
2. **The Harbor Cup venue at Pier 9 Arena**: a stage, two team rooms and a
   broadcast booth, all on the same floor, and the event must not stop if
   one cable is pulled.
3. **Kestrel Fiber's three neighborhood huts**, each with its own
   equipment, linked back to one main building across town.

### Segmentation needs (Part 4, step 11)

For each need, choose physical, VLAN, subnet or SSID, with a reason.

1. Keep guests off the staff computers.
2. Separate the workshop's machines (cutters, printers) from everything
   else.
3. Keep a second building apart from the first.
4. Give visitors their own Wi-Fi.

### Requirements card (Part 5, step 12)

The Tinker Yard needs three segments. Give these to the AI tool and to the
crew writing by hand; no real names or addresses.

- **Staff**: the director's laptop, the front desk tablet and card reader,
  an office printer. 6 devices now, 10 in two years. Wired where possible.
- **Workshop**: two laser cutters, three 3D printers and the computer that
  sends them jobs. Wired only. Nothing outside the workshop may start a job.
- **Guests**: members and class students on Wi-Fi, up to 60 devices at
  once. Internet only: no staff or workshop devices.
- One switch in the network closet with 24 ports, one access point, one
  router to the Internet. The workshop is 40 m from the closet.

**Reset:** restore rtr-02 from its provisioned export, move ep-02 and ep-03
back to sw-01 (sudo vela-zone 0 on each), and run sudo vela-check on both and
rsw-check on rtr-02.

## Phase 3 range card: cable and build a LAN

**Before class**

- The practice kit: bulk Cat 6 (or Cat 5e), RJ45 plugs, a crimper, a cable
  tester, and the T568A and T568B wiring chart.
- Practice router factory reset. Its model and where its manual is:
  _______________________________________________
- rtr-02 reset to a blank switch and unplugged from everything (below).
- ep-02, ep-03 and ep-04 taken off the bench for the lab.
- Print the address pairs and the fault list.

### rtr-02: reset to blank

In WinBox (or ssh to rtr-02 from a laptop on its LAN), New Terminal:

```
/system reset-configuration no-defaults=yes skip-backup=yes
```

rtr-02 reboots with no addresses and no settings. To reach it afterward,
open WinBox on a laptop cabled to any rtr-02 port and connect by its **MAC
address** from the Neighbors tab: a MAC connection needs no IP address.

### Address pairs (Part 0 and Part 2)

Same network or not? Write both in binary, mark where the mask ends, decide.

| Pair | Address 1 | Address 2 |
|---|---|---|
| 1 | 10.44.30.62/24 | 10.44.30.200/24 |
| 2 | 10.44.30.62/24 | 10.44.31.62/24 |
| 3 | 10.44.30.10/25 | 10.44.30.130/25 |
| 4 | 10.44.30.70/26 | 10.44.30.100/26 |
| 5 | 10.44.30.5/28 | 10.44.30.14/28 |
| 6 | 10.44.30.17/30 | 10.44.30.19/30 |

### Fault list for swap and break (Part 5, step 14)

Each crew makes two changes in the other crew's build, and writes them on
a slip that range control keeps until the review.

| Fault | How |
|---|---|
| Wrong mask | Change one endpoint's mask (for example /24 to /25) |
| Missing gateway | Remove one endpoint's gateway |
| Bad cable | Swap in a cable with one pair cut or crossed, made for this purpose and labeled on the inside of the plug |
| Guest isolation off | Turn off guest isolation on the practice router |
| DHCP pool too small | Shrink the practice router's pool to two addresses |
| Wrong port | Move one cable to a port on the wrong device |

**Reset:** factory reset the practice router, restore rtr-02 from its
provisioned export ([Provision rtr-02](../../../setup/provision-rtr-02.md)),
put ep-02, ep-03 and ep-04 back on the bench with their fixed addresses,
and run sudo vela-check on each.
