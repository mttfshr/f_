// Runs package/javascript/f_branch.js in Node with a stand-in for JitterMatrix, outlet(), require() and the clock.  Called by test_branch.py:
//   node run_script.js '<json job>'
// job.do:
//   same   clip, frames, aspect 16:9: the tree against the one it came from (ideas/light_branches_speed.js, its class run as it stands): same
//          points, five roots, 4 steps in 1/30 s, no limit on searches
//   play   the whole script.  aspect, fps, secs, seed, clip, set {control: value}, at {seconds: [[message, ...args], ...]}, marks [seconds]:
//          when to record; pause [at, seconds]: the clock jumps, as when Max was stopped; twin: a second script without `at`, and how different the two pictures are; mesh: a path to save the last frame to
// clips: null (nothing patched: the script's own lights), sweep (one light), calm (two, nearly still), trade (two, changing places every half second), black, nan, halves (right side bright),
//        flash (whole frame bright, dark, light by turns of 1.5 s), camera and handheld (30 fps files from ideas/light_branches_spike.py
//        export, local to Matt's machine; a missing file gives { missing: true })
const fs = require("fs"), vm = require("vm"), path = require("path");
const ROOT = path.join(__dirname, "../../.."), JS = path.join(ROOT, "package/javascript"), H = 720, PH = 90, SEG = .0085;

function load(clock) {
    const reg = {}, out = [], lib = n => { if (n !== "f_lines") throw Error("no file " + n); return require(path.join(JS, "f_lines.js")); };
    let id = 0;
    class JitterMatrix {
        constructor(planes, type, ...d) {
            if (typeof planes === "string") return reg[planes];
            this.planecount = planes; this.type = type; this.dim = d.length > 1 ? d : d[0]; this.name = "m" + id++;
            this.data = new Float32Array(planes * d.reduce((a, b) => a * b)); reg[this.name] = this;
        }
        copymatrixtoarray(a) { if (a.length !== this.data.length) throw Error("size"); a.set(this.data); }
        copyarraytomatrix(a) { if (a.length !== this.data.length) throw Error("size"); this.data.set(a); }
        freepeer() { delete reg[this.name]; }
    }
    const box = { JitterMatrix, require: lib, Date: { now: () => Math.floor(clock.t) }, outlet: (o, ...a) => out.push([o, ...a]) };
    vm.createContext(box);
    vm.runInContext(fs.readFileSync(path.join(JS, "f_branch.js"), "utf8") + "\nthis.K = { makeTree, makePoints, randomizer, state: () => ({ tree, segs, S, tipCount, E, branchSheet, tipSheet, A, own }) };", box, { filename: "f_branch.js" });
    return { box, reg, out, JitterMatrix };
}
const seeded = s => { s = s >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; };
const glow = (x, y, cx, cy, r) => Math.exp(-((x - cx) ** 2 + (y - cy) ** 2) / (2 * r * r));
const CLIPS = {
    sweep: (t, A) => { const cx = A / 2 + .365 * A * Math.sin(.8 * t), cy = .45 + .33 * Math.sin(1.36 * t), r = .14 * Math.min(1, Math.sqrt(A)); return (x, y) => glow(x, y, cx, cy, r); },
    calm: (t, A) => (x, y) => Math.max(glow(x, y, .28 * A + .03 * Math.sin(t), .35, .14), glow(x, y, .73 * A, .4 + .06 * Math.sin(1.3 * t), .16)),
    trade: (t, A) => { const k = Math.floor(2 * t) % 2; return (x, y) => glow(x, y, (k ? .25 : .76) * A, k ? .35 : .4, .14); },
    black: () => () => 0, nan: () => () => NaN, halves: (t, A) => x => x > A / 2 ? 1 : 0,
    flash: (t, A) => { const k = Math.floor(t / 1.5) % 3; return k === 0 ? () => 1 : k === 1 ? () => 0 : CLIPS.sweep(t, A); }
};
function source(clip, A) {                          // (t, a): fills a, 90 rows, with the brightness at t seconds
    const w = Math.round(PH * A);
    if (CLIPS[clip]) return (t, a) => { const f = CLIPS[clip](t, A); for (let j = 0; j < PH; j++) for (let i = 0; i < w; i++) a[j * w + i] = f((i + .5) / PH, (j + .5) / PH); };
    const p = path.join(ROOT, "scratch/experiments/look/speed", clip + ".bin");
    if (!fs.existsSync(p)) return null;
    const b = fs.readFileSync(p), all = new Float32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.length)), n = all.length / 14400, f = (t, a) => a.set(all.subarray(Math.min(n - 1, Math.floor(t * 30 + 1e-6)) * 14400).subarray(0, 14400));
    f.secs = n / 30; return f;
}

