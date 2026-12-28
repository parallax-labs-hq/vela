# Lab 34: Need to know

> **Archived 2026-12-15: review material.** Now part of [Campaign 12: Data at rest](../project-12-data-at-rest.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Part C uses auditd now; Animus file watch *(to build)* would put the
> same alert in Vela.

Left Coast Boardshop's board design team keeps its prototype research on a computer with
**no network connection to the rest of the company**. Researchers,
reviewers and a summer intern all share it. Students set the folder
permissions so each person gets **exactly** the access their job needs,
prove it by signing in as each one, and plant a **honeypot file** that
tells them when someone goes looking where they shouldn't. Allow three
class periods (about 150 minutes).

Leans on College Board Scenario 5A, Protecting Sensitive Data (set at
Left Coast Labs, the shop's design workshop).

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | LIVE (the network carries nothing in this lab; ep-02 stands in for the isolated research computer) |
| Teams | Pairs |
| Devices | ep-02 (the research computer), ops-01 (to sign in), analyst seats |

> **Authorization, isolation, consent.** Only ep-02 and the made-up
> staff accounts and files this lab creates. The "research" is made-up
> text. Act as a staff member only with sudo -u on ep-02, never with
> anyone's real account.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- Who at a school should be able to read student grades, and who should be able to change them?
- How would you know if someone opened a file they shouldn't have?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How does least privilege decide who gets which access, and how do you set and prove it?
2. How can you detect someone reading data they have no reason to touch?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| ep-02 | Range play **research-lab34** creates the made-up staff accounts and groups (table below) and the folders under /srv/research, all owned by root with permissions 777 (the mess students fix) |
| Admin access | Each pair signs in to ep-02 as **sysadmin** (sudo allowed) from ops-01, with its own copy of the tree (/srv/research-PAIR) |
| auditd | Installed on ep-02 (sudo apt install -y auditd) and running |
| Paperwork | Lab agreements on file |

### The made-up staff and folders

| Person (account) | Job | Group |
|---|---|---|
| Ana Ruiz (aruiz) | Lead researcher | research |
| Ben Okafor (bokafor) | Researcher | research |
| Cleo Park (cpark) | Patent reviewer | legal |
| Dev Shah (dshah) | Summer intern | interns |
| Eli Moss (emoss) | IT administrator | it |

| Folder | Holds | Classification |
|---|---|---|
| /srv/research/prototypes | Designs for unreleased boards | Confidential |
| /srv/research/patents | Patent drafts | Confidential |
| /srv/research/handbook | Lab safety handbook | Internal |
| /srv/research/intern-projects | Intern work | Internal |

## What students learn

- Data is protected by its **state** (at rest, in transit, in use) and
  its **classification**.
- **Access control models**: role-based, rule-based, discretionary,
  mandatory, and **least privilege** above all.
- Linux permissions: owner, group, others; read, write, execute; numeric
  (750) and symbolic (u=rwx,g=rx,o=) forms; **ACLs** for exceptions.
- **Detection** for data: access logs and honeypot files.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.1.A, 5.2.A, 5.2.C,
5.2.D, 5.6.A, 5.6.B; Security+ 4.6, 3.3.

## Part A: Decide who needs what (30 minutes)

1. **Write the access matrix**: for each person and folder, none, read,
   or read and write. Justify every "read and write" with the person's
   job.
2. **Choose the model.** Which access control model does your matrix use,
   and where do you need an exception that groups alone can't express?
3. **Classify the data's states.** For the prototype designs, write one
   protection for each state: at rest, in transit (if it ever leaves the
   computer), in use.

## Part B: Set it (50 minutes)

Official manuals: [chmod](https://manpages.debian.org/trixie/coreutils/chmod.1.en.html),
[chown](https://manpages.debian.org/trixie/coreutils/chown.1.en.html),
[setfacl](https://manpages.debian.org/trixie/acl/setfacl.1.en.html),
[getfacl](https://manpages.debian.org/trixie/acl/getfacl.1.en.html).

4. **See the mess.**

   ```
   ls -l /srv/research-PAIR
   ```

   **You should see:** every folder as drwxrwxrwx root root.
5. **Set owner and group** for each folder, for example:

   ```
   sudo chown aruiz:research /srv/research-PAIR/prototypes
   ```

6. **Set permissions** with both forms at least once:

   ```
   sudo chmod 770 /srv/research-PAIR/prototypes
   sudo chmod u=rwx,g=rx,o= /srv/research-PAIR/handbook
   ```

7. **Add the exceptions with ACLs**, for example read-only for the
   patent reviewer on prototypes:

   ```
   sudo setfacl -m u:cpark:rx /srv/research-PAIR/prototypes
   getfacl /srv/research-PAIR/prototypes
   ```

8. **Prove it.** For every cell of your matrix, test as that person:

   ```
   sudo -u dshah ls /srv/research-PAIR/prototypes
   sudo -u bokafor touch /srv/research-PAIR/prototypes/test.txt
   ```

   Fill a proof table: person, folder, expected, result. Fix any cell
   that doesn't match and test it again.

## Part C: The honeypot file (40 minutes)

9. **Plant a file** nobody has a reason to open, somewhere an insider
   might look:

   ```
   echo "made-up bait" | sudo tee /srv/research-PAIR/patents/2027-launch-pricing.txt
   ```

10. **Watch it.** Tell auditd to record every read of it:

    ```
    sudo auditctl -w /srv/research-PAIR/patents/2027-launch-pricing.txt -p r -k honeyfile-PAIR
    ```

11. **The insider test.** Another pair (playing the curious intern, as
    sudo -u dshah, and the reviewer, as sudo -u cpark) tries to read
    every file in your tree.
12. **Catch them:**

    ```
    sudo ausearch -k honeyfile-PAIR -i
    ```

    **You should see:** a record of who tried to open the bait, when, and
    whether it was allowed.
13. **Weigh detection controls** for the hardware lab: honeypot files,
    full access logging, and file hashes. For each: cost, how fast it
    finds a problem, legal or contract requirements it helps meet, and
    what it would miss.

## Evidence of learning

- The access matrix, the model choice and the data-states table.
- Every command you ran, with the proof table.
- The ausearch record and the detection comparison.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How does least privilege decide who gets which access, and how do you set and prove it? Cite the evidence that proves your answer.
2. **Mission question 2.** How can you detect someone reading data they have no reason to touch? Cite the evidence that proves your answer.
3. Think ahead: permissions protect files at rest on this computer. What else would protect the same research if a copy ever had to travel across a network?

## Reset

Remove the audit rule and the pair's tree, then run range play
**research-lab34 --remove**:

```
sudo auditctl -D
sudo rm -r /srv/research-PAIR
```

## Notes for parallax (draft only)

- Range play research-lab34 *(to build)* creates the made-up accounts,
  groups and folders, one tree per pair.
- Animus file watch *(to build)* would raise the honeypot alert in the
  This machine view instead of ausearch; auditd keeps the lab runnable
  today.
- The made-up staff names are new; logged for your veto.
