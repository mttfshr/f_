// f_crack.js (v8) -- the film of f_crack: points held to a surface by springs and to each other by links.  Drying shortens the
// links, and a link stretched past its strength breaks; the broken ones are traced into lines.  .specify/stable/f_crack/plan.md
//
// In:  bang (once per frame); jit_matrix (readback of the picture, any size, 4-plane float32, planes A R G B, row 0 at the top: red =
//      brightness); dim W H (the render size: only its shape counts); the controls shrink, bond, dry, run, spacing, width, level,
//      heal, steer, reach, fade; hit x y (0 to 1, from the top left; without a place: anywhere); wet; restart; timing 0|1
// Out: 0 jit_matrix, vertices of the lines; 1 jit_matrix, their colors, sent first (both: see f_lines.js).  A piece runs the way
//      its crack ran, and its brightness is 1 when the crack opens, falling to 1/e in Fade seconds
//      2 and 3 the same for the pull field (see makeTearer)
//      4 set <text>: a note when the line limit is reached, empty otherwise
//      5 timing: ms <film> <drawing> <slowest call>, averages per frame, every 5 s while timing is on
//
// The film is .specify/cracks/spike/gl_cracks.js.  Lengths are pixels of a frame 720 high, whatever the render size.  k is this
// frame's length in units of 1/60 s, at which the rates were set.  Per-frame work is in small functions, one link or point a call, with
// what they use kept in the closure: Max runs these fast more dependably (docs/max-reference/v8_script_speed.md).
autowatch = 1;
inlets = 1;
outlets = 6;

const lines = require("f_lines");
const H = 720, CAP = 6000, ROOM = 20000;            // ROOM: pieces traced before the thinnest are left out
const PASSES = 10, BREAKS = 8, STRENGTH = 0.08;     // BREAKS: links that may break in 1/60 s
const DRYING = 2.5, HIT_TIME = 0.25, HIT_R = 90, HIT_PUSH = 20, HITS = 16, K_MAX = 3;

// ---- math: no Max calls below this line until "Max side" ----

function randomizer(seed) { let s = seed >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }

// Dry 0 to 1 -> the share of the way to dry that wet film goes in 1/60 s: .002 to .2, .02 in the middle
function dryness(v) { return 0.002 * Math.pow(100, v); }

// The film is built in short stretches: these three are generators, and whoever calls them decides how much to do in a frame.
// Random points over the frame and a margin (the film's own edge stays out of sight), pushed apart to spacing h.
function* scatter(W, h, rnd) {
    const Math = globalThis.Math, m = 2 * h, w = W + 2 * m, t = H + 2 * m, n = Math.round(2 * w * t / (Math.sqrt(3) * h * h));
    const X = new Float64Array(n), Y = new Float64Array(n), gw = Math.ceil(w / h) + 1, gh = Math.ceil(t / h) + 1;
    const head = new Int32Array(gw * gh), next = new Int32Array(n), DX = new Float64Array(n), DY = new Float64Array(n);
    function apart(i, j) {
        const dx = X[j] - X[i], dy = Y[j] - Y[i], L = Math.sqrt(dx * dx + dy * dy) + 1e-9;
        if (L >= h) return;
        const q = 0.25 * (h - L) / L;
        DX[i] -= q * dx; DY[i] -= q * dy; DX[j] += q * dx; DY[j] += q * dy;
    }
    function around(i) {
        const cx = X[i] / h | 0, cy = Y[i] / h | 0;
        for (let b = Math.max(0, cy - 1); b <= Math.min(gh - 1, cy + 1); b++)
            for (let a = Math.max(0, cx - 1); a <= Math.min(gw - 1, cx + 1); a++)
                for (let j = head[b * gw + a]; j >= 0; j = next[j]) if (j > i) apart(i, j);
    }
    function shift(i) { X[i] = Math.max(0, Math.min(w, X[i] + DX[i])); Y[i] = Math.max(0, Math.min(t, Y[i] + DY[i])); }
    for (let i = 0; i < n; i++) { X[i] = rnd() * w; Y[i] = rnd() * t; }
    for (let it = 0; it < 14; it++) {
        head.fill(-1); DX.fill(0); DY.fill(0);
        for (let i = 0; i < n; i++) { const c = (Y[i] / h | 0) * gw + (X[i] / h | 0); next[i] = head[c]; head[c] = i; }
        for (let i = 0; i < n; i++) { around(i); if (i % 1000 === 999) yield; }
        for (let i = 0; i < n; i++) shift(i);
        yield;
    }
    for (let i = 0; i < n; i++) { X[i] -= m; Y[i] -= m; }
    return { n, X, Y };
}

