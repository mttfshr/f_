// Extra checks: drift-only largest move, the turn timeline, bit-identical well-lit runs, crossing counter, cost per step
"use strict";
const { run } = require("./run_a.js"), L = require("./lib.js"), fs = require("fs");
const D = { mode: "room", speed: 0.1 };
const res = JSON.parse(fs.readFileSync(__dirname + "/a_results.json"));
for (const k of [5, 6, 7]) console.log("identical end positions, case", k, [1, 2, 3].map(s => res.find(r => r.k === k && r.seed === s && r.on === 1).hash === res.find(r => r.k === k && r.seed === s && r.on === 0).hash).join(" "));
for (const [pic, steps, x] of [["cut", 14400, { hold: 3600 }], ["bars", 12000, {}], ["turn", 3600, {}], ["dark", 7800, {}], ["cut", 14400, { hold: 3600, W: 720, H: 1280 }]]) {
    const r = run({ pic, steps, drift: D, check: false, ...x, probe: [200, 249, 300, 400, 499, 560, 700, 749, 820, 950] });
    console.log(pic, x.W || 1280, "largest move while drifting with no point lit:", (r.moveDark || 0).toFixed(3), pic === "turn" ? "probes [t,vx,vy,litShare,n] " + JSON.stringify(r.probes) : "");
}
// crossing counter: figure eight, then random closed polygons against grow.js's own counter and all pairs
let bad = 0, s = 7; const rnd = () => (s = (s * 1664525 + 1013904223) >>> 0) / 4294967296;
const all = ({ X, Y, n }) => { let h = 0; const o = (a, b, c) => (X[b] - X[a]) * (Y[c] - Y[a]) - (Y[b] - Y[a]) * (X[c] - X[a]); for (let i = 0; i < n; i++) for (let j = i + 2; j < n; j++) { const b = i + 1, f = (j + 1) % n; if (f === i) continue; if (o(i, b, j) * o(i, b, f) < 0 && o(j, f, i) * o(j, f, b) < 0) h++; } return h; };
let total = 0;
for (let k = 0; k < 500; k++) {
    const n = 200, g = { X: new Float32Array(n), Y: new Float32Array(n), n }; let x = 600, y = 300;
    for (let i = 0; i < n; i++) { x += 60 * (rnd() - .5); y += 60 * (rnd() - .5); g.X[i] = Math.abs(x); g.Y[i] = Math.abs(y); }
    const t = all(g); total += t; if (L.cross(g, 1280, 720) !== t) bad++;
}
console.log("crossing counter: disagreements with all pairs", bad, "of 500 polygons holding", total, "crossings");
// cost: drift call alone, on the starved states where it runs, and the whole step
const P = L.pictures(1280, 720, 900).cut, rb = L.reader(1280, 720, P), drift = L.drifter(rb, D); let tot = 0, calls = 0, idle = 0, ic = 0;
const g = L.make({ ...L.GROW, W: 1280, H: 720, map: rb.map, seed: 1, drift: q => { const starved = q.fLit < 0.2 && q.n < 160, a = process.hrtime.bigint(); drift(q); const d = Number(process.hrtime.bigint() - a) / 1e6; if (starved) { tot += d; calls++; } else { idle += d; ic++; } } });
for (let t = 0; t < 10800; t++) { rb.read(t); L.step(g); }
console.log(`drift cost per step: ${(tot / calls).toFixed(3)} ms mean while starved (${calls} steps), ${(idle / ic).toFixed(4)} ms mean otherwise (${ic} steps)`);
