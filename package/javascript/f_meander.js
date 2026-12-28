// f_meander.js (v8) -- the line of f_meander: one closed curve that lengthens where a picture is bright, shortens where it is dark, and keeps
// its distance from itself.  .specify/stable/f_meander/spec.md and plan.md; mechanism: ideas/growing_line.md.
//
// In:  bang (once per frame); jit_matrix (readback of the picture, any size, 4-plane float32, planes A R G B, row 0 at the top: red =
//      brightness); dim W H (the render size: only its shape counts, and a new shape starts over); the controls grow, shrink, spacing,
//      stiffness, speed, width, level; restart; timing 0|1
// Out: 0 jit_matrix, vertices of the line; 1 jit_matrix, its colors, sent first (both as f_lines.js packs them)
//      2 jit_matrix, vertices of the inside mask: one triangle per link from the middle of the frame; 3 jit_matrix, their colors, sent first.
//        Drawn additively; a pixel is inside where the count in red is odd (mod(r + g, 2)).
//      4 set <text>: a note when the point limit is reached, empty otherwise
//      5 timing: ms <step> <drawing> <slowest call> <points>, averages per frame, every 5 s while timing is on
//      6 for the picture stage: param gw, param gh and dim (its grid, 64 on the long side), when the shape changes; param lap, the place
//        of the two lights it draws when nothing is patched, each frame
//
// Lengths are pixels of a frame 720 high, whatever the render size.  Speed is growth steps per frame.  The drift of a starved ring is tied to
// time instead, so Speed does not change it (at Speed 0 nothing moves).  Per-frame work is in small functions, one point or link a call, with
// what they use kept in the closure: Max runs these fast more dependably (docs/max-reference/v8_script_speed.md).
autowatch = 1;
inlets = 1;
outlets = 7;

const lines = require("f_lines");
const H = 720, MAXP = 3000, RING = 60, WAIT = 10, TUCK = 0.01;      // RING: radius of a new ring; WAIT: frames with a picture before the first ring
const PUSH = 0.25, FULL = 4;                                        // strength of the push between strands; pressure at which growth stops
const DRIFT = 0.1, EASE = 0.03;                                     // drift: frame heights a second; share of the way to the new velocity in 1/60 s
const K_MAX = 3, GRID = 64, LAP = 1800;               // GRID: cells of the picture's grid, long side; LAP: frames a round of the lights at Speed 1

// ---- math: no Max calls below this line until "Max side" ----

// Brightness at a point of the frame, blended between the readback's cells; level sets what counts as bright
function makeLight() {
    const Math = globalThis.Math;
    let f = null, w = 0, h = 0, sx = 0, sy = 0, lev = 0.5;
    return {
        set(field, fw, fh, W, Hf, level) { f = field; w = fw; h = fh; sx = fw / W; sy = fh / Hf; lev = level; },
        at(x, y) {
            let fx = x * sx - 0.5, fy = y * sy - 0.5;
            fx = fx < 0 ? 0 : fx > w - 1.001 ? w - 1.001 : fx; fy = fy < 0 ? 0 : fy > h - 1.001 ? h - 1.001 : fy;
            const i = fx | 0, j = fy | 0, a = fx - i, b = fy - j, k = j * w + i;
            const v = 0.5 + 2 * ((f[k] * (1 - a) + f[k + 1] * a) * (1 - b) + (f[k + w] * (1 - a) + f[k + w + 1] * a) * b - lev);
            return v < 0 ? 0 : v > 1 ? 1 : v;
        }
    };
}

