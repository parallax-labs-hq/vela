# 0011. An AI triage helper that suggests, and is wrong on purpose

- **Status:** Proposed. Built 2026-12-29 and off until it is installed and switched on. Waiting for parallax to accept
- **Date:** 2026-12-29
- **Phase:** 6 (classroom tools)
- **Decided by:** parallax (not yet)
- **Drafted with:** Claude (Anthropic), AI assistant

> **In short.** AP Cybersecurity Campaign 1, Round 2 needs an AI helper that reads
> alerts next to the students. A small open model runs on vela-01, with no way
> out. It suggests a stage, a priority and how sure it is. It never changes an
> alert. At least one of its calls in every run is wrong, so students have a
> mistake to catch.

**How to use it:** [range tools](../range-tools.md#vela-helper-the-ai-triage-helper).

## Context

- The campaign asks for a stage, a priority, a confidence and the evidence for
  every group of alerts, and promises at least one wrong call.
- The lab network is closed, and hard rule 3 keeps real alerts out of other
  people's hands.
- The lesson is that a person checks the machine. A helper that is always right
  teaches the opposite.

## Options considered

### Where the model runs

| Option | Good | Bad |
|---|---|---|
| **A small model on vela-01 (chosen)** | Works with no internet. No alert leaves the lab. No accounts, no cost per use | About 3 GB of memory. Slower and less clever than a big one |
| A cloud model | Better answers | Needs internet in class and sends alerts outside |
| Answers written in advance | Free and fast | Not an AI: it can't react to what the class really did |

### Which model

Measured in a cloud container, no graphics card:

| Model (4-bit) | Memory | Time for one group of alerts | |
|---|---|---|---|
| **Qwen3.5 2B (chosen)** | 2.7 GB | About 10 seconds on 3 cores | Names the obvious stages correctly, and makes honest mistakes |
| Qwen3.5 4B | 5.6 GB | About 12 seconds on 4 cores | A little better, twice the memory |

### How to be sure of a mistake

| Option | Good | Bad |
|---|---|---|
| Wait for the model to err | Honest | Some classes would search for a mistake that isn't there |
| The same planted mistake every time | Simple | The next class already knows it |
| **Its own mistakes first; plant one only if it made none (chosen)** | There is always one, and it moves | Vela has to know the right answer, so it checks only common techniques |

## Decision

1. **Where:** a container on vela-01, off until sudo vela-helper on. It has no
   port, no way out, a read-only disk and no Linux capabilities. Only vela-store
   can ask it.
2. **What it sees:** alerts that arrive after an admin switches it on. Nothing
   else: no names, no cases, no notes.
3. **What it does:** suggests. It can't triage, close or change an alert.
4. **What people do:** answer each call with agree, disagree or can't tell. Vela
   asks for proof every time.
5. **The mistake:** Vela compares each call with the ATT&CK technique of the rule.
   If the first one or two it can check are right, the next one is turned into a
   wrong call, argued by the model itself. A call someone has answered is never
   changed.
6. **Who knows:** the panel tells everyone that at least one call is wrong. Only a
   signed-in admin sees which one, and whether Vela planted it.

## Consequences

- **Vela misleads students on purpose, and says so.** The notice is always on
  screen while there are calls to read.
- **Text from an attacker reaches the model** (a web address, for example), so an
  attack could try to talk it into a wrong answer. The worst result is one more
  bad suggestion, because it can't act. It's also a good lesson.
- A run in which nobody sets off a technique Vela can check has no planted
  mistake. auto-campaign always sets off several.
- After about a minute with no new alerts, Vela plants the mistake in a call that
  is already on screen, if there is none yet. Students may see that call change.
- With sign-in off, nobody sees which call is wrong, not even the instructor.

**Still to prove on real gear:** the speed on vela-01's own processor, and a full
class with several groups at once.

## Hard-rule check

- [x] LIVE monitors only authorized networks: unchanged.
- [x] RED tooling cannot reach outside the sandbox: unchanged. The model runs no
      tools and its network has no way out (tested).
- [x] No LIVE data ends up in the repo: calls and answers stay on vela-01.
- [ ] Fits within Pi 5 resource limits: made for the vela-01 mini PC (16 GB). It
      refuses a computer with less than 8 GB. 1.7 GB to download, three cores
      busy while it reads, idle between alerts.

SPEC open question 11 (Proto kernel detection helpers) is a different idea and
stays open.

## Sources

- [Qwen3.5 2B model card](https://huggingface.co/Qwen/Qwen3.5-2B) (Apache-2.0, as stated in the model file)
- [llama.cpp](https://github.com/ggml-org/llama.cpp) (MIT), the program that runs it
- [OWASP: prompt injection](https://genai.owasp.org/llmrisk/llm01-prompt-injection/)
