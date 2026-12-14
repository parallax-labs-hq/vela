# Alert queue

> Panel id: alert-queue. The name is a default a lab can rename in Vela.

## What this tool is

Every alert a sensor raised, newest first. An alert is a rule match, not proof of an attack. The analyst's job is to decide which alerts matter.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [Suricata user guide: rules](https://docs.suricata.io/en/latest/rules/index.html)
- [Suricata user guide: EVE JSON output](https://docs.suricata.io/en/latest/output/eve/eve-json-format.html)

**Standards and references**

- [MITRE ATT&CK: Enterprise techniques](https://attack.mitre.org/techniques/enterprise/)
- [NIST SP 800-61 Rev. 3: incident response](https://csrc.nist.gov/pubs/sp/800/61/r3/final)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 2.1.F | Security controls, including detective controls (IDS, SIEM) |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | Skill 3.D | Detect and classify cyberattacks by analyzing digital evidence |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 4.5 | Monitoring and defending a large network |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 3.2 | Network monitoring technologies |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 4.2 | Types of attacks and their impact on the network |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 1.1 | Role and function of network components |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 5.1 | Key security concepts: threats, vulnerabilities, exploits, mitigation |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Triage in five steps

1. Read the rule name and severity.
2. Find the source and destination on the network map.
3. Check the event stream for what happened just before and after.
4. Look up the ATT&CK technique if one is tagged.
5. Decide: escalate to a case, close as a false positive, or watch.

## Key terms

| Term | Meaning |
|---|---|
| Alert | A sensor rule matched some traffic. |
| Triage | Sorting alerts by how much they matter, then working the top ones first. |
| False positive | An alert on traffic that was actually harmless. |
| IDS | Intrusion detection system: watches traffic and raises alerts. Vela uses Suricata. |
| Severity | How bad the rule's author thinks a match is: LOW, MED, HIGH, CRIT. |

## Questions to ask

- Which device is the source, and which is the target?
- Has this source triggered other alerts in the last ten minutes?
- Is this traffic expected on this network?
- Would you escalate this alert, close it, or watch it? Why?

## Instructor notes

Common misconception: HIGH severity means the attack worked. Severity describes the rule, not the outcome. Pair with the attack techniques panel for the 'what were they trying to do' discussion.
