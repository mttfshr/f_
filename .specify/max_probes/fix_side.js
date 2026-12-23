// ---- The slowdown patch: four ways to run the same step, side by side on the same input every frame. Follows the head of max_side.js. ----
const RESULT = "fix_result.txt", NAMES = ["as it was", "one state reused", "small functions", "fresh copy when slow"], LINE_SLOW = 1.5, RAIN_SLOW = 3;
let copies = 0; const freshLine = () => new Function("// copy " + ++copies + "\n" + LINE_SRC + "\nreturn step;")(), freshRain = () => new Function("// copy " + ++copies + "\n" + RAIN_SRC + "\nreturn makeRain;")();   // the number makes each text new, so the engine cannot hand back the old one

// WebAssembly: is it there, and does its speed hold? s = s * .999 + .001, n times
let wasm = null, wasmNote = "";
try { const f8 = v => Array.from(new Uint8Array(new Float64Array([v]).buffer)), body = [1, 1, 0x7c, 3, 0x40, 0x20, 1, 0x44, ...f8(0.999), 0xa2, 0x44, ...f8(0.001), 0xa0, 0x21, 1, 0x20, 0, 0x41, 1, 0x6b, 0x22, 0, 0x0d, 0, 0x0b, 0x20, 1, 0x0b];
    const m = new WebAssembly.Module(new Uint8Array([0, 0x61, 0x73, 0x6d, 1, 0, 0, 0, 1, 6, 1, 0x60, 1, 0x7f, 1, 0x7c, 3, 2, 1, 0, 7, 5, 1, 1, 0x66, 0, 0, 0x0a, body.length + 2, 1, body.length, ...body])); wasm = new WebAssembly.Instance(m, {}).exports.f; wasmNote = Math.abs(wasm(100000) - 1) < 1e-6 ? "works" : "wrong answer " + wasm(100000); } catch (e) { wasmNote = "not usable: " + e; }

