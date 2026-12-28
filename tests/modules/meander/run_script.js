// Runs package/javascript/f_meander.js in Node with a stand-in for JitterMatrix, outlet(), require() and the clock.  Called by test_meander.py:
//   node run_script.js '<json job>'
// job.do:
//   same    seed, steps: the script's line against the spike's grow.js, same light, same seed
//   play    the whole script at 60 frames a second.  aspect, pic (see PICS), frames, seed, set {control: value}, at {frame: [[message, ...]]},
//           hold (frames a light of "cut" stays), jumps: check every 10th frame that no point left the last line by more than a step,
//           dump {path, frames}: saves the meshes at those frames for the mirror
//   buzz    stiffness, spacing: points that reverse their direction from one step to the next on a settled line (the engine alone, no clamp)
//   basics  the messages: what restarts, what holds still, what is ignored
const fs = require("fs"), vm = require("vm"), path = require("path");
const ROOT = path.join(__dirname, "../../.."), JS = path.join(ROOT, "package/javascript"), H = 720, TAU = 2 * Math.PI;

function seeded(s) { s = s >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }

function load(seed) {
    const reg = {}, out = [], clock = { t: 5000 };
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
    const lib = n => { if (n !== "f_lines") throw Error("no file " + n); return require(path.join(JS, "f_lines.js")); };
    const box = { JitterMatrix, require: lib, Date: { now: () => Math.floor(clock.t) }, outlet: (o, ...a) => out.push([o, ...a]) };
    vm.createContext(box);
    vm.runInContext(fs.readFileSync(path.join(JS, "f_meander.js"), "utf8")
        + "\nthis.K = { makeLine, makeLight, state: () => ({ line, drift, field, W, S, lineSheet, maskSheet }) };", box, { filename: "f_meander.js" });
    vm.runInContext("Math", box).random = seeded(seed || 7);
    return { box, reg, out, clock, JitterMatrix };
}

// ---- pictures, in the script's frame (W x 720).  Those of the spike's breathe.js at 16:9; narrower frames get narrower places and smaller lights
const sm = (a, b, x) => { x = Math.max(0, Math.min(1, (x - a) / (b - a))); return x * x * (3 - 2 * x); };
const soft = (x, y, cx, cy, r) => 1 - sm(r - 50, r + 50, Math.hypot(x - cx, y - cy));
const PICS = (W, hold) => {
    const k = W / 1280, s = Math.min(1, Math.sqrt(k)), P = 1800;
    const disc = (x, y, cx, cy, r) => soft(x, y, cx * k, cy, r * s);
    return {
        orbit: (x, y, t) => Math.max(disc(x, y, 640 + 330 * Math.cos(TAU * t / P), 360 + 150 * Math.sin(TAU * t / P), 190), disc(x, y, 640 - 330 * Math.cos(TAU * t / P), 360 - 150 * Math.sin(TAU * t / P), 150)),
        bars: (x, y, t) => 0.5 + 0.5 * Math.max(-1, Math.min(1, 2 * Math.sin(TAU * ((x + 0.4 * y) / (700 * s) - t / P)))),
        breath: (x, y, t) => disc(x, y, 640, 360, 220 + 150 * Math.sin(TAU * t / P)),
        cut: (x, y, t) => { const q = Math.floor(t / hold) % 3; return disc(x, y, [300, 980, 640][q], [240, 480, 200][q], 200); },
        still: (x, y) => disc(x, y, 640, 360, 260),
        turn: (x, y, t) => t < 250 ? disc(x, y, 150, 140, 130) : t < 500 ? disc(x, y, 1130, 140, 130) : t < 750 ? disc(x, y, 640, 610, 130) : disc(x, y, 160, 560, 130),
        dark: (x, y, t) => t < 1200 ? disc(x, y, 350, 250, 200) : t < 4200 ? 0 : disc(x, y, 980, 500, 200),
        white: () => 1,
        black: () => 0,
        fade: (x, y, t) => t < 900 ? 1 : 0                  // a full line, then shrinking
    };
};
const FIXED = { cut: (t, hold) => Math.floor(t / hold) % 3, still: () => 0, white: () => 0, black: () => 0 };      // pictures that rarely change

