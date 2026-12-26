# VajraDB benchmarks

Benchmarks of [VajraDB](https://github.com/vajradb/vajradb), the industrial time-series historian, that anyone can repeat and check: the readings, the steps to load them and the checks of the answers are here, and the heavy work is done by released VajraDB binaries.

[RESULTS.md](RESULTS.md) has the figures of every run published so far, each with the settings to repeat it.

## The plant profile

[`plant/SPEC.md`](plant/SPEC.md) defines the readings of a plant's historian at the rates a production server of a million tags reported: 0.04 readings a tag a second on average, bursts of 0.3, a level, a slow wave and noise per tag, one tag in five lossless and the rest bounded as `vajradb-cli suggest` proposes. Every reading follows from a seed by integer arithmetic, so any machine produces the same ones, and nothing needs downloading. `plant` is that definition as a small Rust program with no dependencies:

```sh
cargo build --release --manifest-path plant/Cargo.toml
plant/target/release/plant readings --tags 1000 --to 144 > day.csv    # a day of 1,000 tags
plant/target/release/plant check --tags 1000 --to 144 --dev 0.2       # against a server
```

[`plant/run.sh`](plant/run.sh) runs the benchmark with released binaries (`VAJRADB_BIN`, a release with `vajradb-cli import --parallel`), and measures VajraDB only from outside, as any user could: wall time, the server's resident memory as the operating system reports it (`VmRSS` in `/proc`), the data directory's size (`du`), and the documented HTTP API and `/metrics`:

1. the bound from `vajradb-cli suggest` on a day of tag 0, and every tag's settings (`plant settings`) defined in a new data directory, with `vajradb-cli settings --dir` or, with `DEFINE=server`, through a running server: the time it takes and `catalog.redb`'s size;
2. the history written offline: `vajradb-cli import --dir --parallel`, fed by one generator per core through pipes (`plant readings --part K/M`), so nothing is stored but the data directory;
3. the most recent windows written through a running `vajradb-server` (`vajradb-cli import --server --parallel`): at once, or with `SEAL_EVERY` one window of 600 s per seal, the server's `--seal-every` shortened so that it seals every 10 minutes of the readings' time. A window is written no sooner than its interval after the last, and not before a seal has ended since the last was written, so the readings never run ahead of the server; the run says how many windows took longer to write than the interval and how many waited past it for a seal, and how many seals took longer than the interval. Meanwhile the server's memory and its seals (`vajradb_seal_duration_seconds`, `vajradb_last_seal_timestamp_seconds`) are sampled every second, and a reading of a tag of its own (`probe/write`) is written every 0.1 s and timed. It prints the readings a second, the server's CPU, the seals' duration, the server's memory (mean and peak), the writes' latency (all of them, and those sent while a seal ran) and, every 64 windows, the memory and the disk;
4. the disk: the whole data directory, its `archive/` and `catalog.redb` (see the user guide's Data on disk), and bytes a reading;
5. the server stopped and started again: the time from its start to its `listening on` line, and its memory then;
6. a year of one one-second tag loaded offline beside them (`YEAR`, profile `second`), then the queries of the user guide's Running the server, each asked `RUNS` times, the median and worst time of its whole answer: `/browse` at the root and of one unit, `/tags?search=` with text in 1 tag in 10,000 and in none, tag 0's `/recorded` and `/interpolated` over all its readings, `/wide` over 100 tags spread over the catalog, and `/plot`, `/time-weighted` and `/stats` over the one-second tag's year; then the server's memory;
7. its answers checked over the HTTP API (`plant check`): a sample of tags over the whole history and every tag (or `LAST_DAY` of them) over the last day, against the readings regenerated from the seed. It fails if any reading is outside its tag's bound.
8. the totals: every reading written (history, tail and the one-second tag's year) and the points the archive stores for them, counted with `vajradb-cli inspect` over each archive file, and readings a point. Every results page gives both for each run.

```sh
VAJRADB_BIN=/path/to/release TAGS=100000 HISTORY=135 WORK=/tmp/plant plant/run.sh
```

| Figure | Settings |
|---|---|
| Loading history, offline and through a server | `TAGS=100000 HISTORY=135` (the defaults otherwise) |
| A week of writes at a million tags: memory, seals, write latency, disk, opening, queries | `TAGS=1000000 HISTORY=0 TAIL=1008 SEAL_EVERY=15 LAST_DAY=10000` |
| The same over 64 seals, or at 10^4 to 10^6 tags | `TAIL=64`, `TAGS=10000` ... `1000000` |
| A week of writes at 10 million tags | `TAGS=10000000 HISTORY=0 TAIL=1008 SEAL_EVERY=300 LAST_DAY=10000` |
| One reading a tag a seal instead of the plant profile | `PROFILE=one` |
| Defining the tags through a server | `DEFINE=server` |

From VajraDB 0.10.0, the free edition runs up to 10,000 tags a server: a run above that, such as the plant profile at its default 100,000 tags and the weeks of a million and 10 million tags, needs a license file. Evaluation licenses for reproducing these results are free: ask for one in an issue at [vajradb/vajradb](https://github.com/vajradb/vajradb/issues). Give it as `LICENSE=FILE`: the run installs it in the data directory before defining the tags, and without one a run above 10,000 tags stops there, with a message naming the limit. The `plant` workflow below takes it from the secret `VAJRADB_LICENSE`, the file in base64 (`base64 -w0 FILE`), so add it to your fork as a repository secret. Releases before 0.10.0 have no limit.

`SEAL_EVERY` must be longer than writing a window takes, or the windows fall behind their seals (the run says how many did): a window of a million tags at the plant profile is 24 million readings, about 13 s on a 24-core machine ([Machines](RESULTS.md#machines)). If it is too short the run still does not run ahead (it waits for the seals), but a week then takes longer than 1008 intervals.

Everything the run prints is also in `run.log` in `WORK`, beside `samples.txt` (a line a second: the time, the server's `VmRSS` in kB, the last seal's time, the seals' total seconds and their count, and the archive's data and late files, from `/metrics`; then `VmRSS`'s anonymous and file-backed parts in kB, `RssAnon` and `RssFile`) and `probe.txt` (a line a probe write: when it was sent and its latency in ms).

The `plant` workflow runs it on a GitHub-hosted runner from a published release: Actions, **plant**, **Run workflow**, with the release's tag and the settings above. `runner` picks an x86_64 or an ARM runner (`ubuntu-24.04-arm`), and `memory` runs the whole benchmark in a container capped at that much memory and swap (`8g`, say). Its summary is the run's output. A hosted runner's job stops after 6 hours: run 64 seals there, and a week on a machine of your own. Twenty trillion readings are `TAGS=10000000 HISTORY=83349` (SPEC.md, How many), which takes about 7 TB of disk and, at the rates measured so far, one to two weeks on a 16-core machine.

## Disk per tag

[`disk/run.sh`](disk/run.sh) measures what one-second tags (the profile `second` of SPEC.md) take on disk, with released binaries: `TAGS` tags for `DAYS` days, stored to the bound `vajradb-cli suggest` proposes and losslessly, each loaded offline with `vajradb-cli import --dir --parallel` and written through a running server a window per seal. It prints each data directory's size (`du`), bytes a reading and MB a tag a year, then checks every reading of the bounded directories against its bound:

```sh
VAJRADB_BIN=/path/to/release TAGS=1000 DAYS=7 WORK=/tmp/disk disk/run.sh
```

The user guide's sizing page plans with these figures. With few tags a directory is small enough that its fixed costs show, so use a thousand tags or more.

## Local AI models

[`models/`](models/README.md) asks AI models that run on your own computer six questions about a small made-up plant, through VajraDB's MCP server and two MCP clients, goose and opencode, and records what they call and answer:

```sh
VAJRADB_BIN=/path/to/release MODELS=qwen3.5:4b WORK=/tmp/models models/run.sh
```

It needs Ollama and a client, no GPU, and 10 minutes to an hour a model. [RESULTS.md](RESULTS.md#local-ai-models) has the runs so far.

## On a machine of your own

[`plant/remote.sh`](plant/remote.sh) runs `run.sh` on another machine over SSH, for runs longer than a hosted runner allows. Rent or set up the machine yourself (Linux with glibc 2.34 or later), unpack a release for its architecture here, and:

```sh
plant/remote.sh start user@host /path/to/release TAGS=10000000 HISTORY=0 TAIL=1008 SEAL_EVERY=300 LAST_DAY=10000
plant/remote.sh status user@host       # running or not, the last lines, disk and memory
plant/remote.sh fetch user@host results  # run.log, samples.txt, probe.txt, server.log, the checks
plant/remote.sh stop user@host
```

It copies the release and this repository's committed files to `~/plant-bench` (`REMOTE_DIR`) and starts the run under `nohup`, so it outlives the SSH session. The data directory is in `~/plant-bench/work`, on the disk being measured. A week of 10 million tags at `SEAL_EVERY=300` takes 1008 × 5 minutes, three and a half days, and about 100 GB of disk.
