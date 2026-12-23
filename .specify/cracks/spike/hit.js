// f_crack T002: does hitting the film at a point send cracks running, or only make a hole? And `wet`: the whole film closes and dries again. 2026-12-22, Claude, offline, Node (not Max).
// The film is gl_cracks.js, unchanged, at the module's defaults (Spacing 40, Bond .1, Width .3, Shrink .1, Dry .02, Run .5; two slow lights heal it). Everything below acts from outside it.
// THREE WAYS TO HIT, radius R = 90 px (an eighth of the frame height):
//   weak   links inside R lose 90% of their strength for one frame (the plan's P-6)
//   ring   a weakness runs outward to 3 R in .25 s, fading as it goes
//   dent   the surface under the film is pushed outward from the point and springs back, over .25 s
//   one    control: a single link is broken at the point; the film's own rule does the rest
// LIMITS, written before the first run. 12 hits (4 films x 3 places away from the lights), each against an untouched twin with the same random numbers.
//   H1 seen: the picture within 3 R of the point differs from the twin's by 10% within .5 s and 40% within 3 s (rms difference over the twin's std there), in at least 10 of 12
//   H2 runs: 1 s after the hit, new cracks joined to the hit reach at least 2 R from the point, in at least 10 of 12
//   H3 a star and not a hole: new cracks beyond R in at least 3 of 8 directions, in at least 10 of 12
//   H4 safe: a hit every .5 s for 30 s: finite, at most 6,000 line pieces, cracked share at most twice the twin's
//   H5 it recovers: 20 s after one hit the cracked share is within 15% of the twin's (mean over the 12)
//   W1 wet: no cracks left within .1 s, and the cracked share is back to 80% of the twin's within 8 s
// ADDED AFTER THE FIRST RUN (limits untouched): `fresh` measures the same hits on a film closed by `wet` .5, 1 or 1.5 s earlier, since in a cracked film every new crack soon meets an old one.
// Run: node .specify/cracks/spike/hit.js numbers | fresh | export      (export writes line pieces for hit_draw.py)
const fs = require("fs"), vm = require("vm"), path = require("path");
const ctx = { outlet() {}, messagename: "", JitterMatrix: class {} }; vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(__dirname, "gl_cracks.js"), "utf8") + "\nthis.K = { makeNet, advance, trace, flip };", ctx);
const { makeNet, advance, trace, flip } = ctx.K, W = 1280, H = 720, R = 90, CAP = 8000, LEN = 15;
const DEF = { spacing: 40, bond: .1, width: .3, shrink: .1, dry: .02, run: .5 };
const soft = (x, y, cx, cy, r) => { const q = Math.max(0, Math.min(1, (r + 50 - Math.hypot(x - cx, y - cy)) / 100)); return q * q * (3 - 2 * q); };
const lightAt = f => { const a = 2 * Math.PI * f / 1800, cx = 330 * Math.cos(a), cy = 150 * Math.sin(a); return (x, y) => Math.max(soft(x, y, 640 + cx, 360 + cy, 190), soft(x, y, 640 - cx, 360 - cy, 150)); };
const rng = s => { const f = () => { let q = f.s; q ^= q << 13; q >>>= 0; q ^= q >>> 17; q ^= q << 5; q >>>= 0; f.s = q; return q / 4294967296; }; f.s = s >>> 0 || 1; return f; };
const copy = g => { const c = {}; for (const k in g) c[k] = ArrayBuffer.isView(g[k]) ? g[k].slice() : g[k]; c.rnd = rng(g.rnd.s); return c; };

