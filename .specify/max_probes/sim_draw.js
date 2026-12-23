// Runs draw_probe.js against a stand-in Max: its own software rasterizer does blending, depth and the bump texture. node sim_draw.js [fault] [short]
// fix runs the slowdown patch (build_draw.py --fix first)
// faults: clamp (sums stop at 1), nodepth, 8bit, half (16-bit floats), flip
const fs = require("fs"), vm = require("vm"), path = require("path"), W = 1280, H = 720, fault = process.argv[2] || "", DIR = path.join(__dirname, "../../scratch/probes/");
const M = {}; let id = 0, saved = [], node = {}, blend = 0, depth = 1, on = 0, which = 0, lap = 0, A = {}, B = {}, tex = null;
class JitterMatrix { constructor(a, type, ...d) { if (typeof a === "string") return M[a]; this.planecount = a; this.type = type; this.dim = d.flat(); if (this.dim.length === 1) this.dim.push(1); this.name = "m" + id++; M[this.name] = this; }
    copyarraytomatrix(a) { if (a.length !== this.planecount * this.dim[0] * this.dim[1]) throw new Error("matrix size " + a.length); this.a = a; } copymatrixtoarray(o) { o.set(this.a); } freepeer() { delete M[this.name]; } }
const put = (o, a) => { if (o === 0) A.v = M[a[1]].a; if (o === 1) A.c = M[a[1]].a; if (o === 2) a[0] === "blend_enable" ? blend = a[1] : depth = a[1]; if (o === 4) B.v = M[a[1]].a; if (o === 5) B.t = M[a[1]].a; if (o === 6) B.c = M[a[1]].a; if (o === 7) tex = M[a[1]]; if (o === 8) on = a[1]; if (o === 9) lap = a[2]; if (o === 10) which = a[0]; };
let frames = 0; const ctx = { JitterMatrix, performance: { now: () => performance.now() + frames * 16.7 }, messagename: "", patcher: { filepath: "/x/y.maxpat" }, File: class { constructor() { saved = []; } writeline(l) { saved.push(l); } close() {} }, outlet: (o, ...a) => put(o, a),
    require: n => { if (n.startsWith("f_probe_lib")) return require(path.join(__dirname, "../../package/javascript/f_probe_lib.js")); if (n === "probe_lib_local") return require(DIR + n + ".js"); throw new Error("not found"); } };
