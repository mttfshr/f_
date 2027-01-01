// f_tf_tracer.js (v8) -- the dots of f_tf_tracer: they move along the lines of a tensor field.
// .specify/stable/f_tf_tracer/spec.md and plan.md.  Two modes: Drift and Beads.
//
// The field arrives as a coarse grid of the raw tensor, 4 floats a cell, planes A R G B as jit.gl.asyncread gives them:
// R = Jxx, G = Jxy * 0.5 + 0.5, B = Jyy (docs/f-reference/f_tensor_type.md), row 0 at the top.
// Lengths are in frame heights, times in seconds.  Per-frame work is in small functions, one cell or dot a call, with
// what they use kept in the closure: Max runs these fast more dependably (docs/max-reference/v8_script_speed.md).

// ---- math: no Max calls below this line until "Max side" ----

const LONG = 128;              // Drift's grid cells on the long side (T008)
const MAXN = 8000, HIST = 32;  // most dots; positions kept a dot, for its tail
const COH = 0.15;              // least directionality that gives a field one clear direction
const CROWD = 2;               // a cell holding this many dots takes no more births
const LO = 0.2, WIDTH = 0.2, FLOOR = 0.25;      // the change measure (T005, T006)
const HOLD = 0.85;             // share of "has changed" kept after 1/60 s
const LIMITS = { threshold: [0.01, 2], motion: [0, 1], count: [10, MAXN], speed: [0, 2], life: [0.1, 8], tail: [0, 0.5], size: [0.001, 0.06], extra: [0, 32], fade: [0, 0.3], mark: [0, 0.2], bonds: [0, 1], link: [0, 0.3], snap: [1, 8] };
const DEFAULTS = { threshold: 0.5, motion: 0.5, count: 3000, speed: 0.15, life: 1.5, tail: 0.35, size: 0.006, extra: 8, fade: 0.12, mark: 0, bonds: 0, link: 0, snap: 3 };
// Beads keeps its own Count, Speed and Size (plan P-14, Matt 2026-12-30)
const BEADS = { count: 100, speed: 0.25, size: 0.016 };

// A control's value inside its range; anything not a number gives the default
function control(name, v) {
    const r = LIMITS[name], x = Number(v);
    const y = isFinite(x) ? Math.max(r[0], Math.min(r[1], x)) : DEFAULTS[name];
    return name === "count" || name === "extra" || name === "bonds" ? Math.round(y) : y;
}

// The center map (spec_map.md): a dot's square, 6 corners from corner 6 * i.  Its color names the dot for every pixel it
// covers: center x, center y (0 to 1, y down), half width in frame heights.  Squares are drawn in slot order, later on top.
const SQX = [-1, 1, 1, -1, 1, -1], SQY = [-1, -1, 1, -1, 1, 1];
function square(V, C, i, x, y, r, aspect) {
    for (let c = 0; c < 6; c++) {
        const q = 6 * i + c;
        V[3 * q] = 2 * (x + SQX[c] * r) / aspect - 1; V[3 * q + 1] = 1 - 2 * (y + SQY[c] * r); V[3 * q + 2] = 0;
        C[4 * q] = x / aspect; C[4 * q + 1] = y; C[4 * q + 2] = r; C[4 * q + 3] = 1;
    }
}

// The grid for a frame of width / height = aspect
function gridFor(aspect, long = LONG) {
    return aspect >= 1 ? [long, Math.max(8, Math.round(long / aspect))] : [Math.max(8, Math.round(long * aspect)), long];
}

// The field on the grid: the doubled mark vector (MR, MI), the edge strength E and how much each cell has changed
function makeField(gw, gh, aspect) {
    const Math = globalThis.Math, n = gw * gh;
    const MR = new Float32Array(n), MI = new Float32Array(n), E = new Float32Array(n), moved = new Float32Array(n);
    const T = new Float32Array(n), B = [0, 0, 0];
    const PX = new Float32Array(n), PY = new Float32Array(n), PZ = new Float32Array(n);       // Jxx, Jyy, Jxy of the last read
    const D = [0, 0];
    let seen = false, keep = 1;

    function size(x, y, z) { return Math.sqrt(x * x + y * y + 2 * z * z); }
    function changed(k, x, y, z) {                                   // the difference from the last read, over strength
        const d = seen ? size(x - PX[k], y - PY[k], z - PZ[k]) / (size(x, y, z) + size(PX[k], PY[k], PZ[k]) + FLOOR) : 0;
        PX[k] = x; PY[k] = y; PZ[k] = z;
        const c = (d - LO) / WIDTH;
        return c < 0 ? 0 : c > 1 ? 1 : c;
    }
    function cellIn(raw, k) {
        let x = raw[4 * k + 1], z = 2 * (raw[4 * k + 2] - 0.5), y = raw[4 * k + 3];
        let t = x + y;
        if (!(t > 1e-6 && t < 1e12 && isFinite(z))) { x = 0; y = 0; z = 0; t = 0; }          // no field: an all-zero cell is not an axis
        MR[k] = y - x; MI[k] = -2 * z; T[k] = t;
        E[k] = t > 0 && Math.sqrt(MR[k] * MR[k] + MI[k] * MI[k]) > COH * t ? Math.sqrt(t) : 0;
        moved[k] = Math.max(moved[k] * keep, changed(k, x, y, z));
    }
    return {
        gw, gh, aspect, E, moved, MR, MI, T,
        blend(x, y) {                                                // the doubled mark vector and the trace under (x, y), into B
            const u = Math.min(Math.max(x / aspect * gw - 0.5, 0), gw - 1), v = Math.min(Math.max(y * gh - 0.5, 0), gh - 1);
            const i = Math.min(u | 0, gw - 2), j = Math.min(v | 0, gh - 2), a = u - i, b = v - j, k = j * gw + i;
            const w0 = (1 - a) * (1 - b), w1 = a * (1 - b), w2 = (1 - a) * b, w3 = a * b;
            B[0] = MR[k] * w0 + MR[k + 1] * w1 + MR[k + gw] * w2 + MR[k + gw + 1] * w3;
            B[1] = MI[k] * w0 + MI[k + 1] * w1 + MI[k + gw] * w2 + MI[k + gw + 1] * w3;
            B[2] = T[k] * w0 + T[k + 1] * w1 + T[k + gw] * w2 + T[k + gw + 1] * w3;
            return B;
        },
        read(raw, dt) {                                              // one readback; dt: seconds since the one before
            keep = Math.pow(HOLD, dt * 60);
            for (let k = 0; k < n; k++) cellIn(raw, k);
            seen = true;
        },
        cell(x, y) {
            const i = Math.min(gw - 1, Math.max(0, (x / aspect * gw) | 0)), j = Math.min(gh - 1, Math.max(0, (y * gh) | 0));
            return j * gw + i;
        },
        // The line under (x, y), in the sense that continues (hx, hy), into D
        heading(x, y, hx, hy) {
            const u = Math.min(Math.max(x / aspect * gw - 0.5, 0), gw - 1.001), v = Math.min(Math.max(y * gh - 0.5, 0), gh - 1.001);
            const i = u | 0, j = v | 0, a = u - i, b = v - j, k = j * gw + i;
            const w0 = (1 - a) * (1 - b), w1 = a * (1 - b), w2 = (1 - a) * b, w3 = a * b;
            const r = MR[k] * w0 + MR[k + 1] * w1 + MR[k + gw] * w2 + MR[k + gw + 1] * w3;
            const s = MI[k] * w0 + MI[k + 1] * w1 + MI[k + gw] * w2 + MI[k + gw + 1] * w3;
            const t = 0.5 * Math.atan2(s, r), ux = Math.cos(t), uy = Math.sin(t), f = ux * hx + uy * hy < 0 ? -1 : 1;
            D[0] = f * ux; D[1] = f * uy;
            return D;
        }
    };
}