function original(points) {                         // the class of ideas/light_branches_speed.js, given these points
    const text = fs.readFileSync(path.join(ROOT, "ideas/light_branches_speed.js"), "utf8"), cutAt = text.indexOf("const FIVE"), open = "(function (Math", from = text.indexOf(open);
    const bytes = Buffer.from(Float64Array.from([...points.x, ...points.y, ...points.lev]).buffer);
    return Function("require", "return " + text.slice(from, cutAt) + "return Tree; })(Math, Float32Array, Float64Array, Int32Array, Uint8Array);")(() => ({ readFileSync: () => bytes }));
}
function same(q) {
    const A = 16 / 9, src = source(q.clip, A); if (!src) return { missing: true };
    const { K } = load({ t: 0 }).box, all = K.makePoints(A, K.randomizer(q.seed || 3)), m = all.M >> 1, points = { M: m, x: all.x.slice(0, m), y: all.y.slice(0, m), u: all.u.slice(0, m) };
    points.lev = points.u.map(u => .3 + (.95 - .3) * u);
    const roots = [[.2, .99], [.6, .99], [.89, .99], [1.2, .99], [1.6, .99]], Old = original(points), a = new Old(roots, 4), b = K.makeTree(A, points, roots, 15995), pic = { a: new Float32Array(160 * 90), w: 160, h: 90 }, o = { speed: 4 * 30 * SEG, linger: .15, level: .3, density: 1, searches: 1e9 };
    const n = Math.min(q.frames, src.secs ? Math.floor(src.secs * 30) : 1e9), res = { count: 0, place: 0, most: 0, frames: n };
    for (let f = 0; f < n; f++) {
        src(f / 30, pic.a); a.step(pic.a, 0); b.step(o, pic, 1 / 30);
        res.count = Math.max(res.count, Math.abs(a.n - b.n - roots.length)); res.most = Math.max(res.most, b.n);
        for (let i = 0; i < Math.max(a.top, b.top); i++) if (a.live[i] !== b.live[i]) res.place = 9; else if (a.live[i]) res.place = Math.max(res.place, Math.abs(a.px[i] - b.px[i]), Math.abs(a.py[i] - b.py[i]));
    }
    return res;
}

