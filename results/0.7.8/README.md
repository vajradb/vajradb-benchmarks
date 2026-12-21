# 0.7.8

Release [v0.7.8](https://github.com/vajradb/vajradb/releases/tag/v0.7.8). Each run's whole output is beside this page. 0.7.8 adds retention (keeping history for a set time) and reads values of a tag with a step back at the step's decimals; neither changes how readings are written or stored, so it has no week or disk measurement of its own: [0.7.4's](../0.7.4/README.md) week and [0.7.7's](../0.7.7/README.md#disk-per-tag-2026-12-20) disk per tag stand for it.

## The plant profile over 64 seals, 2026-12-20

This repository at `2c42c30`; the same runners and settings as [0.7.7's](../0.7.7/README.md#the-plant-profile-over-64-seals-2026-12-20). Output: `hosted-*-64.txt`.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [50663338189](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50663338189) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [50663341937](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50663341937) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [50663345174](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50663345174) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [50663349252](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50663349252) | 100,000 | 10 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e5-arm-8g-64.txt](hosted-1e5-arm-8g-64.txt) |
| [50663352483](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50663352483) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.7.8 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.15 s | 1.8 s | 13.9 s | 1.8 s | 19.6 s |
| Writing through the server | 1.4 M readings/s (0.2 s a window), 0.1 cores | 1.4 M readings/s (1.8 s a window), 0.6 cores | 1.9 M readings/s (12.8 s a window), 1.7 cores | 2.0 M readings/s (1.2 s a window), 0.4 cores | 1.8 M readings/s (13.3 s a window), 1.7 cores |
| Windows that waited past their interval for a seal | 4 of 64, the longest 0.4 s more | 2 of 64, the longest 1.8 s more | 6 of 64, the longest 9.8 s more | 1 of 64, the longest 1.9 s more | 6 of 64, the longest 9.7 s more |
| Server memory while writing, mean / peak | 64 / 162 MB | 139 / 438 MB | 1,013 / 2,164 MB | 134 / 395 MB | 1,019 / 2,157 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.13 / 0.25 s, none longer than the interval | 1.1 / 1.4 s, none longer than the interval | 8.4 / 9.5 s, none longer than the interval | 0.90 / 0.95 s, none longer than the interval | 9.8 / 10.7 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 0.8 / 76.0 / 584 ms | 1.4 / 11.2 / 638 ms | 0.7 / 11.1 / 158 ms | 1.2 / 7.7 / 534 ms | 1.2 / 16.1 / 146 ms |
| … of those sent while a seal ran | 0.9 / 64.6 / 64.6 ms | 1.4 / 15.2 / 394 ms | 0.4 / 5.0 / 63.6 ms | 1.2 / 4.4 / 7.9 ms | 1.1 / 14.5 / 67.8 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.49 | 71 MB, 0.46 | 965 MB, 0.63 | 71 MB, 0.46 | 1.15 GB, 0.75 |
| Opening: to listening, memory then | 0.02 s, 40 MB | 0.03 s, 43 MB | 0.25 s, 72 MB | 0.03 s, 41 MB | 0.75 s, 71 MB |
| `/browse`, the root / a unit | 0.3 / 0.3 ms | 0.2 / 0.3 ms | 0.3 / 0.2 ms | 0.2 / 0.2 ms | 0.3 / 0.4 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.3 / 0.2 ms | 0.5 / 0.2 ms | 2.0 / 0.1 ms | 0.4 / 0.2 ms | 2.2 / 0.3 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.6 / 0.6 ms | 0.9 / 0.8 ms | 1.1 / 1.0 ms | 0.7 / 0.7 ms | 1.8 / 1.6 ms |
| `/wide`, 100 tags | 13.5 ms | 17.5 ms | 29.3 ms | 13.7 ms | 97.2 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 30.6 / 0.2 / 32.2 ms | 34.5 / 0.2 / 34.2 ms | 19.5 / 0.1 / 19.1 ms | 24.9 / 0.2 / 23.8 ms | 25.5 / 0.2 / 25.2 ms |
| Memory after the queries | 47 MB | 50 MB | 87 MB | 50 MB | 80 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.7.7

<!-- change hosted 0.7.7 0.7.8 -->
| 0.7.7 → 0.7.8 | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Memory while writing, mean | 65 → 64 MB (-2%) | 139 → 139 MB (+0%) | 1,044 → 1,013 MB (-3%) | 135 → 134 MB (-1%) | 1,006 → 1,019 MB (+1%) |
| Memory while writing, peak | 136 → 162 MB (+19%) | 414 → 438 MB (+6%) | 2,622 → 2,164 MB (-17%) | 425 → 395 MB (-7%) | 1,764 → 2,157 MB (+22%) |
| Write latency, 99th percentile / worst | 81.9 / 385 → 76.0 / 584 ms | 9.6 / 298 → 11.2 / 638 ms | 223 / 1,582 → 11.1 / 158 ms | 7.1 / 61.3 → 7.7 / 534 ms | 18.6 / 878 → 16.1 / 146 ms |
| While a seal ran, 99th percentile / worst | 152 / 152 → 64.6 / 64.6 ms | 3.8 / 6.6 → 15.2 / 394 ms | 179 / 1,137 → 5.0 / 63.6 ms | 4.5 / 8.9 → 4.4 / 7.9 ms | 13.9 / 90.4 → 14.5 / 67.8 ms |
| Seals, mean / longest | 0.13 / 0.24 s → 0.13 / 0.25 s | 1.1 / 1.1 s → 1.1 / 1.4 s | 9.4 / 12.4 s → 8.4 / 9.5 s | 0.77 / 0.88 s → 0.90 / 0.95 s | 10.0 / 11.0 s → 9.8 / 10.7 s |
| Writing | 1.3 → 1.4 M readings/s | 1.3 → 1.4 M readings/s | 1.2 → 1.9 M readings/s | 2.4 → 2.0 M readings/s | 1.8 → 1.8 M readings/s |
| Bytes a reading at the end | 0.49 → 0.49 | 0.46 → 0.46 | 0.72 → 0.63 | 0.46 → 0.46 | 0.75 → 0.75 |
| Opening: to listening | 0.02 s → 0.02 s | 0.03 s → 0.03 s | 0.63 s → 0.25 s | 0.03 s → 0.03 s | 0.63 s → 0.75 s |
| `/wide`, 100 tags | 13.8 → 13.5 ms | 17.3 → 17.5 ms | 93.5 → 29.3 ms | 11.8 → 13.7 ms | 99.2 → 97.2 ms |
| Memory after the queries | 48 → 47 MB | 52 → 50 MB | 81 → 87 MB | 49 → 50 MB | 79 → 80 MB |
<!-- end -->

0.7.8 changes nothing on the paths these runs measure, writing, sealing and storing, and the runs agree: every row moved within what one hosted run varies from the next, as runners share their machines. The run at 10^6 tags on x86_64 ended with a smaller directory (0.63 bytes a reading against 0.72), and opened and answered `/wide` faster: with the same directory as 0.7.7's after its 64 windows (1.40 GB against 1.34), it had got further reorganising its files by the time the run stopped, as [0.7.5's](../0.7.5/README.md) run at 10^6 on ARM did. Its worst write latencies fell (to 158 ms, against 1,582), while at 10^4, 10^5 and 10^5 on ARM the worst rose (to 584, 638 and 534 ms) with their 99th percentiles unchanged: single slow writes, not slower writing. The run at 10^6 on ARM peaked higher than 0.7.7's (2,157 MB against 1,764), about where 0.7.6's did (2,254).
