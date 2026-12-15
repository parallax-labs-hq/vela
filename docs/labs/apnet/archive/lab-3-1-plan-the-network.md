# Lab 3.1: Plan the network

> **Archived 2026-12-15: review material.** Now part of [Project 7: Build the makerspace](../project-07-build-the-makerspace.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

A community makerspace is moving into a bigger building: staff offices,
a workshop full of machines, a classroom, a lounge for members and
visitors, and a plan to add an AI assistant that helps members with
their projects. Before anyone buys a cable, they want a plan: which
devices, how each connects, how many access points and switch ports,
and what the AI assistant will cost the network. You interview the
"client", measure real gear to back up your numbers, and write the plan.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 5
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. How many people can share one Wi-Fi access point before it gets slow? Guess, and say why.
2. When you use an AI chatbot, where do you think the computing happens?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Which endpoint devices fit which users, and why?
2. How do you decide between wired and wireless, and how many access points and switch ports you need?
3. How does adding an AI service, in the cloud or on a local server, change the plan?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: endpoints, connections, capacity, AI services |
| 2 | Part 1. Interview the client |
| 3 | Part 2. Measure real gear |
| 4 | Part 3. Write the plan |
| 5 | Part 4. Design review, crews swapped; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ap-01 | **One access point to measure** | 10.44.0.3 |
| ep-04 | A Wi-Fi client | 10.44.0.64 |
| ep-01, ep-02 | Wired clients and the test server | 10.44.0.61, .62 |
| rsw-01, sw-01 | Switches to count ports on | 10.44.0.1, .2 |
| ops-01 | **Your seat**: ssh, WinBox (read only), Vela | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), TEST mode |
| Client cards | The makerspace role cards from the range pack (to build): director, workshop lead, teacher, front desk, a member |
| Speed test | iperf3 on the endpoints (built into vela-setup) |

## What students learn

- **Endpoints for roles**: laptops for multitasking, tablets and phones
  for quick mobile access, high-performance machines for low-latency
  work, wired desktops for management and local servers.
- **Connections**: wireless for guests and mobile users (roughly 30 to
  50 phones, or up to 20 computers, per access point), wired for
  reliability, low latency and big transfers; enough switch ports, with
  room to grow.
- **An AI service** changes the plan: a cloud AI uses Internet bandwidth
  and adds delay; a local model needs server hardware and internal
  bandwidth.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 3.1 |
| CompTIA Network+ (N10-009) | 1.6, 2.3 |
| Cisco CCNA (200-301) | 1.2, 1.11 |
| AI Education | NET-6 |

## Steps

### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.1). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - endpoints for roles, with one example user for each
  - wired or wireless: reliability, latency, big transfers, mobility
  - access point capacity rules of thumb, and why they're only rules of thumb
  - counting switch ports, uplinks and room to grow
  - cloud AI and local AI: what each one needs from the network
- **Practice together:** for a small café (owner, two staff, thirty
  customers), list the endpoints and connections in five minutes.

### Part 1. Interview the client

1. **Crew B plays the client** using the role cards; crew A interviews.
   Ask each role: who uses the space, what they do, which devices they
   bring, what must never be slow, what's private. Take notes.
2. **Swap**: crew A plays the client for crew B with the same cards
   (each role answers a little differently; that's normal).
3. **Requirements list**: each crew writes every requirement, its user
   group, and a count now and in two years.

### Part 2. Measure real gear

4. **One Wi-Fi client.** Measure ep-04's throughput to ep-02 near ap-01:

```
iperf3 -c 10.44.0.62 -t 10
```

5. **Share it out.** Assume the access point's capacity is shared evenly.
   With your number, how much would each of 20 laptops get? 40 phones?
   Is that enough for each user group's tasks?
6. **Wired.** Measure ep-01 to ep-02 the same way. How many times faster
   is it, and which users need that?
7. **Count ports** on rsw-01 and sw-01: total, used, free. How many
   bench devices could you add before you'd need another switch?
8. **The AI assistant.** The range card gives two options: a cloud AI
   (about how much upload and download per question, and the round-trip
   delay to the provider) and a local model on a server in the building
   (server size, and the traffic between members and the server). For
   each option, estimate the network traffic for 30 members asking 10
   questions an hour.

### Part 3. Write the plan

9. **The plan** holds:
   - the device list by user group, with the reason for each endpoint
   - wired or Wi-Fi for each group, with a reason
   - number of access points and where, using your measurements
   - switch ports needed now and in two years, and how many switches
   - the AI assistant: cloud or local, the bandwidth and hardware it
     needs, and your recommendation
10. **Optional, with an approved AI tool**: ask for a plan from the
    requirements (no real names or places) and compare it with yours.

### Part 4. Design review

11. **Swap plans.** Each crew reviews the other's plan as the client's
    IT advisor: three questions, one thing missing, one thing they'd
    change. The authors answer in writing and revise.

## Evidence of learning

- The interview notes and requirements list.
- The measurement table and the capacity estimates.
- The plan, before and after review.

## Safety

- Read-only access on network gear; this lab changes no settings.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Pick two user groups and explain why their endpoints differ.
2. How many access points did you plan, and which measurement backs that number?
3. Cloud or local AI: what did each cost the network, and which did you choose?
4. In Lab 2.3a you chose media for single devices. What changed when you planned for a whole building?
5. Your plan puts staff, members and visitors on one network. What would you want to keep apart, and how might a switch do that?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Range pack | Client role cards, AI service figures | **to build** |
| lab-read user | Read-only RouterOS sign-in | **to build** |

## Open questions for parallax

1. **AI service figures.** The range card needs typical numbers for a
   cloud AI request and a small local model on a lab-sized server. Use
   published figures from the providers, refreshed each year?
