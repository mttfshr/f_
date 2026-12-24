// Runs package/javascript/f_crack.js in Node with a stand-in for JitterMatrix, outlet(), require() and the clock.  Called by test_crack.py:
//   node run_script.js '<json job>'
// job.do:
//   same   seed, frames: the film and its lines against the spike's (.specify/cracks/spike/gl_cracks.js) at the same settings; Steer is
//          stronger here than in the spike (1.45 for 1.05), so the spike is given a brighter picture to match
//   play   the whole script.  aspect, fps, secs, set {control: value}, at {seconds: [[message, ...args], ...]}, pic: "lights" (two, going
//          round in 30 s), "halves" (left dark, right bright), "black" (what the module sends when nothing is patched), "nan", or null; marks [seconds]: when to record the cracked share; mesh: a
//          path to save the last frame's line mesh to; field: the same for the film's mesh, its points and links
//          tick: ms the clock gains each time it is read, so that building takes several frames, as in Max
//   hits   seed, size, wait: three hits, wait seconds after wet, each against the same film left alone
const fs = require("fs"), vm = require("vm"), path = require("path");
const ROOT = path.join(__dirname, "../../.."), JS = path.join(ROOT, "package/javascript"), H = 720;

function load(clock) {
    const reg = {}, out = [], lib = n => { if (n !== "f_lines") throw Error("no file " + n); return require(path.join(JS, "f_lines.js")); };
    let id = 0;
    class JitterMatrix {
        constructor(planes, type, ...d) {
            if (typeof planes === "string") return reg[planes];
            this.planecount = planes; this.type = type; this.dim = d.length > 1 ? d : d[0]; this.name = "m" + id++;
            this.data = new Float32Array(planes * d.reduce((a, b) => a * b));
            reg[this.name] = this;
        }
        copymatrixtoarray(a) { if (a.length !== this.data.length) throw Error("size"); a.set(this.data); }
        copyarraytomatrix(a) { if (a.length !== this.data.length) throw Error("size"); this.data.set(a); }
        freepeer() { delete reg[this.name]; }
    }
    const box = { JitterMatrix, require: lib, Date: { now: () => Math.floor(clock.t += clock.tick || 0) }, outlet: (o, ...a) => out.push([o, ...a]) };
    vm.createContext(box);
    vm.runInContext(fs.readFileSync(path.join(JS, "f_crack.js"), "utf8") + "\nthis.K = { makeFilm: (W, h, seed) => { const it = makeNet(W, h, seed); let r = it.next(), n = 1; while (!r.done) { r = it.next(); n++; } return makeFilm(r.value); }, makeTracer, dryness, state: () => ({ film, segs, S, V: lineSheet.V, C: lineSheet.C, W, lineSheet, fieldSheet, tear }) };", box, { filename: "f_crack.js" });
    return { box, reg, out, JitterMatrix };
}
const seeded = s => { s = s >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; };
const soft = (x, y, cx, cy, r) => { const q = Math.max(0, Math.min(1, (r + 50 - Math.hypot(x - cx, y - cy)) / 100)); return q * q * (3 - 2 * q); };
// A moving picture: two lights going round, smaller in a narrow frame
function lights(lap, W) { const a = 2 * Math.PI * lap, s = Math.min(W, H) / H, cx = .258 * W * Math.cos(a), cy = .208 * H * Math.sin(a); return (x, y) => Math.max(soft(x / s, y / s, (W / 2 + cx) / s, (H / 2 + cy) / s, 190), soft(x / s, y / s, (W / 2 - cx) / s, (H / 2 - cy) / s, 150)); }

