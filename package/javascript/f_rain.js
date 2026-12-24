// f_rain.js (v8) -- the drops of f_rain: they land on a pane, grow, join when they touch, and run when they get heavy, leaving a film that
// breaks into beads.  .specify/stable/f_rain/plan.md
//
// In:  bang (once per frame); jit_matrix (readback of the steering picture, any size, 4-plane float32, planes A R G B, row 0 at the top: red
//      = brightness); dim W H (the render size: only its shape counts); the controls rain (drops landing a second on a 16:9 pane), size,
//      grip, dry, wind, land and slip (-1 to 1: how much the picture sets where drops land and where they let go; above 0 the bright parts,
//      below 0 the dark ones); gust strength [seconds]; places x y run 0 to 1 from the top left: finger x y, lift, fingersize (radius, in
//      frame heights), drop x y [size] (size 1 is about the size that starts to run); clear; timing 0|1
// Out: 0 jit_matrix, vertices; 1 jit_matrix, texture places; 2 jit_matrix, colors.  One mesh, all of it added up (blend 1 1, no depth test).
//      With the texture of outlet 3 the capture holds: R the sum of the bumps, G the same times each drop's radius, B the strokes that feed
//      the film.  Vertices are sent last
//      3 jit_matrix, the bump, 128 x 128, planes A R G B: R G = (1 - k)^2, B = 1 - k, k the squared distance from the middle.  On every new shape
//      4 jit_matrix, the unevenness of the glass, 256 x 256, one tile a frame height, wraps, -2 to 2, the same in all 4 planes.  On every new shape
//      5 to the film stage, every frame: param frame_dt, drop_size, film_clear (0|1), and the finger's stroke, wipe_ax wipe_ay wipe_bx wipe_by (frame
//      heights) and wipe_r (0: no finger)
//      6 timing: ms <list step> <drawing> <slowest call>, averages per frame, every 5 s while timing is on
//      7 to the stage that shrinks the picture: its size, 54 high and as wide as the frame's shape asks, on every new shape
//      8 9 10 the same three as 0 1 2 for a second mesh, how the drops move: a comet on each running one, its head on the drop, fading over the way
//      it came in the last TAIL seconds.  Added up with the texture of outlet 11, blue holds the comets' strengths, red and green the same times
//      the speed across and down, as speed / 4 + 0.5.  In alpha, by itself: a disc where each drop landed (the rain's and `drop`'s, not beads or what
//      a finger pushes aside), 3 of its radii wide, fading over FLASH seconds.  For codebox_motion.gen
//      11 jit_matrix, the comet's profile, 128 x 128, 1 - k in all 4 planes.  On every new shape
//
// The model is step() and finger() of ideas/rain_glass_spike.py.  Lengths are shares of the frame height, so x runs 0 to the frame's shape,
// A, and y down.  Per-frame work is in small functions, one drop a call (docs/max-reference/v8_script_speed.md).
autowatch = 1;
inlets = 1;
outlets = 12;

const CAP = 2000, RAIN_CAP = 1900;                   // drops; rain waits at the second, so beads, the finger and `drop` still find room
const WIDE = 16 / 9, ROWS = 54, RC = 0.024;          // rows of the coarse grids; radius that runs on average glass at Size 1
const X = 0, Y = 1, VX = 2, VY = 3, VOL = 4, FEED = 5, E1 = 6, E2 = 7, SEED = 8, RUN = 9, DIST = 10, AGE = 11, N = 12;       // a drop's numbers
const LANDED = 0, OFF = 1, DRIED = 2;
const SLOWEST = 1 / 30, GUST = 2.2, TRAIL = 3 / 60;  // longest step; a gust's usual length; seconds of path a stroke covers
const FLASH = 0.25, MARKS = 1000;                    // seconds a landing shows; at most this many at once, the oldest go first
const TILE = 256, BUMP = 128, TAIL = 0.3;            // seconds of path behind a moving drop that still count as moving

// ---- math: no Max calls below this line until "Max side" ----

function randomizer(seed) { let s = seed >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }

// Blurred noise that wraps, spread 1, held to -2..2
function unevenness(w, h, sigma, rnd) {
    const reach = Math.ceil(4 * sigma), k = [], a = new Float64Array(w * h), b = new Float64Array(w * h);
    let sum = 0;
    for (let i = -reach; i <= reach; i++) k.push(Math.exp(-i * i / (2 * sigma * sigma)));
    for (let i = 0; i < a.length; i++) a[i] = Math.sqrt(-2 * Math.log(1 - rnd())) * Math.cos(2 * Math.PI * rnd());
    for (let i = 0; i < a.length; i++) b[i] = blurAt(a, k, reach, i - i % w, i % w, 1, w);
    for (let i = 0; i < a.length; i++) a[i] = blurAt(b, k, reach, i % w, (i / w) | 0, w, h);
    for (let i = 0; i < a.length; i++) sum += a[i] * a[i];
    const s = Math.sqrt(sum / a.length);
    for (let i = 0; i < a.length; i++) a[i] = Math.max(-2, Math.min(2, a[i] / s));
    return a;
}
function blurAt(a, k, reach, start, i, stride, n) { let s = 0; for (let j = -reach; j <= reach; j++) s += k[j + reach] * a[start + ((i + j) % n + n) % n * stride]; return s; }

