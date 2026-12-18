# Results

Every figure here comes from a run of this repository's benchmark with a published VajraDB release, and can be repeated with the settings given: the run's link, or the output kept in `results/`, has its whole output. Figures are taken from outside, as any user could: wall time, the server's resident memory (`VmRSS`), the data directory's size (`du`), the HTTP API and the server's documented `/metrics`. Newest runs first.

## 0.7.3, the plant profile over 64 seals, 2026-12-18

Release [v0.7.3](https://github.com/vajradb/vajradb/releases/tag/v0.7.3); this repository at `63c9cf6`; the same runners and settings as 0.7.1's below (GitHub-hosted, 4 cores, 16 GB: `ubuntu-24.04`, and `ubuntu-24.04-arm` inside a container capped at 8 GB of memory and swap), `HISTORY=0 TAIL=64 LAST_DAY=10000` and the settings below; each run's whole output is in `results/0.7.3-plant-*-64.txt`:

| Run | `TAGS` | `SEAL_EVERY` | Runner |
|---|---|---|---|
| [50241434459](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50241434459) | 10,000 | 5 | `ubuntu-24.04` |
| [50241438797](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50241438797) | 100,000 | 10 | `ubuntu-24.04` |
| [50241442937](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50241442937) | 1,000,000 | 30 | `ubuntu-24.04` |
| [50241446967](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50241446967) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` |

| | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.16 s | 1.22 s | 14.0 s | 18.3 s |
| Writing through the server | 1.2 M readings/s | 2.1 M readings/s | 1.8 M readings/s | 1.8 M readings/s |
| Server memory while writing, mean / peak | 70 / 146 MB | 165 / 433 MB | 1,185 / 2,354 MB | 1,232 / 2,568 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.16 / 0.18 s | 0.80 / 0.83 s | 7.7 / 8.7 s | 9.6 / 10.3 s |
| Write latency, median / 99th percentile / worst | 0.9 / 6.4 / 210 ms | 0.8 / 6.4 / 11 ms | 1.0 / 16.5 / 621 ms | 1.2 / 17.3 / 177 ms |
| Write latency while a seal ran, median / 99th percentile / worst | 1.1 / 1.8 / 18 ms | 0.7 / 1.4 / 4.9 ms | 1.0 / 17.9 / 59 ms | 1.1 / 15.2 / 94 ms |
| Data directory after 64 seals, bytes a reading | 0.50 | 0.47 | 0.63 | 0.75 |
| Opening: to listening, memory then | 0.03 s, 39 MB | 0.05 s, 42 MB | 1.4 s, 71 MB | 4.2 s, 71 MB |
| `/browse`, the root / a unit | 0.3 / 0.4 ms | 0.2 / 0.2 ms | 0.2 / 0.2 ms | 0.3 / 0.3 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.3 / 0.3 ms | 0.3 / 0.1 ms | 1.8 / 0.2 ms | 2.3 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.8 / 0.8 ms | 0.7 / 0.6 ms | 1.2 / 1.1 ms | 2.0 / 2.0 ms |
| `/wide`, 100 tags | 74 ms | 50 ms | 116 ms | 686 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 89 / 0.3 / 92 ms | 69 / 0.2 / 67 ms | 65 / 0.2 / 69 ms | 54 / 0.2 / 55 ms |
| Memory after the queries | 47 MB | 50 MB | 83 MB | 86 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests (`/wide` on ARM, the year's `/plot` and `/stats` at 10^4). Against 0.7.1 on the same runners, at a million tags: memory while writing about 30% lower, and writes' 99th percentile latency from about 0.6 s to 17 ms.

## 0.7.2, the plant profile over a week of 10^6 tags, 2026-12-17

Release [v0.7.2](https://github.com/vajradb/vajradb/releases/tag/v0.7.2), the `x86_64-unknown-linux-gnu` archive; this repository at `5980d9a`; one machine, Intel Core Ultra 9 275HX (24 cores), 64 GB, Fedora 45, the data directory on tmpfs (in memory, so disk speed plays no part). The plant profile (SPEC.md), seed 1, a week of it: 1,008 windows of 600 s written through a running server, one a seal, the server's `--seal-every` shortened to 15 s; then a year of one one-second tag loaded beside it, the queries each asked 5 times, and the answers checked. Run with `plant/run.sh`, its whole output in [results/0.7.2-plant-1e6-week.txt](results/0.7.2-plant-1e6-week.txt):

```sh
VAJRADB_BIN=<the release's directory> TAGS=1000000 HISTORY=0 TAIL=1008 SEAL_EVERY=15 LAST_DAY=10000 plant/run.sh
```

| | 10^6, a week |
|---|---|
| Defining the tags (`settings --dir`) | 9.6 s |
| Writing through the server | 7.5 M readings/s (3.2 s a window), 2.2 cores |
| Windows that waited past their interval for a seal | 4 of 1,008, the longest 18 s more |
| Server memory while writing, mean / peak | 2,161 / 4,487 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 6.2 / 8.1 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.0 / 36 / 400 ms |
| … of those sent while a seal ran | 1.0 / 225 / 400 ms |
| Data directory after the week | 8.86 GB, 0.37 bytes a reading |
| Opening: to listening, memory then | 2.5 s, 163 MB |
| `/browse`, the root / a unit | 0.5 / 0.3 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 1.9 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 1,008 windows | 5.0 / 4.2 ms |
| `/wide`, 100 tags | 456 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 33 / 0.7 / 34 ms |
| Memory after the queries | 324 MB |
| Readings checked, outside their bound | 58.8 M, 0 |

Server memory over the week, in its steps of 64 windows (MB; peak so far in brackets): 1,334 (3,028), 1,501 (3,254), 1,526 (3,306), 1,516 (3,458), 1,675 (3,521), 1,698 (3,532), 1,816 (3,532), 1,899 (3,647), 1,359 (3,940), 1,360 (3,940), 1,482 (4,006), 1,744 (4,304), 2,427 (4,304), 3,114 (4,423), 2,609 (4,487), 2,878 (4,487). The checks: 1,000 tags over the whole week and 10,000 over its last day.

## 0.7.1, the plant profile over 64 seals, 2026-12-17

Release [v0.7.1](https://github.com/vajradb/vajradb/releases/tag/v0.7.1); this repository at `2d1840b`; GitHub-hosted runners for public repositories (4 cores, 16 GB): `ubuntu-24.04`, and `ubuntu-24.04-arm` inside a container capped at 8 GB of memory and swap. The plant profile (SPEC.md), seed 1, written through a running server one window of 600 s a seal, the server's `--seal-every` shortened to the interval below; then a year of one one-second tag loaded beside it, the queries each asked 5 times, and the answers checked.

Settings: `HISTORY=0 TAIL=64 LAST_DAY=10000` (the rest default) and the settings below; each run's whole output is in `results/0.7.1-plant-*-64.txt`:

| Run | `TAGS` | `SEAL_EVERY` | Runner |
|---|---|---|---|
| [49989542983](https://github.com/vajradb/vajradb-benchmarks/actions/runs/49989542983) | 10,000 | 5 | `ubuntu-24.04` |
| [49989532334](https://github.com/vajradb/vajradb-benchmarks/actions/runs/49989532334) | 100,000 | 10 | `ubuntu-24.04` |
| [49989509632](https://github.com/vajradb/vajradb-benchmarks/actions/runs/49989509632) | 1,000,000 | 30 | `ubuntu-24.04` |
| [49989520968](https://github.com/vajradb/vajradb-benchmarks/actions/runs/49989520968) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` |

| | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.11 s | 1.74 s | 13.3 s | 18.6 s |
| Writing through the server | 1.9 M readings/s | 1.3 M readings/s | 1.6 M readings/s | 1.4 M readings/s |
| Server memory while writing, mean / peak | 123 / 204 MB | 404 / 698 MB | 1,643 / 3,535 MB | 1,712 / 3,311 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.13 / 0.13 s | 1.26 / 1.31 s | 9.8 / 11.1 s | 11.0 / 13.9 s |
| Write latency, median / 99th percentile / worst | 1.0 / 3.9 / 51 ms | 1.3 / 62 / 93 ms | 5.9 / 567 / 1,886 ms | 9.0 / 609 / 2,439 ms |
| Data directory after 64 seals, bytes a reading | 0.50 | 0.47 | 0.74 | 0.73 |
| Opening: to listening, memory then | 0.01 s, 39 MB | 0.05 s, 42 MB | 2.9 s, 77 MB | 2.9 s, 75 MB |
| `/browse`, the root / a unit | 0.1 / 0.2 ms | 0.4 / 0.5 ms | 0.2 / 0.2 ms | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.1 / 0.1 ms | 0.6 / 0.3 ms | 2.0 / 0.1 ms | 2.2 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.5 / 0.5 ms | 0.9 / 0.8 ms | 1.3 / 1.2 ms | 1.9 / 1.9 ms |
| `/wide`, 100 tags | 39 ms | 55 ms | 377 ms | 499 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 53 / 0.1 / 52 ms | 60 / 0.4 / 62 ms | 35 / 0.1 / 33 ms | 36 / 0.3 / 36 ms |
| Memory after the queries | 55 MB | 59 MB | 355 MB | 352 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |

Query times are medians. Write latency is of one reading written every 0.1 s by a separate client while the windows are written. The data directory's bytes a reading fall as readings accumulate, as the tags' definitions are a larger share of a short run: a week is the figure to plan with.