// Delaunay triangles by sweeping left to right; a triangle is finished once the sweep has passed its circle.
function* triangles(P) {
    const n = P.n, order = Array.from({ length: n }, (_, i) => i).sort((a, b) => P.X[a] - P.X[b]);
    const X = Array.from(P.X), Y = Array.from(P.Y), done = [];
    X.push(-1e5, 640, 1e5); Y.push(-1e5, 2e5, -1e5);
    const circle = (a, b, c) => {
        const ax = X[a], ay = Y[a], bx = X[b] - ax, by = Y[b] - ay, cx = X[c] - ax, cy = Y[c] - ay, d = 2 * (bx * cy - by * cx);
        const B = bx * bx + by * by, C = cx * cx + cy * cy, ux = (cy * B - by * C) / d, uy = (bx * C - cx * B) / d;
        return { a, b, c, x: ax + ux, y: ay + uy, r: ux * ux + uy * uy };
    };
    let open = [circle(n, n + 1, n + 2)], count = 0;
    for (const i of order) {
        if (++count % 100 === 0) yield;
        const x = X[i], y = Y[i], keep = [], rim = new Map();
        for (const t of open) {
            const dx = x - t.x, dy = y - t.y;
            if (dx > 0 && dx * dx > t.r) { done.push(t); continue; }
            if (dx * dx + dy * dy >= t.r) { keep.push(t); continue; }
            for (const [u, v] of [[t.a, t.b], [t.b, t.c], [t.c, t.a]]) { const q = u < v ? u * 1e5 + v : v * 1e5 + u; if (rim.has(q)) rim.set(q, null); else rim.set(q, [u, v]); }
        }
        for (const e of rim.values()) if (e) keep.push(circle(e[0], e[1], i));
        open = keep;
    }
    return done.concat(open).filter(t => t.a < n && t.b < n && t.c < n);
}

function weibull(rnd) { return STRENGTH * Math.pow(-Math.log(1 - rnd()), 1 / 12); }

// The points, the links between them (A, B: a link's points; T0, T1: the triangles beside it, T1 -1 at the film's edge) and their state
function* makeNet(W, h, seed) {
    const rnd = randomizer(seed * 7919 + 13), P = yield* scatter(W, h, rnd), n = P.n, len = (a, b) => Math.hypot(P.X[a] - P.X[b], P.Y[a] - P.Y[b]);
    for (let i = 0; i < 20; i++) rnd();
    const all = yield* triangles(P), short = t => Math.max(len(t.a, t.b), len(t.b, t.c), len(t.c, t.a)) < 2.2 * h;
    const T = all.filter(short), wide = all.filter(t => !short(t)), E = new Map();      // wide: no part of the film, only covered in the pull field
    yield;
    for (let i = 0; i < T.length; i++) {
        const t = T[i];
        for (const [u, v] of [[t.a, t.b], [t.b, t.c], [t.c, t.a]]) { const a = Math.min(u, v), b = Math.max(u, v), q = a * 1e5 + b; if (E.has(q)) E.get(q).t1 = i; else E.set(q, { a, b, t0: i, t1: -1 }); }
        if (i % 500 === 499) yield;
    }
    yield;
    const L = [...E.values()], m = L.length, F = k => new Float64Array(k), I = f => Int32Array.from(L, f);
    const g = { W, h, n, m, nt: T.length, rnd, broken: 0, dry: 0,
        X0: P.X, Y0: P.Y, X: P.X.slice(), Y: P.Y.slice(), HX: P.X.slice(), HY: P.Y.slice(), VX: F(n), VY: F(n), FX: F(n), FY: F(n), deg: new Int32Array(n),
        A: I(e => e.a), B: I(e => e.b), T0: I(e => e.t0), T1: I(e => e.t1), L0: Float64Array.from(L, e => len(e.a, e.b)),
        R: F(m), S: F(m), MX: F(m), MY: F(m), LIT: F(m), alive: new Uint8Array(m).fill(1),
        TA: Int32Array.from(T, t => t.a), TB: Int32Array.from(T, t => t.b), TC: Int32Array.from(T, t => t.c), gone: new Uint8Array(T.length),
        now: 0, BORN: F(m), ran: new Int8Array(m), first: F(T.length),        // seconds; when a link broke; 1 if the crack ran from T0 to T1, -1 back; when a triangle first cracked
        wide: Int32Array.from(wide.flatMap(t => [t.a, t.b, t.c])) };
    yield;
    for (let e = 0; e < m; e++) {
        const a = g.A[e], b = g.B[e];
        g.R[e] = g.L0[e]; g.S[e] = weibull(rnd); g.deg[a]++; g.deg[b]++;
        g.MX[e] = (g.X0[a] + g.X0[b]) * 0.5; g.MY[e] = (g.Y0[a] + g.Y0[b]) * 0.5;
    }
    return g;
}

