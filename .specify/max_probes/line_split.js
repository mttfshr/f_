// step() of f_meander's spike/grow.js in small functions, one point at a time, with the state kept in the closure. Same arithmetic, same order; check_fix.js compares them.
function makeSplitStep() {
    const Math = globalThis.Math, W = 1280, H = 720; let g = null, X, Y, FX, FY, TX, TY, start, item, cell, press, cw = 0, ch = 0, o = null, n = 0, R = 0, R2 = 0, L = 0, lim = 0, tests = 0, fx = 0, fy = 0, p = 0, m = 0, left = 0, cut = false;
    function place(i) { const cx = Math.min(cw - 1, Math.max(0, (X[i] / R) | 0)), cy = Math.min(ch - 1, Math.max(0, (Y[i] / R) | 0)); cell[i] = cy * cw + cx; start[cell[i] + 1]++; }
    function sort() { start.fill(0); for (let i = 0; i < n; i++) place(i); for (let c = 0; c < cw * ch; c++) start[c + 1] += start[c]; for (let i = n - 1; i >= 0; i--) item[--start[cell[i] + 1]] = i; }
    function bin(q, i, a, b, x, y) {
        const e = q + 2 <= cw * ch ? start[q + 2] : n;
        for (let k = start[q + 1]; k < e; k++) {
            const j = item[k]; tests++; if (j === i || j === a || j === b) continue;
            const dx = x - X[j], dy = y - Y[j], d2 = dx * dx + dy * dy; if (d2 >= R2 || d2 < 1e-12) continue;
            const d = Math.sqrt(d2), w = 1 - d / R; fx += dx / d * w; fy += dy / d * w; p += w;
        }
    }
    function link(j, x, y) { const dx = X[j] - x, dy = Y[j] - y, d = Math.sqrt(dx * dx + dy * dy) || 1, t = 0.3 * (d - L) / d; fx += dx * t; fy += dy * t; }
    function push(i) {
        const x = X[i], y = Y[i], a = i ? i - 1 : n - 1, b = i < n - 1 ? i + 1 : 0, c = cell[i], cx = c % cw, cy = (c / cw) | 0; fx = 0; fy = 0; p = 0;
        for (let gy = cy > 0 ? cy - 1 : 0; gy <= cy + 1 && gy < ch; gy++) for (let gx = cx > 0 ? cx - 1 : 0; gx <= cx + 1 && gx < cw; gx++) bin(gy * cw + gx, i, a, b, x, y);
        press[i] = p; { const s = o.push * L / (1 + 0.5 * p); fx *= s; fy *= s; }
        fx += o.stiff * ((X[a] + X[b]) / 2 - x); fy += o.stiff * ((Y[a] + Y[b]) / 2 - y); link(a, x, y); link(b, x, y);
        const e = R / 2; if (x < e) fx += 0.3 * (e - x); if (x > W - e) fx -= 0.3 * (x - W + e); if (y < e) fy += 0.3 * (e - y); if (y > H - e) fy -= 0.3 * (y - H + e);
        const f = Math.sqrt(fx * fx + fy * fy), k = f > lim ? lim / f : 1; FX[i] = fx * k; FY[i] = fy * k;
    }
    function move(i, e) { X[i] = Math.min(W - e, Math.max(e, X[i] + FX[i])); Y[i] = Math.min(H - e, Math.max(e, Y[i] + FY[i])); }
    function grow(i) {
        const b = i < n - 1 ? i + 1 : 0, a = i ? i - 1 : n - 1, dx = X[b] - X[i], dy = Y[b] - Y[i], d = Math.sqrt(dx * dx + dy * dy), light = o.map(X[i], Y[i], g.time);
        if (o.shrink && !cut && left > 40 && g.rand() < o.shrink * Math.max(0, 1 - 2 * light)) { const ex = X[b] - X[a], ey = Y[b] - Y[a]; if (ex * ex + ey * ey < 5 * L * L) { cut = true; left--; return; } }
        cut = false; TX[m] = X[i]; TY[m++] = Y[i];
        let r = o.rate * Math.max(0, 1 - press[i] / o.full); r *= o.shrink ? Math.max(0, 2 * light - 1) : light;
        if (m + n - i < g.cap && (d > 2.2 * L || (d > 1.6 * L && press[i] < o.full && (!o.shrink || light > 0.5)) || (d > 0.7 * L && g.rand() < r))) { TX[m] = X[i] + dx / 2; TY[m++] = Y[i] + dy / 2; }
    }
    return function (state) {
        g = state; ({ X, Y, FX, FY, TX, TY, start, item, cell, press, cw, ch, o } = g); n = g.n; R = o.R; R2 = R * R; L = o.L; lim = 0.25 * L; tests = 0;
        sort(); for (let i = 0; i < n; i++) push(i); const e = R / 4; for (let i = 0; i < n; i++) move(i, e);
        m = 0; left = n; cut = false; for (let i = 0; i < n; i++) grow(i);
        for (let i = 0; i < m; i++) { X[i] = TX[i]; Y[i] = TY[i]; } g.n = m; g.time++; g.tests = tests;
    };
}
if (typeof module !== "undefined") module.exports = { makeSplitStep };
