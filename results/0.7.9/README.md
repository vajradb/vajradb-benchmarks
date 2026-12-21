# 0.7.9

Release [v0.7.9](https://github.com/vajradb/vajradb/releases/tag/v0.7.9). Each run's whole output is beside this page. 0.7.9 adds backup and restore and a read-only server; neither changes how readings are written or stored, so it has no week or disk measurement of its own: [0.7.4's](../0.7.4/README.md) week and [0.7.7's](../0.7.7/README.md#disk-per-tag-2026-12-20) disk per tag stand for it.

## The plant profile over 64 seals, 2026-12-20

This repository at `ce1195d`; the same runners and settings as [0.7.8's](../0.7.8/README.md#the-plant-profile-over-64-seals-2026-12-20). Output: `hosted-*-64.txt`.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [50716596158](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50716596158) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [50716599328](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50716599328) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [50716602620](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50716602620) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [50716605681](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50716605681) | 100,000 | 10 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e5-arm-8g-64.txt](hosted-1e5-arm-8g-64.txt) |
| [50716609040](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50716609040) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.7.9 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.12 s | 1.9 s | 14.4 s | 1.4 s | 19.8 s |
| Writing through the server | 1.9 M readings/s (0.1 s a window), 0.1 cores | 1.3 M readings/s (1.9 s a window), 0.6 cores | 1.8 M readings/s (13.1 s a window), 1.7 cores | 2.7 M readings/s (0.9 s a window), 0.3 cores | 1.8 M readings/s (13.6 s a window), 1.7 cores |
| Windows that waited past their interval for a seal | 5 of 64, the longest 0.2 s more | 2 of 64, the longest 1.7 s more | 2 of 64, the longest 9.9 s more | 2 of 64, the longest 1.4 s more | 4 of 64, the longest 11.2 s more |
| Server memory while writing, mean / peak | 63 / 97 MB | 138 / 407 MB | 1,006 / 2,079 MB | 131 / 409 MB | 1,021 / 1,794 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.12 / 0.13 s, none longer than the interval | 1.1 / 1.2 s, none longer than the interval | 8.6 / 9.5 s, none longer than the interval | 0.72 / 0.76 s, none longer than the interval | 10.0 / 10.5 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 0.8 / 3.1 / 8.1 ms | 1.0 / 10.3 / 333 ms | 0.9 / 12.2 / 160 ms | 0.7 / 5.2 / 104 ms | 1.4 / 16.7 / 116 ms |
| … of those sent while a seal ran | 0.7 / 1.4 / 1.4 ms | 1.0 / 3.0 / 8.2 ms | 0.7 / 4.1 / 59.8 ms | 0.6 / 1.3 / 2.8 ms | 1.3 / 10.5 / 55.3 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.49 | 71 MB, 0.46 | 1.15 GB, 0.75 | 71 MB, 0.46 | 1.15 GB, 0.75 |
| Opening: to listening, memory then | 0.01 s, 39 MB | 0.03 s, 42 MB | 0.74 s, 73 MB | 0.01 s, 41 MB | 0.81 s, 71 MB |
| `/browse`, the root / a unit | 0.1 / 0.2 ms | 0.4 / 0.4 ms | 0.2 / 0.2 ms | 0.1 / 0.1 ms | 0.4 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.2 / 0.1 ms | 0.6 / 0.3 ms | 2.0 / 0.1 ms | 0.3 / 0.1 ms | 2.3 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.6 / 0.6 ms | 0.9 / 0.8 ms | 1.2 / 1.2 ms | 0.4 / 0.3 ms | 1.7 / 1.5 ms |
| `/wide`, 100 tags | 12.1 ms | 18.5 ms | 102 ms | 8.3 ms | 95.2 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 22.7 / 0.2 / 22.0 ms | 29.7 / 0.4 / 30.7 ms | 25.2 / 0.1 / 24.6 ms | 17.5 / 0.1 / 16.7 ms | 25.1 / 0.2 / 25.4 ms |
| Memory after the queries | 48 MB | 52 MB | 81 MB | 47 MB | 80 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.7.8

<!-- change hosted 0.7.8 0.7.9 -->
| 0.7.8 → 0.7.9 | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Memory while writing, mean | 64 → 63 MB (-2%) | 139 → 138 MB (-1%) | 1,013 → 1,006 MB (-1%) | 134 → 131 MB (-2%) | 1,019 → 1,021 MB (+0%) |
| Memory while writing, peak | 162 → 97 MB (-40%) | 438 → 407 MB (-7%) | 2,164 → 2,079 MB (-4%) | 395 → 409 MB (+4%) | 2,157 → 1,794 MB (-17%) |
| Write latency, 99th percentile / worst | 76.0 / 584 → 3.1 / 8.1 ms | 11.2 / 638 → 10.3 / 333 ms | 11.1 / 158 → 12.2 / 160 ms | 7.7 / 534 → 5.2 / 104 ms | 16.1 / 146 → 16.7 / 116 ms |
| While a seal ran, 99th percentile / worst | 64.6 / 64.6 → 1.4 / 1.4 ms | 15.2 / 394 → 3.0 / 8.2 ms | 5.0 / 63.6 → 4.1 / 59.8 ms | 4.4 / 7.9 → 1.3 / 2.8 ms | 14.5 / 67.8 → 10.5 / 55.3 ms |
| Seals, mean / longest | 0.13 / 0.25 s → 0.12 / 0.13 s | 1.1 / 1.4 s → 1.1 / 1.2 s | 8.4 / 9.5 s → 8.6 / 9.5 s | 0.90 / 0.95 s → 0.72 / 0.76 s | 9.8 / 10.7 s → 10.0 / 10.5 s |
| Writing | 1.4 → 1.9 M readings/s | 1.4 → 1.3 M readings/s | 1.9 → 1.8 M readings/s | 2.0 → 2.7 M readings/s | 1.8 → 1.8 M readings/s |
| Bytes a reading at the end | 0.49 → 0.49 | 0.46 → 0.46 | 0.63 → 0.75 | 0.46 → 0.46 | 0.75 → 0.75 |
| Opening: to listening | 0.02 s → 0.01 s | 0.03 s → 0.03 s | 0.25 s → 0.74 s | 0.03 s → 0.01 s | 0.75 s → 0.81 s |
| `/wide`, 100 tags | 13.5 → 12.1 ms | 17.5 → 18.5 ms | 29.3 → 102 ms | 13.7 → 8.3 ms | 97.2 → 95.2 ms |
| Memory after the queries | 47 → 48 MB | 50 → 52 MB | 87 → 81 MB | 50 → 47 MB | 80 → 80 MB |
<!-- end -->

0.7.9 changes nothing on the paths these runs measure, and the runs agree: every row moved within what one hosted run varies from the next. The run at 10^6 tags on x86_64 is back where 0.7.7's was (0.75 bytes a reading, 0.74 s to open, `/wide` at 102 ms): [0.7.8's](../0.7.8/README.md#change-from-077) smaller directory there came from how far that run had got reorganising its files when it stopped, not from the release. The worst write latencies that rose in 0.7.8's runs at 10^4, 10^5 and 10^5 on ARM fell again (to 8.1, 333 and 104 ms), with their 99th percentiles about as before: single slow writes on a shared runner.
