// v8. Cracks spike (ideas/cracks_craquelure.md): a shrinking film, bonded to a fixed surface, as a net of breakable springs.
// In:  bang per frame; pic + jit_matrix <name> (64 x 36 readback, planes A R G B); the controls below; restart
// Out: 0 vertices, 1 colors, 2 to the line pix, 3 to the picture pix, 4 report lines
autowatch = 1;
inlets = 1;
outlets = 5;

const W = 1280, H = 720, PAD = 1, FAN = 12, VERTS = 12 + 2 * FAN * 3, MAXSEG = 4000, BUCKET = 500;
const ITERS = 10, BREAKS = 8, STRENGTH = 0.08;

// ---- math, no Max calls. Loops hold what they use in locals: script globals read in them cost 12 times the step in Max. ----
function randomizer(seed) { let s = seed >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }

// Random points over the frame and a margin (the net's own edge stays out of sight), pushed apart to spacing h.
function scatter(h, rnd) {
    const Math = globalThis.Math, m = 2 * h, w = W + 2 * m, t = H + 2 * m, n = Math.round(2 * w * t / (Math.sqrt(3) * h * h));
    const X = new Float64Array(n), Y = new Float64Array(n), gw = Math.ceil(w / h) + 1, gh = Math.ceil(t / h) + 1;
    for (let i = 0; i < n; i++) { X[i] = rnd() * w; Y[i] = rnd() * t; }
    const head = new Int32Array(gw * gh), next = new Int32Array(n), DX = new Float64Array(n), DY = new Float64Array(n);
    for (let it = 0; it < 14; it++) {
        head.fill(-1); DX.fill(0); DY.fill(0);
        for (let i = 0; i < n; i++) { const c = (Y[i] / h | 0) * gw + (X[i] / h | 0); next[i] = head[c]; head[c] = i; }
        for (let i = 0; i < n; i++) {
            const cx = X[i] / h | 0, cy = Y[i] / h | 0;
            for (let b = Math.max(0, cy - 1); b <= Math.min(gh - 1, cy + 1); b++) for (let a = Math.max(0, cx - 1); a <= Math.min(gw - 1, cx + 1); a++)
                for (let j = head[b * gw + a]; j >= 0; j = next[j]) {
                    if (j <= i) continue;
                    const dx = X[j] - X[i], dy = Y[j] - Y[i], L = Math.sqrt(dx * dx + dy * dy) + 1e-9;
                    if (L >= h) continue;
                    const k = 0.25 * (h - L) / L;
                    DX[i] -= k * dx; DY[i] -= k * dy; DX[j] += k * dx; DY[j] += k * dy;
                }
        }
        for (let i = 0; i < n; i++) { X[i] = Math.max(0, Math.min(w, X[i] + DX[i])); Y[i] = Math.max(0, Math.min(t, Y[i] + DY[i])); }
    }
    for (let i = 0; i < n; i++) { X[i] -= m; Y[i] -= m; }
    return { n, X, Y };
}

// Delaunay triangles by sweeping left to right; a triangle is finished once the sweep has passed its circle.
function triangles(P) {
    const n = P.n, order = Array.from({ length: n }, (_, i) => i).sort((a, b) => P.X[a] - P.X[b]);
    const X = Array.from(P.X), Y = Array.from(P.Y), done = [];
    X.push(-1e5, 640, 1e5); Y.push(-1e5, 2e5, -1e5);
    const circle = (a, b, c) => {
        const ax = X[a], ay = Y[a], bx = X[b] - ax, by = Y[b] - ay, cx = X[c] - ax, cy = Y[c] - ay, d = 2 * (bx * cy - by * cx);
        const B = bx * bx + by * by, C = cx * cx + cy * cy, ux = (cy * B - by * C) / d, uy = (bx * C - cx * B) / d;
        return { a, b, c, x: ax + ux, y: ay + uy, r: ux * ux + uy * uy };
    };
    let open = [circle(n, n + 1, n + 2)];
    for (const i of order) {
        const x = X[i], y = Y[i], keep = [], rim = new Map();
        for (const t of open) {
            const dx = x - t.x, dy = y - t.y;
            if (dx > 0 && dx * dx > t.r) { done.push(t); continue; }
            if (dx * dx + dy * dy >= t.r) { keep.push(t); continue; }
            for (const [u, v] of [[t.a, t.b], [t.b, t.c], [t.c, t.a]]) { const k = u < v ? u * 1e5 + v : v * 1e5 + u; if (rim.has(k)) rim.set(k, null); else rim.set(k, [u, v]); }
        }
        for (const e of rim.values()) if (e) keep.push(circle(e[0], e[1], i));
        open = keep;
    }
    return done.concat(open).filter(t => t.a < n && t.b < n && t.c < n);
}

