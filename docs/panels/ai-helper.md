# AI triage helper

> Panel id: ai-helper. The name is a default a lab can rename in Vela.

## What this tool is

A small AI model on the Vela server reads each group of alerts and suggests a stage, a priority and how sure it is. It never changes an alert. At least one call in every run is wrong: your team finds it.

| Part | Meaning |
|---|---|
| Stage | Looking around, trying to get in, doing something inside, or not an attack |
| Priority | 1 act now, 2 look soon, 3 can wait |
| Sure | How sure the model says it is |
| Alert 1, Alert 2 | The alerts it used. Click one to open it in the alert queue |
| **Agree**, **Disagree**, **Can't tell** | Your team's answer. Write the proof first |

Install it with sudo vela-helper on ([range tools](../range-tools.md#vela-helper-the-ai-triage-helper)). An admin switches it on in the Action toolkit, under **Classroom controls**. Each time it is switched on, it starts fresh.

## Manuals and references

- [ADR 0011: the AI triage helper](https://github.com/parallax-labs-hq/vela/blob/main/docs/decisions/0011-ai-triage-helper.md)
- [OWASP: prompt injection](https://genai.owasp.org/llmrisk/llm01-prompt-injection/)
- [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 1.5 | Leveraging AI in cyber defense |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | Skill 3.D | Detect and classify cyberattacks by analyzing digital evidence |
| [CompTIA Security+ SY0-701](https://www.comptia.org/en-us/certifications/security/) | 4.4 | Security alerting and monitoring |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Key terms

| Term | Meaning |
|---|---|
| Confidence | How sure the model says it is. It can be very sure and wrong. |
| Evidence | The alerts the model points to. Open them and check. |
| Triage | Deciding what each alert is and what to do first. |
| Prompt injection | Text written to trick an AI into a wrong answer. |

## Questions to ask

- What in the alerts proves or disproves this call?
- Was it surest when it was wrong?
- Which decisions should this helper never make alone?

## Instructor notes

Sign in as an admin to see which call is wrong and whether Vela planted it. Don't project that view.
