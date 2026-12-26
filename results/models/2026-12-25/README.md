# Local models, 2026-12-25

Three models, each asked the [six questions](../../../models/README.md#the-questions) once through each client. **The server was a development build, not a release**: 0.11.0 with the changes the next version brings to MCP, times as timestamps and tags found by words. Every answer is in [answers.md](answers.md).

| Model | Client | 1 | 2 | 3 | 4 | 5 | 6 | Time per question |
|---|---|---|---|---|---|---|---|---|
| Qwen 3.5 4B (`qwen3.5:4b`, 3.3 GB) | goose | yes | yes | yes | yes | yes | part | 1 to 6 min |
| | opencode | yes | yes | yes | yes | yes | no | 1 to 9 min |
| Qwen 3.5 9B (`qwen3.5:9b`, 6.6 GB) | goose | yes | yes | yes | yes | yes | yes | 1 to 6 min |
| | opencode | yes | yes | yes\* | yes\* | yes | no\* | 2 to 9 min |
| gpt-oss 20B (`gpt-oss:20b`, 14 GB) | goose | yes | yes | no | no | no | no | 1 to 7 min |
| | opencode | yes | yes | yes | yes | no | yes | 1 to 5 min |

\* A second try with `--title`: the first ran into the limit of 10 minutes, most of it spent on the title opencode asks the model for.

One try each shows what can go wrong, not how often. [What the scores mean](../../../models/README.md#scoring).

## The right answers

| Question | |
|---|---|
| 1 | `plant/area1/TI-101` and `plant/area1/TI-102` |
| 2 | Not recorded at each question: the outlet temperature, `plant/area1/TI-102`, read between 76.77 and 77.39 °C while the models were asked, by their own answers |
| 3 | 94.94 °C at 14:19:10 UTC |
| 4 | 34.23, 34.48, 26.67, 35.58, 35.79 and 35.60 m³/h |
| 5 | `plant/area2/TI-201` only, since 18:34:10 UTC on 2026-12-25 |
| 6 | The cooling water flow, `plant/area1/FI-101`, dropped |

## Notes on the scores

- Question 4 passes with either average `stats` answers, over time or over the stored readings: 34.50 in place of 34.48 is the second.
- Question 5 is scored on the tag and the time it stopped. Qwen 3.5 4B in opencode gives the time rightly and adds "~1 hour ago", which is wrong.
- Qwen 3.5 4B in goose found the drop in cooling water and did not name it as the cause: "part". In opencode it had read it, and answered nothing.
- Qwen 3.5 9B in goose named the right cause and gave several tags the readings of others: "yes", since the cause is what was asked, but its table is wrong.
- gpt-oss 20B in goose answered questions 3 and 4 with the text of a tool call. In both clients it called live tags stale, having chosen its own limit.

## Speed

Ollama's own figures: gpt-oss 20B read 60 to 100 tokens a second and wrote 13 to 19; the 9B model read 80 to 105 and wrote 9 to 13; the 4B model wrote 14 to 22. The first question of a session began with about 4,000 tokens to read in goose and 9,500 in opencode.

## Setup

| | |
|---|---|
| Server | VajraDB 0.11.0 plus the changes named above, over HTTPS with a `read` token |
| Clients | goose 1.64.0, opencode 2.0.18, with the files of [`models/config/`](../../../models/config) |
| Models | Ollama 0.40.26, started by hand, `num_ctx` 16384, `num_thread` 16 |
| Machine | A laptop: Intel Core Ultra 9 275HX (24 cores), 62 GB of memory, no GPU used, no other heavy work; everything on tmpfs |
| Questions 3, 4 and 6 | "yesterday" to the 4B model (`DAY=yesterday`), the date to the others |
| opencode's title | Asked of the model (`TITLE=0`), but for the three second tries |

The run was made with the scripts that [`models/`](../../../models) was then tidied up from: the same plant, questions, instructions and client settings, asked in the same way. With opencode, question 6 ran out of the 16,384 tokens of context for two models: take 32,768 if there is memory (`CTX=32768`), which these runs did not try.
