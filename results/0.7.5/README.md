# 0.7.5

Release [v0.7.5](https://github.com/vajradb/vajradb/releases/tag/v0.7.5). Each run's whole output is beside this page. 0.7.5 changed only what happens after a long run's writing, so its week of 10^6 tags is [0.7.4's](../0.7.4/README.md); its own week is of 10^7 tags, on a rented server.

## A week of 10^7 tags on a rented server, 2026-12-19 to 2026-12-22

The `x86_64-unknown-linux-gnu` archive; this repository at `eb1c136`; a Hetzner Cloud `ccx43` in Hillsboro: 16 dedicated vCPUs (AMD EPYC-Milan, 8 cores × 2 threads), 64 GB, Ubuntu 24.04, the data directory on the server's own SSD; started and fetched with `plant/remote.sh`. Output: [week-1e7-ccx43.txt](week-1e7-ccx43.txt).

```sh
plant/remote.sh start HOST v0.7.5 TAGS=10000000 HISTORY=0 TAIL=1008 SEAL_EVERY=300 LAST_DAY=10000
```

A window of 10^7 tags at the plant profile is 240 million readings, so the week is 1,008 windows of 300 s each instead of 15 s: 2.42 × 10^11 readings, written through the server's HTTP API. Every tag's settings are defined offline (`settings --dir`) before the server starts.

Points stored at the end, counted after the run with `vajradb-cli inspect` over each archive file of the kept directory (the totals line every run now prints): 65,895,573,654 for the week's readings and the one-second tag's year, 3.67 readings a point.

<!-- table week-1e7-ccx43 0.7.5 -->
|  | 10^7, a week |
|---|---|
| Defining the tags (`settings --dir`) | 167.7 s |
| Writing through the server | 3.8 M readings/s (62.4 s a window), 3.0 cores |
| Windows that waited past their interval for a seal | 4 of 1,008, the longest 100.1 s more |
| Server memory while writing, mean / peak | 9,025 / 16,843 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 95.2 / 102.0 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 1.2 / 31.1 / 2,268 ms |
| … of those sent while a seal ran | 1.1 / 4.2 / 429 ms |
| Data directory at the end, and bytes a reading | 89.08 GB, 0.37 |
| Opening: to listening, memory then | 16.0 s, 377 MB |
| `/browse`, the root / a unit | 1.4 / 0.3 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 19.6 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 1,008 windows | 5.7 / 5.3 ms |
| `/wide`, 100 tags | 199 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 38.3 / 0.2 / 83.5 ms |
| Memory after the queries | 402 MB |
| Readings checked, outside their bound | 58.8 M, 0 |

Server memory over the run, every 64 windows (MB; peak so far in brackets): 2,263 (16,156), 2,300 (16,433), 2,308 (16,433), 2,231 (16,433), 2,314 (16,433), 2,274 (16,433), 2,388 (16,433), 2,414 (16,433), 2,538 (16,433), 2,414 (16,519), 1,984 (16,538), 2,549 (16,538), 2,785 (16,843), 2,739 (16,843), 2,768 (16,843), 2,539 (16,843).
<!-- end -->

The checks: 1,000 tags over the whole week and 10,000 over its last day. The week's 2.42 × 10^11 readings took 1,008 intervals of 300 s, 302,400 s, plus the four waits for a seal below: the server took them in and stored them, each within its tag's bound, at about 800,000 readings a second, sustained, with no seal longer than its interval. Each window took 62 s of its 300 to write, and each seal 95 s on average, the longest 102 s. The 800,000 a second is the rate this run sent at, not the server's limit: seals stored about 2.5 million readings a second and took about a third of each interval, so it could have kept up with more; a run raising the rate until seals fall behind would measure the limit, which has not been measured. The 3.85 million a second of writing through the server (the table) is how fast it accepts readings while they are sent, a different figure. Four windows waited past their interval for a seal, the longest 100 s more; none took longer than the interval to write. Of 3 million probe writes, 99% took 31 ms or less; the slowest, 2.3 s, was sent outside a seal, and the slowest sent while one ran took 0.43 s.

Memory moved with the seals: between them the server held about 2 to 2.8 GB, 0.25 KB a tag, and it peaked at 16.8 GB while one ran; the mean over the week was 9.0 GB. The directory ended at 89 GB, 0.37 bytes a reading: 2.3 GB of it is the catalog of 10^7 tags, which is why bytes a reading start high (0.87 after 64 windows) and fall as the readings pile up.

The step after the week, loading a year of a one-second tag offline into the week's directory, took 3 h 35 min, where the same step takes 16 to 20 s on a directory of 10^6 tags (64 or 200 windows). 0.7.5's offline import waits for work the server left on the directory before it returns, and in a week of 10^7 tags that is hours; 0.8.0 changed this, and the next week of 10^7 tags will measure it. The queries and checks ran after it, against the same directory.

## The plant profile over 64 seals, 2026-12-19

This repository at `bfb0ff8`; the same runners and settings as [0.7.4's](../0.7.4/README.md#the-plant-profile-over-64-seals-2026-12-19). Output: `hosted-*-64.txt`.

| Run | `TAGS` | `SEAL_EVERY` | Runner | Output |
|---|---|---|---|---|
| [50472028329](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50472028329) | 10,000 | 5 | `ubuntu-24.04` | [hosted-1e4-64.txt](hosted-1e4-64.txt) |
| [50472031225](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50472031225) | 100,000 | 10 | `ubuntu-24.04` | [hosted-1e5-64.txt](hosted-1e5-64.txt) |
| [50472034113](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50472034113) | 1,000,000 | 30 | `ubuntu-24.04` | [hosted-1e6-64.txt](hosted-1e6-64.txt) |
| [50472036813](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50472036813) | 1,000,000 | 30 | `ubuntu-24.04-arm`, `memory: 8g` | [hosted-1e6-arm-8g-64.txt](hosted-1e6-arm-8g-64.txt) |

<!-- table hosted 0.7.5 -->
|  | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Defining the tags (`settings --dir`) | 0.11 s | 1.7 s | 19.2 s | 18.4 s |
| Writing through the server | 1.9 M readings/s (0.1 s a window), 0.1 cores | 1.4 M readings/s (1.7 s a window), 0.6 cores | 1.1 M readings/s (22.1 s a window), 2.2 cores | 1.8 M readings/s (13.2 s a window), 1.7 cores |
| Windows that waited past their interval for a seal | 6 of 64, the longest 0.2 s more | 2 of 64, the longest 1.6 s more | 24 of 64, the longest 20.7 s more | 5 of 64, the longest 9.8 s more |
| Server memory while writing, mean / peak | 63 / 167 MB | 139 / 397 MB | 1,292 / 2,643 MB | 1,023 / 2,231 MB |
| Seals, mean / longest (`vajradb_seal_duration_seconds`) | 0.12 / 0.12 s, none longer than the interval | 1.1 / 1.5 s, none longer than the interval | 13.8 / 18.2 s, none longer than the interval | 9.8 / 10.4 s, none longer than the interval |
| Write latency, median / 99th percentile / worst | 0.7 / 3.1 / 6.8 ms | 1.3 / 18.8 / 149 ms | 3.6 / 21.2 / 353 ms | 1.2 / 16.6 / 184 ms |
| … of those sent while a seal ran | 0.6 / 1.1 / 1.1 ms | 1.3 / 21.1 / 149 ms | 2.3 / 24.5 / 87.9 ms | 1.1 / 9.1 / 47.6 ms |
| Data directory at the end, and bytes a reading | 8 MB, 0.50 | 71 MB, 0.47 | 1.13 GB, 0.73 | 993 MB, 0.65 |
| Opening: to listening, memory then | 0.01 s, 40 MB | 0.03 s, 43 MB | 0.84 s, 72 MB | 0.27 s, 70 MB |
| `/browse`, the root / a unit | 0.1 / 0.2 ms | 0.2 / 0.2 ms | 0.4 / 0.4 ms | 0.3 / 0.2 ms |
| `/tags?search=`, 1 tag in 10^4 / none | 0.2 / 0.1 ms | 0.4 / 0.2 ms | 2.5 / 0.3 ms | 2.5 / 0.2 ms |
| `/recorded` / `/interpolated`, tag 0's 64 windows | 0.5 / 0.5 ms | 0.8 / 0.7 ms | 1.7 / 1.6 ms | 1.6 / 1.6 ms |
| `/wide`, 100 tags | 10.5 ms | 16.1 ms | 129 ms | 32.9 ms |
| A year of a one-second tag: `/plot` / `/time-weighted` / `/stats` | 46.1 / 0.2 / 45.1 ms | 81.8 / 0.2 / 84.3 ms | 88.9 / 0.3 / 91.9 ms | 71.8 / 0.2 / 73.0 ms |
| Memory after the queries | 48 MB | 49 MB | 81 MB | 79 MB |
| Readings checked, outside their bound | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 | 16.9 M, 0 |
<!-- end -->

Query times are medians; hosted runners share their machines, so a query's time varies from one run to the next more than its median suggests.

### Change from 0.7.4

<!-- change hosted 0.7.4 0.7.5 -->
| 0.7.4 → 0.7.5 | 10^4 | 10^5 | 10^6, x86_64 | 10^6, ARM, 8 GB cap |
|---|---|---|---|---|
| Memory while writing, mean | 64 → 63 MB (-2%) | 140 → 139 MB (-1%) | 1,018 → 1,292 MB (+27%) | 1,010 → 1,023 MB (+1%) |
| Memory while writing, peak | 169 → 167 MB (-1%) | 450 → 397 MB (-12%) | 2,490 → 2,643 MB (+6%) | 2,081 → 2,231 MB (+7%) |
| Write latency, 99th percentile / worst | 3.4 / 11.3 → 3.1 / 6.8 ms | 10.1 / 21.2 → 18.8 / 149 ms | 198 / 862 → 21.2 / 353 ms | 14.9 / 156 → 16.6 / 184 ms |
| While a seal ran, 99th percentile / worst | 1.8 / 1.8 → 1.1 / 1.1 ms | 3.6 / 6.7 → 21.1 / 149 ms | 184 / 862 → 24.5 / 87.9 ms | 10.8 / 55.6 → 9.1 / 47.6 ms |
| Seals, mean / longest | 0.12 / 0.13 s → 0.12 / 0.12 s | 1.1 / 1.2 s → 1.1 / 1.5 s | 9.4 / 11.4 s → 13.8 / 18.2 s | 9.8 / 10.4 s → 9.8 / 10.4 s |
| Writing | 1.9 → 1.9 M readings/s | 1.3 → 1.4 M readings/s | 1.3 → 1.1 M readings/s | 1.8 → 1.8 M readings/s |
| Bytes a reading at the end | 0.50 → 0.50 | 0.47 → 0.47 | 0.73 → 0.73 | 0.65 → 0.65 |
| Opening: to listening | 0.01 s → 0.01 s | 0.03 s → 0.03 s | 0.66 s → 0.84 s | 0.28 s → 0.27 s |
| `/wide`, 100 tags | 11.1 → 10.5 ms | 16.8 → 16.1 ms | 95.8 → 129 ms | 32.2 → 32.9 ms |
| Memory after the queries | 48 → 48 MB | 52 → 49 MB | 81 → 81 MB | 80 → 79 MB |
<!-- end -->

0.7.5 changed nothing these runs measure, and they moved within what one hosted run varies from the next; the x86_64 runner at 10^6 was slower this time (seals 13.8 s on average against 9.4 s).

## Loading history, and defining the tags through a server, 2026-12-19

Nine days of the plant profile (135 windows) loaded offline with `vajradb-cli import --dir --parallel`, then 27 windows written through the server (at its default seal interval, so no seal ran while writing), the tags defined through the server first (`DEFINE=server`). The same runners; this repository at `eb1c136`.

```sh
VAJRADB_BIN=<the release's directory> TAGS=10000 DEFINE=server HISTORY=135 TAIL=27 LAST_DAY=10000 plant/run.sh
```

| | 10^4 | 10^5 | 10^6, a seal every 30 s |
|---|---|---|---|
| Run | [50473305874](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50473305874) | [50473308489](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50473308489) | [50477360467](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50477360467) |
| Defining the tags through the server (`settings --server`) | 0.22 s | 2.4 s | 20.5 s |
| Loading 135 windows offline | 2.8 M readings/s (11.5 s) | 3.1 M readings/s (105 s) | 4.5 M readings/s (714 s) |
| Writing 27 windows through the server | 1.5 M readings/s (4.4 s) | 1.5 M readings/s (43 s) | 1.9 M readings/s (12.7 s a window) |
| Server memory while writing, mean / peak | 95 / 200 MB | 575 / 1,994 MB | 1,011 / 2,212 MB |
| Data directory at the end, and bytes a reading | 17 MB, 0.44 | 164 MB, 0.42 | 2.05 GB, 0.53 |
| Opening: to listening, memory then | 0.03 s, 40 MB | 0.10 s, 43 MB | 1.2 s, 74 MB |
| Readings checked, outside their bound | 38.4 M, 0 | 38.4 M, 0 | 38.4 M, 0 |
| Output | [history-1e4.txt](history-1e4.txt) | [history-1e5.txt](history-1e5.txt) | [history-1e6.txt](history-1e6.txt) |

At 10^6 tags the 27 windows are written one per seal of 30 s (`SEAL_EVERY=30`), as a plant sends them over hours. Written as fast as they go, with no seal between them, the run at 10^6 ([50473310951](https://github.com/vajradb/vajradb-benchmarks/actions/runs/50473310951)) ended as the server stopped after writing, before its figures were printed.
