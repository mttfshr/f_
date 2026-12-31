// f_tf_tracer.js (v8) -- the dots of f_tf_tracer: they move along the lines of a tensor field.
// .specify/f_tf_tracer/spec.md and plan.md.  Built so far: Drift mode.
//
// The field arrives as a coarse grid of the raw tensor, 4 floats a cell, planes A R G B as jit.gl.asyncread gives them:
// R = Jxx, G = Jxy * 0.5 + 0.5, B = Jyy (docs/f-reference/f_tensor_type.md), row 0 at the top.
// Lengths are in frame heights, times in seconds.  Per-frame work is in small functions, one cell or dot a call, with
// what they use kept in the closure: Max runs these fast more dependably (docs/max-reference/v8_script_speed.md).

// ---- math: no Max calls below this line until "Max side" ----

const LONG = 128;              // grid cells on the long side (T008)
const MAXN = 8000, HIST = 32;  // most dots; positions kept a dot, for its tail
const COH = 0.15;              // least directionality that gives a field one clear direction
const CROWD = 2;               // a cell holding this many dots takes no more births
const LO = 0.2, WIDTH = 0.2, FLOOR = 0.25;      // the change measure (T005, T006)
const HOLD = 0.85;             // share of "has changed" kept after 1/60 s
const LIMITS = { threshold: [0.01, 2], motion: [0, 1], count: [10, MAXN], speed: [0, 2], life: [0.1, 8], tail: [0, 0.5], size: [0.001, 0.06] };
const DEFAULTS = { threshold: 0.5, motion: 0.5, count: 3000, speed: 0.15, life: 1.5, tail: 0.35, size: 0.006 };

// A control's value inside its range; anything not a number gives the default
function control(name, v) {
    const r = LIMITS[name], x = Number(v);
    const y = isFinite(x) ? Math.max(r[0], Math.min(r[1], x)) : DEFAULTS[name];
    return name === "count" ? Math.round(y) : y;
}

// The grid for a frame of width / height = aspect
function gridFor(aspect) {
    return aspect >= 1 ? [LONG, Math.max(8, Math.round(LONG / aspect))] : [Math.max(8, Math.round(LONG * aspect)), LONG];
}

// The field on the grid: the doubled mark vector (MR, MI), the edge strength E and how much each cell has changed
function makeField(gw, gh, aspect) {
    const Math = globalThis.Math, n = gw * gh;
    const MR = new Float32Array(n), MI = new Float32Array(n), E = new Float32Array(n), moved = new Float32Array(n);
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
        MR[k] = y - x; MI[k] = -2 * z;
        E[k] = t > 0 && Math.sqrt(MR[k] * MR[k] + MI[k] * MI[k]) > COH * t ? Math.sqrt(t) : 0;
        moved[k] = Math.max(moved[k] * keep, changed(k, x, y, z));
    }
    return {
        gw, gh, aspect, E, moved,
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
// read(raw, dt) takes a field; step(o, dt) births, moves and ends dots; draw(o, dt, V, C) writes 12 corners a dot.
function makeDrift(aspect, rand) {
    const Math = globalThis.Math, [gw, gh] = gridFor(aspect), field = makeField(gw, gh, aspect), n = gw * gh;
    const cum = new Float32Array(n), occ = new Uint16Array(n);
    const X = new Float32Array(MAXN), Y = new Float32Array(MAXN), HX = new Float32Array(MAXN), HY = new Float32Array(MAXN);
    const RANK = new Float32Array(MAXN);                            // which dots Motion hides first
    const AGE = new Float32Array(MAXN), END = new Float32Array(MAXN), BORN = new Int32Array(MAXN);
    const TX = new Float32Array(MAXN * HIST), TY = new Float32Array(MAXN * HIST);
    let o = DEFAULTS, total = 0, count = 0, head = 0, births = 0, alive = 0;
    let V = null, C = null, half = 0, back = 1, mid = 1, motion = 0;           // of the frame being drawn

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
        const m = i * HIST + (head - mid + HIST) % HIST, t = i * HIST + (head - back + HIST) % HIST;
        // the head reaches half a width ahead, so a dot that is not moving still has a length
        quad(i * 12, X[i] + HX[i] * half, Y[i] + HY[i] * half, TX[m], TY[m], half, 0.7 * half, fade, 0.6 * fade);
        quad(i * 12 + 6, TX[m], TY[m], TX[t], TY[t], 0.7 * half, 0.2 * half, 0.6 * fade, 0);
    }
    return {
        field, gw, gh, X, Y, AGE, END, BORN,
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
        draw(opts, dt, corners, colors) {                            // corners: count * 36 floats; colors: count * 48
            V = corners; C = colors; half = opts.size / 2; motion = opts.motion;
            back = Math.max(1, Math.min(HIST - 1, Math.round(opts.tail / dt))); mid = Math.max(1, back >> 1);
            V.fill(0);
            for (let i = 0; i < count; i++) paint(i);
        }
    };
}

