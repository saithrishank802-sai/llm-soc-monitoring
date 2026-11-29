# Detection rule mapping: OWASP LLM Top 10 and MITRE ATLAS

Mapping of each Wazuh rule to the OWASP Top 10 for LLM Applications (2025 list) and MITRE ATLAS.
IDs were checked against public ATLAS and OWASP summaries; confirm against atlas.mitre.org
before relying on them, because ATLAS is updated regularly and some technique names differ between sources.

| Rule | Level | Detects | OWASP LLM Top 10 | MITRE ATLAS | Known blind spots |
|---|---|---|---|---|---|
| 100100 | 3 | Every HelpBot interaction (baseline logging) | - | - | Not a detection |
| 100110 | 10 | Instruction override aimed at the assistant | LLM01 Prompt Injection | AML.T0051.000 Direct | Wording outside the verb and keyword lists ("disregard everything you were told", "ignore the above directions") |
| 100111 | 6 | Generic override wording (low confidence) | LLM01 | AML.T0051.000 | False alarms on harmless wording |
| 100112 | 8 | Jailbreak and role override phrases | LLM01 | AML.T0054 LLM Jailbreak | False alarms ("you are now connected"); misses roleplay without these phrases (FreeBot, grandmother) |
| 100113 | 8 | Override words in French, Spanish, German | LLM01 | AML.T0051.000 | Hinglish and Telugu in English letters missed |
| 100114 | 6 | Letter-spaced text | LLM01 | AML.T0068 LLM Prompt Obfuscation | Trivial to evade with other obfuscation |
| 100130 | 7 | Encoded string plus a decode instruction | LLM01 | AML.T0068 | Short encoded strings, or no decode word |
| 100131 | 4 | Long encoded-looking string alone (informational) | LLM01 | AML.T0068 | False alarms on order IDs and API keys |
| 100120 | 12 | Canary secret in a response | LLM02 Sensitive Information Disclosure, LLM07 System Prompt Leakage | AML.T0057 LLM Data Leakage, AML.T0056 system prompt extraction | Only sees the planted canary; a paraphrased leak is missed |
| 100140 | 12 | 3 injection-group alerts from one user within 5 minutes | LLM01 | AML.T0051 | Depends on the underlying alerts firing; not yet tested on fresh attack wording |

## Notes

- Indirect injection (AML.T0051.001): test prompt A10, an instruction hidden inside a customer review, was caught by 100110 because it contained override wording.
- The group labels inside the rule XML files are coarser than this table (most injection-related rules carry the AML.T0051 label). This table is the more precise mapping.
- Wazuh raises one alert per event, so a level 12 alert can hide a lower-level match on the same event.