// The dots of Drift in a frame of width / height = aspect.  rand: 0 to 1.
// read(raw, dt) takes a field; step(o, dt) births, moves and ends dots; draw(o, dt, V, C) writes 12 corners a dot, then
// the links', 9 a dot (arrays that hold 12 a dot are enough while Link is 0).
function makeDrift(aspect, rand) {
    const Math = globalThis.Math, [gw, gh] = gridFor(aspect), field = makeField(gw, gh, aspect), n = gw * gh;
    const cum = new Float32Array(n), occ = new Uint16Array(n);
    const X = new Float32Array(MAXN), Y = new Float32Array(MAXN), HX = new Float32Array(MAXN), HY = new Float32Array(MAXN);
    const RANK = new Float32Array(MAXN);                            // which dots Motion hides first
    const AGE = new Float32Array(MAXN), END = new Float32Array(MAXN), BORN = new Int32Array(MAXN);
    const TX = new Float32Array(MAXN * HIST), TY = new Float32Array(MAXN * HIST);
    let o = DEFAULTS, total = 0, count = 0, head = 0, births = 0, alive = 0;
    const SHOW = new Float32Array(MAXN), linker = makeLinker(aspect);         // how much each dot shows, for the links
    let V = null, C = null, half = 0, back = 1, mid = 1, motion = 0;           // of the frame being drawn
    let SV = null, SC = null, reach = 0;                                       // the map's arrays and half width

    function weigh(k) {                                              // the birth weight of a cell, as a running sum
        total += field.E[k] > o.threshold ? 1 : 0;                   // Motion does not steer births: it thins what is drawn (paint)
        cum[k] = total;
    }
    function count_(i) { if (AGE[i] < END[i]) occ[field.cell(X[i], Y[i])]++; }
    function pick() {                                                // a cell drawn by weight
        const want = rand() * total;
        let lo = 0, hi = n - 1;
        while (lo < hi) { const m = (lo + hi) >> 1; if (cum[m] > want) hi = m; else lo = m + 1; }
        return lo;
    }
    function birth(i) {
        const k = pick();
        if (occ[k] >= CROWD) return;
        occ[k]++;
        const x = (k % gw + rand()) / gw * aspect, y = (((k / gw) | 0) + rand()) / gh;
        const way = i & 1 ? -1 : 1;                                  // half set off each way
        const d = field.heading(x, y, way, way * 0.3);
        RANK[i] = 0.9 * rand();
        X[i] = x; Y[i] = y; HX[i] = d[0]; HY[i] = d[1]; AGE[i] = 0; END[i] = o.life * (0.6 + 0.8 * rand()); BORN[i] = ++births;
        for (let h = 0; h < HIST; h++) { TX[i * HIST + h] = x; TY[i * HIST + h] = y; }
    }
    function advance(i, dt) {                                        // one midpoint step, then the reasons to end
        const s = o.speed * dt;
        let d = field.heading(X[i], Y[i], HX[i], HY[i]);
        d = field.heading(X[i] + 0.5 * s * d[0], Y[i] + 0.5 * s * d[1], d[0], d[1]);
        HX[i] = d[0]; HY[i] = d[1]; X[i] += s * d[0]; Y[i] += s * d[1];
        AGE[i] += dt;
        const k = field.cell(X[i], Y[i]);
        if (field.E[k] < 0.6 * o.threshold || X[i] < 0 || Y[i] < 0 || X[i] > aspect || Y[i] > 1) END[i] = Math.min(END[i], AGE[i] + 0.2);
    }
    function dot(i, dt) {
        if (AGE[i] >= END[i]) { if (total > 0) birth(i); }
        else advance(i, dt);
        TX[i * HIST + head] = X[i]; TY[i * HIST + head] = Y[i];
        if (AGE[i] < END[i]) alive++;
    }
    function corner(v, x, y, a) {                                    // frame heights, y down -> clip space, y up
        V[3 * v] = 2 * x / aspect - 1; V[3 * v + 1] = 1 - 2 * y; V[3 * v + 2] = 0;
        C[4 * v] = 1; C[4 * v + 1] = 1; C[4 * v + 2] = 1; C[4 * v + 3] = a;
    }
    function quad(v, ax, ay, bx, by, wa, wb, la, lb) {               // a tapered segment as two triangles
        const dx = bx - ax, dy = by - ay, len = Math.sqrt(dx * dx + dy * dy);
        const nx = len < 1e-9 ? 0 : -dy / len, ny = len < 1e-9 ? 1 : dx / len;
        corner(v, ax + nx * wa, ay + ny * wa, la); corner(v + 1, ax - nx * wa, ay - ny * wa, la); corner(v + 2, bx + nx * wb, by + ny * wb, lb);
        corner(v + 3, bx + nx * wb, by + ny * wb, lb); corner(v + 4, ax - nx * wa, ay - ny * wa, la); corner(v + 5, bx - nx * wb, by - ny * wb, lb);
    }
    function paint(i) {
        if (AGE[i] >= END[i]) return;                                // its corners stay at zero: no area
        // Motion thins: a cell that has stopped changing shows 1 - Motion of its dots, a changing one all of them
        const w = 1 - motion + motion * field.moved[field.cell(X[i], Y[i])], shown = Math.min(1, 10 * (w - RANK[i]));
        if (shown <= 0) return;
        const fade = shown * Math.max(0, Math.min(1, AGE[i] / 0.15, (END[i] - AGE[i]) / 0.2));
        SHOW[i] = fade;
        if (reach > 0 && fade > 0) square(SV, SC, i, X[i], Y[i], reach * fade, aspect);
        const m = i * HIST + (head - mid + HIST) % HIST, t = i * HIST + (head - back + HIST) % HIST;
        // the head reaches half a width ahead, so a dot that is not moving still has a length
        quad(i * 12, X[i] + HX[i] * half, Y[i] + HY[i] * half, TX[m], TY[m], half, 0.7 * half, fade, 0.6 * fade);
        quad(i * 12 + 6, TX[m], TY[m], TX[t], TY[t], 0.7 * half, 0.2 * half, 0.6 * fade, 0);
    }
    return {
        field, gw, gh, X, Y, AGE, END, BORN, linker,
        read(raw, dt) { field.read(raw, dt); },
        step(opts, dt) {
            o = opts;
            for (let i = o.count; i < count; i++) END[i] = 0;        // fewer dots asked: the rest end now
            count = o.count;
            total = 0; for (let k = 0; k < n; k++) weigh(k);
            occ.fill(0); for (let i = 0; i < count; i++) count_(i);
            head = (head + 1) % HIST; alive = 0;
            for (let i = 0; i < count; i++) dot(i, dt);
            return alive;
        },
        // corners: count * 36 floats, count * 63 with links; colors: count * 48 or 84; the map's (if given): count * 18 and count * 24
        draw(opts, dt, corners, colors, mapCorners, mapColors) {
            V = corners; C = colors; half = opts.size / 2; motion = opts.motion;
            SV = mapCorners; SC = mapColors; reach = SV ? opts.mark / 2 : 0;
            if (SV) SV.fill(0);
            back = Math.max(1, Math.min(HIST - 1, Math.round(opts.tail / dt))); mid = Math.max(1, back >> 1);
            V.fill(0); SHOW.fill(0);
            for (let i = 0; i < count; i++) paint(i);
            linker.run(opts, count, X, Y, HX, HY, SHOW, BORN);
            linker.draw(opts.size, count * 12, count, V, C);
        }
    };
}