// The pane.  glass: unevenness, GW x ROWS.  o in step(): mist, dry, gx, gy, grip, size.
function makePane(A, GW, glass) {
    const Math = globalThis.Math, sqrt = Math.sqrt, cbrt = v => Math.pow(v, 1 / 3), GH = ROWS, cap = CAP;
    const D = new Float64Array(cap * N), wet = new Float64Array(GW * GH), slick = new Float64Array(GW * GH).fill(1), R = new Float64Array(cap), al = new Uint8Array(cap), nxt = new Int32Array(cap), cx = new Int32Array(cap), cy = new Int32Array(cap);
    const water = new Float64Array(3), hold = [0, 0, 1, 0.3];          // the finger: water held, distance to the next drop, side, seed
    let head = new Int32Array(1024), m = 0, dt = 0, mist = 0, dry = 0, grip = 1, size = 1, rc = RC, ux = 0, uy = 1, ga = 1, nx = 0, ny = 0, cs = 0, c = 0;
    let x0 = 0, y0 = 0, dx = 0, dy = 0, L = 0, reach = 0;              // the finger's stroke

    function cell(x, y) { let a = Math.trunc(y * GH), b = Math.trunc(x / A * GW); a = a < 0 ? 0 : a > GH - 1 ? GH - 1 : a; b = b < 0 ? 0 : b > GW - 1 ? GW - 1 : b; return a * GW + b; }
    function rnd(d) { D[d + SEED] = (D[d + SEED] * 997.13 + 0.61803) % 1; return D[d + SEED]; }
    function place(x, y, vol, seed) { const d = m++ * N; D.fill(0, d, d + N); D[d + X] = x; D[d + Y] = y; D[d + VOL] = vol; D[d + SEED] = seed; return d; }

    // -- one drop, one step --
    function grow(d) {
        let r = cbrt(D[d + VOL]), g = mist * r * r * dt;
        D[d + VOL] += g; water[LANDED] += g;
        g = D[d + FEED] * Math.min(1, dt / 0.35); D[d + FEED] -= g; D[d + VOL] += g;
        g = Math.min(dry * r * dt, D[d + VOL]); D[d + VOL] -= g; water[DRIED] += g;
        D[d + AGE] += dt;
        return cbrt(D[d + VOL]);
    }
    function pull(d, r, k) {                                             // over 1: heavier than its grip
        const th = (1 + 0.25 * Math.sin(6.28 * D[d + SEED]) * (D[d + RUN] === 0 ? 1 : 0) + 0.18 * glass[k]) * (1 - 0.35 * Math.min(wet[k], 1)) * slick[k] * grip;
        return (r / rc) * (r / rc) * ga / Math.max(th, 0.1);
    }
    function sway(d, r, v) {                                             // toward the wetter, smoother side
        const x = D[d + X] + 1.5 * r * ux, y = D[d + Y] + 1.5 * r * uy, a = cell(x - 0.03 * uy, y + 0.03 * ux), b = cell(x + 0.03 * uy, y - 0.03 * ux);
        return v * Math.min(Math.max(0.5 * (wet[a] - wet[b]) - 0.35 * (glass[a] - glass[b]), -0.6), 0.6);
    }
    function move(d, r, k) {                                             // returns its speed
        const q = pull(d, r, k);
        if (D[d + RUN] === 0 && q > 1 && D[d + AGE] > 0.2) { D[d + RUN] = 1; D[d + DIST] = 0; } else if (D[d + RUN] === 1 && q < 0.45) D[d + RUN] = 0;
        const run = D[d + RUN] === 1, v = run ? 0.9 * Math.min(q - 0.3, 1.6) : 0, s = run ? sway(d, r, v) : 0, f = Math.min(1, dt * (run ? 5 : 12));
        D[d + VX] += (v * ux - s * uy - D[d + VX]) * f;
        D[d + VY] += (v * uy + s * ux - D[d + VY]) * f;
        let sp = sqrt(D[d + VX] * D[d + VX] + D[d + VY] * D[d + VY]);
        if (sp < 0.002) { D[d + VX] = D[d + VY] = 0; sp = 0; }
        D[d + X] += D[d + VX] * dt; D[d + Y] += D[d + VY] * dt;
        if (run) wet[k] = Math.min(wet[k] + 8 * dt, 1);
        return sp;
    }
    function stretch(d, r, sp) {
        let s = 0.1 * Math.min((r / rc) * (r / rc), 1.5), a = ux, b = uy, tau = 3;
        if (sp > 0.05) { s = Math.min(0.55, 0.7 * sp); a = D[d + VX] / sp; b = D[d + VY] / sp; tau = 0.1; }
        const f = Math.min(1, dt / tau);
        D[d + E1] += (s * (a * a - b * b) - D[d + E1]) * f;
        D[d + E2] += (s * 2 * a * b - D[d + E2]) * f;
    }
    function bead(d, r, sp) {                                            // left behind every so often; it fills as the film drains into it
        D[d + DIST] -= sp * dt;
        if (D[d + DIST] > 0 || m >= cap) return;
        const rb = r * (0.16 + 0.2 * rnd(d)), vb = rb * rb * rb, a = D[d + VX] / sp, b = D[d + VY] / sp, back = 1.35 * (r + rb);
        D[d + DIST] = r * (1.1 + 1.8 * rnd(d));
        D[d + VOL] -= vb;
        const j = (rnd(d) - 0.5) * 0.5 * r, o = place(D[d + X] - a * back - j * b, D[d + Y] - b * back + j * a, 0.2 * vb, 0);
        D[o + FEED] = 0.8 * vb; D[o + SEED] = rnd(d);
    }
    function live(i) {
        const d = i * N, r = grow(d), k = cell(D[d + X], D[d + Y]), sp = move(d, r, k);
        stretch(d, r, sp);
        if (D[d + RUN] === 1 && sp > 0.05) bead(d, r, sp);
    }

    // -- contacts: drops listed by grid cell, each looks at its own cell and the eight around it --
    function measure(i) { const r = R[i] = cbrt(D[i * N + VOL]); al[i] = 1; return r; }
    function sort(i) {
        const d = i * N, a = cx[i] = Math.min(Math.max(Math.trunc((D[d + X] + 0.1) / cs) + 1, 0), nx - 1), b = cy[i] = Math.min(Math.max(Math.trunc((D[d + Y] + 0.1) / cs) + 1, 0), ny - 1), h = b * nx + a;
        nxt[i] = head[h]; head[h] = i;
    }
    function look(i) {
        const a1 = Math.min(cx[i] + 2, nx), b1 = Math.min(cy[i] + 2, ny);
        for (let b = Math.max(cy[i] - 1, 0); b < b1; b++) for (let a = Math.max(cx[i] - 1, 0); a < a1; a++) meetAll(i, head[b * nx + a]);
    }
    function meetAll(i, j) { for (; j >= 0; j = nxt[j]) if (j > i && al[i] && al[j]) meet(i, j); }
    function meet(i, j) {
        const dx = D[j * N] - D[i * N], dy = D[j * N + 1] - D[i * N + 1], s = 0.95 * (R[i] + R[j]), q2 = dx * dx + dy * dy;
        if (q2 < s * s) { if (D[i * N + VOL] >= D[j * N + VOL]) join(i, j, dx, dy, q2); else join(j, i, dx, dy, q2); }
    }
    function join(ia, ib, dx, dy, q2) {                                  // the larger one, ia, takes the other in
        const a = ia * N, b = ib * N, va = D[a + VOL], vb = D[b + VOL], f = va + vb > 0 ? vb / (va + vb) : 0;
        if (q2 > 1e-12) {
            const e = 0.5 * (R[ib] / R[ia]) * (R[ib] / R[ia]) / q2, e1 = (1 - f) * D[a + E1] + f * D[b + E1] + e * (dx * dx - dy * dy), e2 = (1 - f) * D[a + E2] + f * D[b + E2] + e * 2 * dx * dy, z = Math.min(1, 0.6 / Math.max(sqrt(e1 * e1 + e2 * e2), 1e-9));
            D[a + E1] = e1 * z; D[a + E2] = e2 * z;
        }
        for (let k = X; k <= VY; k++) D[a + k] = (1 - f) * D[a + k] + f * D[b + k];
        D[a + VOL] = va + vb; D[a + FEED] += D[b + FEED];
        D[a + RUN] = Math.max(D[a + RUN], D[b + RUN]); D[a + AGE] = Math.max(D[a + AGE], D[b + AGE]);
        R[ia] = cbrt(va + vb); al[ib] = 0;
    }
    function keep(i) {
        if (!al[i]) return;
        const d = i * N, r = R[i], w = D[d + VOL] + D[d + FEED];
        if (D[d + Y] - r > 1 || D[d + Y] + r < -0.02 || D[d + X] - r > A || D[d + X] + r < 0) { water[OFF] += w; return; }
        if (D[d + VOL] < 1e-9 && D[d + FEED] < 1e-9) { water[DRIED] += w; return; }
        if (c !== i) D.copyWithin(c * N, d, d + N);
        c++;
    }
    function dryTrack(f) { for (let i = 0; i < wet.length; i++) wet[i] *= f; }

    // -- the finger --
    function swept(i) {
        const d = i * N, px = D[d + X] - x0, py = D[d + Y] - y0, t = L < 1e-9 ? 0 : Math.min(Math.max((px * dx + py * dy) / (L * L), 0), 1), ex = px - t * dx, ey = py - t * dy;
        if (sqrt(ex * ex + ey * ey) < reach + 0.3 * cbrt(D[d + VOL])) { hold[0] += D[d + VOL] + D[d + FEED]; return; }
        if (c !== i) D.copyWithin(c * N, d, d + N);
        c++;
    }
    const cube = v => v * v * v;

    return {
        D, wet, slick, water, hold, A, GW,
        get count() { return m; },
        land(x, y, r, seed) { if (m < cap) { place(x, y, r * r * r, seed); water[LANDED] += r * r * r; } },
        step(o, time) {
            dt = time; mist = o.mist; dry = o.dry; grip = o.grip; size = o.size; rc = RC * size;
            ga = sqrt(o.gx * o.gx + o.gy * o.gy) + 1e-9; ux = o.gx / ga; uy = o.gy / ga;
            dryTrack(1 - dt / 4);
            const n0 = m;
            for (let i = 0; i < n0; i++) live(i);
            let big = 0;
            for (let i = 0; i < m; i++) big = Math.max(big, measure(i));
            cs = Math.max(2 * big, 0.02); nx = Math.trunc((A + 0.2) / cs) + 3; ny = Math.trunc(1.2 / cs) + 3;
            if (head.length < nx * ny) head = new Int32Array(nx * ny);
            head.fill(-1);
            for (let i = 0; i < m; i++) sort(i);
            for (let i = 0; i < m; i++) look(i);
            c = 0;
            for (let i = 0; i < m; i++) keep(i);
            m = c;
        },
        // Drops under the stroke are held; they are let go as drops along both of its edges
        finger(ax, ay, bx, by, radius) {
            x0 = ax; y0 = ay; dx = bx - ax; dy = by - ay; L = sqrt(dx * dx + dy * dy); reach = radius; c = 0;
            for (let i = 0; i < m; i++) swept(i);
            m = c; hold[1] -= L;
            if (L <= 1e-9 || hold[1] > 0 || hold[0] <= cube(0.006 * size) || m >= cap) return;
            const v = Math.min(Math.max(0.3 * hold[0], Math.min(hold[0], cube(0.009 * size))), cube(0.026 * size)), r = cbrt(v);
            hold[2] = -hold[2]; hold[3] = (hold[3] * 997.13 + 0.618) % 1;
            const o = (radius + r * 1.1) * hold[2], d = place(bx - dy / L * o, by + dx / L * o, v, hold[3]);
            D[d + E1] = 0.3 * (dx * dx - dy * dy) / (L * L); D[d + E2] = 0.6 * dx * dy / (L * L);
            hold[0] -= v; hold[1] = 0.02 + 0.05 * hold[3];
        },
        lift(x, y, radius) {                                             // what is left drips off below it
            for (let n = 0; hold[0] > 1e-9 && m < cap && n < 6; n++) {
                const v = n < 5 ? Math.min(hold[0], cube(0.02 * size)) : hold[0];
                place(x + (n - 2.5) * 0.3 * radius, y + radius * (0.9 + 0.15 * (n % 2)), v, (hold[3] + 0.37 * n) % 1);
                hold[0] -= v;
            }
        },
        clear() { for (let i = 0; i < m; i++) water[OFF] += D[i * N + VOL] + D[i * N + FEED]; water[OFF] += hold[0]; hold[0] = 0; m = 0; wet.fill(0); }
    };
}