// The line in a frame W x Hf: a small ring at cx, cy.  R: reach of the push between strands, L = R / 3 the resting link length.
// step(o, light, vx, vy): o holds rate, shrink, stiff; light(x, y) is 0 to 1; vx, vy are added to every point, inside the step's speed limit.
// The same arithmetic in the same order as .specify/stable/f_meander/spike/grow.js, so the two agree to the bit (tests/modules/meander).
function makeLine(W, Hf, R, cap, seed, cx, cy) {
    const Math = globalThis.Math, sqrt = Math.sqrt, push = PUSH, full = FULL;
    const L = R / 3, R2 = R * R, lim = 0.25 * L, edge = R / 2, hard = R / 4, cw = Math.ceil(W / R), ch = Math.ceil(Hf / R);
    const X = new Float32Array(cap), Y = new Float32Array(cap), FX = new Float32Array(cap), FY = new Float32Array(cap);
    const TX = new Float32Array(cap), TY = new Float32Array(cap), press = new Float32Array(cap);
    const start = new Int32Array(cw * ch + 1), item = new Int32Array(cap), cell = new Int32Array(cap);
    let n = 0, s = seed >>> 0 || 1, fx = 0, fy = 0, p = 0, m = 0, left = 0, cut = false, lit = 0, lastLit = 1;
    let rate = 0, shrink = 0, stiff = 0, light = null, dx0 = 0, dy0 = 0;                 // of the step being worked on

    function rand() { s = (s * 1664525 + 1013904223) >>> 0; return s / 4294967296; }
    function place(i) {
        const a = Math.min(cw - 1, Math.max(0, (X[i] / R) | 0)), b = Math.min(ch - 1, Math.max(0, (Y[i] / R) | 0));
        cell[i] = b * cw + a; start[cell[i] + 1]++;
    }
    function sort() {                                                        // the points by grid cell
        start.fill(0);
        for (let i = 0; i < n; i++) place(i);
        for (let c = 0; c < cw * ch; c++) start[c + 1] += start[c];
        for (let i = n - 1; i >= 0; i--) item[--start[cell[i] + 1]] = i;     // start[c + 1] becomes the first item of c
    }
    function bin(q, i, a, b, x, y) {                                         // the push from the points of one cell
        const e = q + 2 <= cw * ch ? start[q + 2] : n;
        for (let k = start[q + 1]; k < e; k++) {
            const j = item[k];
            if (j === i || j === a || j === b) continue;
            const dx = x - X[j], dy = y - Y[j], d2 = dx * dx + dy * dy;
            if (d2 >= R2 || d2 < 1e-12) continue;
            const d = sqrt(d2), w = 1 - d / R;
            fx += dx / d * w; fy += dy / d * w; p += w;
        }
    }
    function tie(j, x, y) {                                                  // a link pulls back when stretched past L
        const dx = X[j] - x, dy = Y[j] - y, d = sqrt(dx * dx + dy * dy) || 1, t = 0.3 * (d - L) / d;
        fx += dx * t; fy += dy * t;
    }
    function force(i) {
        const x = X[i], y = Y[i], a = i ? i - 1 : n - 1, b = i < n - 1 ? i + 1 : 0, c = cell[i], gx0 = c % cw, gy0 = (c / cw) | 0;
        fx = 0; fy = 0; p = 0;
        for (let gy = gy0 > 0 ? gy0 - 1 : 0; gy <= gy0 + 1 && gy < ch; gy++)
            for (let gx = gx0 > 0 ? gx0 - 1 : 0; gx <= gx0 + 1 && gx < cw; gx++) bin(gy * cw + gx, i, a, b, x, y);
        press[i] = p;
        { const q = push * L / (1 + 0.5 * p); fx *= q; fy *= q; }            // softened when crowded, so the step cannot overshoot
        fx += stiff * ((X[a] + X[b]) / 2 - x); fy += stiff * ((Y[a] + Y[b]) / 2 - y);
        tie(a, x, y); tie(b, x, y);
        if (x < edge) fx += 0.3 * (edge - x); if (x > W - edge) fx -= 0.3 * (x - W + edge);
        if (y < edge) fy += 0.3 * (edge - y); if (y > Hf - edge) fy -= 0.3 * (y - Hf + edge);
        fx += dx0; fy += dy0;
        const f = sqrt(fx * fx + fy * fy), k = f > lim ? lim / f : 1;
        FX[i] = fx * k; FY[i] = fy * k;
    }
    function shift(i) {                                                      // hard frame edge
        X[i] = Math.min(W - hard, Math.max(hard, X[i] + FX[i])); Y[i] = Math.min(Hf - hard, Math.max(hard, Y[i] + FY[i]));
    }
    function sprout(i) {                                                     // copies point i into the new list, unless it is dropped, and splits its link
        const b = i < n - 1 ? i + 1 : 0, dx = X[b] - X[i], dy = Y[b] - Y[i], d = sqrt(dx * dx + dy * dy), v = light(X[i], Y[i]);
        if (v > 0.5) lit++;
        if (!cut && left > 40 && rand() < shrink * Math.max(0, 1 - 2 * v)) {                       // dark: drop the point, unless
            const a = i ? i - 1 : n - 1, ex = X[b] - X[a], ey = Y[b] - Y[a];                        // that leaves a long link
            if (ex * ex + ey * ey < 5 * L * L) { cut = true; left--; return; }
        }
        cut = false;                                                                               // never two in a row
        TX[m] = X[i]; TY[m++] = Y[i];
        let r = rate * Math.max(0, 1 - press[i] / full);
        r *= Math.max(0, 2 * v - 1);
        if (m + n - i < cap && (d > 2.2 * L || (d > 1.6 * L && press[i] < full && v > 0.5) || (d > 0.7 * L && rand() < r))) {
            TX[m] = X[i] + dx / 2; TY[m++] = Y[i] + dy / 2;
        }
    }
    function step(o, lightNow, vx, vy) {
        rate = o.rate; shrink = o.shrink; stiff = o.stiff; light = lightNow; dx0 = vx || 0; dy0 = vy || 0;
        sort();
        for (let i = 0; i < n; i++) force(i);
        for (let i = 0; i < n; i++) shift(i);
        m = 0; left = n; cut = false; lit = 0;
        for (let i = 0; i < n; i++) sprout(i);
        lastLit = lit / n;
        for (let i = 0; i < m; i++) { X[i] = TX[i]; Y[i] = TY[i]; }
        n = m;
    }
    { const k = Math.max(8, Math.round(2 * Math.PI * RING / L));
      for (let i = 0; i < k; i++) { const t = 2 * Math.PI * i / k, q = RING * (1 + 0.04 * (rand() - 0.5)); X[i] = cx + q * Math.cos(t); Y[i] = cy + q * Math.sin(t); }
      n = k; }

    return { W, H: Hf, R, L, cap, X, Y, step, count: () => n, lit: () => lastLit };      // lit: share of the points in the light, last step
}