// One film, from a net.  step(o, pic, k): o holds bond, shrink, creep, run, heal, steer, level;
// pic is null or { a, w, h }, brightness by row.
function makeFilm(g) {
    const Math = globalThis.Math, sqrt = Math.sqrt, { W, n, m, nt, rnd, X0, Y0, X, Y, HX, HY, VX, VY, FX, FY, deg, A, B, T0, T1, L0, R, S, MX, MY, LIT, alive, TA, TB, TC, gone, BORN, ran, first } = g;
    const OE = new Int32Array(m), OP = new Float64Array(m), used = new Uint8Array(n);
    let over = 0, soaked = 0, dented = false, hits = [];
    // of the frame being worked on
    let bond = 0, run = 0, goal = 1, creep = 1, level = 0.5, healing = false, steering = false, pa = null, pw = 0, ph = 0, sx = 0, sy = 0;

    function flip(e, on) {                                                   // break (on 0) or mend (on 1) one link
        const d = on ? 1 : -1;
        alive[e] = on; deg[A[e]] += d; deg[B[e]] += d; g.broken -= d; gone[T0[e]] -= d;
        if (T1[e] >= 0) gone[T1[e]] -= d;
    }
    function open(e) {                                                       // break a link, noting when and which way the crack ran: from what was cracked already
        const u = T0[e], v = T1[e], a = gone[u] > 0, b = v >= 0 && gone[v] > 0;
        ran[e] = a === b ? (a && first[u] < first[v] ? -1 : 1) : a ? 1 : -1;      // two cracks meeting: toward the older one
        BORN[e] = g.now;
        if (!a) first[u] = g.now;
        if (v >= 0 && !b) first[v] = g.now;
        flip(e, 0);
    }
    function look(e) {                                                       // the picture at a link, blended: .5 where it is as bright as Level
        let fx = MX[e] * sx - 0.5, fy = MY[e] * sy - 0.5;
        fx = fx < 0 ? 0 : fx > pw - 1.001 ? pw - 1.001 : fx; fy = fy < 0 ? 0 : fy > ph - 1.001 ? ph - 1.001 : fy;
        const i = fx | 0, j = fy | 0, a = fx - i, b = fy - j, q = j * pw + i;
        const v = 0.5 + 2 * ((pa[q] * (1 - a) + pa[q + 1] * a) * (1 - b) + (pa[q + pw] * (1 - a) + pa[q + pw + 1] * a) * b - level);
        LIT[e] = v < 0 ? 0 : v > 1 ? 1 : v;
    }
    function soak(e) {                                                       // wet: the crack closes and the pull goes
        if (!alive[e]) { flip(e, 1); S[e] = weibull(rnd); }
        const dx = X[B[e]] - X[A[e]], dy = Y[B[e]] - Y[A[e]];
        R[e] = sqrt(dx * dx + dy * dy);
    }
    function dryLink(e) {
        if (soaked > 0 || (healing && LIT[e] > 0.5)) soak(e);
        R[e] += creep * (L0[e] * goal - R[e]);
    }

    function hold(i) { FX[i] = bond * (HX[i] - X[i]); FY[i] = bond * (HY[i] - Y[i]); }
    function tug(e) {
        if (!alive[e]) return;
        const a = A[e], b = B[e], dx = X[b] - X[a], dy = Y[b] - Y[a], L = sqrt(dx * dx + dy * dy) + 1e-9, q = (L - R[e]) / L;
        FX[a] += q * dx; FY[a] += q * dy; FX[b] -= q * dx; FY[b] -= q * dy;
    }
    function move(i) {
        const c = deg[i] + bond, d = 1 / (0.75 * (c > 1 ? c : 1));
        VX[i] = 0.85 * VX[i] + d * FX[i]; VY[i] = 0.85 * VY[i] + d * FY[i]; X[i] += VX[i]; Y[i] += VY[i];
    }
    function relax() { for (let i = 0; i < n; i++) hold(i); for (let e = 0; e < m; e++) tug(e); for (let i = 0; i < n; i++) move(i); }

    function strain(e) {                                                     // lists a link pulled past its strength
        if (!alive[e]) return;
        const dx = X[B[e]] - X[A[e]], dy = Y[B[e]] - Y[A[e]], pull = sqrt(dx * dx + dy * dy) / R[e] - 1;
        let s = S[e];
        if (pull < s * run * 0.5) return;
        if (gone[T0[e]] === 1 || (T1[e] >= 0 && gone[T1[e]] === 1)) s *= run;    // beside one break a link is weaker: this is what makes cracks run
        if (steering) s *= 0.55 + 1.45 * LIT[e];                             // half as strong in the dark, twice in the light
        if (pull > s) { OE[over] = e; OP[over++] = pull / s; }
    }
    function worst() { let b = -1, v = 0; for (let i = 0; i < over; i++) if (OP[i] > v) { v = OP[i]; b = i; } return b; }
    function snap(most) {                                                    // the most overloaded first, no two sharing a point
        for (let c = 0; c < most;) {
            const i = worst();
            if (i < 0) break;
            const e = OE[i];
            OP[i] = 0;
            if (used[A[e]] || used[B[e]]) continue;
            used[A[e]] = used[B[e]] = 1; open(e); c++;
        }
        for (let i = 0; i < over; i++) used[A[OE[i]]] = used[B[OE[i]]] = 0;
    }

    function dent(i, x, y, push) {
        const dx = X0[i] - x, dy = Y0[i] - y, d = sqrt(dx * dx + dy * dy) + 1e-6, q = push / HIT_R * Math.exp(1 - d / HIT_R);
        HX[i] += q * dx; HY[i] += q * dy;
    }
    function press(q, k) {                                                   // the surface is pushed outward from the point and springs back
        const push = HIT_PUSH * q.size * Math.sin(Math.PI * Math.min(1, (q.t + k / 120) / HIT_TIME));
        for (let i = 0; i < n; i++) dent(i, q.x, q.y, push);
        q.t += k / 60;
    }
    function surface(k) {
        if (dented) { HX.set(X0); HY.set(Y0); dented = false; }
        if (!hits.length) return;
        for (const q of hits) press(q, k);
        hits = hits.filter(q => q.t < HIT_TIME - 1e-6);
        dented = true;
    }

    return {
        g,
        wet() { soaked = 2; },
        hit(x, y, size) { if (hits.length >= HITS) hits.shift(); hits.push({ x, y, size, t: 0 }); },
        step(o, pic, k) {
            bond = o.bond; run = o.run; level = o.level;
            g.now += k / 60;
            g.dry = Math.min(1, g.dry + k / (60 * DRYING));
            goal = 1 - o.shrink * g.dry; creep = g.dry < 1 ? 1 : k === 1 ? o.creep : 1 - Math.pow(1 - o.creep, k);
            const see = pic !== null && pic.w > 1 && pic.h > 1;
            healing = see && !!o.heal; steering = see && !!o.steer;
            if (healing || steering) { pa = pic.a; pw = pic.w; ph = pic.h; sx = pw / W; sy = ph / H; for (let e = 0; e < m; e++) look(e); }
            surface(k);
            for (let e = 0; e < m; e++) dryLink(e);
            if (soaked) soaked--;
            for (let i = 0; i < PASSES; i++) relax();
            over = 0;
            for (let e = 0; e < m; e++) strain(e);
            if (over) snap(Math.max(1, Math.round(BREAKS * k)));
        }
    };
}

