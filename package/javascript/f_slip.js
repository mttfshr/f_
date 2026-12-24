// f_slip.js (v8) -- the lock of f_slip: a loop that tries to keep every row of the picture in step, run down 540 rows each
// frame, and a slower one that holds the frame against rolling.  .specify/stable/f_slip/plan.md (P-1, P-5, P-7)
//
// In:  bang (once per frame, before the picture is moved); jit_matrix (readback of the picture's edge, 540 rows, 4-plane float32, planes A R G B, row 0 at
//      the top: red = brightness of the row's right eighth, green = brightness of the whole row); the controls grip, damping,
//      pull, detune (0 to 1) and roll (-1 to 1); hit [strength 1] [direction 1]; timing 0|1
// Out: 0 jit_matrix, 1 x 540, 1-plane float32: each row's shift in picture widths, 0 = in place.  Neighbors are never a whole
//        width apart, so values can pass 1: blend first, wrap after.
//      1 the roll in frame heights (the module sends it on as `param roll_amt`): row y shows picture row y + roll
//      2 timing: ms <average per frame>, every 5 s while timing is on
//
// The model is Slip in .specify/stable/f_slip/spike/late_pull.py.  Its rates were set at 30 frames a second; k is this frame's length
// in units of 1/30 s, and the learned rates are stored per 1/30 s, so a changing frame rate does not disturb a held lock.
autowatch = 1;
inlets = 1;
outlets = 3;

const ROWS = 540;
const RATE_MAX = 3e-4, ROLL_RATE_MAX = 0.03;        // the most each loop can learn: widths per row, heights per frame
const ROLL_MAX = 0.06;                              // full Roll, heights per frame
const K_MIN = 0.1, K_MAX = 2;                       // 300 to 15 frames a second; below 15 the loop runs slow, not wild

// ---- math: no Max calls below this line until "Max side" ----

function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)); }

// Detune 0 to 1 -> widths per row.  Laid out for Grip .5, Damping .5 and left there when they move, so Grip can catch (D6).
//   to .15 the loop learns it and re-centers; to .55 it leans; to .8 it slips .1 to 1 a second; then up to 6 (D7)
function detuning(d) {
    const hold = 2 * 0.7 * 2.5e-4 * Math.sqrt(12) / (2 * Math.PI), once = 1 / (ROWS * 30);       // one slip a second
    if (d <= 0.15) return RATE_MAX * d / 0.15;
    if (d <= 0.25) return RATE_MAX + hold * 0.8 * (d - 0.15) / 0.1;
    if (d <= 0.55) return RATE_MAX + hold * (0.8 + 0.2 * (d - 0.25) / 0.3);
    const slips = d <= 0.8 ? 0.1 * Math.pow(10, (d - 0.55) / 0.25) : Math.pow(6, (d - 0.8) / 0.2);
    return RATE_MAX + Math.hypot(hold, slips * once);
}

function zeta(damping) { return damping < 0.5 ? 0.1 + 1.2 * damping : 0.7 + 1.2 * (damping - 0.5); }

// x, rate: the rows' place and learned rate; y, yrate: the frame's; mean, ymean: slow averages of the brightness (-1 = none yet)
function newlock() { return { x: 0, rate: 0, y: 0, yrate: 0, mean: -1, ymean: -1 }; }

function strike(s, size) {
    s.x += 0.25 * size;
    s.rate = clamp(s.rate - 0.5 * RATE_MAX * size, -RATE_MAX, RATE_MAX);
    s.y += 0.12 * size;
}

// One frame of rows.  L: each row's brightness; out: the shifts.  A row is disturbed by the brightness of the row above it.
function lockrows(s, L, out, n, k, wn, z, pull, detune) {
    const sin = Math.sin, TAU = 2 * Math.PI, lim = RATE_MAX;
    const kp = 2 * z * wn * k / TAU, ki = wn * wn * k / TAU, ease = k / 2160;
    let x = s.x - Math.floor(s.x + 0.5), rate = s.rate, mean = s.mean, light = L[n - 1];
    for (let i = 0; i < n; i++) {
        const f = sin(TAU * (x + pull * (light - mean)));
        mean += (light - mean) * ease;
        light = L[i];
        x += k * (detune - rate) - kp * f;
        rate += ki * f;
        rate = rate > lim ? lim : rate < -lim ? -lim : rate;
        out[i] = -x;                                // x is not wrapped inside the frame, so the strip has no seam
    }
    s.x = x - Math.floor(x + 0.5);
    s.rate = rate;
    s.mean = mean;
}