// The readback: 64 cells on the long side, 4 x 4 samples a cell, as codebox_pic.gen
function readback(w, W, pic) {
    const fw = W >= H ? 64 : Math.round(64 * W / H), fh = W >= H ? Math.round(64 * H / W) : 64, m = new w.JitterMatrix(4, "float32", fw, fh);
    const cw = W / fw, ch = H / fh;
    return { m, fw, fh, read(t) { for (let j = 0; j < fh; j++) for (let i = 0; i < fw; i++) { let v = 0; for (let b = 0; b < 4; b++) for (let a = 0; a < 4; a++) v += pic((i + (a + .5) / 4) * cw, (j + (b + .5) / 4) * ch, t); m.data[(j * fw + i) * 4 + 1] = v / 16; } } };
}

// ---- measures ----
let head = new Int32Array(1), next = new Int32Array(8000);
function crossings(X, Y, n, W) {                        // every pair of links that come near; a cell no crossing pair can straddle
    let longest = 0;
    for (let i = 0; i < n; i++) { const j = i < n - 1 ? i + 1 : 0, q = (X[j] - X[i]) ** 2 + (Y[j] - Y[i]) ** 2; if (q > longest) longest = q; }
    const C = Math.max(40, 2 * Math.sqrt(longest) + 1), cw = Math.ceil(W / C) + 3, ch = Math.ceil(H / C) + 3;
    if (head.length < cw * ch) head = new Int32Array(cw * ch);
    head.fill(-1); let hit = 0;
    for (let i = 0; i < n; i++) {
        const j = i < n - 1 ? i + 1 : 0, ax = X[i], ay = Y[i], bx = X[j], by = Y[j], kx = 1 + Math.floor(Math.max(0, ax) / C), ky = 1 + Math.floor(Math.max(0, ay) / C);
        for (let v = ky - 1; v <= ky + 1; v++) for (let u = kx - 1; u <= kx + 1; u++) for (let e = head[v * cw + u]; e >= 0; e = next[e]) {
            const f = e < n - 1 ? e + 1 : 0; if (e === j || f === i) continue;
            const cx = X[e], cy = Y[e], dx = X[f], dy = Y[f];
            if (((bx - ax) * (cy - ay) - (by - ay) * (cx - ax)) * ((bx - ax) * (dy - ay) - (by - ay) * (dx - ax)) < 0 &&
                ((dx - cx) * (ay - cy) - (dy - cy) * (ax - cx)) * ((dx - cx) * (by - cy) - (dy - cy) * (bx - cx)) < 0) hit++;
        }
        next[i] = head[ky * cw + kx]; head[ky * cw + kx] = i;
    }
    return hit;
}
function ratio(X, Y, n, W, pic, t) {                    // points per bright area over points per dark area
    let lit = 0, area = 0, cells = 0;
    for (let i = 0; i < n; i++) if (pic(X[i], Y[i], t) > 0.5) lit++;
    for (let y = 8; y < H; y += 16) for (let x = 8; x < W; x += 16) { cells++; if (pic(x, y, t) > 0.5) area++; }
    if (!area || area === cells) return 0;
    return (lit / area) / (Math.max(1, n - lit) / (cells - area));
}
function off(x, y, X, Y, n) {                           // distance from a point to the closed line
    let best = 1e18;
    for (let i = 0; i < n; i++) {
        const j = i < n - 1 ? i + 1 : 0, ax = X[i], ay = Y[i], dx = X[j] - ax, dy = Y[j] - ay;
        if (Math.abs(x - ax) > 80 || Math.abs(y - ay) > 80) continue;
        let t = ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy || 1e-12); t = t < 0 ? 0 : t > 1 ? 1 : t;
        const q = (x - ax - t * dx) ** 2 + (y - ay - t * dy) ** 2;
        if (q < best) best = q;
    }
    return Math.sqrt(best);
}
const F = a => Buffer.from(Float32Array.from(a).buffer);