const zero4 = () => ({ f: 0, ms: [0, 0, 0, 0], worst: [0, 0, 0, 0], n: 0, gap: 0, js: 0, wa: 0 });
// Runs the four, starting with a different one each frame, and keeps the books. way[k]() does one step and returns the count.
function racer(name, slow, way, renew) {
    let w = zero4(), t = 0, next = 5, order = 0, swaps = 0, recent = 0, rf = 0, since = 0, odd = 0; const sum = zero4(), windows = [0, 0, 0, 0]; let all = 0, last5 = "";
    return {
        frame() {
            const n = [0, 0, 0, 0]; let d = 0;
            for (let j = 0; j < 4; j++) { const k = (j + order) % 4, a = clock(); n[k] = way[k](); const e = clock() - a; w.ms[k] += e; w.worst[k] = Math.max(w.worst[k], e); if (k === 3) d = e; }
            order = (order + 1) % 4; if (n[1] !== n[0] || n[2] !== n[0] || n[3] !== n[0]) odd++;
            recent += d; since++; if (++rf === 30) { if (recent / 30 > slow && since > 120) { renew(); swaps++; since = 0; } recent = 0; rf = 0; }
            w.js += fixedWork(); if (wasm) { const a = clock(); sink += wasm(100000); w.wa += clock() - a; }
            w.f++; w.n += n[0]; w.gap += gap; t += Math.min(gap, 200) / 1000;
            if (t >= next) {
                say(name + " " + next + " s, " + (w.n / w.f).toFixed(0) + ": " + NAMES.map((q, k) => q + " " + (w.ms[k] / w.f).toFixed(2) + (w.ms[k] / w.f > slow ? " SLOW" : "")).join(" | ") + " | swaps " + swaps + ", fixed work " + (w.js / w.f).toFixed(2) + (wasm ? ", WebAssembly " + (w.wa / w.f).toFixed(2) : "") + ", frame " + (w.gap / w.f).toFixed(1) + last5);
                all++; for (let k = 0; k < 4; k++) { if (w.ms[k] / w.f > slow) windows[k]++; sum.ms[k] += w.ms[k]; sum.worst[k] = Math.max(sum.worst[k], w.worst[k]); } sum.f += w.f; w = zero4(); next += 5; last5 = "";
            }
            return t;
        },
        note(s) { last5 += " [" + s + "]"; },
        end() { say("==== " + name + ", 5 s windows over " + slow + " ms, of " + all + ": " + NAMES.map((q, k) => q + " " + windows[k] + " (mean " + (sum.ms[k] / sum.f).toFixed(2) + ", worst " + sum.worst[k].toFixed(0) + ")").join(" | ") + " | copies swapped in " + swaps + (odd ? " | THE FOUR DISAGREED on " + odd + " frames" : " | all four agree")); }
    };
}
function rainRace() {
    const glass = new Float64Array(96 * 54), rnd = randomizer(11), land = new Float64Array(240), D = new Float64Array(6000 * 6), m = [0, 0, 0, 0]; for (let i = 0; i < glass.length; i++) glass[i] = Math.max(-2, Math.min(2, Math.sin(i * 0.13) + Math.sin(i * 0.031) + rnd() - 0.5));
    let R = null, n = 0, target = 1000, at = 0; const keep = makeRainB(6000, glass, 96, 54); outlet(10, 1); bumpTexture();
    const start = () => { keep.wet.fill(0); keep.D.fill(0); R = [makeRainA(6000, glass, 96, 54), keep, makeRainSplit(6000, glass, 96, 54), freshRain()(6000, glass, 96, 54)]; m.fill(0); };
    const go = k => m[k] = R[k].step(m[k], land, n, 0.003, 1.2e-6, 0, 1), r = racer("RAIN", RAIN_SLOW, [() => go(0), () => go(1), () => go(2), () => go(3)], () => { R[3] = freshRain()(6000, glass, 96, 54, R[3]); }); start();
    return () => {
        n = Math.max(0, Math.min(60, target - m[0])); for (let k = 0; k < n; k++) { land[k * 4] = rnd() * 16 / 9; land[k * 4 + 1] = rnd(); land[k * 4 + 2] = 0.004 * (1 + 2.2 * rnd() ** 5); land[k * 4 + 3] = rnd(); }
        const t = r.frame(), c = m[0], E = R[0].D;
        for (let i = 0; i < c; i++) { const d = i * 12, o = i * 6, q = Math.pow(E[d + 4], 1 / 3), sp = Math.sqrt(E[d + 2] ** 2 + E[d + 3] ** 2); D[o] = E[d]; D[o + 1] = E[d + 1]; D[o + 2] = q; D[o + 3] = E[d + 6]; D[o + 4] = E[d + 7]; D[o + 5] = Math.min(0.5, 0.28 * (q / 0.024) ** 2 + 0.35 * sp); }
        sendB(Math.ceil((c + 1) / 500) * 500 * BVERT, (v, x, y) => { buildBumps(D, c, v, x, y); v.fill(0, c * BVERT * 3); });
        if ((at === 0 && t >= 15) || (at === 1 && t >= 55)) { at++; target = 1900; start(); r.note("started over, up to 1,900 drops"); }
        if (t < 95) return false; r.end(); return true;
    };
}
function lineRace() {
    const S = new Float64Array(3000 * 6); let g = null, lap = 0, at = 0, wait = 0, stepD = freshLine(), kept = null; const stepC = makeSplitStep(), lev = 0.5; outlet(10, 0); mode(0, 1);
    const map = () => { const fld = field; return (px, py) => { let fx = px / 20 - 0.5, fy = py / 20 - 0.5; fx = fx < 0 ? 0 : fx > 62.999 ? 62.999 : fx; fy = fy < 0 ? 0 : fy > 34.999 ? 34.999 : fy; const i = fx | 0, j = fy | 0, a = fx - i, b = fy - j, k = j * 64 + i, v = 0.5 + 2 * ((fld[k] * (1 - a) + fld[k + 1] * a) * (1 - b) + (fld[k + 64] * (1 - a) + fld[k + 65] * a) * b - lev); return v < 0 ? 0 : v > 1 ? 1 : v; }; };
    const one = () => { let best = -1, bx = 640, by = 360; for (let j = 2; j < 34; j++) for (let i = 2; i < 62; i++) if (field[j * 64 + i] > best) { best = field[j * 64 + i]; bx = i * 20 + 10; by = j * 20 + 10; } const q = make({ R: 30, L: 10, stiff: 0.5, push: 0.25, full: 4, rate: 0.05, shrink: 0.02, map: map(), cap: 3000, seed: 5 + at }); for (let i = 0; i < q.n; i++) { q.X[i] += Math.max(80, Math.min(1200, bx)) - 640; q.Y[i] += Math.max(80, Math.min(640, by)) - 360; } return q; };
    const start = () => { const old = g && g[1]; g = [one(), one(), one(), one()]; if (old) { old.X.set(g[1].X); old.Y.set(g[1].Y); old.n = g[1].n; old.time = 0; old.rand = g[1].rand; g[1] = old; } if (!kept) kept = map(); g[1].o.map = kept; };
    const r = racer("LINE", LINE_SLOW, [() => { stepA(g[0]); return g[0].n; }, () => { stepB(g[1]); return g[1].n; }, () => { stepC(g[2]); return g[2].n; }, () => { stepD(g[3]); return g[3].n; }], () => { stepD = freshLine(); });
    return () => {
        lap = (lap + 1 / 1800) % 1; outlet(9, "param", "lap", lap); if (!field) { if (++wait > 300) { say("FAIL line: the small picture never came back"); return true; } return false; }
        if (!g) start(); for (const k of [0, 2, 3]) g[k].o.map = map();
        const t = r.frame(), q = g[0], n = q.n; for (let i = 0; i < n; i++) { const j = i < n - 1 ? i + 1 : 0, o = i * 6; S[o] = q.X[i]; S[o + 1] = q.Y[i]; S[o + 2] = q.X[j]; S[o + 3] = q.Y[j]; S[o + 4] = 5; S[o + 5] = 1; }
        sendA(Math.ceil(n / 500) * 500 * VERTS, (v, c) => { buildSegs(S, n, v, c); v.fill(0, n * VERTS * 3); });
        if (at < 3 && t >= 50 * (at + 1)) { at++; start(); r.note("restart"); }
        if (t < 200) return false; r.end(); return true;
    };
}
const PLAN = [["WebAssembly", () => () => { say("WebAssembly " + wasmNote); return true; }], ["rain, a minute and a half", rainRace], ["growing line, three minutes and a half", lineRace]];