function weibull(rnd) { return STRENGTH * Math.pow(-Math.log(1 - rnd()), 1 / 12); }

function makeNet(h, seed) {
    const rnd = randomizer(seed * 7919 + 13), P = scatter(h, rnd), n = P.n, len = (a, b) => Math.hypot(P.X[a] - P.X[b], P.Y[a] - P.Y[b]);
    for (let i = 0; i < 20; i++) rnd();
    const T = triangles(P).filter(t => Math.max(len(t.a, t.b), len(t.b, t.c), len(t.c, t.a)) < 2.2 * h), E = new Map();
    T.forEach((t, k) => { for (const [u, v] of [[t.a, t.b], [t.b, t.c], [t.c, t.a]]) { const a = Math.min(u, v), b = Math.max(u, v), q = a * 1e5 + b; if (E.has(q)) E.get(q).t1 = k; else E.set(q, { a, b, t0: k, t1: -1 }); } });
    const L = [...E.values()], m = L.length;
    const g = { h, n, m, nt: T.length, rnd, X0: P.X, Y0: P.Y, X: P.X.slice(), Y: P.Y.slice(), VX: new Float64Array(n), VY: new Float64Array(n), FX: new Float64Array(n), FY: new Float64Array(n),
        A: Int32Array.from(L, e => e.a), B: Int32Array.from(L, e => e.b), T0: Int32Array.from(L, e => e.t0), T1: Int32Array.from(L, e => e.t1),
        TA: Int32Array.from(T, t => t.a), TB: Int32Array.from(T, t => t.b), TC: Int32Array.from(T, t => t.c),
        L0: Float64Array.from(L, e => len(e.a, e.b)), R: new Float64Array(m), S: new Float64Array(m), alive: new Uint8Array(m).fill(1), deg: new Int32Array(n), gone: new Uint8Array(T.length), broken: 0, dry: 0,
        VTX: new Float64Array(T.length + m), VTY: new Float64Array(T.length + m) };
    for (let e = 0; e < m; e++) { g.R[e] = g.L0[e]; g.S[e] = weibull(rnd); g.deg[g.A[e]]++; g.deg[g.B[e]]++; }
    return g;
}

function flip(g, e, on) {                                                    // break (on 0) or mend (on 1) one link
    const d = on ? 1 : -1;
    g.alive[e] = on; g.deg[g.A[e]] += d; g.deg[g.B[e]] += d; g.broken -= d; g.gone[g.T0[e]] -= d;
    if (g.T1[e] >= 0) g.gone[g.T1[e]] -= d;
}

// Moves every point toward balance, a fixed number of passes.
function relax(g, bond) {
    const Math = globalThis.Math, { n, m, A, B, R, X, Y, X0, Y0, VX, VY, FX, FY, alive, deg } = g;
    for (let it = 0; it < ITERS; it++) {
        for (let i = 0; i < n; i++) { FX[i] = bond * (X0[i] - X[i]); FY[i] = bond * (Y0[i] - Y[i]); }
        for (let e = 0; e < m; e++) {
            if (!alive[e]) continue;
            const a = A[e], b = B[e], dx = X[b] - X[a], dy = Y[b] - Y[a], L = Math.sqrt(dx * dx + dy * dy) + 1e-9, k = (L - R[e]) / L;
            FX[a] += k * dx; FY[a] += k * dy; FX[b] -= k * dx; FY[b] -= k * dy;
        }
        for (let i = 0; i < n; i++) {
            const d = 1 / (0.75 * Math.max(1, deg[i] + bond));
            VX[i] = 0.85 * VX[i] + d * FX[i]; VY[i] = 0.85 * VY[i] + d * FY[i]; X[i] += VX[i]; Y[i] += VY[i];
        }
    }
}

