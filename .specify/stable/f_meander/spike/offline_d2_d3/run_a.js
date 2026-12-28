// One run of test A: node run_a.js '<json>'  {pic, steps, seed, W, H, hold, drift: {..}|null, check, frames: [..], every, out}
"use strict";
const L = require("./lib.js"), fs = require("fs");
function run(a) {
    const W = a.W || 1280, H = a.H || 720, hold = a.hold || 900, pic = L.pictures(W, H, hold)[a.pic], rb = L.reader(W, H, pic);
    const o = { ...L.GROW, W, H, map: rb.map, seed: a.seed || 1, drift: a.drift ? L.drifter(rb, a.drift) : null };
    const g = L.make(o), r = { pic: a.pic, seed: o.seed, hold, W, H, drift: !!a.drift, crossings: 0, outside: 0, move: 0, dv: 0, vmax: 0, few: 1e9, most: 0, driftSteps: 0, ok: [], samples: [], frames: {}, speed: 0 };
    let px = 0, py = 0, sp = 0, spn = 0; const dark = [], hash = [];
    for (let t = 0; t < a.steps; t++) {
        rb.read(t);
        const vx = g.vx || 0, vy = g.vy || 0;
        L.step(g);
        const s = Math.hypot(g.vx || 0, g.vy || 0), full = a.drift ? (a.drift.speed || 0.1) * H / 60 : 1;
        r.dv = Math.max(r.dv, Math.hypot((g.vx || 0) - vx, (g.vy || 0) - vy) / full); r.vmax = Math.max(r.vmax, s);
        r.move = Math.max(r.move, g.move); if (s > 0.01) r.driftSteps++; if (s > 0.01 && g.fLit === 0) r.moveDark = Math.max(r.moveDark || 0, g.move); if (a.probe && a.probe.includes(t)) (r.probes = r.probes || []).push([t, +(g.vx || 0).toFixed(2), +(g.vy || 0).toFixed(2), +g.fLit.toFixed(2), g.n]);
        let cx = 0, cy = 0; for (let k = 0; k < g.n; k++) { const x = g.X[k], y = g.Y[k]; if (!(x >= 0 && x <= W && y >= 0 && y <= H)) r.outside++; cx += x; cy += y; }
        cx /= g.n; cy /= g.n;
        if (s > 0.9 * full && a.drift) { sp += Math.hypot(cx - px, cy - py); spn++; }
        px = cx; py = cy;
        if (a.check !== false) r.crossings += L.cross(g, W, H);
        r.few = Math.min(r.few, g.n); r.most = Math.max(r.most, g.n);
        if (a.pic === "dark" && t >= 3200 && t < 4200) { let m = 0; for (let k = 0; k < g.n; k++) m += Math.hypot(g.X[k] - cx, g.Y[k] - cy); dark.push([g.n, m / g.n, cx, cy]); }
        if (t % 60 === 59) { const q = L.ratio(g, pic, t, W, H); r.samples.push([t + 1, g.n, +q.toFixed(2), +g.fLit.toFixed(2)]); }
        if (a.frames && a.frames.includes(t + 1)) r.frames[t + 1] = [Array.from(g.X.subarray(0, g.n), v => +v.toFixed(1)), Array.from(g.Y.subarray(0, g.n), v => +v.toFixed(1))];
    }
    r.speed = spn ? sp / spn * 60 / H : 0;
    if (dark.length) { const col = i => dark.map(d => d[i]); const range = i => Math.max(...col(i)) - Math.min(...col(i)); r.dark = { n: [Math.min(...col(0)), Math.max(...col(0))], radius: +dark[0][1].toFixed(1), radiusVar: range(1) / dark[0][1], center: Math.hypot(range(2), range(3)) }; }
    r.end = [Array.from(g.X.subarray(0, g.n)), Array.from(g.Y.subarray(0, g.n))];
    return r;
}
// "regrown": ratio >= 3 with at least 200 points; first such step in [from, to)
const regrown = (r, from, to) => { const s = r.samples.find(q => q[0] > from && q[0] <= to && q[2] >= 3 && q[1] >= 200); return s ? s[0] - from : -1; };
module.exports = { run, regrown };
if (require.main === module) {
    const a = JSON.parse(process.argv[2]), r = run(a);
    if (a.out) fs.writeFileSync(a.out, JSON.stringify(r));
    const hold = r.hold, jumps = [];
    if (r.pic === "cut") for (let k = 1; (k + 1) * hold <= a.steps; k++) jumps.push(regrown(r, k * hold, (k + 1) * hold));
    const laps = [];
    if (r.pic === "bars") for (let s = 1200; s + 1800 <= a.steps; s += 1800) laps.push(regrown(r, s, s + 1800));
    console.log(`${r.pic} ${r.W}x${r.H} seed ${r.seed} hold ${hold} drift ${a.drift ? a.drift.mode || "near" : "off"}: cross ${r.crossings} outside ${r.outside} move ${r.move.toFixed(3)} dv ${(100 * r.dv).toFixed(1)}% vmax ${r.vmax.toFixed(2)} speed ${r.speed.toFixed(3)} fh/s points ${r.few}..${r.most} drifting ${r.driftSteps}`
        + (jumps.length ? ` | regrown after jumps (steps): ${jumps.join(" ")}` : "") + (laps.length ? ` | laps: ${laps.join(" ")}` : "") + (r.pic === "dark" ? ` | dark ${JSON.stringify(r.dark)} back ${regrown(r, 4200, 7800)}` : ""));
}
