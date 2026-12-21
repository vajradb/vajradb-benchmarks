# 0.8.0

Release [v0.8.0](https://github.com/vajradb/vajradb/releases/tag/v0.8.0). Each run's whole output is beside this page. 0.8.0 adds state and string tags, collection settings per tag and connectors that create their tags. The plant profile writes numeric tags only, and the runs below show writing them where 0.7.9 had it, so 0.8.0 has no week or disk measurement of its own: [0.7.4's](../0.7.4/README.md) week and [0.7.7's](../0.7.7/README.md#disk-per-tag-2026-12-20) disk per tag stand for it.

## The plant profile over 64 seals, 2026-12-21

This repository at `471f522`; the same runners and settings as [0.7.9's](../0.7.9/README.md#the-plant-profile-over-64-seals-2026-12-20). Output: `hosted-*-64.txt`.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [50842341939](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50842341939) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [50842348663](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50842348663) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [50842356725](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50842356725) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [50842365504](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50842365504) | 100,000 | 10 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e5-arm-8g-64.txt](hosted-1e5-arm-8g-64.txt) |
| [50842371888](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50842371888) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.8.0 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.11 s | 1.4 s | 14.8 s | 1.4 s | 19.7 s |
| Writing through the server | 1.9 M readings/s (0.1 s a window), 0.1 cores | 1.9 M readings/s (1.2 s a window), 0.4 cores | 1.8 M readings/s (13.5 s a window), 1.8 cores | 2.7 M readings/s (0.9 s a window), 0.3 cores | 1.8 M readings/s (13.6 s a window), 1.8 cores |
| Windows that waited past their interval for a seal | 6 of 64, the longest 0.2 s more | 2 of 64, the longest 0.9 s more | 2 of 64, the longest 10.7 s more | 1 of 64, the longest 1.5 s more | 5 of 64, the longest 9.8 s more |
| Server memory while writing, mean / peak | 64 / 147 MB | 137 / 428 MB | 1,013 / 2,364 MB | 134 / 427 MB | 1,020 / 1,949 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.11 / 0.53 s, none longer than the interval | 0.87 / 1.1 s, none longer than the interval | 9.1 / 10.3 s, none longer than the interval | 0.73 / 0.83 s, none longer than the interval | 10.1 / 10.7 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 0.8 / 14.4 / 304 ms | 1.4 / 8.7 / 172 ms | 1.2 / 14.7 / 698 ms | 0.7 / 5.9 / 156 ms | 1.3 / 18.7 / 181 ms |
| … of those sent while a seal ran | 0.9 / 149 / 149 ms | 1.2 / 8.0 / 107 ms | 1.1 / 19.5 / 95.4 ms | 0.7 / 1.7 / 46.8 ms | 1.1 / 17.3 / 106 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.49 | 71 MB, 0.46 | 1.15 GB, 0.75 | 71 MB, 0.46 | 1.15 GB, 0.75 |
| Opening: to listening, memory then | 0.01 s, 40 MB | 0.03 s, 43 MB | 0.76 s, 73 MB | 0.01 s, 40 MB | 0.77 s, 71 MB |
| `/browse`, the root / a unit | 0.2 / 0.2 ms | 0.2 / 0.2 ms | 0.4 / 0.2 ms | 0.1 / 0.2 ms | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.2 / 0.2 ms | 0.4 / 0.2 ms | 2.4 / 0.2 ms | 0.3 / 0.1 ms | 2.4 / 0.3 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.5 / 0.5 ms | 0.7 / 0.7 ms | 1.4 / 1.2 ms | 0.4 / 0.4 ms | 1.8 / 1.7 ms |
| `/wide`, 100 tags | 8.3 ms | 13.8 ms | 109 ms | 8.4 ms | 98.1 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 17.0 / 0.2 / 17.4 ms | 24.8 / 0.2 / 23.7 ms | 25.3 / 0.2 / 22.5 ms | 15.2 / 0.1 / 14.4 ms | 31.1 / 0.2 / 30.6 ms |
| Memory after the queries | 49 MB | 53 MB | 84 MB | 49 MB | 78 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.7.9

<!-- change hosted 0.7.9 0.8.0 -->
| 0.7.9 → 0.8.0 | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Memory while writing, mean | 63 → 64 MB (+2%) | 138 → 137 MB (-1%) | 1,006 → 1,013 MB (+1%) | 131 → 134 MB (+2%) | 1,021 → 1,020 MB (-0%) |
| Memory while writing, peak | 97 → 147 MB (+52%) | 407 → 428 MB (+5%) | 2,079 → 2,364 MB (+14%) | 409 → 427 MB (+4%) | 1,794 → 1,949 MB (+9%) |
| Write latency, 99th percentile / worst | 3.1 / 8.1 → 14.4 / 304 ms | 10.3 / 333 → 8.7 / 172 ms | 12.2 / 160 → 14.7 / 698 ms | 5.2 / 104 → 5.9 / 156 ms | 16.7 / 116 → 18.7 / 181 ms |
| While a seal ran, 99th percentile / worst | 1.4 / 1.4 → 149 / 149 ms | 3.0 / 8.2 → 8.0 / 107 ms | 4.1 / 59.8 → 19.5 / 95.4 ms | 1.3 / 2.8 → 1.7 / 46.8 ms | 10.5 / 55.3 → 17.3 / 106 ms |
| Seals, mean / longest | 0.12 / 0.13 s → 0.11 / 0.53 s | 1.1 / 1.2 s → 0.87 / 1.1 s | 8.6 / 9.5 s → 9.1 / 10.3 s | 0.72 / 0.76 s → 0.73 / 0.83 s | 10.0 / 10.5 s → 10.1 / 10.7 s |
| Writing | 1.9 → 1.9 M readings/s | 1.3 → 1.9 M readings/s | 1.8 → 1.8 M readings/s | 2.7 → 2.7 M readings/s | 1.8 → 1.8 M readings/s |
| Bytes a reading at the end | 0.49 → 0.49 | 0.46 → 0.46 | 0.75 → 0.75 | 0.46 → 0.46 | 0.75 → 0.75 |
| Opening: to listening | 0.01 s → 0.01 s | 0.03 s → 0.03 s | 0.74 s → 0.76 s | 0.01 s → 0.01 s | 0.81 s → 0.77 s |
| `/wide`, 100 tags | 12.1 → 8.3 ms | 18.5 → 13.8 ms | 102 → 109 ms | 8.3 → 8.4 ms | 95.2 → 98.1 ms |
| Memory after the queries | 48 → 49 MB | 52 → 53 MB | 81 → 84 MB | 47 → 49 MB | 80 → 78 MB |
<!-- end -->

Throughput, mean memory, seals, bytes a reading, opening and the queries moved within what one hosted run varies from the next. Peak memory rose in every run, 4 to 14% at 10^5 and 10^6 tags, and stays inside the range 0.7.2 to 0.7.8 measured at 10^6 tags (2,164 to 2,688 MB on x86_64, 1,764 to 2,568 MB on ARM); one run each cannot tell that from the runner. The worst write latencies at 10^4 and at 10^6 on x86_64 (304 and 698 ms) are single writes: every 99th percentile stayed under 20 ms. At 10^4, 69 writes were sent while a seal ran, so their one slow write is also their 99th percentile.
