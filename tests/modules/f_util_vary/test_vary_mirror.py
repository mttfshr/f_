"""test_vary_mirror.py -- vary_mirror.py against the shipped f_util_vary.js under Node: what every row sends, over 60 random tables with rolls,
ticks and changed settings.

Run:  tests/run.sh -q tests/modules/f_util_vary/test_vary_mirror.py
"""
import json
import os
import random
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import vary_mirror as m

if shutil.which("node") is None:
    print("SKIP: node not found; the f_util_vary mirror was not checked")
    sys.exit(0)
JS = """
const fs = require("fs"), vm = require("vm"), out = [];
for (const c of JSON.parse(fs.readFileSync(0))) {
  let t = 1e6; const sent = {}, got = [];
  const k = {outlet: (o, n, v) => { if (o < 8) sent[(o + 1) + "|" + n] = v; }, post: s => { throw s; }, arrayfromargs: a => [...a],
    Date: function () { this.getTime = () => t; }};
  vm.createContext(k); vm.runInContext(fs.readFileSync(process.argv[1], "utf8"), k);
  const msg = (i, n, ...a) => { k.inlet = i; k.messagename = n; k.anything(...a); };
  for (const g in c.corr) msg(1, "group", g, c.corr[g]);
  for (const r of c.rows) msg(1, "row", ...r.map(v => v === null ? "-" : v));
  msg(1, "tick"); msg(1, "seed", c.seed);
  for (const p in c.base) msg(0, p, c.base[p]);
  for (const [n, v] of c.does) { if (n === "tick") t += v; msg(1, n, v); got.push(c.rows.map(r => sent[r[0] + "|" + r[1]])); }
  out.push(got);
}
console.log(JSON.stringify(out));
"""
rnd = random.Random(5)
cases = []
for i in range(60):
    corr = {"g%d" % k: rnd.choice([0, 1, rnd.random()]) for k in (1, 2)}
    rows = []
    for o in rnd.sample(range(1, 9), 6):
        lo, hi = (None, None) if rnd.random() < .3 else (rnd.uniform(-2, 0), rnd.uniform(.5, 3))
        rows.append([o, rnd.choice("xyz"), lo, hi, rnd.uniform(0, 100), rnd.choice([100, 60]), rnd.choice([0, 40]), rnd.choice(["-", "g1", "g2"]),
                     rnd.choice([0, 10]), rnd.choice("ud"), rnd.choice(["bi", "up", "down"])])
    does = [["slew", rnd.choice([0, 300])], ["amount", rnd.uniform(0, 2)], ["wobble", rnd.random()], ["chance", rnd.choice([1, .5])]]
    does += [["roll", 0] if rnd.random() < .1 else ["tick", rnd.choice([16, 17, 33])] for _ in range(200)] + [["seed", 9], ["roll", 0], ["tick", 16]]
    cases.append({"corr": corr, "rows": rows, "seed": rnd.randint(1, 999), "base": {p: rnd.uniform(-1, 1) for p in "xyz"}, "does": does})
js = os.path.join(HERE, "../../../package/javascript/f_util_vary.js")
r = subprocess.run(["node", "-e", JS, js], input=json.dumps(cases), capture_output=True, text=True, check=True)
worst = 0
for c, q in zip(cases, json.loads(r.stdout)):
    e = m.Vary([m.Row(*x) for x in c["rows"]], c["seed"], c["corr"])
    # the script's one tick before the seed only sets its clock: with no roll yet there is nothing to glide to, and `seed` leaves the wobble at 0
    e.base = c["base"]
    for (n, v), want in zip(c["does"], q):
        if n == "roll":
            e.roll()
        elif n == "seed":
            e.reseed(v)
        elif n == "tick":
            e.tick(v)
        else:
            setattr(e, n, v)
        worst = max([worst] + [abs(e.value(x) - w) for x, w in zip(e.rows, want)])
assert worst < 3e-9, worst                                      # the script does not send a change under 1e-9
print("ok f_util_vary mirror: %d tables, largest difference %.1e" % (len(cases), worst))
