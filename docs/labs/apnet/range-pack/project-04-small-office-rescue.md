# Range pack: Project 4, Small office rescue

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 4: Small office rescue](../project-04-small-office-rescue.md).
> Each team's own fault mix for Phase 3, the user-report cards for it and
> the answer notes are in the instructor packet.

## Phase 1 range card: missed connection

**Before class**

- Bench in **TEST** mode, iperf3 on the endpoints.
- Put ep-03 on DHCP with a link-local fallback, the way most laptops
  behave, with rsw-01's DHCP server still on:
  sudo vela-fault plant dhcp-no-answer --auto-clear 120
- Print the round cards and the user cards (one user card per fault,
  given to the crew playing users).

Plant one round at a time, all three faults of the round together, after
the crew has its Part 1 normal numbers. Crew B (or range control) plays
the users with the user cards.

### Round one

| Fault | Plant | User card |
|---|---|---|
| Dead port | Switch off ep-02's port on sw-01 (there's no spare port to move the cable to): :global velaFault "port-off"; :global velaFaultPort "ether3", then /import file-name=rsw-fault.rsc. Jiggle the cable so it looks touched | "The office computer says no network. I didn't touch anything. Well, I moved the desk a bit." |
| DHCP server off | On rsw-01: :global velaFault "dhcp-off", then /import file-name=rsw-fault.rsc. Then on ep-03: sudo nmcli connection down vela-lab and up again, so it asks for a new address | "My laptop connects but nothing works. It shows a weird address starting with 169." |
| Slow link with a big transfer | On ep-01: sudo vela-fault plant slow-link, then start iperf3 -c 10.44.0.70 -t 600 from ep-01 | "The internet is SO slow. Pages take forever and the order upload never finishes." |

### Round two

| Fault | Plant | User card |
|---|---|---|
| Cable pulled | Unplug ep-02's cable at the endpoint end and leave it lying next to the port | "My computer lost the internet. The little light on the back is off, if that helps?" |
| Network adapter off | On ep-01's own screen and keyboard: sudo ip link set eth0 down (until the adapter-off fault is built into vela-fault) | "Mine was working ten minutes ago and now it says disconnected. The cable looks fine." |
| Laptop in a weak-signal spot | Move ep-04 to the farthest spot range control allows, or behind a metal cabinet | "On the laptop in the back room, pages start loading and then give up." |

**Reset after each round:** undo each fault with its line (rsw-fault with
:global velaFaultAction "clear", sudo vela-fault clear all, sudo ip link set
eth0 up, re-seat cables, put ep-04 back).

**Reset (whole phase):** put ep-03 back on its fixed address
(sudo vela-fault clear all), check every endpoint with sudo vela-check and
rsw-01 and sw-01 with rsw-check.

## Phase 2 range card: map the shared network

**Before class**

- Bench in **LIVE** mode. ep-04 provisioned and on vela-lab at 10.44.0.64.
- The read-only "lab-read" RouterOS user on rsw-01, sw-01 and ap-01, added
  by the lab-read.rsc script (set the velaLabReadKey and velaLabReadAction
  globals, password from the instructor packet). It can also be added by
  hand if needed: /user add name=lab-read group=read password=... on each.
- **The undocumented device:** the device the instructor packet names,
  cabled to sw-01 ether4 with no label, powered on before students arrive.
- Tape over rsw-01's port labels.

**Reset:** unplug the undocumented device, peel off the tape, remove the
lab-read user if you added it by hand (/user remove lab-read).

## Phase 3 range card: computer lab disconnected

**Before class**

- Bench in **LIVE** mode, ep-02 on sw-01 ether3, ep-04 on vela-lab.
- Save rsw-01's and ap-01's provisioned settings (/export file=provisioned)
  if they aren't saved already.
- Add the team's full-access RouterOS user on rsw-01 and ap-01.
- Plant the team's mix from the instructor packet and hand out its user
  report cards, one per symptom.

### The fault list for "design an incident" (Part 4)

Crews pick three from this list, at least one that needs two fixes and one
whose symptom misleads. They write the user cards; range control approves
the plan and plants it.

| Fault | Where | Plant with |
|---|---|---|
| Port switched off | rsw-01 or sw-01 (never ether1 or ether2) | rsw-fault port-off with velaFaultPort |
| DHCP server off | rsw-01 | rsw-fault dhcp-off, then renew on an endpoint |
| Wi-Fi off | ap-01 | rsw-fault wifi-off |
| Busy CPU | any endpoint | vela-fault plant busy-cpu |
| Memory hog | any endpoint | vela-fault plant memory-hog |
| Full disk | any endpoint | vela-fault plant full-disk |
| Slow link | any endpoint | vela-fault plant slow-link |
| Wrong mask | one endpoint | vela-fault plant wrong-mask --auto-clear 60 |
| Duplicate address | one endpoint copies another | vela-fault plant duplicate-address --as 10.44.0.61 --auto-clear 60 |
| No DHCP answer | one endpoint | vela-fault plant dhcp-no-answer --auto-clear 60 |
| Cable moved or pulled | any wired device except adm-01 | by hand |
| Adapter off | any endpoint | by hand on its screen: sudo ip link set eth0 down |

Two faults on the same device count as "needs two fixes". A misleading
symptom is one where the user's words point at the wrong layer, for
example a slow link reported as "the Wi-Fi is broken".

**Reset:** restore rsw-01 and ap-01 from their saved settings
(/import file-name=provisioned.rsc after a reset, or System, Backup if
you saved a backup), remove the team's RouterOS user, sudo vela-fault clear
all on every endpoint, re-seat cables, and run every check script to READY.