class Film {
    constructor(seed, set = {}) { this.o = { ...DEF, ...set }; this.g = makeNet(this.o.spacing, seed); this.g.rnd = rng(seed * 977 + 5); this.f = 0; this.hits = []; this.soak = 0; }
    twin() { const c = Object.create(Film.prototype); Object.assign(c, this, { g: copy(this.g), hits: this.hits.map(h => ({ ...h })) }); return c; }
    hit(how, x, y, s = 1) {
        const g = this.g;
        if (how === "one") { let b = 1e9, k = -1; for (let e = 0; e < g.m; e++) if (g.alive[e]) { const d = Math.hypot((g.X0[g.A[e]] + g.X0[g.B[e]]) / 2 - x, (g.Y0[g.A[e]] + g.Y0[g.B[e]]) / 2 - y); if (d < b) { b = d; k = e; } } flip(g, k, 0); }
        else this.hits.push({ how, x, y, s, t: 0 });
    }
    wet() { this.soak = 2; }
    step() {
        const g = this.g, light = lightAt(this.f++), weakers = [], X0 = g.X0, Y0 = g.Y0; let dents = 0;
        for (const h of this.hits) {
            if (h.how === "weak" && h.t < 1) weakers.push((x, y) => Math.hypot(x - h.x, y - h.y) < R ? 1 - .9 * h.s : 1);
            if (h.how === "ring") { const at = 3 * R * (h.t + 1) / LEN, wide = 3 * R / LEN * 1.5; weakers.push((x, y) => { const d = Math.hypot(x - h.x, y - h.y); return d <= at && d > at - wide ? 1 - .85 * h.s * (1 - .6 * d / (3 * R)) : 1; }); }
            if (h.how === "dent") {
                if (!dents++) { g.X0 = X0.slice(); g.Y0 = Y0.slice(); }
                const a = 16 * h.s * Math.sin(Math.PI * (h.t + .5) / LEN);
                for (let i = 0; i < g.n; i++) { const dx = X0[i] - h.x, dy = Y0[i] - h.y, d = Math.hypot(dx, dy) + 1e-6, q = a * d / R * Math.exp(1 - d / R) / d; g.X0[i] += q * dx; g.Y0[i] += q * dy; }
            }
            h.t++;
        }
        this.hits = this.hits.filter(h => h.t < LEN);
        const o = this.o, soak = this.soak > 0; if (soak) this.soak--;
        advance(g, { bond: o.bond, shrink: o.shrink, dry: o.dry, run: o.run, wet: (x, y) => soak || light(x, y) > .5,
            weak: weakers.length ? (x, y) => { let f = 1; for (const w of weakers) f *= w(x, y); return (f - .55) / 1.05; } : null });   // the script turns this back into strength times f
        g.X0 = X0; g.Y0 = Y0;
    }
    run(n) { for (let i = 0; i < n; i++) this.step(); return this; }
    lines() { const S = new Float64Array(CAP * 6), n = trace(this.g, this.o.width, S, CAP); return { S, n }; }
    share() { return this.g.broken / this.g.m; }
}

function raster(film, cx, cy, rad) {                                        // half size, only inside the circle
    const { S, n } = film.lines(), w = Math.ceil(rad) + 1, P = new Float64Array(w * w), ox = cx - rad, oy = cy - rad;
    for (let i = 0; i < n; i++) {
        const k = i * 6, ax = (S[k] - ox) / 2, ay = (S[k + 1] - oy) / 2, bx = (S[k + 2] - ox) / 2, by = (S[k + 3] - oy) / 2, r = Math.max(S[k + 4], S[k + 5]) / 2 + .5, q = r + 1, dx = bx - ax, dy = by - ay, L = dx * dx + dy * dy + 1e-9;
        for (let y = Math.max(0, Math.floor(Math.min(ay, by) - q)); y <= Math.min(w - 1, Math.max(ay, by) + q); y++) for (let x = Math.max(0, Math.floor(Math.min(ax, bx) - q)); x <= Math.min(w - 1, Math.max(ax, bx) + q); x++) {
            const t = Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / L)), d = Math.hypot(x - ax - t * dx, y - ay - t * dy); P[y * w + x] = Math.max(P[y * w + x], Math.max(0, Math.min(1, r + .5 - d)));
        }
    }
    const out = []; for (let y = 0; y < w; y++) for (let x = 0; x < w; x++) if (Math.hypot(x * 2 - rad, y * 2 - rad) < rad) out.push(P[y * w + x]); return out;
}
const differ = (a, b) => { let m = 0, d = 0, v = 0; for (const q of b) m += q; m /= b.length; for (let i = 0; i < a.length; i++) { d += (a[i] - b[i]) ** 2; v += (b[i] - m) ** 2; } return Math.sqrt(d / (v + 1e-9)); };

