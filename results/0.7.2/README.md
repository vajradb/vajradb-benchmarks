# 0.7.2

Release [v0.7.2](https://github.com/vajradb/vajradb/releases/tag/v0.7.2). Each run's whole output is beside this page.

## The plant profile over a week of 10^6 tags, 2026-12-17

The `x86_64-unknown-linux-gnu` archive; this repository at `5980d9a`; one machine, Intel Core Ultra 9 275HX (24 cores), 64 GB, Fedora 45, the data directory on tmpfs (in memory, so disk speed plays no part). The plant profile (SPEC.md), seed 1, a week of it: 1,008 windows of 600 s written through a running server, one a seal, the server's `--seal-every` shortened to 15 s; then a year of one one-second tag loaded beside it, the queries each asked 5 times, and the answers checked. Output: [week-1e6.txt](week-1e6.txt).

```sh
VAJRADB_BIN=<the release's directory> TAGS=1000000 HISTORY=0 TAIL=1008 SEAL_EVERY=15 LAST_DAY=10000 plant/run.sh
```

<!-- table week-1e6 0.7.2 -->
|  | 10^6, a week |
|---|---|
| Defining the tags (`settings --dir`) | 9.6 s |
| Writing through the server | 7.5 M readings/s (3.2 s a window), 2.2 cores |
| Windows that waited past their interval for a seal | 4 of 1,008, the longest 18.0 s more |
| Server memory while writing, mean / peak | 2,161 / 4,487 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 6.2 / 8.1 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.0 / 36.4 / 400 ms |
| … of those sent while a seal ran | 1.0 / 224 / 400 ms |
| Data directory at the end, and bytes a reading | 8.86 GB, 0.37 |
| Opening: to listening, memory then | 2.5 s, 163 MB |
| `/browse`, the root / a unit | 0.5 / 0.3 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 1.9 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 1,008 windows | 5.0 / 4.2 ms |
| `/wide`, 100 tags | 456 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 32.5 / 0.7 / 34.4 ms |
| Memory after the queries | 324 MB |
| Readings checked, outside their bound | 58.8 M, 0 |

Server memory over the run, every 64 windows (MB; peak so far in brackets): 1,334 (3,028), 1,501 (3,254), 1,526 (3,306), 1,516 (3,458), 1,675 (3,521), 1,698 (3,532), 1,816 (3,532), 1,899 (3,647), 1,359 (3,940), 1,360 (3,940), 1,482 (4,006), 1,744 (4,304), 2,427 (4,304), 3,114 (4,423), 2,609 (4,487), 2,878 (4,487).
<!-- end -->

The checks: 1,000 tags over the whole week and 10,000 over its last day.

### Change from 0.7.1

None to give: this is the first week published.

## The plant profile over 64 seals, 2026-12-18

Run after its release so that 0.7.3 has a release before it to compare with; this repository at `8e5d0dc`; the same runners and settings as [0.7.1's](../0.7.1/README.md), `HISTORY=0 TAIL=64 LAST_DAY=10000` and the settings below.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [50248356653](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50248356653) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [50248361043](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50248361043) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [50248365276](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50248365276) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [50248369547](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50248369547) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.7.2 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.13 s | 1.7 s | 16.6 s | 18.3 s |
| Writing through the server | 1.5 M readings/s (0.2 s a window), 0.1 cores | 1.4 M readings/s (1.8 s a window), 0.5 cores | 1.3 M readings/s (17.9 s a window), 1.7 cores | 1.9 M readings/s (12.7 s a window), 1.6 cores |
| Windows that waited past their interval for a seal | 3 of 64, the longest 0.5 s more | 1 of 64, the longest 1.9 s more | 10 of 64, the longest 36.5 s more | 5 of 64, the longest 34.6 s more |
| Server memory while writing, mean / peak | 120 / 219 MB | 400 / 738 MB | 1,345 / 2,688 MB | 1,315 / 2,370 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.12 / 0.15 s, none longer than the interval | 1.0 / 1.1 s, none longer than the interval | 9.4 / 11.2 s, none longer than the interval | 8.4 / 8.7 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.0 / 12.4 / 552 ms | 0.9 / 22.8 / 75.2 ms | 2.5 / 205 / 912 ms | 1.2 / 63.1 / 439 ms |
| … of those sent while a seal ran | 1.1 / 17.5 / 17.5 ms | 0.9 / 27.8 / 36.0 ms | 0.9 / 387 / 663 ms | 1.0 / 344 / 439 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.50 | 71 MB, 0.47 | 1.14 GB, 0.74 | 993 MB, 0.65 |
| Opening: to listening, memory then | 0.03 s, 39 MB | 0.05 s, 43 MB | 3.4 s, 83 MB | 1.3 s, 71 MB |
| `/browse`, the root / a unit | 0.2 / 0.2 ms | 0.3 / 0.4 ms | 0.3 / 0.3 ms | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.2 / 0.2 ms | 0.5 / 0.3 ms | 2.1 / 0.2 ms | 2.2 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.7 / 0.6 ms | 0.8 / 0.8 ms | 1.4 / 1.3 ms | 1.8 / 1.7 ms |
| `/wide`, 100 tags | 30.4 ms | 54.0 ms | 394 ms | 163 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 46.3 / 0.2 / 48.2 ms | 58.1 / 0.4 / 60.7 ms | 31.7 / 0.2 / 34.7 ms | 36.0 / 0.3 / 36.3 ms |
| Memory after the queries | 56 MB | 61 MB | 361 MB | 209 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians.

### Change from 0.7.1

<!-- change hosted 0.7.1 0.7.2 -->
| 0.7.1 → 0.7.2 | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Memory while writing, mean | 123 → 120 MB (-2%) | 404 → 400 MB (-1%) | 1,643 → 1,345 MB (-18%) | 1,712 → 1,315 MB (-23%) |
| Memory while writing, peak | 204 → 219 MB (+7%) | 698 → 738 MB (+6%) | 3,535 → 2,688 MB (-24%) | 3,311 → 2,370 MB (-28%) |
| Write latency, 99th percentile / worst | 3.9 / 50.9 → 12.4 / 552 ms | 62.5 / 92.5 → 22.8 / 75.2 ms | 567 / 1,886 → 205 / 912 ms | 609 / 2,439 → 63.1 / 439 ms |
| While a seal ran, 99th percentile / worst | 3.1 / 3.1 → 17.5 / 17.5 ms | 57.9 / 92.5 → 27.8 / 36.0 ms | 567 / 1,886 → 387 / 663 ms | 618 / 2,439 → 344 / 439 ms |
| Seals, mean / longest | 0.13 / 0.13 s → 0.12 / 0.15 s | 1.3 / 1.3 s → 1.0 / 1.1 s | 9.8 / 11.1 s → 9.4 / 11.2 s | 11.0 / 13.9 s → 8.4 / 8.7 s |
| Writing | 1.9 → 1.5 M readings/s | 1.3 → 1.4 M readings/s | 1.6 → 1.3 M readings/s | 1.4 → 1.9 M readings/s |
| Bytes a reading at the end | 0.50 → 0.50 | 0.47 → 0.47 | 0.74 → 0.74 | 0.73 → 0.65 |
| Opening: to listening | 0.01 s → 0.03 s | 0.05 s → 0.05 s | 2.9 s → 3.4 s | 2.9 s → 1.3 s |
| `/wide`, 100 tags | 38.6 → 30.4 ms | 54.6 → 54.0 ms | 377 → 394 ms | 498 → 163 ms |
| Memory after the queries | 55 → 56 MB | 59 → 61 MB | 355 → 361 MB | 352 → 209 MB |
<!-- end -->

At a million tags memory while writing fell by a fifth to over a quarter and writes waited less; at 10^4 and 10^5 tags memory is about the same.