function inFrame(g, e) { return g.MX[e] > 0 && g.MX[e] < g.W && g.MY[e] > 0 && g.MY[e] < H; }
function centers(g, e) { const c = t => [(g.X0[g.TA[t]] + g.X0[g.TB[t]] + g.X0[g.TC[t]]) / 3, (g.Y0[g.TA[t]] + g.Y0[g.TB[t]] + g.Y0[g.TC[t]]) / 3], v = g.T1[e]; return [c(g.T0[e]), v >= 0 ? c(v) : [g.MX[e], g.MY[e]]]; }
function connected(g) {                              // share of crack length, in the frame, in cracks of 5 links or more
    const up = new Map(), find = v => { while (up.get(v) !== v) v = up.get(v); return v; }, E = [];
    for (let e = 0; e < g.m; e++) if (!g.alive[e]) { const u = g.T0[e], v = g.T1[e] < 0 ? g.nt + e : g.T1[e]; for (const q of [u, v]) if (!up.has(q)) up.set(q, q); up.set(find(u), find(v)); E.push(e); }
    const c = new Map(); for (const e of E) { const f = find(g.T0[e]); c.set(f, (c.get(f) || 0) + 1); }
    let a = 0, b = 0; for (const e of E) if (inFrame(g, e)) { const [p, q] = centers(g, e), L = Math.hypot(p[0] - q[0], p[1] - q[1]); b += L; if (c.get(find(g.T0[e])) >= 5) a += L; }
    return b ? a / b : 0;
}
function directions(g) { const h = new Array(12).fill(0); for (let e = 0; e < g.m; e++) if (!g.alive[e] && inFrame(g, e)) { const [p, q] = centers(g, e), dx = p[0] - q[0], dy = p[1] - q[1]; h[Math.floor((Math.atan2(dy, dx) / Math.PI + 2) * 12) % 12] += Math.hypot(dx, dy); } return h; }
function through(g) {                                // where exactly two cracked links meet: the share where one runs in and one out, and of those, where the one going out broke later
    const ends = new Map(); for (let e = 0; e < g.m; e++) if (!g.alive[e]) for (const [v, d] of [[g.T0[e], g.ran[e]], [g.T1[e], -g.ran[e]]]) if (v >= 0) ends.set(v, [...(ends.get(v) || []), [d, g.BORN[e]]]);
    let n = 0, on = 0, later = 0; for (const q of ends.values()) if (q.length === 2) { n++; if (q[0][0] !== q[1][0]) { on++; const [out, into] = q[0][0] > 0 ? q : [q[1], q[0]]; later += out[1] >= into[1]; } }
    return [on / n, later / on];
}
function freshAt(g) { let n = 0, x = 0, y = 0; for (let e = 0; e < g.m; e++) if (!g.alive[e] && g.now - g.BORN[e] < .3) { n++; x += g.MX[e]; y += g.MY[e]; } return n ? [n, x / n, y / n] : [0, 0, 0]; }
function apart(a, b) { let i = 0, u = 0; for (let e = 0; e < a.length; e++) { i += !a[e] && !b[e]; u += !a[e] || !b[e]; } return u ? 1 - i / u : 0; }

function same(q) {
    const old = { outlet() {}, messagename: "", JitterMatrix: class {} }; vm.createContext(old);
    vm.runInContext(fs.readFileSync(path.join(ROOT, ".specify/cracks/spike/gl_cracks.js"), "utf8") + "\nthis.K = { makeNet, advance, trace };", old);
    const { K } = load({ t: 0 }).box, W = 1280, a = old.K.makeNet(q.spacing, q.seed), film = K.makeFilm(W, q.spacing, q.seed), b = film.g, trace = K.makeTracer(b);
    const pw = 64, ph = 36, pic = { a: new Float32Array(pw * ph), w: pw, h: ph }, A = new Float64Array(8000 * 6), B = new Float64Array(8000 * 8), res = { points: 0, links: 0, pieces: 0, n: 0, broken: 0, sizes: a.n === b.n && a.m === b.m ? 0 : 1 };
    for (let f = 0; f < q.frames; f++) {
        const L = lights(f / 1800, W); for (let j = 0; j < ph; j++) for (let i = 0; i < pw; i++) pic.a[j * pw + i] = L((i + .5) * 20, (j + .5) * 20);
        const at = (x, y) => { let fx = Math.max(0, Math.min(pw - 1.001, x * pw / W - .5)), fy = Math.max(0, Math.min(ph - 1.001, y * ph / H - .5)); const i = fx | 0, j = fy | 0, u = fx - i, v = fy - j, k = j * pw + i, P = pic.a; return Math.max(0, Math.min(1, .5 + 2 * ((P[k] * (1 - u) + P[k + 1] * u) * (1 - v) + (P[k + pw] * (1 - u) + P[k + pw + 1] * u) * v - .5))); };
        const wet = (x, y) => at(x, y) > .5;
        old.K.advance(a, { bond: q.bond, shrink: q.shrink, dry: .02, run: q.run, wet, weak: q.steer ? (x, y) => at(x, y) * 1.45 / 1.05 : null });
        film.step({ bond: q.bond, shrink: q.shrink, creep: .02, run: q.run, heal: 1, steer: q.steer, level: .5 }, pic, 1);
        if (f % 50 === 49) {
            for (let i = 0; i < a.n; i++) res.points = Math.max(res.points, Math.abs(a.X[i] - b.X[i]), Math.abs(a.Y[i] - b.Y[i]));
            for (let e = 0; e < a.m; e++) res.links += a.alive[e] !== b.alive[e];
            const n = old.K.trace(a, .7, A, 8000), m = trace(.7, B, 8000); res.n = Math.max(res.n, n); res.broken = Math.max(res.broken, a.broken); res.pieces = Math.max(res.pieces, Math.abs(n - m));
            for (let i = 0; i < Math.min(n, m); i++) {       // a piece may run the other way here
                const off = o => Math.max(...[0, 1, 2, 3, 4, 5].map(k => Math.abs(A[6 * i + k] - B[8 * i + o[k]]))); res.pieces = Math.max(res.pieces, Math.min(off([0, 1, 2, 3, 4, 5]), off([2, 3, 0, 1, 5, 4])));
            }
        }
    }
    return res;
}

