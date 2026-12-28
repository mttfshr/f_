// Growing line (ideas/growing_line.md): one closed curve that lengthens while avoiding itself. Plain functions, no Max calls.
// Limits set before the first run: step <= 4 ms at 2,000 points; no self-crossing and no blow-up over thousands of steps.
"use strict";
const W0 = 1280, H0 = 720;

function make(o) {
    const W = o.W || W0, H = o.H || H0;
    const cap = o.cap || 6000, g = { X: new Float32Array(cap), Y: new Float32Array(cap), n: 0, cap, o, press: new Float32Array(cap),
        FX: new Float32Array(cap), FY: new Float32Array(cap), TX: new Float32Array(cap), TY: new Float32Array(cap) };
    let s = o.seed || 1;
    g.rand = () => { s = (s * 1664525 + 1013904223) >>> 0; return s / 4294967296; };
    g.cw = Math.ceil(W / o.R); g.ch = Math.ceil(H / o.R);
    g.start = new Int32Array(g.cw * g.ch + 1); g.item = new Int32Array(cap); g.cell = new Int32Array(cap);
    const r0 = o.r0 || 60, m = Math.max(8, Math.round(2 * Math.PI * r0 / o.L));
    for (let i = 0; i < m; i++) {
        const t = 2 * Math.PI * i / m, q = r0 * (1 + 0.04 * (g.rand() - 0.5));
        g.X[i] = W / 2 + q * Math.cos(t); g.Y[i] = H / 2 + q * Math.sin(t);
    }
    g.n = m; g.time = 0;
    return g;
}