// The steering picture on the pane's grid: how well each cell holds (into pane.slick), and a running sum of how likely a drop is to land there
function makeSteering(pane) {
    const GW = pane.GW, n = GW * ROWS, b = new Float64Array(n), sum = new Float64Array(n), slick = pane.slick;
    let ready = false;
    function readRow(j, from, w, h) { const y = Math.min(h - 1, ((j + 0.5) / ROWS * h) | 0) * w; for (let i = 0; i < GW; i++) { const v = from[(y + Math.min(w - 1, ((i + 0.5) / GW * w) | 0)) * 4 + 1]; b[j * GW + i] = v > 0 ? (v < 1 ? v : 1) : 0; } }      // not a number counts as black
    function likely(v, land) { return land > 0 ? v * v * v * v * v * v + 0.001 : (1 - v) * (1 - v) + 0.001; }
    function holds(v, slip) { const u = slip > 0 ? v : 1 - v; return 1 + Math.abs(slip) * (Math.max(0.25, Math.min(1.9, 1.9 - 2.2 * u)) - 1); }
    return {
        read(from, w, h) { for (let j = 0; j < ROWS; j++) readRow(j, from, w, h); ready = true; },
        set(land, slip) {
            if (!ready) return;
            let s = 0;
            if (land) for (let i = 0; i < n; i++) sum[i] = s += likely(b[i], land);
            for (let i = 0; i < n; i++) slick[i] = slip ? holds(b[i], slip) : 1;
        },
        cell(u) {                                                        // u 0 to 1: a cell, bright ones (or dark ones) more often; -1 with no picture yet
            if (!sum[n - 1]) return -1;
            let lo = 0, hi = n - 1; const want = u * sum[n - 1];
            while (lo < hi) { const k = (lo + hi) >> 1; if (sum[k] < want) lo = k + 1; else hi = k; }
            return lo;
        }
    };
}