function spread(film, twin, x, y) {                                         // new cracks joined to the hit: farthest reach in R, directions beyond R, how many
    const g = film.g, near = new Map(), at = new Map(); let n = 0;
    for (let e = 0; e < g.m; e++) if (!g.alive[e] && twin.g.alive[e]) {
        n++; const u = g.T0[e], v = g.T1[e] >= 0 ? g.T1[e] : g.nt + e;
        for (const t of [u, v]) if (!at.has(t)) { near.set(t, []); at.set(t, t < g.nt ? [(g.X0[g.TA[t]] + g.X0[g.TB[t]] + g.X0[g.TC[t]]) / 3 - x, (g.Y0[g.TA[t]] + g.Y0[g.TB[t]] + g.Y0[g.TC[t]]) / 3 - y] : [(g.X0[g.A[e]] + g.X0[g.B[e]]) / 2 - x, (g.Y0[g.A[e]] + g.Y0[g.B[e]]) / 2 - y]); }
        near.get(u).push(v); near.get(v).push(u);
    }
    const seen = new Set(), todo = []; for (const [t, p] of at) if (Math.hypot(...p) < R) { seen.add(t); todo.push(t); }
    let far = 0; const dirs = new Set();
    while (todo.length) { const t = todo.pop(), p = at.get(t), d = Math.hypot(...p); far = Math.max(far, d); if (d > R) dirs.add(Math.floor((Math.atan2(p[1], p[0]) / Math.PI + 1) * 4) % 8); for (const q of near.get(t)) if (!seen.has(q)) { seen.add(q); todo.push(q); } }
    return { far: far / R, dirs: dirs.size, n };
}
function places(film, k, seed, lit) {
    const r = rng(seed * 31 + 7), out = []; for (let i = 0; i < 40; i++) r();
    for (let i = 0; i < 9999 && out.length < k; i++) { const x = 230 + r() * (W - 460), y = 180 + r() * (H - 360); let hi = 0; for (let f = 0; f <= 60; f += 30) hi = Math.max(hi, lightAt(film.f + f)(x, y)); if (lit ? lightAt(film.f)(x, y) > .9 : hi < .05) if (out.every(p => Math.hypot(p[0] - x, p[1] - y) > 150)) out.push([x, y]); }
    return out;
}
const med = a => a.slice().sort((p, q) => p - q)[a.length >> 1], fix = (a, d = 2) => a.map(v => v.toFixed(d)).join(" ");

function numbers(set = {}, title = "defaults", lit = false, hows = ["weak", "ring", "dent", "one"], ss = [1, .5]) {
    const ready = [1, 2, 3, 4].map(s => new Film(s, set).run(1500 + 170 * s)); console.log(`\n== ${title}${lit ? ", hits in the light" : ""}: cracked ${fix(ready.map(f => f.share() * 100), 1)} % before the hit`);
    for (const how of hows) for (const s of how === "one" ? [1] : ss) {
        const A = [], back = [], shares = [];
        ready.forEach((base, i) => { for (const [x, y] of places(base, 3, i + 1, lit)) {
            const a = base.twin(), b = base.twin(); a.hit(how, x, y, s); let t10 = 99, t40 = 99, sp = null, d3 = 0;
            for (let f = 1; f <= 1200; f++) { a.step(); b.step(); if (f <= 180 && f % 3 === 0) { const d = differ(raster(a, x, y, 3 * R), raster(b, x, y, 3 * R)); if (d >= .1 && t10 > 9) t10 = f / 60; if (d >= .4 && t40 > 9) t40 = f / 60; d3 = d; } if (f === 60) sp = spread(a, b, x, y); }
            A.push({ t10, t40, d3, ...sp }); shares.push(a.share() / b.share());
        } });
        const N = A.length, ok = q => A.filter(q).length, p = k => k >= Math.ceil(N * 10 / 12) ? "PASS" : "MISS", h1 = ok(a => a.t10 <= .5 && a.t40 <= 3), h2 = ok(a => a.far >= 2), h3 = ok(a => a.dirs >= 3), m = shares.reduce((u, v) => u + v) / N;
        console.log(`${how} ${s}: H1 ${p(h1)} ${h1}/${N} (10% at ${med(A.map(a => a.t10)).toFixed(2)} s, 40% at ${med(A.map(a => a.t40)).toFixed(2)} s, at 3 s ${med(A.map(a => a.d3)).toFixed(2)}) | H2 ${p(h2)} ${h2}/${N} reach ${fix(A.map(a => a.far), 1)} | H3 ${p(h3)} ${h3}/${N} directions ${A.map(a => a.dirs).join(" ")} | new links ${med(A.map(a => a.n))} | H5 ${Math.abs(m - 1) <= .15 ? "PASS" : "MISS"} share after 20 s ${m.toFixed(2)} of twin`);
    }
}
function beating() {
    for (const how of ["weak", "ring", "dent"]) { const a = new Film(5).run(1500), b = a.twin(), r = rng(99); let most = 0, top = 0, bad = false;
        for (let f = 0; f < 1800; f++) { if (f % 30 === 0) a.hit(how, r() * W, r() * H, 1); a.step(); b.step(); most = Math.max(most, a.lines().n); top = Math.max(top, a.share() / b.share()); if (f % 60 === 0) for (let i = 0; i < a.g.n; i++) if (!(Math.abs(a.g.X[i] - a.g.X0[i]) < 240)) bad = true; }
        console.log(`H4 ${how}: ${!bad && most <= 6000 && top <= 2 ? "PASS" : "MISS"} most pieces ${most}, cracked at most ${top.toFixed(2)} of twin${bad ? ", points ran away" : ""}`); }
}
function soaking() {
    for (const s of [1, 2, 3, 4]) { const a = new Film(s).run(1500 + 170 * s), b = a.twin(); a.wet(); let gone = 99, back = 99; for (let f = 1; f <= 900; f++) { a.step(); b.step(); if (a.g.broken === 0 && gone > 9) gone = f / 60; if (a.share() >= .8 * b.share() && gone < 9 && back > 90) back = f / 60; }
        console.log(`W1 film ${s}: ${gone <= .1 && back <= 8 ? "PASS" : "MISS"} closed at ${gone.toFixed(2)} s, back at ${back.toFixed(1)} s`); }
}
function fresh() {
    for (const wait of [30, 60, 90]) for (const how of ["weak", "ring", "dent"]) { const A = [], before = [];
        for (const s of [1, 2, 3, 4]) { const base = new Film(s).run(1500 + 170 * s); base.wet(); base.run(wait); before.push(base.share() * 100);
            for (const [x, y] of places(base, 3, s, false)) { const a = base.twin(), b = base.twin(); a.hit(how, x, y, 1); a.run(15); b.run(15); const q = spread(a, b, x, y); a.run(45); b.run(45); A.push([q, spread(a, b, x, y)]); } }
        const ok = f => A.filter(f).length; console.log(`${how}, ${wait / 60} s after wet (cracked ${fix(before, 1)} %): after .25 s reach ${fix(A.map(q => q[0].far), 1)}, directions ${A.map(q => q[0].dirs).join(" ")} | after 1 s reach 2 R in ${ok(q => q[1].far >= 2)}/12, 3 directions in ${ok(q => q[1].dirs >= 3)}/12, ${fix(A.map(q => q[1].far), 1)}`); }
}
// One film for the clip: 60 fps, moves by [frame, what, x, y]; line pieces, the lights and hit marks per frame
const SHOTS = [
    { t: "Cracked film, ring", how: "ring", at: [[60], [150], [240], [300], [360]] },
    { t: "Cracked film, dent", how: "dent", at: [[60], [150], [240], [300], [360]] },
    { t: "Close it, then hit it: ring", how: "ring", at: [[60, 1], [180, 1], [300, 1]], n: 480 },
    { t: "Close it, then hit it: dent", how: "dent", at: [[60, 1], [180, 1], [300, 1]], n: 480 },
    { t: "A ring every half second", how: "ring", at: [30, 60, 90, 120, 150, 180, 210, 240, 270, 300, 330, 360].map(f => [f]), n: 540 }];