// ---- links between dots (spec_links.md): lines that form between near dots and hold until stretched too far ----

const PER_DOT = 3;          // most links a dot
const SIDE = 0.5;           // Bonds Across: |cos| of the link to each dot's line at most this (60 degrees or more)
const THIN = 0.35;          // a link's width, as a share of the dot's
const MINCELL = 0.01;       // smallest cell of the neighbor grid, so a tiny Link does not make a huge one

// The links of one sim's dots.  run() keeps and forms them, draw() writes six corners a link.
function makeLinker(aspect) {
    const Math = globalThis.Math, MAXL = MAXN * PER_DOT / 2;
    const A = new Int32Array(MAXL), B = new Int32Array(MAXL), IA = new Int32Array(MAXL), IB = new Int32Array(MAXL);
    const DEG = new Uint8Array(MAXN), MATE = new Int32Array(MAXN * PER_DOT), NEXT = new Int32Array(MAXN);
    const PICK = new Int32Array(PER_DOT), FAR = new Float64Array(PER_DOT);
    let HEAD = new Int32Array(1), gw = 1, gh = 1, cell = 1, n = 0, kind = 0, picks = 0, need = 0;
    let X = null, Y = null, DX = null, DY = null, F = null, ID = null, reach = 0, limit = 0;
    let V = null, C = null;

    function column(x) { return Math.max(0, Math.min(gw - 1, Math.floor(x / cell))); }
    function row(y) { return Math.max(0, Math.min(gh - 1, Math.floor(y / cell))); }
    function file(i) {
        DEG[i] = 0;
        if (!(F[i] > 0)) return;
        const k = row(Y[i]) * gw + column(X[i]);
        NEXT[i] = HEAD[k]; HEAD[k] = i;
    }
    function join(a, b) { MATE[a * PER_DOT + DEG[a]++] = b; MATE[b * PER_DOT + DEG[b]++] = a; }
    function joined(a, b) {
        for (let k = 0; k < DEG[a]; k++) if (MATE[a * PER_DOT + k] === b) return true;
        return false;
    }
    function keep(k) {                                  // a link lasts until a dot goes or it is stretched past the limit
        const a = A[k], b = B[k];
        if (!(F[a] > 0 && F[b] > 0) || ID[a] !== IA[k] || ID[b] !== IB[k]) return;
        const dx = X[b] - X[a], dy = Y[b] - Y[a];
        if (dx * dx + dy * dy > limit * limit) return;
        A[n] = a; B[n] = b; IA[n] = IA[k]; IB[n] = IB[k]; n++;
        join(a, b);
    }
    function sideways(i, dx, dy, d2) {
        const c = dx * DX[i] + dy * DY[i];
        return c * c <= SIDE * SIDE * d2;
    }
    function consider(i, j) {                           // keeps the nearest `need` of the dots within reach
        if (j <= i || DEG[j] >= PER_DOT) return;
        const dx = X[j] - X[i], dy = Y[j] - Y[i], d2 = dx * dx + dy * dy;
        if (d2 > reach * reach || d2 < 1e-10) return;
        if (kind === 1 && !(sideways(i, dx, dy, d2) && sideways(j, dx, dy, d2))) return;
        if (joined(i, j)) return;
        let k = picks < need ? picks : need - 1;
        if (picks >= need && d2 >= FAR[k]) return;
        while (k > 0 && FAR[k - 1] > d2) { PICK[k] = PICK[k - 1]; FAR[k] = FAR[k - 1]; k--; }
        PICK[k] = j; FAR[k] = d2;
        if (picks < need) picks++;
    }
    function scan(i, cx, cy) {
        if (cx < 0 || cy < 0 || cx >= gw || cy >= gh) return;
        for (let j = HEAD[cy * gw + cx]; j >= 0; j = NEXT[j]) consider(i, j);
    }
    function form(i) {
        need = PER_DOT - DEG[i];
        if (!(F[i] > 0) || need <= 0) return;
        const cx = column(X[i]), cy = row(Y[i]);
        picks = 0;
        for (let v = -1; v <= 1; v++) for (let u = -1; u <= 1; u++) scan(i, cx + u, cy + v);
        for (let k = 0; k < picks && n < MAXL; k++) {
            const j = PICK[k];
            A[n] = i; B[n] = j; IA[n] = ID[i]; IB[n] = ID[j]; n++;
            join(i, j);
        }
    }
    function grid() {
        cell = Math.max(reach, MINCELL);
        const w = Math.max(1, Math.ceil(aspect / cell)), h = Math.max(1, Math.ceil(1 / cell));
        if (w !== gw || h !== gh || HEAD.length !== w * h) { gw = w; gh = h; HEAD = new Int32Array(w * h); }
        HEAD.fill(-1);
    }
    function corner(v, x, y, a) {
        V[3 * v] = 2 * x / aspect - 1; V[3 * v + 1] = 1 - 2 * y; V[3 * v + 2] = 0;
        C[4 * v] = 1; C[4 * v + 1] = 1; C[4 * v + 2] = 1; C[4 * v + 3] = a;
    }
    function strand(k, v, half) {                       // one link: fainter and thinner as it nears its break length
        const a = A[k], b = B[k], dx = X[b] - X[a], dy = Y[b] - Y[a], len = Math.sqrt(dx * dx + dy * dy);
        if (len < 1e-9) return;
        const s = Math.min(1, len / limit), fade = Math.min(F[a], F[b]) * (1 - 0.85 * s * s);
        const w = half * (1 - 0.5 * s), nx = -dy / len * w, ny = dx / len * w;
        corner(v, X[a] + nx, Y[a] + ny, fade); corner(v + 1, X[a] - nx, Y[a] - ny, fade); corner(v + 2, X[b] + nx, Y[b] + ny, fade);
        corner(v + 3, X[b] + nx, Y[b] + ny, fade); corner(v + 4, X[a] - nx, Y[a] - ny, fade); corner(v + 5, X[b] - nx, Y[b] - ny, fade);
    }
    return {
        A, B,
        get n() { return n; },
        // dots 0 to count - 1: places, unit directions, how much each shows, and a number that changes on rebirth
        run(opts, count, x, y, dx, dy, f, id) {
            X = x; Y = y; DX = dx; DY = dy; F = f; ID = id;
            if (opts.bonds !== kind) { kind = opts.bonds; n = 0; }
            reach = opts.link; limit = opts.link * opts.snap;
            if (!(reach > 0)) { n = 0; return; }
            grid();
            for (let i = 0; i < count; i++) file(i);
            const old = n;
            n = 0;
            for (let k = 0; k < old; k++) keep(k);
            for (let i = 0; i < count; i++) form(i);
        },
        // six corners a link from corner `at`; size is the dot's width
        draw(size, at, count, corners, colors) {
            V = corners; C = colors;
            const half = size * THIN / 2, most = Math.min(n, Math.floor(count * PER_DOT / 2));
            for (let k = 0; k < most; k++) strand(k, at + 6 * k, half);
        }
    };
}