// The mesh.  A drop is a pear-shaped patch in slices, each split along the middle, so its flat triangles follow the pear; one with no sag is
// exact in one slice.  A stroke is a round-ended bar behind a running drop, exact as it is.
function makeMesh() {
    const Math = globalThis.Math, sqrt = Math.sqrt, WIDER = 1.49, BAR = 18;
    let V = null, T = null, C = null, p = 0, t = 0, q = 0, sx = 1;
    let x = 0, y = 0, ca = 1, sa = 0, long = 1, thin = 1, sag = 0;       // the patch being written
    const slices = s => { s = Math.abs(s); return s < 0.01 ? 1 : s < 0.1 ? 4 : 8; };
    function corner(px, py, u, v) { V[p++] = px * sx - 1; V[p++] = 1 - 2 * py; V[p++] = 0; T[t++] = 0.5 + 0.5 * u; T[t++] = 0.5 + 0.5 * v; }
    function put(u, v) { const a = u * long, b = v * thin * Math.max(1 + 1.5 * sag * u, 0.3); corner(x + ca * a - sa * b, y + sa * a + ca * b, u, v); }
    function half(a, b, v) { put(a, 0); put(b, 0); put(a, v); put(a, v); put(b, 0); put(b, v); }
    function paint(n, r, g, b) { for (let k = 0; k < n; k++) { C[q++] = r; C[q++] = g; C[q++] = b; C[q++] = 1; } }
    function droop(D, d, r, rc, o) {                                     // how much wider the low end is
        const l = sqrt(D[d + E1] * D[d + E1] + D[d + E2] * D[d + E2]), an = 0.5 * Math.atan2(D[d + E2], D[d + E1]), e = Math.exp(l), sp = sqrt(D[d + VX] * D[d + VX] + D[d + VY] * D[d + VY]);
        ca = Math.cos(an); sa = Math.sin(an); long = WIDER * r * e; thin = WIDER * r / e;
        return Math.min(0.5, 0.28 * (r / rc) * (r / rc) + 0.35 * sp) * (ca * o.gx + sa * o.gy) / (sqrt(o.gx * o.gx + o.gy * o.gy) + 1e-9);
    }
    function drop(D, d, rc, o) {
        const r = Math.pow(D[d + VOL], 1 / 3);
        x = D[d + X]; y = D[d + Y]; sag = droop(D, d, r, rc, o);
        const n = slices(sag);
        for (let k = 0; k < n; k++) { half(2 * k / n - 1, 2 * (k + 1) / n - 1, -1); half(2 * k / n - 1, 2 * (k + 1) / n - 1, 1); }
        paint(12 * n, 1, r, 0);
    }
    function bar(ax, ay, bx, by, ox, oy, u0, u1) { corner(ax + ox, ay + oy, u0, 1); corner(bx + ox, by + oy, u1, 1); corner(ax - ox, ay - oy, u0, -1); corner(ax - ox, ay - oy, u0, -1); corner(bx + ox, by + oy, u1, 1); corner(bx - ox, by - oy, u1, -1); }
    function stroke(D, d, path) {
        const vx = D[d + VX], vy = D[d + VY], sp = sqrt(vx * vx + vy * vy);
        if (sp < 0.03) return;
        const r = Math.pow(D[d + VOL], 1 / 3), w = 0.8 * r * Math.exp(-sqrt(D[d + E1] * D[d + E1] + D[d + E2] * D[d + E2])), a = vx / sp * w, b = vy / sp * w, x1 = D[d + X], y1 = D[d + Y], x0 = x1 - path * vx, y0 = y1 - path * vy;
        bar(x0 - a, y0 - b, x0, y0, -b, a, -1, 0); bar(x0, y0, x1, y1, -b, a, 0, 0); bar(x1, y1, x1 + a, y1 + b, -b, a, 0, 1);
        paint(BAR, 0, 0, 0.35 * r);
    }
    function shade(w, a, b) { C[q++] = w * a; C[q++] = w * b; C[q++] = w; C[q++] = 0; }
    function comet(D, d) {
        const vx = D[d + VX], vy = D[d + VY], sp = sqrt(vx * vx + vy * vy);
        if (sp < 0.03) return;
        const w = 1.6 * Math.pow(D[d + VOL], 1 / 3), a = vx / sp * w, b = vy / sp * w, x1 = D[d + X], y1 = D[d + Y], cx = Math.max(0, Math.min(1, vx / 4 + 0.5)), cy = Math.max(0, Math.min(1, vy / 4 + 0.5));
        bar(x1 - TAIL * vx, y1 - TAIL * vy, x1, y1, -b, a, 0, 0);
        shade(0, cx, cy); shade(1, cx, cy); shade(0, cx, cy); shade(0, cx, cy); shade(1, cx, cy); shade(1, cx, cy);
        bar(x1, y1, x1 + a, y1 + b, -b, a, 0, 1);
        for (let k = 0; k < 6; k++) shade(1, cx, cy);
    }
    function flash(M, d) {                                               // x, y, radius, age
        const s = 1 - M[d + 3] / FLASH, r = 3 * M[d + 2], x0 = M[d] - r, x1 = M[d] + r, y0 = M[d + 1] - r, y1 = M[d + 1] + r;
        if (!(s > 0)) return;
        corner(x0, y0, -1, -1); corner(x1, y0, 1, -1); corner(x0, y1, -1, 1); corner(x0, y1, -1, 1); corner(x1, y0, 1, -1); corner(x1, y1, 1, 1);
        for (let k = 0; k < 6; k++) { C[q++] = 0; C[q++] = 0; C[q++] = 0; C[q++] = s; }
    }
    return {
        most(n) { return n * (96 + BAR); },
        comets(pane, marks, v, tt, c) {                                  // the second mesh; returns the number of corners, at most 12 a drop and 6 a landing
            V = v; T = tt; C = c; p = t = q = 0; sx = 2 / pane.A;
            for (let i = 0; i < pane.count; i++) comet(pane.D, i * N);
            for (let i = 0; i < MARKS; i++) flash(marks, i * 4);
            return p / 3;
        },
        build(pane, o, dt, v, tt, c) {                                   // returns the number of corners
            V = v; T = tt; C = c; p = t = q = 0; sx = 2 / pane.A;
            const D = pane.D, n = pane.count, rc = RC * o.size, path = Math.max(TRAIL, 1.5 * dt);
            for (let i = 0; i < n; i++) drop(D, i * N, rc, o);
            for (let i = 0; i < n; i++) if (D[i * N + RUN] || D[i * N + VX] || D[i * N + VY]) stroke(D, i * N, path);
            return p / 3;
        }
    };
}

