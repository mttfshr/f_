// singularities_count_js_run.js -- runs package/javascript/singularities_count.js under node with a mock Max, for test_singularities_count.py.
// stdin: JSON {"steps": [{"msg": "full_scale", "args": [64]} | {"count": 5, "t": 1000}, ...]}   (t = ms)
// stdout: JSON list, one entry per `count` step: [{"out": [[outlet, value | "bang"], ...]}]
const fs = require("fs"), vm = require("vm");
const input = JSON.parse(fs.readFileSync(0, "utf8"));
const src = fs.readFileSync(process.argv[2], "utf8");
let now = 0, cur = [], cell = [1, 0, 1, 1];
class JitterMatrix { constructor(name) { this.name = name; } getcell() { return cell; } }
const ctx = { Math, Number, isFinite, JitterMatrix, outlet: (i, v) => cur.push([i, v]),
              Date: { now: () => now }, inlets: 0, outlets: 0 };
vm.createContext(ctx);
vm.runInContext(src, ctx);
const res = [];
for (const st of input.steps) {
  if (st.msg) { ctx[st.msg].apply(null, st.args || []); continue; }
  now = st.t; cell = [1, st.count, st.count, st.count]; cur = [];
  ctx.jit_matrix("m");
  res.push({ out: cur });
}
process.stdout.write(JSON.stringify(res));
