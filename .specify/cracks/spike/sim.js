// Runs gl_cracks.js the way Max does (its own context) against a stand-in Max. node sim.js <case> : numbers, and segments per still for draw.py
const fs = require("fs"), vm = require("vm"), M = {}; let id = 0, V, C, lap = 0, clock = 5000, saved = [];
const CASES = { band: {}, steer: { steer: 1 }, heal: { heal: 1, band: 0 }, both: { heal: 1, band: 0, steer: 1 }, norun: { run: 1 }, wide: { spacing: 40 }, fine: { spacing: 16 }, still: { band: 0 }, moves: {} };
const name = process.argv[2], set = CASES[name];
class JitterMatrix { constructor(a, type, n) { if (typeof a === "string") return M[a]; this.planecount = a; this.type = type; this.dim = Array.isArray(n) ? n : [n]; this.name = "m" + id++; M[this.name] = this; }
    copyarraytomatrix(a) { if (a.length !== this.planecount * this.dim.reduce((x, y) => x * y)) throw "matrix size"; this.a = a; } copymatrixtoarray(o) { o.set(this.a); } freepeer() { delete M[this.name]; } }
class D extends Date { static now() { return clock; } }
const ctx = { JitterMatrix, Date: D, messagename: "", patcher: { filepath: "/x/y.maxpat" }, File: class { constructor() { saved = []; } writeline(l) { saved.push(l); } close() {} },
    outlet: (o, ...a) => { if (o === 0) V = M[a[1]].a; if (o === 1) C = M[a[1]].a; if (o === 3) lap = a[2]; } };
vm.createContext(ctx); vm.runInContext(fs.readFileSync(__dirname + "/gl_cracks.js", "utf8") + "\nthis.G = () => g; this.N = () => segs; this.SS = S6; this.VN = VERTS;", ctx);
for (const k in set) ctx[k](set[k]);
const soft = (x, y, cx, cy, r) => { const q = Math.max(0, Math.min(1, (r + 50 - Math.hypot(x - cx, y - cy)) / 100)); return q * q * (3 - 2 * q); };
const F = new Float32Array(64 * 36 * 4), m = new JitterMatrix(4, "float32", [64, 36]); m.a = F;
const conn = g => {                                                          // share of broken links in connected cracks of 5 or more
    const up = new Map(), find = v => { while (up.get(v) !== v) v = up.get(v); return v; }, E = [];
    for (let e = 0; e < g.m; e++) if (!g.alive[e]) { const u = g.T0[e], v = g.T1[e] < 0 ? 1e6 + e : g.T1[e]; for (const q of [u, v]) if (!up.has(q)) up.set(q, q); up.set(find(u), find(v)); E.push(u); }
    const c = new Map(); for (const u of E) { const f = find(u); c.set(f, (c.get(f) || 0) + 1); }
    let k = 0; for (const u of E) if (c.get(find(u)) >= 5) k++; return E.length ? k / E.length : 0;
};
const STILLS = [200, 400, 700, 1000, 1400, 1800], out = [], T = [], TD = []; const why = {}; let bad = 0, prev = null, lo = 1, hi = 0, cs = [], change = [], most = 0, lit = 0, dark = 0, al = 0, ad = 0;
for (let f = 1; f <= 1860; f++) {
    clock += 16.7; const cx = 330 * Math.cos(2 * Math.PI * lap), cy = 150 * Math.sin(2 * Math.PI * lap), light = (x, y) => Math.max(soft(x, y, 640 + cx, 360 + cy, 190), soft(x, y, 640 - cx, 360 - cy, 150));
    for (let j = 0; j < 36; j++) for (let i = 0; i < 64; i++) { F[(j * 64 + i) * 4 + 1] = light((i + .5) * 20, (j + .5) * 20); F[(j * 64 + i) * 4] = 1; }
    ctx.messagename = "pic"; ctx.anything("jit_matrix", m.name);
    if (name === "moves") { if (f === 500) ctx.shrink(0.2); if (f === 700) ctx.bond(0.01); if (f === 900) ctx.bond(0.2); if (f === 1100) ctx.width(3); if (f === 1200) ctx.dry(0.2); if (f === 1300) ctx.run(0.3); if (f === 1400) ctx.spacing(60); if (f === 1600) ctx.restart(); if (f === 1700) ctx.shrink(0); }
    const t = process.hrtime.bigint(); ctx.bang(); const g = ctx.G(); if (f > 400) T.push(Number(process.hrtime.bigint() - t) / 1e6);
    if (!g) continue;
    most = Math.max(most, ctx.N());
    if (f % 20 === 0) {
        for (let i = 0; i < g.n; i++) if (!(Math.hypot(g.X[i] - g.X0[i], g.Y[i] - g.Y0[i]) < 6 * g.h)) { bad++; why.moved = (why.moved || 0) + 1; break; }
        let b = 0; for (let e = 0; e < g.m; e++) b += !g.alive[e]; if (b !== g.broken) { bad++; why.count = 1; }
        for (let i = 0; i < ctx.N(); i++) { const q = i * ctx.VN * 4, k = i * 6, S = ctx.SS, x = (C[q] * 256 % 1 * 1.5 - .25) * 1280, y = (C[q + 1] * 1.5 - .25) * 720, r = Math.floor(C[q] * 256) / 8; if (Math.abs(x - S[k]) > .1 || Math.abs(y - S[k + 1]) > .1 || Math.abs(r - S[k + 4]) > .07) { bad++; why['color, radius ' + S[k + 4].toFixed(1)] = f; break; } }
        for (let i = ctx.N() * ctx.VN * 3; i < V.length; i++) if (V[i]) { bad++; why.stray = f; break; }
        if (f >= 1000 && name !== "moves") { lo = Math.min(lo, g.broken / g.m); hi = Math.max(hi, g.broken / g.m); if (f % 100 === 0) cs.push(conn(g));
            for (let e = 0; e < g.m; e++) { const L = light((g.X0[g.A[e]] + g.X0[g.B[e]]) / 2, (g.Y0[g.A[e]] + g.Y0[g.B[e]]) / 2); if (L > .5) { al++; lit += !g.alive[e]; } else { ad++; dark += !g.alive[e]; } } }
        if (f === 1000 || f === 1800) { const now = g.alive.slice(); if (prev && prev.length === now.length) { let i = 0, u = 0; for (let e = 0; e < g.m; e++) { i += !now[e] && !prev[e]; u += !now[e] || !prev[e]; } change.push((1 - i / u).toFixed(2)); } prev = now; }
    }
    if (STILLS.includes(f)) { const n = ctx.N(), q = []; for (let i = 0; i < n; i++) { const k = i * ctx.VN * 4; q.push([C[k], C[k + 1], C[k + 2], C[k + 3]]); } out.push({ f, light: [cx, cy], q }); }
}
T.sort((a, b) => a - b);
fs.writeFileSync(__dirname + "/sim_" + name + ".json", JSON.stringify(out));
console.log(`${name}: ${ctx.G().n} points, ${ctx.G().m} links; cracked ${(lo * 100).toFixed(1)}-${(hi * 100).toFixed(1)}%, connected ${Math.min(...cs).toFixed(2)}-${Math.max(...cs).toFixed(2)}, changed ${change}, cracked dark/light ${(dark / ad / Math.max(1e-9, lit / al)).toFixed(1)}; lines up to ${most}; whole script median ${T[T.length >> 1].toFixed(2)} ms, slowest 1% ${T[T.length * .99 | 0].toFixed(2)}, max ${T[T.length - 1].toFixed(2)}; faults ${bad} ${JSON.stringify(why)}`);
