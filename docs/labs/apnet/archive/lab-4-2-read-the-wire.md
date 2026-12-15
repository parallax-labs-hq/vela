# Lab 4.2: Read the wire

> **Archived 2026-12-15: review material.** Now part of [Project 10: Read the wire](../project-10-read-the-wire.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Network analysts don't guess what a network is doing: they read it. In
this lab your team makes ordinary traffic on purpose (a ping, a web page,
a sign-in), captures it, and takes it apart layer by layer, using only
the command line and a packet capture. By the end you can point at any
packet and say which layer each part belongs to and why it's there.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 5 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Name the layers of the TCP/IP model, top to bottom.
2. What does a port number tell the computer that receives a packet?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What does each header in a packet do, and which layer adds it?
2. Which protocols work without a gateway, and which need one?
3. What can anyone on the path read in an unencrypted sign-in?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: protocols, the OSI and TCP/IP models |
| 2 | Part 1. The CLI tour |
| 3 | Part 2. Take a packet apart |
| 4 | Part 3. Pick the approach |
| 5 | Debrief, then the unit's practice questions |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ops-01 | **Your analyst seat**: the CLI and Wireshark | 10.44.0.91 |
| ep-10 | **The web store** (Parallax Supply Co., TCP 3000) | 10.44.0.70 |
| ep-01 | A second host to talk to | 10.44.0.61 |
| rsw-01 | The router: its own CLI is part of the lab | 10.44.0.1 |
| sen-N1, vela-01 | The station's view of the same traffic | 10.44.0.21, 10.44.0.10 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench) runs in LIVE mode |
| ops-01 | Provisioned with Wireshark, and the team's account in the wireshark group so it can capture ([Provision ops-01](../../../setup/provision-ops-01.md)) |
| Web store | Reset before class (sudo docker restart vela-juice-shop on ep-10) |
| Access | A read-only RouterOS user on rsw-01 for the team |

## What students learn

- **Layers**: every packet is a stack of headers, each added by one
  layer: Ethernet (data link), IP (network), TCP or UDP (transport),
  and the application's own data.
- **Protocols at work**: ARP finds a MAC address, ICMP carries ping, TCP
  opens a connection with a three-way handshake, HTTP asks for a page.
- **Ports** tell the receiving computer which program gets the data.
- **The CLI** is how analysts work fast, on any device: hosts and
  routers.
- **Plain text is readable by anyone on the path**, so sign-ins need
  encryption.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.2, 4.3 |
| CompTIA Network+ (N10-009) | 1.1, 1.4, 5.5 |
| Cisco CCNA (200-301) | 1.5, 1.10 |

## Steps

### Part 0. Learn it

Open Unit 4 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-4/) (topic 4.2). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Protocols that identify devices and networks: MAC, ARP, IP
  - Protocols that carry and check data: ICMP, TCP, UDP
  - Service protocols: DNS, DHCP, HTTP and HTTPS, FTP and SFTP, and their ports
  - The OSI model's seven layers, the TCP/IP model's four, and how they line up
  - The data unit at each layer: bits, frames, packets, segments and datagrams, data
  - Troubleshooting approaches: bottom up, top down, divide and conquer
- **Practice together:**
  - Put twelve protocol cards on the layer they belong to, in both models.
  - For three symptoms, say which approach you'd start with and why.
- **Briefing.** Answer the briefing questions on your own before Part 1.

### Part 1. The CLI tour

1. **Who am I on the network?** On ops-01, open a terminal and run each
   command. Write what each one tells you and which layer it's about.

| Command | What to find |
|---|---|
| ip -br link | Your network ports and their MAC addresses |
| ip -br address | Your IP address and subnet |
| ip route | Where your computer sends traffic (is there a gateway?) |
| ip neigh | The ARP table: IP to MAC addresses you've learned |
| ss -tn | Your open TCP connections |

2. **Reach out.** Run each and explain the output:

```
ping -c 4 10.44.0.70
tracepath -n 10.44.0.70
curl -v http://10.44.0.70:3000/ -o /dev/null
```

   After the ping, run ip neigh again: what's new, and why?
3. **The router's CLI.** In WinBox on rsw-01, open **New Terminal** and
   run:

```
/ip address print
/ip arp print
/interface print
/ping 10.44.0.70 count=4
```

   Match each to the host command from step 1 that answers the same
   question. Write the framework's generic command next to each pair
   (ipconfig or ifconfig, arp, ping).

### Part 2. Take a packet apart

4. **Start a capture** in Wireshark on ops-01's lab port. Then, with the
   capture running:
   - clear the ARP cache entry and ping ep-10 once:

```
sudo ip neigh flush 10.44.0.70
ping -c 1 10.44.0.70
```

   - open http://10.44.0.70:3000 in Brave
   - on the store, **register a made-up customer** (an email ending in
     .example and a password you never use anywhere else), then sign in

   Stop the capture.
5. **ARP and ICMP.** Filter arp, then icmp. Fill in the layer table for
   one packet of each: source and destination MAC, source and
   destination IP (if any), protocol, and what the packet is for.
6. **The handshake.** Filter tcp.port == 3000. Find the first three
   packets of one connection (SYN, SYN-ACK, ACK). Write each packet's
   flags, sequence numbers and ports. Which port is the server's, and
   which did ops-01 pick?
7. **The sign-in.** Find your sign-in request (Follow, TCP Stream). Can
   you read your made-up password? Write what that means for any site
   that uses plain HTTP, and which protocol fixes it.
8. **The station's view.** In Vela at http://10.44.0.10:8040, find the
   same sign-in. Did the sensor see it? Why or why not? (Think about
   which ports the sensor watches, and where ops-01 and ep-10 plug in.)
9. **The layer poster.** Pick one HTTP packet and draw it as a stack:
   each layer's header, what's in it, and which layer of the OSI and
   TCP/IP models it belongs to.

### Part 3. Pick the approach

- **Three faults.** Range control plants three faults, one at a time, on
  ep-02: for example a pulled cable, a wrong gateway, a stopped web
  service. For each one, before touching anything:
  - write the symptom the user reports
  - choose bottom up, top down or divide and conquer, and say why
  - name the layer you think it's at
- **Work it** and log each test with the layer it checks. Time each
  fault.
- **Swap.** Crew A plants three faults from the range pack (to build)
  for crew B, then the other way round.
- Evidence: the fault table (symptom, approach, layer, tests, time,
  cause).

## Evidence of learning

- The CLI table and explanations.
- The layer tables for ARP, ICMP, the handshake and HTTP.
- The layer poster.

## Safety

- Capture only on the lab port of ops-01. Never capture any other
  network.
- Use made-up sign-in details only. Captures stay on ops-01 and are
  deleted at the end (no captures leave the station).

## Debrief

Answer on your own. Questions 1 to 2 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Pick one packet from today and explain, layer by layer, what each
   header was for. Which header could the packet not live without?
2. ARP and ping both worked without a gateway. Why? What would need a
   gateway?
3. In Lab 1.4 you closed ports on ep-01. Today you watched a port carry a
   real conversation. How does seeing the handshake change how you
   think about an open port?
4. Your password crossed the wire in plain text. If the store's server
   were in another city, how many devices might it pass through, and
   who could read it along the way?
5. Which fault in Part 3 would a different approach have found faster, and why?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| [Provision ops-01](../../../setup/provision-ops-01.md) | Wireshark with capture rights for the team's account | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **Capture rights.** Putting the student account in the wireshark
   group lets it capture on ops-01's port only. OK, or should captures
   come from the station (Vela's packet viewer) instead?
