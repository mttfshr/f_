// f_jam.js (v8) -- the discs of f_jam: starting layout, gravity, one force per disc from the vecfield, and the
// matrices that draw each disc's center, radius and shade.  jit.phys.* does the contact.  .specify/stable/f_jam/plan.md
//
// In:  bang (once per frame), jit_matrix (field readback, 4-plane float32), discpos jit_matrix <name> (from the
//      physics), dim W H, restart, and the controls count, fill, sizemix, push, gravity, angle, turn.
// Out: 0 position, 1 scale, 2 force (physics); 3 position, 4 scale, 5 color (drawing); 6 gravity and walls; 7 info
//
// Physics units: the frame is 2 * HALF_H high and 2 * HALF_H * aspect wide, centered on 0, y up.
autowatch = 1;
inlets = 1;
outlets = 8;

const HALF_H = 10, WALL = 5, MAX_COUNT = 3000, FIELD_B_MIN = 0.25;

// ---- math: no Max calls below this line until "Max side" (tests/modules/jam/test_jam.py runs these in Node) ----

// Mixed-size discs on a jittered grid, so none overlap at the start.  Half are `mix` times larger; together they cover
// `fill` of the frame, unless the grid cannot hold discs that big (then capped = 1 and they are made smaller).
function layout(n, fill, mix, aspect, rand) {
    const hw = HALF_H * aspect, hh = HALF_H;
    const cols = Math.max(1, Math.min(n, Math.ceil(Math.sqrt(n * aspect)))), rows = Math.ceil(n / cols);
    const cw = 2 * hw / cols, ch = 2 * hh / rows, cap = 0.49 * Math.min(cw, ch);
    let small = Math.sqrt(fill * 4 * hw * hh / (Math.PI * n * (1 + mix * mix) / 2));
    const capped = small * mix > cap ? 1 : 0;
    if (capped) small = cap / mix;
    const P = new Float32Array(n * 3), R = new Float32Array(n), S = new Float32Array(n);
    // exactly half are large, in shuffled order, so the covered share does not depend on luck
    const large = new Uint8Array(n);
    for (let i = 0; i < n >> 1; i++) large[i] = 1;
    for (let i = n - 1; i > 0; i--) {
        const k = Math.floor(rand() * (i + 1)), t = large[i];
        large[i] = large[k];
        large[k] = t;
    }
    for (let i = 0; i < n; i++) {
        const r = large[i] ? small * mix : small;
        P[i * 3] = -hw + (i % cols + 0.5) * cw + (cw / 2 - r) * (2 * rand() - 1);
        P[i * 3 + 1] = hh - (Math.floor(i / cols) + 0.5) * ch + (ch / 2 - r) * (2 * rand() - 1);
        R[i] = r;
        S[i] = rand();
    }
    return { P: P, R: R, S: S, small: small, capped: capped };
}

// degrees, 0 = down, 90 = right
function gravityvec(g, deg) {
    const a = deg * Math.PI / 180;
    return [g * Math.sin(a), -g * Math.cos(a), 0];
}

// Four walls just outside the frame: [x, y, half width, half height]
function walls(aspect) {
    const hw = HALF_H * aspect, hh = HALF_H, long = 2 * Math.max(hw, hh) + 2 * WALL;
    return [[0, -hh - WALL, long, WALL], [0, hh + WALL, long, WALL], [-hw - WALL, 0, WALL, long], [hw + WALL, 0, WALL, long]];
}

// Fills F with push * field at each disc (V: w x h texels, planes A R G B, row 0 at the top).  Returns the summed strength.
// The field's x is a fraction of the frame width: times the aspect, the push is on screen, in frame heights.
// Everything is passed in because reading script globals in the loop was about 40 times slower (Node, 2026-12-21).
function forces(P, F, V, n, w, h, push, aspect) {
    const floor = Math.floor, sqrt = Math.sqrt, HW = HALF_H * aspect, HH = HALF_H, bmin = FIELD_B_MIN;
    let sum = 0;
    for (let i = 0; i < n; i++) {
        const j = i * 3;
        let fx = (P[j] / HW + 1) / 2 * w - 0.5, fy = (1 - P[j + 1] / HH) / 2 * h - 0.5;
        fx = fx < 0 ? 0 : fx > w - 1 ? w - 1 : fx;
        fy = fy < 0 ? 0 : fy > h - 1 ? h - 1 : fy;
        const x0 = floor(fx), y0 = floor(fy), x1 = x0 < w - 1 ? x0 + 1 : x0, y1 = y0 < h - 1 ? y0 + 1 : y0;
        const tx = fx - x0, ty = fy - y0;
        const a = (y0 * w + x0) * 4, b = (y0 * w + x1) * 4, c = (y1 * w + x0) * 4, d = (y1 * w + x1) * 4;
        const wa = (1 - tx) * (1 - ty), wb = tx * (1 - ty), wc = (1 - tx) * ty, wd = tx * ty;
        let ox = 0, oy = 0;
        // a matrix read back from a texture holds A, R, G, B in planes 0 to 3
        // B is 0.5 in a real vecfield and 0 in vs_black (nothing connected): then there is no push
        if (V[a + 3] * wa + V[b + 3] * wb + V[c + 3] * wc + V[d + 3] * wd >= bmin) {
            ox = (V[a + 1] * wa + V[b + 1] * wb + V[c + 1] * wc + V[d + 1] * wd - 0.5) * 2 * aspect;
            oy = (V[a + 2] * wa + V[b + 2] * wb + V[c + 2] * wc + V[d + 2] * wd - 0.5) * 2;
        }
        F[j] = ox * push;
        F[j + 1] = -oy * push;          // the field's y runs down, the physics' y runs up
        F[j + 2] = 0;
        sum += sqrt(ox * ox + oy * oy);
    }
    return sum;
}

