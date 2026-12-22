// Runs gl_growing.js against a stand-in Max: 60 s with the orbiting discs, controls moved on the way. node sim_growing.js
const fs = require("fs"), vm = require("vm"), M = {}; let id = 0, V, C, lap = 0, saved = [], clock = 1000;
class JitterMatrix { constructor(a, type, n) { if (typeof a === "string") return M[a]; this.planecount = a; this.type = type; this.dim = Array.isArray(n) ? n : [n]; this.name = "m" + id++; M[this.name] = this; }
    copyarraytomatrix(a) { if (a.length !== this.planecount * this.dim.reduce((x, y) => x * y)) throw "matrix size"; this.a = a; } copymatrixtoarray(o) { o.set(this.a); } freepeer() { delete M[this.name]; } }
class D extends Date { static now() { return clock; } }
const ctx = { JitterMatrix, Date: D, messagename: "", patcher: { filepath: "/x/y.maxpat" }, File: class { constructor() { saved = []; } writeline(l) { saved.push(l); } close() {} },
    outlet: (o, ...a) => { if (o === 0) V = M[a[1]].a; if (o === 1) C = M[a[1]].a; if (o === 3) lap = a[2]; } };
vm.createContext(ctx); vm.runInContext(fs.readFileSync(__dirname + "/gl_growing.js", "utf8") + "\nthis.G = () => g; this.VN = VERTS;", ctx);
const soft = (x, y, cx, cy, r) => { const q = Math.max(0, Math.min(1, (r + 50 - Math.hypot(x - cx, y - cy)) / 100)); return q * q * (3 - 2 * q); };
const F = new Float32Array(64 * 36 * 4), m = new JitterMatrix(4, "float32", [64, 36]); m.a = F;
let bad = 0, near = 0, tot = 0;
for (let f = 1; f <= 3700; f++) {
    clock += 16.7; const cx = 330 * Math.cos(2 * Math.PI * lap), cy = 150 * Math.sin(2 * Math.PI * lap);
    for (let j = 0; j < 36; j++) for (let i = 0; i < 64; i++) { const x = (i + .5) * 20, y = (j + .5) * 20; F[(j * 64 + i) * 4 + 1] = Math.max(soft(x, y, 640 + cx, 360 + cy, 190), soft(x, y, 640 - cx, 360 - cy, 150)); F[(j * 64 + i) * 4] = 1; }
    ctx.messagename = "pic"; ctx.anything("jit_matrix", m.name);
    if (f === 900) ctx.stiffness(0.5); if (f === 1200) ctx.radius(8); if (f === 1500) ctx.speed(3); if (f === 1800) ctx.speed(1); if (f === 2000) ctx.spacing(50); if (f === 2600) ctx.restart(); if (f === 3000) ctx.grow(0.1);
    ctx.bang();
    const g = ctx.G(); if (!g || f % 100) continue;
    for (let i = 0; i < g.n; i++) {                                          // the drawn colors are the closed chain, in order
        const k = i * ctx.VN * 4, b = (i + 1) % g.n; tot++;
        if (Math.abs(C[k] * 1280 - g.X[i]) > .01 || Math.abs(C[k + 1] * 720 - g.Y[i]) > .01 || Math.abs(C[k + 2] * 1280 - g.X[b]) > .01 || Math.abs(C[k + 3] * 720 - g.Y[b]) > .01) bad++;
        if (soft(g.X[i], g.Y[i], 640 + cx, 360 + cy, 190) > .5 || soft(g.X[i], g.Y[i], 640 - cx, 360 - cy, 150) > .5) near++;
    }
    for (let i = g.n * ctx.VN * 3; i < V.length; i++) if (V[i]) { bad++; break; }
    if (V.some(v => !(v >= -1.1 && v <= 1.1))) bad++;
}
console.log(saved.join("\n") + `\nwrong or stray geometry: ${bad} of ${tot} checked; share of points in the light: ${(100 * near / tot).toFixed(0)}%`);
