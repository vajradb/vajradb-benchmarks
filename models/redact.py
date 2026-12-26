#!/usr/bin/env python3
"""Keeps tags' settings, which models like to repeat, out of the answers a run saves.

  redact.py < TEXT    the text, with each sentence or table cell on settings left out
"""
import re, sys

MARK = "[left out]"
SETTINGS = re.compile(r"""codec|swinging\W*door|swinging_door|dead\W?band|loss\W?less|compression|max[\W_]*gap
    |error\W+(bound|band|limit)|(?<!standard\ )\bdeviation|\bdev\b|\bstep\b\W*(size|of|is)?\W*\d*\.\d""", re.I | re.X)


def denied(pieces):
    """The numbers of the pieces of text that name a setting."""
    return {i for i, p in enumerate(pieces) if SETTINGS.search(p)}


def redact(text):
    pieces, rows = [], []           # rows: for each line, how its pieces go together
    for line in text.split("\n"):
        table = line.lstrip("> ").startswith("|")
        parts = re.split(r"(\|)" if table else r"((?<=[.!?;])\s+)", line)
        rows.append((table, len(pieces), len(parts)))
        pieces += parts
    hits, out, columns = denied(pieces), [], None
    for table, first, n in rows:
        parts, hit = pieces[first:first + n], [i in hits for i in range(first, first + n)]
        if table and columns is None:       # a table's head: a column named for a setting goes
            columns = hit
        elif not table:
            columns = None
        for i in range(n):
            rule = re.fullmatch(r"[\s:-]*", parts[i])
            if hit[i] or (table and i < len(columns) and columns[i] and not rule):
                lead = re.match(r"[\s>]*", parts[i]).group()
                parts[i] = f"{lead}{MARK}{' ' if table else ''}"
        out.append("".join(parts))
    text = "\n".join(out)
    # A name may span what was split: then the whole line goes.
    lines = text.split("\n")
    for i in denied(lines):
        lines[i] = re.match(r"[\s>]*", lines[i]).group() + MARK
    return re.sub(re.escape(MARK) + r"(\s+" + re.escape(MARK) + ")+", MARK, "\n".join(lines))


if __name__ == "__main__":
    sys.stdout.write(redact(sys.stdin.read()))