function drawn(im, w, h, S, n) {                    // the list as soft lines, brightest on top, h pixels high
    const s = h / H; im.fill(0);
    for (let k = 0; k < n; k++) {
        const o = 8 * k, x0 = S[o] * s, y0 = S[o + 1] * s, dx = S[o + 2] * s - x0, dy = S[o + 3] * s - y0, r0 = S[o + 4] * s, r1 = S[o + 5] * s, r = Math.max(r0, r1) + 1, L = dx * dx + dy * dy + 1e-9;
        for (let j = Math.max(0, Math.floor(Math.min(y0, y0 + dy) - r)); j <= Math.min(h - 1, Math.ceil(Math.max(y0, y0 + dy) + r)); j++) for (let i = Math.max(0, Math.floor(Math.min(x0, x0 + dx) - r)); i <= Math.min(w - 1, Math.ceil(Math.max(x0, x0 + dx) + r)); i++) {
            const u = Math.max(0, Math.min(1, ((i + .5 - x0) * dx + (j + .5 - y0) * dy) / L)), v = S[o + 6] * Math.max(0, Math.min(1, r0 + (r1 - r0) * u + .5 - Math.hypot(i + .5 - x0 - u * dx, j + .5 - y0 - u * dy)));
            if (v > im[j * w + i]) im[j * w + i] = v;
        }
    }
    return im;
}
function different(a, b) { let d = 0, m = 0, q = 0; for (let i = 0; i < a.length; i++) { d += (a[i] - b[i]) ** 2; m += b[i]; q += b[i] * b[i]; } m /= a.length; return Math.sqrt(d / a.length) / Math.sqrt(q / a.length - m * m + 1e-12); }
function bright(p, x, y, A) { const w = p.w, h = p.h, fx = Math.max(0, Math.min(w - 1.001, x * w / A - .5)), fy = Math.max(0, Math.min(h - 1.001, y * h - .5)), i = fx | 0, j = fy | 0, u = fx - i, v = fy - j, k = j * w + i, a = p.a; return (a[k] * (1 - u) + a[k + 1] * u) * (1 - v) + (a[k + w] * (1 - u) + a[k + w + 1] * u) * v; }
function look(t, dt) {                              // [segments, share of lit points reached, share of tips in the dark, longest segment over its set length, oldest-to-newest: segments younger than a second]
    let lit = 0, got = 0, tips = 0, dark = 0, long = 0, young = 0; const p = t.picture;
    for (let i = 0; i < t.active; i++) if (t.lit[i]) { lit++; got += t.cover[i] >= 0; }
    for (let i = 0; i < t.top; i++) if (t.live[i] && t.par[i] >= 0) { const k = t.par[i]; long = Math.max(long, Math.hypot(t.px[i] - t.px[k], t.py[i] - t.py[k]) / SEG); young += t.age[i] < 1; if (!t.kids[i]) { tips++; dark += p.a ? bright(p, t.px[i], t.py[i], t.A) < .24 : 0; } }
    return [t.n, lit ? got / lit : 1, tips ? dark / tips : 0, long, young, lit];
}
function faults(t) {                                // the lists the tree keeps of itself, checked against each other
    let bad = 0, n = 0; const kids = new Int32Array(t.top);
    for (let i = 0; i < t.top; i++) if (t.live[i]) { n++; if (!Number.isFinite(t.px[i] + t.py[i] + t.age[i])) bad++; if (t.par[i] >= 0) { if (!t.live[t.par[i]]) bad++; kids[t.par[i]]++; } }
    for (let i = 0; i < t.top; i++) if (t.live[i] && kids[i] !== t.kids[i]) bad++;
    for (let i = 0; i < t.M; i++) if (t.cover[i] >= 0 && !t.live[t.cover[i]]) bad++;
    return bad + (n - 1 !== t.n);
}