// ---- Beads: lines traced from the singularities, dots out and back along them (plan P-2 to P-7) ----

const BLONG = 96;                                  // Beads' grid (T001, T003)
const STEP = 0.004, MAXLEN = 4, HIT = 0.008, MARGIN = 0.05, NEAR = 0.025, CLEAR = 0.12, COH_FLOOR = 0.05;
const MAXSING = 32, MAXPATHS = 64, TURNS = 72, SPOT = 1 / 12;

// How many times m turns around the square of cells whose first is k: +1 a Loop, -1 a Delta
function winding(f, k) {
    const Math = globalThis.Math, gw = f.gw, c = [k, k + 1, k + gw + 1, k + gw];
    let sum = 0;
    for (let q = 0; q < 4; q++) {
        const a = c[q], b = c[(q + 1) % 4];
        if (!(f.T[a] > 1e-6)) return 0;
        let d = Math.atan2(f.MI[b], f.MR[b]) - Math.atan2(f.MI[a], f.MR[a]);
        if (d > Math.PI) d -= 2 * Math.PI;                  // the same edge gives its two squares exactly opposite turns,
        else if (d < -Math.PI) d += 2 * Math.PI;            // half turns included, so a cluster's total is right
        sum += d;
    }
    return Math.round(sum / (2 * Math.PI));
}

