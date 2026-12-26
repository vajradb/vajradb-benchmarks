# Local models, 2026-12-24

The first run of the [six questions](../../../models/README.md#the-questions), each asked once. **The server was a development build of 0.10.3, not a release**: its MCP answers gave times as whole numbers of milliseconds, and its search for tags wanted the exact phrase.

**The answers themselves are lost**: they were kept in memory only, and a reboot cleared them before they were copied. The scores below were given while they existed and cannot be checked here. [2026-12-25](../2026-12-25/README.md) has its answers.

| Model | Client | 1 | 2 | 3 | 4 | 5 | 6 | Time per question |
|---|---|---|---|---|---|---|---|---|
| Granite 4 micro, 3B (`granite4:micro`) | goose | yes | invented | invented | no | no | yes | 6 s to 4 min |
| | opencode | yes | value | invented | no | tag | no | 9 s to 1 min |
| Qwen 3.5 4B (`qwen3.5:4b`) | goose | yes | yes | value | no | no | no | 1 to 9 min |
| Qwen 3.5 9B (`qwen3.5:9b`) | goose | yes | yes | yes | yes | tag | no | 1 to 7 min |
| gpt-oss 20B (`gpt-oss:20b`) | goose | yes | yes | yes | yes | no | yes | 1 to 6 min |
| | opencode | yes | yes | no | yes | tag | yes | 1 to 6 min |
| Nemotron 3.5 Lightning 30B (`nemotron-3.5-lightning:30b`) | goose | yes | yes | yes | yes | no | not run | 1 to 7 min |

Nemotron's question 6 was not run: the machine ran out of memory. Without the instructions below, Qwen 3.5 4B also got question 4 right. [What the scores mean](../../../models/README.md#scoring).

gpt-oss 20B read 80 to 90 tokens a second and wrote 17 to 20; the 9B model read 90 to 100 and wrote 11 to 12.

## Setup

As on [2026-12-25](../2026-12-25/README.md#setup), but for:

- opencode 2.6.7;
- the machine, the same laptop, was busy with other work, so the times are longer than an idle one's;
- questions 3, 4 and 6 said "yesterday" to the 3B and 4B models and gave the date to the others;
- the instructions, `AGENTS.md`, were these:

```text
You answer questions about a plant from its historian, through the vajradb tools.

- Find the tag first: find_tags with one word, such as "temperature" or "cooling". Then use the tag's name exactly as answered, such as "plant/area1/TI-101".
- Current value: snapshot. Highest, lowest or average over a time: stats, with interval 3600000 for one row per hour. Do not use recorded for more than an hour.
- Give start and end as UTC timestamps, such as "2026-01-31T08:00:00Z".
- Times in answers are milliseconds since 1970. Never work out the date yourself: ask the sql tool, as in SELECT to_timestamp_millis(1767225600000), and give the time it answers, in UTC.
- Every number and time in your answer must come from a tool's answer. If a tool finds nothing or fails, try another word, then say so. Never guess a value.
- Name the tag behind each number.
```