// o: R = reach of the push between strands, L = resting link length, stiff 0..1, push, rate = chance a link splits per step,
//    full = pressure at which growth stops, curl = growth favors bends, map(x, y) = growth 0..1 from a picture
function step(g) {
    const Math = globalThis.Math;       // locals: script globals read in these loops cost 12 times the step in Max
    const { X, Y, FX, FY, TX, TY, start, item, cell, press, cw, ch, o } = g, n = g.n, R = o.R, R2 = R * R, L = o.L;
    const W = o.W || 1280, H = o.H || 720;
    if (o.drift) o.drift(g);                                                 // sets g.vx, g.vy (px per step)
    const vx = g.vx || 0, vy = g.vy || 0;
    start.fill(0);
    for (let i = 0; i < n; i++) {
        const cx = Math.min(cw - 1, Math.max(0, (X[i] / R) | 0)), cy = Math.min(ch - 1, Math.max(0, (Y[i] / R) | 0));
        cell[i] = cy * cw + cx; start[cell[i] + 1]++;
    }
    for (let c = 0; c < cw * ch; c++) start[c + 1] += start[c];
    for (let i = n - 1; i >= 0; i--) item[--start[cell[i] + 1]] = i;          // start[c + 1] becomes the first item of c
    const lim = 0.25 * L;
    for (let i = 0; i < n; i++) {
        const x = X[i], y = Y[i], a = i ? i - 1 : n - 1, b = i < n - 1 ? i + 1 : 0, c = cell[i], cx = c % cw, cy = (c / cw) | 0;
        let fx = 0, fy = 0, p = 0;
        for (let gy = cy > 0 ? cy - 1 : 0; gy <= cy + 1 && gy < ch; gy++) for (let gx = cx > 0 ? cx - 1 : 0; gx <= cx + 1 && gx < cw; gx++) {
            const q = gy * cw + gx, e = q + 2 <= cw * ch ? start[q + 2] : n;
            for (let k = start[q + 1]; k < e; k++) {
                const j = item[k];
                if (j === i || j === a || j === b) continue;
                const dx = x - X[j], dy = y - Y[j], d2 = dx * dx + dy * dy;
                if (d2 >= R2 || d2 < 1e-12) continue;
                const d = Math.sqrt(d2), w = 1 - d / R;
                fx += dx / d * w; fy += dy / d * w; p += w;
            }
        }
        press[i] = p;
        { const s = o.push * L / (1 + 0.5 * p); fx *= s; fy *= s; }                // softened when crowded, so the step cannot overshoot
        fx += o.stiff * ((X[a] + X[b]) / 2 - x); fy += o.stiff * ((Y[a] + Y[b]) / 2 - y);
        for (let s = 0; s < 2; s++) {                                         // links pull back when stretched past L
            const j = s ? b : a, dx = X[j] - x, dy = Y[j] - y, d = Math.sqrt(dx * dx + dy * dy) || 1, t = 0.3 * (d - L) / d;
            fx += dx * t; fy += dy * t;
        }
        const m = R / 2;                                                      // the frame edge
        if (x < m) fx += 0.3 * (m - x); if (x > W - m) fx -= 0.3 * (x - W + m);
        if (y < m) fy += 0.3 * (m - y); if (y > H - m) fy -= 0.3 * (y - H + m);
        fx += vx; fy += vy;                                                   // drift, inside the speed limit
        const f = Math.sqrt(fx * fx + fy * fy), k = f > lim ? lim / f : 1;
        FX[i] = fx * k; FY[i] = fy * k;
    }
    const e = R / 4;                                                          // hard frame edge
    let move = 0;
    for (let i = 0; i < n; i++) { const nx = Math.min(W - e, Math.max(e, X[i] + FX[i])), ny = Math.min(H - e, Math.max(e, Y[i] + FY[i])); const q = (nx - X[i]) * (nx - X[i]) + (ny - Y[i]) * (ny - Y[i]); if (q > move) move = q; X[i] = nx; Y[i] = ny; }
    g.move = Math.sqrt(move);
    let lit = 0;
    let m = 0, left = n, cut = false;
    for (let i = 0; i < n; i++) {
        const b = i < n - 1 ? i + 1 : 0, a = i ? i - 1 : n - 1, dx = X[b] - X[i], dy = Y[b] - Y[i], d = Math.sqrt(dx * dx + dy * dy);
        const light = o.map ? o.map(X[i], Y[i], g.time) : 1;
        if (light > 0.5) lit++;
        if (o.shrink && !cut && left > 40 && g.rand() < o.shrink * Math.max(0, 1 - 2 * light)) {      // dark: drop the point, unless
            const ex = X[b] - X[a], ey = Y[b] - Y[a];                                              // that leaves a long link
            if (ex * ex + ey * ey < 5 * L * L) { cut = true; left--; continue; }
        }
        cut = false;                                                                               // never two in a row
        TX[m] = X[i]; TY[m++] = Y[i];
        let r = o.rate * Math.max(0, 1 - press[i] / o.full);
        if (o.curl) { const ux = X[i] - X[a], uy = Y[i] - Y[a], cr = Math.abs(ux * dy - uy * dx) / (L * L); r *= Math.min(3, 0.1 + o.curl * cr); }
        r *= o.shrink ? Math.max(0, 2 * light - 1) : light;
        if (m + n - i < g.cap && (d > 2.2 * L || (d > 1.6 * L && press[i] < o.full && (!o.shrink || light > 0.5)) || (d > 0.7 * L && g.rand() < r))) { TX[m] = X[i] + dx / 2; TY[m++] = Y[i] + dy / 2; }
    }
    X.set(TX.subarray(0, m)); Y.set(TY.subarray(0, m));
    g.fLit = lit / n; g.n = m; g.time++;
}

