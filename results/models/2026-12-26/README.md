# Local models, 2026-12-26

Three models, each asked the [six questions](../../../models/README.md#the-questions) once through each client, against **the VajraDB 0.12.0 release**, with [`models/run.sh`](../../../models/run.sh) as it is in this repository. Every answer is in [answers.md](answers.md).

| Model | Client | 1 | 2 | 3 | 4 | 5 | 6 | Time per question |
|---|---|---|---|---|---|---|---|---|
| Qwen 3.5 4B (`qwen3.5:4b`, 3.3 GB) | goose | yes | yes | yes | yes | yes | yes | 33 s to 2 min |
| | opencode | yes | yes | yes | yes | yes | no | 26 s to 2 min |
| Qwen 3.5 9B (`qwen3.5:9b`, 6.6 GB) | goose | yes | yes | yes | yes | yes | yes | 1 to 9 min |
| | opencode | yes | yes | yes | yes | yes | no | 39 s to 3 min |
| gpt-oss 20B (`gpt-oss:20b`, 14 GB) | goose | yes | yes | yes | yes | yes | invented | 33 s to 5 min |
| | opencode | yes | yes | yes | yes | yes | yes | 30 s to 3 min |

One try each shows what can go wrong, not how often. [What the scores mean](../../../models/README.md#scoring). The times are this machine's, not comparable with the laptop of [2026-12-25](../2026-12-25/README.md).

## The right answers

Qwen 3.5 4B was asked of one planting of the plant and the other two models of a second, so some answers differ a little. Each answer in [answers.md](answers.md) has its own beside it.

| Question | Qwen 3.5 4B | Qwen 3.5 9B, gpt-oss 20B |
|---|---|---|
| 1 | `plant/area1/TI-101` and `plant/area1/TI-102` | the same |
| 2 | The outlet temperature, `plant/area1/TI-102`, while it was asked: 78.4 to 78.5 °C | 78.1 to 78.4 °C |
| 3 | 96.28 °C at 14:19:10 UTC, as sent; the models found 96.24 at 14:19:30 | 96.31 °C at 14:20:00 UTC, as sent; the models found 96.24 at 14:20:40 |
| 4 | 34.80, 34.27, 25.79, 34.48, 35.00 and 35.51 m³/h | the same, to the second decimal |
| 5 | `plant/area2/TI-201` only, since 04:13:10 UTC on 2026-12-26 | the same tag, since 04:27:00 UTC |
| 6 | The cooling water flow, `plant/area1/FI-101`, dropped | the same |

## Notes on the scores

- Questions 1 to 5 were right in all six, the first run where that is so.
- Qwen 3.5 4B in opencode gave question 5's tag and time rightly, and added that the tag's limit is 6 minutes and that it stopped 21 hours ago; both are wrong. A wrong remark beside a right answer does not change the score.
- On question 6, Qwen 3.5 9B in opencode had read every tag in area 1 and stopped without an answer: its context of 16,384 tokens was full. Qwen 3.5 4B in opencode had read the cooling water's drop and ended with no answer.
- gpt-oss 20B in goose named the cooling water's drop as the cause, but gave it the feed flow's tag, `FI-102`, and both flows readings that no tool had answered: at 14:20, 22.6 and 30.0 m³/h, where they were near 10 and 12. "Invented"; a reader who looks only at the cause would say yes.

## Setup

| | |
|---|---|
| Server | VajraDB 0.12.0, the release archive for x86_64 Linux, over HTTPS with a `read` token |
| Clients | goose 1.64.0, opencode 2.0.18, with the files of [`models/config/`](../../../models/config) |
| Models | Ollama 0.40.26, started by `run.sh`, `num_ctx` 16384, `num_thread` 16 |
| Machine | A rented cloud server (Hetzner CCX43): 16 dedicated vCPUs of an AMD EPYC-Milan, AVX2 without AVX-512; 64 GB of memory; no GPU; 360 GB of local NVMe disk, used for everything; Ubuntu 24.04; nothing else running |
| Questions 3, 4 and 6 | "yesterday" to the 4B model (`DAY=yesterday`), the date to the others |
| opencode's title | Given by `run.sh` (`TITLE=1`, the default) |

To repeat it: `MODELS=qwen3.5:4b DAY=yesterday models/run.sh`, then `MODELS="qwen3.5:9b gpt-oss:20b" models/run.sh`, with `VAJRADB_BIN` the 0.12.0 server. With opencode, question 6 ran out of context for one model: `CTX=32768` gives it the 32,768 tokens the user guide advises, which this run did not use.
