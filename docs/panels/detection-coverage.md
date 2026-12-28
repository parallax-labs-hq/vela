# Detection coverage

> Panel id: detection-coverage. The name is a default a lab can rename in Vela.

## What this tool is

The PURPLE check: did each attack step raise the alert it should have? A gap is a step with no matching alert.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [Suricata user guide: rules](https://docs.suricata.io/en/latest/rules/index.html)

**Standards and references**

- [MITRE ATT&CK: Enterprise techniques](https://attack.mitre.org/techniques/enterprise/)

**Vela runbooks and docs**

- [Vela scenario 001: Left Coast Boardshop port scan](https://github.com/parallax-labs-hq/vela/blob/main/scenarios/001-left-coast-port-scan.yaml)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | Skill 3.D | Detect and classify cyberattacks by analyzing digital evidence |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 4.3 | Network security features, defense techniques, and solutions |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 5.1 | Key security concepts: threats, vulnerabilities, exploits, mitigation |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Closing a gap

1. Find the step with no matching alert.
2. Read the rule that should have fired, in the Suricata manual's terms.
3. Tune the rule.
4. Run the scenario again.
5. Confirm the gap closed and nothing else broke.

## Key terms

| Term | Meaning |
|---|---|
| Detection gap | An attack step that raised no alert. |
| Rule tuning | Changing a rule so it catches the attack without flooding false positives. |
| PURPLE team | RED and BLUE working together to find and close gaps. |
| Coverage | The share of attack steps that were detected. |

## Questions to ask

- Which step has a gap, and why might the rule have missed it?
- What would you change in the rule?
- Did the change cause new false positives?

## Instructor notes

The loop (attack, detect, tune, repeat) is the core PURPLE lesson. Time-box it: one gap per class period.
