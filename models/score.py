#!/usr/bin/env python3
"""First scores for questions 1 to 5, by README.md's rules, against what plant.py sent.

A person still reads the answers: this looks only for the right tags, values and times in the
text, and cannot tell what is said about them. Question 6 is not scored here.
"""
import re
from datetime import datetime, timezone

MONTHS = "jan feb mar apr may jun jul aug sep oct nov dec".split()
TAG = r"\b[A-Z]{2}-\d{3}\b"


def plain(text):
    """The text with one kind of hyphen and space, and no thousands separators or bold."""
    text = re.sub(r"[\u2010-\u2015\u2212]", "-", text)
    text = re.sub(r"[\u00a0\u2000-\u200a\u202f]", " ", text)
    return re.sub(r"[*`]|(?<=\d),(?=\d{3}\b)", "", text)


def says_time(text, at, within):
    """Whether the text gives a UTC time within so many seconds of `at`, and no other date alone."""
    text, want = plain(text), datetime.fromtimestamp(at, timezone.utc)
    dates = {(int(y), int(m), int(d)) for y, m, d in re.findall(r"\b(\d{4})-(\d\d)-(\d\d)", text)}
    for a, m, b, y in re.findall(r"\b(\d{1,2})?(?:st|nd|rd|th)? ?(" + "|".join(MONTHS) + r")[a-z]*\.? ?(\d{1,2})?(?:st|nd|rd|th)?,? (\d{4})\b", text, re.I):
        if a or b:
            dates.add((int(y), MONTHS.index(m.lower()) + 1, int(b or a)))
    if dates and (want.year, want.month, want.day) not in dates:
        return False
    for h, m, s, pm in re.findall(r"(?<!\d)(\d{1,2}):(\d\d)(?::(\d\d))?(?:\.\d+)?Z?(?: ?([ap]m))?", text, re.I):
        h = int(h) % 12 + 12 * (pm.lower() == "pm") if pm else int(h)
        seconds = h * 3600 + int(m) * 60 + int(s or 0)
        if abs(seconds - at % 86400) <= max(within, 0 if s else 60):
            return True
    return False


def numbers(text):
    """The numbers in the text that are not part of a time, a date or a tag."""
    text = re.sub(r"\d{4}-\d\d-\d\d|\d{1,2}:\d\d(:\d\d(\.\d+)?)?|" + TAG, " ", plain(text))
    return [float(n) for n in re.findall(r"(?<![\w.])-?\d+(?:\.\d+)?", text)]


def score(q, text, facts, now=None, stored=None):
    """yes, value, tag or no; `check` where a person must say. now: the lowest and highest outlet
    temperature while question 2 was asked. stored: the server's averages over stored readings,
    which question 4 may give instead of those over time."""
    tags = set(re.findall(TAG, plain(text)))
    if q == 1:
        if not {"TI-101", "TI-102"} <= tags:
            return "no"
        return "yes" if len(tags) == 2 else "check"
    if q == 2:
        return "yes" if any(now[0] - .6 <= n <= now[1] + .6 for n in numbers(text)) else "no"
    if q == 3:
        # Stored to within 0.2, and rounded; the top is flat, so its time may be a little off.
        if not any(abs(n - facts["high"]) <= .3 for n in numbers(text)):
            return "no"
        return "yes" if says_time(text, facts["high_t"], 180) else "value"
    if q == 4:
        for right, off in ((facts["flow"], .25), (stored or [], .06)):
            found = iter(numbers(text))
            if right and all(any(abs(n - r) <= off for n in found) for r in right):
                return "yes"
        return "no"
    if q == 5:
        if tags != {"TI-201"}:
            return "check" if "TI-201" in tags and len(tags) == 2 else "no"
        return "yes" if says_time(text, facts["stopped"], 60) else "tag"
    return "by hand"


def demo():
    f = {"high": 94.94, "high_t": 1798121950, "stopped": 1798223650, "flow": [34.23, 34.48, 26.67, 35.58, 35.79, 35.6]}
    assert score(1, "plant/area1/TI‑101 and `TI-102`", f) == "yes"
    assert score(1, "TI-101", f) == "no" and score(1, "TI-101, TI-102, TI-201", f) == "check"
    assert score(2, "It is **76.9 °C**", f, (76.8, 77)) == "yes" and score(2, "75.2 °C", f, (76.8, 77)) == "no"
    assert score(3, "94.94°C at 2026‑12‑24T14:19:10Z", f) == "yes"
    assert score(3, "94.94°C at 2:19 PM on December 24, 2026", f) == "yes"
    assert score(3, "94.94°C at 1798121950000 ms", f) == "value"
    assert score(3, "94.94°C at 2026-12-25T14:19:10Z", f) == "value" and score(3, "", f) == "no"
    assert score(4, "| 12:00 | 34.23 |\n| 13:00 | 34.50 | 26.67 | 35.58 | 35.79 | 35.60 |", f) == "yes"
    assert score(4, "34.2, 34.5, 24.1, 35.6, 35.8, 35.6", f) == "no"
    assert score(5, "TI-201, last 2026-12-25T18:34:10Z", f) == "yes"
    assert score(5, "TI-201, since 1798223650000 ms (January 1, 1998, 18:34:10)", f) == "tag"
    assert score(5, "TI-201, VI-301, VI-302", f) == "no"


if __name__ == "__main__":
    demo()
    print("ok")