// Where the blended m is zero inside that square (Newton), in frame heights
function zero(f, k, s) {
    const Math = globalThis.Math, gw = f.gw, R = f.MR, I = f.MI;
    const r0 = R[k], r1 = R[k + 1], r2 = R[k + gw], r3 = R[k + gw + 1], i0 = I[k], i1 = I[k + 1], i2 = I[k + gw], i3 = I[k + gw + 1];
    let a = 0.5, b = 0.5;
    for (let n = 0; n < 8; n++) {
        const fr = r0 * (1 - a) * (1 - b) + r1 * a * (1 - b) + r2 * (1 - a) * b + r3 * a * b;
        const fi = i0 * (1 - a) * (1 - b) + i1 * a * (1 - b) + i2 * (1 - a) * b + i3 * a * b;
        const ar = (r1 - r0) * (1 - b) + (r3 - r2) * b, ai = (i1 - i0) * (1 - b) + (i3 - i2) * b;
        const br = (r2 - r0) * (1 - a) + (r3 - r1) * a, bi = (i2 - i0) * (1 - a) + (i3 - i1) * a;
        const det = ar * bi - ai * br;
        if (Math.abs(det) < 1e-12) break;
        a = Math.min(1, Math.max(0, a - (fr * bi - fi * br) / det));
        b = Math.min(1, Math.max(0, b - (ar * fi - ai * fr) / det));
    }
    const strength = f.T[k] + f.T[k + 1] + f.T[k + gw] + f.T[k + gw + 1];
    return { x: (k % gw + 0.5 + a) / gw * f.aspect, y: (((k / gw) | 0) + 0.5 + b) / f.gh, s, strength, exits: 0 };
}

// Every singularity.  Those closer than 3 cells are one, with their total turn (two half turns make a whole one; a pair
// of opposite ones is none), at the middle of those that turn its way.  The strongest MAXSING are kept.
function findSingularities(f) {
    const Math = globalThis.Math, found = [], out = [];
    for (let j = 0; j < f.gh - 1; j++) for (let i = 0; i < f.gw - 1; i++) {
        const w = winding(f, j * f.gw + i);
        if (w !== 0) found.push(zero(f, j * f.gw + i, w));
    }
    const used = new Set();
    for (let k = 0; k < found.length; k++) {
        if (used.has(k)) continue;
        const p = found[k], near = [p];
        for (let n = k + 1; n < found.length; n++) {
            if (!used.has(n) && Math.hypot(p.x - found[n].x, p.y - found[n].y) < 3 / f.gh) { used.add(n); near.push(found[n]); }
        }
        const net = near.reduce((a, q) => a + q.s, 0);
        if (net === 0) continue;
        const same = near.filter(q => q.s * net > 0);
        p.x = same.reduce((a, q) => a + q.x, 0) / same.length;
        p.y = same.reduce((a, q) => a + q.y, 0) / same.length;
        p.s = Math.max(-2, Math.min(2, net));
        out.push(p);
    }
    return out.sort((a, b) => b.strength - a.strength).slice(0, MAXSING);
}

// Bearings around singularity p at which the line points straight out: a Loop one, a Delta three
function exitsOf(f, p) {
    const Math = globalThis.Math;
    if (p.s === 2) return [1, 3, 5, 7].map(k => k * Math.PI / 4);          // a Whorl has no special lines
    const r = (p.s === -2 ? 3 : 1.5) / f.gh, out = [];
    let last = 0;
    for (let k = 0; k <= TURNS; k++) {
        const phi = 2 * Math.PI * k / TURNS, m = f.blend(p.x + r * Math.cos(phi), p.y + r * Math.sin(phi));
        const d = Math.atan2(m[1], m[0]) - 2 * phi, g = d - 2 * Math.PI * Math.floor((d + Math.PI) / (2 * Math.PI));
        if (k && (last < 0) !== (g < 0) && Math.abs(last - g) < Math.PI) out.push(2 * Math.PI * (k - 1 + last / (last - g)) / TURNS);
        last = g;
    }
    return out;
}

function clearance(sing, x, y) {                                   // distance to the nearest singularity
    let d = 1e9;
    for (const q of sing) d = Math.min(d, Math.hypot(x - q.x, y - q.y));
    return d;
}

// One midpoint step along the line, heading kept
function walk(f, w) {
    let d = f.heading(w.x, w.y, w.hx, w.hy);
    d = f.heading(w.x + 0.5 * STEP * d[0], w.y + 0.5 * STEP * d[1], d[0], d[1]);
    w.hx = d[0]; w.hy = d[1]; w.x += STEP * d[0]; w.y += STEP * d[1];
}

// One way from (x, y) until past the frame, on a singularity, out of field, the start again, or MAXLEN
function march(f, sing, x, y, hx, hy, own) {
    const Math = globalThis.Math, X = [], Y = [], w = { x, y, hx, hy };
    for (let n = 1; n * STEP < MAXLEN; n++) {
        walk(f, w);
        X.push(w.x); Y.push(w.y);
        if (w.x < -MARGIN || w.y < -MARGIN || w.x > f.aspect + MARGIN || w.y > 1 + MARGIN) break;
        let near = 9;
        for (let j = 0; j < sing.length; j++) {
            const d = Math.hypot(w.x - sing[j].x, w.y - sing[j].y);
            near = Math.min(near, d);
            if (d < HIT && (j !== own || n > 10)) { X.push(sing[j].x); Y.push(sing[j].y); return { X, Y, closed: false }; }
        }
        const m = f.blend(w.x, w.y);
        if (near > CLEAR && !hasLine(m)) break;
        if (n > 20 && Math.hypot(w.x - x, w.y - y) < STEP) return { X, Y, closed: true };
    }
    return { X, Y, closed: false };
}

