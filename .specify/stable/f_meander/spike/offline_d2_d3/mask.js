// Test B: inside-mask methods on exported lines at 1280 x 720. node mask.js   (b_results.json, b_dump/*.bin)
"use strict";
const fs = require("fs"), W = 1280, H = 720, N = W * H;
const RT = 64, PAD = 1; let FAN = +process.env.FAN || 12;          // tent radius of the nearest-segment methods (px), as lz_lines.js otherwise

// GPU-like triangle rasterizer: float32 NDC vertices, 1/256 px snapping, top-left rule, one sample at the pixel center
const snap = (v, size) => Math.round((Math.fround(v * 2 / size - 1) + 1) * size / 2 * 256);
function tri(x0, y0, x1, y1, x2, y2, put) {
    let X0 = snap(x0, W), Y0 = snap(y0, H), X1 = snap(x1, W), Y1 = snap(y1, H), X2 = snap(x2, W), Y2 = snap(y2, H), sw = false;
    let area = (X1 - X0) * (Y2 - Y0) - (Y1 - Y0) * (X2 - X0);
    if (!area) return;
    if (area < 0) { let t = X1; X1 = X2; X2 = t; t = Y1; Y1 = Y2; Y2 = t; area = -area; sw = true; }
    const ax = [X0, X1, X2], ay = [Y0, Y1, Y2], A = [], B = [], C = [];
    for (let e = 0; e < 3; e++) {
        const i = (e + 1) % 3, j = (e + 2) % 3, dx = ax[j] - ax[i], dy = ay[j] - ay[i];
        A.push(-dy * 256); B.push(dx * 256);
        C.push(dx * (128 - ay[i]) - dy * (128 - ax[i]) - ((dy < 0 || (dy === 0 && dx > 0)) ? 0 : 1));   // inside when >= 0
    }
    const lx = Math.max(0, Math.floor(Math.min(X0, X1, X2) / 256 - 0.5)), hx = Math.min(W - 1, Math.ceil(Math.max(X0, X1, X2) / 256 - 0.5));
    const ly = Math.max(0, Math.floor(Math.min(Y0, Y1, Y2) / 256 - 0.5)), hy = Math.min(H - 1, Math.ceil(Math.max(Y0, Y1, Y2) / 256 - 0.5));
    for (let y = ly; y <= hy; y++) {
        let a = A[0] * lx + B[0] * y + C[0], b = A[1] * lx + B[1] * y + C[1], c = A[2] * lx + B[2] * y + C[2];
        for (let x = lx; x <= hx; x++, a += A[0], b += A[1], c += A[2])
            if (a >= 0 && b >= 0 && c >= 0) put(y * W + x, a / area / 1, b / area, c / area, sw);
    }
}
function reference(X, Y, m) {                                   // exact even-odd at pixel centers, double precision
    const n = X.length; m.fill(0);
    const rows = Array.from({ length: H }, () => []);
    for (let i = 0; i < n; i++) {
        const j = (i + 1) % n, y0 = Y[i], y1 = Y[j]; if (y0 === y1) continue;
        for (let y = Math.max(0, Math.ceil(Math.min(y0, y1) - 0.5)); y < H && y + 0.5 < Math.max(y0, y1); y++) rows[y].push(X[i] + (y + 0.5 - y0) / (y1 - y0) * (X[j] - X[i]));
    }
    for (let y = 0; y < H; y++) { const r = rows[y].sort((a, b) => a - b); for (let k = 0; k + 1 < r.length; k += 2) for (let x = Math.max(0, Math.ceil(r[k] - 0.5)); x < W && x + 0.5 < r[k + 1]; x++) m[y * W + x] = 1; }
}
function nearLine(X, Y, m) {                                    // 1 where the center line is within 1 px
    const n = X.length; m.fill(0);
    for (let i = 0; i < n; i++) {
        const j = (i + 1) % n, ax = X[i], ay = Y[i], dx = X[j] - ax, dy = Y[j] - ay, L = dx * dx + dy * dy || 1e-12;
        for (let y = Math.max(0, Math.floor(Math.min(ay, Y[j]) - 2)); y < Math.min(H, Math.max(ay, Y[j]) + 2); y++)
            for (let x = Math.max(0, Math.floor(Math.min(ax, X[j]) - 2)); x < Math.min(W, Math.max(ax, X[j]) + 2); x++) {
                const t = Math.max(0, Math.min(1, ((x + .5 - ax) * dx + (y + .5 - ay) * dy) / L)), ex = x + .5 - ax - t * dx, ey = y + .5 - ay - t * dy;
                if (ex * ex + ey * ey <= 1) m[y * W + x] = 1;
            }
    }
}
// Fan: one triangle (anchor, p_i, p_i+1) per link, additive blending, positive ones into one channel and negative into another
const up = new Float32Array(N), down = new Float32Array(N); let fragments = 0;
function fan(X, Y, cx, cy, m) {
    const n = X.length; up.fill(0); down.fill(0);
    for (let i = 0; i < n; i++) { const j = (i + 1) % n; tri(cx, cy, X[i], Y[i], X[j], Y[j], (p, a, b, c, sw) => { (sw ? down : up)[p] = Math.fround((sw ? down : up)[p] + 1); fragments++; }); }
    for (let p = 0; p < N; p++) m[p] = (up[p] + down[p]) % 2;
}
// Which side is inside: the sign of the polygon's area (the CPU has it)
function orient(X, Y) { let s = 0; for (let i = 0, n = X.length; i < n; i++) { const j = (i + 1) % n; s += X[i] * Y[j] - X[j] * Y[i]; } return Math.sign(s); }
// Nearest segment per pixel within RT, ideal distances; ties go to the first drawn (a strict depth test)
const D = new Float64Array(N), K = new Int32Array(N), U = new Float32Array(N);
function nearest(X, Y) {
    const n = X.length; D.fill(RT * RT); K.fill(-1);
    for (let i = 0; i < n; i++) {
        const j = (i + 1) % n, ax = X[i], ay = Y[i], dx = X[j] - ax, dy = Y[j] - ay, L = dx * dx + dy * dy || 1e-12;
        for (let y = Math.max(0, Math.floor(Math.min(ay, Y[j]) - RT)); y < Math.min(H, Math.max(ay, Y[j]) + RT); y++)
            for (let x = Math.max(0, Math.floor(Math.min(ax, X[j]) - RT)); x < Math.min(W, Math.max(ax, X[j]) + RT); x++) {
                let t = ((x + .5 - ax) * dx + (y + .5 - ay) * dy) / L; t = t < 0 ? 0 : t > 1 ? 1 : t;
                const ex = x + .5 - ax - t * dx, ey = y + .5 - ay - t * dy, d = ex * ex + ey * ey, p = y * W + x;
                if (d < D[p]) { D[p] = d; K[p] = i; U[p] = t; }
            }
    }
}
function side(X, Y, m, vertexRule) {
    const n = X.length, s = orient(X, Y);
    for (let p = 0; p < N; p++) {
        const i = K[p]; if (i < 0) { m[p] = 0; continue; }
        const j = (i + 1) % n, x = p % W + .5, y = Math.floor(p / W) + .5, t = U[p];
        let v = (X[j] - X[i]) * (y - Y[i]) - (Y[j] - Y[i]) * (x - X[i]);
        if (vertexRule && (t <= 0 || t >= 1)) {                  // nearest point is a shared vertex: angle-weighted normal
            const c = t <= 0 ? i : j, a = (c + n - 1) % n, b = (c + 1) % n;
            const ux = X[c] - X[a], uy = Y[c] - Y[a], wx = X[b] - X[c], wy = Y[b] - Y[c], lu = Math.hypot(ux, uy) || 1, lw = Math.hypot(wx, wy) || 1;
            const nx = -uy / lu - wy / lw, ny = ux / lu + wx / lw;
            v = nx * (x - X[c]) + ny * (y - Y[c]);
        }
        m[p] = v * s > 0 ? 1 : 0;
    }
}
// The same idea as a mesh: tent slopes and end cones colored inside or outside by the CPU, nearest kept by the depth test
const Z = new Float32Array(N);
function tents(X, Y, m) {
    const n = X.length, s = orient(X, Y), R = RT, Q = R / Math.cos(Math.PI / (2 * FAN)), za = 0.5, edge = za * (1 - R / Q);
    Z.fill(-9); m.fill(0);
    const draw = (x0, y0, z0, x1, y1, z1, x2, y2, z2, col) => tri(x0, y0, x1, y1, x2, y2, (p, a, b, c, sw) => {
        const z = Math.fround(a * z0 + (sw ? c : b) * z1 + (sw ? b : c) * z2);
        if (z > Z[p]) { Z[p] = z; m[p] = col; fragments++; } });
    for (let i = 0; i < n; i++) {
        const j = (i + 1) % n, ax = X[i], ay = Y[i], bx = X[j], by = Y[j], L = Math.hypot(bx - ax, by - ay) || 1, ux = (bx - ax) / L, uy = (by - ay) / L, nx = -uy, ny = ux;
        for (let sd = -1; sd <= 1; sd += 2) {
            const ox = nx * R * sd, oy = ny * R * sd, col = sd * s > 0 ? 1 : 0;
            draw(ax, ay, za, bx, by, za, ax + ox, ay + oy, edge, col); draw(ax + ox, ay + oy, edge, bx, by, za, bx + ox, by + oy, edge, col);
        }
        for (let e = 0; e < 2; e++) {
            const c = e ? j : i, x = X[c], y = Y[c], f = e ? 1 : -1, a = (c + n - 1) % n, b = (c + 1) % n;
            const turn = (x - X[a]) * (Y[b] - y) - (y - Y[a]) * (X[b] - x), col = turn * s < 0 ? 1 : 0;       // the convex side of the bend
            for (let k = 0; k < FAN; k++) {
                const P = q => [x + nx * Q * Math.cos(Math.PI * q / FAN) + ux * f * Q * Math.sin(Math.PI * q / FAN), y + ny * Q * Math.cos(Math.PI * q / FAN) + uy * f * Q * Math.sin(Math.PI * q / FAN)];
                const p0 = P(k), p1 = P(k + 1);
                draw(x, y, za, p0[0], p0[1], 0, p1[0], p1[1], 0, col);
            }
        }
    }
}
// largest 8-connected region of set pixels, and how many regions exceed 4 px
const stack = new Int32Array(N);
function regions(f) {
    let largest = 0, big = 0;
    for (let p = 0; p < N; p++) {
        if (f[p] !== 1) continue;
        let top = 0, size = 0; stack[top++] = p; f[p] = 2;
        while (top) { const q = stack[--top], x = q % W, y = (q / W) | 0; size++;
            for (let v = Math.max(0, y - 1); v <= Math.min(H - 1, y + 1); v++) for (let u = Math.max(0, x - 1); u <= Math.min(W - 1, x + 1); u++) if (f[v * W + u] === 1) { f[v * W + u] = 2; stack[top++] = v * W + u; } }
        if (size > largest) largest = size; if (size > 4) big++;
    }
    return [largest, big];
}
const ALL = {
    "fan, anchor at frame center": (X, Y, m) => fan(X, Y, W / 2, H / 2, m),
    "fan, anchor at line centroid": (X, Y, m) => fan(X, Y, X.reduce((a, b) => a + b) / X.length, Y.reduce((a, b) => a + b) / Y.length, m),
    "nearest segment side, naive": (X, Y, m) => side(X, Y, m, false),
    "nearest segment side, vertex rule": (X, Y, m) => side(X, Y, m, true),
    "tent mesh writing the side (FAN 12)": (X, Y, m) => tents(X, Y, m),
};
const METHODS = process.env.FAN ? { ["tent mesh writing the side (FAN " + FAN + ")"]: ALL["tent mesh writing the side (FAN 12)"] } : ALL;
const tag = process.env.FAN ? "_fan" + FAN : "";
const lines = JSON.parse(fs.readFileSync(__dirname + "/b_lines.json")), res = [];
fs.mkdirSync(__dirname + "/b_dump", { recursive: true });
const ref = new Uint8Array(N), prevRef = new Uint8Array(N), near = new Uint8Array(N), prevNear = new Uint8Array(N), bad = new Uint8Array(N), m = new Uint8Array(N);
for (const [goal, frames] of Object.entries(lines)) {
    const r = {}, prev = {}; let deep = 0, far = 0;
    for (const k in METHODS) { r[k] = { goal, method: k, wrong: 0, worstFrame: 0, flipRegion: 0, bigFlips: 0, frags: 0 }; prev[k] = new Uint8Array(N); }
    frames.forEach(([X, Y], f) => {
        reference(X, Y, ref); nearLine(X, Y, near); nearest(X, Y);
        for (let p = 0; p < N; p++) if (ref[p]) { if (D[p] > deep) deep = D[p]; if (K[p] < 0) far++; }
        for (const k in METHODS) {
            fragments = 0; METHODS[k](X, Y, m); const q = r[k]; let w = 0;
            q.frags += fragments / N / frames.length;
            for (let p = 0; p < N; p++) if (m[p] !== ref[p] && !near[p]) w++;
            q.wrong += w; q.worstFrame = Math.max(q.worstFrame, w);
            if (f) { for (let p = 0; p < N; p++) bad[p] = m[p] !== prev[k][p] && ref[p] === prevRef[p] && !near[p] && !prevNear[p] ? 1 : 0; const [a, b] = regions(bad); q.flipRegion = Math.max(q.flipRegion, a); q.bigFlips += b; }
            prev[k].set(m);
            if (f === 59) fs.writeFileSync(`${__dirname}/b_dump/${goal}_${Object.keys(METHODS).indexOf(k)}${tag}.bin`, m);
        }
        if (f === 59) { fs.writeFileSync(`${__dirname}/b_dump/${goal}_ref.bin`, ref); fs.writeFileSync(`${__dirname}/b_dump/${goal}_near.bin`, near); }
        prevRef.set(ref); prevNear.set(near);
    });
    for (const k in METHODS) { res.push(r[k]); console.log(goal, k.padEnd(36), "wrong px (60 frames)", r[k].wrong, "worst frame", r[k].worstFrame, "largest unexplained flip", r[k].flipRegion, "regions > 4 px", r[k].bigFlips, "overdraw", r[k].frags.toFixed(2)); }
    console.log(goal, `deepest inside pixel ${Math.sqrt(deep).toFixed(0)} px (RT ${RT}); inside pixels beyond RT per frame ${(far / 60).toFixed(0)}`);
}
fs.writeFileSync(__dirname + `/b_results${tag}.json`, JSON.stringify(res, null, 1));