// Where a new ring goes: the middle of the brightest 5 x 5 patch of the readback, kept far enough inside the frame.  Among equals the one
// nearest the middle of the frame, which is also where it goes in the dark.
function brightest(field, fw, fh, W, Hf) {
    let best = 0, bx = W / 2, by = Hf / 2;
    for (let j = 2; j < fh - 2; j++) for (let i = 2; i < fw - 2; i++) {
        const x = (i + 0.5) / fw * W, y = (j + 0.5) / fh * Hf, v = patch(field, fw, fh, i, j) - 0.001 * Math.hypot(x - W / 2, y - Hf / 2) / W;
        if (v > best) { best = v; bx = x; by = y; }
    }
    const mx = Math.min(80, W / 2), my = Math.min(80, Hf / 2);
    return [Math.max(mx, Math.min(W - mx, bx)), Math.max(my, Math.min(Hf - my, by))];
}
function patch(field, fw, fh, i, j) {                                        // sum over 5 x 5 cells, the edge cells repeated
    let v = 0;
    for (let b = -2; b <= 2; b++) for (let a = -2; a <= 2; a++) v += field[Math.max(0, Math.min(fh - 1, j + b)) * fw + Math.max(0, Math.min(fw - 1, i + a))];
    return v;
}

// A ring starved of light heads for the nearest lit area with room for it (plan D-2; spike/offline_d2_d3, method "room").
// update(line, field, fw, fh, level, k) once a frame, k the frame's length in 1/60 s; then vx, vy: px in 1/60 s.
function makeDrift() {
    const Math = globalThis.Math, sqrt = Math.sqrt;
    let cx = 0, cy = 0, near = 0, nx = 0, ny = 0, roomy = 0, rx = 0, ry = 0;
    function look(i, j, field, fw, fh, level, cellW, cellH) {
        if (field[j * fw + i] - level <= 0) return;
        const px = (i + 0.5) * cellW, py = (j + 0.5) * cellH, d2 = (px - cx) * (px - cx) + (py - cy) * (py - cy);
        if (d2 < near) { near = d2; nx = px; ny = py; }
        if (d2 < roomy && patch(field, fw, fh, i, j) / 25 > level) { roomy = d2; rx = px; ry = py; }
    }
    const q = {
        vx: 0, vy: 0, goal: false,
        reset() { q.vx = q.vy = 0; q.goal = false; },
        update(line, field, fw, fh, level, k) {
            const n = line.count(), X = line.X, Y = line.Y, W = line.W, Hf = line.H;
            const starved = Math.max(0, Math.min(1, (0.2 - line.lit()) / 0.1)) * Math.max(0, Math.min(1, (160 - n) / 80));
            let tx = 0, ty = 0;
            q.goal = false;
            if (starved > 0) {
                cx = 0; cy = 0;
                for (let i = 0; i < n; i++) { cx += X[i]; cy += Y[i]; }
                cx /= n; cy /= n;
                near = roomy = 1e18;
                for (let j = 0; j < fh; j++) for (let i = 0; i < fw; i++) look(i, j, field, fw, fh, level, W / fw, Hf / fh);
                if (near < 1e18) {
                    const dx = (roomy < 1e18 ? rx : nx) - cx, dy = (roomy < 1e18 ? ry : ny) - cy, d = sqrt(dx * dx + dy * dy);
                    q.goal = true;
                    if (d > 1) { const s = starved * DRIFT * Hf / 60 * Math.min(1, d / 40) / d; tx = dx * s; ty = dy * s; }
                }
            }
            const e = k === 1 ? EASE : 1 - Math.pow(1 - EASE, k);
            q.vx += e * (tx - q.vx); q.vy += e * (ty - q.vy);
            if (!tx && !ty && q.vx * q.vx + q.vy * q.vy < 1e-4) q.vx = q.vy = 0;
        }
    };
    return q;
}

