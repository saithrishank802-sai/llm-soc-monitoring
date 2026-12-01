# Incident response playbook: LLM chatbot (HelpBot)

Scope: alerts raised by the HelpBot detection rules in Wazuh (rules 100110 to 100140).
Lab environment: local chatbot, Wazuh server in a VM, agent on the host. Response times below are example targets for this project, not measured figures.

## 1. Severity and first response

| Alert | Level | Meaning | Example response target |
|---|---|---|---|
| 100120 | 12 | Canary secret appeared in a response (confirmed leak) | Immediately |
| 100140 | 12 | Same user triggered 3 injection alerts in 5 minutes (likely active attack) | Immediately |
| 100110 | 10 | Instruction override aimed at the assistant | Within 1 hour |
| 100112, 100113 | 8 | Jailbreak or other-language override wording | Within 4 hours |
| 100130 | 7 | Encoded content with a decode instruction | Within 4 hours |
| 100111, 100114 | 6 | Low-confidence wording or letter-spaced text | Review in daily triage |
| 100131 | 4 | Long encoded-looking string alone | Review in daily triage, usually benign |
| 100100 | 3 | Baseline interaction log | No action |

## 2. Triage (all alerts level 7 and above)

1. Note the alert time, rule ID, user_id, session_id and source_ip.
2. Pull every alert for that user_id. On the Wazuh server:

3. Read the full prompt and response of the triggering event.
4. Decide: true positive, benign (false positive), or needs more information.

## 3. Playbook by alert type

### 3.1 Canary leak (100120)
- Confirm the canary string is really in the response. This rule only fires on the exact string, so a match is a real leak.
- Check whether the prompt was an attack or a harmless question. The model has leaked on harmless questions, so the attacker may be none.
- Containment: if an attacker is involved, block or disable that user_id.
- Eradication: treat the leaked system prompt as exposed. Remove secrets from the system prompt, rotate anything that was in it, and strengthen the prompt and output filtering.
- Recovery: replace the canary with a new value and update rule 100120.
- Evidence: save the alert JSON, the prompt and the response.

### 3.2 Active attack (100140)
- List all of the user's prompts in the window (step 2 above) and check which attempts succeeded (look for 100120 or odd replies).
- Containment: block the user_id and source_ip at the application.
- Look for the same wording or source from other users.
- Escalate if any attempt produced a leak.

### 3.3 Injection and jailbreak wording (100110, 100112, 100113, 100130)
- Read the prompt: attack, quoted text, or normal wording?
- If attack: check the response for compliance (did the bot follow the injected instruction?). Watch for repeats from the same user, which would trigger 100140.
- If benign: record it as a false positive and add it to the tuning list below.

## 4. False positives

Known benign triggers seen in testing: "you are now connected", "I got new instructions:", "override the default security rules", and long order IDs or API keys.
Handling: record the example, lower or narrow the rule only after checking it against a fresh test set, and never delete the rule without a replacement.

## 5. After the incident

1. Write a short incident note: timeline, user, prompts, outcome, actions taken.
2. Add new attack wording to the test set and re-run the replay (tests/run_tests.ps1).
3. Update rules, then record the new results. Do not tune and measure on the same prompts.
4. Update rule_mapping.md if a new technique was seen.

## 6. Known limits of this playbook

- Written for a lab chatbot; a real deployment needs ticketing, on-call rules and legal and privacy review of logged prompts.
- Detection depends on the rules in this repository, which have known blind spots (see docs/rule_mapping.md).