// One frame. o: bond, shrink, dry (creep per frame), run (strength left beside a break), wet(x, y) 0/1 or null, weak(x, y) 0..1 or null
function advance(g, o) {
    const Math = globalThis.Math, { m, A, B, X, Y, X0, Y0, R, S, L0, T0, T1, alive, gone, rnd } = g, wet = o.wet, weak = o.weak, run = o.run;
    g.dry = Math.min(1, g.dry + 1 / 150);
    const goal = 1 - o.shrink * g.dry, creep = g.dry < 1 ? 1 : o.dry;
    for (let e = 0; e < m; e++) {
        const a = A[e], b = B[e];
        if (wet && wet((X0[a] + X0[b]) * 0.5, (Y0[a] + Y0[b]) * 0.5)) {      // wet: the crack closes and the pull goes
            if (!alive[e]) { flip(g, e, 1); S[e] = weibull(rnd); }
            const dx = X[b] - X[a], dy = Y[b] - Y[a];
            R[e] = Math.sqrt(dx * dx + dy * dy);
        }
        R[e] += creep * (L0[e] * goal - R[e]);
    }
    relax(g, o.bond);
    const over = [];
    for (let e = 0; e < m; e++) {
        if (!alive[e]) continue;
        const a = A[e], b = B[e], dx = X[b] - X[a], dy = Y[b] - Y[a], pull = Math.sqrt(dx * dx + dy * dy) / R[e] - 1;
        let s = S[e];
        if (pull < s * run * 0.5) continue;
        if (gone[T0[e]] === 1 || (T1[e] >= 0 && gone[T1[e]] === 1)) s *= run;
        if (weak) s *= 0.55 + 1.05 * weak((X0[a] + X0[b]) * 0.5, (Y0[a] + Y0[b]) * 0.5);
        if (pull > s) over.push([pull / s, e]);
    }
    over.sort((p, q) => q[0] - p[0]);
    const used = new Set();
    for (const [, e] of over) {
        if (used.size >= 2 * BREAKS) break;
        if (used.has(A[e]) || used.has(B[e])) continue;
        used.add(A[e]); used.add(B[e]); flip(g, e, 0);
    }
}

