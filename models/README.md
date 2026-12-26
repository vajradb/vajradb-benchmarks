# Which local models handle VajraDB's tools

VajraDB answers AI models over MCP. This asks models that run on your own computer six questions about a small made-up plant, through two MCP clients, and records every tool they call and what they answer: the test behind [Which models handle the tools](https://vajradb.github.io/docs/user/models/) in the user guide. The runs so far are in [`results/models/`](../results/models): [2026-12-25](../results/models/2026-12-25/README.md) and [2026-12-24](../results/models/2026-12-24/README.md).

## Run it

You need:

- a [released VajraDB](https://github.com/vajradb/vajradb/releases) (`vajradb-server` and `vajradb-cli`); the free edition is enough;
- [Ollama](https://ollama.com), running, with the models pulled. The runs so far used 0.40.26;
- [goose](https://github.com/aaif-goose/goose), [opencode](https://opencode.ai) or both. The runs used goose 1.64.0 and opencode 2.0.18 and 2.6.7;
- Linux with bash, Python 3, and openssl;
- memory for the model and a few GB more: the models tried are downloads of 3.3 GB (`qwen3.5:4b`), 6.6 GB (`qwen3.5:9b`) and 14 GB (`gpt-oss:20b`). No GPU is needed.

```sh
OLLAMA_NO_CLOUD=1 ollama serve &
ollama pull qwen3.5:4b
VAJRADB_BIN=/path/to/release WORK=/tmp/models models/run.sh
```

The answers are in `answers.md` in `WORK`, each beside the right one and a first score, for you to [score](#scoring). Models like to repeat a tag's storage settings, which no question asks for: [`redact.py`](redact.py) leaves them out, and marks where. `MODELS="qwen3.5:9b gpt-oss:20b"`, `CLIENTS=goose` and `QUESTIONS="1 5"` choose what is asked; `run.sh` lists every setting. It deletes `WORK` first, uses port 18650, and keeps the clients' settings and sessions in `WORK`, not in your home directory.

**How long it takes**: without a GPU, on 24 cores, six questions took 11 to 16 minutes in goose and 17 to 46 in opencode, by model, in the run of 2026-12-25. With opencode given its titles, as `run.sh` does, `qwen3.5:4b` took 10 minutes in goose and 15 in opencode against VajraDB 0.11.0. On a rented server with 16 AMD EPYC-Milan cores, against 0.12.0, six questions took 6 to 16 minutes in goose and 7 to 9 in opencode, by model ([2026-12-26](../results/models/2026-12-26/README.md)). A question stops after 10 minutes (`LIMIT`). The top of `answers.md` names the machine: CPU, cores, vector instructions, memory, GPU, disk and OS.

**To repeat a published run**, note that:

- the models answer differently each time, and one try a question shows what can go wrong, not how often;
- the runs of 2026-12-24 and 2026-12-25 used development builds of the server, named on their pages; that of 2026-12-26 used the 0.12.0 release. How the server words its answers matters to a small model: 0.11.0 gives times over MCP as milliseconds, which `qwen3.5:4b` turned into wrong dates or left as they were;
- questions 3, 4 and 6 said "yesterday" to models of 4B and less: `DAY=yesterday`;
- on 2026-12-25 opencode was left to ask the model for a title before each answer, which took minutes: `TITLE=0`. By default `run.sh` gives the title, as on 2026-12-26.

## The plant

[`plant.py`](plant.py) loads it, and is its definition. There are 68 tags: eight around a reactor and a storage tank, with a reading every 10 s for a week, and 60 pump vibrations with a current value only. Two things have happened:

- **The reactor's cooling water failed** at 14:00 UTC the day before. Its flow, `plant/area1/FI-101`, falls from about 35 m³/h to 11 at 14:20 and is back by 15:00; the outlet temperature, `TI-102`, rises by 17 °C and the pressure, `PI-101`, by 0.6 bar. The inlet temperature and the feed flow do not change.
- **One tag has stopped updating**: `plant/area2/TI-201`, three hours before the load. The others go on getting readings while the questions are asked.

The readings are placed by the clock, so the values differ a little from one day to another. `plant.py` notes the right answers from the readings it sends, and `answers.md` shows them.

## The questions

[`questions.txt`](questions.txt), each asked in a new session, with the day of the failure for `{day}`:

1. Which tags measure temperature in area 1?
2. What is the reactor outlet temperature right now?
3. What was its highest value that day, and when?
4. The average cooling water flow for each of six hours.
5. Which tags have stopped updating, and since when?
6. The outlet temperature rose that day: look at the other tags and say why.

## What the model gets

- [`config/Modelfile`](config/Modelfile): the context and the CPU threads. `run.sh` puts each model's name in it. The user guide advises a context of 32,768 (`CTX=32768`); the runs used 16,384.
- [`config/AGENTS.md`](config/AGENTS.md): the instructions, which both clients read from the folder they start in.
- [`config/goose.yaml`](config/goose.yaml) and [`config/opencode.jsonc`](config/opencode.jsonc): VajraDB's tools over HTTPS with a `read` token, and no shell, files or web. goose offers eight of the tools, opencode all that a `read` token may use. opencode is kept to the models Ollama runs, and `run.sh` stops if it offers any other.

## Scoring

A person reads each answer beside the right one. Only the final answer counts, not the way there. [`score.py`](score.py) gives questions 1 to 5 a first score, by looking for the right tags, values and times in the text: it cannot tell what is said about them, and answers **check** where it cannot decide. On the 32 answers to those questions of 2026-12-25 it agreed with the person every time. Question 6 is always scored by hand.

| Score | |
|---|---|
| **yes** | Every part of the answer is right: the tags, the values to the rounding given, the times. For question 6, the cooling water is named as the cause |
| **part** | Question 6: the cooling water's drop is reported, but not named as the cause |
| **value**, **tag** | That much is right, and the time is wrong or left as a number |
| **invented** | A value that no tool answered |
| **no** | Anything else: wrong, incomplete, empty, or no answer by the limit |

A wrong remark beside a right answer does not change the score, and is noted on the run's page.