// Broken links -> smooth lines through the gaps.  trace(width, out, room, fade, reach) writes 8 numbers a piece, as f_lines.js reads them, and returns how many.
// A line runs between triangle centers (nodes 0 to nt - 1) and, at the film's edge, link middles (nt + e).
function makeTracer(g) {
    const Math = globalThis.Math, sqrt = Math.sqrt, { W, h, m, nt, A, B, X, Y, R, T0, T1, TA, TB, TC, alive, BORN, ran } = g, N = nt + m;
    const cnt = new Uint8Array(N), to = new Int32Array(3 * N), wide = new Float64Array(3 * N), px = new Float64Array(N), py = new Float64Array(N), qx = new Float64Array(N), qy = new Float64Array(N), rad = new Float64Array(N), lit = new Float64Array(3 * N), way = new Int8Array(3 * N);      // way: 1 the crack ran out of the node here, -1 into it
    const list = new Int32Array(N), EU = new Int32Array(m), EV = new Int32Array(m), EE = new Int32Array(m);
    let nodes = 0, links = 0, out = null, room = 0, made = 0, width = 1, fade = 1, margin = 40;

    function visit(v, a, b) {
        if (cnt[v]) return;
        list[nodes++] = v;
        if (v < nt) { px[v] = (X[TA[v]] + X[TB[v]] + X[TC[v]]) / 3; py[v] = (Y[TA[v]] + Y[TB[v]] + Y[TC[v]]) / 3; }
        else { px[v] = (X[a] + X[b]) / 2; py[v] = (Y[a] + Y[b]) / 2; }
    }
    function join(v, w, r, f, d) { const i = 3 * v + cnt[v]++; to[i] = w; wide[i] = r; lit[i] = f; way[i] = d; }
    function fresh(e) { return Math.exp((BORN[e] - g.now) / fade); }
    function gap(e) {
        if (alive[e]) return;
        const a = A[e], b = B[e], u = T0[e], v = T1[e] >= 0 ? T1[e] : nt + e, dx = X[b] - X[a], dy = Y[b] - Y[a];
        visit(u, a, b); visit(v, a, b);
        const open = Math.max(0, Math.min(1, (sqrt(dx * dx + dy * dy) - R[e]) / (0.35 * h))), r = Math.max(0.5, Math.min(lines.RADIUS_MAX, width * h * (0.05 + 0.175 * open)));
        f = fresh(e);
        join(u, v, r, f, ran[e]); join(v, u, r, f, -ran[e]); EE[links] = e; EU[links] = u; EV[links++] = v;
    }
    function thickness(v) {                                                  // the mean of what meets here; a loose end is thin
        const i = 3 * v, c = cnt[v];
        let s = wide[i];
        if (c === 1) { rad[v] = Math.max(0.5, 0.3 * s); return; }
        for (let j = 1; j < c; j++) s += wide[i + j];
        rad[v] = s / c;
    }
    function ease(v) {                                                       // ends stay, everything between moves toward its neighbors
        const i = 3 * v, c = cnt[v];
        qx[v] = px[v]; qy[v] = py[v];
        if (c < 2) return;
        let x = 0, y = 0;
        for (let j = 0; j < c; j++) { x += px[to[i + j]]; y += py[to[i + j]]; }
        qx[v] = px[v] * 0.5 + x / c * 0.5; qy[v] = py[v] * 0.5 + y / c * 0.5;
    }
    function keep(v) { px[v] = qx[v]; py[v] = qy[v]; }
    // The piece from share a to share b of the way from node u to node v; ru, rv: radii at the nodes
    function put(u, v, a, b, f) {
        const x = px[u], y = py[u], dx = px[v] - x, dy = py[v] - y, x0 = x + dx * a, y0 = y + dy * a, x1 = x + dx * b, y1 = y + dy * b, r = rad[u], d = rad[v] - r;
        write(x0, y0, x1, y1, r + d * a, r + d * b, f, f);
    }
    function write(x0, y0, x1, y1, r0, r1, b0, b1) {
        if (made >= room || (x0 < -margin && x1 < -margin) || (x0 > W + margin && x1 > W + margin) || (y0 < -margin && y1 < -margin) || (y0 > H + margin && y1 > H + margin)) return;
        const i = 8 * made++;
        out[i] = x0; out[i + 1] = y0; out[i + 2] = x1; out[i + 3] = y1; out[i + 4] = r0; out[i + 5] = r1; out[i + 6] = b0; out[i + 7] = b1;
    }
    function straight(i) {
        const e = EE[i], back = ran[e] < 0, u = back ? EV[i] : EU[i], v = back ? EU[i] : EV[i];
        put(u, v, cnt[u] === 2 ? 0.25 : 0, cnt[v] === 2 ? 0.75 : 1, fresh(e));
    }
    function bend(v) {                                                       // corners between two links are cut at the quarter points
        if (cnt[v] !== 2) return;
        const j = 3 * v, second = way[j] !== way[j + 1] || lit[j + 1] >= lit[j] ? j + 1 : j;           // where two start or end here, the newer decides
        const other = second === j ? j + 1 : j, i = way[second] > 0 ? other : second, o = way[second] > 0 ? second : other;      // from i to o
        const a = to[i], b = to[o], x = px[v], y = py[v], r = rad[v];
        write(x + (px[a] - x) * 0.25, y + (py[a] - y) * 0.25, x + (px[b] - x) * 0.25, y + (py[b] - y) * 0.25, r + (rad[a] - r) * 0.25, r + (rad[b] - r) * 0.25, lit[i], lit[o]);
    }
    return function (widthNow, S, most, fadeNow, reach) {
        for (let i = 0; i < nodes; i++) cnt[list[i]] = 0;
        width = widthNow; fade = fadeNow || 1; margin = Math.max(40, (reach || 0) + 10); out = S; room = most; nodes = links = made = 0;
        for (let e = 0; e < m; e++) gap(e);
        for (let i = 0; i < nodes; i++) thickness(list[i]);
        for (let pass = 0; pass < 2; pass++) { for (let i = 0; i < nodes; i++) ease(list[i]); for (let i = 0; i < nodes; i++) keep(list[i]); }
        for (let i = 0; i < links; i++) straight(i);
        for (let i = 0; i < nodes; i++) bend(list[i]);
        return made;
    };
}