function hasLine(m) { return m[2] > 1e-6 && Math.hypot(m[0], m[1]) >= COH_FLOOR * m[2]; }

function makePath(X, Y) {
    const D = [0];
    for (let m = 1; m < X.length; m++) D.push(D[m - 1] + Math.hypot(X[m] - X[m - 1], Y[m] - Y[m - 1]));
    return { X, Y, D, len: D[D.length - 1] };
}

function fromExit(f, sing, i, phi) {
    const p = sing[i], hx = Math.cos(phi), hy = Math.sin(phi), x = p.x + STEP * hx, y = p.y + STEP * hy;
    const t = march(f, sing, x, y, hx, hy, i);
    return makePath([p.x, x].concat(t.X), [p.y, y].concat(t.Y));
}

// The whole line through a point, both ways
function through(f, sing, x, y) {
    const m = f.blend(x, y), t = 0.5 * Math.atan2(m[1], m[0]);
    const a = march(f, sing, x, y, Math.cos(t), Math.sin(t), -1);
    const b = a.closed ? { X: [], Y: [] } : march(f, sing, x, y, -Math.cos(t), -Math.sin(t), -1);
    return makePath(b.X.reverse().concat([x], a.X), b.Y.reverse().concat([y], a.Y));
}

function beside(q, x, y) {
    for (let m = 0; m < q.X.length; m += 3) if (Math.abs(q.X[m] - x) < NEAR && Math.hypot(q.X[m] - x, q.Y[m] - y) < NEAR) return true;
    return false;
}

// Share of a path, away from the singularities, that runs beside a path already kept
function covered(paths, sing, p) {
    let tried = 0, close = 0;
    for (let m = 0; m < p.X.length; m += 8) {
        if (clearance(sing, p.X[m], p.Y[m]) < CLEAR) continue;
        tried++;
        if (paths.some(q => beside(q, p.X[m], p.Y[m]))) close++;
    }
    return tried ? close / tried : 0;
}

// Brings each spot's gap down to its distance from a path
function shorten(spots, p) {
    for (const q of spots) for (let m = 0; m < p.X.length; m += 8) q.gap = Math.min(q.gap, Math.hypot(p.X[m] - q.x, p.Y[m] - q.y));
}

// Extra lines, each through the spot farthest from every line and singularity so far
function fill(f, sing, paths, extra) {
    const spots = [];
    for (let y = SPOT / 2; y < 1; y += SPOT) for (let x = SPOT / 2; x < f.aspect; x += SPOT)
        if (hasLine(f.blend(x, y))) spots.push({ x, y, gap: clearance(sing, x, y) });
    for (const p of paths) shorten(spots, p);
    for (let n = 0; n < extra && paths.length < MAXPATHS && spots.length; n++) {
        const best = spots.reduce((a, b) => b.gap > a.gap ? b : a);
        if (best.gap < NEAR) break;
        const p = through(f, sing, best.x, best.y);
        best.gap = 0;
        paths.push(p);
        shorten(spots, p);
    }
}

// The singularities of a field and the lines: from their exits first, then the extra ones
function traceAll(f, extra) {
    const sing = findSingularities(f), paths = [];
    for (const i of sing.map((q, k) => k).sort((a, b) => (sing[a].s === 2) - (sing[b].s === 2))) {   // Whorl last: its exits are arbitrary
        const e = exitsOf(f, sing[i]);
        sing[i].exits = e.length;
        for (let k = 0; k < e.length && paths.length < MAXPATHS; k++) {
            const p = fromExit(f, sing, i, e[k]);
            if (covered(paths, sing, p) < 0.7) paths.push(p);
        }
    }
    fill(f, sing, paths, extra);
    return { sing, paths };
}

// The point at distance d along a path and the unit direction there, into out [x, y, tx, ty]
function along(p, d, out) {
    let lo = 0, hi = p.D.length - 1;
    while (hi - lo > 1) { const m = (lo + hi) >> 1; if (p.D[m] <= d) lo = m; else hi = m; }
    const l = p.D[hi] - p.D[lo], f = l > 0 ? (d - p.D[lo]) / l : 0, dx = p.X[hi] - p.X[lo], dy = p.Y[hi] - p.Y[lo];
    out[0] = p.X[lo] + f * dx; out[1] = p.Y[lo] + f * dy;
    out[2] = l > 0 ? dx / l : 1; out[3] = l > 0 ? dy / l : 0;
    return out;
}

