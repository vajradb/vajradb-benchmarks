# 0.7.7

Release [v0.7.7](https://github.com/vajradb/vajradb/releases/tag/v0.7.7). Each run's whole output is beside this page. 0.7.7 makes history loaded offline (`vajradb-cli import --dir`) take less disk; it has no week of its own yet, so [0.7.4's](../0.7.4/README.md) stands for it. Its disk per tag is measured below.

## The plant profile over 64 seals, 2026-12-20

This repository at `700913b`; the same runners and settings as [0.7.6's](../0.7.6/README.md#the-plant-profile-over-64-seals-2026-12-19), and from this release a run of 10^5 tags on ARM capped at 8 GB too. Output: `hosted-*-64.txt`.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [50583540245](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50583540245) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [50583542687](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50583542687) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [50583544633](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50583544633) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [50583546619](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50583546619) | 100,000 | 10 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e5-arm-8g-64.txt](hosted-1e5-arm-8g-64.txt) |
| [50583548859](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50583548859) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.7.7 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.14 s | 1.7 s | 16.1 s | 1.3 s | 18.7 s |
| Writing through the server | 1.3 M readings/s (0.2 s a window), 0.1 cores | 1.3 M readings/s (1.9 s a window), 0.6 cores | 1.2 M readings/s (20.4 s a window), 1.7 cores | 2.4 M readings/s (1.0 s a window), 0.3 cores | 1.8 M readings/s (13.5 s a window), 1.7 cores |
| Windows that waited past their interval for a seal | 5 of 64, the longest 0.2 s more | 2 of 64, the longest 1.6 s more | 23 of 64, the longest 23.8 s more | 1 of 64, the longest 1.4 s more | 5 of 64, the longest 10.0 s more |
| Server memory while writing, mean / peak | 65 / 136 MB | 139 / 414 MB | 1,044 / 2,622 MB | 135 / 425 MB | 1,006 / 1,764 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.13 / 0.24 s, none longer than the interval | 1.1 / 1.1 s, none longer than the interval | 9.4 / 12.4 s, none longer than the interval | 0.77 / 0.88 s, none longer than the interval | 10.0 / 11.0 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 0.9 / 81.9 / 385 ms | 0.9 / 9.6 / 298 ms | 3.5 / 223 / 1,582 ms | 0.6 / 7.1 / 61.3 ms | 1.3 / 18.6 / 878 ms |
| … of those sent while a seal ran | 0.9 / 152 / 152 ms | 0.9 / 3.8 / 6.6 ms | 1.0 / 179 / 1,137 ms | 0.7 / 4.5 / 8.9 ms | 1.1 / 13.9 / 90.4 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.49 | 71 MB, 0.46 | 1.11 GB, 0.72 | 71 MB, 0.46 | 1.15 GB, 0.75 |
| Opening: to listening, memory then | 0.02 s, 40 MB | 0.03 s, 42 MB | 0.63 s, 72 MB | 0.03 s, 41 MB | 0.63 s, 71 MB |
| `/browse`, the root / a unit | 0.2 / 0.3 ms | 0.4 / 0.4 ms | 0.3 / 0.3 ms | 0.2 / 0.2 ms | 0.3 / 0.3 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.3 / 0.2 ms | 0.6 / 0.4 ms | 2.1 / 0.2 ms | 0.3 / 0.1 ms | 2.3 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.6 / 0.6 ms | 0.8 / 0.8 ms | 1.2 / 1.2 ms | 0.5 / 0.4 ms | 1.6 / 1.6 ms |
| `/wide`, 100 tags | 13.8 ms | 17.3 ms | 93.5 ms | 11.8 ms | 99.2 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 22.0 / 0.3 / 22.2 ms | 24.4 / 0.3 / 25.0 ms | 26.5 / 0.3 / 27.5 ms | 17.9 / 0.1 / 14.9 ms | 29.2 / 0.2 / 29.1 ms |
| Memory after the queries | 48 MB | 52 MB | 81 MB | 49 MB | 79 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.7.6

<!-- change hosted 0.7.6 0.7.7 -->
| 0.7.6 → 0.7.7 | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Memory while writing, mean | 64 → 65 MB (+2%) | 138 → 139 MB (+1%) | 1,177 → 1,044 MB (-11%) | 132 → 135 MB (+2%) | 1,025 → 1,006 MB (-2%) |
| Memory while writing, peak | 136 → 136 MB (+0%) | 395 → 414 MB (+5%) | 2,636 → 2,622 MB (-1%) | 398 → 425 MB (+7%) | 2,254 → 1,764 MB (-22%) |
| Write latency, 99th percentile / worst | 5.8 / 246 → 81.9 / 385 ms | 10.0 / 408 → 9.6 / 298 ms | 47.6 / 758 → 223 / 1,582 ms | 6.8 / 29.0 → 7.1 / 61.3 ms | 14.5 / 146 → 18.6 / 878 ms |
| While a seal ran, 99th percentile / worst | 1.6 / 1.6 → 152 / 152 ms | 3.2 / 8.6 → 3.8 / 6.6 ms | 46.6 / 370 → 179 / 1,137 ms | 3.1 / 7.6 → 4.5 / 8.9 ms | 12.2 / 102 → 13.9 / 90.4 ms |
| Seals, mean / longest | 0.16 / 0.17 s → 0.13 / 0.24 s | 1.1 / 1.1 s → 1.1 / 1.1 s | 12.3 / 16.3 s → 9.4 / 12.4 s | 0.88 / 0.92 s → 0.77 / 0.88 s | 9.7 / 10.1 s → 10.0 / 11.0 s |
| Writing | 1.2 → 1.3 M readings/s | 1.3 → 1.3 M readings/s | 1.2 → 1.2 M readings/s | 2.0 → 2.4 M readings/s | 1.9 → 1.8 M readings/s |
| Bytes a reading at the end | 0.49 → 0.49 | 0.46 → 0.46 | 0.72 → 0.72 | 0.46 → 0.46 | 0.75 → 0.75 |
| Opening: to listening | 0.01 s → 0.02 s | 0.03 s → 0.03 s | 0.77 s → 0.63 s | 0.03 s → 0.03 s | 0.60 s → 0.63 s |
| `/wide`, 100 tags | 17.0 → 13.8 ms | 18.4 → 17.3 ms | 109 → 93.5 ms | 12.2 → 11.8 ms | 89.4 → 99.2 ms |
| Memory after the queries | 48 → 48 MB | 51 → 52 MB | 87 → 81 MB | 50 → 49 MB | 89 → 79 MB |
<!-- end -->

0.7.7 changes only what an offline import does once it has written, so the server in these runs behaves as 0.7.6's did: bytes a reading are the same in every run. The rest moved within what one hosted run varies from the next, as runners share their machines: the worst write latencies at 10^4 tags and at 10^6 on x86_64 rose (to 385 and 1,582 ms), and the ARM run at 10^6 peaked lower (1,764 MB against 2,254).

## Disk per tag, 2026-12-20

[`disk/run.sh`](../../disk/run.sh) with `TAGS=1000 DAYS=7`: a thousand one-second tags for a week, 604,800,000 readings, on one 24-core x86_64 machine with the data directories in memory (tmpfs). Output: [disk-1e3-7d.txt](disk-1e3-7d.txt).

| | Offline (`import --dir --parallel`) | Through a server, right after its seals |
|---|---|---|
| Stored to a bound (`dev` 0.2, as `suggest` proposes) | 0.015 bytes a reading, 0.48 MB a tag a year | 0.011 bytes a reading, 0.34 MB a tag a year |
| Lossless | 0.805 bytes a reading, 25.4 MB a tag a year | 1.139 bytes a reading, 35.9 MB a tag a year |
| The tags (`catalog.redb`) | 0.3 KB a tag | 0.3 KB a tag |
| Readings checked, outside their bound | 604.8 M, 0 | 604.8 M, 0 |

### Change from 0.7.6

Stored to a bound and loaded offline, the same readings take 0.015 bytes a reading against [0.7.6's](../0.7.6/README.md#disk-per-tag-2026-12-19) 0.025 (0.48 MB a tag a year against 0.78), the same points stored in less disk. The server's directory and both lossless ones are as they were (0.011 against 0.010 bytes a reading through a server: measured right after the seals, while the server is still reorganising them). The user guide's [sizing page](https://vajradb.github.io/docs/user/sizing/) takes the larger of each row.
