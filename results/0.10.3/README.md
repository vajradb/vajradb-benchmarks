# 0.10.3

Release [v0.10.3](https://github.com/vajradb/vajradb/releases/tag/v0.10.3). Each run's whole output is beside this page. From 0.10.0 a server above 10,000 tags needs a licence file; these runs use an evaluation licence the benchmark holds for them, which each output's `license:` line shows. 0.10.3 holds the server's memory level over a long history; its own long run is [a month of 10^6 tags](#a-month-of-106-tags-on-a-rented-server-2026-12-24), on a rented server, beside [0.9.0's](../0.9.0/README.md#a-month-of-106-tags-on-a-rented-server-2026-12-23).

## The plant profile over 64 seals, 2026-12-24

This repository at `7e167b9`; the same runners and settings as [0.9.0's](../0.9.0/README.md#the-plant-profile-over-64-seals-2026-12-22). Output: `hosted-*-64.txt`. Each configuration ran once.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [51542245130](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51542245130) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [51542250201](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51542250201) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [51542255104](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51542255104) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [51542259772](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51542259772) | 100,000 | 10 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e5-arm-8g-64.txt](hosted-1e5-arm-8g-64.txt) |
| [51542264352](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51542264352) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.10.3 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.13 s | 1.6 s | 14.7 s | 1.8 s | 20.0 s |
| Writing through the server | 1.9 M readings/s (0.1 s a window), 0.1 cores | 1.6 M readings/s (1.5 s a window), 0.5 cores | 1.7 M readings/s (14.3 s a window), 1.7 cores | 1.9 M readings/s (1.2 s a window), 0.4 cores | 1.8 M readings/s (13.4 s a window), 1.7 cores |
| Windows that waited past their interval for a seal | 5 of 64, the longest 0.2 s more | 6 of 64, the longest 1.2 s more | 4 of 64, the longest 8.8 s more | 1 of 64, the longest 2.0 s more | 4 of 64, the longest 11.3 s more |
| Server memory while writing, mean / peak | 64 / 147 MB | 138 / 384 MB | 993 / 1,919 MB | 133 / 370 MB | 1,006 / 1,953 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.13 / 0.14 s, none longer than the interval | 0.86 / 1.0 s, none longer than the interval | 8.1 / 8.7 s, none longer than the interval | 0.91 / 1.0 s, none longer than the interval | 10.1 / 10.9 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.1 / 4.1 / 11.0 ms | 0.9 / 110 / 540 ms | 1.2 / 27.4 / 699 ms | 1.2 / 8.1 / 63.7 ms | 1.3 / 14.2 / 124 ms |
| … of those sent while a seal ran | 0.9 / 3.6 / 3.6 ms | 0.9 / 88.2 / 155 ms | 1.0 / 25.6 / 296 ms | 1.1 / 4.9 / 62.4 ms | 1.1 / 7.5 / 47.4 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.49 | 71 MB, 0.46 | 1.15 GB, 0.75 | 71 MB, 0.46 | 1.15 GB, 0.75 |
| Opening: to listening, memory then | 0.01 s, 41 MB | 0.03 s, 44 MB | 0.80 s, 74 MB | 0.03 s, 41 MB | 0.82 s, 71 MB |
| `/browse`, the root / a unit | 0.1 / 0.2 ms | 0.3 / 0.3 ms | 0.3 / 0.3 ms | 0.3 / 0.3 ms | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.2 / 0.1 ms | 0.4 / 0.2 ms | 2.1 / 0.2 ms | 0.5 / 0.2 ms | 2.2 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.6 / 0.5 ms | 0.6 / 0.6 ms | 1.2 / 1.0 ms | 0.9 / 0.8 ms | 1.7 / 1.6 ms |
| `/wide`, 100 tags | 11.7 ms | 14.0 ms | 77.8 ms | 13.8 ms | 104 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 20.7 / 0.2 / 20.3 ms | 29.9 / 0.3 / 30.2 ms | 18.7 / 0.2 / 19.4 ms | 30.5 / 0.2 / 30.4 ms | 26.3 / 0.2 / 26.9 ms |
| Memory after the queries | 50 MB | 52 MB | 91 MB | 48 MB | 81 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
| Readings written / points stored, readings a point | 46,895,562 / 4,584,165, 10.2 | 185,135,184 / 42,136,818, 4.4 | 1,567,536,102 / 417,651,975, 3.8 | 185,135,184 / 42,136,874, 4.4 | 1,567,536,102 / 417,652,025, 3.8 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.9.0

<!-- change hosted 0.9.0 0.10.3 -->
| 0.9.0 → 0.10.3 | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Memory while writing, mean | 64 → 64 MB (+0%) | 135 → 138 MB (+2%) | 1,004 → 993 MB (-1%) | 130 → 133 MB (+2%) | 1,030 → 1,006 MB (-2%) |
| Memory while writing, peak | 154 → 147 MB (-5%) | 420 → 384 MB (-9%) | 2,219 → 1,919 MB (-14%) | 421 → 370 MB (-12%) | 2,213 → 1,953 MB (-12%) |
| Write latency, 99th percentile / worst | 204 / 528 → 4.1 / 11.0 ms | 6.1 / 11.7 → 110 / 540 ms | 16.5 / 188 → 27.4 / 699 ms | 5.8 / 120 → 8.1 / 63.7 ms | 16.2 / 159 → 14.2 / 124 ms |
| While a seal ran, 99th percentile / worst | 126 / 153 → 3.6 / 3.6 ms | 2.0 / 9.7 → 88.2 / 155 ms | 21.1 / 184 → 25.6 / 296 ms | 1.5 / 28.3 → 4.9 / 62.4 ms | 16.5 / 64.4 → 7.5 / 47.4 ms |
| Seals, mean / longest | 0.16 / 0.40 s → 0.13 / 0.14 s | 0.82 / 0.95 s → 0.86 / 1.0 s | 8.1 / 9.1 s → 8.1 / 8.7 s | 0.73 / 0.76 s → 0.91 / 1.0 s | 9.8 / 10.3 s → 10.1 / 10.9 s |
| Writing | 1.0 → 1.9 M readings/s | 2.1 → 1.6 M readings/s | 1.8 → 1.7 M readings/s | 2.7 → 1.9 M readings/s | 1.9 → 1.8 M readings/s |
| Bytes a reading at the end | 0.49 → 0.49 | 0.46 → 0.46 | 0.64 → 0.75 | 0.46 → 0.46 | 0.64 → 0.75 |
| Opening: to listening | 0.02 s → 0.01 s | 0.03 s → 0.03 s | 0.35 s → 0.80 s | 0.02 s → 0.03 s | 0.30 s → 0.82 s |
| `/wide`, 100 tags | 13.3 → 11.7 ms | 12.4 → 14.0 ms | 23.4 → 77.8 ms | 8.4 → 13.8 ms | 32.3 → 104 ms |
| Memory after the queries | 49 → 50 MB | 52 → 52 MB | 86 → 91 MB | 49 → 48 MB | 84 → 81 MB |
<!-- end -->

Peak memory while writing fell in all five runs, by 5 to 14%, and the means did not change. At 10^6 tags, bytes a reading (0.64 to 0.75), opening (0.35 to 0.80 s) and `/wide` (23 to 78 ms on x86_64, 32 to 104 ms on ARM) depend on the state the run ends in, not on the release, as [0.9.0's page](../0.9.0/README.md#change-from-080) shows: 0.8.0 ended at 0.75 bytes a reading and 109 ms. Writing at 10^5 tags, 1.6 M readings/s on x86_64 and 1.9 on ARM, is inside what earlier releases measured there (1.3 to 2.1 and 2.0 to 2.7, [trends](../trends.md)). The write latency at 10^5 tags on x86_64, 110 ms at the 99th percentile and 540 ms at worst, is this run's only outlier; 0.9.0's run at 10^4 tags had one like it (204 and 528 ms). Each configuration ran once.

## A month of 10^6 tags on a rented server, 2026-12-24

The `x86_64-unknown-linux-gnu` archive; this repository at `7e167b9`; a Hetzner Cloud `ccx33` in Hillsboro: 8 dedicated vCPUs (AMD EPYC-Milan, 4 cores × 2 threads), 32 GB, Ubuntu 24.04, the data directory on the server's own SSD; started and fetched with `plant/remote.sh`. Output: [month-1e6-ccx33.txt](month-1e6-ccx33.txt).

```sh
plant/remote.sh start HOST v0.10.3 TAGS=1000000 HISTORY=0 TAIL=4464 SEAL_EVERY=15 LAST_DAY=10000 LICENSE=FILE
```

0.9.0's month again, on the same kind of server: 4,464 windows of 600 s, each written within a 15 s interval, so 40 times real time, 1.07 × 10^11 readings through the server's HTTP API.

<!-- table month-1e6-ccx33 0.10.3 -->
|  | 10^6, a month |
|---|---|
| Defining the tags (`settings --dir`) | 16.5 s |
| Writing through the server | 2.3 M readings/s (10.5 s a window), 3.8 cores |
| Windows that waited past their interval for a seal | 327 of 4,464, the longest 12.1 s more |
| Server memory while writing, mean / peak | 1,990 / 3,012 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 11.5 / 14.1 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 6.2 / 30.4 / 262 ms |
| … of those sent while a seal ran | 9.0 / 31.9 / 94.2 ms |
| Data directory at the end, and bytes a reading | 40.39 GB, 0.38 |
| Opening: to listening, memory then | 11.6 s, 80 MB |
| `/browse`, the root / a unit | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 1.9 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 4,464 windows | 33.5 / 31.8 ms |
| `/wide`, 100 tags | 1,282 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 17.8 / 0.2 / 14.6 ms |
| Memory after the queries | 322 MB |
| Readings checked, outside their bound | 141.7 M, 0 |
| Readings written / points stored, readings a point | 107,167,536,108 / 29,057,500,284, 3.7 |

Server memory over the run, every 64 windows (MB; peak so far in brackets): 995 (2,860), 929 (2,872), 952 (2,898), 1,192 (2,898), 999 (2,898), 1,197 (2,919), 1,173 (2,919), 1,390 (2,919), 1,224 (2,919), 1,181 (2,919), 1,393 (2,919), 1,326 (2,950), 1,240 (2,950), 1,099 (2,950), 1,419 (2,950), 1,206 (2,970), 1,361 (2,970), 1,171 (2,970), 1,103 (3,012), 1,314 (3,012), 1,330 (3,012), 1,483 (3,012), 1,008 (3,012), 1,473 (3,012), 1,317 (3,012), 1,018 (3,012), 1,350 (3,012), 1,173 (3,012), 1,314 (3,012), 1,274 (3,012), 1,256 (3,012), 1,250 (3,012), 1,081 (3,012), 1,331 (3,012), 1,095 (3,012), 1,053 (3,012), 1,024 (3,012), 1,419 (3,012), 1,296 (3,012), 1,298 (3,012), 1,101 (3,012), 1,236 (3,012), 1,294 (3,012), 1,372 (3,012), 1,081 (3,012), 1,276 (3,012), 1,390 (3,012), 1,265 (3,012), 1,202 (3,012), 1,321 (3,012), 1,512 (3,012), 1,338 (3,012), 1,124 (3,012), 1,258 (3,012), 1,019 (3,012), 1,233 (3,012), 1,485 (3,012), 1,048 (3,012), 1,395 (3,012), 1,120 (3,012), 1,106 (3,012), 1,334 (3,012), 1,047 (3,012), 1,327 (3,012), 1,372 (3,012), 1,143 (3,012), 1,315 (3,012), 1,227 (3,012), 1,069 (3,012), 1,330 (3,012).
<!-- end -->

### Change from 0.9.0

<!-- change month-1e6-ccx33 0.9.0 0.10.3 -->
| 0.9.0 → 0.10.3 | a month of 10^6 tags |
|---|---|
| Memory while writing, mean | 2,298 → 1,990 MB (-13%) |
| Memory while writing, peak | 4,707 → 3,012 MB (-36%) |
| Write latency, 99th percentile / worst | 29.6 / 402 → 30.4 / 262 ms |
| While a seal ran, 99th percentile / worst | 31.1 / 402 → 31.9 / 94.2 ms |
| Seals, mean / longest | 11.3 / 12.7 s → 11.5 / 14.1 s |
| Writing | 2.4 → 2.3 M readings/s |
| Bytes a reading at the end | 0.37 → 0.38 |
| Opening: to listening | 9.9 s → 11.6 s |
| `/wide`, 100 tags | 1,098 → 1,282 ms |
| Memory after the queries | 108 → 322 MB |
<!-- end -->

Memory stayed level all month. Its peak was 2.9 GB in the first days and 3.0 GB from about a quarter of the way through, and it never rose after that, where 0.9.0's rose all month, from 3.1 GB to 4.7 GB. It averaged 2.0 GB, against 2.3, and between peaks the server held 0.9 to 1.5 GB.

Writing took 10.5 s of each 15 s interval, against 9.9 s, at 2.3 million readings a second, with 3.8 cores against 3.6. So more windows waited past their interval for a seal: 327 against 63, the longest 12.1 s more. No window's writing and no seal took longer than the interval. Seals averaged 11.5 s, against 11.3. The probe's writes had a median of 6.2 ms and a 99th percentile of 30.4 ms, against 5.4 and 29.6, and the worst fell from 402 to 262 ms.

The directory ended at 40.4 GB, 0.38 bytes a reading, against 39.4 GB and 0.37. Opening the month's directory took 11.6 s against 9.9, and the queries over the whole month were slower too: `/recorded` 33.5 ms against 27.4, `/wide` over 100 tags 1.28 s against 1.10. The server held 322 MB after the queries, against 108. The year of a one-second tag loaded offline after the month took 101 s against 70.

The checks: 1,000 tags over the whole month and 10,000 over its last day, 141.7 million readings, none outside its bound.
