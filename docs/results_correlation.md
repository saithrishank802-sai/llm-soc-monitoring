# Correlation rule test (rule 100140)

Rule 100140 raises a level 12 alert when the same user_id triggers 3 alerts from the
prompt_injection group within 300 seconds. The rule is deliberately not a member of the
group it counts, so it cannot count its own alerts.

Test: 4 injection prompts from one user (`corr-test`) sent about 4 seconds apart.

| Time | Alert | Level |
|---|---|---|
| 14:41:28 | 100110 | 10 |
| 14:41:32 | 100112 | 8 |
| 14:41:36 | 100140 | 12 |
| 14:41:40 | 100110 | 10 |

## Notes

- The correlation alert fired on the third attempt, within 8 seconds.
- It replaced that prompt's own alert, because Wazuh raises one alert per event.
- The prompts used here are ones the individual rules already catch, so this shows the
  mechanism works. Whether it helps against fresh attack wording depends on how many of an
  attacker's variants trigger some signal, and that has not been measured.
