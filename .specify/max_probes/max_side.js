// ---- Max side: runs every silent probe in order and writes draw_result.txt next to the patch ----
// In:  bang per frame; cap / pic + jit_matrix <name> (readbacks, planes A R G B); run (start again)
// Out: 0 A vertices, 1 A colors, 2 to mesh A, 3 to node A, 4 B vertices, 5 B texture places, 6 B colors, 7 bump texture, 8 big readback on/off, 9 to the picture pix, 10 which capture to read, 11 report
autowatch = 0; inlets = 1; outlets = 12;
const clock = typeof performance !== "undefined" && performance.now ? () => performance.now() : () => Date.now();
const lines = []; let shown = 0;
function say(s) { lines.push(s); outlet(11, shown % 24, "set", s); shown++; save(); }
function save() { try { const f = new File(this_path() + RESULT, "write", "TEXT"); f.eof = 0; lines.forEach(l => f.writeline(l)); f.close(); } catch (e) { outlet(11, 23, "set", "could not save the results: " + e); } }
const me = this; function this_path() { return me.patcher.filepath.replace(/[^\/]*$/, ""); }

const M = {}; function mat(k, planes, n) { if (!M[k] || M[k].dim0 !== n) { if (M[k]) M[k].m.freepeer(); M[k] = { m: new JitterMatrix(planes, "float32", n), dim0: n, a: new Float32Array(planes * n) }; } return M[k]; }
function sendA(n, build) { const v = mat("av", 3, n), c = mat("ac", 4, n); build(v.a, c.a); c.m.copyarraytomatrix(c.a); v.m.copyarraytomatrix(v.a); outlet(1, "jit_matrix", c.m.name); outlet(0, "jit_matrix", v.m.name); }
function sendB(n, build) { const v = mat("bv", 3, n), t = mat("bt", 2, n), c = mat("bc", 4, n); build(v.a, t.a, c.a); t.m.copyarraytomatrix(t.a); c.m.copyarraytomatrix(c.a); v.m.copyarraytomatrix(v.a); outlet(5, "jit_matrix", t.m.name); outlet(6, "jit_matrix", c.m.name); outlet(4, "jit_matrix", v.m.name); }
let cap = null, raw = null, field = null;
function anything(...a) {
    const what = messagename; if (what !== "cap" && what !== "pic") return;
    const m = new JitterMatrix(a[a.length - 1]); if (m.planecount !== 4 || m.type !== "float32") return;
    const k = m.dim[0] * m.dim[1];
    if (what === "cap") { if (m.dim[0] !== W || m.dim[1] !== H) return; if (!cap) cap = new Float32Array(k * 4); m.copymatrixtoarray(cap); return; }
    if (!raw) { raw = new Float32Array(k * 4); field = new Float32Array(k); } if (raw.length !== k * 4) return;
    m.copymatrixtoarray(raw); for (let i = 0; i < k; i++) field[i] = raw[i * 4 + 1];
}
const mode = (blend, depth) => { outlet(2, "blend_enable", blend); outlet(2, "depth_enable", depth); };
const pc = (a, b) => (100 * a / Math.max(b, 1)).toFixed(3) + "%";