// Too many pieces: leaves out the thinnest, by eighths of a pixel, and closes the gaps in the list.  Returns how many are left.
const CLASSES = 8 * 31 + 1, tally = new Int32Array(CLASSES);
function thicknessClass(S, i) { return Math.min(CLASSES - 1, Math.max(S[8 * i + 4], S[8 * i + 5]) * 8 | 0); }
function thin(S, n, most) {
    if (n <= most) return n;
    tally.fill(0);
    for (let i = 0; i < n; i++) tally[thicknessClass(S, i)]++;
    let c = CLASSES - 1, left = most, kept = 0;
    while (tally[c] <= left) left -= tally[c--];                             // class c is the one that only partly fits
    for (let i = 0; i < n; i++) {
        const q = thicknessClass(S, i);
        if (q < c || (q === c && left-- <= 0)) continue;
        if (kept !== i) S.copyWithin(8 * kept, 8 * i, 8 * i + 8);
        kept++;
    }
    return kept;
}

// The film as triangles, each corner colored with how far it has been pulled, so the graphics card fills in between.  A triangle with a
// broken link is drawn again in front, cut along its cracks, so the pull flips there at once instead of turning over a whole triangle.
// Where the net has a hole (g.wide) the pull is carried straight across.
// Color: 0.5 + pull / frame width, 0.5 + pull / frame height, 0.5, 1.  Positions run -1 to 1, y up.
function makeTearer(g) {
    const Math = globalThis.Math, { W, nt, m, A, B, T0, T1, TA, TB, TC, X, Y, X0, Y0, alive, gone, wide } = g;
    const EA = new Int32Array(nt), EB = new Int32Array(nt), EC = new Int32Array(nt), sx = 2 / W, sy = 2 / H;      // the link facing each corner
    let V = null, C = null, p = 0, q = 0;
    function face(t, e) {
        if (t < 0) return;
        const a = A[e], b = B[e];
        if (TA[t] !== a && TA[t] !== b) EA[t] = e; else if (TB[t] !== a && TB[t] !== b) EB[t] = e; else EC[t] = e;
    }
    for (let e = 0; e < m; e++) { face(T0[e], e); face(T1[e], e); }

    function put(x, y, z, u, v) { V[p++] = x * sx - 1; V[p++] = 1 - y * sy; V[p++] = z; C[q++] = 0.5 + u / W; C[q++] = 0.5 + v / H; C[q++] = 0.5; C[q++] = 1; }
    function point(i, z) { put(X[i], Y[i], z, X[i] - X0[i], Y[i] - Y0[i]); }
    function whole(t) { point(TA[t], 0.2); point(TB[t], 0.2); point(TC[t], 0.2); }

    // The part of a triangle nearest corner i; j, k the others; ij, ik whether those links hold, jk the one facing it; cx, cy its center
    function part(i, j, k, ij, ik, jk, cx, cy) {
        const ui = X[i] - X0[i], vi = Y[i] - Y0[i], uj = X[j] - X0[j], vj = Y[j] - Y0[j], uk = X[k] - X0[k], vk = Y[k] - Y0[k];
        const J = ij || (ik && jk), K = ik || (ij && jk), c = 1 + J + K;     // which corners still hang together with i
        const uc = (ui + J * uj + K * uk) / c, vc = (vi + J * vj + K * vk) / c;
        half(i, ui, vi, j, ij ? (ui + uj) / 2 : ui, ij ? (vi + vj) / 2 : vi, cx, cy, uc, vc);
        half(i, ui, vi, k, ik ? (ui + uk) / 2 : ui, ik ? (vi + vk) / 2 : vi, cx, cy, uc, vc);
    }
    function half(i, ui, vi, j, um, vm, cx, cy, uc, vc) { put(X[i], Y[i], 0.6, ui, vi); put((X[i] + X[j]) / 2, (Y[i] + Y[j]) / 2, 0.6, um, vm); put(cx, cy, 0.6, uc, vc); }
    function cut(t) {
        const a = TA[t], b = TB[t], c = TC[t], bc = alive[EA[t]], ca = alive[EB[t]], ab = alive[EC[t]], cx = (X[a] + X[b] + X[c]) / 3, cy = (Y[a] + Y[b] + Y[c]) / 3;
        part(a, b, c, ab, ca, bc, cx, cy); part(b, a, c, ab, bc, ca, cx, cy); part(c, a, b, ca, bc, ab, cx, cy);
    }
    return {
        count() { let n = wide.length; for (let t = 0; t < nt; t++) n += gone[t] ? 21 : 3; return n; },
        build(verticesOut, colorsOut) { V = verticesOut; C = colorsOut; p = q = 0; for (let t = 0; t < nt; t++) { whole(t); if (gone[t]) cut(t); } for (let i = 0; i < wide.length; i++) point(wide[i], 0.2); }
    };
}

