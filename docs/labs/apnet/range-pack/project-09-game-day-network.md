# Range pack: Project 9, Game Day network

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 9: Game Day network](../project-09-game-day-network.md). The
> game day incidents range control runs in Part 5, the reference build and
> the answer notes are in the instructor packet and stay secret until
> game day.

## Phase 1 range card: swap and fix

**Before class**

- Load the zones lab profile (rsw-lab net-3-5) with a zone 1
  DHCP pool, and put ep-03 on DHCP in zone 1:
  sudo vela-zone 1, then sudo vela-fault plant dhcp-no-answer --auto-clear 180
  (the zone 1 DHCP server answers it).
- The practice router, connected to nothing, near ap-01, for the
  crowded-channel fault.
- The fixing crew has full WinBox access with Safe Mode on, and logs every
  change.
- Print the deck: one card per fault, symptom on the front, plant and reset
  on the back. Crew B picks three (at least one Wi-Fi or power fault);
  range control plants them.

### The fault deck

These are now named faults in rsw-fault (pool-shrink, rule-up, poe-cycle,
ap-channel), and vela-fault's wrong-gateway is built (2026-12-20). They can
still be planted by hand as below; if you do, write down every hand change
on the back of the card so the reset is exact.

| Fault | Symptom card | Plant | Reset |
|---|---|---|---|
| Pool used up | "My laptop just got here and it can't get online. It shows 169.254.something. Everyone who came earlier is fine." | On rsw-01, IP, Pool: shrink the zone 1 pool to the two addresses already leased (for example 10.44.1.200-10.44.1.201). Then renew on ep-03: sudo nmcli connection down vela-lab, then up | Put the pool's range back, or reset the lab profile |
| Wrong gateway | "I can reach the printer next to me but nothing in the other zones." | On a static zone 1 device: sudo vela-fault plant wrong-gateway (it sets 10.44.1.254, which nothing answers) | sudo vela-fault clear wrong-gateway on that device |
| Wrong mask | "Some of the zone's devices answer and some don't. It makes no sense." | On a static zone 1 device: sudo vela-fault plant wrong-mask --auto-clear 60 | sudo vela-fault clear all |
| Rule moved up | "The store worked yesterday from the staff computers. Now it just spins." | On rsw-01, IP, Firewall: move the zone 1 to zone 2 drop rule above the store's allow rule (drag it, or /ip firewall filter move) | Move it back, or reset the lab profile |
| Crowded channel | "The Wi-Fi says connected, full bars, but everything is slow and calls break up." | Set ap-01 to the practice router's channel (Wireless, wifi1, Channel), with the practice router running next to it | Put ap-01's channel back from its saved settings |
| Power keeps dropping | "The access point keeps disappearing for a minute and coming back." | On rsw-01: /system scheduler add name=lab-poe-cycle interval=4m on-event="/interface ethernet set ether6 poe-out=off; :delay 20s; /interface ethernet set ether6 poe-out=auto-on" | /system scheduler remove lab-poe-cycle, then /interface ethernet set ether6 poe-out=auto-on |

**Reset:** reset the lab profile, restore ap-01's channel and power, remove
any scheduler entry, sudo vela-zone 0 and sudo vela-fault clear all on
every endpoint, and run rsw-check and vela-check.

## Phase 2 range card: Game Day network

**Before class:** everything in the project's table. The Game Day kit (match
server, scoreboard, stream ingest, player, stream and crowd clients) is
built as gameday.play: install it with sudo vela-play install and start it
with sudo vela-play run gameday on each device per the project's table. The
dress rehearsal can also fall back to plain iperf3 streams between the
player stations and ep-10 to stand in for the match.

### Inject list for game day 2 (Part 6)

The crew running the injects picks **four** and writes them on slips with a
planned time. Range control approves and times them, and checks each is
undone before the next. None needs sen-RT1.

| # | Inject | How |
|---|---|---|
| 1 | Pulled uplink | Unplug the rsw-01 to sw-01 cable (rsw-01 ether8) for 60 seconds |
| 2 | Rogue access point | Unplug player station B from sw-01 ether4 and plug the practice router (factory reset) into that port instead |
| 3 | Rule moved up | Move a deny rule above the allow rule it should follow |
| 4 | Guest flood | From ep-04 on guest Wi-Fi, a long download from the event server: iperf3 -c 10.44.2.70 -t 300 -R (if the guest rules block it, that's a finding; use the Game Day kit's crowd client once it exists) |
| 5 | Stage switch port off | rsw-fault port-off on one sw-01 player port |
| 6 | DHCP pool used up | Shrink the guest pool to the addresses already leased |
| 7 | Access point off | rsw-fault wifi-off on ap-01 for two minutes |
| 8 | Wrong gateway | sudo vela-fault plant wrong-gateway on one player station |

Undo each inject with the same steps in reverse, then confirm the match and
the stream recovered before the next one.

**Reset:** restore rsw-01, sw-01 and ap-01 from their saved settings, remove
the practice router, and run every device's check script to READY.
