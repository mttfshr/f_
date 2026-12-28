// The full test A: node final_a.js  (runs itself in parallel; writes a_results.json and a_frames/*.json)
"use strict";
const { run, regrown } = require("./run_a.js"), L = require("./lib.js"), fs = require("fs"), cp = require("child_process"), os = require("os");
const DRIFT = { mode: "room", speed: 0.1 };
const CASES = [["cut", 14400, { hold: 3600 }], ["cut", 10800, { hold: 900 }], ["bars", 12000], ["turn", 3600], ["dark", 7800], ["orbit", 12000], ["breath", 12000], ["still", 12000],
    ["cut", 14400, { hold: 3600, W: 720, H: 1280 }], ["bars", 12000, { W: 720, H: 1280 }]];
function job(k, seed, on) {
    const [pic, steps, x = {}] = CASES[k], W = x.W || 1280, H = x.H || 720, hold = x.hold || 900, p = L.pictures(W, H, hold)[pic];
    const frames = []; for (let t = 60; t <= steps; t += 60) frames.push(t);
    const r = run({ pic, steps, seed, W, H, hold, drift: on ? DRIFT : null, frames });
    const out = { k, pic, steps, seed, on, W, H, hold, crossings: r.crossings, outside: r.outside, move: r.move, dv: r.dv, vmax: r.vmax, speed: r.speed, few: r.few, most: r.most, driftSteps: r.driftSteps, dark: r.dark };
    const s = r.samples.filter(q => q[0] > 1200), good = q => q[2] >= 3 && q[1] >= 200;
    out.share = s.filter(good).length / s.length;
    let gap = 0, g0 = 0; for (const q of s) { g0 = good(q) ? 0 : g0 + 60; gap = Math.max(gap, g0); } out.gap = gap;
    if (pic === "cut") { out.jumps = []; for (let j = 1; (j + 1) * hold <= steps; j++) out.jumps.push(regrown(r, j * hold, (j + 1) * hold)); }
    if (pic === "bars") { out.laps = []; for (let t = 1200; t + 1800 <= steps; t += 1800) out.laps.push(regrown(r, t, t + 1800)); }
    if (pic === "dark") out.back = regrown(r, 4200, 7800);
    if (["orbit", "breath", "still"].includes(pic)) {                        // breathe.js's measures, every 300 steps
        let prev = null, least = 1, ratio = 1e9;
        for (let t = 1200; t <= steps; t += 300) {
            const [X, Y] = r.frames[t], now = new Set(X.map((x, i) => (x >> 4) + 100 * (Y[i] >> 4)));
            ratio = Math.min(ratio, L.ratio({ X, Y, n: X.length }, p, t - 1, W, H));
            if (prev) { let same = 0; for (const c of now) if (prev.has(c)) same++; least = Math.min(least, 1 - same / (now.size + prev.size - same)); }
            prev = now;
        }
        out.least = least; out.ratio = ratio;
    }
    out.hash = require("crypto").createHash("md5").update(JSON.stringify(r.end)).digest("hex");
    if (seed === 1) { fs.mkdirSync(__dirname + "/a_frames", { recursive: true }); fs.writeFileSync(`${__dirname}/a_frames/${k}_${on ? "drift" : "base"}.json`, JSON.stringify({ frames: r.frames, samples: r.samples })); }
    return out;
}
if (process.argv[2] === "job") console.log(JSON.stringify(job(+process.argv[3], +process.argv[4], +process.argv[5])));
else {
    const q = []; for (let k = 0; k < CASES.length; k++) for (let seed = 1; seed <= 3; seed++) for (const on of [1, 0]) q.push([k, seed, on]);
    const res = []; let next = 0;
    const go = () => { if (next >= q.length) return; const a = q[next++]; cp.execFile(process.execPath, [__filename, "job", ...a.map(String)], { maxBuffer: 1 << 26 }, (e, out) => { if (e) throw e; res.push(JSON.parse(out)); go(); }); };
    for (let i = 0; i < Math.max(2, os.cpus().length - 2); i++) go();
    process.on("exit", () => { res.sort((a, b) => a.k - b.k || b.on - a.on || a.seed - b.seed); fs.writeFileSync(__dirname + "/a_results.json", JSON.stringify(res, null, 1)); for (const r of res) { const { hash, W, H, k, steps, ...o } = r; console.log(JSON.stringify({ case: k + (W < H ? "portrait" : ""), ...o }, (kk, v) => typeof v === "number" ? +v.toFixed(3) : v)); } });
}