// ---- Max side ----

const p = { rain: 250, size: 1, grip: 1, dry: 1, wind: 0, land: 0, slip: 0, fingersize: 0.09 };
const o = { mist: 0, dry: 0, gx: 0, gy: 1, grip: 1, size: 1 };
const mesh = makeMesh(), gusts = { strength: 0, at: 0, secs: 0 }, wipe = { x0: 0, y0: 0, x1: 0, y1: 0, r: 0 };
const marks = new Float64Array(MARKS * 4).fill(FLASH);                // the last landings: x, y, radius, age
let marked = 0;
let A = 0, pane = null, steering = null, raw = null, steered = false;
let touching = null, at = null, wiped = true, cleared = false;           // where the finger is asked to be, where it last was
let last = 0, frame = 1 / 60, clocked = 0, since = 0, frames = 0, stepMs = 0, drawMs = 0, slowest = 0;

function limit(name, v, lo, hi) { v = Number(v); if (isFinite(v)) p[name] = Math.max(lo, Math.min(hi, v)); }
function rain(v) { limit("rain", v, 0, 1000); }
function size(v) { limit("size", v, 0.7, 2.5); }
function grip(v) { limit("grip", v, 0.25, 4); }
function dry(v) { limit("dry", v, 0, 20); }
function wind(v) { limit("wind", v, -3, 3); }
function land(v) { limit("land", v, -1, 1); steered = true; }
function slip(v) { limit("slip", v, -1, 1); steered = true; }
function fingersize(v) { limit("fingersize", v, 0.01, 0.4); }