// The links as f_lines.js reads them: x0 y0 x1 y1, radius at each end, brightness at each end
function segment(S, X, Y, i, n, r) {
    const b = i < n - 1 ? i + 1 : 0, k = i * 8;
    S[k] = X[i]; S[k + 1] = Y[i]; S[k + 2] = X[b]; S[k + 3] = Y[b]; S[k + 4] = r; S[k + 5] = r; S[k + 6] = 1; S[k + 7] = 1;
}

// The inside mask's triangles: middle of the frame, point i, the next point.  Positions -1 to 1, y up.
function makeFan() {
    function triangle(V, i, ax, ay, bx, by, sx, sy) {
        const k = i * 9;
        V[k] = 0; V[k + 1] = 0; V[k + 2] = 0;
        V[k + 3] = ax * sx - 1; V[k + 4] = 1 - ay * sy; V[k + 5] = 0;
        V[k + 6] = bx * sx - 1; V[k + 7] = 1 - by * sy; V[k + 8] = 0;
    }
    return function (line, V) {
        const X = line.X, Y = line.Y, n = line.count(), sx = 2 / line.W, sy = 2 / line.H;
        for (let i = 0; i < n; i++) { const b = i < n - 1 ? i + 1 : 0; triangle(V, i, X[i], Y[i], X[b], Y[b], sx, sy); }
    };
}

// ---- Max side ----

const p = { grow: 0.03, shrink: 0.05, spacing: 36, stiffness: 0.3, speed: 1, width: 10, level: 0.5 };
const S = new Float32Array(MAXP * 8), mesh = lines.maker(), fan = makeFan(), light = makeLight(), drift = makeDrift();
const lineSheet = makeSheet(0, 1, 500 * lines.VERTS, null), maskSheet = makeSheet(2, 3, 1500, [1, 0, 0, 1]);
const o = { rate: 0, shrink: 0, stiff: 0 };
let W = 0, line = null, raw = null, field = null, fw = 0, fh = 0, waited = 0, last = 0, frame = 1 / 60, wasFull = null;
let lap = 0, clocked = 0, since = 0, frames = 0, stepMs = 0, drawMs = 0, slowest = 0;

function limit(name, v, lo, hi) { v = Number(v); if (isFinite(v)) p[name] = Math.max(lo, Math.min(hi, v)); }
function grow(v) { limit("grow", v, 0, 0.2); }
function shrink(v) { limit("shrink", v, 0.001, 0.3); }
function stiffness(v) { limit("stiffness", v, 0, 0.3); }      // above .3 a packed line buzzes (tasks T006)
function speed(v) { limit("speed", Math.round(v), 0, 4); }
function width(v) { limit("width", v, 1, 60); }
function level(v) { limit("level", v, 0, 1); }
function spacing(v) { const was = p.spacing; limit("spacing", v, 24, 90); if (p.spacing !== was) restart(); }

function dim(w, h) {                                 // a new shape starts over, a new size does not
    const wide = Math.round(H * Math.max(0.25, Math.min(4, w / h)));
    if (!(wide > 0) || wide === W) return;
    W = wide;
    mesh.size(W, H);
    const gw = W >= H ? GRID : Math.round(GRID * W / H), gh = W >= H ? Math.round(GRID * H / W) : GRID;
    field = null;                                    // the picture read at the old shape
    outlet(6, "param", "gw", gw);
    outlet(6, "param", "gh", gh);
    outlet(6, "dim", gw, gh);
    restart();
}
function restart() { line = null; }                  // the next bang with a picture starts a new ring
function timing(v) { clocked = v ? 1 : 0; frames = stepMs = drawMs = slowest = 0; since = Date.now(); }

