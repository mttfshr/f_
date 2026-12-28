"""test_firefly_engine.py -- tier-1 check of the f_firefly engine (T005, T007): package/javascript/f_firefly.js under Node
with a Max-js shim and a fake clock, against firefly_mirror.py. Offline only: Max's own js handling is not covered.

Run:  tests/run.sh -q tests/modules/f_firefly/test_firefly_engine.py
"""
import json
import os
import shutil
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import firefly_mirror as mirror

node = shutil.which("node")
if node is None:
    print("SKIP: node not found; the f_firefly engine check was not run")
    sys.exit(0)

FR = 1000 / 60
failed = []


def check(ok, what):
    print(("ok   " if ok else "FAIL ") + what)
    if not ok: failed.append(what)


def engine(ops, keep="bangs"):
    r = subprocess.run([node, os.path.join(HERE, "firefly_check.js")], input=json.dumps(dict(ops=ops, keep=keep)),
                       capture_output=True, text=True, check=True)
    d = json.loads(r.stdout)
    assert not d["posts"], d["posts"]
    return d["log"]


def frames(log):
    out = {}
    for e in log:
        if e[1] == 10: out.setdefault(e[0], []).append(e[2] - 1)
    return sorted((k, sorted(v)) for k, v in out.items())


def start(seed, n=8):
    return ["msg", "phases"] + [float(x) for x in np.random.default_rng(seed).random(n)]


def msgs(**kw):
    return [["msg", k, v] for k, v in kw.items()]


# same firings as the mirror, from the same start, at six settings
SETTINGS = [("defaults", [], FR), ("pull only", msgs(balance=0), FR), ("fast", msgs(rate=4, spread=1, coupling=.38), FR),
            ("slow, strong push", msgs(rate=.25, spread=.2, balance=1.25), FR), ("30 fps", [], 2 * FR),
            ("equal speeds, locking", msgs(spread=0, balance=0, coupling=.38), FR),
            ("12 clocks", msgs(clocks=12), FR), ("16 clocks, strong push", msgs(clocks=16, balance=1.25, coupling=.38), FR)]
for i, (name, pre, ms) in enumerate(SETTINGS):
    n_clocks = next((m[2] for m in pre if m[1] == "clocks"), 8)
    ops = pre + [start(i, n_clocks), ["tick", ms, 1800]]
    if name == "defaults": ops += [["msg", "nudge"], ["tick", ms, 30], ["msg", "nudge", .5], ["tick", ms, 300]]
    a, b = frames(engine(ops)), mirror.run(ops)
    check(a == b and len(a) > 3, f"same firings as the mirror, {name}: {len(a)} against {len(b)} ticks with a firing")

mirror.N = 8                                                 # the statistics below are for eight clocks
# story 1 at the defaults, and ten minutes with no lock and no long silence
for seed in (0, 1, 2):
    ev = frames(engine([start(seed), ["tick", FR, 36000]]))
    s = mirror.stats(ev, 60, 20, 140)
    check(s["near"] >= .35 and s["all"] < .05 and s["flips"] >= 1,
          f"grouped, start {seed}: neighbors {100 * s['near']:.0f}% (far {100 * s['far']:.0f}%), all eight {100 * s['all']:.1f}%, changes {s['flips']:.1f} per 10 s")
    whole, end = mirror.stats(ev, 60, 0, 600), mirror.stats(ev, 60, 540, 600)
    check(whole["long"] <= 4 and end["all"] < .05 and end["flips"] >= 1,
          f"ten minutes, start {seed}: longest silence {whole['long']:.2f} periods; last minute all eight {100 * end['all']:.1f}%")

# Balance 0 locks, Coupling 0 leaves them alone
locked = mirror.stats(frames(engine(msgs(balance=0) + [start(3), ["tick", FR, 3600]])), 60, 40, 60)
free = mirror.stats(frames(engine(msgs(coupling=0) + [start(3), ["tick", FR, 3600]])), 60, 20, 60)
check(locked["all"] >= .9, f"Balance 0 locks all eight ({100 * locked['all']:.0f}%)")
check(free["near"] < .25 and free["all"] == 0, f"Coupling 0: on their own (neighbors {100 * free['near']:.0f}%)")

