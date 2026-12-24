"""test_profile_mirror.py -- profile_mirror.py against the shipped profile_rows.js and profile_cols.js under Node, and simple cases by hand.

Run:  tests/run.sh -q tests/modules/f_util_profile/test_profile_mirror.py
"""
import json
import os
import shutil
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import profile_mirror as m

tex = np.zeros((40, 20, 3))
tex[10:20], tex[:, 5] = 1, 1
assert np.allclose(m.lines(tex, 0)[[0, 12]], [[.05] * 3, [1] * 3]) and np.allclose(m.lines(tex, 1, "min")[[0, 5]], [[0] * 3, [1] * 3])
assert np.allclose(m.profile(np.full((40, 3), .3), 7), .3) and np.allclose(m.read(np.arange(128.), [.5 / 128, .5]), [0, 63.5])
if shutil.which("node") is None:
    print("SKIP: node not found; the f_util_profile mirror was checked by hand cases only")
    sys.exit(0)
JS = """
const fs = require("fs"), vm = require("vm"), out = [];
for (const c of JSON.parse(fs.readFileSync(0))) {
  const all = {}; let last;
  class M { constructor(n, type, w, h) { if (typeof n === "string") return all[n]; this.dim = [w, h]; this.v = {}; this.name = "m" + Object.keys(all).length; all[this.name] = this; }
    getcell([x, y]) { return c.rows ? this.v[y] : this.v[x]; } setcell([x, y], _, v) { this.v[c.rows ? x : y] = Math.fround(v); } }
  const k = {JitterMatrix: M, outlet: (o, _, n) => { last = all[n]; }};
  vm.createContext(k); vm.runInContext(fs.readFileSync(process.argv[1] + (c.rows ? "rows.js" : "cols.js"), "utf8"), k);
  const input = new M(4, "char", c.rows ? 1 : c.px.length, c.rows ? c.px.length : 1); input.v = c.px;
  k[c.rows ? "res_rows" : "res_cols"](c.res); k.jit_matrix(input.name); out.push(Array.from({length: 128}, (_, i) => last.v[i]));
}
console.log(JSON.stringify(out));
"""
rng = np.random.default_rng(2)
cases = [{"rows": i % 2 == 0, "res": int(r), "px": rng.integers(0, 256, (int(n), 4)).tolist()}
         for i, (r, n) in enumerate(zip([1, 1, 2, 2, 128, 128, 200, 200, *rng.integers(1, 129, 32)], [640, 360, *rng.integers(8, 900, 38)]))]
js = os.path.join(HERE, "../../../package/javascript/profile_")
r = subprocess.run(["node", "-e", JS, js], input=json.dumps(cases), capture_output=True, text=True, check=True)
# the cells are alpha first, as every 4 plane Jitter matrix is, so the scripts must take red, green and blue from planes 1 to 3
worst = max(np.abs(m.profile(np.array(c["px"])[:, 1:] / 255, c["res"]) - q).max() for c, q in zip(cases, json.loads(r.stdout)))
assert worst < 1e-7, worst
print("ok f_util_profile mirror: %d profiles, largest difference %.1e" % (len(cases), worst))
