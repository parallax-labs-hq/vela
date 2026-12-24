# 0004. Classroom Wi-Fi lab: student workstations on two networks

- **Status:** Accepted by parallax 2026-12-16 (drafted 2026-12-14). Nothing built yet; school IT's written approvals are still needed before any student uses it (SPEC Q27)
- **Date:** 2026-12-14
- **Phase:** 6 (Classroom), and the hardware runs ADR 0001's benchmarks need
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

## Context

The student lab machines each have an Ethernet port and Wi-Fi. parallax's
plan (2026-12-13): the **school network stays on Ethernet** for internet,
sign-in and everything else students already use, and the **lab Wi-Fi**
carries only the traffic between students and Vela. ADR 0001's Pi
benchmarks (tests 1, 2 and 6) wait for this lab, because they need many
real clients rather than synthetic load.

A machine connected to two networks at once is **dual-homed**. Done
carelessly, a dual-homed machine can join the two networks together: lab
traffic leaks onto the school network, or school traffic reaches the lab.
Either would break hard rule 1 (Vela watches only the lab network) and
could break school IT policy.

Constraints:

- **Hard rule 1.** Vela captures only the lab network. Nothing about the
  design may put a sensor on, or a route to, the school network.
- **Hard rule 2.** RED tooling stays in the sandbox on the Vela server.
  Student workstations never run RED tools against the lab Wi-Fi, because
  the same machines sit on the school network.
- **School IT.** The workstations are school-managed, and many districts
  ban access points they did not install. Written approval comes before any
  hardware goes in the room.
- **Reuse.** Same addresses as every other lab (10.44.0.0/24, router .1,
  Vela server .10, ap-01 .3, sensors .21 up, DHCP pool .200 to .254).

## Options considered

### Option A: lab Wi-Fi with no gateway (chosen)

- rsw-01 (the closed lab router) runs ap-01 as a plain access point with
  one SSID. rsw-01's DHCP server hands out **an address only: no gateway,
  no DNS server**. The workstation keeps its single default route on the
  school Ethernet, so internet and school services work exactly as before,
  and the only thing reachable over the Wi-Fi is the lab subnet.
- Students open the dashboard by address (http://10.44.0.10:8040).
- **Client isolation** on ap-01: workstations can't reach each other over
  the lab Wi-Fi, only the wired lab (Vela server, lab targets). School
  laptops are never exposed to each other through the lab.
- sen-N1 watches ap-01's switch port through a **mirror port** on rsw-01,
  using a second Ethernet port (USB adapter) with no address, so its main
  port stays free for sending events to the Vela server (answers SPEC Q25
  for this lab).
- Pros: no change to how the school network works; nothing routes between
  the two networks; the sensor sits only on lab ports; cheap (cAP ax, a USB
  Ethernet adapter).
- Cons: needs school IT's written OK for the access point and for school
  machines joining a non-school SSID; the Wi-Fi PSK is shared by the class.

### Option B: lab on Wi-Fi only (Ethernet unplugged)

- Workstations leave the school network during lab time.
- Pros: no dual-homing at all.
- Cons: no internet, no school sign-in or LMS during class; students lose
  their normal tools. Kept as the fallback if school IT says no to A.

### Option C: lab over a second wired port

- A USB Ethernet adapter per workstation into a lab switch.
- Pros: no access point to approve; no shared Wi-Fi key.
- Cons: a cable and adapter per seat, a 24-port switch the school has not
  bought yet. Same no-gateway rule as A. Worth revisiting once the CRS326
  arrives.

## Decision

Option A, accepted by parallax 2026-12-16. School IT's written approval
is still required before students use it (SPEC Q27).
The guide is [docs/setup/classroom-wifi.md](../setup/classroom-wifi.md)
(draft).

## Consequences

- Easier: students use the machines they already sit at; ADR 0001's
  benchmarks get real multi-client traffic.
- Harder: every workstation must pass the **two-network check** (guide
  step 12) before the class uses the lab, and again after any school image
  update. The check proves: exactly one default route (school Ethernet), no
  IP forwarding, no network bridge, and Mobile hotspot off.
- Vela will record the workstations' own Wi-Fi chatter (their Windows
  device names in name-lookup broadcasts, for example). That is LIVE data:
  it stays on the Vela server and never goes in a repo (hard rule 3).
- Follow-up: a bridge-firewall rule set on rsw-01 so Wi-Fi clients reach
  only the Vela server and lab targets, not the admin console or the
  sensor's management port (open item; not needed for the first run
  because those devices have no services students can use without
  credentials).
- **Follow-up built 2026-12-24:** the rule set is
  [school-guard.rsc](../../scripts/routeros/school-guard.rsc), turned on in
  step 9 of the guide. Wi-Fi clients reach only vela-01 and the practice
  target (not their ssh), and nothing else, sen-RT1 included, reaches them.
  It is a switch, not part of provisioning, because some labs put other
  devices on ether6. Tested on a virtual RouterOS 7.24.8 router; not yet run
  on the RB5009 or cAP ax. Cost: ap-01's traffic goes through rsw-01's
  processor instead of its switch chip; nothing runs on a Pi.
- To verify on the bench (first run): that RouterOS sends no router option
  when the DHCP network's gateway is empty; that the RB5009 mirrors ap-01's
  port in both directions; that client isolation blocks Wi-Fi-to-Wi-Fi
  traffic on the cAP ax.

## Hard-rule check

- [x] LIVE monitors only the lab network: sen-N1 captures a mirror of
      ap-01's lab port; no sensor touches the school network, and no route
      joins the two.
- [x] RED tooling cannot reach outside the sandbox: RED stays in the Vela
      server's sandbox; workstations run no RED tools on the lab Wi-Fi.
- [x] No LIVE data ends up in the repo: the guide uses only the lab
      addressing plan.
- [x] Fits within Pi 5 resource limits: sen-N1's load is a class of
      browsers plus lab exercises; measuring it is the point of ADR 0001's
      benchmarks.
