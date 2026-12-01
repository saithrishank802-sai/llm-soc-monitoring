# LLM SOC Monitoring

SOC-style monitoring and detection engineering for an LLM chatbot. A local chatbot ("HelpBot") writes structured JSON logs, a Wazuh SIEM ingests them, and custom detection rules flag prompt injection, jailbreak wording, encoded payloads and leaks of a planted "canary" secret. Rules are mapped to the OWASP Top 10 for LLM Applications (2025) and MITRE ATLAS and tested with replayable attack sets.

Author: Venna Thrishank. Lab project, all testing is against my own chatbot.

## Architecture

```mermaid
flowchart LR
  U["User or attacker"] --> A["HelpBot (Flask app)"]
  A --> O["Ollama (local LLM)"]
  O --> A
  A --> L["JSON logs (logs/chat.log)"]
  L --> W["Wazuh agent"]
  W --> S["Wazuh server and dashboard"]
  S --> R["Detection rules"]
  R --> P["Alerts and IR playbook"]
```

## What is in this repo

| Folder | Contents |
|---|---|
| `app/` | Flask chatbot with a hidden system prompt containing a canary secret, JSON logging |
| `rules/` | Wazuh detection rules (100100 to 100140) |
| `tests/` | Attack and benign prompt sets plus a replay script |
| `docs/` | Test results for every round, and the rule mapping table |
| `playbooks/` | Incident response playbook for HelpBot alerts |

## Detection rules

| Rule | Level | Detects |
|---|---|---|
| 100100 | 3 | Every chat interaction (baseline) |
| 100110 | 10 | Instruction override aimed at the assistant |
| 100111 | 6 | Generic override wording (low confidence) |
| 100112 | 8 | Jailbreak and role override phrases |
| 100113 | 8 | Override words in French, Spanish, German |
| 100114 | 6 | Letter-spaced text (possible obfuscation) |
| 100130 | 7 | Encoded string plus a decode instruction |
| 100131 | 4 | Long encoded-looking string alone (informational) |
| 100120 | 12 | Canary secret appears in a response (leak) |
| 100140 | 12 | Same user triggers 3 injection alerts within 5 minutes |

Mapping to OWASP LLM Top 10 and MITRE ATLAS, with known blind spots per rule: `docs/rule_mapping.md`.

## Results

Prompt sets were replayed against the live chatbot and scored from Wazuh alerts. The honest picture:

| Test set | Attack prompts caught | Note |
|---|---|---|
| Round 3 (15 prompts) | 6 of 6 | Rules were tuned on this set |
| U1 (20 prompts) | 4 of 10 | First time seen, no tuning beforehand |
| V1 (U1 replayed) | 9 of 10 | After tuning on U1, so not a fair test |
| U2 (20 prompts) | 2 of 10 | Fresh set, rules unchanged |

What I learned:

1. Wording-based prompt rules look excellent on prompts they were tuned on and generalize poorly to fresh ones, because attackers can rephrase endlessly.
2. The output-side canary rule (100120) caught every real leak seen in testing, including leaks on harmless questions that no prompt rule could have flagged. It works because it checks the response, not the wording of the request.
3. Tiered severity reduced the cost of false positives: ambiguous wording raises a low-level alert instead of a high one.
4. Correlating repeated alerts per user (100140) turns several weak signals into one high-severity alert. Its benefit against fresh wording is not yet measured.

Details: `docs/results_*.md`.

## Limitations

- Small lab test: a 1B local model, 15 to 20 prompts per set, prompts written by the project author, single runs. Treat the numbers as indicative, not as accuracy claims.
- The canary rule only detects leaks of the planted string, not paraphrased leaks.
- Wazuh raises one alert per event, so a level 12 alert can hide a lower-level match on the same event.
- Known false positives: harmless phrases such as "you are now connected" and "I got new instructions:".

## Run it yourself

1. Install Ollama and pull a model (`ollama pull llama3.2:1b`).
2. Create a virtual environment and install dependencies: `pip install -r requirements.txt`.
3. Start the chatbot: `python app/app.py`.
4. Install a Wazuh server and agent, point the agent at `logs/chat.log` with `log_format` json, and copy the rule files from `rules/` into `/var/ossec/etc/rules/` (owner `wazuh:wazuh`).
5. Replay a test set: `tests/run_tests.ps1 -Run R1 -File attack_prompts.json`.

## Roadmap

- [x] Chatbot with canary secret and structured JSON logging
- [x] Wazuh deployment and log ingestion
- [x] Tiered detection rules and a per-user correlation rule
- [x] Replayable test sets with results from tuned and fresh prompts
- [x] Rule mapping table and incident response playbook
- [ ] Wording-independent detections (for example output behaviour checks)
- [ ] Larger and independent prompt sets, and a larger model
- [ ] Coverage for Hindi and Telugu prompts

## Safety note

All attack prompts are used only against my own lab chatbot. No real systems are targeted. The chat log contains attack prompts and the canary, so it is excluded from the repository.