function dim(w, h) {                                 // a new shape starts with a dry pane, a new size does not
    const a = Math.round(720 * Math.max(0.25, Math.min(4, w / h))) / 720;
    if (!(a > 0) || a === A) return;
    A = a;
    const gw = Math.round(ROWS * A);
    pane = makePane(A, gw, unevenness(gw, ROWS, 1.2, randomizer(5)));
    steering = makeSteering(pane);
    touching = at = null; cleared = true; marks.fill(FLASH);
    sendPictures();
    outlet(7, "param", "gw", gw);
    outlet(7, "dim", gw, ROWS);
}
function sendPictures() {
    const b = new Float32Array(BUMP * BUMP * 4), n = unevenness(TILE, TILE, 0.007 * TILE, randomizer(9)), mb = new JitterMatrix(4, "float32", BUMP, BUMP), mn = new JitterMatrix(4, "float32", TILE, TILE);
    for (let i = 0; i < BUMP * BUMP; i++) { const u = (i % BUMP + 0.5) / BUMP * 2 - 1, v = (((i / BUMP) | 0) + 0.5) / BUMP * 2 - 1, k = Math.max(0, 1 - u * u - v * v); b[i * 4] = 1; b[i * 4 + 1] = b[i * 4 + 2] = k * k; b[i * 4 + 3] = k; }
    mb.copyarraytomatrix(b); mn.copyarraytomatrix(Float32Array.from({ length: 4 * n.length }, (_, i) => n[i >> 2]));
    outlet(3, "jit_matrix", mb.name);
    outlet(4, "jit_matrix", mn.name);
    const mc = new JitterMatrix(4, "float32", BUMP, BUMP);
    for (let i = 0; i < BUMP * BUMP; i++) b[i * 4] = b[i * 4 + 1] = b[i * 4 + 2] = b[i * 4 + 3];
    mc.copyarraytomatrix(b);
    outlet(11, "jit_matrix", mc.name);
}

