# VajraDB benchmarks

Benchmarks of [VajraDB](https://github.com/vajradb/vajradb), the industrial time-series historian, that anyone can repeat and check: the readings, the steps to load them and the checks of the answers are here, and the heavy work is done by released VajraDB binaries.

## The plant profile

[`plant/SPEC.md`](plant/SPEC.md) defines the readings of a plant's historian at the rates a production server of a million tags reported: 0.04 readings a tag a second on average, bursts of 0.3, a level, a slow wave and noise per tag, one tag in five lossless and the rest bounded as `vajradb-cli suggest` proposes. Every reading follows from a seed by integer arithmetic, so any machine produces the same ones, and nothing needs downloading. `plant` is that definition as a small Rust program with no dependencies:

```sh
cargo build --release --manifest-path plant/Cargo.toml
plant/target/release/plant readings --tags 1000 --to 144 > day.csv    # a day of 1,000 tags
plant/target/release/plant check --tags 1000 --to 144 --dev 0.2       # against a server
```

[`plant/run.sh`](plant/run.sh) runs the benchmark with released binaries (`VAJRADB_BIN`, a release with `vajradb-cli import --parallel`):

1. the bound from `vajradb-cli suggest` on a day of tag 0, and every tag's settings (`plant settings`) loaded into a new data directory (`vajradb-cli settings --dir`);
2. the history written offline: `vajradb-cli import --dir --parallel`, fed by one generator per core through pipes (`plant readings --part K/M`), so nothing is stored but the data directory;
3. the most recent windows written through a running `vajradb-server` (`vajradb-cli import --server --parallel`);
4. the server restarted and its answers checked over the HTTP API (`plant check`): a sample of tags over the whole history and every tag over the last day, against the readings regenerated from the seed. It fails if any reading is outside its tag's bound.

```sh
VAJRADB_BIN=/path/to/release TAGS=100000 HISTORY=135 WORK=/tmp/plant plant/run.sh
```

The `plant` workflow runs it on a GitHub-hosted runner from a published release: Actions, **plant**, **Run workflow**, with the release's tag and the sizes. It prints the readings a second loaded each way, the archive's size and the checks' totals. Twenty trillion readings are `TAGS=10000000 HISTORY=83349` (SPEC.md, How many), which takes about 7 TB of disk and, at the rates measured so far, one to two weeks on a 16-core machine.
