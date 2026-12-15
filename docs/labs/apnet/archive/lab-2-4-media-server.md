# Lab 2.4: The media server

> **Archived 2026-12-15: review material.** Now part of [Project 5: Office upgrade](../project-05-office-upgrade.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

A family running a small business from home wants two things: a better
home office network design, and a media server so everyone can watch
and share files from any room. Your team asks an AI for a design, finds
what's wrong with it, and fixes it. Then you build the media server for
real on a lab computer and prove it works from the other rooms.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 6
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. How do you decide whether an answer from an AI tool is right?
2. How do the devices in a home share photos or videos with each other today?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What makes a good prompt for a network design, and what mistakes do AI designs make?
2. What does it take to set up a media server that every device can reach reliably?
3. How do you judge a design: performance, ease of setup, wireless coverage, cost?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: prompts, design criteria, file sharing |
| 2 | Part 1. Prompt for a design |
| 3 | Part 2. Critique and fix the design |
| 4 | Part 3. Build the media server |
| 5 | Part 4. Verify from every room |
| 6 | Part 5. The other crew uses it from your guide; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ep-02 | **The media server** (sw-01 ether3) | 10.44.0.62 |
| ep-01 | The office computer (wired) | 10.44.0.61 |
| ep-04 | The laptop in another room (Wi-Fi) | 10.44.0.64 |
| ops-01 | **Your seat**: ssh, the file browser, Vela | 10.44.0.91 |
| vela-01 | Watches the file-sharing traffic | 10.44.0.10 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-02 | File-sharing software installed but switched off, plus a folder of free sample media **(to build: a media add-on for vela-setup: Samba and a few public-domain sample files)** |
| AI | An approved AI tool for the team, or the printed AI design from the range pack (to build) for the no-AI path |

At the end, switch file sharing off on ep-02 and remove the share.

## What students learn

- Writing a **detailed prompt** for a small office or home office
  (SOHO) design, and checking the answer for unrealistic devices,
  setups that are more complicated than needed, wrong IP addressing,
  and choices that are technically right but wrong for this network.
- Judging a design on **performance, ease of setup, wireless coverage
  and cost**.
- Configuring a **media server**: choose the host, enable file sharing,
  organize the files, give it a static address or a name, and verify
  from another device.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 2.4 |
| CompTIA Network+ (N10-009) | 1.4, 3.4 |
| Cisco CCNA (200-301) | 1.10 |
| AI Education | NET-2 |

## Steps

### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.4, and the course's [Lab 2 page](https://ap-networking.parallax-labs.org/unit-2/lab-2/)). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - what goes in a good design prompt: the people, the rooms, the devices, the budget, the limits
  - the four mistakes to look for in an AI design
  - the four ways to judge a design
  - file sharing: a share, its permissions, and how other devices find it
  - why a server needs a fixed address or a name
- **Practice together:** rewrite a vague prompt ("design my home
  network") into a detailed one, without naming any real place or person.

### Part 1. Prompt for a design

1. **The brief.** The range card describes the family: a two-story
   house, four people, a home office, a TV room, a budget. Read it.
2. **Crew A prompts an approved AI tool** with a detailed prompt built
   from the brief. Crew B writes its own design by hand from the same
   brief, without AI. (No AI tool? Crew A uses the printed AI design.)
3. Log the prompt, the answer, and any follow-up prompts.

### Part 2. Critique and fix the design

4. **Hunt the mistakes** in the AI design: unrealistic devices,
   overcomplicated setups, wrong addressing, right-but-wrong choices.
   Mark each one with why it's wrong for this family.
5. **Score both designs** (AI and hand-made) on performance, ease of
   setup, wireless coverage and cost, from 1 to 4 each, with a reason.
6. **One fixed design.** The two crews merge the best of both into one
   design and draw it.

### Part 3. Build the media server

7. **Choose the host.** The design needs a media server. Our lab host is
   ep-02: say why a wired computer with a fixed address suits the job.
8. **Organize the files.** On ep-02, put the sample media into a folder
   structure the family would understand (movies, music, photos), with
   names that sort well.
9. **Enable file sharing.** Turn on the file-sharing service and add one
   read-only share for the media folder. The range card lists the exact
   settings and commands; log each change.
10. **Name and address.** ep-02 already has a fixed address. Check it,
    and check that its name resolves from ep-01:

```
ping -c 2 ep-02.local
```

    If the name doesn't resolve, note it: the address still works.

### Part 4. Verify from every room

11. **From ep-01** (wired): list the share and copy one file. Time the
    copy.
12. **From ep-04** (Wi-Fi): do the same, from two places in the room.
    Compare the times with the wired copy.
13. **Read only means read only.** Try to delete a file over the share.
    What happens?
14. **In Vela**, find the file-sharing traffic. Which port did it use?

### Part 5. The other crew uses it from your guide

15. **Write a one-page guide** for the family: how to reach the media
    server from a computer and from a laptop, and what to do if it
    doesn't show up.
16. **Swap.** The other crew follows your guide on a device they didn't
    set up. Note where they got stuck, and fix the guide.

## Evidence of learning

- The prompt and AI log, the mistake list, the scores, the merged design.
- The media server change log and the verification table.
- The family's guide, after the other crew's test.

## Safety

- The share is read only, and only the sample media goes on it.
- Nothing about a real home, family or address goes into an AI tool.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which mistake in the AI design was hardest to spot, and what did you need to know to see it?
2. What three settings made the media server reachable and reliable for every device?
3. How did the AI design and the hand-made design score, and where did they differ most?
4. In Lab 2.3b you decided which devices needed fixed addresses. Did the AI design get that right?
5. Anyone on the home network can now reach the media server. Who else might be on that network, and should they?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Media add-on | Samba (off by default) and public-domain sample media on ep-02 | **to build** |
| Range pack | The family brief, the printed AI design, the share settings | **to build** |

## Open questions for parallax

1. **Media server software.** A plain Samba share is enough for the
   course. A streaming server (for example Jellyfin) looks more like a
   real home setup but is heavier on a Pi. Which do you want?
