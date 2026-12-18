# 0.7.1

Release [v0.7.1](https://github.com/vajradb/vajradb/releases/tag/v0.7.1). Each run's whole output is beside this page.

## The plant profile over 64 seals, 2026-12-17

This repository at `2d1840b`; GitHub-hosted runners for public repositories (4 cores, 16 GB): `ubuntu-24.04`, and `ubuntu-24.04-arm` inside a container capped at 8 GB of memory and swap. The plant profile (SPEC.md), seed 1, written through a running server one window of 600 s a seal, the server's `--seal-every` shortened to the interval below; then a year of one one-second tag loaded beside it, the queries each asked 5 times, and the answers checked. Settings: `HISTORY=0 TAIL=64 LAST_DAY=10000` (the rest default) and the settings below.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [49989542983](https://github.com/vajradb/vajradb-benchmarks/actions/runs/49989542983) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [49989532334](https://github.com/vajradb/vajradb-benchmarks/actions/runs/49989532334) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [49989509632](https://github.com/vajradb/vajradb-benchmarks/actions/runs/49989509632) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [49989520968](https://github.com/vajradb/vajradb-benchmarks/actions/runs/49989520968) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.7.1 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.11 s | 1.7 s | 13.3 s | 18.6 s |
| Writing through the server | 1.9 M readings/s (0.1 s a window), 0.1 cores | 1.3 M readings/s (1.9 s a window), 0.6 cores | 1.6 M readings/s (15.2 s a window), 1.5 cores | 1.4 M readings/s (16.7 s a window), 1.6 cores |
| Windows that waited past their interval for a seal | 4 of 64, the longest 0.4 s more | 1 of 64, the longest 2.0 s more | 6 of 64, the longest 34.2 s more | 5 of 64, the longest 36.2 s more |
| Server memory while writing, mean / peak | 123 / 204 MB | 404 / 698 MB | 1,643 / 3,535 MB | 1,712 / 3,311 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.13 / 0.13 s, none longer than the interval | 1.3 / 1.3 s, none longer than the interval | 9.8 / 11.1 s, none longer than the interval | 11.0 / 13.9 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.0 / 3.9 / 50.9 ms | 1.3 / 62.5 / 92.5 ms | 5.9 / 567 / 1,886 ms | 9.0 / 609 / 2,439 ms |
| … of those sent while a seal ran | 0.9 / 3.1 / 3.1 ms | 1.3 / 57.9 / 92.5 ms | 4.4 / 567 / 1,886 ms | 4.1 / 618 / 2,439 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.50 | 71 MB, 0.47 | 1.14 GB, 0.74 | 1.13 GB, 0.73 |
| Opening: to listening, memory then | 0.01 s, 39 MB | 0.05 s, 42 MB | 2.9 s, 77 MB | 2.9 s, 75 MB |
| `/browse`, the root / a unit | 0.1 / 0.2 ms | 0.4 / 0.5 ms | 0.2 / 0.2 ms | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.1 / 0.1 ms | 0.6 / 0.3 ms | 2.0 / 0.1 ms | 2.2 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.5 / 0.5 ms | 0.9 / 0.8 ms | 1.3 / 1.2 ms | 1.9 / 1.9 ms |
| `/wide`, 100 tags | 38.6 ms | 54.6 ms | 377 ms | 498 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 52.6 / 0.1 / 51.5 ms | 60.3 / 0.4 / 61.6 ms | 34.8 / 0.1 / 33.0 ms | 35.9 / 0.3 / 36.0 ms |
| Memory after the queries | 55 MB | 59 MB | 355 MB | 352 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians. Write latency is of one reading written every 0.1 s by a separate client while the windows are written. The data directory's bytes a reading fall as readings accumulate, as the tags' definitions are a larger share of a short run: a week is the figure to plan with.

### Change from 0.7.0

None to give: the one run of 0.7.0 in this repository's workflow (135 windows loaded offline and 27 written through the server, at 10^5 tags) used other settings.