function crossings(g) {                                                       // exact count over all pairs of links that come near
    const { X, Y, n } = g, C = 40, cw = Math.ceil(W / C) + 2, B = new Map(); let hit = 0;
    const o = (ax, ay, bx, by, cx, cy) => (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
    for (let i = 0; i < n; i++) {
        const j = (i + 1) % n, k = Math.floor(Math.max(0, X[i]) / C) + cw * Math.floor(Math.max(0, Y[i]) / C);
        for (const q of [0, 1, -1, cw, -cw, cw + 1, cw - 1, -cw + 1, -cw - 1]) for (const e of B.get(k + q) || []) {
            const f = (e + 1) % n; if (e === j || f === i || e === i) continue;
            if (o(X[i], Y[i], X[j], Y[j], X[e], Y[e]) * o(X[i], Y[i], X[j], Y[j], X[f], Y[f]) < 0 && o(X[e], Y[e], X[f], Y[f], X[i], Y[i]) * o(X[e], Y[e], X[f], Y[f], X[j], Y[j]) < 0) hit++;
        }
        if (!B.has(k)) B.set(k, []); B.get(k).push(i);
    }
    return hit;
}
const blob = (x, y) => Math.min(1, Math.exp(-((x - 400) ** 2 + (y - 300) ** 2) / 26000) + Math.exp(-((x - 900) ** 2 + (y - 430) ** 2) / 34000));
const BASE = { R: 30, L: 9, stiff: 0.3, push: 0.25, rate: 0.01, full: 4 };
const SETS = { even: {}, stiff: { stiff: 1.0 }, loose: { stiff: 0.1 }, bends: { curl: 4 }, picture: { map: blob, rate: 0.02 }, fine: { R: 18, L: 6 }, fast: { rate: 0.05 } };

if (typeof module !== "undefined" && require.main === module) {
    const fs = require("fs"), [name, mode] = process.argv.slice(2), o = { ...BASE, ...SETS[name] };
    if (mode === "time") {
        for (const goal of [1000, 2000, 4000]) {                              // cap the count, let it settle, then time it
            const g = make({ ...o, cap: goal, seed: 3 }); let k = 0;
            while (g.n < goal - 5 && k++ < 6000) step(g);
            const v = []; for (let i = 0; i < 400; i++) { const t = process.hrtime.bigint(); step(g); v.push(Number(process.hrtime.bigint() - t) / 1e6); }
            v.sort((a, b) => a - b); console.log(`${name} ${g.n} points: median ${v[200].toFixed(2)} ms, slowest 1% ${v[396].toFixed(2)} ms`);
        }
    } else {
        { const e = make(o); e.n = 40; for (let i = 0; i < 40; i++) { const t = 2 * Math.PI * (i + 0.3) / 40; e.X[i] = 600 + 60 * Math.sin(t); e.Y[i] = 300 + 60 * Math.sin(2 * t); } if (crossings(e) !== 1) throw "the crossing counter missed a figure eight"; }
        const snaps = {}; let worst = 0, first = -1, bad = 0, moved = 0, links = 0;
        for (let seed = 1; seed <= 3; seed++) {
            const g = make({ ...o, seed });
            for (let i = 1; i <= 4000; i++) {
                step(g);
                if (i % 50 === 0) { const c = crossings(g); if (c && first < 0) first = i; worst = Math.max(worst, c); for (let k = 0; k < g.n; k++) if (!(g.X[k] > -5 && g.X[k] < W + 5 && g.Y[k] > -5 && g.Y[k] < H + 5)) bad++; }
                if (seed === 1 && [150, 300, 600, 1200, 4000].includes(i)) snaps[i] = [Array.from(g.X.subarray(0, g.n)), Array.from(g.Y.subarray(0, g.n))];
            }
            links = 0; for (let k = 0; k < g.n; k++) { const b = (k + 1) % g.n; if (Math.hypot(g.X[b] - g.X[k], g.Y[b] - g.Y[k]) > 2 * o.L) links++; }
            moved = 0; for (let k = 0; k < g.n; k++) moved += Math.hypot(g.FX[k], g.FY[k]) / g.n;
        }
        fs.writeFileSync(`${__dirname}/grow_${name}.json`, JSON.stringify(snaps));
        console.log(`${name}: points at 150/300/600/1200/4000 = ${Object.values(snaps).map(s => s[0].length).join(" ")}; stretched links at the end ${links}; most crossings ${worst}${first >= 0 ? " (first at step " + first + ")" : ""}; outside ${bad}; still moving ${moved.toFixed(3)} px/step`);
    }
}
if (typeof module !== "undefined") module.exports = { make, step, crossings, BASE, SETS };
