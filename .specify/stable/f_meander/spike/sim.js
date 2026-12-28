// Runs lz_lines.js against a stand-in Max: rasterizes its triangles with a depth buffer and feeds the readbacks. node sim.js [fault]
const fs = require("fs"), vm = require("vm"), W = 1280, H = 720, fault = process.argv[2] || "";
const M = {}; let id = 0;
class JitterMatrix {
    constructor(a, type, n) { if (typeof a === "string") return M[a]; this.planecount = a; this.dim = Array.isArray(n) ? n : [n]; this.name = "m" + id++; M[this.name] = this; }
    copyarraytomatrix(a) { this.a = a; } copymatrixtoarray(o) { o.set(this.a); } freepeer() { delete M[this.name]; }
}
const wrong = new Set(); let V, C, depth = 1, rad = 12, on = 1, saved = [];
const ctx = { JitterMatrix, Math, Date, Float32Array, messagename: "", patcher: { filepath: "/x/y.maxpat" }, console,
    File: class { constructor() { this.eof = 0; } writeline(l) { saved.push(l); } close() {} },
    outlet: (o, ...a) => { if (o === 0) V = M[a[1]].a; if (o === 1) C = M[a[1]].a; if (o === 2) depth = a[1]; if (o === 3) rad = a[2]; if (o === 4) on = a[1]; } };
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(__dirname + "/lz_lines.js", "utf8") + "\nthis.phaseOf = () => phase; this.tOf = () => t; this.WAITs = WAIT;", ctx);
const cap = new Float32Array(W * H * 4), Z = new Float32Array(W * H), comp = new Float32Array(W * H * 4);
function raster() {
    cap.fill(0); Z.fill(-9); comp.fill(0);
    for (let k = 0; k < V.length / 9; k++) {
        const q = k * 9, X = i => (V[q + i * 3] + 1) * W / 2, Y = i => (1 - V[q + i * 3 + 1]) * H / 2, z = i => V[q + i * 3 + 2];
        const x0 = X(0), y0 = Y(0), x1 = X(1), y1 = Y(1), x2 = X(2), y2 = Y(2), D = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0);
        if (Math.abs(D) < 1e-9) continue;
        for (let y = Math.max(0, Math.floor(Math.min(y0, y1, y2) - .5)); y < Math.min(H, Math.max(y0, y1, y2) + .5); y++)
            for (let x = Math.max(0, Math.floor(Math.min(x0, x1, x2) - .5)); x < Math.min(W, Math.max(x0, x1, x2) + .5); x++) {
                const px = x + .5, py = y + .5, b = ((px - x0) * (y2 - y0) - (x2 - x0) * (py - y0)) / D, c = ((x1 - x0) * (py - y0) - (px - x0) * (y1 - y0)) / D;
                if (b < -1e-6 || c < -1e-6 || b + c > 1 + 1e-6) continue;
                const zz = z(0) + b * (z(1) - z(0)) + c * (z(2) - z(0)), i = y * W + x;
                if (depth && fault !== "nodepth" && zz <= Z[i]) continue;
                Z[i] = zz;
                const e = C.subarray(k * 12, k * 12 + 4), g = fault === "clamp8" ? v => Math.round(v * 255) / 255 : v => v;
                cap[i * 4 + 1] = g(e[0]); cap[i * 4 + 2] = g(e[1]); cap[i * 4 + 3] = g(e[2]); cap[i * 4] = g(e[3]);
            }
    }
    for (let i = 0; i < W * H; i++) { const k = i * 4; if (!(cap[k] || cap[k + 1] || cap[k + 2] || cap[k + 3])) continue;
        const v = ctx.cover(ctx.segdist(i % W + .5, Math.floor(i / W) + .5, cap[k + 1] * W, cap[k + 2] * H, cap[k + 3] * W, cap[k] * H), rad);
        comp[k + 1] = comp[k + 2] = comp[k + 3] = v; comp[k] = 1; }
}
const give = (name, a) => { const m = new JitterMatrix(4, "float32", [W, H]); m.a = a; ctx.messagename = name; ctx.anything("jit_matrix", m.name); m.freepeer(); };
for (let f = 0; f < 2000 && !saved.length; f++) {
    ctx.bang();
    if (ctx.phaseOf() === "check" && on && V && ctx.tOf() === ctx.WAITs - 2) { raster(); if (fault === "flip") { const h = a => { const o = a.slice(); for (let y = 0; y < H; y++) a.set(o.subarray((H - 1 - y) * W * 4, (H - y) * W * 4), y * W * 4); }; h(cap); h(comp); } give("cap", cap); give("comp", comp); }
}
for (let i = 0; i < 30; i++) ctx.bang();
console.log("== " + (fault || "all well") + "\n" + saved.join("\n") + "\nplaying: " + (ctx.phaseOf() === "play"));
