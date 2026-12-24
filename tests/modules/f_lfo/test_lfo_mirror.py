"""test_lfo_mirror.py -- lfo_mirror.py against the shipped f_lfo.js under Node: every value and curve over 40 random settings on each shape.

Run:  tests/run.sh -q tests/modules/f_lfo/test_lfo_mirror.py
"""
import json
import os
import random
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import lfo_mirror as m

if shutil.which("node") is None:
    print("SKIP: node not found; the f_lfo mirror was not checked")
    sys.exit(0)
JS = """
const fs = require("fs"), vm = require("vm"), out = [];
for (const c of JSON.parse(fs.readFileSync(0))) {
  let t = c.seed, v = 0, curve = 0; const got = [];
  const k = {outlet: (o, a, b) => { if (o === 0) v = a; else if (a === "curve") curve = [...b]; }, post: s => { throw s; },
    arrayfromargs: a => [...a], Date: function () { this.getTime = () => t; }};
  vm.createContext(k); vm.runInContext(fs.readFileSync(process.argv[1], "utf8"), k);
  const msg = (n, ...a) => { k.messagename = n; k.anything(...a); };
  for (const n in c.set) msg(n, c.set[n]);
  for (const ms of c.ms) { t += ms; msg("tick"); got.push(v); }
  msg("refresh"); const last = curve; msg("restart"); msg("tick"); out.push({got, curve: last, again: v});
}
console.log(JSON.stringify(out));
"""
rnd = random.Random(3)
cases = []
for i in range(200):
    s = {"waveform": i % 5, "freq_range": rnd.randint(0, 1), "freq": rnd.uniform(0, 12), "pw": rnd.choice([0, 100, 50, rnd.uniform(1, 99)]),
         "steps": rnd.choice([0, 0, 1, rnd.randint(2, 64)]), "depth": rnd.random(), "offset": rnd.random(), "phase": rnd.uniform(-1, 2),
         "curve": rnd.choice([0, rnd.uniform(-1, 1)]), "shape": rnd.choice([0, rnd.uniform(-1, 1)]), "ripple": rnd.choice([0, rnd.random()]),
         "ripple_rate": rnd.uniform(.05, 20), "cycles": rnd.randint(1, 9), "bipolar": rnd.randint(0, 1)}
    cases.append({"seed": 1000000 + rnd.randrange(2 ** 40), "set": s, "ms": [0] + [rnd.choice([16, 17, 33, 400]) for _ in range(120)]})
js = os.path.join(HERE, "../../../package/javascript/f_lfo.js")
r = subprocess.run(["node", "-e", JS, js], input=json.dumps(cases), capture_output=True, text=True, check=True)
worst = 0
for c, q in zip(cases, json.loads(r.stdout)):
    e = m.Engine(c["seed"])
    for k, v in c["set"].items():
        e.set(k, v)
    got = [e.tick(ms) for ms in c["ms"]]
    curve = e.curve()
    e.restart()
    # a pulse or a saw may fall on either side of its edge when the last digit differs, so a few values may be off
    off = [abs(a - b) for a, b in zip(got + curve + [e.tick(0)], q["got"] + q["curve"] + [q["again"]])]
    jump = sum(d > 1e-6 for d in off)
    assert jump <= (3 if c["set"]["waveform"] in (1, 2) else 0), (c["set"], jump, max(off))
    worst = max([worst] + [d for d in off if d <= 1e-6])
assert m.Engine(5).tick(0) == .5 and worst < 1e-7, worst
print("ok f_lfo mirror: %d settings, largest difference %.1e" % (len(cases), worst))