// ---- jobs ----
function same(q) {
    const G = require(path.join(ROOT, ".specify/stable/f_meander/spike/grow.js")), w = load(1), K = w.box.K, W = 1280;
    const map = (x, y, t) => Math.max(0, Math.min(1, 0.5 + 0.9 * Math.sin(x / 150 + t / 200) * Math.cos(y / 140)));
    const a = G.make({ R: 36, L: 12, stiff: 0.3, push: 0.25, full: 4, rate: 0.03, shrink: 0.05, cap: 3000, seed: q.seed, map });
    const b = K.makeLine(W, H, 36, 3000, q.seed, W / 2, H / 2), o = { rate: 0.03, shrink: 0.05, stiff: 0.3 };
    let t = 0, differs = 0, most = 0;
    const light = (x, y) => map(x, y, t);
    for (; t < q.steps && !differs; t++) {
        G.step(a); b.step(o, light, 0, 0);
        if (a.n !== b.count()) differs = t + 1;
        for (let i = 0; i < a.n && !differs; i++) if (a.X[i] !== b.X[i] || a.Y[i] !== b.Y[i]) differs = t + 1;
        most = Math.max(most, a.n);
    }
    return { differs, most, steps: t };
}

function play(q) {
    const w = load(q.seed), { box, out, reg, clock } = w, K = box.K, aspect = q.aspect || 16 / 9, W = Math.round(H * aspect), hold = q.hold || 900;
    const pic = PICS(W, hold)[q.pic], rb = readback(w, W, pic), key = FIXED[q.pic], at = q.at || {};
    for (const c in q.set || {}) box[c](q.set[c]);
    box.dim(Math.round(1080 * aspect), 1080);
    box.timing(1);
    const res = { crossings: 0, outside: 0, bad: 0, most: 0, few: 1e9, jump: 0, dv: 0, samples: [], dark: [], texts: [], ms: [], dumps: [] };
    let shown = null, born = 0, prev = null, vx = 0, vy = 0, steps = 0, t = 0;
    const speeds = [];
    for (let f = 0; f < q.frames; f++) {
        const now = key ? key(f, hold) : f;
        if (now !== shown) { rb.read(f); shown = now; }
        box.jit_matrix(rb.m.name);
        for (const [name, ...a] of at[f] || []) box[name](...a);
        clock.t += 1000 / 60; out.length = 0;
        const t0 = process.hrtime.bigint(); box.bang(); const d = Number(process.hrtime.bigint() - t0) / 1e6;
        for (const m of out) { if (m[0] === 4) res.texts.push([f, m[2] || ""]); }
        const st = K.state(), line = st.line;
        if (!line) continue;
        if (!born) born = f + 1;
        const n = line.count(), X = line.X, Y = line.Y;
        res.ms.push(d);
        res.most = Math.max(res.most, n); res.few = Math.min(res.few, n);
        for (let i = 0; i < n; i++) if (!(X[i] >= 0 && X[i] <= W && Y[i] >= 0 && Y[i] <= H)) res.outside++;
        if (f % (q.every || 5) === 0) res.crossings += crossings(X, Y, n, W);
        const D = st.drift, speed = 0.1 * H / 60;
        res.dv = Math.max(res.dv, Math.hypot(D.vx - vx, D.vy - vy) / speed); vx = D.vx; vy = D.vy;
        if (q.jumps) {
            if (prev && f % 10 === 0) for (let i = 0; i < n; i++) res.jump = Math.max(res.jump, off(X[i], Y[i], prev.X, prev.Y, prev.n) - line.L / 4);
            prev = f % 10 === 9 ? { X: X.slice(0, n), Y: Y.slice(0, n), n } : null;
        }
        if (f % 60 === 59) {
            res.samples.push([f + 1, n, ratio(X, Y, n, W, pic, f)]);
            const mv = reg[out.find(m => m[0] === 0)[2]], fv = reg[out.find(m => m[0] === 2)[2]], fc = reg[out.find(m => m[0] === 3)[2]];
            for (let i = 0; i < mv.data.length; i++) if (!Number.isFinite(mv.data[i]) || (i >= n * 84 * 3 && mv.data[i])) { res.bad++; break; }
            for (let i = 0; i < fv.data.length; i++) if (!Number.isFinite(fv.data[i]) || (i >= n * 9 && fv.data[i])) { res.bad++; break; }
            if (fc.data.length !== st.maskSheet.room * 4 || fc.data[0] !== 1 || fc.data[1] !== 0 || mv.data.length !== st.lineSheet.room * 3) res.bad++;
        }
        if (f % 300 === 299) {                          // for the change over 300 steps: the 16 px cells the line is in
            const cells = new Set(); for (let i = 0; i < n; i++) cells.add((X[i] >> 4) + 1000 * (Y[i] >> 4));
            res.samples[res.samples.length - 1].push([...cells]);
        }
        if (q.pic === "dark" && f >= 3200 && f < 4200) {
            let cx = 0, cy = 0, r = 0; for (let i = 0; i < n; i++) { cx += X[i]; cy += Y[i]; } cx /= n; cy /= n; for (let i = 0; i < n; i++) r += Math.hypot(X[i] - cx, Y[i] - cy) / n;
            res.dark.push([n, r, cx, cy]);
        }
        if (q.dump && q.dump.frames.includes(f + 1)) {
            const file = q.dump.path + "_" + (f + 1), nv = n * 84;
            fs.writeFileSync(file, Buffer.concat([F(X.subarray(0, n)), F(Y.subarray(0, n)), F(st.S.subarray(0, n * 8)), F(st.lineSheet.V.subarray(0, nv * 3)), F(st.lineSheet.C.subarray(0, nv * 4)), F(st.maskSheet.V.subarray(0, n * 9))]));
            res.dumps.push({ file, n, W, frame: f + 1 });
        }
    }
    const ms = res.ms.sort((a, b) => a - b);
    res.median = ms[ms.length >> 1] || 0; res.ms = undefined; res.born = born;
    return res;
}