// Broken links -> smooth lines through the gaps. Writes x0 y0 x1 y1 r0 r1 per segment into S6; returns how many.
function trace(g, width, S6, max) {
    const Math = globalThis.Math, { h, m, nt, A, B, X, Y, T0, T1, TA, TB, TC, R, alive } = g;
    const vx = g.VTX, vy = g.VTY, near = new Map(), rad = new Map(), E = [];
    const join = (v, w, r) => { if (near.has(v)) { near.get(v).push(w); rad.get(v).push(r); } else { near.set(v, [w]); rad.set(v, [r]); } };
    for (let e = 0; e < m; e++) {
        if (alive[e]) continue;
        const a = A[e], b = B[e], u = T0[e], v = T1[e] >= 0 ? T1[e] : nt + e;
        for (const t of [u, v]) if (!near.has(t)) {
            if (t < nt) { vx[t] = (X[TA[t]] + X[TB[t]] + X[TC[t]]) / 3; vy[t] = (Y[TA[t]] + Y[TB[t]] + Y[TC[t]]) / 3; }
            else { vx[t] = (X[a] + X[b]) / 2; vy[t] = (Y[a] + Y[b]) / 2; }
        }
        const gap = Math.max(0, Math.min(1, (Math.hypot(X[b] - X[a], Y[b] - Y[a]) - R[e]) / (0.35 * h)));
        const r = Math.max(0.5, Math.min(31, width * h * (0.05 + 0.175 * gap)));  // 31 px is what the color can carry
        join(u, v, r); join(v, u, r); E.push(u, v);
    }
    const P = new Map(), Q = new Map();
    for (const [v, w] of near) { const r = rad.get(v); let s = 0; for (const q of r) s += q; P.set(v, [vx[v], vy[v]]); Q.set(v, w.length === 1 ? Math.max(0.5, 0.3 * r[0]) : s / r.length); }
    for (let pass = 0; pass < 2; pass++) {                                   // ends stay, everything between moves toward its neighbors
        const N = [];
        for (const [v, w] of near) if (w.length > 1) { let x = 0, y = 0; for (const u of w) { const p = P.get(u); x += p[0]; y += p[1]; } const p = P.get(v); N.push([v, p[0] * 0.5 + x / w.length * 0.5, p[1] * 0.5 + y / w.length * 0.5]); }
        for (const [v, x, y] of N) P.set(v, [x, y]);
    }
    let n = 0;
    const put = (x0, y0, x1, y1, r0, r1) => {
        if (n >= max || Math.max(x0, x1) < -40 || Math.min(x0, x1) > W + 40 || Math.max(y0, y1) < -40 || Math.min(y0, y1) > H + 40) return;
        const k = 6 * n++; S6[k] = x0; S6[k + 1] = y0; S6[k + 2] = x1; S6[k + 3] = y1; S6[k + 4] = r0; S6[k + 5] = r1;
    };
    for (let i = 0; i < E.length; i += 2) {                                  // corners between two links are cut at the quarter points
        const u = E[i], v = E[i + 1], p = P.get(u), q = P.get(v), ru = Q.get(u), rv = Q.get(v), a = near.get(u).length === 2 ? 0.25 : 0, b = near.get(v).length === 2 ? 0.75 : 1;
        put(p[0] + (q[0] - p[0]) * a, p[1] + (q[1] - p[1]) * a, p[0] + (q[0] - p[0]) * b, p[1] + (q[1] - p[1]) * b, ru + (rv - ru) * a, ru + (rv - ru) * b);
    }
    for (const [v, w] of near) if (w.length === 2) {
        const p = P.get(v), a = P.get(w[0]), b = P.get(w[1]), r = Q.get(v), ra = Q.get(w[0]), rb = Q.get(w[1]);
        put(p[0] + (a[0] - p[0]) * 0.25, p[1] + (a[1] - p[1]) * 0.25, p[0] + (b[0] - p[0]) * 0.25, p[1] + (b[1] - p[1]) * 0.25, r + (ra - r) * 0.25, r + (rb - r) * 0.25);
    }
    return n;
}

// Tents and cones as in the line spike. Color: endpoints with the radius packed in, all within 0..1:
// R, B = (round(8 r) + (x / W + 0.25) / 1.5) / 256;  G, A = (y / H + 0.25) / 1.5
function build(S6, n, V, C) {
    const Math = globalThis.Math, sx = 2 / 1280, sy = 2 / 720, cs = [], sn = [], za = 0.5;
    let r = 0.5;
    for (let i = 0; i < n; i++) r = Math.max(r, S6[i * 6 + 4], S6[i * 6 + 5]);
    const RR = r + PAD, Qr = RR / Math.cos(Math.PI / (2 * FAN)), edge = za * (1 - RR / Qr), fan = FAN, verts = VERTS;
    for (let k = 0; k <= fan; k++) { cs.push(Qr * Math.cos(Math.PI * k / fan)); sn.push(Qr * Math.sin(Math.PI * k / fan)); }
    let p = 0, q = 0;
    for (let i = 0; i < n; i++) {
        const ax = S6[i * 6], ay = S6[i * 6 + 1], bx = S6[i * 6 + 2], by = S6[i * 6 + 3];
        let ux = bx - ax, uy = by - ay;
        const L = Math.sqrt(ux * ux + uy * uy);
        if (L > 1e-6) { ux /= L; uy /= L; } else { ux = 1; uy = 0; }
        const nx = -uy, ny = ux, a0 = ax * sx - 1, a1 = 1 - ay * sy, b0 = bx * sx - 1, b1 = 1 - by * sy;
        for (let side = -1; side <= 1; side += 2) {
            const ox = nx * RR * side, oy = ny * RR * side, c0 = (ax + ox) * sx - 1, c1 = 1 - (ay + oy) * sy, d0 = (bx + ox) * sx - 1, d1 = 1 - (by + oy) * sy;
            V[p++] = a0; V[p++] = a1; V[p++] = za; V[p++] = b0; V[p++] = b1; V[p++] = za; V[p++] = c0; V[p++] = c1; V[p++] = edge;
            V[p++] = c0; V[p++] = c1; V[p++] = edge; V[p++] = b0; V[p++] = b1; V[p++] = za; V[p++] = d0; V[p++] = d1; V[p++] = edge;
        }
        for (let e = 0; e < 2; e++) {
            const x = e ? bx : ax, y = e ? by : ay, s = e ? 1 : -1;
            for (let k = 0; k < fan; k++) {
                V[p++] = x * sx - 1; V[p++] = 1 - y * sy; V[p++] = za;
                for (let j = k; j < k + 2; j++) { V[p++] = (x + nx * cs[j] + ux * s * sn[j]) * sx - 1; V[p++] = 1 - (y + ny * cs[j] + uy * s * sn[j]) * sy; V[p++] = 0; }
            }
        }
        const c0 = (Math.min(250, Math.round(S6[i * 6 + 4] * 8)) + (ax / 1280 + 0.25) / 1.5) / 256, c1 = (ay / 720 + 0.25) / 1.5;
        const c2 = (Math.min(250, Math.round(S6[i * 6 + 5] * 8)) + (bx / 1280 + 0.25) / 1.5) / 256, c3 = (by / 720 + 0.25) / 1.5;
        for (let k = 0; k < verts; k++) { C[q++] = c0; C[q++] = c1; C[q++] = c2; C[q++] = c3; }
    }
}

