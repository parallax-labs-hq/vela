# Lab 4.3: Command line operator

> **Archived 2026-12-15: review material.** Now part of [Project 10: Read the wire](../project-10-read-the-wire.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The analysts on the night shift don't have a mouse. They work on remote
servers through a command line: finding files, reading help pages and
moving evidence safely from one machine to another. Your team learns to
do the same: a scavenger hunt through a server's folders, a secure file
transfer of what you find, and proof, from your own capture, of why the
old way of moving files is a risk.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 5
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Why would anyone use a text command line when a screen with windows and icons exists?
2. When you send a file to someone, who else might be able to read it on the way?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How do you read a command line prompt and path, and build a command from its parts?
2. How do you find your way around a system and get help without leaving the command line?
3. How do you move files securely between machines, and why does it matter?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: prompts, paths, syntax, help |
| 2 | Part 1. The scavenger hunt |
| 3 | Part 2. Move it securely |
| 4 | Part 3. Why not plain FTP; Part 4. Crews build a hunt for each other |
| 5 | Part 4, continued; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ep-02 | **The remote server**, with the hunt's folders (sw-01 ether3) | 10.44.0.62 |
| ops-01 | **Your seat**: terminal, ssh, sftp, Wireshark | 10.44.0.91 |
| A Windows computer | Any school Windows computer, for the Windows command prompt | not on the lab network |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-02 | A practice account (analyst) with the hunt's folders and files from the range pack **(to build: a hunt script that builds and removes them)** |
| Capture | The synthetic FTP capture from Vela's [synthetic captures](../../../../scenarios/) **(to build)** on ops-01 |

At the end, remove the practice account and its files from ep-02.

## What students learn

- **Prompts and paths**: on Linux, paths start at / and a $ prompt means
  a normal user; on Windows, paths start with a drive letter and the
  prompt ends in >.
- **Command syntax**: command, options, arguments.
- **Moving around**: pwd, ls (with -a and a path), cd (into a folder,
  .., ~ and /), and dir on Windows; **help** with help and man.
- **Secure file transfer** with SFTP over SSH: sftp user@host, then ls,
  cd, pwd, get and put in the session, and why FTP isn't safe.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.3 |
| CompTIA Network+ (N10-009) | 1.4, 5.5 |
| Cisco CCNA (200-301) | 1.5 |

## Steps

### Part 0. Learn it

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

### Part 1. The scavenger hunt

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

### Part 2. Move it securely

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

### Part 3. Why not plain FTP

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

### Part 4. Crews build a hunt for each other

10. **Build it.** Each crew writes a five-clue hunt for the other crew on
    paper, using at least one hidden file, one man page question and one
    SFTP get. Range control loads it onto ep-02 with the hunt script.
11. **Run it.** Swap and solve. Time each crew.

## Evidence of learning

- The clue paths and the hunt report.
- The Windows prompts.
- Notes on both captures.

## Safety

- Only the practice account on ep-02; no other accounts or machines.
- Never put a real password into a lab file.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Take one command you typed today and label its command, options and arguments.
2. How did you find the hidden clue, and the option you needed from the manual?
3. What could you read in the FTP capture that you couldn't in your SFTP capture?
4. In Lab 4.2 you read packets by layer. At which layer does SFTP's protection start?
5. Every remote server you reached today was on the same network as you. What happens to a request that has to cross several networks to arrive?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Hunt script | Builds and removes the practice account, folders and clues on ep-02 | **to build** |
| Synthetic FTP capture | A made-up FTP login and transfer, built in the sandbox | **to build** |

## Open questions for parallax

1. **Windows prompt.** Is a school Windows computer fine for step 5, or
   should the lab use adm-01 with range control watching?