function jit_matrix(name) {
    const m = new JitterMatrix(name);
    if (m.planecount !== 4 || m.type !== "float32" || typeof m.dim === "number") return;
    const w = m.dim[0], h = m.dim[1];
    if (!field || raw.length !== w * h * 4 || fw !== w || fh !== h) { raw = new Float32Array(w * h * 4); field = new Float32Array(w * h); fw = w; fh = h; }
    m.copymatrixtoarray(raw);
    readRed(raw, field);
}
function readRed(from, a) { for (let i = 0; i < a.length; i++) { const v = from[i * 4 + 1]; a[i] = v > 0 ? (v < 1 ? v : 1) : 0; } }      // anything not a number counts as black

function start() {
    const at = brightest(field, fw, fh, W, H);
    line = makeLine(W, H, p.spacing, MAXP, Math.floor(Math.random() * 1e5) + 1, at[0], at[1]);
    drift.reset();
}

// The matrices of one mesh.  Its size changes in steps, not every frame; unused triangles collapse to nothing.  color: the same at every
// corner and set once, or null for colors written by the caller.
function makeSheet(positions, colors, step, color) {
    const q = { V: null, C: null, room: 0 };
    let shown = 0, MV = null, MC = null;
    q.fit = function (n) {
        const need = Math.max(step, Math.ceil(n / step) * step);
        if (need <= q.room && need >= q.room - step) return;
        q.room = need; shown = 0;
        q.V = new Float32Array(need * 3); q.C = new Float32Array(need * 4);
        if (color) for (let i = 0; i < need * 4; i++) q.C[i] = color[i & 3];
        if (MV) { MV.freepeer(); MC.freepeer(); }
        MV = new JitterMatrix(3, "float32", need); MC = new JitterMatrix(4, "float32", need);
        if (color) MC.copyarraytomatrix(q.C);
    };
    q.send = function (n) {
        if (shown > n) q.V.fill(0, n * 3, shown * 3);
        shown = n;
        if (!color) MC.copyarraytomatrix(q.C);
        MV.copyarraytomatrix(q.V);
        outlet(colors, "jit_matrix", MC.name);
        outlet(positions, "jit_matrix", MV.name);
    };
    return q;
}

function draw() {
    const n = line.count(), nv = n * lines.VERTS, X = line.X, Y = line.Y, r = p.width / 2;
    for (let i = 0; i < n; i++) segment(S, X, Y, i, n, r);
    lineSheet.fit(nv);
    mesh.tuck(TUCK);
    mesh.build(S, n, lineSheet.V, lineSheet.C);
    lineSheet.send(nv);
    maskSheet.fit(n * 3);
    fan(line, maskSheet.V);
    maskSheet.send(n * 3);
    const full = n >= MAXP - 1;
    if (full !== wasFull) { wasFull = full; outlet(4, "set", full ? "point limit: raise Spacing" : ""); }
}

function move(k) {                                   // speed growth steps, and the frame's drift shared among them
    const steps = p.speed;
    if (!steps) return;
    light.set(field, fw, fh, W, H, p.level);
    drift.update(line, field, fw, fh, p.level, k);
    o.rate = p.grow; o.shrink = p.shrink; o.stiff = p.stiffness;
    const vx = drift.vx * k / steps, vy = drift.vy * k / steps;
    for (let i = 0; i < steps; i++) line.step(o, light.at, vx, vy);
}

function bang() {
    const now = Date.now(), dt = (now - last) / 1000;
    last = now;
    if (!W || !field) return;                        // wait for the first dim and the first picture
    if (dt > 0 && dt < 0.25) frame += (dt - frame) * 0.1;                    // smoothed: the clock counts whole milliseconds
    lap = (lap + p.speed / LAP) % 1;
    outlet(6, "param", "lap", lap);
    if (!line) { if (waited < WAIT) { waited++; return; } start(); }
    move(Math.min(K_MAX, frame * 60));
    const mid = Date.now();
    draw();
    if (clocked) clock(now, mid, Date.now());
}
function clock(a, b, c) {
    frames++; stepMs += b - a; drawMs += c - b; slowest = Math.max(slowest, c - a);
    if (c - since < 5000) return;
    outlet(5, "ms", stepMs / frames, drawMs / frames, slowest, line.count());
    frames = stepMs = drawMs = slowest = 0; since = c;
}