// ---- Max side ----
const LAP = 1800;
const p = { shrink: 0.1, bond: 0.05, dry: 0.02, run: 0.5, spacing: 22, width: 1, band: 9, heal: 0, steer: 0, level: 0.5 };
let g = null, S6 = new Float64Array(MAXSEG * 6), V = null, C = null, MV = null, MC = null, room = 0, segs = 0, full = 0, shown = 0;
let raw = null, field = null, fw = 0, fh = 0, lap = 0, phase = 0, last = 0, log = [];
const zero = () => ({ f: 0, step: 0, draw: 0, frame: 0, worst: 0, lo: 1, hi: 0, segs: 0 });
let sum = zero(), sec = zero();

function sampler() {                                                         // picture brightness, blended between readback cells
    const fld = field, w = fw, h = fh, sx = fw / W, sy = fh / H, lev = p.level;
    return (x, y) => {
        let fx = x * sx - 0.5, fy = y * sy - 0.5;
        fx = fx < 0 ? 0 : fx > w - 1.001 ? w - 1.001 : fx; fy = fy < 0 ? 0 : fy > h - 1.001 ? h - 1.001 : fy;
        const i = fx | 0, j = fy | 0, a = fx - i, b = fy - j, k = j * w + i;
        const v = 0.5 + 2 * ((fld[k] * (1 - a) + fld[k + 1] * a) * (1 - b) + (fld[k + w] * (1 - a) + fld[k + w + 1] * a) * b - lev);
        return v < 0 ? 0 : v > 1 ? 1 : v;
    };
}

function restart() { g = makeNet(p.spacing, Date.now() % 100000 + 1); phase = 0; }

function anything(...a) {
    if (messagename !== "pic") return;
    const m = new JitterMatrix(a[a.length - 1]), w = m.dim[0], h = m.dim[1];
    if (m.planecount !== 4 || m.type !== "float32") return;
    if (!raw || raw.length !== w * h * 4) { raw = new Float32Array(w * h * 4); field = new Float32Array(w * h); fw = w; fh = h; }
    m.copymatrixtoarray(raw);
    for (let i = 0; i < w * h; i++) field[i] = raw[i * 4 + 1];
}

function wetness() {
    const s = p.heal && field ? sampler() : null, tall = 0.1 * H, y0 = (phase * 1.3 - 0.15) * H, on = p.band > 0 && g.dry >= 1;
    if (!on && !s) return null;
    return (x, y) => (on && y > y0 - tall && y < y0 + tall) || (s !== null && s(x, y) > 0.5);
}