function gust(strength, secs) {
    strength = Number(strength); secs = secs === undefined ? GUST : Number(secs);
    if (!isFinite(strength) || !isFinite(secs)) return;
    gusts.strength = Math.max(-5, Math.min(5, strength)); gusts.secs = Math.max(0.1, Math.min(20, secs)); gusts.at = 0;
}
function held(v) { return Math.max(0, Math.min(1, v)); }
function finger(x, y) { x = Number(x); y = Number(y); if (isFinite(x) && isFinite(y)) touching = [held(x), held(y)]; }       // only the last one before a frame counts
function lift() { touching = null; }
function landAt(x, y, r) {
    if (pane.count >= CAP) return;
    pane.land(x, y, r, Math.random());
    const d = 4 * marked; marked = (marked + 1) % MARKS;
    marks[d] = x; marks[d + 1] = y; marks[d + 2] = r; marks[d + 3] = 0;
}
function drop(x, y, s) {
    x = Number(x); y = Number(y); s = s === undefined ? 1.2 : Number(s);
    if (pane && isFinite(x) && isFinite(y) && isFinite(s)) landAt(held(x) * A, held(y), RC * p.size * Math.max(0.1, Math.min(3, s)));
}
function clear() { if (pane) { pane.clear(); cleared = true; marks.fill(FLASH); } }
function timing(v) { clocked = Number(v) ? 1 : 0; frames = stepMs = drawMs = slowest = 0; since = Date.now(); }

function jit_matrix(name) {
    if (!steering || (!p.land && !p.slip && !steered)) return;
    const m = new JitterMatrix(name);
    if (m.planecount !== 4 || m.type !== "float32" || typeof m.dim === "number") return;
    const w = m.dim[0], h = m.dim[1];
    if (!raw || raw.length !== w * h * 4) raw = new Float32Array(w * h * 4);
    m.copymatrixtoarray(raw);
    steering.read(raw, w, h);
    steering.set(p.land, p.slip);
    steered = false;
}

