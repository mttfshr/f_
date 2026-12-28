
// ---- Max side ----
// In:  bang per frame; pic + jit_matrix <name> (64 x 36 readback, planes A R G B); the controls below; restart
// Out: 0 vertices, 1 colors, 2 to the line pix, 3 to the picture pix, 4 report lines
autowatch = 1;
inlets = 1;
outlets = 5;

const LAP = 1800, MAXP = 3000, BUCKET = 500;
const p = { grow: 0.03, shrink: 0.05, spacing: 36, stiff: 0.3, speed: 1, radius: 5, level: 0.5 };
let g = null, S = new Float32Array(MAXP * 4), V = null, C = null, MV = null, MC = null, room = 0;
let field = null, fw = 0, fh = 0, lap = 0, last = 0, wait = 0, log = [];
let sum = { f: 0, step: 0, draw: 0, frame: 0, worst: 0, lo: 1e9, hi: 0, cross: 0 }, sec = { f: 0, step: 0, draw: 0, frame: 0 };

// brightness at a point of the 1280 x 720 frame, blended between the readback's cells; Level sets what counts as bright
function sampler() {
    const fld = field, w = fw, h = fh, sx = fw / W, sy = fh / H, lev = p.level;
    return (x, y) => {
        let fx = x * sx - 0.5, fy = y * sy - 0.5;
        fx = fx < 0 ? 0 : fx > w - 1.001 ? w - 1.001 : fx; fy = fy < 0 ? 0 : fy > h - 1.001 ? h - 1.001 : fy;
        const i = fx | 0, j = fy | 0, a = fx - i, b = fy - j, k = j * w + i;
        const v = 0.5 + 2 * ((fld[k] * (1 - a) + fld[k + 1] * a) * (1 - b) + (fld[k + w] * (1 - a) + fld[k + w + 1] * a) * b - lev);
        return v < 0 ? 0 : v > 1 ? 1 : v;
    };
}

function settings() { return { R: p.spacing, L: p.spacing / 3, stiff: p.stiff, push: BASE.push, full: BASE.full, rate: p.grow, shrink: p.shrink, map: sampler(), cap: MAXP }; }

function restart() {
    g = null;
    if (!field) return;
    let best = -1, bx = W / 2, by = H / 2;
    for (let j = 2; j < fh - 2; j++) for (let i = 2; i < fw - 2; i++) {      // brightest 5 x 5 patch
        let v = 0;
        for (let b = -2; b <= 2; b++) for (let a = -2; a <= 2; a++) v += field[(j + b) * fw + i + a];
        if (v > best + 1e-6) { best = v; bx = (i + 0.5) / fw * W; by = (j + 0.5) / fh * H; }
    }
    const o = settings();
    o.seed = Date.now() % 100000 + 1;
    g = make(o);
    bx = Math.max(80, Math.min(W - 80, bx)); by = Math.max(80, Math.min(H - 80, by));
    for (let i = 0; i < g.n; i++) { g.X[i] += bx - W / 2; g.Y[i] += by - H / 2; }
}

function anything(...a) {
    if (messagename !== "pic") return;
    const m = new JitterMatrix(a[a.length - 1]), w = m.dim[0], h = m.dim[1];
    if (m.planecount !== 4 || m.type !== "float32") return;
    if (!raw || raw.length !== w * h * 4) { raw = new Float32Array(w * h * 4); field = new Float32Array(w * h); fw = w; fh = h; }
    m.copymatrixtoarray(raw);
    for (let i = 0; i < w * h; i++) field[i] = raw[i * 4 + 1];
}
let raw = null;