function exportAll(out) {
    const meta = [], fd = fs.openSync(out + ".bin", "w");
    SHOTS.forEach((sh, k) => { const a = new Film(k < 2 ? 1 : k < 4 ? 2 : 3).run(1670), P = places(a, 12, k < 2 ? 1 : k < 4 ? 2 : 3, false); let j = 0;
        for (let f = 0; f < (sh.n || 450); f++) { const marks = [];
            for (const [at, wet] of sh.at) { if (wet && f === at) { a.wet(); marks.push("wet"); } if (f === at + (wet ? 30 : 0)) { const [x, y] = P[j++ % P.length]; a.hit(sh.how, x, y, 1); marks.push([x, y]); } }
            a.step(); const { S, n } = a.lines(); fs.writeSync(fd, Buffer.from(Float32Array.from(S.subarray(0, n * 6)).buffer)); const c = 2 * Math.PI * (a.f - 1) / 1800; meta.push({ k, n, marks, l: [330 * Math.cos(c), 150 * Math.sin(c)] }); } });
    fs.closeSync(fd); fs.writeFileSync(out + ".json", JSON.stringify({ shots: SHOTS.map(s => s.t), meta }));
}
module.exports = { Film, lightAt, places, R, W, H };
if (require.main === module) {
    if (process.argv[2] === "numbers") { numbers(); numbers({}, "defaults", true, ["ring", "dent"], [1]); numbers({ spacing: 22, bond: .05, width: 1 }, "the scratch patch's settings", false, ["weak", "ring", "dent"], [1]); beating(); soaking(); }
    if (process.argv[2] === "fresh") fresh();
    if (process.argv[2] === "export") exportAll(process.argv[3]);
}
