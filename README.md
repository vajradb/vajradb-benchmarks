# VajraDB benchmarks

Benchmarks of [VajraDB](https://github.com/vajradb/vajradb), the industrial time-series historian, that anyone can repeat and check: the readings, the steps to load them and the checks of the answers are here, and the heavy work is done by released VajraDB binaries.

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
3. the most recent windows written through a running `vajradb-server` (`vajradb-cli import --server --parallel`): at once, or with `SEAL_EVERY` one window of 600 s per seal, the server's `--seal-every` shortened so that it seals every 10 minutes of the readings' time. Meanwhile the server's memory and its seals (`vajradb_seal_duration_seconds`, `vajradb_last_seal_timestamp_seconds`) are sampled every second, and a reading of a tag of its own (`probe/write`) is written every 0.1 s and timed. It prints the readings a second, the seals' duration, the server's memory (mean and peak), the writes' latency (all of them, and those sent while a seal ran) and, every 64 windows, the memory and the disk;
4. the disk: the whole data directory, its `archive/` and `catalog.redb` (see the user guide's Data on disk), and bytes a reading;
5. the server stopped and started again: the time from its start to its `listening on` line, and its memory then;
6. a year of one one-second tag loaded offline beside them (`YEAR`, profile `second`), then the queries of the user guide's Running the server, each asked `RUNS` times, the median and worst time of its whole answer: `/browse` at the root and of one unit, `/tags?search=` with text in 1 tag in 10,000 and in none, tag 0's `/recorded` and `/interpolated` over all its readings, `/wide` over 100 tags spread over the catalog, and `/plot`, `/time-weighted` and `/stats` over the one-second tag's year; then the server's memory;
7. its answers checked over the HTTP API (`plant check`): a sample of tags over the whole history and every tag (or `LAST_DAY` of them) over the last day, against the readings regenerated from the seed. It fails if any reading is outside its tag's bound.

```sh
VAJRADB_BIN=/path/to/release TAGS=100000 HISTORY=135 WORK=/tmp/plant plant/run.sh
```

| Figure | Settings |
|---|---|
| Loading history, offline and through a server | `TAGS=100000 HISTORY=135` (the defaults otherwise) |
| A week of writes at a million tags: memory, seals, write latency, disk, opening, queries | `TAGS=1000000 HISTORY=0 TAIL=1008 SEAL_EVERY=15 LAST_DAY=10000` |
| The same over 64 seals, or at 10^4 to 10^7 tags | `TAIL=64`, `TAGS=10000` ... `10000000` |
| One reading a tag a seal instead of the plant profile | `PROFILE=one` |
| Defining the tags through a server | `DEFINE=server` |

`SEAL_EVERY` must be longer than writing a window takes, or the windows fall behind their seals (the run says how many did): a window of a million tags at the plant profile is 24 million readings, about 13 s on a 24-core machine.

The `plant` workflow runs it on a GitHub-hosted runner from a published release: Actions, **plant**, **Run workflow**, with the release's tag and the settings above. `runner` picks an x86_64 or an ARM runner (`ubuntu-24.04-arm`), and `memory` runs the whole benchmark in a container capped at that much memory and swap (`8g`, say). Its summary is the run's output. A hosted runner's job stops after 6 hours, which a week of a million tags does not fit in on a 4-core runner: run 64 seals there, or the week on a larger machine. Twenty trillion readings are `TAGS=10000000 HISTORY=83349` (SPEC.md, How many), which takes about 7 TB of disk and, at the rates measured so far, one to two weeks on a 16-core machine.
