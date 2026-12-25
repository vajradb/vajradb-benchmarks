# 0.11.0

Release [v0.11.0](https://github.com/vajradb/vajradb/releases/tag/v0.11.0). Each run's whole output is beside this page. A server above 10,000 tags needs a licence file; these runs use an evaluation licence the benchmark holds for them, which each output's `license:` line shows.

## The plant profile over 64 seals, 2026-12-25

This repository at `a7c3939`; the same settings as [0.10.3's](../0.10.3/README.md#the-plant-profile-over-64-seals-2026-12-24). Output: `hosted-*-64.txt`. Each configuration ran once.

<!-- table hosted 0.11.0 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.14 s | 1.5 s | 14.6 s | 1.6 s | 17.1 s |
| Writing through the server | 1.6 M readings/s (0.1 s a window), 0.1 cores | 1.5 M readings/s (1.6 s a window), 0.5 cores | 1.6 M readings/s (15.4 s a window), 1.6 cores | 2.2 M readings/s (1.1 s a window), 0.4 cores | 2.1 M readings/s (11.5 s a window), 1.6 cores |
| Windows that waited past their interval for a seal | 5 of 64, the longest 0.2 s more | 3 of 64, the longest 1.4 s more | 4 of 64, the longest 10.7 s more | 1 of 64, the longest 1.8 s more | 1 of 64, the longest 11.7 s more |
| Server memory while writing, mean / peak | 64 / 145 MB | 138 / 399 MB | 993 / 2,174 MB | 133 / 349 MB | 1,011 / 1,760 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.17 / 0.88 s, none longer than the interval | 1.1 / 1.1 s, none longer than the interval | 9.6 / 12.2 s, none longer than the interval | 0.93 / 0.97 s, none longer than the interval | 9.9 / 11.0 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.1 / 6.4 / 139 ms | 0.9 / 9.2 / 192 ms | 1.9 / 126 / 810 ms | 1.2 / 8.0 / 22.5 ms | 1.2 / 15.0 / 273 ms |
| … of those sent while a seal ran | 1.1 / 90.2 / 139 ms | 0.9 / 2.4 / 5.7 ms | 0.9 / 72.8 / 409 ms | 1.1 / 8.4 / 22.5 ms | 1.1 / 12.2 / 69.2 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.49 | 71 MB, 0.46 | 1.13 GB, 0.74 | 71 MB, 0.46 | 1.15 GB, 0.75 |
| Opening: to listening, memory then | 0.01 s, 41 MB | 0.03 s, 44 MB | 0.88 s, 75 MB | 0.03 s, 42 MB | 0.71 s, 72 MB |
| `/browse`, the root / a unit | 0.2 / 0.3 ms | 0.4 / 0.4 ms | 0.3 / 0.3 ms | 0.2 / 0.3 ms | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.3 / 0.2 ms | 0.5 / 0.3 ms | 1.6 / 0.2 ms | 0.5 / 0.2 ms | 1.8 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.8 / 0.7 ms | 0.8 / 0.8 ms | 1.4 / 1.2 ms | 0.9 / 0.8 ms | 1.7 / 1.6 ms |
| `/wide`, 100 tags | 15.7 ms | 18.1 ms | 106 ms | 14.7 ms | 96.7 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 32.4 / 0.2 / 31.8 ms | 36.6 / 0.4 / 36.8 ms | 29.4 / 0.3 / 30.3 ms | 25.9 / 0.2 / 25.3 ms | 25.9 / 0.3 / 24.6 ms |
| Memory after the queries | 48 MB, 47 MB 3 s later | 51 MB, 51 MB 3 s later | 87 MB, 83 MB 3 s later | 51 MB, 48 MB 3 s later | 81 MB, 79 MB 3 s later |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
| Readings written / points stored, readings a point | 46,895,562 / 4,584,168, 10.2 | 185,135,184 / 42,136,880, 4.4 | 1,567,536,102 / 417,283,921, 3.8 | 185,135,184 / 42,136,876, 4.4 | 1,567,536,102 / 417,652,004, 3.8 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.10.3

<!-- change hosted 0.10.3 0.11.0 -->
| 0.10.3 → 0.11.0 | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Memory while writing, mean | 64 → 64 MB (+0%) | 138 → 138 MB (+0%) | 993 → 993 MB (+0%) | 133 → 133 MB (+0%) | 1,006 → 1,011 MB (+0%) |
| Memory while writing, peak | 147 → 145 MB (-1%) | 384 → 399 MB (+4%) | 1,919 → 2,174 MB (+13%) | 370 → 349 MB (-6%) | 1,953 → 1,760 MB (-10%) |
| Write latency, 99th percentile / worst | 4.1 / 11.0 → 6.4 / 139 ms | 110 / 540 → 9.2 / 192 ms | 27.4 / 699 → 126 / 810 ms | 8.1 / 63.7 → 8.0 / 22.5 ms | 14.2 / 124 → 15.0 / 273 ms |
| While a seal ran, 99th percentile / worst | 3.6 / 3.6 → 90.2 / 139 ms | 88.2 / 155 → 2.4 / 5.7 ms | 25.6 / 296 → 72.8 / 409 ms | 4.9 / 62.4 → 8.4 / 22.5 ms | 7.5 / 47.4 → 12.2 / 69.2 ms |
| Seals, mean / longest | 0.13 / 0.14 s → 0.17 / 0.88 s | 0.86 / 1.0 s → 1.1 / 1.1 s | 8.1 / 8.7 s → 9.6 / 12.2 s | 0.91 / 1.0 s → 0.93 / 0.97 s | 10.1 / 10.9 s → 9.9 / 11.0 s |
| Writing | 1.9 → 1.6 M readings/s | 1.6 → 1.5 M readings/s | 1.7 → 1.6 M readings/s | 1.9 → 2.2 M readings/s | 1.8 → 2.1 M readings/s |
| Bytes a reading at the end | 0.49 → 0.49 | 0.46 → 0.46 | 0.75 → 0.74 | 0.46 → 0.46 | 0.75 → 0.75 |
| Opening: to listening | 0.01 s → 0.01 s | 0.03 s → 0.03 s | 0.80 s → 0.88 s | 0.03 s → 0.03 s | 0.82 s → 0.71 s |
| `/wide`, 100 tags | 11.7 → 15.7 ms | 14.0 → 18.1 ms | 77.8 → 106 ms | 13.8 → 14.7 ms | 104 → 96.7 ms |
| Memory after the queries | 50 → 48 MB | 52 → 51 MB | 91 → 87 MB | 48 → 51 MB | 81 → 81 MB |
<!-- end -->

On ARM, where the runners had the same processor as 0.10.3's, writing rose from 1.9 to 2.2 million readings a second at 10^5 tags and from 1.8 to 2.1 at 10^6, with 8 to 11% less server CPU (0.44 to 0.39 cores, 1.74 to 1.61): 0.11.0 takes less CPU to write over HTTP. Each x86_64 run landed on a different processor from 0.10.3's (at 10^4 tags an Intel Xeon 6975P-C then and a Xeon Platinum 8573C now; at 10^5 and 10^6 tags other AMD EPYC models), so their writing figures, 1.5 to 1.6 million readings a second against 1.6 to 1.9, compare machines more than releases.

Bytes a reading, mean memory and memory after the queries are as they were. Peaks moved by −10 to +13%, and at 10^6 tags opening and `/wide` follow the state the run ends in, as [0.10.3's page](../0.10.3/README.md#change-from-090) says. The write latency outliers moved: on x86_64 the worst writes were 139 ms at 10^4 tags and 810 ms at 10^6, where on 0.10.3 it was 540 ms at 10^5. The memory sampled again 3 s after the queries, new in these runs, is within 4 MB of the first sample in all five. The checks found no reading outside its bound. Each configuration ran once.
