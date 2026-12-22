// Pictures, readback, drift and checks for test A. The growth step is grow_d.js (the spike's grow.js with a drift term).
"use strict";
const { make, step, crossings, BASE } = require("./grow_d.js");
const tau = 2 * Math.PI;
const sm = (a, b, x) => { x = Math.max(0, Math.min(1, (x - a) / (b - a))); return x * x * (3 - 2 * x); };
const soft = (x, y, cx, cy, r) => 1 - sm(r - 50, r + 50, Math.hypot(x - cx, y - cy));
// pictures: (W, H) => (x, y, t) => brightness. 1280 x 720 versions are those of breathe.js.
function pictures(W, H, hold = 900) {
    const sx = W / 1280, sy = H / 720, P = 1800;
    return {
        orbit: (x, y, t) => Math.max(soft(x, y, 640 + 330 * Math.cos(tau * t / P), 360 + 150 * Math.sin(tau * t / P), 190), soft(x, y, 640 - 330 * Math.cos(tau * t / P), 360 - 150 * Math.sin(tau * t / P), 150)),
        bars: (x, y, t) => 0.5 + 0.5 * Math.max(-1, Math.min(1, 2 * Math.sin(tau * ((x + 0.4 * y) / 700 - t / P)))),
        breath: (x, y, t) => soft(x, y, 640, 360, 220 + 150 * Math.sin(tau * t / P)),
        cut: (x, y, t) => { const k = Math.floor(t / hold) % 3; return soft(x, y, [300, 980, 640][k] * sx, [240, 480, 200][k] * sy, 200); },
        still: (x, y) => soft(x, y, 640, 360, 260),
        // light A, then jumps before the ring can arrive (A5)
        turn: (x, y, t) => t < 250 ? soft(x, y, 150, 140, 130) : t < 500 ? soft(x, y, 1130, 140, 130) : t < 750 ? soft(x, y, 640, 610, 130) : soft(x, y, 160, 560, 130),
        // light, 3,000 dark steps, light elsewhere (A6)
        dark: (x, y, t) => t < 1200 ? soft(x, y, 350, 250, 200) : t < 4200 ? 0 : soft(x, y, 980, 500, 200)
    };
}
// the 64 x 36 readback (4 x 4 samples per cell, as codebox_pic.gen) and gl_max_side.js's sampler
function reader(W, H, pic, level = 0.5) {
    const fw = W >= H ? 64 : 36, fh = W >= H ? 36 : 64, field = new Float32Array(fw * fh), cw = W / fw, ch = H / fh;
    const read = t => { for (let j = 0; j < fh; j++) for (let i = 0; i < fw; i++) { let v = 0; for (let b = 0; b < 4; b++) for (let a = 0; a < 4; a++) v += pic((i + (a + .5) / 4) * cw, (j + (b + .5) / 4) * ch, t); field[j * fw + i] = v / 16; } };
    const sx = fw / W, sy = fh / H;
    const map = (x, y) => {
        let fx = x * sx - 0.5, fy = y * sy - 0.5;
        fx = fx < 0 ? 0 : fx > fw - 1.001 ? fw - 1.001 : fx; fy = fy < 0 ? 0 : fy > fh - 1.001 ? fh - 1.001 : fy;
        const i = fx | 0, j = fy | 0, a = fx - i, b = fy - j, k = j * fw + i;
        const v = 0.5 + 2 * ((field[k] * (1 - a) + field[k + 1] * a) * (1 - b) + (field[k + fw] * (1 - a) + field[k + fw + 1] * a) * b - level);
        return v < 0 ? 0 : v > 1 ? 1 : v;
    };
    return { field, fw, fh, W, H, level, read, map };
}
// Drift of a starved ring. mode: "mean" (brightness-weighted center of all lit cells), "near" (nearest lit cell),
// "soft" (lit cells weighted by 1 / distance^4). speed = frame heights per second at 60 steps per second.
function drifter(rb, c) {
    const C = { mode: "near", speed: 0.1, ease: 0.03, fLo: 0.1, fHi: 0.2, nLo: 80, nHi: 160, ...c };
    return function drift(g) {
        const Math = globalThis.Math, { field, fw, fh, W, H, level } = rb, { X, Y, n } = g;
        let w = Math.max(0, Math.min(1, (C.fHi - (g.fLit === undefined ? 1 : g.fLit)) / (C.fHi - C.fLo))) * Math.max(0, Math.min(1, (C.nHi - n) / (C.nHi - C.nLo)));
        let tx = 0, ty = 0;
        if (w > 0) {
            let cx = 0, cy = 0; for (let i = 0; i < n; i++) { cx += X[i]; cy += Y[i]; } cx /= n; cy /= n;
            const cw = W / fw, ch = H / fh, mode = C.mode; let sx = 0, sy = 0, sw = 0, best = 1e18;
            // "room": nearest cell whose 5 x 5 neighborhood is bright on average (space for the ring), else nearest lit cell
            let best2 = 1e18, rx = 0, ry = 0;
            for (let j = 0; j < fh; j++) for (let i = 0; i < fw; i++) {
                const v = field[j * fw + i] - level; if (v <= 0) continue;
                const px = (i + 0.5) * cw, py = (j + 0.5) * ch, d2 = (px - cx) * (px - cx) + (py - cy) * (py - cy);
                if (mode === "near" || mode === "room") {
                    if (d2 < best) { best = d2; sx = px; sy = py; sw = 1; }
                    if (mode === "room" && d2 < best2) {
                        let m = 0; for (let b = -2; b <= 2; b++) for (let a = -2; a <= 2; a++) m += field[Math.max(0, Math.min(fh - 1, j + b)) * fw + Math.max(0, Math.min(fw - 1, i + a))];
                        if (m / 25 > level) { best2 = d2; rx = px; ry = py; }
                    }
                }
                else { const q = mode === "soft" ? v / ((d2 + 1e4) * (d2 + 1e4)) : v; sx += q * px; sy += q * py; sw += q; }
            }
            if (best2 < 1e18) { sx = rx; sy = ry; sw = 1; }
            if (sw > 0) {
                const dx = sx / sw - cx, dy = sy / sw - cy, d = Math.sqrt(dx * dx + dy * dy);
                if (d > 1) { const s = w * C.speed * H / 60 * Math.min(1, d / 40) / d; tx = dx * s; ty = dy * s; }
            }
        }
        let vx = (g.vx || 0) + C.ease * (tx - (g.vx || 0)), vy = (g.vy || 0) + C.ease * (ty - (g.vy || 0));
        if (!tx && !ty && vx * vx + vy * vy < 1e-4) { vx = 0; vy = 0; }
        g.vx = vx; g.vy = vy;
    };
}
// the same count as grow.js's crossings(), on typed arrays, with a cell that no crossing pair can straddle
let head = new Int32Array(1), next = new Int32Array(8000);
function cross(g, W, H) {
    const Math = globalThis.Math, { X, Y, n } = g; let longest = 0;
    for (let i = 0; i < n; i++) { const j = i < n - 1 ? i + 1 : 0, q = (X[j] - X[i]) ** 2 + (Y[j] - Y[i]) ** 2; if (q > longest) longest = q; }
    const C = Math.max(40, 2 * Math.sqrt(longest) + 1), cw = Math.ceil(W / C) + 3, chh = Math.ceil(H / C) + 3;
    if (head.length < cw * chh) head = new Int32Array(cw * chh);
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
function ratio(g, pic, t, W, H) {
    const { X, Y, n } = g; let lit = 0, area = 0, cells = 0;
    for (let k = 0; k < n; k++) if (pic(X[k], Y[k], t) > 0.5) lit++;
    for (let y = 8; y < H; y += 16) for (let x = 8; x < W; x += 16) { cells++; if (pic(x, y, t) > 0.5) area++; }
    if (!area || area === cells) return 0;
    return (lit / area) / (Math.max(1, n - lit) / (cells - area));
}
const GROW = { ...BASE, R: 36, L: 12, rate: 0.03, shrink: 0.05, cap: 3000 };
module.exports = { make, step, crossings, cross, pictures, reader, drifter, ratio, GROW };
