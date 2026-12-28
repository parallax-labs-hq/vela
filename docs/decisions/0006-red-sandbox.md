# 0006. The RED sandbox: sealed network plus a firewall fence

- **Status:** Accepted by parallax 2026-12-22 (nothing here is built yet)
- **Date:** 2026-12-22
- **Phase:** 4
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

> **In short.** Keep today's prototype network, and add three things before
> any real attack tool goes in: a firewall fence on the host, fewer
> privileges for the attacker, and a check that refuses to start the sandbox
> if either is missing. Start with five common tools, run from a fixed list
> of missions. No Metasploit yet.

## Context

Hard rule 2 says RED tooling can never reach anything outside the sandbox,
and that the network design enforces it, not a setting on screen. A
prototype has been in the repo since 2026-12-12, off by default. It runs a
practice target (Left Coast Boardshop), a scripted attacker and a normal client. Before
real tools replace the script, two questions need an answer (roadmap,
Phase 4):

1. Is the prototype's network good enough, or does RED need its own network
   namespace with nftables rules?
2. Which real tools are allowed?

Older plans call this record "ADR 0003". That number went to the learning
layer.

**What this record covers:** the sandbox inside the Vela box (TEST mode).
**What it does not cover:** the red-team workstation sen-RT1 on the closed
lab network, which has its own guard, and networks with the Volenti mark
(SPEC Q23).

## What the tests showed

Claude tested on 2026-12-22 in a cloud Linux machine (Docker 29, x86-64),
with a stand-in lab network and lab device. **Not yet tested:** a Pi 5,
Debian 13's own Docker (26.1), or the Suricata and Zeek containers.
"Hand-made packets" means packets the attacker container builds itself to
get around normal routing.

| Test | A. Prototype today | B. Separate namespace | C. Prototype plus fence |
|---|---|---|---|
| Normal connections to the host or lab | Blocked | Blocked | Blocked |
| Hand-made packets, Debian's default settings | Blocked | Not run separately | Not run separately |
| Hand-made packets, one kernel setting changed (reverse-path filter off) | **Reached the host** | Blocked | Blocked |
| The same, with Docker's own firewall rules off | **Reached the host and the lab device** | Blocked | Blocked |
| Mistake: the sandbox bridge gets a host address | **Host reachable** | Not run (the host has no sandbox bridge) | Blocked |
| Mistake: the attacker is joined to a second Docker network | Not run | Docker refuses | **Host reachable** |
| Target still works, traffic can still be captured | Yes | Yes | Yes |
| Container restarts | Nothing to do | **Loses its network cable** | Nothing to do |

What this means:

- The prototype holds on a normal Debian 13 install, but one kernel setting
  is doing more of the work than anyone intended.
- The fourth row matters because the offline installer turns Docker's
  firewall rules off when the iptables command is missing
  (scripts/vela-install.sh). On those boxes the prototype has no second
  layer.
- The attacker's self-check runs only when the scripted attacker starts.
  Real tools would not run it.

## Options considered

### Option A: keep the prototype as it is

- A Docker internal network. The bridge has no address on the host, and
  there is no route out.
- Pros: built, simple, and the sensors already watch it.
- Cons: the gaps above. Not enough for real tools.

### Option B: a separate network namespace

- The sandbox bridge moves into its own namespace, a private copy of the
  network system that the host cannot see into by accident.
- Pros: the strongest network separation of the three. It passed every test
  run on it with no firewall rules at all.
- Cons: Docker does not manage it, so Vela must connect every container by
  hand and again after each restart. Suricata, Zeek and the sensor guard
  must move inside too. More custom code to get wrong and to explain.

### Option C: the prototype plus an nftables fence

- The network stays as it is. A small nftables table on the host drops
  everything from the sandbox bridge to the host, and everything between the
  sandbox and any other network, in both directions.
- Pros: closes the gaps that A showed, does not depend on Docker's own rules,
  and changes nothing for the sensors. Matches ADR 0001, which already plans
  nftables as the second layer.
- Cons: does not cover a container that is joined to a second network by
  mistake, so the start check has to.

All three share the host's kernel. None of them is a virtual machine, and
none protects against a kernel break-out.

## Decision

**Option C,** with these four parts required together:

1. **Fence.** One nftables ruleset in the repo, loaded at boot before Docker
   starts. It matches the sandbox bridge by name, so it is in place before
   the bridge exists. It also drops address lookups (ARP) from the sandbox to
   the host.
2. **Fewer privileges.** RED containers run as a normal user with no Linux
   capabilities, a read-only disk, and memory and process limits. In the test
   this alone stopped hand-made packets. The scripted attacker loses its raw
   network privilege too, so its ping sweep must be rewritten.
3. **Start check.** The sandbox starts only if the fence is loaded, the
   bridge has no host address, and every sandbox container is on the sandbox
   network and no other. It checks again while running and stops the sandbox
   if anything changes.
4. **Fixed missions, no free command line.** Students pick a mission, and
   Vela runs a listed command against a listed sandbox target. The dashboard
   never gets control of Docker. Every run is logged.

**Tools allowed at first.** All are in Debian 13 for both the Pi and PCs, so
they update with the system.

| Tool | What students learn |
|---|---|
| Nmap (connect scans only) | Finding hosts and open services |
| Hydra | Why weak passwords fail, with a short made-up list |
| sqlmap | What SQL injection exposes, on Left Coast Boardshop only |
| ffuf | Finding pages nobody linked to |
| curl | Reading web requests and answers by hand |

**Not allowed for now**

| Tool | Why |
|---|---|
| Metasploit | Runs real exploits, needs about 1 GB of memory, and is not in Debian |
| Raw-packet tools: ARP spoofing, floods, Nmap's half-open scan | Need the privilege that part 2 removes |
| Caldera, Atomic Red Team | Built for whole computers; look again in Phase 5 |
| Anything a student uploads | Cannot be reviewed in advance |

**Look at Option B or a virtual machine again** before allowing Metasploit, a
free command line or student-written code.

## Consequences

- **Easier:** the sensors, the dashboard and scenario 001 keep working as
  they are. The safety rules are short enough to read in class.
- **Harder:** every new mission needs a review and a listed command.
- **Pi cost (estimate):** the fence is a handful of rules. The tools need
  0.3 to 0.5 GB of memory in bursts, as planned in
  [tools-inventory.md](../tools-inventory.md), and use a core while running.
- **The work that follows:**
  1. Build the fence, the start check and the mission runner. Log their names
     in names-to-confirm.md.
  2. Turn the test table above into a repeatable isolation test.
  3. Improve Left Coast Boardshop: its sign-in page and look-alike SSH service do not
     work with Hydra yet.
  4. Run the isolation test on a Pi 5 and a mini PC, for both the online and
     the offline install, before any student uses it.
  5. Update SPEC section 5, tools-inventory.md and the roadmap.

## Hard-rule check

- [x] LIVE monitors only the lab network parallax controls, or an external
      network with the owner's written permission and a scope file (read-only,
      no RED): unchanged. The sandbox runs in TEST only.
- [ ] RED tooling cannot reach outside the sandbox (enforced by
      architecture): the design does this in the cloud test. Tick it after
      the isolation test passes on real gear.
- [x] No LIVE data ends up in the repo: all sandbox data is made up.
- [ ] Fits within Pi 5 resource limits: estimated, not measured.
