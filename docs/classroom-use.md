# Classroom use: authorization and acceptable use

This is documentation, not code (hard rules 4 and 5). It is not legal advice.
Schools should run these items past their own administration and policies.

## Before any LIVE monitoring

LIVE mode watches real network traffic. Before Vela runs in LIVE mode in a
classroom:

1. **Admin sign-off, in writing.** A school administrator approves LIVE
   monitoring of the specific lab network.
2. **Scope is the lab network, or a network whose owner said yes in
   writing.** The lab network is the one the teacher physically controls
   (the Vela station's own access point). An external network needs its
   owner's written permission naming the scope, dates and a contact (see
   [external-networks.md](external-networks.md)); Vela stays read-only there.
   RED runs on it only if the owner also signed a written pen-test
   authorization (the Volenti mark, hard rule 2), under the teacher's
   supervision. Never the district or school network without
   written permission from district IT.
3. **Users know they are being monitored.** Anyone joining the lab network is
   told that traffic on it is monitored for teaching.

## Student acceptable-use agreement (outline)

Every student signs before using Vela. A full template is an open item. At
minimum it covers:

- I will use RED team tools **only inside the TEST sandbox**, or on a
  network my teacher has marked as approved for a pen test, and only on the
  targets my teacher gives me.
- I will not attempt to reach, scan or attack any network or device outside
  the sandbox, including the school network, the lab access point and the
  internet. The only exception is the target list my teacher gives me for an
  approved pen test.
- I will not copy LIVE data (captures, logs, addresses, names) off the station.
- I understand activity in Vela is logged and reviewed by my teacher.
- I will report anything that seems to escape the sandbox, right away.

## Animus: personal machine mode (planned)

Animus, a planned mode, watches one computer instead of a network (SPEC section 3).

- Monitor only machines you own or are authorized to monitor.
- A student's own machine needs that student's written consent (and a
  parent's where school policy requires it), and the student can turn it off.
- It never captures the network the machine is on.
- Host data stays on the machine or the lab server, never in a repo.
- Vela's host sensor will not start until the setting
  VELA_ANIMUS_ACK=owner-or-consent is present, which the administrator sets
  only after confirming ownership or written consent (ADR 0005).

## What Vela enforces technically

The sandbox has no route to the lab AP, the uplink or the school network. This
is enforced by architecture (network isolation), not a UI setting. See
[SPEC.md](../SPEC.md), hard rule 2.

## Checklist

- [ ] Employment agreement checked for outside-work / IP clauses
- [ ] Admin sign-off for LIVE monitoring (date, name, scope)
- [ ] Student acceptable-use agreement drafted and approved
- [ ] Notice posted for anyone joining the lab network