function play(q) {
    const A = Math.round(H * q.aspect) / H, src = q.clip ? source(q.clip, A) : null; if (q.clip && !src) return { missing: true };
    const secs = Math.min(q.secs, (src && src.secs) || 1e9), clock = { t: 5000 }, w = Math.round(PH * A), frames = Math.round(secs * q.fps), when = s => Math.round(s * q.fps), marks = (q.marks || []).map(when), at = {};
    for (const s in q.at || {}) at[when(+s)] = q.at[s];
    const make = () => { const m = load(clock); vm.runInContext("Math", m.box).random = seeded(q.seed || 7); for (const k in q.set || {}) m.box[k](q.set[k]); m.box.dim(Math.round(1080 * A), 1080); if (src) { m.box.patched(1); m.pic = new m.JitterMatrix(4, "float32", w, PH); } return m; };
    const me = make(), twin = q.twin ? make() : null, a = new Float32Array(w * PH), res = { rows: [], marks: [], bad: 0, most: 0, texts: [], frames, fallen: 0, diff: [] }, all = [], vw = Math.round(540 * A), u = new Float32Array(vw * 540), v = new Float32Array(vw * 540);
    let first = null, keep = null, still = 0;
    for (let f = 1; f <= frames; f++) {
        clock.t += 1000 / q.fps; if (q.pause && f === when(q.pause[0])) clock.t += 1000 * q.pause[1];
        if (src) { src((f - 1) / q.fps, a); for (const m of twin ? [me, twin] : [me]) { for (let i = 0; i < a.length; i++) m.pic.data[i * 4 + 1] = a[i]; m.box.jit_matrix(m.pic.name); } }
        if (q.drag && f / q.fps > q.drag[0] && f / q.fps <= q.drag[1]) { const s = f / q.fps - q.drag[0]; q.swing ? me.box.root(.5 + .337 * Math.sin(Math.PI * s), .99 - .4 * Math.abs(Math.sin(Math.PI * s))) : me.box.root(.5 + .28 * s / (q.drag[1] - q.drag[0]), .99); }
        for (const [name, ...z] of at[f] || []) me.box[name](...z);
        me.out.length = 0;
        const t0 = process.hrtime.bigint(); me.box.bang(); all.push(Number(process.hrtime.bigint() - t0) / 1e6);
        const s = me.box.K.state(), t = s.tree, r = look(t); res.rows.push(r); res.most = Math.max(res.most, t.n + t.fallen); res.fallen = Math.max(res.fallen, t.fallen);
        for (const [o, m, n, k, l] of me.out) { if (o === 4) res.texts.push(n || ""); if (o === 5) res.timing = [n, k, l]; }
        if (s.segs !== t.n + 1 + t.fallen) res.bad++;
        if (f % 15 === 0 || f === frames) {
            res.bad += faults(t);
            for (let i = 0; i < s.segs * 8; i++) if (!Number.isFinite(s.S[i])) { res.bad++; break; }
            for (const [o, sheet, n] of [[0, s.branchSheet, s.segs], [2, s.tipSheet, s.tipCount]]) { const V = me.reg[me.out.find(z => z[0] === o)[2]], C = me.reg[me.out.find(z => z[0] === o + 1)[2]]; if (V.data.length !== sheet.room * 3 || C.data.length !== sheet.room * 4) res.bad++; for (let i = 0; i < V.data.length; i++) if (!Number.isFinite(V.data[i]) || (i >= n * 252 && V.data[i])) { res.bad++; break; } }
        }
        if (q.still && f / q.fps > q.still[0] && f / q.fps <= q.still[1]) { const now = Array.from(t.px.slice(0, t.top)).concat(Array.from(t.py.slice(0, t.top)), Array.from(t.live.slice(0, t.top))); if (keep) { if (keep.length !== now.length) still = 9; else for (let i = 0; i < now.length; i++) still = Math.max(still, Math.abs(now[i] - keep[i])); } keep = now; }
        if (marks.includes(f)) res.marks.push(r);
        if (twin) { twin.out.length = 0; twin.box.bang(); if (f / q.fps > q.twin && f % Math.round(q.fps / 30) === 0) { const z = twin.box.K.state(); res.diff.push(different(drawn(u, vw, 540, s.S, s.segs), drawn(v, vw, 540, z.S, z.segs))); } }
    }
    const half = all.slice(all.length >> 1).sort((x, y) => x - y), slow = all.slice(q.fps).sort((x, y) => x - y); res.ms = half[half.length >> 1]; res.worst = slow[slow.length - 1]; res.moved = still;
    if (q.mesh) {
        const s = me.box.K.state(), t = s.tree, F = z => Buffer.from(Float32Array.from(z).buffer), nb = s.segs, nt = s.tipCount, tips = []; for (let i = 0; i < t.top; i++) if (t.live[i] && !t.kids[i]) tips.push(t.px[i], t.py[i], t.age[i]);
        fs.writeFileSync(q.mesh, Buffer.concat([F(s.S.subarray(0, nb * 8)), F(s.branchSheet.V.subarray(0, nb * 252)), F(s.branchSheet.C.subarray(0, nb * 336)), F(s.E.subarray(0, nt * 8)), F(s.tipSheet.V.subarray(0, nt * 252)), F(s.tipSheet.C.subarray(0, nt * 336)), F(tips)])); res.sizes = [nb, nt, tips.length / 3];
    }
    if (!q.all) { const every = Math.max(1, Math.round(q.fps / 10)); res.rows = res.rows.filter((_, i) => i % every === 0); }
    return res;
}
const q = JSON.parse(process.argv[2]);
process.stdout.write(JSON.stringify({ same, play }[q.do](q)));
