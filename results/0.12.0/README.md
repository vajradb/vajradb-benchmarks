# 0.12.0

Release [v0.12.0](https://github.com/vajradb/vajradb/releases/tag/v0.12.0). Each run's whole output is beside this page. A server above 10,000 tags needs a licence file; these runs use an evaluation licence the benchmark holds for them, which each output's `license:` line shows.

## The plant profile over 64 seals, 2026-12-26

This repository at `3d11990`; the same settings as [0.11.0's](../0.11.0/README.md#the-plant-profile-over-64-seals-2026-12-25). Output: `hosted-*-64.txt`. Each configuration ran once.

<!-- table hosted 0.12.0 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.10 s | 1.1 s | 11.5 s | 1.5 s | 12.7 s |
| Writing through the server | 1.9 M readings/s (0.1 s a window), 0.1 cores | 2.5 M readings/s (1.0 s a window), 0.3 cores | 2.4 M readings/s (9.8 s a window), 1.3 cores | 2.3 M readings/s (1.1 s a window), 0.4 cores | 2.9 M readings/s (8.2 s a window), 1.3 cores |
| Windows that waited past their interval for a seal | 6 of 64, the longest 0.2 s more | 1 of 64, the longest 1.6 s more | 3 of 64, the longest 8.3 s more | 1 of 64, the longest 1.8 s more | 4 of 64, the longest 9.0 s more |
| Server memory while writing, mean / peak | 66 / 144 MB | 136 / 368 MB | 987 / 2,067 MB | 133 / 375 MB | 1,009 / 2,086 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.10 / 0.14 s, none longer than the interval | 0.79 / 0.84 s, none longer than the interval | 7.2 / 7.9 s, none longer than the interval | 0.91 / 0.96 s, none longer than the interval | 7.8 / 8.2 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 0.8 / 4.7 / 519 ms | 0.6 / 5.2 / 11.9 ms | 0.8 / 13.4 / 188 ms | 1.1 / 7.1 / 37.7 ms | 0.7 / 9.5 / 149 ms |
| … of those sent while a seal ran | 0.9 / 18.5 / 18.5 ms | 0.5 / 1.3 / 3.8 ms | 0.8 / 24.6 / 86.0 ms | 1.0 / 7.2 / 11.9 ms | 0.6 / 9.7 / 73.8 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.49 | 71 MB, 0.46 | 965 MB, 0.63 | 71 MB, 0.46 | 965 MB, 0.63 |
| Opening: to listening, memory then | 0.02 s, 42 MB | 0.03 s, 44 MB | 0.28 s, 74 MB | 0.03 s, 41 MB | 0.18 s, 71 MB |
| `/browse`, the root / a unit | 0.2 / 0.2 ms | 0.2 / 0.2 ms | 0.3 / 0.2 ms | 0.3 / 0.3 ms | 0.2 / 0.1 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.2 / 0.2 ms | 0.3 / 0.1 ms | 1.4 / 0.2 ms | 0.5 / 0.2 ms | 1.6 / 0.1 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.5 / 0.5 ms | 0.6 / 0.6 ms | 1.0 / 1.0 ms | 0.9 / 0.8 ms | 0.8 / 0.8 ms |
| `/wide`, 100 tags | 9.8 ms | 12.2 ms | 20.6 ms | 15.0 ms | 20.1 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 23.6 / 0.2 / 24.6 ms | 20.1 / 0.1 / 20.1 ms | 16.5 / 0.2 / 16.5 ms | 32.4 / 0.3 / 31.4 ms | 15.0 / 0.1 / 14.0 ms |
| Memory after the queries | 48 MB, 47 MB 3 s later | 54 MB, 51 MB 3 s later | 89 MB, 82 MB 3 s later | 48 MB, 47 MB 3 s later | 85 MB, 78 MB 3 s later |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
| Readings written / points stored, readings a point | 46,895,562 / 4,584,156, 10.2 | 185,135,184 / 42,136,876, 4.4 | 1,567,536,102 / 417,652,002, 3.8 | 185,135,184 / 42,136,866, 4.4 | 1,567,536,102 / 417,652,009, 3.8 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.11.0

<!-- change hosted 0.11.0 0.12.0 -->
| 0.11.0 → 0.12.0 | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Memory while writing, mean | 64 → 66 MB (+3%) | 138 → 136 MB (-1%) | 993 → 987 MB (-1%) | 133 → 133 MB (+0%) | 1,011 → 1,009 MB (-0%) |
| Memory while writing, peak | 145 → 144 MB (-1%) | 399 → 368 MB (-8%) | 2,174 → 2,067 MB (-5%) | 349 → 375 MB (+7%) | 1,760 → 2,086 MB (+19%) |
| Write latency, 99th percentile / worst | 6.4 / 139 → 4.7 / 519 ms | 9.2 / 192 → 5.2 / 11.9 ms | 126 / 810 → 13.4 / 188 ms | 8.0 / 22.5 → 7.1 / 37.7 ms | 15.0 / 273 → 9.5 / 149 ms |
| While a seal ran, 99th percentile / worst | 90.2 / 139 → 18.5 / 18.5 ms | 2.4 / 5.7 → 1.3 / 3.8 ms | 72.8 / 409 → 24.6 / 86.0 ms | 8.4 / 22.5 → 7.2 / 11.9 ms | 12.2 / 69.2 → 9.7 / 73.8 ms |
| Seals, mean / longest | 0.17 / 0.88 s → 0.10 / 0.14 s | 1.1 / 1.1 s → 0.79 / 0.84 s | 9.6 / 12.2 s → 7.2 / 7.9 s | 0.93 / 0.97 s → 0.91 / 0.96 s | 9.9 / 11.0 s → 7.8 / 8.2 s |
| Writing | 1.6 → 1.9 M readings/s | 1.5 → 2.5 M readings/s | 1.6 → 2.4 M readings/s | 2.2 → 2.3 M readings/s | 2.1 → 2.9 M readings/s |
| Bytes a reading at the end | 0.49 → 0.49 | 0.46 → 0.46 | 0.74 → 0.63 | 0.46 → 0.46 | 0.75 → 0.63 |
| Opening: to listening | 0.01 s → 0.02 s | 0.03 s → 0.03 s | 0.88 s → 0.28 s | 0.03 s → 0.03 s | 0.71 s → 0.18 s |
| `/wide`, 100 tags | 15.7 → 9.8 ms | 18.1 → 12.2 ms | 106 → 20.6 ms | 14.7 → 15.0 ms | 96.7 → 20.1 ms |
| Memory after the queries | 48 → 48 MB | 51 → 54 MB | 87 → 89 MB | 51 → 48 MB | 81 → 85 MB |
<!-- end -->

0.12.0 changed what MCP answers and how tags are searched, not how readings are written or stored, so these differences come from the machines and from where each run ended. Four of the five runs landed on a different processor from 0.11.0's: at 10^4 tags an AMD EPYC 9V45 against an Intel Xeon Platinum 8573C, at 10^5 an Intel Xeon 6975P-C against an AMD EPYC 7763, at 10^6 an AMD EPYC 9V45 against a 9V74, and on ARM at 10^6 a Neoverse-V3 against a Neoverse-N2. Their writing, 1.9 to 2.9 million readings a second against 1.6 to 2.2, and their shorter seals compare machines more than releases. The one run on the same processor, ARM at 10^5 tags, is as it was: 2.3 million readings a second against 2.2, seals of 0.91 s against 0.93, the same bytes a reading and mean memory.

At 10^6 tags the directory ended at 0.63 bytes a reading against 0.74 and 0.75, and opening (0.18 to 0.28 s against 0.71 to 0.88) and `/wide` (20 ms against 97 to 106) were faster. These depend on the state the run ends in, not on the release, as [0.10.3's page](../0.10.3/README.md#change-from-090) says: 0.9.0's runs there ended at 0.64 bytes a reading, 0.10.3's at 0.75. Peaks moved by −8 to +19%, means by at most 3%. The worst write at 10^4 tags, 519 ms, is this run's one outlier; its 99th percentile was 4.7 ms. The checks found no reading outside its bound. Each configuration ran once.