function shower(dt) {                                // the drops that land in one step
    const n = Math.min(60, Math.floor(p.rain * A / WIDE * dt + Math.random()));
    for (let k = 0; k < n && pane.count < RAIN_CAP; k++) landOne();
}
function landOne() {
    let x = Math.random() * A, y = Math.random();
    const u = Math.random(), r = 0.004 * p.size * (1 + 2.2 * u * u * u * u * u), k = Math.random() < Math.abs(p.land) ? steering.cell(Math.random()) : -1;
    if (k >= 0) { x = (k % pane.GW + x / A) / pane.GW * A; y = (Math.floor(k / pane.GW) + y) / ROWS; }
    landAt(x, y, r);
}
function weather(dt) {                               // Size scales every length: drops, how fast they grow, how large they get before they run
    const s = p.size;
    o.mist = 1.2e-5 * p.rain * s; o.dry = 1.2e-6 * p.dry * s * s; o.grip = p.grip; o.size = s; o.gx = p.wind;
    if (gusts.secs) { gusts.at += dt; if (gusts.at >= gusts.secs) gusts.secs = 0; else o.gx += gusts.strength * Math.sqrt(Math.sin(Math.PI * gusts.at / gusts.secs)); }
}
function wipeGlass() {                               // the finger, once a frame
    wipe.r = 0;
    if (touching) {
        const x = touching[0] * A, y = touching[1], from = at || [x, y];
        pane.finger(from[0], from[1], x, y, p.fingersize);
        wipe.x0 = from[0]; wipe.y0 = from[1]; wipe.x1 = x; wipe.y1 = y; wipe.r = p.fingersize;
        at = [x, y];
    } else if (at) { pane.lift(at[0], at[1], p.fingersize); at = null; }
}

// One mesh's three matrices, sent from outlets at (vertices), at + 1, at + 2.  Sizes change in steps, not every frame; unused triangles collapse to nothing
function makeSheet(at, step, most) {
    const v = new Float32Array(most * 3), t = new Float32Array(most * 2), c = new Float32Array(most * 4);        // written here first: how many corners there are is known only afterwards
    let room = 0, shown = 0, V = null, T = null, C = null, MV = null, MT = null, MC = null;
    function fit(n) {
        const need = Math.max(step, Math.ceil(n / step) * step);
        if (need <= room && need >= room - 2 * step) return;
        room = need; shown = 0;
        V = new Float32Array(need * 3); T = new Float32Array(need * 2); C = new Float32Array(need * 4);
        if (MV) { MV.freepeer(); MT.freepeer(); MC.freepeer(); }
        MV = new JitterMatrix(3, "float32", need); MT = new JitterMatrix(2, "float32", need); MC = new JitterMatrix(4, "float32", need);
    }
    return {
        v, t, c,
        get room() { return room; }, get corners() { return shown; }, get V() { return V; }, get T() { return T; }, get C() { return C; },
        send(n) {
            fit(n);
            V.set(v.subarray(0, n * 3)); T.set(t.subarray(0, n * 2)); C.set(c.subarray(0, n * 4));
            if (shown > n) V.fill(0, n * 3, shown * 3);
            shown = n;
            MT.copyarraytomatrix(T); MC.copyarraytomatrix(C); MV.copyarraytomatrix(V);
            outlet(at + 1, "jit_matrix", MT.name);
            outlet(at + 2, "jit_matrix", MC.name);
            outlet(at, "jit_matrix", MV.name);
        }
    };
}
let drops = null, comets = null;
function draw(dt) {
    if (!drops) { drops = makeSheet(0, 6000, mesh.most(CAP)); comets = makeSheet(8, 600, 12 * CAP + 6 * MARKS); }
    drops.send(mesh.build(pane, o, dt, drops.v, drops.t, drops.c));
    comets.send(mesh.comets(pane, marks, comets.v, comets.t, comets.c));
    for (let i = 3; i < marks.length; i += 4) marks[i] += dt;
}
function tell(name, v) { outlet(5, "param", name, v); }
function tellFilm(dt) {
    tell("frame_dt", dt); tell("drop_size", p.size);
    if (wipe.r || !wiped) { tell("wipe_ax", wipe.x0); tell("wipe_ay", wipe.y0); tell("wipe_bx", wipe.x1); tell("wipe_by", wipe.y1); tell("wipe_r", wipe.r); }
    wiped = !wipe.r;
    tell("film_clear", cleared ? 1 : 0);
    cleared = false;
}

function bang() {
    const now = Date.now(), gap = (now - last) / 1000;
    last = now;
    if (!pane) return;                               // wait for the first dim
    if (gap > 0 && gap < 0.25) frame += (gap - frame) * 0.1;             // smoothed: the clock counts whole milliseconds
    const dt = Math.min(2 * SLOWEST, frame), steps = dt > SLOWEST * 1.05 ? 2 : 1;
    if (steered && !p.land && !p.slip) { steering.set(0, 0); steered = false; }
    for (let k = 0; k < steps; k++) { weather(dt / steps); shower(dt / steps); pane.step(o, dt / steps); }
    wipeGlass();
    tellFilm(dt);
    const mid = Date.now();
    draw(dt);
    if (clocked) note(now, mid, Date.now());
}
function note(a, b, c) {
    frames++; stepMs += b - a; drawMs += c - b; slowest = Math.max(slowest, c - a);
    if (c - since < 5000) return;
    outlet(6, "ms", stepMs / frames, drawMs / frames, slowest);
    frames = stepMs = drawMs = slowest = 0; since = c;
}