// ---- Max side ----
// In: bang (frame); jit_matrix (the grid read back); dim W H (render size); connected 0/1 (is a tensor patched in);
//     threshold, motion, count, speed, life, tail, size; timing 0/1.
// Out: 0 jit_matrix corners; 1 jit_matrix colors (sent first); 2 messages for the field pix; 3 timing figures.
autowatch = 1;
inlets = 1;
outlets = 4;

const opts = {};
for (const k in DEFAULTS) opts[k] = DEFAULTS[k];
let sim = null, aspect = 0, wired = 1, lastFrame = 0, lastRead = 0, raw = null;
let V = null, C = null, MV = null, MC = null, room = 0;
let clocked = 0, since = 0, frames = 0, frameMs = 0, readMs = 0, reads = 0, slowest = 0;

function set(name, v) { opts[name] = control(name, v); }
function threshold(v) { set("threshold", v); }
function motion(v) { set("motion", v); }
function count(v) { set("count", v); }
function speed(v) { set("speed", v); }
function life(v) { set("life", v); }
function tail(v) { set("tail", v); }
function size(v) { set("size", v); }

// A new shape starts over; a new size of the same shape does not
function reshape(a) {
    aspect = a;
    sim = makeDrift(a, Math.random);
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

// The two matrices of the mesh, 12 corners a dot, remade when Count changes
function fit(n) {
    if (n === room) return;
    room = n;
    V = new Float32Array(n * 36);
    C = new Float32Array(n * 48);
    if (MV) { MV.freepeer(); MC.freepeer(); }
    MV = new JitterMatrix(3, "float32", n * 12);
    MC = new JitterMatrix(4, "float32", n * 12);
}

function bang() {
    const now = Date.now(), dt = lastFrame ? Math.max(0.001, Math.min(0.05, (now - lastFrame) / 1000)) : 1 / 60;
    lastFrame = now;
    if (!sim) return;                                // wait for the first dim
    fit(opts.count);
    const alive = sim.step(opts, dt);
    sim.draw(opts, dt, V, C);
    MC.copyarraytomatrix(C);
    MV.copyarraytomatrix(V);
    outlet(1, "jit_matrix", MC.name);
    outlet(0, "jit_matrix", MV.name);
    if (clocked) clock(now, Date.now(), alive);
}

// Every 5 s: frames a second, script time a frame (dots and grid reads), the slowest frame, dots alive
function timing(v) { clocked = v ? 1 : 0; since = Date.now(); frames = frameMs = readMs = reads = slowest = 0; }
function clock(start, end, alive) {
    frames++; frameMs += end - start; slowest = Math.max(slowest, end - start);
    if (end - since < 5000) return;
    outlet(3, "fps", frames * 1000 / (end - since), "dots", alive, "frame_ms", frameMs / frames, "read_ms", readMs / frames, "reads", reads, "slowest_ms", slowest);
    since = end; frames = frameMs = readMs = reads = slowest = 0;
}
