# Results

Every figure here comes from a run of this repository's benchmark with a published VajraDB release, and can be repeated with the settings given: the run's link, or the output kept in `results/`, has its whole output. Figures are taken from outside, as any user could: wall time, the server's resident memory (`VmRSS`), the data directory's size (`du`), the HTTP API and the server's documented `/metrics`. Newest runs first. Each release's section ends with its change from the previous release, run with the same settings on the same kind of machine.

## 0.7.3, the plant profile over a week of 10^6 tags, 2026-12-18

Release [v0.7.3](https://github.com/vajradb/vajradb/releases/tag/v0.7.3), the `x86_64-unknown-linux-gnu` archive; this repository at `63c9cf6`; the same machine and settings as 0.7.2's week below: Intel Core Ultra 9 275HX (24 cores), 64 GB, Fedora 45, the data directory on tmpfs. Its whole output is in [results/0.7.3-plant-1e6-week.txt](results/0.7.3-plant-1e6-week.txt):

```sh
VAJRADB_BIN=<the release's directory> TAGS=1000000 HISTORY=0 TAIL=1008 SEAL_EVERY=15 LAST_DAY=10000 plant/run.sh
```

| | 10^6, a week |
|---|---|
| Defining the tags (`settings --dir`) | 10.1 s |
| Writing through the server | 7.1 M readings/s (3.4 s a window), 2.3 cores |
| Windows that waited past their interval for a seal | 3 of 1,008, the longest 6.9 s more |
| Server memory while writing, mean / peak | 1,721 / 4,533 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 6.0 / 10.7 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.1 / 23 / 141 ms |
| … of those sent while a seal ran | 1.0 / 24 / 109 ms |
| Data directory after the week | 9.03 GB, 0.37 bytes a reading |
| Opening: to listening, memory then | 6.2 s, 76 MB |
| `/browse`, the root / a unit | 0.3 / 0.3 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 2.0 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 1,008 windows | 5.7 / 4.9 ms |
| `/wide`, 100 tags | 915 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 32 / 0.4 / 32 ms |
| Memory after the queries | 130 MB |
| Readings checked, outside their bound | 58.8 M, 0 |

Server memory over the week, in its steps of 64 windows (MB; peak so far in brackets): 654 (2,842), 727 (2,921), 746 (3,317), 820 (3,317), 809 (3,317), 958 (3,317), 982 (3,317), 1,046 (3,341), 392 (3,401), 503 (3,401), 877 (3,834), 1,793 (4,111), 1,757 (4,330), 2,034 (4,533), 1,624 (4,533), 1,829 (4,533). The checks: 1,000 tags over the whole week and 10,000 over its last day.

### Change from 0.7.2

| 0.7.2 → 0.7.3, a week of 10^6 tags | |
|---|---|
| Memory while writing, mean | 2,161 → 1,721 MB (-20%) |
| Memory while writing, peak | 4,487 → 4,533 MB (+1%) |
| Write latency, 99th percentile / worst | 36 / 400 → 23 / 141 ms |
| While a seal ran, 99th percentile / worst | 225 / 400 → 24 / 109 ms |
| Windows that waited past their interval for a seal | 4, the longest 18 s more → 3, the longest 6.9 s more |
| Seals, mean / longest | 6.2 / 8.1 → 6.0 / 10.7 s |
| Writing | 7.5 → 7.1 M readings/s |
| Data directory after the week | 8.86 → 9.03 GB, 0.37 → 0.37 bytes a reading |
| Opening: to listening, memory then | 2.5 s, 163 MB → 6.2 s, 76 MB |
| `/wide`, 100 tags | 456 → 915 ms |
| Memory after the queries | 324 → 130 MB |

Writes sent while a seal ran no longer wait: their 99th percentile fell from 225 to 24 ms, and the worst write of the week from 400 to 141 ms. Memory's mean fell by a fifth, but not its peak, which is set late in the week: from about the 700th window on, memory passes 3.5 GB in most seals, as it did on 0.7.2. Opening took longer, and so did `/wide`: the two releases' servers opening this week's directory in turn took 3.9 s (0.7.3) against 2.4 s (0.7.2), and their slowest of five `/wide` 2.1 s against 1.3 s, so these are 0.7.3's own and not the machine's.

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

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests (`/wide` on ARM, the year's `/plot` and `/stats` at 10^4).

### Change from 0.7.2

| 0.7.2 → 0.7.3 | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Memory while writing, mean | 120 → 70 MB (-42%) | 400 → 165 MB (-59%) | 1,345 → 1,185 MB (-12%) | 1,315 → 1,232 MB (-6%) |
| Memory while writing, peak | 219 → 146 MB (-33%) | 738 → 433 MB (-41%) | 2,688 → 2,354 MB (-12%) | 2,370 → 2,568 MB (+8%) |
| Write latency, 99th percentile | 12.4 → 6.4 ms | 22.8 → 6.4 ms | 205 → 16.5 ms | 63.1 → 17.3 ms |
| Write latency, worst | 552 → 210 ms | 75.2 → 11.3 ms | 912 → 620 ms | 439 → 177 ms |
| While a seal ran, 99th percentile / worst | 17.5 / 17.5 → 1.8 / 17.8 ms | 27.8 / 36.0 → 1.4 / 4.9 ms | 387 / 663 → 17.9 / 59.0 ms | 344 / 439 → 15.2 / 94.2 ms |
| Seals, mean | 0.12 → 0.16 s | 1.0 → 0.8 s | 9.4 → 7.7 s | 8.4 → 9.6 s |
| Writing | 1.5 → 1.2 M readings/s | 1.4 → 2.1 M readings/s | 1.3 → 1.8 M readings/s | 1.9 → 1.8 M readings/s |
| Bytes a reading after 64 seals | 0.50 → 0.50 | 0.47 → 0.47 | 0.74 → 0.63 | 0.65 → 0.75 |
| Memory after the queries | 56 → 47 MB | 61 → 50 MB | 361 → 83 MB | 209 → 86 MB |

Writes wait much less, above all while a seal runs: at a million tags the 99th percentile of those fell from 0.34 to 0.39 s to under 20 ms. Memory while writing is lower at every size but the ARM run's peak. Figures that 0.7.3 did not set out to change (a seal's time, writing, a short run's bytes a reading, query times) move both ways from one hosted run to the next.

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

### Change from 0.7.1

None to give: this is the first week published.

## 0.7.2, the plant profile over 64 seals, 2026-12-18

Release [v0.7.2](https://github.com/vajradb/vajradb/releases/tag/v0.7.2), run after its release so that 0.7.3 has a release before it to compare with; this repository at `8e5d0dc`; the same runners and settings as 0.7.1's below, `HISTORY=0 TAIL=64 LAST_DAY=10000` and the settings below; each run's whole output is in `results/0.7.2-plant-*-64.txt`:

| Run | `TAGS` | `SEAL_EVERY` | Runner |
|---|---|---|---|
| [50248356653](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50248356653) | 10,000 | 5 | `ubuntu-24.04` |
| [50248361043](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50248361043) | 100,000 | 10 | `ubuntu-24.04` |
| [50248365276](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50248365276) | 1,000,000 | 30 | `ubuntu-24.04` |
| [50248369547](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50248369547) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` |

| | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.13 s | 1.7 s | 16.6 s | 18.3 s |
| Writing through the server | 1.5 M readings/s | 1.4 M readings/s | 1.3 M readings/s | 1.9 M readings/s |
| Server memory while writing, mean / peak | 120 / 219 MB | 400 / 738 MB | 1,345 / 2,688 MB | 1,315 / 2,370 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.12 / 0.15 s | 1.0 / 1.1 s | 9.4 / 11.2 s | 8.4 / 8.7 s |
| Write latency, median / 99th percentile / worst | 1.0 / 12.4 / 552 ms | 0.9 / 22.8 / 75.2 ms | 2.5 / 205 / 912 ms | 1.2 / 63.1 / 439 ms |
| Write latency while a seal ran, median / 99th percentile / worst | 1.1 / 17.5 / 17.5 ms | 0.9 / 27.8 / 36.0 ms | 0.9 / 387 / 663 ms | 1.0 / 344 / 439 ms |
| Data directory after 64 seals, bytes a reading | 0.50 | 0.47 | 0.74 | 0.65 |
| Opening: to listening, memory then | 0.03 s, 39 MB | 0.05 s, 43 MB | 3.4 s, 83 MB | 1.3 s, 71 MB |
| `/browse`, the root / a unit | 0.2 / 0.2 ms | 0.3 / 0.4 ms | 0.3 / 0.3 ms | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.2 / 0.2 ms | 0.5 / 0.3 ms | 2.1 / 0.2 ms | 2.2 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.7 / 0.6 ms | 0.8 / 0.8 ms | 1.4 / 1.3 ms | 1.8 / 1.7 ms |
| `/wide`, 100 tags | 30.4 ms | 54.0 ms | 394 ms | 163 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 46.3 / 0.2 / 48.2 ms | 58.1 / 0.4 / 60.7 ms | 31.7 / 0.2 / 34.7 ms | 36.0 / 0.3 / 36.3 ms |
| Memory after the queries | 56 MB | 61 MB | 361 MB | 209 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |

Query times are medians.

### Change from 0.7.1

| 0.7.1 → 0.7.2 | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Memory while writing, mean | 123 → 120 MB (-2%) | 404 → 400 MB (-1%) | 1,643 → 1,345 MB (-18%) | 1,712 → 1,315 MB (-23%) |
| Memory while writing, peak | 204 → 219 MB (+7%) | 698 → 738 MB (+6%) | 3,535 → 2,688 MB (-24%) | 3,311 → 2,370 MB (-28%) |
| Write latency, 99th percentile | 3.9 → 12.4 ms | 62.5 → 22.8 ms | 567 → 205 ms | 609 → 63.1 ms |
| Write latency, worst | 50.9 → 552 ms | 92.5 → 75.2 ms | 1886 → 912 ms | 2439 → 439 ms |
| While a seal ran, 99th percentile / worst | 3.1 / 3.1 → 17.5 / 17.5 ms | 57.9 / 92.5 → 27.8 / 36.0 ms | 567 / 1886 → 387 / 663 ms | 618 / 2439 → 344 / 439 ms |
| Seals, mean | 0.13 → 0.12 s | 1.3 → 1.0 s | 9.8 → 9.4 s | 11.0 → 8.4 s |
| Writing | 1.9 → 1.5 M readings/s | 1.3 → 1.4 M readings/s | 1.6 → 1.3 M readings/s | 1.4 → 1.9 M readings/s |
| Bytes a reading after 64 seals | 0.50 → 0.50 | 0.47 → 0.47 | 0.74 → 0.74 | 0.73 → 0.65 |
| Memory after the queries | 55 → 56 MB | 59 → 61 MB | 355 → 361 MB | 352 → 209 MB |

At a million tags memory while writing fell by a fifth to over a quarter and writes waited less; at 10^4 and 10^5 tags memory is about the same.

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

### Change from 0.7.0

None to give: the one run of 0.7.0 in this repository's workflow (135 windows loaded offline and 27 written through the server, at 10^5 tags) used other settings.
