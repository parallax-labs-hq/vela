# Lab 2.5: Find the weak spots

> **Archived 2026-12-15: review material.** Now part of [Campaign 6: Guard the office](../project-06-guard-the-office.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

A family business runs on an ordinary home router: the one the Internet
company handed over years ago, never touched since. A smart device and
visitors' phones share the same network as the work computer. Your team
audits the router the way an attacker would look at it, shows how one
weak device can reach another, then closes every gap you found and
proves it.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 4
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Has anyone in your home ever changed the router's admin password? How would you know?
2. Why would a smart light bulb on the same Wi-Fi as a laptop be a risk?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What harm can default settings, old firmware and untrusted devices do on a small network?
2. How can an attacker move from one weak device to another (lateral movement)?
3. Which controls close each gap, and how do you prove they work?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: SOHO vulnerabilities and controls |
| 2 | Part 1. The audit |
| 3 | Part 2. One weak device reaches another; Part 3. Close the gaps |
| 4 | Part 4. Crews swap and re-audit; debrief |

## Devices

All of this lab runs on the **practice router's own network**. Nothing
here touches the bench or the school network.

| Device | Job in this lab | Address |
|---|---|---|
| Practice router | **The family's router**: any spare home Wi-Fi router, factory reset | its default |
| ep-03 | **The work computer**, cabled to the practice router (moved from sw-01 for this lab) | from the practice router |
| ep-04 | **The smart device, then the visitor's phone**, on the practice router's Wi-Fi | from the practice router |
| A crew laptop or ops-01 | The auditor's computer, cabled to the practice router | from the practice router |

## Range control: before you start

| Item | Ready when |
|---|---|
| Practice router | Factory reset, default admin login, WPS on, its default Wi-Fi name and password; not connected to any other network |
| ep-03 | Moved from sw-01 ether4 to the practice router; set to DHCP **(vela-fault dhcp-no-answer)** |
| ep-04 | Forgotten from vela-lab, ready to join the practice router |

At the end, factory reset the practice router, move ep-03 back to
sw-01 ether4 with its fixed address, rejoin ep-04 to vela-lab, and run
vela-check on both.

## What students learn

- **Impacts** of SOHO weak spots: unauthorized changes through default
  credentials and settings; data loss or malware from outdated firmware
  or untrusted devices; lateral movement through insecure smart (IoT)
  or guest devices.
- **Controls**: change default credentials, use WPA2 or WPA3, turn off
  WPS, update firmware, isolate IoT devices, add a separate guest
  network.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 2.5 |
| CompTIA Network+ (N10-009) | 4.1, 4.3 |
| Cisco CCNA (200-301) | 5.1, 5.7 |
| AI Education | NET-3 |

## Steps

### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.5). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - default credentials and settings, and why attackers try them first
  - firmware: what an update fixes and why routers are rarely updated
  - WPS: what it was for and why it's a weak spot
  - IoT and guest devices, and lateral movement
  - the guest network: what it isolates
- **Practice together:** for each weak spot, write who could exploit it:
  someone in the house, a neighbor in Wi-Fi range, or anyone on the
  Internet.

### Part 1. The audit

1. **Sign in like an attacker.** On the auditor's computer, open the
   router's page. Use the login printed on its label or in the maker's
   manual. Write how long it took.
2. **Fill in the audit sheet** (range pack, to build) from the router's
   pages: admin password changed? Wi-Fi security type? WPS on? Remote
   management on? UPnP on? Guest network? Firmware version and date?
3. **Firmware.** Look up the maker's newest firmware for this model on
   the maker's own support site, from a school computer (the lab has no
   Internet). How old is the router's version? Find one fix in the
   newer version's release notes.
4. **List the devices.** From the router's client list, which devices
   are connected, and could you tell what each one is from its name?

### Part 2. One weak device reaches another

5. **The smart device.** Join ep-04 to the router's Wi-Fi with the
   default password. Pretend it's a cheap smart plug that nobody
   updates.
6. **Can it reach the work computer?** From ep-04, find ep-03's address
   in the router's client list, then test which services answer:

```
ping -c 3 <ep-03's address>
nc -zv <ep-03's address> 22
```

   Anything a smart device can reach, an attacker who takes over that
   device can reach too. Write what ep-04 could reach.

### Part 3. Close the gaps

7. **Fix every finding** from the audit and log each change:

| Setting | Value |
|---|---|
| Admin password | A new, long passphrase (range card only) |
| Wireless security | WPA3-Personal, or WPA2-Personal (AES) if WPA3 isn't offered |
| Wi-Fi name and passphrase | A unique name that doesn't name the family or the model; a passphrase of 16 characters or more |
| WPS | Off |
| Remote management and UPnP | Off |
| Guest network | On, with "isolate guests" or "allow guests to see each other and access my local network" set to isolate |
| Firmware | Note the update you would install (the lab doesn't load firmware) |

8. **Move the smart device** (ep-04) to the guest network. Repeat step 6.
   What answers now?
9. **Verify the rest:** the old admin login fails, the old Wi-Fi
   password fails, WPS is off on the router's page.

### Part 4. Crews swap and re-audit

10. **Swap.** Range control resets the router for the other crew, who
    repeats Parts 1 to 3. Then each crew audits the other crew's
    finished router with a fresh audit sheet. Anything missed goes on
    the sheet with how to fix it.
11. **Write the family's one-page report**: what was wrong, what you
    changed, what to do every six months.

## Evidence of learning

- Both audit sheets (before and after), and the swap audit.
- The ep-04 reachability notes, before and after the guest network.
- The family's report.

## Safety

- The practice router never connects to the bench, the school network or
  the Internet.
- Only the practice router's own devices are tested, with ping and nc.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which weak spot on the router would do the most harm if an attacker found it, and why?
2. Describe how the smart device could reach the work computer before your fixes, and what stopped it after.
3. Which control was the hardest to prove, and what was your proof?
4. In Lab 1.4 you locked down one device. Which of today's controls protect every device at once?
5. The guest network kept ep-04 away from ep-03. What decides what a guest is allowed to reach, and could you write that down as rules?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Practice router | Any spare home Wi-Fi router with a guest network | have |
| vela-fault dhcp-no-answer | Puts ep-03 on DHCP for the lab and back | built 2026-12-15 (not yet run on gear) |
| Range pack | Audit sheet | **to build** |

## Open questions for parallax

1. **Practice router models.** Labs work best if every team's practice
   router has a guest network with isolation. Do your spare routers all
   have one?