// One step of the frame's own lock.  light: brightness of the picture's lowest eighth
function lockframe(s, light, k, grip, z, pull, roll) {
    const w = 0.05 * Math.pow(6, grip), f = Math.sin(2 * Math.PI * (s.y + 0.15 * pull * (light - s.ymean))) / (2 * Math.PI);
    s.ymean += (light - s.ymean) * k / 8;
    s.y += k * (ROLL_MAX * roll - s.yrate - 2 * z * w * f);
    s.yrate = clamp(s.yrate + k * w * w * f, -ROLL_RATE_MAX, ROLL_RATE_MAX);
    s.y -= Math.floor(s.y + 0.5);
}

function average(a, from, to) {
    let sum = 0;
    for (let i = from; i < to; i++) sum += a[i];
    return sum / (to - from);
}

// c: grip, damping, pull, detune (already through detuning()), roll.  edge, low: brightness per row, right eighth and whole row
function lockstep(s, c, edge, low, out, k) {
    const n = out.length, z = zeta(c.damping), bottom = average(low, n - Math.floor(n / 8), n);
    if (s.mean < 0) { s.mean = average(edge, 0, n); s.ymean = bottom; }
    lockrows(s, edge, out, n, k, 2.5e-4 * Math.pow(12, c.grip), z, c.pull, c.detune);
    lockframe(s, bottom, k, c.grip, z, c.pull, c.roll);
}

// One plane of the readback (w x h texels, 4 planes) into n rows, averaged across.  Anything not a number counts as black.
function unpack(V, w, h, plane, to, n) {
    const floor = Math.floor;
    for (let i = 0; i < n; i++) {
        const row = floor((i + 0.5) * h / n) * w;
        let sum = 0;
        for (let j = 0; j < w; j++) sum += V[(row + j) * 4 + plane];
        sum /= w;
        to[i] = sum > 0 ? (sum < 1 ? sum : 1) : 0;
    }
}

// ---- Max side ----

const c = { grip: 0.5, damping: 0.5, pull: 0.3, detune: 0, roll: 0 };
const lock = newlock(), edge = new Float64Array(ROWS), low = new Float64Array(ROWS), shifts = new Float32Array(ROWS);
let strip = null, raw = null, seen = 0;             // seen: 1 = the first readback has arrived, 2 = and was used
let last = 0, frame = 1 / 60;                       // seconds; frame is smoothed, since the clock counts whole milliseconds
let clocked = 0, spent = 0, frames = 0, since = 0;

function set(name, v, lo) { v = Number(v); if (isFinite(v)) c[name] = clamp(v, lo, 1); }
function grip(v) { set("grip", v, 0); }
function damping(v) { set("damping", v, 0); }
function pull(v) { set("pull", v, 0); }
function roll(v) { set("roll", v, -1); }
function detune(v) { v = Number(v); if (isFinite(v)) c.detune = detuning(clamp(v, 0, 1)); }

function hit(strength, direction) {
    const size = strength === undefined || strength === "bang" ? 1 : Number(strength), way = Number(direction) < 0 ? -1 : 1;
    if (isFinite(size)) strike(lock, clamp(size, -2, 2) * way);
}

function timing(v) { clocked = v ? 1 : 0; spent = frames = 0; since = Date.now(); }

function jit_matrix(name) {
    const m = new JitterMatrix(name);
    if (m.planecount !== 4 || m.type !== "float32" || typeof m.dim === "number") return;
    const w = m.dim[0], h = m.dim[1];
    if (!raw || raw.length !== w * h * 4) raw = new Float32Array(w * h * 4);
    m.copymatrixtoarray(raw);
    unpack(raw, w, h, 1, edge, ROWS);               // red is plane 1
    unpack(raw, w, h, 2, low, ROWS);
    if (!seen) seen = 1;
}

function bang() {
    const now = Date.now(), dt = (now - last) / 1000;
    last = now;
    if (dt >= 0 && dt < 0.25) frame += (dt - frame) * 0.1;      // after a pause it carries on from where it was
    if (!seen) { edge.fill(0); low.fill(0); lock.mean = lock.ymean = 0; }
    else if (seen === 1) { lock.mean = -1; seen = 2; }          // the first picture sets the averages, so it does not jolt
    lockstep(lock, c, edge, low, shifts, clamp(frame * 30, K_MIN, K_MAX));
    if (!strip) strip = new JitterMatrix(1, "float32", 1, ROWS);
    strip.copyarraytomatrix(shifts);
    outlet(1, -lock.y);
    outlet(0, "jit_matrix", strip.name);
    if (clocked) {
        const end = Date.now();
        spent += end - now;
        frames++;
        if (end - since >= 5000) { outlet(2, "ms", spent / frames); spent = frames = 0; since = end; }
    }
}