// A full line with growth off: how often a point goes back on itself from one step to the next, among pairs of steps with no point added or dropped
function buzz(q) {
    const w = load(q.seed || 3), K = w.box.K, W = 1280, line = K.makeLine(W, H, q.spacing || 36, 3000, q.seed || 3, W / 2, H / 2);
    const o = { rate: 0.05, shrink: 0.001, stiff: q.stiffness }, light = () => 1;
    for (let t = 0; t < 1500; t++) line.step(o, light, 0, 0);
    o.rate = 0;
    for (let t = 0; t < 600; t++) line.step(o, light, 0, 0);
    let a = null, b = null, back = 0, all = 0, moved = 0;
    for (let t = 0; t < 300; t++) {
        line.step(o, light, 0, 0);
        const n = line.count(), c = { n, X: line.X.slice(0, n), Y: line.Y.slice(0, n) };
        if (a && b && a.n === n && b.n === n) for (let i = 0; i < n; i++) {
            const ux = b.X[i] - a.X[i], uy = b.Y[i] - a.Y[i], vx = c.X[i] - b.X[i], vy = c.Y[i] - b.Y[i], u = Math.hypot(ux, uy), v = Math.hypot(vx, vy);
            all++; moved += v;
            if (u > 0.02 * line.L && v > 0.02 * line.L && ux * vx + uy * vy < -0.5 * u * v) back++;
        }
        a = b; b = c;
    }
    return { share: all ? back / all : 1, pairs: all, moved: all ? moved / all : 0, n: line.count() };
}

