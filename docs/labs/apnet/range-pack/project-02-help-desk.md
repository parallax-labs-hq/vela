# Range pack: Project 2, Help desk

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 2: Help desk](../project-02-help-desk.md). Which faults each team
> gets, and the answer notes, are in the instructor packet.

## Symptom cards (Phase 1, Part 0)

Cut apart. For each card, write the likely causes (there can be more than
one) and the tool or command that would prove each.

| # | What the user says |
|---|---|
| 1 | "Everything takes forever to open, even the file browser. The fan sounds normal." |
| 2 | "It says it can't save my file. There's plenty of space, I only have a few documents." |
| 3 | "Websites open fine, but a big download that used to take a minute now takes an hour." |
| 4 | "It was fine this morning. After lunch it got slower and slower, and now the mouse jumps." |
| 5 | "Only one program is slow. Everything else is fine." |
| 6 | "It's slow in the back room but fine at my desk." |
| 7 | "It keeps freezing for a second and then catching up, especially with lots of tabs open." |
| 8 | "It slowed down when the sun hit the window, and the case feels hot." |
| 9 | "Since the update it takes five minutes to start." |
| 10 | "The Wi-Fi icon shows full bars but pages time out." |

## Phase 1 range card: the sluggish endpoint

**Before class:** bench in **LIVE** mode with the authorization on file.
Plant the team's mix on ep-01 from the instructor packet:

```
sudo vela-fault plant busy-cpu slow-link
sudo vela-fault status
```

The mix usually has two faults, so a team that fixes one and stops will
still see slowness. Check the iperf3 server answers on ep-10 (systemctl
status vela-iperf3).

**Reset:**

```
sudo vela-fault clear all
sudo vela-check
```

## Phase 2 range card: join the right network

**Before class**

- Bench in **TEST** mode. On ep-04, forget vela-lab
  (nmcli connection delete vela-lab) so it has no saved network.
- **The lookalike:** set the practice router's Wi-Fi name to **vela_lab**
  (an underscore where the real one has a hyphen), WPA2-Personal, any
  passphrase only range control knows. No cable to anything. Keep it at
  least as close to ep-04 as ap-01, so the signals look alike.
- **The vela-lab passphrase** for step 2: range control writes it on the
  board for this phase and wipes it afterward. It is never printed in the
  repo or on this card.
- Start the speed test server on ep-02: iperf3 -s.

**Reset:** stop iperf3 on ep-02 (Ctrl+C). Power off the practice router and
factory reset it. Leave ep-04 joined to vela-lab.

## Phase 3 range card: the help desk fault deck

**Before class:** bench in **TEST** mode. Print the deck below, one card
per fault, user card on the front, plant and reset on the back. Range
control (or crew B with range control) plants each one only when its
ticket opens. One fault at a time.

| Fault | Plant | The user card says | Reset |
|---|---|---|---|
| High CPU | On ep-01: sudo vela-fault plant busy-cpu | "My computer has been crawling since this morning. I didn't install anything." | sudo vela-fault clear busy-cpu |
| Full disk | On ep-01: sudo vela-fault plant full-disk | "It won't let me save the shift schedule. It just says it can't write the file." | sudo vela-fault clear full-disk |
| Memory pressure | On ep-01: sudo vela-fault plant memory-hog | "Switching between programs takes ages and it keeps freezing for a second." | sudo vela-fault clear memory-hog |
| Slow link | On ep-01: sudo vela-fault plant slow-link | "Pages load OK but the menu photos take forever to upload to the shop." | sudo vela-fault clear slow-link |
| Wrong Wi-Fi password saved | On ep-04: change the saved passphrase in the vela-lab profile to a wrong one (nmcli connection modify vela-lab wifi-sec.psk with any wrong value), then nmcli connection up vela-lab | "The laptop says it can't connect to the Wi-Fi. It worked yesterday. Someone changed something?" | Put the real passphrase back (range control types it) and nmcli connection up vela-lab |
| Weak signal spot | Move ep-04 to the farthest spot range control allows, or behind a metal cabinet | "It's fine at my desk, but in the back room it drops and crawls." | Put ep-04 back in its usual spot |

After each ticket closes, range control checks the fault is really gone
(sudo vela-fault status, or the user's test) before the next one opens.

**Reset:** sudo vela-fault clear all on ep-01 and ep-04, put ep-04 back in
its spot on vela-lab, and run sudo vela-check on both to READY.