function play(q) {
    const clock = { t: 5000, tick: q.tick }, w = load(clock), { box, out, reg } = w, W = Math.round(H * q.aspect), pw = Math.round(48 * Math.sqrt(q.aspect)), ph = Math.round(48 / Math.sqrt(q.aspect)), pic = new w.JitterMatrix(4, "float32", pw, ph);
    box.Math; vm.runInContext("Math", box).random = seeded(q.seed || 7);
    const res = { shares: [], fresh: [], bad: 0, most: 0, widest: 0, lit: 0, dark: 0, texts: [], times: {} }, frames = Math.round(q.secs * q.fps), marks = (q.marks || []).map(s => Math.round(s * q.fps)), at = {}; for (const s in q.at || {}) at[Math.round(s * q.fps)] = q.at[s];
    let l1 = 0, l0 = 0, d1 = 0, d0 = 0, keep = null, ms = 0, build = 0, timed = 0; const all = [];
    for (const k in q.set || {}) box[k](q.set[k]);
    box.dim(Math.round(1080 * q.aspect), 1080);
    for (let f = 1; f <= frames; f++) {
        if (q.pic) {
            const L = q.pic === "lights" ? lights(f / q.fps / 30, W) : q.pic === "halves" ? x => x < W / 2 ? 0 : 1 : q.pic === "black" ? () => 0 : () => NaN;
            for (let j = 0; j < ph; j++) for (let i = 0; i < pw; i++) pic.data[(j * pw + i) * 4 + 1] = L((i + .5) * W / pw, (j + .5) * H / ph);
            box.jit_matrix(pic.name);
        }
        for (const [name, ...a] of at[f] || []) box[name](...a);
        clock.t += 1000 / q.fps; out.length = 0;
        const t = process.hrtime.bigint(); box.bang(); const d = Number(process.hrtime.bigint() - t) / 1e6;
        if (f === 1) build = d; else if (f > frames / 2) { all.push(d); }
        const { film, segs, S, lineSheet, fieldSheet, tear } = box.K.state(); if (!film) { res.waited = f; continue; } const g = film.g; res.most = Math.max(res.most, segs);
        for (const [o, m, n, v] of out) { if (o === 4) res.texts.push(n || ""); if (o === 5) res.timing = [m, n, v]; }
        const mv = reg[out.find(x => x[0] === 0)[2]]; if (mv.data.length !== lineSheet.room * 3) res.bad++;
        const fv = reg[out.find(x => x[0] === 2)[2]], fc = reg[out.find(x => x[0] === 3)[2]], nf = tear.count(); if (fv.data.length !== fieldSheet.room * 3 || fc.data.length !== fieldSheet.room * 4) res.bad++;
        if (f % 30 === 0) {
            let far = 0; for (let i = 0; i < g.n; i++) { const m = Math.hypot(g.X[i] - g.X0[i], g.Y[i] - g.Y0[i]); if (!(m <= far)) far = m; } if (!Number.isFinite(far)) res.bad++; res.widest = Math.max(res.widest, far / g.h);
            let b = 0; for (let e = 0; e < g.m; e++) b += !g.alive[e]; if (b !== g.broken) res.bad++;
            for (let i = 0; i < segs * 8; i++) if (!Number.isFinite(S[i])) { res.bad++; break; }
            for (let i = 0; i < mv.data.length; i++) if (!Number.isFinite(mv.data[i]) || (i >= segs * 84 * 3 && mv.data[i])) { res.bad++; break; }
            for (let i = 0; i < fv.data.length; i++) if (!Number.isFinite(fv.data[i]) || (i >= nf * 3 && fv.data[i])) { res.bad++; break; }
            for (let i = 0; i < nf * 4; i++) if (!(fc.data[i] >= .3 && fc.data[i] <= 1)) { res.bad++; break; }
            if (q.pic && f > frames / 3) for (let e = 0; e < g.m; e++) if (inFrame(g, e)) { const v = q.pic === "lights" ? g.LIT[e] > .5 : g.MX[e] > W / 2, L = g.L0[e]; if (v) { l1 += L; if (!g.alive[e]) l0 += L; } else { d1 += L; if (!g.alive[e]) d0 += L; } }
        }
        if (marks.includes(f)) { res.shares.push(g.broken / g.m); let b = 0; for (let i = 0; i < segs; i++) b = Math.max(b, S[8 * i + 6], S[8 * i + 7]); res.fresh.push([b, g.now, freshAt(g)]); }
        if (f === frames - Math.round(q.secs / 3 * q.fps)) keep = g.alive.slice();
        if (f === frames) { res.connected = connected(g); res.directions = directions(g); res.changed = keep && keep.length === g.m ? apart(keep, g.alive) : 1; res.share = g.broken / g.m; res.through = through(g); res.n = g.n; res.m = g.m; res.W = g.W; res.h = g.h; }
    }
    all.sort((a, b) => a - b); res.ms = all[all.length >> 1]; res.ms99 = all[all.length * .99 | 0]; res.build = build; res.lit = l1 ? l0 / l1 : 0; res.dark = d1 ? d0 / d1 : 0;
    if (q.field) {
        const { film, fieldSheet, tear } = box.K.state(), g = film.g, F = a => Buffer.from(Float32Array.from(a).buffer), n = tear.count();
        fs.writeFileSync(q.field, Buffer.concat([F(fieldSheet.V.subarray(0, n * 3)), F(fieldSheet.C.subarray(0, n * 4)), F(g.X), F(g.Y), F(g.X0), F(g.Y0), F(g.A), F(g.B), F(g.alive)])); res.corners = n;
    }
    if (q.mesh) { const { segs, S, V, C, film } = box.K.state(), g = film.g, F = a => Buffer.from(Float32Array.from(a).buffer), n = segs; fs.writeFileSync(q.mesh, Buffer.concat([F(S.subarray(0, n * 8)), F(V.subarray(0, n * 84 * 3)), F(C.subarray(0, n * 84 * 4)), F(g.MX), F(g.MY), F(g.LIT), F(Array.from({ length: pw * ph }, (_, i) => pic.data[i * 4 + 1]))])); res.pic = [pw, ph]; res.segs = n; }
    return res;
}