// The dots of Beads in a frame of width / height = aspect; the same calls as makeDrift.
function makeBeads(aspect) {
    const Math = globalThis.Math, [gw, gh] = gridFor(aspect, BLONG), field = makeField(gw, gh, aspect);
    const last = new Float32Array(gw * gh * 4);
    const PX = new Float32Array(MAXN), PY = new Float32Array(MAXN), FADE = new Float32Array(MAXN), WAY = new Int8Array(MAXN);
    const ON = new Int16Array(MAXN), U = new Float32Array(MAXN);                  // each dot's path and distance traveled on it
    const DX = new Float32Array(MAXN), DY = new Float32Array(MAXN), linker = makeLinker(aspect);
    const H = [0, 0, 0, 0], M = [0, 0, 0, 0], E = [0, 0, 0, 0];
    let sing = [], paths = [], seen = false, dirty = false, since = 2, extra = -1, travel = 0, count = 0, retraces = 0;
    let V = null, C = null, SV = null, SC = null, wide = 0;

    function differs(raw) {
        for (let k = 0; k < last.length; k++) if (!(Math.abs(raw[k] - last[k]) <= 1e-4) && (raw[k] === raw[k] || last[k] === last[k])) return true;
        return false;
    }
    function retrace() {                                             // at most every other frame (P-6)
        const t = traceAll(field, extra);
        sing = t.sing; paths = t.paths; dirty = false; since = 0; retraces++;
    }
    function place(i, path, u) {
        const p = paths[path], round = 2 * p.len, m = round > 0 ? ((u % round) + round) % round : 0;
        along(p, m < p.len ? m : round - m, H);
        ON[i] = path; U[i] = u; PX[i] = H[0]; PY[i] = H[1]; WAY[i] = m < p.len ? 1 : -1;
    }
    function spread() {                                              // Count over the lines by length, evenly spaced on each
        let all = 0, run = 0, i = 0;
        for (const p of paths) all += p.len;
        for (let k = 0; k < paths.length && all > 0; k++) {
            run += paths[k].len;
            const to = Math.round(count * run / all), n = to - i;
            for (let j = 0; j < n; j++, i++) place(i, k, travel + 2 * paths[k].len * j / n);
        }
        return i;
    }
    function corner(v, x, y, a) {
        V[3 * v] = 2 * x / aspect - 1; V[3 * v + 1] = 1 - 2 * y; V[3 * v + 2] = 0;
        C[4 * v] = 1; C[4 * v + 1] = 1; C[4 * v + 2] = 1; C[4 * v + 3] = a;
    }
    function quad(v, ax, ay, bx, by, wa, wb, la, lb) {
        const dx = bx - ax, dy = by - ay, len = Math.sqrt(dx * dx + dy * dy);
        const nx = len < 1e-9 ? 0 : -dy / len, ny = len < 1e-9 ? 1 : dx / len;
        corner(v, ax + nx * wa, ay + ny * wa, la); corner(v + 1, ax - nx * wa, ay - ny * wa, la); corner(v + 2, bx + nx * wb, by + ny * wb, lb);
        corner(v + 3, bx + nx * wb, by + ny * wb, lb); corner(v + 4, ax - nx * wa, ay - ny * wa, la); corner(v + 5, bx - nx * wb, by - ny * wb, lb);
    }
    function behind(p, u, out) {                                     // where a dot was when it had traveled u
        const round = 2 * p.len, m = round > 0 ? ((u % round) + round) % round : 0;
        return along(p, m < p.len ? m : round - m, out);
    }
    function paint(i, reach, fadeOver, half) {
        const p = paths[ON[i]], t = fadeOver > 0 ? Math.min(1, clearance(sing, PX[i], PY[i]) / fadeOver) : 1, f = t * t * (3 - 2 * t);
        FADE[i] = f;
        if (wide > 0 && f > 0) square(SV, SC, i, PX[i], PY[i], wide * f, aspect);
        const w = half * (0.4 + 0.6 * f);                            // smaller and fainter near a singularity
        behind(p, U[i], H); behind(p, U[i] - reach / 2, M); behind(p, U[i] - reach, E);
        DX[i] = H[2]; DY[i] = H[3];
        quad(i * 12, PX[i] + WAY[i] * H[2] * w, PY[i] + WAY[i] * H[3] * w, M[0], M[1], w, 0.7 * w, f, 0.6 * f);
        quad(i * 12 + 6, M[0], M[1], E[0], E[1], 0.7 * w, 0.2 * w, 0.6 * f, 0);
    }
    let alive = 0;
    return {
        field, gw, gh, PX, PY, FADE, WAY, ON, DX, DY, linker,
        get sing() { return sing; }, get paths() { return paths; }, get retraces() { return retraces; },
        read(raw, dt) {
            if (seen && !differs(raw)) return;
            seen = true; dirty = true;
            last.set(raw);
            field.read(raw, dt);
        },
        step(opts, dt) {
            since++;
            if (opts.extra !== extra) { extra = opts.extra; dirty = seen; }
            if (dirty && since >= 2) retrace();
            count = opts.count;
            travel += dt * opts.speed;
            alive = spread();
            return alive;
        },
        draw(opts, dt, corners, colors, mapCorners, mapColors) {     // the sizes are makeDrift's
            V = corners; C = colors;
            SV = mapCorners; SC = mapColors; wide = SV ? opts.mark / 2 : 0;
            if (SV) SV.fill(0);
            V.fill(0); FADE.fill(0);
            for (let i = 0; i < alive; i++) paint(i, opts.speed * opts.tail, opts.fade, opts.size / 2);
            linker.run(opts, alive, PX, PY, DX, DY, FADE, ON);
            linker.draw(opts.size, count * 12, count, V, C);
        }
    };
}

// ---- Max side ----
// In: bang (frame); jit_matrix (the grid read back); dim W H (render size); connected 0/1 (is a tensor patched in);
//     mode 0/1 (Drift, Beads); threshold, motion, count, speed, life, extra, fade, tail, size, mark;
//     bonds 0/1 (Any, Across), link, snap; timing 0/1.
// Out: 0 jit_matrix corners; 1 jit_matrix colors (sent first); 2 messages for the field pix; 3 timing figures;
//     4 count, speed and size for the dials when the mode changes (each mode keeps its own, plan P-14);
//     5 the center map's corners; 6 its colors (sent first), both only while Mark is over 0 and once as it reaches 0.
autowatch = 1;
inlets = 1;
outlets = 7;

const opts = {};
for (const k in DEFAULTS) opts[k] = DEFAULTS[k];
let sim = null, aspect = 0, wired = 1, lastFrame = 0, lastRead = 0, raw = null;
let V = null, C = null, MV = null, MC = null, room = 0, linked = false;
let SV = null, SC = null, MSV = null, MSC = null, marked = false;      // the center map's, and whether it was sent last frame
let clocked = 0, since = 0, frames = 0, frameMs = 0, readMs = 0, reads = 0, slowest = 0;

