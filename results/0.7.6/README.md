# 0.7.6

Release [v0.7.6](https://github.com/vajradb/vajradb/releases/tag/v0.7.6). Each run's whole output is beside this page. 0.7.6 stores `swinging_door` tags in less disk and bounds a server's memory when readings arrive faster than it seals them; it has no week of its own yet, so [0.7.4's](../0.7.4/README.md) stands for it. Its disk per tag is measured below.

## The plant profile over 64 seals, 2026-12-19

This repository at `b116417`; the same runners and settings as [0.7.4's](../0.7.4/README.md#the-plant-profile-over-64-seals-2026-12-19). Output: `hosted-*-64.txt`. The run of 10^5 tags on ARM, capped at 8 GB, was added on 2026-12-20 and runs with each release from 0.7.7; earlier releases have none.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [50536806759](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50536806759) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [50536809915](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50536809915) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [50536813355](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50536813355) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [50574185495](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50574185495) | 100,000 | 10 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e5-arm-8g-64.txt](hosted-1e5-arm-8g-64.txt) |
| [50536816977](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50536816977) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.7.6 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.15 s | 1.7 s | 18.9 s | 1.7 s | 18.4 s |
| Writing through the server | 1.2 M readings/s (0.2 s a window), 0.1 cores | 1.3 M readings/s (1.9 s a window), 0.6 cores | 1.2 M readings/s (19.9 s a window), 2.1 cores | 2.0 M readings/s (1.2 s a window), 0.4 cores | 1.9 M readings/s (12.9 s a window), 1.7 cores |
| Windows that waited past their interval for a seal | 3 of 64, the longest 0.3 s more | 1 of 64, the longest 2.1 s more | 21 of 64, the longest 20.3 s more | 1 of 64, the longest 1.8 s more | 4 of 64, the longest 9.7 s more |
| Server memory while writing, mean / peak | 64 / 136 MB | 138 / 395 MB | 1,177 / 2,636 MB | 132 / 398 MB | 1,025 / 2,254 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.16 / 0.17 s, none longer than the interval | 1.1 / 1.1 s, none longer than the interval | 12.3 / 16.3 s, none longer than the interval | 0.88 / 0.92 s, none longer than the interval | 9.7 / 10.1 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.1 / 5.8 / 246 ms | 1.1 / 10.0 / 408 ms | 2.8 / 47.6 / 758 ms | 1.1 / 6.8 / 29.0 ms | 1.1 / 14.5 / 146 ms |
| … of those sent while a seal ran | 1.1 / 1.6 / 1.6 ms | 1.0 / 3.2 / 8.6 ms | 1.1 / 46.6 / 370 ms | 1.0 / 3.1 / 7.6 ms | 1.0 / 12.2 / 102 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.49 | 71 MB, 0.46 | 1.11 GB, 0.72 | 71 MB, 0.46 | 1.15 GB, 0.75 |
| Opening: to listening, memory then | 0.01 s, 40 MB | 0.03 s, 42 MB | 0.77 s, 72 MB | 0.03 s, 41 MB | 0.60 s, 71 MB |
| `/browse`, the root / a unit | 0.2 / 0.3 ms | 0.3 / 0.4 ms | 0.4 / 0.4 ms | 0.2 / 0.2 ms | 0.4 / 0.3 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.2 / 0.2 ms | 0.6 / 0.3 ms | 2.5 / 0.3 ms | 0.4 / 0.2 ms | 2.2 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.7 / 0.6 ms | 0.8 / 0.8 ms | 1.5 / 1.4 ms | 0.7 / 0.7 ms | 1.5 / 1.3 ms |
| `/wide`, 100 tags | 17.0 ms | 18.4 ms | 109 ms | 12.2 ms | 89.4 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 25.6 / 0.2 / 25.1 ms | 26.7 / 0.3 / 27.9 ms | 24.2 / 0.3 / 24.8 ms | 21.8 / 0.2 / 21.2 ms | 22.5 / 0.3 / 21.6 ms |
| Memory after the queries | 48 MB | 51 MB | 87 MB | 50 MB | 89 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.7.5

<!-- change hosted 0.7.5 0.7.6 -->
| 0.7.5 → 0.7.6 | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Memory while writing, mean | 63 → 64 MB (+2%) | 139 → 138 MB (-1%) | 1,292 → 1,177 MB (-9%) | 1,023 → 1,025 MB (+0%) |
| Memory while writing, peak | 167 → 136 MB (-19%) | 397 → 395 MB (-1%) | 2,643 → 2,636 MB (-0%) | 2,231 → 2,254 MB (+1%) |
| Write latency, 99th percentile / worst | 3.1 / 6.8 → 5.8 / 246 ms | 18.8 / 149 → 10.0 / 408 ms | 21.2 / 353 → 47.6 / 758 ms | 16.6 / 184 → 14.5 / 146 ms |
| While a seal ran, 99th percentile / worst | 1.1 / 1.1 → 1.6 / 1.6 ms | 21.1 / 149 → 3.2 / 8.6 ms | 24.5 / 87.9 → 46.6 / 370 ms | 9.1 / 47.6 → 12.2 / 102 ms |
| Seals, mean / longest | 0.12 / 0.12 s → 0.16 / 0.17 s | 1.1 / 1.5 s → 1.1 / 1.1 s | 13.8 / 18.2 s → 12.3 / 16.3 s | 9.8 / 10.4 s → 9.7 / 10.1 s |
| Writing | 1.9 → 1.2 M readings/s | 1.4 → 1.3 M readings/s | 1.1 → 1.2 M readings/s | 1.8 → 1.9 M readings/s |
| Bytes a reading at the end | 0.50 → 0.49 | 0.47 → 0.46 | 0.73 → 0.72 | 0.65 → 0.75 |
| Opening: to listening | 0.01 s → 0.01 s | 0.03 s → 0.03 s | 0.84 s → 0.77 s | 0.27 s → 0.60 s |
| `/wide`, 100 tags | 10.5 → 17.0 ms | 16.1 → 18.4 ms | 129 → 109 ms | 32.9 → 89.4 ms |
| Memory after the queries | 48 → 48 MB | 49 → 51 MB | 81 → 87 MB | 79 → 89 MB |
<!-- end -->

0.7.6's changes hardly touch these runs: at the plant profile's rates a seal holds a few readings a tag, so tags keep about 0.3% fewer points (4,172,337 against 4,183,886 in the 10,000 tags checked at 10^6), and no seal comes early. The rest moved within what one hosted run varies from the next, but for the ARM run at 10^6: right after its writing its directory was the size 0.7.5's was (0.90 bytes a reading against 0.91), but where it was measured again, after the queries, the server had done less of the reorganising of stored files that follows writing than 0.7.5's run had (0.75 bytes a reading against 0.65), and its opening (0.60 s) and `/wide` (89 ms) came before it had caught up.

## Disk per tag, 2026-12-19

[`disk/run.sh`](../../disk/run.sh) with `TAGS=1000 DAYS=7`: a thousand one-second tags for a week, 604,800,000 readings, on one 24-core x86_64 machine with the data directories in memory (tmpfs). Output: [disk-1e3-7d.txt](disk-1e3-7d.txt).

| | Offline (`import --dir --parallel`) | Through a server, right after its seals |
|---|---|---|
| Stored to a bound (`dev` 0.2, as `suggest` proposes) | 0.025 bytes a reading, 0.78 MB a tag a year | 0.010 bytes a reading, 0.32 MB a tag a year |
| Lossless | 0.805 bytes a reading, 25.4 MB a tag a year | 1.139 bytes a reading, 35.9 MB a tag a year |
| The tags (`catalog.redb`) | 0.3 KB a tag | 0.3 KB a tag |
| Readings checked, outside their bound | 604.8 M, 0 | 604.8 M, 0 |

The user guide's [sizing page](https://vajradb.github.io/docs/user/sizing/) takes the larger of each row. The bound checks were run after the sizes with the same `plant check` the script now ends with.
