#!/usr/bin/env python3
"""Rewrites the generated tables in the results pages from the runs' outputs.

Each release has a folder, results/<release>/, holding each run's whole output (hosted-1e4-64.txt,
hosted-1e5-64.txt, hosted-1e6-64.txt, hosted-1e5-arm-8g-64.txt, hosted-1e6-arm-8g-64.txt from the hosted runs; week-1e6.txt
from a week; week-1e6-ccx33.txt and week-1e7-ccx43.txt from a week on a rented server, month-1e6-ccx33.txt
from a month on one) and a README.md written by hand
around generated blocks. A block starts with one of
these lines and runs to <!-- end -->, and is replaced on each run:

  <!-- table hosted 0.7.3 -->           a release's hosted runs
  <!-- table week-1e6 0.7.3 -->         a week's run
  <!-- change hosted 0.7.2 0.7.3 -->    the change from one release to the next
  <!-- change week-1e6 0.7.2 0.7.3 -->
  <!-- trends -->                       results/trends.md: a row per release, a table per run
  <!-- releases -->                     RESULTS.md: a line per release

Run it from anywhere: python3 results/tables.py. It reads only the files beside it.
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
HOSTED = [('1e4', '10^4'), ('1e5', '10^5'), ('1e6', '10^6, x86_64'), ('1e5-arm-8g', '10^5, ARM, 8 GB cap'), ('1e6-arm-8g', '10^6, ARM, 8 GB cap')]
RUNS = [(f'hosted-{c}-64', f'Hosted, {n}, 64 seals') for c, n in HOSTED] + [('week-1e6', 'A week of 10^6 tags, one 24-core machine, tmpfs'),
                                                                         ('week-1e6-ccx33', 'A week of 10^6 tags, a rented 8-vCPU server, SSD'),
                                                                         ('week-1e7-ccx43', 'A week of 10^7 tags, a rented 16-vCPU server, SSD'),
                                                                         ('month-1e6-ccx33', 'A month of 10^6 tags, a rented 8-vCPU server, SSD')]


def tags(kind):
    return '10^' + re.search(r'(?:week|month)-1e(\d+)', kind).group(1)


def period(kind):
    return kind.split('-')[0]


def key(v):
    return tuple(int(x) for x in v.split('.'))


def releases():
    return sorted((d for d in os.listdir(HERE) if re.fullmatch(r'\d+\.\d+\.\d+', d)), key=key)


def parse(release, run):
    path = os.path.join(HERE, release, run + '.txt')
    if not os.path.exists(path):
        return None
    t = open(path).read()

    def g(p, conv=float, need=True):
        m = re.search(p, t)
        if not m and not need:
            return (None,)
        if not m:
            sys.exit(f'{path}: no line matching {p!r}')
        return tuple(conv(x) for x in m.groups())
    d = {}
    d['windows'], = g(r'through the server, (\d+) windows', int)
    d['define'], = g(r'define: ([\d.]+) s')
    d['window'], d['rate'] = g(r'writing: ([\d.]+) s a window on average, (\d+) readings a second')
    d['cores'], = g(r'server CPU while writing: ([\d.]+) cores')
    d['waited'] = g(r'waited past their interval for a seal: (\d+) of \d+(?:, the longest ([\d.]+) s more)?',
                    lambda x: float(x) if x else None)
    d['mean'], d['peak'] = g(r'memory while writing: mean (\d+) MB, peak (\d+) MB', int)
    d['smean'], d['slong'], d['sover'] = g(r'seals: \d+, ([\d.]+) s on average, the longest ([\d.]+) s, (\d+) longer')
    d['lat'] = g(r'all: \d+ writes, median ([\d.]+) ms, 99th percentile ([\d.]+) ms, worst ([\d.]+) ms')
    d['slat'] = g(r'while a seal ran: \d+ writes, median ([\d.]+) ms, 99th percentile ([\d.]+) ms, worst ([\d.]+) ms')
    d['bytes'], d['bpr'] = g(r'disk: directory (\d+) bytes .*, ([\d.]+) bytes a reading')
    d['open'], d['openmb'] = g(r'opening: ([\d.]+) s to listening, memory then (\d+) MB')
    d['openmb'] = int(d['openmb'])
    d['q'] = {k.strip(): float(v) for k, v in re.findall(r'\n  (/[^\n]*?)\s+median\s+([\d.]+) ms', t)}
    # A run stopped before its queries has none of the lines from here on.
    d['after'], = g(r'memory after the queries: (\d+) MB', int, need=False)
    d['after3'], = g(r'memory 3 s after the queries: (\d+) MB', int, need=False)
    checked = re.findall(r'checked \d+ tags, (\d+) readings .*: (\d+) outside', t)
    d['checked'] = sum(int(r) for r, _ in checked)
    d['outside'] = sum(int(o) for _, o in checked)
    # Runs before the totals line was added have none: their tables leave the row out.
    m = re.search(r'totals: (\d+) readings written, (\d+) points stored', t)
    d['readings'], d['points'] = (int(m[1]), int(m[2])) if m else (None, None)
    d['steps'] = re.findall(r'\n  \d+ windows: memory (\d+) MB \(peak so far (\d+) MB\)', t)
    return d


def ms(x):
    return f'{x:,.0f}' if x >= 100 else f'{x:.1f}'


def s(x):
    return f'{x:.2f} s' if x < 1 else f'{x:.1f} s'


def lat(t):
    return ' / '.join(ms(x) for x in t) + ' ms'


def q(d, *names):
    if not all(n in d['q'] for n in names):
        return '—'
    return ' / '.join(ms(d['q'][n]) for n in names) + ' ms'


def rows(D, windows):
    return [
        ('Defining the tags (`settings --dir`)', lambda d: s(d['define'])),
        ('Writing through the server', lambda d: f"{d['rate'] / 1e6:.1f} M readings/s ({d['window']:.1f} s a window), {d['cores']:.1f} cores"),
        ('Windows that waited past their interval for a seal', lambda d: f"{int(d['waited'][0])} of {d['windows']:,}" + (f", the longest {d['waited'][1]:.1f} s more" if d['waited'][1] else '')),
        ('Server memory while writing, mean / peak', lambda d: f"{d['mean']:,} / {d['peak']:,} MB"),
        ('Seals, mean / longest (`vajradb_seal_duration_seconds`)', lambda d: f"{s(d['smean'])[:-2]} / {s(d['slong'])}, {int(d['sover']) or 'none'} longer than the interval"),
        ('Write latency, median / 99th percentile / worst', lambda d: lat(d['lat'])),
        ('… of those sent while a seal ran', lambda d: lat(d['slat'])),
        ('Data directory at the end, and bytes a reading', lambda d: (f"{d['bytes'] / 1e9:.2f} GB" if d['bytes'] >= 1e9 else f"{d['bytes'] / 1e6:,.0f} MB") + f", {d['bpr']:.2f}"),
        ('Opening: to listening, memory then', lambda d: f"{s(d['open'])}, {d['openmb']} MB"),
        ('`/browse`, the root / a unit', lambda d: q(d, '/browse, the root', '/browse, a unit')),
        ('`/tags?search=`, 1 tag in 10^4 / none', lambda d: q(d, '/tags?search= 1 in 10^4', '/tags?search= none')),
        (f"`/recorded` / `/interpolated`, tag 0's {windows} windows", lambda d: q(d, '/recorded', '/interpolated')),
        ('`/wide`, 100 tags', lambda d: q(d, '/wide, 100 tags')),
        ('A year of a one-second tag: `/plot` / `/time-weighted` / `/stats`', lambda d: q(d, '/plot', '/time-weighted', '/stats')),
        ('Memory after the queries', lambda d: (f"{d['after']} MB" if d['after'] else '—') + (f", {d['after3']} MB 3 s later" if d['after3'] else '')),
        ('Readings checked, outside their bound', lambda d: f"{d['checked'] / 1e6:.1f} M, {d['outside']}" if d['checked'] else '—'),
    ] + ([('Readings written / points stored, readings a point', lambda d: f"{d['readings']:,} / {d['points']:,}, {d['readings'] / d['points']:.1f}" if d['points'] else '—')]
         if any(d['points'] for d in D) else [])


def grid(head, D, R):
    L = ['| ' + ' | '.join(head) + ' |', '|' + '---|' * len(head)]
    L += [f'| {name} | ' + ' | '.join(f(d) for d in D) + ' |' for name, f in R]
    return L


def table(kind, release):
    if kind == 'hosted':
        # Releases before a run was added have no file for it: their table leaves its column out.
        cols = [(parse(release, f'hosted-{c}-64'), n) for c, n in HOSTED]
        cols = [(d, n) for d, n in cols if d]
        D = [d for d, _ in cols]
        return grid([''] + [n for _, n in cols], D, rows(D, D[0]['windows']))
    d = parse(release, kind)
    L = grid(['', f'{tags(kind)}, a {period(kind)}'], [d], rows([d], f"{d['windows']:,}"))
    steps = ', '.join(f'{int(m):,} ({int(p):,})' for m, p in d['steps'])
    return L + ['', f'Server memory over the run, every 64 windows (MB; peak so far in brackets): {steps}.']


def pct(a, b):
    return f'{(b - a) / a * 100:+.0f}%'


CHANGE = [
    ('Memory while writing, mean', lambda a, b: f"{a['mean']:,} → {b['mean']:,} MB ({pct(a['mean'], b['mean'])})"),
    ('Memory while writing, peak', lambda a, b: f"{a['peak']:,} → {b['peak']:,} MB ({pct(a['peak'], b['peak'])})"),
    ('Write latency, 99th percentile / worst', lambda a, b: f"{ms(a['lat'][1])} / {ms(a['lat'][2])} → {ms(b['lat'][1])} / {ms(b['lat'][2])} ms"),
    ('While a seal ran, 99th percentile / worst', lambda a, b: f"{ms(a['slat'][1])} / {ms(a['slat'][2])} → {ms(b['slat'][1])} / {ms(b['slat'][2])} ms"),
    ('Seals, mean / longest', lambda a, b: f"{s(a['smean'])[:-2]} / {s(a['slong'])} → {s(b['smean'])[:-2]} / {s(b['slong'])}"),
    ('Writing', lambda a, b: f"{a['rate'] / 1e6:.1f} → {b['rate'] / 1e6:.1f} M readings/s"),
    ('Bytes a reading at the end', lambda a, b: f"{a['bpr']:.2f} → {b['bpr']:.2f}"),
    ('Opening: to listening', lambda a, b: f"{s(a['open'])} → {s(b['open'])}"),
    ('`/wide`, 100 tags', lambda a, b: f"{q(a, '/wide, 100 tags')[:-3]} → {q(b, '/wide, 100 tags')}" if '/wide, 100 tags' in b['q'] else '—'),
    ('Memory after the queries', lambda a, b: f"{a['after']:,} → {b['after']:,} MB" if b['after'] else '—'),
]


def change(kind, old, new):
    runs = [(f'hosted-{c}-64', n) for c, n in HOSTED] if kind == 'hosted' else [(kind, f'a {period(kind)} of {tags(kind)} tags')]
    # A run the older release did not have is left out of its change.
    runs = [(r, n) for r, n in runs if parse(old, r) and parse(new, r)]
    A = [parse(old, r) for r, _ in runs]
    B = [parse(new, r) for r, _ in runs]
    L = ['| ' + ' | '.join([f'{old} → {new}'] + [n for _, n in runs]) + ' |', '|' + '---|' * (len(runs) + 1)]
    return L + [f'| {name} | ' + ' | '.join(f(a, b) for a, b in zip(A, B)) + ' |' for name, f in CHANGE]


TREND = [
    ('Memory, mean / peak', lambda d: f"{d['mean']:,} / {d['peak']:,} MB"),
    ('Writes, 99th percentile / worst', lambda d: f"{ms(d['lat'][1])} / {ms(d['lat'][2])} ms"),
    ('During a seal, 99th percentile / worst', lambda d: f"{ms(d['slat'][1])} / {ms(d['slat'][2])} ms"),
    ('Seals, mean', lambda d: s(d['smean'])),
    ('Writing', lambda d: f"{d['rate'] / 1e6:.1f} M readings/s"),
    ('Bytes a reading', lambda d: f"{d['bpr']:.2f}"),
    ('Opening', lambda d: s(d['open'])),
    ('`/wide`', lambda d: q(d, '/wide, 100 tags')),
]


def trends():
    L = []
    for run, title in RUNS:
        have = [(r, parse(r, run)) for r in releases()]
        have = [(r, d) for r, d in have if d]
        if not have:
            continue
        L += [f'## {title}', '', '| Release | ' + ' | '.join(n for n, _ in TREND) + ' |', '|' + '---|' * (len(TREND) + 1)]
        L += [f'| [{r}]({r}/README.md) | ' + ' | '.join(f(d) for _, f in TREND) + ' |' for r, d in reversed(have)]
        L.append('')
    return L[:-1]


def release_lines():
    L = []
    for r in reversed(releases()):
        page = open(os.path.join(HERE, r, 'README.md')).read()
        title = re.search(r'^# (.*)', page, re.M).group(1)
        has = lambda run: os.path.exists(os.path.join(HERE, r, run + '.txt'))
        runs = (['hosted runs of 64 seals at 10^4 to 10^6 tags'] if has('hosted-1e6-64') else []) + \
            (['a week of 10^6 tags'] if has('week-1e6') else []) + \
            (['a week of 10^6 tags on a rented server'] if has('week-1e6-ccx33') else []) + \
            (['a week of 10^7 tags on a rented server'] if has('week-1e7-ccx43') else []) + \
            (['a month of 10^6 tags on a rented server'] if has('month-1e6-ccx33') else [])
        L.append(f'- [{title}](results/{r}/README.md): ' + ', '.join(runs) + '.')
    return L


def fill(path):
    text = open(path).read()

    def block(m):
        args = m.group(1).split()
        body = {'table': lambda: table(*args[1:]), 'change': lambda: change(*args[1:]),
                'trends': trends, 'releases': release_lines}[args[0]]()
        return f'<!-- {m.group(1)} -->\n' + '\n'.join(body) + '\n<!-- end -->'
    new = re.sub(r'<!-- ((?:table|change|trends|releases)[^>]*?) -->\n.*?<!-- end -->', block, text, flags=re.S)
    if new != text:
        open(path, 'w').write(new)
        print('updated', os.path.relpath(path, ROOT))


for r in releases():
    fill(os.path.join(HERE, r, 'README.md'))
fill(os.path.join(HERE, 'trends.md'))
fill(os.path.join(ROOT, 'RESULTS.md'))