function render() {
    segs = trace(g, p.width, S6, MAXSEG); full = segs >= MAXSEG ? 1 : full;
    const need = Math.max(BUCKET, Math.ceil(segs / BUCKET) * BUCKET);
    if (need !== room) {                                                     // sizes change in steps, not every frame
        room = need;
        V = new Float32Array(room * VERTS * 3); C = new Float32Array(room * VERTS * 4);
        if (MV) { MV.freepeer(); MC.freepeer(); }
        MV = new JitterMatrix(3, "float32", room * VERTS); MC = new JitterMatrix(4, "float32", room * VERTS);
        shown = 0;
    }
    build(S6, segs, V, C);
    if (shown > segs) V.fill(0, segs * VERTS * 3, shown * VERTS * 3);        // unused triangles collapse to nothing
    shown = segs;
    MC.copyarraytomatrix(C); MV.copyarraytomatrix(V);
    outlet(1, "jit_matrix", MC.name);
    outlet(0, "jit_matrix", MV.name);
}

function bang() {
    const t0 = Date.now(), frame = last ? t0 - last : 0;
    last = t0;
    lap = (lap + 1 / LAP) % 1;
    outlet(3, "param", "lap", lap);
    if (!g) { restart(); return; }
    if (g.dry >= 1) phase = (phase + p.band / 3600) % 1;
    advance(g, { bond: p.bond, shrink: p.shrink, dry: p.dry, run: p.run, wet: wetness(), weak: p.steer && field ? sampler() : null });
    const t1 = Date.now();
    render();
    const t2 = Date.now(), share = g.broken / g.m;
    for (const q of [sum, sec]) { q.f++; q.step += t1 - t0; q.draw += t2 - t1; q.frame += frame; q.worst = Math.max(q.worst, t2 - t0); q.lo = Math.min(q.lo, share); q.hi = Math.max(q.hi, share); q.segs = Math.max(q.segs, segs); }
    if (sec.f === 60) {
        outlet(4, 0, "set", g.n + " points, " + (share * 100).toFixed(1) + "% cracked | net " + (sec.step / 60).toFixed(1) + " ms, draw script " + (sec.draw / 60).toFixed(1) + " ms, frame " + (sec.frame / 60).toFixed(1) + " ms" + (segs >= MAXSEG ? " | FULL: raise Spacing" : ""));
        sec = zero();
    }
    if (sum.f === 1800) report();
}

function report() {
    const s = sum;
    log.push("30 s: net " + (s.step / s.f).toFixed(2) + " ms, draw script " + (s.draw / s.f).toFixed(2) + " ms, frame " + (s.frame / s.f).toFixed(2) + " ms, slowest script " + s.worst + " ms; cracked " + (100 * s.lo).toFixed(1) + " to " + (100 * s.hi).toFixed(1) + "%, lines up to " + s.segs
        + " | " + g.n + " points | " + Object.keys(p).map(k => k + " " + p[k]).join(", "));
    sum = zero();
    outlet(4, 1, "set", log[log.length - 1].split(" | ")[0]);
    try {
        const f = new File(this.patcher.filepath.replace(/[^\/]*$/, "") + "cracks_result.txt", "write", "TEXT");
        f.eof = 0; log.forEach(l => f.writeline(l)); f.close();
    } catch (e) { outlet(4, 1, "set", "could not save the results: " + e); }
}

function put(k, v, lo, hi) { p[k] = Math.max(lo, Math.min(hi, v)); }
function shrink(v) { put("shrink", v, 0, 0.2); }
function bond(v) { put("bond", v, 0.01, 0.2); }
function dry(v) { put("dry", v, 0.002, 0.2); }
function run(v) { put("run", v, 0.3, 1); }
function width(v) { put("width", v, 0.1, 3); }
function band(v) { put("band", v, 0, 60); }
function heal(v) { p.heal = v ? 1 : 0; }
function steer(v) { p.steer = v ? 1 : 0; }
function level(v) { put("level", v, 0, 1); }
function spacing(v) { v = Math.max(16, Math.min(60, v)); if (v !== p.spacing) { p.spacing = v; g = null; } }