// A picture check: draw for 30 frames, read back, judge. anti: the capture's antialias setting, or null to leave it alone
const check = (name, which, setup, draw, judge) => { let t = 0; return () => { if (t === 0) { cap = null; setup(); outlet(10, which); outlet(8, "enable", 1); } draw(); if (++t < 30) return false; outlet(8, "enable", 0); if (!cap) { say("FAIL " + name + ": no readback"); return true; } say(judge(cap)); return true; }; };
const zeroW = () => ({ f: 0, step: 0, draw: 0, gap: 0, worst: 0, ref: 0, n: 0, lo: 1e9, hi: 0, tests: 0 });
let last = 0, gap = 0;
function count(w, step, draw, n, tests, ref) { w.f++; w.step += step; w.draw += draw; w.gap += gap; w.worst = Math.max(w.worst, step + draw); w.n += n; w.lo = Math.min(w.lo, n); w.hi = Math.max(w.hi, n); w.tests += tests; w.ref += ref; }
const tell = (name, w, unit) => name + ": step " + (w.step / w.f).toFixed(2) + " ms, mesh " + (w.draw / w.f).toFixed(2) + " ms, slowest frame's script " + w.worst.toFixed(1) + " ms, frame gap " + (w.gap / w.f).toFixed(1) + " ms, " + unit + " " + w.lo + " to " + w.hi + " (mean " + (w.n / w.f).toFixed(0) + ")" + (w.tests ? ", pair tests " + (w.tests / w.f).toFixed(0) : "") + ", fixed work " + (w.ref / w.f).toFixed(3) + " ms";
let sink = 0; function fixedWork() { const a = clock(); let s = 0.5; for (let i = 0; i < 100000; i++) s = s * 0.999 + i % 7 * 0.001; sink += s; return clock() - a; }   // always the same sum: if it slows down too, the machine slowed, not the script

function bumpTexture() { const N = 128, a = new Float32Array(N * N * 4), m = new JitterMatrix(4, "float32", N, N); for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) { const u = (i + 0.5) / N * 2 - 1, v = (j + 0.5) / N * 2 - 1, k = Math.min(1, u * u + v * v); a.fill((1 - k) ** 2, (j * N + i) * 4, (j * N + i) * 4 + 4); } m.copyarraytomatrix(a); outlet(7, "jit_matrix", m.name); M.bump = { m, dim0: -1 }; }
const RESULT = "draw_result.txt";
function requireProbe() {
    for (const [what, name] of [["package's javascript folder", "f_probe_lib"], ["package's javascript folder, with .js", "f_probe_lib.js"], ["patch's own folder", "probe_lib_local"]]) {
        try { const r = require(name); say((r && r.answer && r.answer(20) === 41 ? "PASS" : "FAIL (loaded, but not usable: " + typeof r + ")") + " require from the " + what); } catch (e) { say("FAIL require from the " + what + ": " + e); }
    }
    return true;
}

const fan = (n, anti) => { const P = loop(n); return check("mask " + n, 0, () => { mode(1, 0); if (anti !== null) outlet(3, "antialias", anti); }, () => sendA(n * 3, (v, c) => buildFan(P, n, v, c)), cap => { const o = judgeFan(cap, P, n); return (o.wrong === 0 && o.gray === 0 ? "PASS " : "FAIL ") + "mask fan, " + n + " points" + (anti === null ? "" : ", antialias " + anti) + ": wrong pixels away from the line " + o.wrong + ", on the line " + o.wrongNear + " of " + o.near + ", gray " + o.gray + ", most layers " + o.most + ", inside " + o.inside + (o.flip ? ", UPSIDE DOWN" : ", upright"); }); };
const segs = n => { const S = treeSegs(n, 7); return check("branch lines " + n, 0, () => mode(0, 1), () => sendA(n * VERTS, (v, c) => buildSegs(S, n, v, c)), cap => { const o = judgeSegs(cap, S, n); return (o.exact === o.lit && o.off <= 0.001 * o.line && o.lit > 0 ? "PASS " : "FAIL ") + "width and brightness packed, " + n + " segments: values not bit-exact " + (o.lit - o.exact) + " of " + o.lit + " drawn, line off by more than .1 at " + o.off + " (" + pc(o.off, o.line) + "), worst " + o.worst.toFixed(3) + ", wrong brightness " + o.bright + " (" + pc(o.bright, o.line) + ")" + (o.flip ? ", UPSIDE DOWN" : ", upright"); }); };
const bumps = (n, pear) => { const D = someBumps(n, 3, pear); return check("bumps " + n, 1, bumpTexture, () => sendB(n * BVERT, (v, t, c) => buildBumps(D, n, v, t, c)), cap => { const o = judgeBumps(cap, D, n); return (o.worst <= (pear ? 0.12 : 0.05) ? "PASS "   /* pears: .108 comes from the slices alone (sim_draw.js, 2026-12-23) */ : "FAIL ") + (pear ? "added bumps, pear-shaped, " : "added bumps, plain ovals, ") + n + ": largest error " + o.worst.toFixed(4) + " of a highest sum " + o.most.toFixed(2) + ", over .02 at " + o.off + " (" + pc(o.off, o.wet) + "), height times radius off by " + o.worstG.toFixed(4) + (o.flip ? ", UPSIDE DOWN" : ", upright"); }); };
const strokes = n => { const S = someStrokes(n, 5); return check("strokes " + n, 0, () => mode(0, 1), () => sendA(n * 6, (v, c) => buildStrokes(S, n, v, c)), cap => { const o = judgeStrokes(cap, S, n); return (o.wrong <= 1e-4 * o.covered && o.covered > 0 ? "PASS " : "FAIL ") + "strokes, strongest on top, " + n + ": wrong pixels " + o.wrong + " of " + o.covered + ", worst " + o.worst.toFixed(3) + (o.flip ? ", UPSIDE DOWN" : ", upright"); }); };