function hits(q) {                                   // reach in hit radii and directions beyond one radius, of the new cracks joined to the hit, a second after it
    const W = 1280, R = 90, wait = Math.round(q.wait * 60), at0 = 1500 + 170 * q.seed, rnd = seeded(q.seed * 31 + 7), P = [];
    const run = (x, y) => {
        const { K } = load({ t: 0 }).box, film = K.makeFilm(W, 40, q.seed), pic = { a: new Float32Array(64 * 36), w: 64, h: 36 };
        for (let f = 0; f < at0 + wait + 60; f++) {
            const L = lights(f / 1800, W); for (let j = 0; j < 36; j++) for (let i = 0; i < 64; i++) pic.a[j * 64 + i] = L((i + .5) * 20, (j + .5) * 20);
            if (f === at0) film.wet(); if (f === at0 + wait && x !== undefined) film.hit(x, y, q.size);
            film.step({ bond: .1, shrink: .1, creep: .02, run: .5, heal: 1, steer: 0, level: .5 }, pic, 1);
        }
        return film.g;
    };
    for (let i = 0; i < 9999 && P.length < 3; i++) { const x = 230 + rnd() * (W - 460), y = 180 + rnd() * (H - 360); let hi = 0; for (const f of [0, 30, 60]) hi = Math.max(hi, lights((at0 + wait + f) / 1800, W)(x, y)); if (hi < .05 && P.every(p => Math.hypot(p[0] - x, p[1] - y) > 150)) P.push([x, y]); }
    const twin = run();
    return P.map(([x, y]) => {
        const g = run(x, y), near = new Map(), at = new Map();
        for (let e = 0; e < g.m; e++) if (!g.alive[e] && twin.alive[e]) { const u = g.T0[e], v = g.T1[e] >= 0 ? g.T1[e] : g.nt + e, c = centers(g, e); [u, v].forEach((t, i) => { if (!at.has(t)) { near.set(t, []); at.set(t, [c[i][0] - x, c[i][1] - y]); } }); near.get(u).push(v); near.get(v).push(u); }
        const seen = new Set(), todo = [], dirs = new Set(); let far = 0; for (const [t, p] of at) if (Math.hypot(...p) < R) { seen.add(t); todo.push(t); }
        while (todo.length) { const t = todo.pop(), p = at.get(t), d = Math.hypot(...p); far = Math.max(far, d); if (d > R) dirs.add(Math.floor((Math.atan2(p[1], p[0]) / Math.PI + 1) * 4) % 8); for (const u of near.get(t)) if (!seen.has(u)) { seen.add(u); todo.push(u); } }
        return [far / R, dirs.size];
    });
}
const q = JSON.parse(process.argv[2]);
console.log(JSON.stringify({ same, play, hits }[q.do](q)));
