#!/usr/bin/env python3
"""Asks one model the questions of questions.txt through one client, and records its answers.

  ask.py CLIENT MODEL NAME [QUESTION...]     CLIENT is goose or opencode; MODEL the name the
                                             answers are filed under, NAME Ollama's

run.sh calls it, with everything it needs in the environment. Each question is a new session,
stopped after LIMIT seconds. For each it appends to answers.md the time it took, every tool the
model called and its last text, beside the right answer and a first score (score.py). redact.py
leaves tags' settings out.
"""
import json, os, re, subprocess, sys, time, urllib.parse, urllib.request
from datetime import datetime, timezone

import plant
from redact import MARK, denied, redact
from score import score

HERE = os.path.dirname(os.path.abspath(__file__))


def utc(t):
    return f"{datetime.fromtimestamp(t, timezone.utc):%FT%TZ}"


def get(path, **args):
    r = urllib.request.Request(os.environ["VAJRADB_URL"] + path + "?" + urllib.parse.urlencode(args),
                               headers={"Authorization": "Bearer " + os.environ["VAJRADB_TOKEN"]})
    return json.load(urllib.request.urlopen(r, timeout=60))


def outlet(facts, t):
    """The outlet temperature plant.py sends at time t, without its noise."""
    value = plant.tags(facts["fail"])["plant/area1/TI-102"][3]
    return sum(value(t) for _ in range(400)) / 400


def right(q, facts, now):
    """The right answer to question q, from what plant.py sent."""
    return {
        1: "plant/area1/TI-101 and plant/area1/TI-102",
        2: f"{now[0]:.1f} to {now[1]:.1f} degC while it was asked (plant/area1/TI-102)",
        3: f"{facts['high']:.2f} degC at {utc(facts['high_t'])}",
        4: ", ".join(f"{v:.2f}" for v in facts["flow"]) + " m3/h",
        5: f"plant/area2/TI-201 only, since {utc(facts['stopped'])}",
    }.get(q, "the cooling water flow, plant/area1/FI-101, dropped")


def stored_flow(facts):
    """The cooling water's hourly averages over the readings stored, which `stats` answers too."""
    noon = (facts["fail"] - 2 * 3600) * 1000
    return [r["event_average"] for r in get("/stats", tag="plant/area1/FI-101", start=noon, end=noon + 6 * 3600000, interval=3600000)[:6]]


def parse(client, out):
    """The tools a client's JSON output says the model called, and the model's last text."""
    calls, text = [], ""
    if client == "goose":
        for m in json.loads(out[out.index("{"):])["messages"]:
            for c in m["content"]:
                if c["type"] == "toolRequest":
                    v = c["toolCall"].get("value", {})
                    calls.append([v.get("name"), v.get("arguments")])
                elif c["type"] == "text" and m["role"] == "assistant":
                    text = c["text"]
    else:
        for line in out.splitlines():
            try:
                e = json.loads(line)
            except ValueError:
                continue
            part = e.get("part", {})
            if e.get("type") == "tool_use":
                calls.append([part["tool"], part["state"].get("input")])
            elif e.get("type") == "text":
                text = part.get("text") or text
    return calls, text


def render(client, model, q, seconds, timeout, calls, text, answer, first):
    """One answer as Markdown."""
    s = f"## {model}, {client}, question {q}: {seconds} s{', stopped at the limit' if timeout else ''}\n\n"
    s += f"Right answer: {answer}\n\nFirst score: {first}\n\n"
    if calls:
        lines = [f"{re.sub('^vajradb_+', '', n or '?')} {json.dumps(a, ensure_ascii=False)}" for n, a in calls]
        hits = denied(lines)
        s += "```text\n" + "".join((MARK if i in hits else l) + "\n" for i, l in enumerate(lines)) + "```\n\n"
    # Quoted, so that a model's own headings and tables stay inside its answer.
    return s + "\n".join(("> " + l).rstrip() for l in (redact(text.strip()) or "(no answer)").splitlines()) + "\n\n"


def opencode_ready(name):
    """Restarts opencode's service, which reads Ollama's models as it starts, and waits until it
    has the model and VajraDB, and no model that Ollama does not run: stops if it never does."""
    oc = os.environ["OPENCODE"]

    def run(*args):
        return subprocess.run([oc, *args], capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=60).stdout
    run("service", "stop")
    for _ in range(10):
        time.sleep(1)
        models, servers = run("models").split(), run("mcp", "list")
        if (f"ollama/{name}:latest" in models and all(m.startswith("ollama/") for m in models)
                and re.search(r"vajradb\W+connected", servers)):
            return
    sys.exit(f"opencode needs ollama/{name}:latest, no model but Ollama's, and VajraDB connected."
             f" It has: {' '.join(models)}; {servers.strip()}")


def main():
    client, model, name = sys.argv[1:4]
    questions = open(os.path.join(HERE, "questions.txt")).read().splitlines()
    facts, limit = json.load(open("plant.json")), int(os.environ["LIMIT"])
    day = "on " + facts["day"]
    if os.environ["DAY"] == "yesterday":
        day = "yesterday"
    for q in [int(a) for a in sys.argv[4:]] or range(1, len(questions) + 1):
        if day == "yesterday" and utc(time.time() - 86400)[:10] != facts["day"]:
            sys.exit(f"the failure was on {facts['day']}, which is no longer yesterday (UTC): start again")
        ask = questions[q - 1].replace("{day}", day)
        if client == "goose":
            cmd = [os.environ["GOOSE"], "run", "--model", name, "--no-session", "--output-format", "json", "--max-turns", "12", "-t", ask]
        else:
            opencode_ready(name)
            cmd = [os.environ["OPENCODE"], "run", "--auto", "-m", f"ollama/{name}:latest", "--format", "json"]
            cmd += [ask] if os.environ["TITLE"] == "0" else ["--title", f"Question {q}", ask]
        start, timeout, failed = time.time(), False, False
        try:
            p = subprocess.run(cmd, capture_output=True, text=True, timeout=limit, stdin=subprocess.DEVNULL)
            out, err, failed = p.stdout, p.stderr, p.returncode != 0
        except subprocess.TimeoutExpired as e:
            out, err, timeout = (e.stdout or b"").decode(errors="replace"), "", True
        seconds = round(time.time() - start)
        try:
            calls, text = parse(client, out)
        except ValueError:      # goose prints its JSON at the end, so there is none at the limit
            calls, text = [], ""
        # No answer is a model's result; a client that failed, or ended at once, is not.
        if not text and not calls and not timeout and (failed or seconds < 2):
            sys.exit(f"{client} did not run question {q}: {(err or out)[-600:]}")
        temps = [outlet(facts, t) for t in range(int(start), int(time.time()) + 60, 60)]
        now = min(temps), max(temps)
        first = score(q, text, facts, now, stored_flow(facts) if q == 4 else None)
        with open("answers.md", "a") as f:
            f.write(render(client, model, q, seconds, timeout, calls, text, right(q, facts, now), first))
        print(f"{model} {client} question {q}: {seconds} s, {len(calls)} tool calls{', stopped at the limit' if timeout else ''}, first score {first}", flush=True)


if __name__ == "__main__":
    main()