// ---- Max side ----

const BUILD_MS = 3;                                  // BUILD_MS: a frame's share of building a film
const p = { shrink: 0.1, bond: 0.1, dry: 0.5, run: 0.5, spacing: 40, width: 0.3, level: 0.5, heal: 1, steer: 0, reach: 20, fade: 0.5 };
const S = new Float64Array(ROOM * 8), mesh = lines.maker(), lineSheet = makeSheet(0, 1, 500 * lines.VERTS), fieldSheet = makeSheet(2, 3, 6000);
const o = { bond: 0, shrink: 0, creep: 0, run: 0, heal: 0, steer: 0, level: 0 };
let W = 0, film = null, trace = null, tear = null, coming = null, segs = 0;
let raw = null, pic = null, last = 0, frame = 1 / 60, wasFull = null;
let clocked = 0, since = 0, frames = 0, filmMs = 0, drawMs = 0, slowest = 0;

function limit(name, v, lo, hi) { v = Number(v); if (isFinite(v)) p[name] = Math.max(lo, Math.min(hi, v)); }
function shrink(v) { limit("shrink", v, 0, 0.2); }
function bond(v) { limit("bond", v, 0.01, 0.2); }
function dry(v) { limit("dry", v, 0, 1); }
function run(v) { limit("run", v, 0.3, 1); }
function width(v) { limit("width", v, 0.1, 3); }
function level(v) { limit("level", v, 0, 1); }
function reach(v) { limit("reach", v, 2, 60); }
function fade(v) { limit("fade", v, 0.05, 5); }
function heal(v) { limit("heal", v ? 1 : 0, 0, 1); }
function steer(v) { limit("steer", v ? 1 : 0, 0, 1); }
function spacing(v) { const was = p.spacing; limit("spacing", Math.round(v), 16, 60); if (p.spacing !== was) restart(); }

