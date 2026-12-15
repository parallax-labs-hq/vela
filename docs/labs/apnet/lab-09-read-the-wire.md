# Lab 9: Read the wire

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Network analysts don't guess what a network is doing: they read it. In
this lab your team makes ordinary traffic on purpose (a ping, a web page,
a sign-in), captures it, and takes it apart layer by layer, using only
the command line and a packet capture. By the end you can point at any
packet and say which layer each part belongs to and why it's there.

Teams of 2 or 3, two class periods.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Name the layers of the TCP/IP model, top to bottom.
2. What does a port number tell the computer that receives a packet?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What does each header in a packet do, and which layer adds it?
2. Which protocols work without a gateway, and which need one?
3. What can anyone on the path read in an unencrypted sign-in?

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ops-01 | **Your analyst seat**: the CLI and Wireshark | 10.44.0.91 |
| ep-10 | **The web store** (Parallax Supply Co., TCP 3000) | 10.44.0.70 |
| ep-01 | A second host to talk to | 10.44.0.61 |
| rsw-01 | The router: its own CLI is part of the lab | 10.44.0.1 |
| sen-N1, vela-01 | The station's view of the same traffic | 10.44.0.21, 10.44.0.10 |

## Administrator: before class

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode |
| ops-01 | Provisioned with Wireshark, and the team's account in the wireshark group so it can capture **(to build: Provision ops-01)** |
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

### Period 1. The CLI tour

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

### Period 2. Take a packet apart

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
3. In Lab 2 you closed ports on ep-01. Today you watched a port carry a
   real conversation. How does seeing the handshake change how you
   think about an open port?
4. Your password crossed the wire in plain text. If the store's server
   were in another city, how many devices might it pass through, and
   who could read it along the way?
5. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Provision ops-01 | Wireshark with capture rights for the team's account | **to build** |

## Open questions for parallax

1. **Capture rights.** Putting the student account in the wireshark
   group lets it capture on ops-01's port only. OK, or should captures
   come from the station (Vela's packet viewer) instead?
