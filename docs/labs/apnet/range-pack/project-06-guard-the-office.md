# Range pack: Project 6, Guard the office

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 6: Guard the office](../project-06-guard-the-office.md). The
> visitor steps for Phase 2 and the answer notes are in the instructor
> packet.

## Phase 1 range card: find the weak spots

**Before class**

- Practice router: factory reset, so it has its default admin login, WPS
  on, and its default Wi-Fi name and password. **Not cabled to anything
  but ep-03.**
- Move ep-03 from sw-01 ether4 to a LAN port of the practice router and put
  it on DHCP: sudo vela-fault plant dhcp-no-answer --auto-clear 120
  (the practice router's DHCP server answers it).
- On ep-04, forget vela-lab (nmcli connection delete vela-lab).
- Print two audit sheets per crew (one for its own router, one for the
  re-audit of the other crew's).
- Write the practice router's model here, and where its default login and
  newest firmware are published: ____________________________________

Between crews (Part 4), factory reset the router again.

### The audit sheet

```
ROUTER AUDIT                    Auditor crew: ____  Date: ________
Router model: ______________   Audited:  [ ] our router  [ ] the other crew's

SIGN IN
  Default admin login worked?        [ ] yes  [ ] no    Time to get in: ____
  Where the login was found:         [ ] label  [ ] manual  [ ] other: ____

SETTINGS (from the router's own pages)              Risk?   Fix
  Admin password changed from default   [ ] yes [ ] no   ____   ______________
  Wi-Fi security type                   ____________     ____   ______________
  Wi-Fi name (SSID) names owner/model?  [ ] yes [ ] no   ____   ______________
  Wi-Fi passphrase 16+ characters?      [ ] yes [ ] no   ____   ______________
  WPS                                   [ ] on  [ ] off  ____   ______________
  Remote management                     [ ] on  [ ] off  ____   ______________
  UPnP                                  [ ] on  [ ] off  ____   ______________
  Guest network                         [ ] on  [ ] off  ____   ______________
    Guests isolated from the LAN?       [ ] yes [ ] no   ____   ______________
  Firmware version and date             ____________     ____   ______________
  Newest firmware on maker's site       ____________
  One fix in the newer release notes    ___________________________________

CONNECTED DEVICES (from the client list)
  Name shown            Address           Could you tell what it is?
  ____________________  ________________  _____________________________
  ____________________  ________________  _____________________________
  ____________________  ________________  _____________________________

WHAT THE "SMART DEVICE" (ep-04) COULD REACH
  Before the fix: ___________________________________________________
  After the fix:  ___________________________________________________

MISSED BY THE FIRST CREW (re-audit only)
  Finding                           How to fix it
  ______________________________    ______________________________
  ______________________________    ______________________________

Signed: ____________  ____________
```

The new admin passphrase the crew sets goes on the team's copy of this
card only, never in the team log or an AI tool.

**Reset:** factory reset the practice router, move ep-03 back to sw-01
ether4 and clear its fault (sudo vela-fault clear all), rejoin ep-04 to
vela-lab, and run sudo vela-check on both.

## Phase 2 range card: guard the network

**Before class**

- Bench in **LIVE** mode with the authorization on file and the
  instructor present.
- Move ep-01 to sw-01 ether3; plug sen-RT1 into rsw-01 ether4 (the lobby
  guest port).
- Load the guest network lab profile (still to build: rsw-lab net-2-6),
  then move sen-RT1 and ep-04 into the guest subnet:
  sudo vela-zone 4 on each.
- Save rsw-01's and ap-01's provisioned settings if they aren't saved.
- Run the visitor steps from sen-RT1 at the times the instructor packet
  gives.

**Reset:** restore rsw-01 and ap-01 from their saved settings,
sudo vela-zone 0 on sen-RT1 and ep-04, put ep-01 and sen-RT1 back on their
usual ports, and run every check script to READY.
