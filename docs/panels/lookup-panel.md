# Lookups

> Panel id: lookup-panel. The name is a default a lab can rename in Vela.

## What this tool is

Offline lookups for CVEs, whether a weakness is being exploited in the wild, how likely exploitation is, and ATT&CK techniques.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Standards and references**

- [CVE program: search CVE records](https://www.cve.org/)
- [NIST National Vulnerability Database](https://nvd.nist.gov/)
- [CISA Known Exploited Vulnerabilities catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog)
- [FIRST EPSS: exploit prediction scores](https://www.first.org/epss/)
- [MITRE ATT&CK: Enterprise techniques](https://attack.mitre.org/techniques/enterprise/)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.1.C | Assess and document risks from network vulnerabilities |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 4.1 | Device vulnerabilities and attacks |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 4.1 | Basic network security concepts |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 5.1 | Key security concepts: threats, vulnerabilities, exploits, mitigation |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Deciding what to patch first

1. Is it on the KEV list? Patch first.
2. High EPSS? Patch soon.
3. High CVSS but low EPSS? Schedule it.
4. Record the decision and the date.

## Key terms

| Term | Meaning |
|---|---|
| CVE | A public ID for one known weakness, like CVE-2021-44228. |
| CVSS | A 0 to 10 score of how severe a weakness is. |
| KEV | CISA's list of weaknesses attackers are already using. |
| EPSS | The estimated chance a weakness is exploited in the next 30 days. |

## Questions to ask

- How severe is this CVE, and is it already exploited?
- Which should be patched first: a high CVSS score or a KEV listing?
- Which devices in the lab could be affected?

## Instructor notes

Good debate prompt: severity (CVSS) and likelihood (EPSS, KEV) are different questions. Risk needs both.