function rainTimer(target, seconds) {
    const glass = new Float64Array(96 * 54), rnd = randomizer(11), gn = []; for (let i = 0; i < 2 * 8; i++) gn.push([1 + Math.floor(rnd() * 9), 1 + Math.floor(rnd() * 6), rnd() * 6.283]);
    for (let j = 0; j < 54; j++) for (let i = 0; i < 96; i++) { let s = 0; for (const [a, b, c] of gn) s += Math.sin(6.283 * (a * i / 96 + b * j / 54) + c); glass[j * 96 + i] = Math.max(-2, Math.min(2, s / 2.8)); }
    const R = makeRain(6000, glass, 96, 54), land = new Float64Array(240), D = new Float64Array(6000 * 6); let m = 0, f = 0, w = zeroW(), all = zeroW();
    outlet(10, 1); bumpTexture();
    return () => {
        const n = Math.max(0, Math.min(60, target - m)); for (let k = 0; k < n; k++) land.set([rnd() * 16 / 9, rnd(), 0.004 * (1 + 2.2 * rnd() ** 5), rnd()], k * 4);
        const a = clock(); m = R.step(m, land, n, 0.003, 1.2e-6, 0, 1); const b = clock();
        for (let i = 0; i < m; i++) { const d = i * 12, o = i * 6, r = Math.pow(R.D[d + 4], 1 / 3), sp = Math.sqrt(R.D[d + 2] ** 2 + R.D[d + 3] ** 2); D[o] = R.D[d]; D[o + 1] = R.D[d + 1]; D[o + 2] = r; D[o + 3] = R.D[d + 6]; D[o + 4] = R.D[d + 7]; D[o + 5] = Math.min(0.5, 0.28 * (r / 0.024) ** 2 + 0.35 * sp); }
        const room = Math.ceil((m + 1) / 500) * 500 * BVERT; sendB(room, (v, t, c) => { buildBumps(D, m, v, t, c); v.fill(0, m * BVERT * 3); }); const c = clock();
        if (++f > 240) { const q = fixedWork(); count(w, b - a, c - b, m, 0, q); count(all, b - a, c - b, m, 0, q); }
        if (w.f === 300) { say(tell("  rain, 5 s", w, "drops")); w = zeroW(); }
        if (f < 240 + seconds * 60) return false; say(tell("RAIN near " + target + " drops, " + seconds + " s", all, "drops")); return true;
    };
}
function branchTimer(flash, seconds) {
    const rnd = randomizer(21), h = 51, wd = Math.floor(h * 16 / 9), tx = new Float64Array(h * wd), ty = new Float64Array(h * wd), lev = new Float64Array(h * wd); for (let j = 0; j < h; j++) for (let i = 0; i < wd; i++) { const k = j * wd + i; tx[k] = (i + rnd()) / h; ty[k] = (j + rnd()) / h; lev[k] = 0.3 + 0.65 * rnd(); }
    const T = makeTree(tx, ty, lev), img = new Float32Array(160 * 90), S = new Float64Array(16000 * 6); let f = 0, w = zeroW(), all = zeroW(), full = 0; outlet(10, 0); mode(0, 1);
    return () => {
        const t = f / 60, st = Math.floor(f / 90) % 3;                      // flash: whole frame bright, dark, then the light
        for (let j = 0; j < 90; j++) for (let i = 0; i < 160; i++) { const dx = (i + 0.5) / 90 - (0.889 + 0.6 * Math.cos(t * 0.6)), dy = (j + 0.5) / 90 - (0.5 + 0.3 * Math.sin(t * 0.9)); img[j * 160 + i] = flash && st === 0 ? 1 : flash && st === 1 ? 0 : Math.exp(-(dx * dx + dy * dy) / 0.12); }
        const a = clock(); T.step(img, 0); const n0 = T.lines(), b = clock(), n = Math.min(4000, n0); if (n0 > 4000) full++;
        for (let i = 0; i < n; i++) { const o = i * 6; S[o] = T.out[o] * 720; S[o + 1] = T.out[o + 1] * 720; S[o + 2] = T.out[o + 2] * 720; S[o + 3] = T.out[o + 3] * 720; S[o + 4] = Math.max(0.5, T.out[o + 4]); S[o + 5] = Math.min(1, T.out[o + 5]); }
        const room = Math.max(1, Math.ceil(n / 500)) * 500 * VERTS; sendA(room, (v, c) => { buildSegs(S, n, v, c); v.fill(0, n * VERTS * 3); }); const c = clock();
        const q = fixedWork(); count(w, b - a, c - b, n0, 0, q); count(all, b - a, c - b, n0, 0, q); f++;
        if (w.f === 300) { say(tell("  branch, 5 s", w, "segments")); w = zeroW(); }
        if (f < seconds * 60) return false; say(tell("BRANCH, " + (flash ? "whole-frame flashes" : "moving light") + ", " + seconds + " s", all, "segments") + ", frames over 4000 segments " + full); return true;
    };
}
// The settings of the slow windows in growing_result_2.txt (6 ms a step at 1,000 to 1,500 points), then one change at a time
const MEANDER = [[0, "start"], [120, "Stiffness moved every frame", o => { o.wiggle = 1; }], [150, "Stiffness still again", o => { o.wiggle = 0; o.stiff = 0.5; }], [170, "restart", o => { o.again = 1; }], [200, "Level .35", o => { o.level = 0.35; }], [230, "Level .5, no mesh sent", o => { o.level = 0.5; o.quiet = 1; }], [260, "one sampler kept, mesh back", o => { o.quiet = 0; o.keep = 1; }], [280, "crossings counted every 300 frames", o => { o.keep = 0; o.cross = 1; }]];
function meanderTimer(seconds) {
    const x = { level: 0.5, stiff: 0.5 }, S = new Float64Array(3000 * 6); let g = null, f = 0, w = zeroW(), lap = 0, note = "", next = 0, kept = null, hits = 0; outlet(10, 0); mode(0, 1);
    const map = () => { const fld = field, lev = x.level; return (px, py) => { let fx = px / 20 - 0.5, fy = py / 20 - 0.5; fx = fx < 0 ? 0 : fx > 62.999 ? 62.999 : fx; fy = fy < 0 ? 0 : fy > 34.999 ? 34.999 : fy; const i = fx | 0, j = fy | 0, a = fx - i, b = fy - j, k = j * 64 + i, v = 0.5 + 2 * ((fld[k] * (1 - a) + fld[k + 1] * a) * (1 - b) + (fld[k + 64] * (1 - a) + fld[k + 65] * a) * b - lev); return v < 0 ? 0 : v > 1 ? 1 : v; }; };
    return () => {
        lap = (lap + 1 / 1800) % 1; outlet(9, "param", "lap", lap); if (!field) { if (++f > 300) { say("FAIL meander: the small picture never came back"); return true; } return false; }
        if (!g) f = 0;
        while (next < MEANDER.length && f >= MEANDER[next][0] * 60) { const e = MEANDER[next++]; if (e[2]) e[2](x); note += " [" + e[1] + "]"; }
        if (!g || x.again) { x.again = 0; let best = -1, bx = 640, by = 360; for (let j = 2; j < 34; j++) for (let i = 2; i < 62; i++) if (field[j * 64 + i] > best) { best = field[j * 64 + i]; bx = i * 20 + 10; by = j * 20 + 10; } g = make({ R: 30, L: 10, stiff: x.stiff, push: 0.25, full: 4, rate: 0.05, shrink: 0.02, map: map(), cap: 3000, seed: 5 }); for (let i = 0; i < g.n; i++) { g.X[i] += Math.max(80, Math.min(1200, bx)) - 640; g.Y[i] += Math.max(80, Math.min(640, by)) - 360; } }
        if (x.wiggle) x.stiff = 0.4 + 0.1 * Math.sin(f / 9); g.o.stiff = x.stiff; if (!x.keep) { kept = null; g.o.map = map(); } else if (!kept) kept = g.o.map = map();
        const a = clock(); step(g); const b = clock(), n = g.n;
        if (!x.quiet) { for (let i = 0; i < n; i++) { const j = i < n - 1 ? i + 1 : 0, o = i * 6; S[o] = g.X[i]; S[o + 1] = g.Y[i]; S[o + 2] = g.X[j]; S[o + 3] = g.Y[j]; S[o + 4] = 5; S[o + 5] = 1; } sendA(Math.ceil(n / 500) * 500 * VERTS, (v, c) => { buildSegs(S, n, v, c); v.fill(0, n * VERTS * 3); }); }
        const c = clock(); count(w, b - a, c - b, n, g.tests, fixedWork()); f++;
        if (f % 300 === 0) { if (x.cross) hits += crossings(g); say(tell("MEANDER " + (f / 60 - 5) + " to " + f / 60 + " s", w, "points") + note); w = zeroW(); note = ""; }
        if (f < seconds * 60) return false; say("meander done, crossings " + hits); return true;
    };
}
const PLAN = [["loading a second file", () => requireProbe], ["mask, 500 points", () => fan(500, null)], ["mask, 3,000 points", () => fan(3000, null)], ["mask again, antialias off", () => fan(3000, 0)], ["branch lines, 1,500", () => segs(1500)], ["branch lines, 4,000", () => segs(4000)], ["bumps, ovals", () => bumps(1000, 0)], ["bumps, pears", () => bumps(1000, 1)], ["strokes", () => strokes(1000)],
    ["rain, 1,000 drops", () => rainTimer(1000, 20)], ["rain, 2,000 drops", () => rainTimer(2000, 20)], ["branches, moving light", () => branchTimer(false, 40)], ["branches, flashes", () => branchTimer(true, 20)], ["growing line, five minutes", () => meanderTimer(300)]];
let at = -1, job = null, rest = 180;
function run() { at = -1; job = null; rest = 30; lines.length = 0; shown = 0; }
function bang() {
    const now = clock(); gap = last ? now - last : 0; last = now;
    if (rest > 0) { rest--; return; }
    if (at >= PLAN.length) return;
    if (!job) { if (++at >= PLAN.length) { say("ALL DONE: you can close the patch"); return; } if (!at) { shown = 0; say("clock " + (typeof performance !== "undefined" && performance.now ? "performance.now" : "Date.now, whole milliseconds")); } outlet(11, 24, "set", "Part " + (at + 1) + " of " + PLAN.length + ": " + PLAN[at][0]); job = PLAN[at][1](); return; }
    let done = true; try { done = job(); } catch (e) { say("FAIL " + PLAN[at][0] + ": " + e + " " + (e.stack || "").split("\n")[1]); outlet(8, "enable", 0); }
    if (done) { job = null; rest = 20; }
}
