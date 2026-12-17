# The plant profile

The readings a plant's historian receives after its sources' exception reporting: on average **0.04 readings per tag per second**, and **0.3 per second** in bursts. Those are the rates of a production server of a million tags, published by Canary Labs ([2017](https://blog.canarylabs.com/2017/11/17/one-million-tags-on-a-single-server)): 40,000 to 44,000 values a second on average over seven days, with peaks above 300,000.

This page defines every reading exactly, from a seed, so that anyone can produce the same readings and check what a server answers. `plant` (in this folder) is the definition run as code; where they disagree, it is a bug in one of them. Everything is integer arithmetic on unsigned 64-bit numbers (wrapping where noted), so every machine gives the same readings. Times are in milliseconds.

## Parameters

| | Default | |
|---|---|---|
| seed `S` | 1 | Chooses the phases and the noise |
| tags `N` | 1,000 | Tags `0` to `N - 1` |
| windows | `0` to `144` | Which windows of 600 s to produce (144 is a day) |
| origin `O` | 0 | Time of the start of window 0 |

## Tags

- Tag `i` is named `plant/aAAA/uUU/tTT`, with `AAA = i / 10000` (three digits), `UU = (i / 100) mod 100` and `TT = i mod 100` (two digits each): 100 tags to a unit, 100 units to an area. Tag 1,234,567 is `plant/a123/u45/t67`.
- **One tag in five is lossless**: tag `i` is lossless when `i mod 5 = 4`, and stores every reading exactly.
- **The others are bounded**, `swinging_door`, with the `dev` and `step` that `vajradb-cli suggest` proposes from a day of tag 0's readings (`plant series --tag 0 --to 144`). For seed 1 that is `dev` 0.2 and `step` 0.01; `run.sh` asks `suggest` each time rather than assuming it. Every reading of a bounded tag must be answered within `dev`.

## Readings

`mix` is SplitMix64's finaliser, with wrapping arithmetic:

```text
mix(x):  z = x + 0x9E3779B97F4A7C15
         z = (z xor (z >> 30)) * 0xBF58476D1CE4E5B9
         z = (z xor (z >> 27)) * 0x94D049BB133111EB
         return z xor (z >> 31)
```

Tag `i`'s key is `k = mix(mix(S) xor i)`.

**When.** Time is cut into windows of 600,000 ms; window `r` starts at `u = r × 600000` after the origin. In window `r`, tag `i` sends

- `c = 180` readings if `(i + r) mod 27 = 0` (a burst: 0.3 a second), else `c = 18` (0.03 a second),

so each tag bursts for ten minutes every four and a half hours, the bursts rotate across tags so that every window holds about the same number of readings, and over any 27 windows each tag sends 648, **24 a window, 0.04 a second**. The readings are `p = 600000 / c` apart (integer division: 3,333 or 33,333 ms), from a phase `φ = k mod p`: reading `n` (from 0 to `c - 1`) is at

```text
u = r × 600000 + φ + n × p        time t = O + u
```

**What.** The value at `u`, in hundredths:

```text
level = 100 × (i mod 100)                       0.00 to 99.00
P     = 3600000 × (1 + i mod 8)                 a period of 1 to 8 hours
x     = (u + k mod P) mod P
h     = P / 2
y     = x mod h
arc   = (2000 × y × (h - y)) / (h × h)          0 to 500, integer division
wave  = arc if x < h, else -arc                 parabolic arcs, amplitude 5.00
noise = (mix(k xor u) mod 21) - 10              -0.10 to 0.10, uniform
value = level + wave + noise
```

written as a decimal with two places (`-0.20`, `47.05`). The wave is a curve, like a sine, so a line through the readings bends away within minutes, and the noise is what `suggest` measures: its standard deviation is 0.061. Every reading's quality is 0 (Good).

**Examples**, seed 1, origin 0: tag 0 bursts in window 0, and its first readings are `2669, -0.20`, `6002, -0.25`, `9335, -0.26`; tag 1's first is `27880, 3.78`. `cargo test` checks these.

## Profiles

`--profile` changes only how many readings a tag sends in a window and which tags are lossless; the times follow the same rule, `p = 600000 / c` apart from `φ = k mod p`, and the values the same formula.

| Profile | Readings `c` of tag `i` in window `r` | Lossless | Names |
|---|---|---|---|
| `plant` (the default) | 180 if `(i + r) mod 27 = 0`, else 18 | `i mod 5 = 4` | `plant/aAAA/uUU/tTT` |
| `one` | 1 | none | `plant/aAAA/uUU/tTT` |
| `second` | 600: a reading a second | none | `second/aAAA/uUU/tTT` |

`one` is a reading a tag a window, at `u = r × 600000 + k mod 600000`: the least a tag can send in a seal of 600 s. `second` is a one-second tag, as a temperature read every second; `run.sh` loads a year of one such tag (52,560 windows, 31.5 million readings) beside the plant's, so that its `/plot`, `/time-weighted` and `/stats` are timed over a year. Its tags' names keep them apart from the plant's in one data directory. Every bounded tag takes the bound `suggest` proposes from tag 0's day of the plant profile.

## How many

`N` tags over `W` windows, `W` a multiple of 27, send `24 × N × W` readings.

| | Tags | Windows | Readings |
|---|---|---|---|
| The default | 1,000 | 144 (a day) | about 3.5 million |
| A day at 10^5 tags | 100,000 | 135 | 324 million |
| Twenty trillion | 10,000,000 | 83,349 (579 days, about 1.6 years) | 2.0004 × 10^13 |

## Output

`plant readings` writes CSV as `vajradb-cli export` writes it, which `vajradb-cli import` reads back: a header `tag,t_ms,value,quality`, then a reading per line. The order does not change the readings: `--chunk W` windows at a time (default 144), and in each chunk tag after tag, each tag's readings in time order; `--part K/M` keeps the tags with `i mod M = K`, so that `M` generators feed `M` files with no tag in two of them. `plant series --tag I` writes one tag's `t,value` lines, as `suggest` and `bench` read them.

## Checking

`plant check` regenerates each tag's readings and asks the server for the tag's stored points over them (`GET /recorded`, in pages, from before the first reading to after the last), then reads each reading's time between the stored points as VajraDB's user guide defines it: linearly between the two either side, or the point itself at its own time. A lossless tag must give back every reading exactly; a bounded tag every reading within `dev`, with a margin of 10^-9 of the value for the floating point of the line between points. A reading outside, or with no stored point either side of it, is counted and reported with its tag; the check fails if there is any. `--sample K` checks `K` tags spread across the tag numbers and through the five kinds of tag (one lossless); `--part K/M` splits the tags among `M` checkers.
