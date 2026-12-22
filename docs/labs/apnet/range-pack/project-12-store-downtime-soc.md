# Range pack: Project 12, Store downtime SOC

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 12: Store downtime SOC](../project-12-store-downtime-soc.md). The
> event timings, the incident script and its staff report cards, and every
> answer note are in the instructor packet.

## Phase 1 range card: when networks fail

**Before class**

- Bench in **LIVE** mode, every agreement on file, the instructor present.
- Save an export of rsw-01 for the team to compare:
  /export file=before-events (on rsw-01, New Terminal).
- Put the practice file on ep-02 (below).
- Print the twelve event cards (one set per crew) and the three
  organizations.

### Twelve event cards (Part 0)

Sort each into confidentiality (C), integrity (I) or availability (A).
Some fit two: argue it out and write your reason.

| # | Event |
|---|---|
| 1 | The G&G Shop shows "service unavailable" for twenty minutes during the jersey drop. |
| 2 | A spreadsheet of loyalty members' emails is found on a public file-sharing link. |
| 3 | Someone changes the price of the Harbor Cup jersey from $45 to $4.50 in the shop's admin page. |
| 4 | The café's Wi-Fi goes down when the access point's power supply fails. |
| 5 | A staff member reads another staff member's direct messages over their shoulder. |
| 6 | A virus encrypts the office computer's files and asks for payment. |
| 7 | The router's DHCP lease time is changed and nobody wrote it down. |
| 8 | A flood of requests from many computers slows the shop to a crawl. |
| 9 | A laptop with unencrypted order records is left on the bus. |
| 10 | A tournament bracket file is edited so one team skips a round. |
| 11 | An expired certificate makes browsers warn customers away from the shop. |
| 12 | A copy of the customer database is sent to an outside address at 2 AM. |

### The three events (Part 1)

Run all three during the period, in an order and at times only range
control knows. Note each time on the back of this card.

| Event | Run | Reset |
|---|---|---|
| A file copied across the network | From ep-02 as the practice account: scp ~/practice/gg-loyalty-PRACTICE.csv 10.44.0.63:/tmp/ | On ep-03: rm /tmp/gg-loyalty-PRACTICE.csv |
| A setting changed with no note | On rsw-01: note the lab DHCP server's lease time, then /ip dhcp-server set [find] lease-time=2h (pick a value that differs) | Set the lease time back, or import the before-events export |
| The store stops for ten minutes | On ep-10: sudo docker stop vela-juice-shop, then after ten minutes sudo docker start vela-juice-shop | Confirm the store loads at http://10.44.0.70:3000 |

### The practice file

Made up, harmless, and labeled so nobody mistakes it for real data. On
ep-02, in the practice account's home folder:

```
mkdir -p ~/practice
cat > ~/practice/gg-loyalty-PRACTICE.csv <<'EOF'
# PRACTICE FILE - made up for Vela lab net-p12 - not real people
member_id,gamer_tag,email,points
GG-1001,PierRunner,pier.runner@glitchandgrind.example,1240
GG-1002,FoghornFive,foghorn5@glitchandgrind.example,310
GG-1003,KelpKnight,kelp.knight@glitchandgrind.example,2875
GG-1004,TideTurner,tide.turner@glitchandgrind.example,95
GG-1005,GullOps,gull.ops@glitchandgrind.example,640
EOF
```

### Three organizations (Part 2)

The same ten-minute outage, at three organizations:

1. **Harbor Point Clinic** at 10 AM on a weekday: patients check in on a
   tablet, staff open records and send prescriptions from the system.
2. **A food distributor's warehouse** at the Port of Kestrel Bay at 4 AM:
   trucks load for morning delivery from pick lists on handheld scanners;
   the freezer alarms report over the network.
3. **Foundry Tech High during exam week** at 8:30 AM: students sign in to
   an online exam that starts on a timer for the whole school.

### Events a crew may stage (Part 3)

Each crew picks one for the other crew; range control approves and runs it.
Nothing that needs sen-RT1.

- Copy the practice file to a different endpoint
- Change a different harmless rsw-01 setting (a comment, the router's
  identity, a lease time)
- Stop the store for five minutes
- Switch ap-01's Wi-Fi off for two minutes (rsw-fault wifi-off)
- Fill a disk on an endpoint (sudo vela-fault plant full-disk)
- Change the practice file's points column on ep-02

**Reset (Phase 1):** undo each event, delete the practice folder on ep-02,
and run the check scripts.

## Phase 2 range card: watch the network

**Before class:** **LIVE** mode with the instructor present; rtr-02 reset to
a blank switch for Part 5 (see the
[Project 7 range card](project-07-build-the-makerspace.md#rtr-02-reset-to-blank));
the building walk agreed with the instructor.

The event script (net-event.play in the instructor pack) runs the day's
events on a timeline from sen-RT1: sudo vela-play run net-event. Range
control can also run them by hand from the table below:

| Event | Run by hand |
|---|---|
| Port scan | On sen-RT1, instructor present: sudo vela-play scope net-p12, then the port-scan play |
| Burst of failed SSH logins | On sen-RT1: the guess-ssh play, same scope |
| Unusual transfer | From ep-02, copy a 200 MB file of random bytes to ep-03 with scp |
| Glitch: backup copy | From ep-03, copy a folder to ep-02 at the time a nightly backup would run |
| Glitch: wrong gateway | On one endpoint: sudo vela-fault plant wrong-gateway (it sets 10.44.0.254, which doesn't exist); clear with sudo vela-fault clear wrong-gateway |
| Glitch: slow link | sudo vela-fault plant slow-link on one endpoint |

**Reset (Phase 2):** sudo vela-play scope off on sen-RT1, clear every fault
(sudo vela-fault clear all, sudo vela-zone 0 to undo a hand-set gateway),
delete the copied files, restore rtr-02 from its export, and run the check
scripts.

## Phase 3 range card: store downtime, live

**Before class:** everything in the project's table. The incident script
and the staff report cards are in the instructor packet. Print the twelve
evidence cards.

### Twelve evidence cards (Part 0)

Sort each into C, I or A, and say which log would show it (Vela's alerts,
Vela's flows, the store's own log, rsw-01's log, an endpoint's journal).

| # | Evidence |
|---|---|
| 1 | Forty failed sign-ins to one store account in two minutes, from one address. |
| 2 | The store's response time jumps from 80 ms to 9 seconds. |
| 3 | An order total in the database doesn't match the items in the order. |
| 4 | A connection from the store server to an address it has never talked to, sending 300 MB. |
| 5 | The store's container restarts four times in ten minutes. |
| 6 | A new admin account appears in the store that nobody created. |
| 7 | A scan touches 1,000 ports on the store server in 30 seconds. |
| 8 | A product page now shows a link to an outside site. |
| 9 | A user's saved address is readable by another user's session. |
| 10 | The store's disk fills to 100 percent. |
| 11 | A coupon code works fifty times when it should work once. |
| 12 | Customers' order history is downloaded page by page by one session overnight. |

**Reset (Phase 3):** reset the store, put ep-10 and ap-01 back on their usual
ports, and run every check script to READY.
