// Grow-and-shrink test: grows where the picture is bright, shrinks where it is dark. Limits set before the first run:
// layout change >= 20% every 300 steps, density bright/dark >= 3, no crossings, nothing outside, <= 3000 points, <= 4 ms.
"use strict";
const { make, step, crossings, BASE } = require("./grow.js"), fs = require("fs"), W = 1280, H = 720;
const sm = (a, b, x) => { x = Math.max(0, Math.min(1, (x - a) / (b - a))); return x * x * (3 - 2 * x); };
const disc = (x, y, cx, cy, r) => sm(r + 50, r - 50, Math.hypot(x - cx, y - cy)) || 0;
const soft = (x, y, cx, cy, r) => 1 - sm(r - 50, r + 50, Math.hypot(x - cx, y - cy));
const P = 1800, tau = 2 * Math.PI;                                            // one lap = 30 s at 60 fps
const PICS = {
    orbit: (x, y, t) => Math.max(soft(x, y, 640 + 330 * Math.cos(tau * t / P), 360 + 150 * Math.sin(tau * t / P), 190), soft(x, y, 640 - 330 * Math.cos(tau * t / P), 360 - 150 * Math.sin(tau * t / P), 150)),
    bars: (x, y, t) => 0.5 + 0.5 * Math.max(-1, Math.min(1, 2 * Math.sin(tau * ((x + 0.4 * y) / 700 - t / P)))),
    breath: (x, y, t) => soft(x, y, 640, 360, 220 + 150 * Math.sin(tau * t / P)),
    cut: (x, y, t) => { const k = Math.floor(t / 900) % 3; return soft(x, y, [300, 980, 640][k], [240, 480, 200][k], 200); },
    still: (x, y) => soft(x, y, 640, 360, 260)
};
module.exports = { PICS };
if (require.main !== module) return;
const [name, clip] = process.argv.slice(2), pic = PICS[name], o = { ...BASE, R: 36, L: 12, rate: 0.03, shrink: 0.05, cap: 6000, map: pic };
let least = 1, sum = 0, cnt = 0, cross = 0, out = 0, most = 0, few = 1e9, ratio = 1e9, rsum = 0, slow = [], below = 0;
for (let seed = 1; seed <= 3; seed++) {
    const g = make({ ...o, seed }), frames = []; let prev = null;
    for (let i = 1; i <= 12000; i++) {
        const t0 = process.hrtime.bigint(); step(g); slow.push(Number(process.hrtime.bigint() - t0) / 1e6);
        if (seed === 1 && i <= 5400 && i % 12 === 0) frames.push([i, Array.from(g.X.subarray(0, g.n), Math.round), Array.from(g.Y.subarray(0, g.n), Math.round)]);
        if (i % 50 === 0) { cross += crossings(g); for (let k = 0; k < g.n; k++) if (!(g.X[k] >= 0 && g.X[k] <= W && g.Y[k] >= 0 && g.Y[k] <= H)) out++; }
        if (i < 1200) continue;
        most = Math.max(most, g.n); few = Math.min(few, g.n);
        if (i % 300) continue;
        const now = new Set(); let lit = 0;
        for (let k = 0; k < g.n; k++) { now.add((g.X[k] >> 4) + 100 * (g.Y[k] >> 4)); if (pic(g.X[k], g.Y[k], i) > 0.5) lit++; }
        let area = 0; for (let y = 8; y < H; y += 16) for (let x = 8; x < W; x += 16) if (pic(x, y, i) > 0.5) area++;
        const dens = (lit / area) / (Math.max(1, g.n - lit) / (80 * 45 - area)); ratio = Math.min(ratio, dens); rsum += dens;
        if (prev) { let same = 0; for (const c of now) if (prev.has(c)) same++; const ch = 1 - same / (now.size + prev.size - same); least = Math.min(least, ch); sum += ch; if (ch < 0.2) below++; cnt++; }
        prev = now;
    }
    if (seed === 1) fs.writeFileSync(`${__dirname}/breathe_${name}.json`, JSON.stringify(frames));
}
slow.sort((a, b) => a - b);
const med = slow[slow.length >> 1], ok = least >= 0.2 && ratio >= 3 && !cross && !out && most <= 3000 && med <= 4;
console.log(`${ok ? "PASS" : "fail"} ${name}: change per 300 steps least ${(100 * least).toFixed(0)}% mean ${(100 * sum / cnt).toFixed(0)}% (${below}/${cnt} under 20%); bright/dark density least ${ratio.toFixed(1)} mean ${(rsum / (cnt + 3)).toFixed(1)}; crossings ${cross}; outside ${out}; points ${few} to ${most}; median ${med.toFixed(2)} ms`);
