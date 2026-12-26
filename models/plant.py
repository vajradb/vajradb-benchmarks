#!/usr/bin/env python3
"""Loads the made-up plant into a running VajraDB server, then keeps its readings coming.

  plant.py URL ADMIN_TOKEN_FILE FACTS_FILE

68 tags: eight in areas 1 and 2 with a week of readings, one every 10 s, and 60 pump vibrations
with a current value only. The cooling water to reactor R-1 fails at 14:00 UTC yesterday, is at
its lowest at 14:20 and is back by about 15:00; the outlet temperature and the pressure rise
with it. TI-201 stopped updating three hours before the load.

Once the week is loaded it writes FACTS_FILE, what the readings it sent hold: the failure's day and
time, when TI-201 stopped, that day's highest outlet temperature and the cooling water's average
for each hour from 12:00 to 18:00. Then it goes on until it is killed: a reading of each live tag
every 10 s, of each pump every 15 minutes. SSL_CERT_FILE names the server's CA, if
a private one signed its certificate.
"""
import json, math, os, random, sys, time, urllib.request
from datetime import datetime, timezone

STOPPED = "plant/area2/TI-201"
g = random.gauss


def tags(fail):
    """Each tag's description, unit, bound and value at a time, for a failure at `fail`."""
    def bump(t, a):
        x = (t - fail) / 60
        return a * math.exp(-((x - 20) / 12) ** 2) if -30 < x < 80 else 0
    return {
        "plant/area1/TI-101": ("Reactor R-1 inlet temperature", "degC", 0.2, lambda t: 62 + 1.5 * math.sin(t / 9000) + g(0, .1)),
        "plant/area1/TI-102": ("Reactor R-1 outlet temperature", "degC", 0.2, lambda t: 78 + 1.2 * math.sin(t / 8000) + g(0, .1) + bump(t, 17)),
        "plant/area1/PI-101": ("Reactor R-1 pressure", "bar", 0.02, lambda t: 4.2 + .1 * math.sin(t / 7000) + g(0, .01) + bump(t, .6)),
        "plant/area1/FI-101": ("Cooling water flow to R-1 jacket", "m3/h", 0.2, lambda t: 35 + .8 * math.sin(t / 5000) + g(0, .1) - bump(t, 24)),
        "plant/area1/FI-102": ("Feed flow to R-1", "m3/h", 0.1, lambda t: 12 + .3 * math.sin(t / 4000) + g(0, .05)),
        STOPPED: ("Storage tank T-2 temperature", "degC", 0.2, lambda t: 24 + 3 * math.sin(2 * math.pi * t / 86400) + g(0, .1)),
        "plant/area2/LI-201": ("Storage tank T-2 level", "%", 0.2, lambda t: 55 + 20 * math.sin(t / 40000) + g(0, .1)),
        "plant/area2/FI-201": ("Transfer flow out of T-2", "m3/h", 0.1, lambda t: 8 + g(0, .05)),
    }


PUMPS = [(f"plant/area{3 + i % 4}/VI-{300 + i}", f"Pump P-{300 + i} vibration") for i in range(1, 61)]


def main():
    base, token, facts = sys.argv[1], open(sys.argv[2]).read().strip(), sys.argv[3]

    def call(method, path, body):
        r = urllib.request.Request(base + path, json.dumps(body).encode(), method=method, headers={
            "Content-Type": "application/json", "Authorization": "Bearer " + token})
        urllib.request.urlopen(r, timeout=60).read()

    def pumps(t):
        call("POST", "/readings", [{"tag": n, "t": t * 1000, "v": round(2 + g(0, .3), 2)} for n, _ in PUMPS])

    random.seed(1)
    now = int(time.time()) // 10 * 10
    fail = now // 86400 * 86400 - 86400 + 14 * 3600
    plant = tags(fail)
    bound = {"codec": "swinging_door", "step": 0.01}
    call("PUT", "/tags", [{"tag": n, **bound, "dev": dev, "description": d, "unit": u, "stale_after": 600000}
                          for n, (d, u, dev, _) in plant.items()]
         + [{"tag": n, **bound, "dev": 0.1, "description": d, "unit": "mm/s", "stale_after": 7200000} for n, d in PUMPS])
    pumps(now)
    sent = {}
    for n, (_, _, _, value) in plant.items():
        end = now - 3 * 3600 if n == STOPPED else now
        sent[n] = week = [(t, round(value(t), 3)) for t in range(now - 7 * 86400, end + 1, 10)]
        for i in range(0, len(week), 10000):
            call("POST", "/readings", [{"tag": n, "t": t * 1000, "v": v} for t, v in week[i:i + 10000]])
    utc = lambda t: datetime.fromtimestamp(t, timezone.utc)
    with open(facts + ".new", "w") as f:
        day = fail - 14 * 3600
        high, at = max((v, -t) for t, v in sent["plant/area1/TI-102"] if day <= t < day + 86400)
        hours = [[v for t, v in sent["plant/area1/FI-101"] if 0 <= t - day - h * 3600 < 3600] for h in range(12, 18)]
        json.dump({"day": f"{utc(fail):%F}", "fail": fail, "stopped": now - 3 * 3600, "high": high, "high_t": -at,
                   "flow": [round(sum(h) / len(h), 3) for h in hours]}, f)
    os.rename(facts + ".new", facts)

    pumped = now
    while True:
        t = int(time.time())
        call("POST", "/readings", [{"tag": n, "t": t * 1000, "v": round(value(t), 3)}
                                   for n, (_, _, _, value) in plant.items() if n != STOPPED])
        if t - pumped >= 900:
            pumps(t)
            pumped = t
        time.sleep(10)


if __name__ == "__main__":
    main()
