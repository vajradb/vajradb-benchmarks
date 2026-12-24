# 0.9.0

Release [v0.9.0](https://github.com/vajradb/vajradb/releases/tag/v0.9.0). Each run's whole output is beside this page. 0.9.0 adds readings entered by hand, the time a state tag spent in each state, an MQTT topic map and OPC UA discovery settings. The plant profile writes numeric tags only, and the runs below show writing them where 0.8.0 had it, so 0.9.0 has no week or disk-per-tag measurement of its own: [0.7.4's](../0.7.4/README.md) week and [0.7.7's](../0.7.7/README.md#disk-per-tag-2026-12-20) disk per tag stand for it. Its own long run is [a month of 10^6 tags](#a-month-of-106-tags-on-a-rented-server-2026-12-23), on a rented server.

## The plant profile over 64 seals, 2026-12-22

This repository at `826edc5`; the same runners and settings as [0.8.0's](../0.8.0/README.md#the-plant-profile-over-64-seals-2026-12-21). Output: `hosted-*-64.txt`.

Each configuration ran twice on 2026-12-22, and the table takes the second run but at 10^6 tags on x86_64, where it takes the first: in each batch one run at 10^6 tags drew a runner about half as fast as the rest, which the section below shows. Every run's link is on this page.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [51141215476](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141215476) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [51141223471](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141223471) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [51077801274](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51077801274) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [51141237008](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141237008) | 100,000 | 10 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e5-arm-8g-64.txt](hosted-1e5-arm-8g-64.txt) |
| [51141243305](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141243305) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.9.0 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.27 s | 1.3 s | 14.7 s | 1.4 s | 19.6 s |
| Writing through the server | 1.0 M readings/s (0.2 s a window), 0.1 cores | 2.1 M readings/s (1.2 s a window), 0.4 cores | 1.8 M readings/s (13.3 s a window), 1.6 cores | 2.7 M readings/s (0.9 s a window), 0.3 cores | 1.9 M readings/s (12.9 s a window), 1.7 cores |
| Windows that waited past their interval for a seal | 4 of 64, the longest 0.4 s more | 1 of 64, the longest 1.8 s more | 5 of 64, the longest 8.4 s more | 2 of 64, the longest 1.4 s more | 6 of 64, the longest 10.5 s more |
| Server memory while writing, mean / peak | 64 / 154 MB | 135 / 420 MB | 1,004 / 2,219 MB | 130 / 421 MB | 1,030 / 2,213 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.16 / 0.40 s, none longer than the interval | 0.82 / 0.95 s, none longer than the interval | 8.1 / 9.1 s, none longer than the interval | 0.73 / 0.76 s, none longer than the interval | 9.8 / 10.3 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 0.9 / 204 / 528 ms | 0.9 / 6.1 / 11.7 ms | 1.1 / 16.5 / 188 ms | 0.8 / 5.8 / 120 ms | 1.2 / 16.2 / 159 ms |
| … of those sent while a seal ran | 1.0 / 126 / 153 ms | 0.8 / 2.0 / 9.7 ms | 1.0 / 21.1 / 184 ms | 0.7 / 1.5 / 28.3 ms | 1.1 / 16.5 / 64.4 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.49 | 71 MB, 0.46 | 988 MB, 0.64 | 71 MB, 0.46 | 988 MB, 0.64 |
| Opening: to listening, memory then | 0.02 s, 40 MB | 0.03 s, 43 MB | 0.35 s, 73 MB | 0.02 s, 41 MB | 0.30 s, 70 MB |
| `/browse`, the root / a unit | 0.2 / 0.3 ms | 0.2 / 0.2 ms | 0.3 / 0.2 ms | 0.1 / 0.1 ms | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.3 / 0.2 ms | 0.3 / 0.1 ms | 1.9 / 0.2 ms | 0.3 / 0.1 ms | 2.3 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.7 / 0.6 ms | 0.6 / 0.6 ms | 1.1 / 1.0 ms | 0.4 / 0.4 ms | 1.8 / 1.7 ms |
| `/wide`, 100 tags | 13.3 ms | 12.4 ms | 23.4 ms | 8.4 ms | 32.3 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 24.9 / 0.2 / 25.9 ms | 21.6 / 0.1 / 20.4 ms | 20.0 / 0.2 / 27.1 ms | 14.9 / 0.1 / 14.0 ms | 24.7 / 0.2 / 23.9 ms |
| Memory after the queries | 49 MB | 52 MB | 86 MB | 49 MB | 84 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.8.0

<!-- change hosted 0.8.0 0.9.0 -->
| 0.8.0 → 0.9.0 | 10^4 | 10^5 | 10^6, x86_64 | 10^5, ARM, 8 GB cap | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|---|
| Memory while writing, mean | 64 → 64 MB (+0%) | 137 → 135 MB (-1%) | 1,013 → 1,004 MB (-1%) | 134 → 130 MB (-3%) | 1,020 → 1,030 MB (+1%) |
| Memory while writing, peak | 147 → 154 MB (+5%) | 428 → 420 MB (-2%) | 2,364 → 2,219 MB (-6%) | 427 → 421 MB (-1%) | 1,949 → 2,213 MB (+14%) |
| Write latency, 99th percentile / worst | 14.4 / 304 → 204 / 528 ms | 8.7 / 172 → 6.1 / 11.7 ms | 14.7 / 698 → 16.5 / 188 ms | 5.9 / 156 → 5.8 / 120 ms | 18.7 / 181 → 16.2 / 159 ms |
| While a seal ran, 99th percentile / worst | 149 / 149 → 126 / 153 ms | 8.0 / 107 → 2.0 / 9.7 ms | 19.5 / 95.4 → 21.1 / 184 ms | 1.7 / 46.8 → 1.5 / 28.3 ms | 17.3 / 106 → 16.5 / 64.4 ms |
| Seals, mean / longest | 0.11 / 0.53 s → 0.16 / 0.40 s | 0.87 / 1.1 s → 0.82 / 0.95 s | 9.1 / 10.3 s → 8.1 / 9.1 s | 0.73 / 0.83 s → 0.73 / 0.76 s | 10.1 / 10.7 s → 9.8 / 10.3 s |
| Writing | 1.9 → 1.0 M readings/s | 1.9 → 2.1 M readings/s | 1.8 → 1.8 M readings/s | 2.7 → 2.7 M readings/s | 1.8 → 1.9 M readings/s |
| Bytes a reading at the end | 0.49 → 0.49 | 0.46 → 0.46 | 0.75 → 0.64 | 0.46 → 0.46 | 0.75 → 0.64 |
| Opening: to listening | 0.01 s → 0.02 s | 0.03 s → 0.03 s | 0.76 s → 0.35 s | 0.01 s → 0.02 s | 0.77 s → 0.30 s |
| `/wide`, 100 tags | 8.3 → 13.3 ms | 13.8 → 12.4 ms | 109 → 23.4 ms | 8.4 → 8.4 ms | 98.1 → 32.3 ms |
| Memory after the queries | 49 → 49 MB | 53 → 52 MB | 84 → 86 MB | 49 → 49 MB | 78 → 84 MB |
<!-- end -->

Writing, seals, mean memory and the queries moved within what one hosted run varies from the next. At 10^4 tags, writing fell from 1.9 to 1.0 M readings/s and its 99th percentile rose to 204 ms; a window there is a fifth of a second, and that run has measured 1.2 to 1.9 M readings/s across releases (0.7.6: 1.18), 0.8.0 measured 1.2 in the control the same hour, and 0.7.7 and 0.7.8 had 99th percentiles of 82 and 76 ms. At 10^6 tags, bytes a reading (0.75 to 0.64), opening (0.76 to 0.35 s) and `/wide` (109 to 23 ms) depend on the state the run ends in, not on the release: 0.7.8 ended the same way (0.63, 0.25 s, 29 ms), and the same release's slow-runner run at 10^6 on x86_64 ended at 0.72, 0.79 s and 91 ms. Peak memory at 10^6 tags on ARM rose 14%, to 2,213 MB, inside the range 0.7.2 to 0.7.8 measured there (1,764 to 2,568 MB).

### Two slow runners

Two runs at 10^6 tags wrote at half the rate of the others: [51077826090](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51077826090) (ARM, 0.86 M readings/s, output [hosted-1e6-arm-8g-64-slow-runner.txt](hosted-1e6-arm-8g-64-slow-runner.txt)) and [51141230676](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141230676) (x86_64, 0.89 M readings/s, [hosted-1e6-64-slow-runner.txt](hosted-1e6-64-slow-runner.txt)). The runner, not the release, was slow: in the same runs the offline import of a year of a one-second tag, which uses no server, took 44.1 and 43.4 s, where every other run of this page, and every run at 10^6 tags since 0.7.8, took 13 to 26 s; the same release's other run of each configuration wrote at 1.81 and 1.86 M readings/s. Readings checked outside their bound in those two runs: 0.

0.8.0 ran on the same kinds of runner in the same hour as the second batch, as a control ([51141249556](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141249556), [51141256981](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141256981), [51141265314](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141265314), [51141272881](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141272881), [51141280949](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51141280949); output in [control-0.8.0/](control-0.8.0/)): 1.2, 1.95, 1.74, 1.96 and 1.72 M readings/s in the order of the table above. The first batch's other runs: [51077782964](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51077782964), [51077793043](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51077793043), [51077816802](https://github.com/vajradb/vajradb-benchmarks/actions/runs/51077816802).

## A month of 10^6 tags on a rented server, 2026-12-23

The `x86_64-unknown-linux-gnu` archive; this repository at `4c1efd6`; a Hetzner Cloud `ccx33` in Hillsboro: 8 dedicated vCPUs (AMD EPYC-Milan, 4 cores × 2 threads), 32 GB, Ubuntu 24.04, the data directory on the server's own SSD; started and fetched with `plant/remote.sh`. Output: [month-1e6-ccx33.txt](month-1e6-ccx33.txt).

```sh
plant/remote.sh start HOST v0.9.0 TAGS=1000000 HISTORY=0 TAIL=4464 SEAL_EVERY=15 LAST_DAY=10000
```

The week of [0.7.4](../0.7.4/README.md) on the same kind of server, run for 31 days of readings instead of 7: 4,464 windows of 600 s, each written within a 15 s interval, so 40 times real time, 1.07 × 10^11 readings through the server's HTTP API.

<!-- table month-1e6-ccx33 0.9.0 -->
|  | 10^6, a month |
|---|---|
| Defining the tags (`settings --dir`) | 16.3 s |
| Writing through the server | 2.4 M readings/s (9.9 s a window), 3.6 cores |
| Windows that waited past their interval for a seal | 63 of 4,464, the longest 10.4 s more |
| Server memory while writing, mean / peak | 2,298 / 4,707 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 11.3 / 12.7 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 5.4 / 29.6 / 402 ms |
| … of those sent while a seal ran | 8.7 / 31.1 / 402 ms |
| Data directory at the end, and bytes a reading | 39.42 GB, 0.37 |
| Opening: to listening, memory then | 9.9 s, 78 MB |
| `/browse`, the root / a unit | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 2.0 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 4,464 windows | 27.4 / 24.8 ms |
| `/wide`, 100 tags | 1,098 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 30.0 / 0.2 / 30.6 ms |
| Memory after the queries | 108 MB |
| Readings checked, outside their bound | 141.7 M, 0 |
| Readings written / points stored, readings a point | 107,167,536,108 / 29,077,605,551, 3.7 |

Server memory over the run, every 64 windows (MB; peak so far in brackets): 942 (3,028), 963 (3,042), 1,453 (3,092), 1,543 (3,092), 1,473 (3,092), 1,486 (3,092), 948 (3,110), 975 (3,110), 1,276 (3,110), 1,427 (3,110), 1,494 (3,206), 1,198 (3,379), 1,487 (3,379), 989 (3,379), 1,227 (3,379), 1,494 (3,379), 1,040 (3,379), 955 (3,530), 988 (3,530), 1,563 (3,530), 1,309 (3,530), 1,561 (3,530), 1,045 (3,530), 1,383 (3,530), 1,644 (3,736), 1,022 (3,736), 1,744 (3,861), 1,044 (3,861), 1,071 (3,861), 993 (3,861), 1,017 (3,861), 1,764 (3,861), 1,561 (3,861), 1,042 (3,861), 2,330 (3,861), 1,415 (3,940), 1,870 (3,940), 1,970 (3,940), 2,161 (3,940), 1,890 (3,940), 1,700 (4,018), 1,375 (4,018), 1,445 (4,018), 2,156 (4,018), 1,591 (4,019), 1,429 (4,019), 2,094 (4,019), 1,424 (4,019), 1,069 (4,128), 1,769 (4,235), 1,166 (4,235), 1,327 (4,235), 1,395 (4,371), 2,613 (4,371), 2,000 (4,371), 1,668 (4,371), 2,153 (4,371), 1,638 (4,384), 2,143 (4,384), 1,923 (4,384), 2,029 (4,418), 1,352 (4,707), 1,192 (4,707), 2,094 (4,707), 1,079 (4,707), 1,501 (4,707), 2,515 (4,707), 1,929 (4,707), 2,393 (4,707), 1,700 (4,707).
<!-- end -->

The checks: 1,000 tags over the whole month and 10,000 over its last day, 141.7 million readings, none outside its bound.

Writing over a month went as over a week: 2.4 million readings a second taken in over HTTP, 9.9 s of each 15 s interval, seals of 11.3 s on average and never longer than the interval, and the probe's writes at a median of 5.4 ms and a 99th percentile of 29.6 ms, all as in 0.7.4's week on the same server. The directory ended at 39.4 GB, 0.37 bytes a reading, as the week's 8.9 GB was: the month cost the week's bytes for each reading. The year of a one-second tag loaded offline after the month in 70 s.

Memory averaged 2.3 GB. Its peaks came as the server tidied its files after seals, and rose through the month: 3.1 GB in the first days, 3.9 GB by the middle, 4.7 GB at the end. Between them the server held 1 to 2.6 GB.

Opening the month's directory took 9.9 s, and `/wide` over the whole month 1.1 s for 100 tags, against 1.5 s and 169 ms over the week: both read 4.4 times the data.