# order on a tick: count, bangs from outlet 1 up, texture, display; texture cells match the ring
log = engine([start(0), ["tick", FR, 600]], keep="all")
ok_order = ok_count = ok_tex = True
for n in range(600):
    here = [e for e in log if e[0] == n]
    outs = [e[1] for e in here]
    bangs = [o for o in outs if 1 <= o <= 8]
    ok_order &= outs == ([9] if bangs else []) + sorted(bangs) + [10] * len(bangs) + [0, 11]
    ok_order &= [e[2] for e in here if e[1] == 10] == sorted(bangs)
    if bangs: ok_count &= here[0][2] == len(bangs)
    cells, ring = here[-2][-1], here[-1][3:]
    ok_tex &= all(c == [1, ring[i], ring[8 + i], 0] for i, c in enumerate(cells))
    ok_tex &= all(ring[8 + b - 1] == 1 for b in bangs)
check(ok_order, "each tick sends count, bangs, texture, display, in that order")
check(ok_count, "the count is the number of bangs")
check(ok_tex, "texture cells are A 1, R fill, G flash, B 0, and a clock that fired flashes at 1")

# bypass holds and sends nothing; a stall gives no burst
log = engine([start(0), ["tick", FR, 100], ["msg", "bypass", 1], ["msg", "nudge", .5], ["msg", "scatter"],
              ["tick", FR, 300], ["msg", "bypass", 0], ["tick", FR, 1]], keep="all")
during = [e for e in log if 100 <= e[0] < 400]
check(all(e[1] == 11 and e[2] == "active" for e in during), "bypass: ticks send nothing")
before = [e for e in log if e[0] == 99 and e[1] == 11][-1][3:11]
after = [e for e in log if e[0] == 400 and e[1] == 11][-1][3:11]
check(before == after, "bypass: the clocks are where they were (scatter and nudge ignored)")
stall = engine([msgs(rate=4)[0], start(0), ["tick", FR, 100], ["tick", 2000, 1]], keep="all")
bangs = [e[1] for e in stall if e[0] == 100 and 1 <= e[1] <= 8]
check(len(bangs) == len(set(bangs)) <= 8, f"a 2 s stall: at most one bang per clock ({len(bangs)} at Rate 4)")

# 12 and 16 clocks: bang outlets carry clocks 1 to 8, the number outlet all of them; a change mid-run keeps the running ones
for n in (12, 16):
    log = engine([start(0), ["tick", FR, 100], ["msg", "bypass", 1], ["msg", "refresh"], ["msg", "clocks", n], ["msg", "bypass", 0],
                  ["msg", "refresh"], ["tick", FR, 3000]], keep="all")
    rings = [e[3:] for e in log if e[2] == "ring"]
    cells = [e[-1] for e in log if e[1] == 0]
    bangs = [e[1] for e in log if e[0] > 100 and 1 <= e[1] <= 8]
    nums = [e[2] for e in log if e[0] > 100 and e[1] == 10]
    counts = sum(e[2] for e in log if e[0] > 100 and e[1] == 9)
    check(len(rings[-1]) == 2 * n and len(cells[-1]) == n and len(cells[0]) == 8, f"{n} clocks: ring and texture are {n} wide")
    check(sorted(set(nums)) == list(range(1, n + 1)) and counts == len(nums) and bangs == [v for v in nums if v <= 8],
          f"{n} clocks: every clock sends its number; bangs are clocks 1 to 8; count matches")
    grown = next(r for r in rings if len(r) == 2 * n)
    check(grown[:8] == rings[99][:8], f"{n} clocks: the eight already running keep their places")

# scatter: random places, even over many throws
throws = engine([op for _ in range(400) for op in (["msg", "scatter"], ["msg", "refresh"])], keep="all")
v = np.array([e[3:11] for e in throws if e[2] == "ring"])
hist = np.histogram(v, 4, (0, 1))[0] / v.size
check(len(v) == 400 and hist.min() > .22 and hist.max() < .28, f"scatter spreads evenly (quarters {np.round(hist, 3).tolist()})")

# nudge: a beat at the clocks' rate pulls firings toward it
beat = [start(0)] + [op for _ in range(140) for op in (["msg", "nudge"], ["tick", FR, 60])]
ev = frames(engine(beat))
ph = np.array([k % 60 for k, c in ev for _ in c if k > 1200])
on = np.mean((ph <= 3) | (ph >= 57)) / (7 / 60)
check(on >= 3, f"nudge 0.1 on every beat: {on:.1f} times chance on the beat")

print("FAIL: f_firefly engine check: " + str(failed) if failed else "PASS: f_firefly engine check")
sys.exit(1 if failed else 0)