vm.createContext(ctx); let src = fs.readFileSync(DIR + (fault === "fix" ? "fix_probe.js" : "draw_probe.js"), "utf8"); if (process.argv[3] === "short") src = src.replace("meanderTimer(300)", "meanderTimer(20)").replace(/Timer\((\d+|false|true), (20|40)\)/g, (m, a) => "Timer(" + a + ", 5)"); vm.runInContext(src + "\nthis.AT = () => at; this.JOBS = PLAN.length;", ctx);
const cap = new Float32Array(W * H * 4), Z = new Float32Array(W * H), q8 = fault === "8bit" ? v => Math.round(Math.min(1, v) * 255) / 255 : fault === "half" ? v => { if (!v) return 0; const e = Math.floor(Math.log2(Math.abs(v))), s = 2 ** (e - 10); return Math.round(v / s) * s; } : v => v;
const snap = (v, size) => Math.round((Math.fround(v) + 1) * size / 2 * 256), T = [0, 0, 0, 0];
function raster(V, C, U, add, dep) {
    cap.fill(0); Z.fill(-9);
    for (let k = 0; k < V.length / 9; k++) {
        let q = k * 9, I = [0, 1, 2], X = I.map(i => snap(V[q + i * 3], W)), Y = I.map(i => snap(-V[q + i * 3 + 1], H)), ar = (X[1] - X[0]) * (Y[2] - Y[0]) - (Y[1] - Y[0]) * (X[2] - X[0]); if (!ar) continue;
        if (ar < 0) { I = [0, 2, 1]; X = I.map(i => X[i]); Y = I.map(i => Y[i]); ar = -ar; }
        const a = [], b = [], c = []; for (let e = 0; e < 3; e++) { const i = (e + 1) % 3, j = (e + 2) % 3, dx = X[j] - X[i], dy = Y[j] - Y[i]; a.push(-dy * 256); b.push(dx * 256); c.push(dx * (128 - Y[i]) - dy * (128 - X[i]) - ((dy < 0 || (dy === 0 && dx > 0)) ? 0 : 1)); }
        for (let y = Math.max(0, Math.floor(Math.min(...Y) / 256 - 0.5)); y <= Math.min(H - 1, Math.max(...Y) / 256); y++) for (let x = Math.max(0, Math.floor(Math.min(...X) / 256 - 0.5)); x <= Math.min(W - 1, Math.max(...X) / 256); x++) {
            const w = [0, 1, 2].map(e => (a[e] * x + b[e] * y + c[e])); if (w[0] < 0 || w[1] < 0 || w[2] < 0) continue; const s = w[0] + w[1] + w[2], i = y * W + x, m = (P, n, z) => (P[(k * 3 + I[0]) * n + z] * w[0] + P[(k * 3 + I[1]) * n + z] * w[1] + P[(k * 3 + I[2]) * n + z] * w[2]) / s;
            if (dep && fault !== "nodepth") { const z = Math.fround(m(V, 3, 2)); if (z <= Z[i]) continue; Z[i] = z; }
            let g = 1; if (U) { const N = tex.dim[0], u = m(U, 2, 0) * N - 0.5, v = m(U, 2, 1) * N - 0.5, iu = Math.max(0, Math.min(N - 2, Math.floor(u))), iv = Math.max(0, Math.min(N - 2, Math.floor(v))), f = Math.max(0, Math.min(1, u - iu)), h = Math.max(0, Math.min(1, v - iv)), G = (p, r) => tex.a[(r * N + p) * 4]; g = (G(iu, iv) * (1 - f) + G(iu + 1, iv) * f) * (1 - h) + (G(iu, iv + 1) * (1 - f) + G(iu + 1, iv + 1) * f) * h; }
            const o = k * 12 + I[0] * 4, r = [cap[i * 4 + 1], cap[i * 4 + 2], cap[i * 4 + 3], cap[i * 4]]; for (let z = 0; z < 4; z++) { let v = C[o + z] * g + (add ? r[z] : 0); if (fault === "clamp") v = Math.min(1, v); T[z] = q8(v); } cap[i * 4 + 1] = T[0]; cap[i * 4 + 2] = T[1]; cap[i * 4 + 3] = T[2]; cap[i * 4] = T[3];
        }
    }
    if (fault === "flip") for (let y = 0; y < H / 2; y++) { const t = cap.slice(y * W * 4, (y + 1) * W * 4); cap.copyWithin(y * W * 4, (H - 1 - y) * W * 4, (H - y) * W * 4); cap.set(t, (H - 1 - y) * W * 4); }
}
const give = (n, a, w, h) => { const m = new JitterMatrix(4, "float32", w, h); m.a = a; ctx.messagename = n; ctx.anything("jit_matrix", m.name); m.freepeer(); };
const soft = (x, y, cx, cy, r) => { const q = Math.max(0, Math.min(1, (r + 50 - Math.hypot(x - cx, y - cy)) / 100)); return q * q * (3 - 2 * q); }, F = new Float32Array(64 * 36 * 4);
let since = 0, stop = fault && fault !== "fix" ? 9 : 99;
for (let f = 0; f < 60000 && !(saved.at(-1) || "").startsWith("ALL DONE") && ctx.AT() < stop; f++) {
    const cx = 330 * Math.cos(2 * Math.PI * lap), cy = 150 * Math.sin(2 * Math.PI * lap); if (ctx.AT() >= 13 || fault === "fix" || !f) { for (let j = 0; j < 36; j++) for (let i = 0; i < 64; i++) { const x = i * 20 + 10, y = j * 20 + 10; F[(j * 64 + i) * 4 + 1] = Math.max(soft(x, y, 640 + cx, 360 + cy, 190), soft(x, y, 640 - cx, 360 - cy, 150)); } give("pic", F, 64, 36); }
    frames++; ctx.bang(); since = on ? since + 1 : 0; if (since === 28) { which ? raster(B.v, B.c, B.t, true, false) : raster(A.v, A.c, null, !!blend, !!depth); give("cap", cap, W, H); }
}
console.log("== " + (fault || "all well") + "\n" + saved.join("\n"));
