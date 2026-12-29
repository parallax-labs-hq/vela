# Red vs blue score

> Panel id: team-score. The name is a default a lab can rename in Vela.

## What this tool is

One round at a time: red attacks, blue calls what it sees, and the white team marks both. Vela keeps the score and the detection coverage of each team.

| Score | Points |
|---|---|
| Red: an objective reached | 3 |
| Blue: a red step called within 5 minutes | 1 |
| Blue: an objective red tried and did not reach | 2 |
| Blue: a response out of proportion | points off, set by the white team |

| Who | Signs in as | Does |
|---|---|---|
| White team | admin | Starts the round, logs red's steps, matches blue's calls, marks the objectives, ends the round |
| Blue team | analyst | **Call it**: what they see, and the alert it is based on |
| Red team | nobody | Tells the white team each step, with proof |

Fill in the technique (T1046) and the target of a step, and Vela finds the first matching alert by itself. **Report for the write-up** lists every finished round with its gaps.

## Manuals and references

- [NIST SP 800-115: technical security testing](https://csrc.nist.gov/pubs/sp/800/115/final)
- [MITRE ATT&CK: Enterprise techniques](https://attack.mitre.org/techniques/enterprise/)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 2.1.G | Defense in depth |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | Skill 3.D | Detect and classify cyberattacks by analyzing digital evidence |
| [CompTIA Security+ SY0-701](https://www.comptia.org/en-us/certifications/security/) | 4.8 | Incident response activities |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Key terms

| Term | Meaning |
|---|---|
| White team | The referees. They open and close each round and settle disputes. |
| Objective | What red tries to reach. It counts only with evidence. |
| Gap | A red step with no alert and no call. |
| Rules of engagement | The written limits red signs before a round. |

## Questions to ask

- Which red step did nobody see, and what would have caught it?
- How long did blue need, and what slowed it down?
- Did a response hurt users more than the attack?

## Instructor notes

Turn sign-in on first. While a round is open, only admins see red's steps. Log each step as it happens, because the five minutes count from there.