// Drawing: DP, DS in -1..1 frame units; DC = center x, center y (0..1, y down), radius in frame heights, shade 0..1
function drawing(P, R, S, n, aspect, DP, DS, DC) {
    const hw = HALF_H * aspect, hh = HALF_H;
    for (let i = 0; i < n; i++) {
        const j = i * 3, k = i * 4, x = P[j] / hw, y = P[j + 1] / hh;
        DP[j] = x; DP[j + 1] = y; DP[j + 2] = 0;
        DS[j] = R[i] / hw; DS[j + 1] = R[i] / hh; DS[j + 2] = 1;
        DC[k] = (x + 1) / 2;
        DC[k + 1] = (1 - y) / 2;
        DC[k + 2] = R[i] / (2 * hh);
        DC[k + 3] = S[i];
    }
}

// ---- Max side ----

const p = { count: 1000, fill: 0.4, sizemix: 1.4, push: 30, gravity: 9.8, angle: 0, turn: 10 };
let aspect = 1, ready = 0, n = 0, turned = 0, last = 0, resend = 0;
let discs = null, A = null, M = null;
let field = null, fw = 0, fh = 0;

function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)); }

function send(o, m, a) {
    m.copyarraytomatrix(a);
    outlet(o, "jit_matrix", m.name);
}

function allocate(k) {
    n = k;
    A = { P: new Float32Array(n * 3), PS: new Float32Array(n * 3), F: new Float32Array(n * 3),
          DP: new Float32Array(n * 3), DS: new Float32Array(n * 3), DC: new Float32Array(n * 4) };
    if (M) for (const k2 in M) M[k2].freepeer();
    M = {};
    for (const k2 in A) M[k2] = new JitterMatrix(k2 === "DC" ? 4 : 3, "float32", n);
}

// jit.phys.multiple ignores new sizes for discs it already has unless they are sent again after a physics step: without the
// second send, 300 discs kept the size they had at Count 1000 and piled up overlapping (bench, 2026-12-21).
function place() {
    send(1, M.PS, A.PS);
    send(0, M.P, A.P);                  // the hot inlet, last
}

function restart() {
    if (!ready) return;                 // wait for the first `dim`, so the discs are laid out once, in the right frame
    if (n !== p.count) allocate(p.count);
    discs = layout(n, p.fill, p.sizemix, aspect, Math.random);
    A.P.set(discs.P);
    for (let i = 0; i < n; i++) A.PS[i * 3] = A.PS[i * 3 + 1] = A.PS[i * 3 + 2] = discs.R[i];
    turned = 0;
    sendgravity();
    place();
    resend = 2;                         // frames
    outlet(7, "set", n + " discs" + (discs.capped ? ", smaller than Fill asks" : ""));
}

function sendgravity() {
    const g = gravityvec(p.gravity, p.angle + turned);
    outlet(6, "gravity", g[0], g[1], g[2]);
}

function dim(w, h) {
    const a = w / h;
    if (!(a > 0) || (ready && Math.abs(a - aspect) < 1e-4)) return;
    aspect = a;
    ready = 1;
    walls(aspect).forEach((b, i) => outlet(6, "wall", i, b[0], b[1], b[2], b[3], WALL));
    restart();
}

function count(v) { p.count = clamp(Math.round(v), 1, MAX_COUNT); if (p.count !== n) restart(); }
function fill(v) { v = clamp(v, 0.05, 0.6); if (v !== p.fill) { p.fill = v; restart(); } }
function sizemix(v) { v = clamp(v, 1, 3); if (v !== p.sizemix) { p.sizemix = v; restart(); } }
function push(v) { p.push = v; }
function gravity(v) { p.gravity = v; sendgravity(); }
function angle(v) { p.angle = v; sendgravity(); }
function turn(v) { p.turn = v; }

function jit_matrix(name) {
    const m = new JitterMatrix(name);
    if (m.planecount !== 4 || m.type !== "float32") return;
    fw = m.dim[0];
    fh = m.dim[1];
    if (!field || field.length !== fw * fh * 4) field = new Float32Array(fw * fh * 4);
    m.copymatrixtoarray(field);
}

function anything(...args) {
    if (messagename !== "discpos" || !discs) return;
    const m = new JitterMatrix(args[args.length - 1]), k = m.dim.length ? m.dim[0] : m.dim;
    if (k !== n) return;                // a late frame from before Count changed
    m.copymatrixtoarray(A.P);
    drawing(A.P, discs.R, discs.S, n, aspect, A.DP, A.DS, A.DC);
    send(5, M.DC, A.DC);
    send(4, M.DS, A.DS);
    send(3, M.DP, A.DP);
}

function bang() {
    const now = Date.now(), dt = Math.min(0.1, (now - last) / 1000);     // no jump after a pause
    last = now;
    if (!discs) return;
    if (resend > 0 && --resend === 0) {
        A.P.set(discs.P);
        place();
    }
    if (p.turn !== 0 && p.gravity !== 0) {
        turned = (turned + p.turn * dt) % 360;
        sendgravity();
    }
    if (!field) return;
    forces(A.P, A.F, field, n, fw, fh, p.push, aspect);
    send(2, M.F, A.F);
}
