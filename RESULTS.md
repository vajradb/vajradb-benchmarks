# Results

Every figure here, but for the [local AI models](#local-ai-models), comes from a run of this repository's benchmark with a published VajraDB release, and can be repeated with the settings given: the run's link, or the output kept in `results/`, has its whole output. Figures are taken from outside, as any user could: wall time, the server's resident memory (`VmRSS`), the data directory's size (`du`), the HTTP API and the server's documented `/metrics`.

Each release has a page in `results/<release>/` with its runs' tables, their whole output, and its change from the release before, run with the same settings on the same kind of machine. [results/trends.md](results/trends.md) has each kind of run release by release. The tables are generated from the outputs by `results/tables.py`.

## Releases

<!-- releases -->
- [0.12.0](results/0.12.0/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags.
- [0.11.0](results/0.11.0/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags.
- [0.10.3](results/0.10.3/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags, a month of 10^6 tags on a rented server.
- [0.9.0](results/0.9.0/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags, a month of 10^6 tags on a rented server.
- [0.8.0](results/0.8.0/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags.
- [0.7.9](results/0.7.9/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags.
- [0.7.8](results/0.7.8/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags.
- [0.7.7](results/0.7.7/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags.
- [0.7.6](results/0.7.6/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags.
- [0.7.5](results/0.7.5/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags, a week of 10^7 tags on a rented server.
- [0.7.4](results/0.7.4/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags, a week of 10^6 tags, a week of 10^6 tags on a rented server.
- [0.7.3](results/0.7.3/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags, a week of 10^6 tags.
- [0.7.2](results/0.7.2/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags, a week of 10^6 tags.
- [0.7.1](results/0.7.1/README.md): hosted runs of 64 seals at 10^4 to 10^6 tags.
<!-- end -->

## Local AI models

Which models that run on your own computer can answer questions from VajraDB through its MCP tools: six questions each, scored by a person, by the rules in [models/README.md](models/README.md#scoring). The runs of 2026-12-24 and 2026-12-25 used development builds of the server, named on their pages; that of 2026-12-26 used the 0.12.0 release.

- [2026-12-26](results/models/2026-12-26/README.md): Qwen 3.5 4B and 9B and gpt-oss 20B, in goose and opencode, against the 0.12.0 release on a rented server, with every answer.
- [2026-12-25](results/models/2026-12-25/README.md): Qwen 3.5 4B and 9B and gpt-oss 20B, in goose and opencode, with every answer.
- [2026-12-24](results/models/2026-12-24/README.md): the same and Granite 4 micro and Nemotron 3.5 Lightning 30B, the scores only.

## Machines

Every machine a published run used, as recorded at the time (`lscpu`, `free`, `df`, `lsblk`, `uname -r`, `/etc/os-release`). Each release's page names its machine.

| | This project's machine | Hetzner Cloud `ccx33` | Hetzner Cloud `ccx43` | GitHub-hosted `ubuntu-24.04` | GitHub-hosted `ubuntu-24.04-arm` |
|---|---|---|---|---|---|
| Runs | the weeks of 10^6 tags on 0.7.2 to 0.7.4; disk per tag on 0.7.6 and 0.7.7 | the week of 10^6 tags on 0.7.4 | the week of 10^7 tags on 0.7.5 | the hosted runs of every release | the hosted ARM runs of every release |
| Where | a workstation (not shared with other jobs) | Hillsboro, rented by the hour | Hillsboro, rented by the hour | GitHub Actions, a shared host | GitHub Actions, a shared host |
| CPU | Intel Core Ultra 9 275HX: 24 cores, 1 thread each, up to 4.6 GHz, 36 MiB L3 | AMD EPYC-Milan under KVM: 8 vCPUs (4 cores × 2 threads), 2.0 GHz, 32 MiB L3, dedicated | AMD EPYC-Milan under KVM: 16 vCPUs (8 cores × 2 threads), 2.0 GHz, 32 MiB L3, dedicated | 4 vCPUs, model not logged | 4 vCPUs (GitHub's figure), model not logged |
| Memory | 64 GB (62 GB usable) | 32 GB (30 GB usable), no swap | 64 GB (61.3 GB usable), no swap | 16 GB (15.3 GB usable), 3 GB swap | 16 GB (GitHub's figure); runs capped at 8 GB with `memory: 8g` |
| Data directory | tmpfs (in memory, 32 GB), so disk speed plays no part | the server's own SSD: a 229 GB virtual disk, ext4 | the server's own SSD: a 343 GB virtual disk, ext4 | the runner's disk, 145 GB (88 GB free) | the runner's disk |
| OS, kernel | Fedora 45, 7.3.9 | Ubuntu 24.04.5, 6.8.0-155 | Ubuntu 24.04.5, 6.8.0-155 | Ubuntu 24.04, 7.0.0 (`-aws`) | Ubuntu 24.04 |
| Cost | — | $0.266 an hour | $0.528 an hour | none (a public repository) | none (a public repository) |

The weeks of 10^6 tags on this project's machine kept the data directory in memory; [0.7.4's week on the `ccx33`](results/0.7.4/README.md#the-same-week-on-a-rented-server-2026-12-18) is the same week on an SSD.