function dim(w, h) {                                 // a new shape starts over, a new size does not
    const wide = Math.round(H * Math.max(0.25, Math.min(4, w / h)));
    if (!(wide > 0) || wide === W) return;
    W = wide; film = null;
    mesh.size(W, H);
    restart();
}
function restart() { if (W) coming = makeNet(W, p.spacing, Math.floor(Math.random() * 1e5) + 1); }      // the old film stays up until the new one is ready
function wet() { if (film) film.wet(); }
function hit(x, y) { if (x === undefined || x === "bang") { x = Math.random(); y = Math.random(); } x = Number(x); y = Number(y); if (film && isFinite(x) && isFinite(y)) film.hit(x * W, y * H, 1); }
function timing(v) { clocked = v ? 1 : 0; frames = filmMs = drawMs = slowest = 0; since = Date.now(); }

function jit_matrix(name) {
    const m = new JitterMatrix(name);
    if (m.planecount !== 4 || m.type !== "float32" || typeof m.dim === "number") return;
    const w = m.dim[0], h = m.dim[1];
    if (!raw || raw.length !== w * h * 4) raw = new Float32Array(w * h * 4);
    if (!pic || pic.w !== w || pic.h !== h) pic = { a: new Float32Array(w * h), w, h };
    m.copymatrixtoarray(raw);
    readRed(raw, pic.a);
}
function readRed(from, a) { for (let i = 0; i < a.length; i++) { const v = from[i * 4 + 1]; a[i] = v > 0 ? (v < 1 ? v : 1) : 0; } }      // anything not a number counts as black