function render() {
    const n = g.n, need = Math.min(MAXP, Math.ceil(n / BUCKET) * BUCKET);
    if (need !== room) {                                                     // sizes change in steps, not every frame
        room = need;
        V = new Float32Array(room * VERTS * 3); C = new Float32Array(room * VERTS * 4);
        if (MV) { MV.freepeer(); MC.freepeer(); }
        MV = new JitterMatrix(3, "float32", room * VERTS); MC = new JitterMatrix(4, "float32", room * VERTS);
    }
    for (let i = 0; i < n; i++) { const b = i < n - 1 ? i + 1 : 0, k = i * 4; S[k] = g.X[i]; S[k + 1] = g.Y[i]; S[k + 2] = g.X[b]; S[k + 3] = g.Y[b]; }
    build(S, n, p.radius, 0.5, V, C);
    V.fill(0, n * VERTS * 9 / 3);                                            // unused triangles collapse to nothing
    MC.copyarraytomatrix(C); MV.copyarraytomatrix(V);
    outlet(1, "jit_matrix", MC.name);
    outlet(0, "jit_matrix", MV.name);
}

function bang() {
    const t0 = Date.now(), frame = last ? t0 - last : 0;
    last = t0;
    lap = (lap + p.speed / LAP) % 1;
    outlet(3, "param", "lap", lap);
    if (!field || ++wait < 30) return;
    if (!g) restart();
    g.o.map = sampler();                                                     // reads the current picture and Level
    for (let i = 0; i < p.speed; i++) step(g);
    const t1 = Date.now();
    render();
    const t2 = Date.now();
    for (const q of [sum, sec]) { q.f++; q.step += t1 - t0; q.draw += t2 - t1; q.frame += frame; }
    sum.worst = Math.max(sum.worst, t2 - t0); sum.lo = Math.min(sum.lo, g.n); sum.hi = Math.max(sum.hi, g.n);
    if (sec.f === 60) {
        outlet(4, 0, "set", g.n + " points | grow " + (sec.step / 60).toFixed(1) + " ms, draw script " + (sec.draw / 60).toFixed(1) + " ms, frame " + (sec.frame / 60).toFixed(1) + " ms" + (g.n >= MAXP - 1 ? " | FULL: raise Spacing" : ""));
        sec = { f: 0, step: 0, draw: 0, frame: 0 };
    }
    if (sum.f % 300 === 0) sum.cross += crossings(g);
    if (sum.f === 1800) report();
}

function report() {
    const s = sum;
    log.push("30 s: grow " + (s.step / s.f).toFixed(2) + " ms, draw script " + (s.draw / s.f).toFixed(2) + " ms, frame " + (s.frame / s.f).toFixed(2) + " ms, slowest script " + s.worst + " ms; points " + s.lo + " to " + s.hi + "; crossings " + s.cross
        + " | " + Object.keys(p).map(k => k + " " + p[k]).join(", "));
    sum = { f: 0, step: 0, draw: 0, frame: 0, worst: 0, lo: 1e9, hi: 0, cross: 0 };
    outlet(4, 1, "set", log[log.length - 1].split(" | ")[0]);
    try {
        const f = new File(this.patcher.filepath.replace(/[^\/]*$/, "") + "growing_result.txt", "write", "TEXT");
        f.eof = 0; log.forEach(l => f.writeline(l)); f.close();
    } catch (e) { outlet(4, 1, "set", "could not save the results: " + e); }
}

function put(k, v, lo, hi) { p[k] = Math.max(lo, Math.min(hi, v)); if (g) Object.assign(g.o, { stiff: p.stiff, rate: p.grow, shrink: p.shrink }); }
function grow(v) { put("grow", v, 0, 0.2); }
function shrink(v) { put("shrink", v, 0.001, 0.3); }
function stiffness(v) { put("stiff", v, 0, 0.5); }
function speed(v) { put("speed", Math.round(v), 0, 6); }
function level(v) { put("level", v, 0, 1); }
function radius(v) { put("radius", v, 0.5, 30); outlet(2, "param", "rad_px", p.radius); }
function spacing(v) { v = Math.max(24, Math.min(90, v)); if (v !== p.spacing) { p.spacing = v; g = null; } }
