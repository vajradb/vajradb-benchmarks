# 0.7.4

Release [v0.7.4](https://github.com/vajradb/vajradb/releases/tag/v0.7.4). Each run's whole output is beside this page.

## The plant profile over a week of 10^6 tags, 2026-12-18

The `x86_64-unknown-linux-gnu` archive; this repository at `bfb0ff8`; the same machine and settings as [0.7.3's week](../0.7.3/README.md#the-plant-profile-over-a-week-of-106-tags-2026-12-18): Intel Core Ultra 9 275HX (24 cores), 64 GB, Fedora 45, the data directory on tmpfs. Output: [week-1e6.txt](week-1e6.txt).

```sh
VAJRADB_BIN=<the release's directory> TAGS=1000000 HISTORY=0 TAIL=1008 SEAL_EVERY=15 LAST_DAY=10000 plant/run.sh
```

A window of 10^6 tags at the plant profile is 24 million readings, so the week is 1,008 windows of 15 s each, 40 times real time: 2.42 × 10^10 readings, written through the server's HTTP API. The same holds for the week on a rented server below. Neither run counted the points stored (runs print them from this repository's `db8bcb8` on); at the 3.67 readings a point counted for [0.7.5's week of 10^7 tags](../0.7.5/README.md), with the same profile, they are about 6.6 × 10^9, an estimate.

The run's step after the week, loading a year of a one-second tag offline into the week's directory, did not finish: it was stopped after 45 minutes. This is a fault in 0.7.4's offline import, fixed in [0.7.5](https://github.com/vajradb/vajradb/releases/tag/v0.7.5). So this run has no query figures and no checks; the same week on a rented server, below, has them.

<!-- table week-1e6 0.7.4 -->
|  | 10^6, a week |
|---|---|
| Defining the tags (`settings --dir`) | 9.7 s |
| Writing through the server | 6.7 M readings/s (3.6 s a window), 2.4 cores |
| Windows that waited past their interval for a seal | 15 of 1,008, the longest 6.5 s more |
| Server memory while writing, mean / peak | 1,502 / 3,617 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 6.4 / 9.8 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.1 / 26.0 / 115 ms |
| … of those sent while a seal ran | 1.0 / 27.1 / 84.6 ms |
| Data directory at the end, and bytes a reading | 8.97 GB, 0.37 |
| Opening: to listening, memory then | 0.91 s, 74 MB |
| `/browse`, the root / a unit | — |
| `/tags?search=`, 1 tag in 10^4 / none | — |
| `/recorded` / `/interpolated`, tag 0's 1,008 windows | — |
| `/wide`, 100 tags | — |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | — |
| Memory after the queries | — |
| Readings checked, outside their bound | — |

Server memory over the run, every 64 windows (MB; peak so far in brackets): 732 (2,336), 720 (2,352), 626 (2,397), 786 (2,510), 363 (2,549), 585 (2,549), 714 (2,732), 1,004 (3,077), 1,547 (3,237), 1,305 (3,417), 1,373 (3,617), 1,802 (3,617), 2,457 (3,617), 2,347 (3,617), 691 (3,617), 966 (3,617).
<!-- end -->

### Change from 0.7.3

<!-- change week-1e6 0.7.3 0.7.4 -->
| 0.7.3 → 0.7.4 | a week of 10^6 tags |
|---|---|
| Memory while writing, mean | 1,721 → 1,502 MB (-13%) |
| Memory while writing, peak | 4,533 → 3,617 MB (-20%) |
| Write latency, 99th percentile / worst | 23.1 / 141 → 26.0 / 115 ms |
| While a seal ran, 99th percentile / worst | 23.5 / 109 → 27.1 / 84.6 ms |
| Seals, mean / longest | 6.0 / 10.7 s → 6.4 / 9.8 s |
| Writing | 7.1 → 6.7 M readings/s |
| Bytes a reading at the end | 0.37 → 0.37 |
| Opening: to listening | 6.2 s → 0.91 s |
| `/wide`, 100 tags | — |
| Memory after the queries | — |
<!-- end -->

The peak memory of the week fell by a fifth, from 4,533 to 3,617 MB, and the mean by 13%; the peak is still set in the second half of the week (3,077 MB by the 512th window). Opening the week's directory took 0.91 s against 6.2 s. Writing, seals and write latency are within what one week's run varies from the next.

## The same week on a rented server, 2026-12-18

The same archive, repository and settings, on a Hetzner Cloud `ccx33` in Hillsboro: 8 dedicated vCPUs (AMD EPYC-Milan, 4 cores × 2 threads), 32 GB, Ubuntu 24.04, the data directory on the server's own SSD; started and fetched with `plant/remote.sh`. Output: [week-1e6-ccx33.txt](week-1e6-ccx33.txt).

```sh
plant/remote.sh start HOST v0.7.4 TAGS=1000000 HISTORY=0 TAIL=1008 SEAL_EVERY=15 LAST_DAY=10000
```

<!-- table week-1e6-ccx33 0.7.4 -->
|  | 10^6, a week |
|---|---|
| Defining the tags (`settings --dir`) | 15.2 s |
| Writing through the server | 2.4 M readings/s (9.8 s a window), 3.5 cores |
| Windows that waited past their interval for a seal | 24 of 1,008, the longest 9.5 s more |
| Server memory while writing, mean / peak | 1,984 / 3,275 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 11.2 / 13.2 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 5.4 / 29.9 / 277 ms |
| … of those sent while a seal ran | 8.7 / 31.6 / 192 ms |
| Data directory at the end, and bytes a reading | 8.90 GB, 0.37 |
| Opening: to listening, memory then | 1.5 s, 74 MB |
| `/browse`, the root / a unit | 0.5 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 2.2 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 1,008 windows | 6.1 / 5.7 ms |
| `/wide`, 100 tags | 169 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 45.8 / 0.2 / 36.7 ms |
| Memory after the queries | 114 MB |
| Readings checked, outside their bound | 58.8 M, 0 |

Server memory over the run, every 64 windows (MB; peak so far in brackets): 957 (3,050), 982 (3,050), 1,370 (3,050), 1,431 (3,062), 1,642 (3,062), 973 (3,072), 1,315 (3,072), 1,336 (3,080), 1,453 (3,080), 1,601 (3,080), 1,592 (3,116), 1,490 (3,116), 1,456 (3,275), 1,080 (3,275), 1,520 (3,275), 998 (3,275).
<!-- end -->

The checks: 1,000 tags over the whole week and 10,000 over its last day. With a third of the cores, each window took 9.8 s to write against 3.6 s, and seals 11.2 s against 6.4 s on average, all of them still inside the 15 s interval.

## The plant profile over 64 seals, 2026-12-19

This repository at `bfb0ff8`; the same runners and settings as [0.7.3's](../0.7.3/README.md#the-plant-profile-over-64-seals-2026-12-18). Output: `hosted-*-64.txt`.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [50434670276](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50434670276) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [50434672810](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50434672810) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [50434675446](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50434675446) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [50434677990](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50434677990) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.7.4 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.11 s | 1.8 s | 16.7 s | 18.4 s |
| Writing through the server | 1.9 M readings/s (0.1 s a window), 0.1 cores | 1.3 M readings/s (1.9 s a window), 0.6 cores | 1.3 M readings/s (19.1 s a window), 1.8 cores | 1.8 M readings/s (13.2 s a window), 1.7 cores |
| Windows that waited past their interval for a seal | 5 of 64, the longest 0.2 s more | 2 of 64, the longest 1.8 s more | 15 of 64, the longest 22.6 s more | 4 of 64, the longest 10.4 s more |
| Server memory while writing, mean / peak | 64 / 169 MB | 140 / 450 MB | 1,018 / 2,490 MB | 1,010 / 2,081 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.12 / 0.13 s, none longer than the interval | 1.1 / 1.2 s, none longer than the interval | 9.4 / 11.4 s, none longer than the interval | 9.8 / 10.4 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.0 / 3.4 / 11.3 ms | 1.0 / 10.1 / 21.2 ms | 2.7 / 198 / 862 ms | 1.2 / 14.9 / 156 ms |
| … of those sent while a seal ran | 0.9 / 1.8 / 1.8 ms | 1.0 / 3.6 / 6.7 ms | 0.9 / 184 / 862 ms | 1.1 / 10.8 / 55.6 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.50 | 71 MB, 0.47 | 1.12 GB, 0.73 | 993 MB, 0.65 |
| Opening: to listening, memory then | 0.01 s, 39 MB | 0.03 s, 42 MB | 0.66 s, 72 MB | 0.28 s, 70 MB |
| `/browse`, the root / a unit | 0.1 / 0.2 ms | 0.3 / 0.4 ms | 0.3 / 0.3 ms | 0.3 / 0.3 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.2 / 0.1 ms | 0.5 / 0.3 ms | 2.1 / 0.2 ms | 2.2 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.5 / 0.5 ms | 0.8 / 0.7 ms | 1.3 / 1.3 ms | 1.6 / 1.6 ms |
| `/wide`, 100 tags | 11.1 ms | 16.8 ms | 95.8 ms | 32.2 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 56.9 / 0.1 / 52.7 ms | 62.2 / 0.3 / 64.1 ms | 74.3 / 0.3 / 78.4 ms | 53.9 / 0.3 / 53.4 ms |
| Memory after the queries | 48 MB | 52 MB | 81 MB | 80 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.7.3

<!-- change hosted 0.7.3 0.7.4 -->
| 0.7.3 → 0.7.4 | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Memory while writing, mean | 70 → 64 MB (-9%) | 165 → 140 MB (-15%) | 1,185 → 1,018 MB (-14%) | 1,232 → 1,010 MB (-18%) |
| Memory while writing, peak | 146 → 169 MB (+16%) | 433 → 450 MB (+4%) | 2,354 → 2,490 MB (+6%) | 2,568 → 2,081 MB (-19%) |
| Write latency, 99th percentile / worst | 6.4 / 210 → 3.4 / 11.3 ms | 6.4 / 11.3 → 10.1 / 21.2 ms | 16.5 / 620 → 198 / 862 ms | 17.3 / 177 → 14.9 / 156 ms |
| While a seal ran, 99th percentile / worst | 1.8 / 17.8 → 1.8 / 1.8 ms | 1.4 / 4.9 → 3.6 / 6.7 ms | 17.9 / 59.0 → 184 / 862 ms | 15.2 / 94.2 → 10.8 / 55.6 ms |
| Seals, mean / longest | 0.16 / 0.18 s → 0.12 / 0.13 s | 0.80 / 0.83 s → 1.1 / 1.2 s | 7.7 / 8.7 s → 9.4 / 11.4 s | 9.6 / 10.3 s → 9.8 / 10.4 s |
| Writing | 1.2 → 1.9 M readings/s | 2.1 → 1.3 M readings/s | 1.8 → 1.3 M readings/s | 1.8 → 1.8 M readings/s |
| Bytes a reading at the end | 0.50 → 0.50 | 0.47 → 0.47 | 0.63 → 0.73 | 0.75 → 0.65 |
| Opening: to listening | 0.03 s → 0.01 s | 0.05 s → 0.03 s | 1.4 s → 0.66 s | 4.2 s → 0.28 s |
| `/wide`, 100 tags | 74.1 → 11.1 ms | 50.0 → 16.8 ms | 116 → 95.8 ms | 686 → 32.2 ms |
| Memory after the queries | 47 → 48 MB | 50 → 52 MB | 83 → 81 MB | 86 → 80 MB |
<!-- end -->

Opening and `/wide` are faster at every size, most of all on ARM (4.2 s to 0.28 s, 686 to 32 ms). Mean memory while writing is lower at every size. The x86_64 run at 10^6 had a slower runner than 0.7.3's: it wrote at 1.3 against 1.8 M readings a second, and its write latency rose with it (99th percentile 198 ms), while the ARM run, writing as fast as before, kept its latency at 0.7.3's.
