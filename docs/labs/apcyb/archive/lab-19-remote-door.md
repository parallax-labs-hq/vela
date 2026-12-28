# Lab 19: Remote door

> **Archived 2026-12-15: review material.** Now part of [Campaign 6: Harden the network](../project-06-harden-the-network.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.

A Left Coast Boardshop web developer works from a café and needs the office file server.
The team builds a **VPN** (a WireGuard tunnel) from the engineer's laptop
to the office router, proves on the wire that an eavesdropper on the
café network sees only encrypted packets, and then tests what the VPN
does **not** protect. Allow two class periods (about 100 minutes).

Leans on College Board topics 3.2 (VPN policy) and 1.3 (protecting data
on public networks).

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE on the closed lab network |
| Team | Office side (rsw-01), remote side (ep-03), eavesdroppers (Vela) |
| Devices | rsw-01 (the office router), ep-03 (the engineer's laptop on the "café" zone), ep-02 (the office file server), vela-01, sen-N1, analyst seats |

> **Authorization, isolation, consent.** The "café" is a lab zone. Keys
> are made for this lab and deleted at the end. Never put a lab key on a
> personal device.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- What do you think a VPN app on a phone actually does?
- If your traffic is encrypted, can the café's Wi-Fi owner still learn
  anything about you?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How does a VPN protect traffic between a remote worker and the office,
   and how do you prove it on the wire?
2. What does a VPN not protect, and what policy rules should go with it?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../range-builds.md). A **supervising adult** signs
off LIVE mode.

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Café zone | Range play **zones lab19** puts ep-03 in a "café" zone (10.44.50.63) that reaches only rsw-01's café address (10.44.50.1) and nothing in the office |
| File server | Range play **clinic-server** on ep-02 serves a made-up file listing on port 8000 |
| Baseline | rsw-01's configuration saved as **baseline-lab19** |
| WireGuard on ep-03 | Installed (sudo apt install -y wireguard-tools) |

## What you learn

- A **VPN** wraps traffic in an encrypted tunnel to a trusted endpoint;
  each side proves who it is with keys.
- On the wire, the eavesdropper sees **two addresses, sizes and times**,
  not the content.
- A VPN does **not** fix a fake website, malware on the laptop, or weak
  passwords on the server; a **VPN policy** sets who may connect, from
  what device, and to which systems.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.2.A, 1.3.C, 5.4.A; Network+ 4.3; Security+ 3.2.

## Part A: Before the tunnel (15 minutes)

1. **Show the problem.** The office side temporarily allows ep-03 to
   reach ep-02 port 8000 directly. From ep-03:

   ```
   curl http://10.44.0.62:8000/
   ```

2. **Eavesdrop.** In Vela at http://10.44.0.10:8040, open the Packet
   viewer for ep-03's traffic. Write what you can read. Then remove the
   temporary allow rule.

## Part B: Build the tunnel (50 minutes)

Official manuals: [WireGuard quick start](https://www.wireguard.com/quickstart/)
and [RouterOS WireGuard](https://help.mikrotik.com/docs/display/ROS/WireGuard).

3. **Make ep-03's keys:**

   ```
   wg genkey | tee laptop.key | wg pubkey > laptop.pub
   ```

4. **Office side.** On rsw-01 add a WireGuard interface listening on the
   café address, a tunnel address (10.44.60.1/24), and one peer: the
   laptop's public key, allowed address 10.44.60.63/32. Allow UDP to the
   listen port from the café zone, and forward from the tunnel only to
   ep-02 port 8000.
5. **Remote side.** On ep-03 write /etc/wireguard/wg0.conf with the
   laptop's private key, address 10.44.60.63/24, and rsw-01 as the peer
   (its public key, endpoint 10.44.50.1 and the listen port, allowed IPs
   10.44.0.62/32). Bring it up:

   ```
   sudo wg-quick up wg0
   sudo wg show
   ```

6. **Use it:**

   ```
   curl http://10.44.0.62:8000/
   ```

## Part C: Prove it, and find the limits (35 minutes)

7. **Eavesdrop again** in the Packet viewer.

   **You should see:** only UDP packets between 10.44.50.63 and
   10.44.50.1, with unreadable content.
8. **Test the limits** and write what the VPN did or didn't do for each:
   ep-03 opens a made-up fake sign-in page on the café zone (from the
   range play); the file server is still reachable with a weak password;
   the VPN goes down and the laptop retries in the open.
9. **Write Left Coast Boardshop's VPN policy** (five lines): who gets access, which
   devices, which systems, key handling, and what to do if a laptop is
   lost.

## Evidence of learning

- The before and after captures.
- Every setting on both sides (without private keys).
- The limits test and the VPN policy.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How does a VPN protect traffic between a
   remote worker and the office, and how do you prove it on the wire?
   Cite the evidence that proves your answer.
2. **Mission question 2.** What does a VPN not protect, and what policy
   rules should go with it? Cite the evidence that proves your answer.
3. In Lab 4 HTTPS protected one website on an evil twin. Compare it with
   today's VPN: what does each protect, and when would a worker want both?

## Reset

On ep-03, take the tunnel down and delete the keys:

```
sudo wg-quick down wg0
sudo rm /etc/wireguard/wg0.conf
rm laptop.key laptop.pub
```

Restore **baseline-lab19** on rsw-01 and run range plays
**clinic-server --stop** and **zones --flat**.

## Notes for parallax (draft only)

- New zones 10.44.50.0/24 (café) and 10.44.60.0/24 (tunnel); logged for
  veto. rsw-01 RouterOS v7 includes WireGuard.
- Part B steps 4 and 5 list values, not full commands, on purpose: the
  team works them out from the official manuals. A worked answer goes on
  the instructor site.