// Count, Speed and Size, one set a mode: kept here so that the dials can show the current mode's
const PER = ["count", "speed", "size"];
const memory = [PER.map(k => DEFAULTS[k]), PER.map(k => BEADS[k])];
let kind = 0;                                        // 0 Drift, 1 Beads

function set(name, v) {
    opts[name] = control(name, v);
    const i = PER.indexOf(name);
    if (i >= 0 && memory[kind][i] !== opts[name]) { memory[kind][i] = opts[name]; notifyclients(); }
}
function recall() {
    PER.forEach((k, i) => { opts[k] = memory[kind][i]; });
    PER.forEach((k, i) => outlet(4, k, memory[kind][i]));
}
// Only the current mode's own controls are on the panel
const ONLY = [["threshold", "motion", "life"], ["extra", "fade"]];
let panel = null;
function show() {
    if (!panel) return;
    ONLY.forEach((names, m) => names.forEach(n => [n, "lbl_" + n].forEach(name => {
        const b = panel.getnamed(name);
        if (b) b.hidden = m === kind ? 0 : 1;
    })));
}
function loadbang() { panel = this.patcher; show(); }
// The other mode: its own values, and no dots carried over (P-13)
function mode(v) {
    const m = Number(v) >= 0.5 ? 1 : 0;
    if (m === kind) return;
    kind = m;
    panel = this.patcher;
    show();
    recall();
    if (sim) reshape(aspect);
}
// For pattr: both modes' values, Drift's three then Beads'
function getvalueof() { return memory[0].concat(memory[1]); }
function setvalueof(...values) {
    const v = values.flat();
    if (v.length < 6) return;
    for (let i = 0; i < 6; i++) memory[(i / 3) | 0][i % 3] = control(PER[i % 3], v[i]);
    recall();
}
function extra(v) { set("extra", v); }
function fade(v) { set("fade", v); }
function threshold(v) { set("threshold", v); }
function motion(v) { set("motion", v); }
function count(v) { set("count", v); }
function speed(v) { set("speed", v); }
function life(v) { set("life", v); }
function tail(v) { set("tail", v); }
function size(v) { set("size", v); }
function mark(v) { set("mark", v); }
function bonds(v) { set("bonds", v); }
function link(v) { set("link", v); }
function snap(v) { set("snap", v); }

// A new shape starts over; a new size of the same shape does not
function reshape(a) {
    aspect = a;
    sim = kind ? makeBeads(a) : makeDrift(a, Math.random);
    raw = new Float32Array(sim.gw * sim.gh * 4);
    lastRead = 0;
    outlet(2, "param", "gw", sim.gw);
    outlet(2, "param", "gh", sim.gh);
    outlet(2, "dim", sim.gw, sim.gh);
}
function dim(w, h) {
    if (w > 0 && h > 0 && w / h !== aspect) reshape(w / h);
}

// Nothing patched: forget the field, so the dots die out and none are born
function connected(v) {
    const now = v ? 1 : 0;
    if (wired && !now && sim) reshape(aspect);
    wired = now;
}

function jit_matrix(name) {
    if (!sim || !wired) return;
    const m = new JitterMatrix(name);
    if (m.planecount !== 4 || m.type !== "float32" || m.dim[0] !== sim.gw || m.dim[1] !== sim.gh) return;
    const t0 = Date.now();
    m.copymatrixtoarray(raw);
    sim.read(raw, lastRead ? Math.min(0.25, (t0 - lastRead) / 1000) : 1 / 60);
    lastRead = t0;
    readMs += Date.now() - t0;
    reads++;
}

// The two matrices of the mesh, 12 corners a dot (21 while Link is over 0), remade when Count or that changes
function fit(n, links) {
    if (n === room && links === linked) return;
    room = n; linked = links;
    const corners = n * (links ? 21 : 12);
    V = new Float32Array(corners * 3);
    C = new Float32Array(corners * 4);
    if (MV) { MV.freepeer(); MC.freepeer(); }
    MV = new JitterMatrix(3, "float32", corners);
    MC = new JitterMatrix(4, "float32", corners);
    SV = new Float32Array(n * 18);
    SC = new Float32Array(n * 24);
    if (MSV) { MSV.freepeer(); MSC.freepeer(); }
    MSV = new JitterMatrix(3, "float32", n * 6);
    MSC = new JitterMatrix(4, "float32", n * 6);
}

function bang() {
    const now = Date.now(), dt = lastFrame ? Math.max(0.001, Math.min(0.05, (now - lastFrame) / 1000)) : 1 / 60;
    lastFrame = now;
    if (!sim) return;                                // wait for the first dim
    fit(opts.count, opts.link > 0);
    const alive = sim.step(opts, dt);
    const on = opts.mark > 0;
    sim.draw(opts, dt, V, C, on || marked ? SV : null, SC);
    MC.copyarraytomatrix(C);
    MV.copyarraytomatrix(V);
    outlet(1, "jit_matrix", MC.name);
    outlet(0, "jit_matrix", MV.name);
    if (on || marked) {
        MSC.copyarraytomatrix(SC);
        MSV.copyarraytomatrix(SV);
        outlet(6, "jit_matrix", MSC.name);
        outlet(5, "jit_matrix", MSV.name);
    }
    marked = on;
    if (clocked) clock(now, Date.now(), alive);
}

// Every 5 s: frames a second, script time a frame (dots and grid reads), the slowest frame, dots alive, links
function timing(v) { clocked = v ? 1 : 0; since = Date.now(); frames = frameMs = readMs = reads = slowest = 0; }
function clock(start, end, alive) {
    frames++; frameMs += end - start; slowest = Math.max(slowest, end - start);
    if (end - since < 5000) return;
    outlet(3, "fps", frames * 1000 / (end - since), "dots", alive, "frame_ms", frameMs / frames, "read_ms", readMs / frames, "reads", reads, "slowest_ms", slowest, "links", sim.linker.n);
    since = end; frames = frameMs = readMs = reads = slowest = 0;
}