function buildSome() {
    const t = Date.now();
    let r = coming.next();
    while (!r.done && Date.now() - t < BUILD_MS) r = coming.next();
    if (!r.done) return;
    film = makeFilm(r.value); trace = makeTracer(film.g); tear = makeTearer(film.g); coming = null;
}

// The matrices of one mesh.  Its size changes in steps, not every frame; unused triangles collapse to nothing.
function makeSheet(positions, colors, step) {
    const q = { V: null, C: null, room: 0 };
    let shown = 0, MV = null, MC = null;
    q.fit = function (n) {
        const need = Math.max(step, Math.ceil(n / step) * step);
        if (need <= q.room && need >= q.room - step) return;
        q.room = need; shown = 0;
        q.V = new Float32Array(need * 3); q.C = new Float32Array(need * 4);
        if (MV) { MV.freepeer(); MC.freepeer(); }
        MV = new JitterMatrix(3, "float32", need); MC = new JitterMatrix(4, "float32", need);
    };
    q.send = function (n) {
        if (shown > n) q.V.fill(0, n * 3, shown * 3);
        shown = n;
        MC.copyarraytomatrix(q.C); MV.copyarraytomatrix(q.V);
        outlet(colors, "jit_matrix", MC.name);
        outlet(positions, "jit_matrix", MV.name);
    };
    return q;
}

function draw() {
    const all = trace(p.width, S, ROOM, p.fade, p.reach), full = all > CAP;
    segs = thin(S, all, CAP);
    const nv = segs * lines.VERTS;
    lineSheet.fit(nv);
    mesh.pad(p.reach);
    mesh.build(S, segs, lineSheet.V, lineSheet.C);
    lineSheet.send(nv);
    const nf = tear.count();
    fieldSheet.fit(nf);
    tear.build(fieldSheet.V, fieldSheet.C);
    fieldSheet.send(nf);
    if (full !== wasFull) { wasFull = full; outlet(4, "set", full ? "line limit: raise Spacing" : ""); }
}

function bang() {
    const now = Date.now(), dt = (now - last) / 1000;
    last = now;
    if (!W) return;                                  // wait for the first dim, so the film is built in the right shape
    if (dt > 0 && dt < 0.25) frame += (dt - frame) * 0.1;                    // smoothed: the clock counts whole milliseconds
    const k = Math.min(K_MAX, frame * 60);
    if (coming) buildSome();
    if (!film) return;
    o.bond = p.bond; o.shrink = p.shrink; o.creep = dryness(p.dry); o.run = p.run; o.heal = p.heal; o.steer = p.steer; o.level = p.level;
    film.step(o, pic, k);
    const mid = Date.now();
    draw();
    if (clocked) clock(now, mid, Date.now());
}
function clock(a, b, c) {
    frames++; filmMs += b - a; drawMs += c - b; slowest = Math.max(slowest, c - a);
    if (c - since < 5000) return;
    outlet(5, "ms", filmMs / frames, drawMs / frames, slowest);
    frames = filmMs = drawMs = slowest = 0; since = c;
}
