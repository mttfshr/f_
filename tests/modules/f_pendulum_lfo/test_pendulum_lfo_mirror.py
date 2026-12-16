"""test_pendulum_lfo_mirror.py -- the Python mirror (pendulum_lfo_mirror.py) against golden.json's float64 checkpoints, and the sources and window by formula.

Run:  tests/run.sh -q tests/modules/f_pendulum_lfo/test_pendulum_lfo_mirror.py
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pendulum_lfo_mirror as m

g = json.load(open(os.path.join(HERE, "golden.json")))
bad = []
for case in g["cases"]:
    e = m.Engine(case["start"][0], case["start"][1])
    e.y = tuple(case["start"])
    done = 0
    for k in sorted(int(x) for x in case["checkpoints"]):
        cp = case["checkpoints"][str(k)]
        while done < k:
            e.y = m.rk4(e.y); e.y = (e.y[0], e.y[1], max(-m.W_MAX, min(m.W_MAX, e.y[2])), max(-m.W_MAX, min(m.W_MAX, e.y[3])))
            done += 1
        if not cp.get("checked", True):
            continue
        if abs(math.sin(e.y[0]) - cp["s1"]) > cp["tol"] or abs(math.cos(e.y[1]) - cp["c2"]) > cp["tol"] or abs(e.y[2] - cp["w1"]) > cp["tol"]:
            bad.append((case["name"], k))
assert not bad, f"mirror differs from golden at {bad}"

# the accumulator: 100 steps a second for 0.5 s is 50 steps; 0.0166 s at speed 100 leaves a remainder that adds up
e = m.Engine(1.0, 1.0)
assert e.tick(0.5, 100) == 50 and e.steps == 50
e = m.Engine(1.0, 1.0); n = sum(e.tick(1 / 60, 100) for _ in range(60)); assert n == 100, n
# sources: at rest, hanging: 0.5 everywhere; angle 90 deg and -90 deg: 1 and 0; wrapped
e = m.Engine(0.0, 0.0); assert all(abs(v - 0.5) < 1e-15 for v in e.out())
e = m.Engine(math.pi / 2, -math.pi / 2); o = e.out(); assert abs(o[0] - 1) < 1e-15 and abs(o[1]) < 1e-15, o
o = e.out(wrapped=True); assert abs(o[0] - 0.25) < 1e-15 and abs(o[1] - 0.75) < 1e-15, o
o = e.out(depth=0.5); assert abs(o[0] - 0.75) < 1e-15 and abs(o[1] - 0.25) < 1e-15, o
o = e.out(bipolar=True); assert abs(o[0] - 1) < 1e-15 and abs(o[1] + 1) < 1e-15, o
assert abs(m.energy_to_theta(0.8) * m.DEG - 126.86989764584402) < 1e-9
print("ok f_pendulum_lfo mirror")