function basics() {
    const w = load(5), { box, out, clock } = w, K = box.K, W = 1280, res = {};
    const rb = readback(w, W, PICS(W, 900).still); rb.read(0);
    const run = (n, gap) => { for (let i = 0; i < n; i++) { clock.t += gap || 1000 / 60; out.length = 0; box.bang(); } };
    const snap = () => { const l = K.state().line; return l && [l.count(), ...l.X.subarray(0, l.count()), ...l.Y.subarray(0, l.count())].join(); };
    run(30); res.silentWithoutDim = out.length === 0 && !K.state().line;
    box.dim(1920, 1080); res.grid = out.filter(m => m[0] === 6).map(m => m.slice(1).join(" ")); out.length = 0; run(30); res.silentWithoutPicture = out.length === 0 && !K.state().line;
    box.jit_matrix(rb.m.name); run(200); res.starts = !!K.state().line;
    res.lap = (out.find(m => m[0] === 6) || [])[3];
    let line = K.state().line;
    box.dim(1280, 720); box.grow(0.1); box.shrink(0.1); box.stiffness(0.5); box.width(30); box.level(0.4); box.speed(2); run(5);
    res.keeps = K.state().line === line;
    box.speed(9); const t0 = K.state().line.count(); res.speedCap = 4; run(1); box.speed(0);
    const held = snap(); run(60); res.holds = snap() === held && out.filter(m => m[0] === 0 || m[0] === 2).length === 2;
    box.speed(1);
    box.spacing(36); res.sameSpacingKeeps = K.state().line === line;
    box.spacing(60); res.spacingRestarts = K.state().line === null; run(2); res.newSpacing = K.state().line.R;
    line = K.state().line; out.length = 0; box.dim(1080, 1920); res.shapeRestarts = K.state().line === null; res.tallGrid = out.filter(m => m[0] === 6).map(m => m.slice(1).join(" "));
    box.jit_matrix(readback(w, 405, () => 1).m.name); run(2); res.tall = K.state().W;
    line = K.state().line; box.restart(); run(1); res.restarts = K.state().line !== line && K.state().line !== null;
    // restart goes to the light: one light at the top right
    box.dim(1920, 1080); box.jit_matrix(rb.m.name); box.spacing(36); box.speed(0);
    const corner = readback(w, W, (x, y) => soft(x, y, 1050, 180, 120)); corner.read(0); box.jit_matrix(corner.m.name); box.restart(); run(1);
    line = K.state().line; let cx = 0, cy = 0; for (let i = 0; i < line.count(); i++) { cx += line.X[i] / line.count(); cy += line.Y[i] / line.count(); }
    res.restartAt = [cx, cy];
    // a long stall is one step, not many
    box.speed(1); run(5); line = K.state().line; const before = { X: line.X.slice(0, line.count()), Y: line.Y.slice(0, line.count()), n: line.count() };
    run(1, 30000); let far = 0; for (let i = 0; i < line.count(); i++) far = Math.max(far, off(line.X[i], line.Y[i], before.X, before.Y, before.n)); res.stall = far - line.L / 4;
    // things that are not a picture
    const wrong = new w.JitterMatrix(1, "char", 8, 8), flat = new w.JitterMatrix(4, "float32", 8);
    box.jit_matrix(wrong.name); box.jit_matrix(flat.name); box.grow("x"); box.dim(0, 0); run(2);
    res.ignores = K.state().line === line && K.state().W === 1280;
    const nan = readback(w, W, () => NaN); nan.read(0); box.jit_matrix(nan.m.name); run(30);
    res.nanSafe = Array.from(K.state().line.X.subarray(0, K.state().line.count())).every(Number.isFinite);
    return res;
}

// The crossing counter must see a figure eight
{ const X = [], Y = []; for (let i = 0; i < 40; i++) { const t = TAU * (i + 0.3) / 40; X.push(600 + 60 * Math.sin(t)); Y.push(300 + 60 * Math.sin(2 * t)); } if (crossings(X, Y, 40, 1280) !== 1) throw Error("the crossing counter missed a figure eight"); }

const q = JSON.parse(process.argv[2]);
console.log(JSON.stringify({ same, play, buzz, basics }[q.do](q)));
