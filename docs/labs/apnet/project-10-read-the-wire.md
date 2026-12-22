# Project 10: Read the wire

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-10-read-the-wire.md).

Tidewire's night shift, in [Kestrel Bay](../kestrel-bay.md), works without a mouse. Your team
learns their tools: the command line on remote machines, packet
captures taken apart layer by layer, and the choice of where to start
when something breaks. You finish by moving evidence safely between
machines and proving, from your own capture, why the old way leaks.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 10 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Why would anyone use a text command line when a screen with windows and icons exists?
2. When you send a file to someone, who else might be able to read it on the way?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What do the common protocols do, and where do they sit in the OSI and TCP/IP models?
2. How do you choose a troubleshooting approach (bottom up, top down, divide and conquer) from the symptoms?
3. How do you work and move files securely at the command line, and why does it matter?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [Read the wire](#phase-1-read-the-wire) | Topic 4.2 | 5 |
| 2. [Command line operator](#phase-2-command-line-operator) | Topic 4.3 | 5 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: protocols, the OSI and TCP/IP models |
| 2 | Phase 1: Part 1. The CLI tour |
| 3 | Phase 1: Part 2. Take a packet apart |
| 4 | Phase 1: Part 3. Pick the approach |
| 5 | Phase 1: Phase check: the mission questions so far, and practice questions |
| 6 | Phase 2: Part 0. Learn it: prompts, paths, syntax, help |
| 7 | Phase 2: Part 1. The scavenger hunt |
| 8 | Phase 2: Part 2. Move it securely |
| 9 | Phase 2: Part 3. Why not plain FTP; Part 4. Crews build a hunt for each other |
| 10 | Phase 2: Part 4, continued |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.2, 4.3 |
| CompTIA Network+ (N10-009) | 1.1, 1.4, 5.5 |
| Cisco CCNA (200-301) | 1.5, 1.10 |

## Phase 1: Read the wire

Network analysts don't guess what a network is doing: they read it. In
this lab your team makes ordinary traffic on purpose (a ping, a web page,
a sign-in), captures it, and takes it apart layer by layer, using only
the command line and a packet capture. By the end you can point at any
packet and say which layer each part belongs to and why it's there.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ops-01 | **Your analyst seat**: the CLI and Wireshark | 10.44.0.91 |
| ep-10 | **The web store** (the G&G Shop, TCP 3000) | 10.44.0.70 |
| ep-01 | A second host to talk to | 10.44.0.61 |
| rsw-01 | The router: its own CLI is part of the lab | 10.44.0.1 |
| sen-N1, vela-01 | The range's view of the same traffic | 10.44.0.21, 10.44.0.10 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode |
| ops-01 | Provisioned with Wireshark, and the team's account in the wireshark group so it can capture ([Provision ops-01](../../setup/provision-ops-01.md)) |
| Web store | Reset before class (sudo docker restart vela-juice-shop on ep-10) |
| Access | A read-only RouterOS user on rsw-01 for the team |

### What you learn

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

### Steps

#### Part 0. Learn it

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

#### Part 1. The CLI tour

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

#### Part 2. Take a packet apart

4. **Start a capture** in Wireshark on ops-01's lab port. Then, with the
   capture running:
   - clear the ARP cache entry and ping ep-10 once:

```
sudo ip neigh flush 10.44.0.70
ping -c 1 10.44.0.70
```

   - open http://10.44.0.70:3000 in Brave
   - on the G&G Shop, **register a made-up customer** (an email ending in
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
8. **The range's view.** In Vela at http://10.44.0.10:8040, find the
   same sign-in. Did the sensor see it? Why or why not? (Think about
   which ports the sensor watches, and where ops-01 and ep-10 plug in.)
9. **The layer poster.** Pick one HTTP packet and draw it as a stack:
   each layer's header, what's in it, and which layer of the OSI and
   TCP/IP models it belongs to.

#### Part 3. Pick the approach

- **Three faults.** Range control plants three faults, one at a time, on
  ep-02: for example a pulled cable, a wrong gateway, a stopped web
  service. For each one, before touching anything:
  - write the symptom the user reports
  - choose bottom up, top down or divide and conquer, and say why
  - name the layer you think it's at
- **Work it** and log each test with the layer it checks. Time each
  fault.
- **Swap.** Crew A plants three faults from the [range pack](range-pack/project-10-read-the-wire.md)
  for crew B, then the other way round.
- Evidence: the fault table (symptom, approach, layer, tests, time,
  cause).

### Evidence of learning

- The CLI table and explanations.
- The layer tables for ARP, ICMP, the handshake and HTTP.
- The layer poster.

Review version of this phase: [Read the wire](archive/lab-4-2-read-the-wire.md).

## Phase 2: Command line operator

The analysts on the night shift don't have a mouse. They work on remote
servers through a command line: finding files, reading help pages and
moving evidence safely from one machine to another. Your team learns to
do the same: a scavenger hunt through a server's folders, a secure file
transfer of what you find, and proof, from your own capture, of why the
old way of moving files is a risk.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ep-02 | **The remote server**, with the hunt's folders (sw-01 ether3) | 10.44.0.62 |
| ops-01 | **Your seat**: terminal, ssh, sftp, Wireshark | 10.44.0.91 |
| A Windows computer | Any school Windows computer, for the Windows command prompt | not on the lab network |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-02 | A practice account (analyst) with the hunt's folders and files, built by the vela-hunt tool (see the [range pack](range-pack/project-10-read-the-wire.md)) |
| Capture | The synthetic FTP capture from Vela's [synthetic captures](../../../scenarios/) (scenarios/pcaps/synthetic/apnet-p10-ftp.pcap) on ops-01 |

At the end, remove the practice account and its files from ep-02.

### What you learn

- **Prompts and paths**: on Linux, paths start at / and a $ prompt means
  a normal user; on Windows, paths start with a drive letter and the
  prompt ends in >.
- **Command syntax**: command, options, arguments.
- **Moving around**: pwd, ls (with -a and a path), cd (into a folder,
  .., ~ and /), and dir on Windows; **help** with help and man.
- **Secure file transfer** with SFTP over SSH: sftp user@host, then ls,
  cd, pwd, get and put in the session, and why FTP isn't safe.

### Steps

#### Part 0. Learn it

Open Unit 4 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-4/) (topic 4.3). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes, live in a terminal:
  - Linux and Windows prompts and paths
  - command, options, arguments
  - pwd, ls, cd and their shortcuts
  - getting help: man, --help, and help on Windows
  - SFTP and FTP: what each protects
- **Practice together:** read five prompts on the range card and say who
  is logged in, on which machine, in which folder.

#### Part 1. The scavenger hunt

1. **Sign in to the server** from ops-01 with the practice account
   (password on the range card):

```
ssh analyst@10.44.0.62
```

2. **Read the prompt.** Who are you, on which machine, in which folder?
   Confirm with:

```
whoami
hostname
pwd
```

3. **Follow the clues.** The first clue is in your home folder, but it's
   hidden. Find it:

```
ls
ls -a
```

   Each clue names the next folder and a fact you need. Move with cd,
   list with ls, read with cat. Use cd .., cd ~ and cd / at least once
   each. Write down the path of every clue.
4. **Help yourself.** One clue asks for an option you haven't used. Find
   it in the manual without searching the web:

```
man ls
```

5. **Windows too.** On a school Windows computer, open Command Prompt.
   Use cd, dir and help to find your way from your user folder to the
   Windows folder and back. Write the prompt you see at each step.

#### Part 2. Move it securely

6. **Get the evidence.** The last clue names a file to collect. Start
   an SFTP session from ops-01:

```
sftp analyst@10.44.0.62
```

   Inside the session, use pwd, ls and cd to reach the file, then:

```
get <file name from the clue>
```

7. **Put your report back.** On ops-01, write a short file naming each
   clue's path, then send it to the server's reports folder:

```
put hunt-report.txt
```

   Leave the session with exit. Check from ssh that the file arrived.

#### Part 3. Why not plain FTP

8. **Capture your own SFTP.** On ep-02, capture while a crewmate repeats
   step 6:

```
sudo tcpdump -n -i eth0 -w sftp.pcap port 22
```

   Copy sftp.pcap to ops-01 with sftp (get) and open it in Wireshark.
   Can you read the password or the file's contents?
9. **Open the FTP capture.** On ops-01, open the synthetic FTP capture.
   Follow the TCP stream. What can you read now? Write one sentence on
   what an attacker on the network would get from each.

#### Part 4. Crews build a hunt for each other

10. **Build it.** Each crew writes a five-clue hunt for the other crew on
    paper, using at least one hidden file, one man page question and one
    SFTP get. Range control loads it onto ep-02 with the hunt script.
11. **Run it.** Swap and solve. Time each crew.

### Evidence of learning

- The clue paths and the hunt report.
- The Windows prompts.
- Notes on both captures.

Review version of this phase: [Command line operator](archive/lab-4-3-command-line-operator.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### Layer tables and poster

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Fields | Missing or wrong | Most fields right | Every field right for ARP, ICMP, handshake, HTTP | Plus broadcast vs unicast and ephemeral port explained |
| Layers | Not placed | One model only | Both models and data units | Explains why ARP sits between layers |
| Plain text | Not noticed | "We saw the password" | Password seen, HTTPS named as the fix | Plus what Vela could and couldn't see, and why |
| Poster | Missing | Layers listed | Each header's contents shown | Clear enough to teach from |

### Hunt report and capture notes

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Hunt | Fewer than 3 clues | 3 to 4 clues | All 5 clue paths and the file collected | Plus the hunt they wrote for the other crew used every required element |
| Transfer | Not done | get or put only | get and put, report confirmed on the server | Plus the command, options and arguments labeled |
| Security | Missing | "SFTP is safer" | What each capture showed | One-sentence attacker view for each, with the port |

## Safety

- Capture only on the lab port of ops-01. Never capture any other
  network.
- Use made-up sign-in details only. Captures stay on ops-01 and are
  deleted at the end (no captures leave the range).
- Only the practice account on ep-02; no other accounts or machines.
- Never put a real password into a lab file.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. Pick one packet you captured and name the protocol and data unit at each layer.
2. Which fault would a different approach have found faster, and why?
3. Take one command you typed and label its command, options and arguments.
4. What could you read in the FTP capture that you couldn't in your SFTP capture?
5. Every machine you reached was on the same network. What happens to a request that has to cross several networks?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| [Provision ops-01](../../setup/provision-ops-01.md) | Wireshark with capture rights for the team's account | built 2026-12-15 (not yet run on gear) |
| Hunt script | Builds and removes the practice account, folders and clues on ep-02 (vela-hunt) | built |
| Synthetic FTP capture | A made-up FTP login and transfer, built in the sandbox (scenarios/pcaps/synthetic/apnet-p10-ftp.pcap, from make-ftp-capture.py) | built |

## Open questions for parallax

1. **Capture rights.** Putting the student account in the wireshark
   group lets it capture on ops-01's port only. OK, or should captures
   come from the range (Vela's packet viewer) instead?
2. **Windows prompt.** Is a school Windows computer fine for step 5, or
   should the lab use adm-01 with range control watching?
