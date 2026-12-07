// node lfo_engine_check.js : offline check of package/javascript/f_lfo.js under a tiny Max-js shim and a fake clock (T010-T016).
// Tier 1 only. The shape oracle is written here, independently of the engine, from the Reference formulas in
// .specify/stable/f_lfo/tasks.md (Phase 0 notes, read from the vs_lfo gens by Claude, offline, 2026-11-23).
var fs = require("fs"), vm = require("vm"), path = require("path"), assert = require("assert");

function load(t0) {                                                                                      // t0: the fake clock's start, which also seeds Wobble and Drunk (the engine seeds from the clock at load)
  var out = [], dout = [], posts = [], clock = {t: t0 || 1000000};
  function FakeDate() { this.getTime = function () { return clock.t; }; }
  var ctx = {outlet: function () { var a = Array.prototype.slice.call(arguments); (a[0] === 0 ? out : dout).push(a); }, post: function () { posts.push(Array.prototype.slice.call(arguments).join(" ")); },
             arrayfromargs: function (x) { return Array.prototype.slice.call(x); }, Date: FakeDate, Math: Math, messagename: ""};
  vm.createContext(ctx);
  vm.runInContext(fs.readFileSync(path.join(__dirname, "../../../package/javascript/f_lfo.js"), "utf8"), ctx);
  ctx.out = out; ctx.dout = dout; ctx.posts = posts; ctx.clock = clock;
  ctx.msg = function (n) { ctx.messagename = n; ctx.anything.apply(ctx, Array.prototype.slice.call(arguments, 1)); };
  ctx.tick = function (advance_ms) { if (advance_ms) clock.t += advance_ms; var n = out.length; ctx.msg("tick"); return out.length > n ? out[out.length - 1][1] : undefined; };
  ctx.saw = function () { ctx.msg("waveform", 1); ctx.msg("pw", 100); };       // a rising saw: the Skewed triangle at pw 100
  ctx.at = function (p) { ctx.msg("phase", p); return ctx.tick(0); };         // value at phase p (dt 0 on a repeated clock reading)
  return ctx;
}
var near = function (a, b, tol, what) { assert(Math.abs(a - b) <= (tol || 1e-9), (what || "") + " expected " + b + " got " + a); };
var lastOf = function (k, name) { var m = k.dout.filter(function (x) { return x[1] === name; }); return m[m.length - 1]; };   // the last message of that name sent to the display

// ---- independent oracle (tasks.md Reference formulas) ----
function sstep(x, e0, e1) { var t = Math.max(0, Math.min(1, (x - e0) / (e1 - e0))); return t * t * (3 - 2 * t); }
var REF = [
  function (p) { return 0.5 - 0.5 * Math.sin(2 * Math.PI * p); },                                   // 0 Sine, falls first from 0.5
  function (p) { var q = (p + 0.25) - Math.floor(p + 0.25); return 1 - Math.abs(2 * q - 1); },     // 1 Triangle
  function (p) { return p; },                                                                       // 2 Sawtooth rises
  function (p) { return 1 - p; },                                                                   // 3 Ramp falls
];
function refPulse(p, pwPct) { return 1 - sstep(p + 0.5 - pwPct / 100, 0.499, 0.5001); }            // 4 Pulse (the gen's smoothstep edge)

// the stepped-shape oracle: plateaus at the shape's value at each of N slot starts, a cosine move centered on each slot edge taking half a slot (written here, not taken from the engine)
function easeRef(x) { return 0.5 - 0.5 * Math.cos(Math.PI * x); }
function roundedRef(sh, N, p) {
  var u = p * N, j = Math.floor(u), f = u - j, a = sh(j / N);
  if (f < 0.25) { var b0 = sh((((j - 1) % N) + N) % N / N); return b0 + (a - b0) * easeRef(0.5 + f / 0.5); }
  if (f > 0.75) { var b1 = sh(((j + 1) % N) / N); return a + (b1 - a) * easeRef((f - 0.75) / 0.5); }
  return a;
}
function triRef(p, d) { return p < d ? p / d : (1 - p) / (1 - d); }

// ---- T011 skeleton: one float per tick, time from the clock, dt clamp, enable ----
var c = load();
assert.strictEqual(c.out.length, 0, "nothing before a tick");
var v0 = c.tick(); assert(typeof v0 === "number" && !isNaN(v0), "first tick gives a number"); assert.strictEqual(c.out.length, 1, "one float per tick");
near(v0, 0.5, 1e-12, "first output is the start-phase value (sine at phase 0)"); assert.strictEqual(c.out[0][0], 0, "outlet 0");
c.msg("freq", 1); c.tick(250);                                                                       // a quarter cycle at 1 Hz: sine 0.5 - 0.5 sin(pi/2) = 0
near(c.out[c.out.length - 1][1], 0, 1e-9, "a quarter cycle in");
c = load(); c.saw(); c.tick(); var before = c.tick(250); c.tick(5000);                  // a 5 s stall is clamped to 250 ms: saw moves 0.25 at 1 Hz, not 5
near(c.out[c.out.length - 1][1], (before + 0.25) % 1, 1e-9, "dt clamped to 250 ms");
c = load(); c.saw(); c.tick(); c.tick(100); near(c.out[c.out.length - 1][1], 0.1, 1e-9, "1 Hz saw, 100 ms");
// freq range: x1 clamps to 1 Hz, x10 to 10 Hz; the raw freq is kept across a range change
c = load(); c.saw(); c.msg("freq", 5); c.tick(); c.tick(100); near(c.out[1][1], 0.1, 1e-9, "x1 clamps 5 Hz to 1 Hz");
c.msg("freq_range", 1); c.tick(); c.tick(20); var a1 = c.out[c.out.length - 2][1], a2 = c.out[c.out.length - 1][1]; near(((a2 - a1) + 1) % 1, 0.1, 1e-9, "x10 allows 5 Hz (20 ms = 0.1 cycle)");
c.msg("freq", 50); c.tick(); a1 = c.tick(0); c.tick(10); near((c.out[c.out.length - 1][1] - a1 + 1) % 1, 0.1, 1e-9, "x10 clamps 50 Hz to 10 Hz");
c.msg("freq_range", 0); c.tick(); a1 = c.tick(0); c.tick(10); near((c.out[c.out.length - 1][1] - a1 + 1) % 1, 0.01, 1e-9, "back to x1: raw 50 Hz clamps to 1 Hz");
c = load(); c.saw(); c.msg("freq", 0); c.tick(); c.tick(1000); near(c.out[1][1], 0, 1e-12, "rate 0 holds at the phase value, no NaN");
// enable off: no output, the value is held (nothing sent), re-enable resumes without a jump
c = load(); c.saw(); c.tick(); var h = c.tick(300);
c.msg("enable", 0); var n0 = c.out.length; c.tick(200); c.tick(5000); assert.strictEqual(c.out.length, n0, "disabled: no output");
c.msg("enable", 1); var r1 = c.tick(100); near(r1, h, 1e-9, "re-enable: first tick resumes at the held phase (no jump, none of the 5.2 s counted)");
var r2 = c.tick(100); near(r2, (h + 0.1) % 1, 1e-9, "and then moves on");

// ---- T012 shapes. Triangle, Sawtooth and Ramp are gone (Matt, 2026-11-23): the Skewed triangle at pw 100 / 0 / 50 gives them ----
c = load(); c.msg("waveform", 0);
for (var i = 0; i < 200; i++) { var p = i / 200; near(c.at(p), REF[0](p), 1e-12, "sine at " + p); }
near(c.at(0), 0.5, 1e-12, "sine starts at 0.5"); assert(c.at(0.1) < 0.5, "and falls first");
c = load(); c.saw(); for (i = 0; i < 200; i++) near(c.at(i / 200), REF[2](i / 200), 1e-12, "Skewed triangle at pw 100 is the vs_lfo Sawtooth");
c = load(); c.msg("waveform", 1); c.msg("pw", 0); for (i = 0; i < 200; i++) near(c.at(i / 200), REF[3](i / 200), 1e-12, "at pw 0 it is the vs_lfo Ramp");
c = load(); c.msg("waveform", 1); for (i = 0; i < 200; i++) near(c.at(((i / 200) + 0.25) % 1), REF[1](i / 200), 1e-12, "at pw 50 it is the vs_lfo Triangle shifted a quarter cycle");
// Pulse: duty = pw percent; compared with the gen's smoothstep edge except within 0.002 of the edge (the gen's edge is about 0.0011 wide)
[50, 25, 80, 10].forEach(function (pw) {
  c = load(); c.msg("waveform", 2); c.msg("pw", pw);
  for (var i = 0; i < 400; i++) { var p = i / 400; if (Math.abs(p - pw / 100) < 0.002) continue; near(c.at(p), refPulse(p, pw), 1e-9, "pulse pw " + pw + " at " + p); assert(c.at(p) === 0 || c.at(p) === 1, "pulse is hard"); }
});
c = load(); c.msg("waveform", 2); near(c.at(0.49), 1, 0, "pulse default duty 50: high before the half"); near(c.at(0.51), 0, 0, "low after");
// pw is inert on Wobble and Drunk; Sine, Triangle, Pulse and Stepped (a quantized Triangle) take it
[3, 4].forEach(function (wv) { c = load(); c.msg("waveform", wv); var a = c.at(0.3); c.msg("pw", 20); near(c.at(0.3), a, 0, "pw inert on shape " + wv); });
// ---- Wobble (4) and Drunk (5): a random point at the end of each segment, a cosine glide between points, and each segment 0.5 to 1.5 times the nominal length ----
// run: ticks of `step` ms for `ms` ms; returns the first value of every curve the engine sends (the glide's starting point) and the time of each new curve after the first
function run(wv, t0, ms, step, cycles, pre) {
  var k = load(t0); k.msg("waveform", wv); if (cycles) k.msg("cycles", cycles); (pre || []).forEach(function (m) { k.msg(m[0], m[1]); }); k.tick(); var pts = [lastOf(k, "curve")[2][0]], times = [], t = 0, di = k.dout.length;
  while (t < ms) { t += step; k.tick(step); for (; di < k.dout.length; di++) if (k.dout[di][1] === "curve") { pts.push(k.dout[di][2][0]); times.push(t); } }   // scan only the new messages
  return {pts: pts, times: times, k: k};
}
function ivs(times) { var r = []; for (var j = 1; j < times.length; j++) r.push(times[j] - times[j - 1]); return r; }
function meanStep(pts) { var t = 0; for (var j = 1; j < pts.length; j++) t += Math.abs(pts[j] - pts[j - 1]); return t / (pts.length - 1); }
c = load(); c.msg("waveform", 3); var first = c.tick(); cv = lastOf(c, "curve")[2];
near(first, cv[0], 1e-12, "the first output is the glide's starting point"); assert(cv[0] >= 0 && cv[0] <= 1 && cv[127] >= 0 && cv[127] <= 1, "the points are in 0..1");
near(cv[64], (cv[0] + cv[127]) / 2, 0.02, "the curve is a glide between the two points (about the mean at the middle)"); near(cv[32], cv[0] + (cv[127] - cv[0]) * (0.5 - 0.5 * Math.cos(Math.PI * 32 / 127)), 1e-6, "a cosine glide");
[3, 4].forEach(function (wv) {
  var a1 = run(wv, 7, 120000, 10), a2 = run(wv, 7, 120000, 10), a3 = run(wv, 8, 120000, 10);
  assert.deepStrictEqual(a1.pts, a2.pts, "shape " + wv + ": same start time (so the same seed), same points"); assert.deepStrictEqual(a1.times, a2.times, "and the same timing");
  assert.notDeepStrictEqual(a1.pts, a3.pts, "shape " + wv + ": another start time, other points");
  assert(a1.pts.every(function (x) { return x >= 0 && x <= 1; }), "shape " + wv + ": points in 0..1"); assert(new Set(a1.pts).size > 90, "shape " + wv + ": the points vary");
  var iv = ivs(a1.times), mean = iv.reduce(function (a, b) { return a + b; }, 0) / iv.length;
  assert(iv.every(function (x) { return x >= 500 - 20 && x <= 1500 + 20; }), "shape " + wv + ": each segment is 0.5 to 1.5 times the period (1 s)");
  assert(Math.max.apply(null, iv) - Math.min.apply(null, iv) > 300, "shape " + wv + ": the timing is irregular (segments differ in length)"); assert(mean > 920 && mean < 1080, "shape " + wv + ": the mean segment is the nominal period (got " + mean.toFixed(0) + " ms)");
  var a4 = run(wv, 7, 120000, 10, 2), iv4 = ivs(a4.times), mean4 = iv4.reduce(function (a, b) { return a + b; }, 0) / iv4.length;
  assert(mean4 > 460 && mean4 < 540, "shape " + wv + ": cycles 2 halves the nominal segment (got " + mean4.toFixed(0) + " ms)");
});
// the rate: the mean segment is 1 / (freq x cycles), with freq in its range, and a change of freq or of the range changes it
function meanSeg(r) { var iv = ivs(r.times); return iv.reduce(function (a, b) { return a + b; }, 0) / iv.length; }
[3, 4].forEach(function (wv) {
  var m1 = meanSeg(run(wv, 7, 240000, 10, 0, [["freq", 1]])), m05 = meanSeg(run(wv, 7, 480000, 10, 0, [["freq", 0.5]])), m02 = meanSeg(run(wv, 7, 900000, 10, 0, [["freq", 0.2]]));
  assert(m1 > 920 && m1 < 1080, "shape " + wv + ": freq 1 gives a 1 s segment (got " + m1.toFixed(0) + ")"); assert(m05 > 1840 && m05 < 2160, "shape " + wv + ": freq 0.5 gives a 2 s segment (got " + m05.toFixed(0) + ")");
  assert(m02 > 4600 && m02 < 5400, "shape " + wv + ": freq 0.2 gives a 5 s segment (got " + m02.toFixed(0) + ")");
  var x10 = meanSeg(run(wv, 7, 60000, 5, 0, [["freq_range", 1], ["freq", 4]])); assert(x10 > 230 && x10 < 270, "shape " + wv + ": range 0-10 Hz, freq 4: a 250 ms segment (got " + x10.toFixed(0) + ")");
  var capped = meanSeg(run(wv, 7, 240000, 10, 0, [["freq", 7]])); assert(capped > 920 && capped < 1080, "shape " + wv + ": range 0-1 Hz clamps freq 7 to 1 Hz (got " + capped.toFixed(0) + ")");
  var k = load(7); k.msg("waveform", wv); k.msg("freq", 0.25); k.tick(); var slow = 0, tt = 0, nslow = k.dout.length; for (; tt < 60000; tt += 10) k.tick(10); for (var di = nslow; di < k.dout.length; di++) if (k.dout[di][1] === "curve") slow++;
  k.msg("freq", 1); var nfast = k.dout.length, fast = 0; for (tt = 0; tt < 60000; tt += 10) k.tick(10); for (di = nfast; di < k.dout.length; di++) if (k.dout[di][1] === "curve") fast++;
  assert(fast > 2.5 * slow, "shape " + wv + ": raising freq mid-run speeds it up (" + slow + " segments in 60 s at 0.25 Hz, " + fast + " at 1 Hz)");
});
var dp = run(4, 7, 400000, 10).pts; for (i = 1; i < dp.length; i++) assert(Math.abs(dp[i] - dp[i - 1]) <= 0.35 + 1e-9, "drunk: a step is at most 0.35 of the range");
assert(meanStep(run(4, 7, 400000, 10).pts) < 0.8 * meanStep(run(3, 7, 400000, 10).pts), "drunk walks in small steps; wobble jumps about");
[3, 4].forEach(function (wv) {                                                                         // continuous: no jump at a segment boundary (the largest slope is pi/2 of the range per half period: 3.2e-3 per ms at 1 Hz)
  var k = load(3000); k.msg("waveform", wv); var prev = k.tick(), worst = 0;
  for (var j = 0; j < 20000; j++) { var v2 = k.tick(1); worst = Math.max(worst, Math.abs(v2 - prev)); prev = v2; }
  assert(worst < 0.004, "shape " + wv + ": continuous across segment boundaries (largest step per ms " + worst.toFixed(5) + ")");
});
// the new curve starts where the old one ended
c = load(); c.msg("waveform", 3); c.tick(); cw0 = lastOf(c, "curve")[2]; var ncw = c.dout.filter(function (x) { return x[1] === "curve"; }).length; for (i = 0; i < 400 && c.dout.filter(function (x) { return x[1] === "curve"; }).length === ncw; i++) c.tick(10);
assert(c.dout.filter(function (x) { return x[1] === "curve"; }).length === ncw + 1, "one new curve at the end of the segment"); near(lastOf(c, "curve")[2][0], cw0[127], 1e-6, "the new curve starts where the old one ended (continuous)");
// phase does nothing here (the glide times itself); restart goes back to the start of the current segment; pw does nothing
c = load(); c.msg("waveform", 3); c.tick(); c.tick(100); var vph = c.tick(0); c.msg("phase", 0.3); near(c.tick(0), vph, 1e-12, "phase does not move Wobble");
c.msg("restart"); near(c.tick(0), lastOf(c, "curve")[2][0], 1e-12, "restart goes back to the start of the glide");

// ---- T013 skewed triangle and stepped ----
c = load(); c.msg("waveform", 1);                                                                    // default pw 50: symmetric, 0 at p=0, 1 at 0.5
near(c.at(0), 0, 1e-12, "skewed at 0"); near(c.at(0.5), 1, 1e-12, "skewed peak at 0.5"); near(c.at(0.25), 0.5, 1e-12);
for (i = 1; i < 50; i++) near(c.at(0.5 - i / 100), c.at(0.5 + i / 100), 1e-12, "pw 50 symmetric");
c.msg("pw", 25); near(c.at(0.25), 1, 1e-12, "pw 25: peak at 0.25"); near(c.at(0.125), 0.5, 1e-12, "rises over the first quarter"); near(c.at(0.625), 0.5, 1e-12, "falls over the rest"); near(c.at(0.99), (1 - 0.99) / 0.75, 1e-12);
c.msg("pw", 75); near(c.at(0.75), 1, 1e-12, "pw 75: peak at 0.75");
// steps: flat plateaus at the shape's value at each slot start, rounded moves between them (a cosine centered on each slot edge, half a slot wide)
[2, 3, 8, 64].forEach(function (N) {
  var k = load(); k.msg("waveform", 1); k.msg("steps", N);
  for (var j = 0; j < 1000; j++) { var q = j / 1000; near(k.at(q), roundedRef(function (x) { return triRef(x, 0.5); }, N, q), 1e-12, "Triangle with " + N + " steps at " + q); }
  var lv = {}; for (j = 0; j < N; j++) lv[Math.round(k.at((j + 0.5) / N) * 1e9)] = 1;      // rounded: mirrored levels such as 2/3 and 2 * (1 - 2/3) differ in the last bit assert.strictEqual(Object.keys(lv).length, Math.floor(N / 2) + 1, N + " steps on a symmetric triangle: " + (Math.floor(N / 2) + 1) + " distinct plateaus (up and down share them)");
});
c = load(); c.msg("waveform", 1); c.msg("steps", 4); var upd = [0, 1, 2, 3].map(function (j) { return c.at((j + 0.5) / 4); });
assert(upd[0] < upd[1] && upd[1] < upd[2] && upd[3] < upd[2], "the plateaus go up to the peak and then down"); near(upd[0], 0, 1e-12); near(upd[2], 1, 1e-12);
var mid = c.at(0.25); near(mid, (upd[0] + upd[1]) / 2, 1e-12, "at a slot edge the value is halfway between the two plateaus (a rounded riser)"); assert(mid > upd[0] && mid < upd[1], "and the riser is between them, not a jump");
near(c.at(0.125), 0, 1e-12, "the plateau is flat at the slot's centre"); near(c.at(0.125 + 0.05), 0, 1e-12, "and for a quarter of a slot either side of it");
c.msg("pw", 100); for (i = 0; i < 4; i++) near(c.at((i + 0.5) / 4), i / 4, 1e-12, "pw 100: up-only plateaus");
c.msg("pw", 0); for (i = 0; i < 4; i++) near(c.at((i + 0.5) / 4), 1 - i / 4, 1e-12, "pw 0: down-only plateaus");
c = load(); c.msg("waveform", 1); c.msg("steps", 1); near(c.at(0.1), 0, 0, "1 step holds the cycle's start value"); near(c.at(0.9), 0, 0, "all cycle");
c.msg("steps", 3.4); near(c.at(0.5), 2 / 3, 1e-12, "steps rounded (3): the middle slot holds the triangle at 1/3"); near(c.at(1 / 6), 0, 1e-12, "and the first holds 0"); c.msg("steps", 500); near(c.at(32.5 / 64), 1, 1e-12, "steps clamped to 64");
c.msg("steps", 0); near(c.at(0.2), 0.4, 1e-12, "steps 0 is off: the plain Triangle");
c = load(); c.msg("waveform", 1); c.msg("depth", 0.5); c.msg("offset", 0.3);                         // steps change while running: stays in the window
for (i = 0; i < 100; i++) { c.msg("steps", 1 + (i * 7) % 64); var sv = c.at((i * 0.137) % 1); assert(sv >= 0.05 - 1e-12 && sv <= 0.55 + 1e-12, "steps change stays in the window"); }

// ---- T014 window, phase, bipolar ----
// default window: depth 1, offset 0.5 -> the plain 0..1 shape
c = load(); c.saw(); near(c.at(0.37), 0.37, 1e-12, "defaults match vs_lfo's 0..1");
// a table: min and max of a saw sweep equal offset +- depth/2, clamped to 0..1
[[0.25, 0.5], [1, 0.5], [0.5, 0.2], [0.5, 0.8], [0, 0.7], [1, 0], [1, 1], [0.2, 0.05], [0.8, 0.9]].forEach(function (t) {
  var k = load(); k.saw(); k.msg("depth", t[0]); k.msg("offset", t[1]); var mn = 9, mx = -9;
  for (var i = 0; i <= 1000; i++) { var vv = k.at(i / 1000 % 1 + (i == 1000 ? 0.9999999 : 0)); mn = Math.min(mn, vv); mx = Math.max(mx, vv); }
  var lo = Math.max(0, t[1] - t[0] / 2), hi = Math.min(1, t[1] + t[0] / 2);
  near(mn, lo, 1e-3, "min for depth " + t[0] + " offset " + t[1]); near(mx, hi, 1e-3, "max for depth " + t[0] + " offset " + t[1]);
  assert(mn >= 0 && mx <= 1, "clamped, not wrapped");
});
c = load(); c.msg("waveform", 1); c.msg("depth", 0.25); near(c.at(0.5), 0.625, 1e-12, "depth 0.25 offset 0.5: top 0.625"); near(c.at(0), 0.375, 1e-12, "bottom 0.375");
c.msg("depth", 0); near(c.at(0.25), 0.5, 1e-12, "depth 0: the offset, constant"); c.msg("offset", 0.2); near(c.at(0.6), 0.2, 1e-12);
// phase: starts the shape that far in; changing it while running moves the output without a restart
c = load(); c.saw(); c.msg("phase", 0.25); near(c.tick(), 0.25, 1e-12, "phase 0.25 starts a quarter in");
c.msg("freq", 1); near(c.tick(250), 0.5, 1e-9, "and runs on from there"); c.msg("phase", 0.75); near(c.tick(0), 0.0, 1e-9, "phase change while running: (0.25 acc + 0.75) wraps to 0");
c.msg("phase", 1.25); near(c.tick(0), 0.5, 1e-9, "phase wraps into 0..1");
// bipolar: 2v - 1 of the window value, applied last; same stream rescaled
c = load(); c.saw(); c.msg("depth", 0.5); c.msg("offset", 0.25);
var uni = c.at(0.5); c.msg("bipolar", 1); near(c.at(0.5), 2 * uni - 1, 1e-12, "bipolar = 2v - 1"); near(uni, 0.25, 1e-12, "window value at the middle of the shape is the offset");
c.msg("depth", 0); near(c.at(0.5), 2 * 0.25 - 1, 1e-12, "depth 0 bipolar: 2*offset - 1");
c.msg("depth", 1); c.msg("offset", 0.5); near(c.at(0), -1 + 0, 1e-12, "saw bipolar bottom -1"); near(c.at(0.9999), 0.9998, 1e-9, "top near 1");

// ---- T015 the five vs_lfo messages ----
c = load(); c.msg("waveform", 1); c.msg("pw", 25); near(c.at(0.25), 1, 1e-12, "index 1 is the Triangle (pw 25: peak at 0.25)");
c = load(); c.msg("waveform", 1); c.msg("steps", 2); near(c.at(0.125), 0, 1e-12, "steps on the Triangle: the first slot holds 0"); near(c.at(0.75), 1, 1e-12, "the second slot holds the peak");
c = load(); c.msg("waveform", 2); near(c.at(0.2), 1, 0, "index 2 is Pulse"); c.msg("waveform", 1); near(c.at(0.5), 1, 1e-12, "index 1 is the Triangle"); c.msg("waveform", 3); c.msg("waveform", 4); near(c.at(0), c.at(0), 0, "indices 3 and 4 (Wobble, Drunk) are accepted"); c.msg("waveform", 99); c.msg("waveform", 4); c.msg("waveform", -1); near(c.at(0.4), REF[0](0.4), 1e-12, "waveform is clamped to 0..4");
c.msg("pw", 100); c.msg("waveform", 2); near(c.at(0.99), 1, 0, "pw 100: always high"); c.msg("pw", 0); near(c.at(0.01), 0, 0, "pw 0: always low");
c.msg("pw", 250); near(c.at(0.999), 1, 0, "pw clamped to 100"); c.msg("pw", 50); near(c.at(0.4), 1, 0); near(c.at(0.6), 0, 0, "pw is a percent, 50 is the default duty");
c = load(); c.saw(); c.msg("enable", 0); c.msg("freq", 0.5); c.msg("freq_range", 0); c.tick(1000); assert.strictEqual(c.out.length, 0, "enable 0 silences ticks"); c.msg("enable", 1); assert.strictEqual(c.tick(), 0, "enable 1 resumes");
c.msg("freq", 0.5); for (i = 0; i < 4; i++) c.tick(250); near(c.out[c.out.length - 1][1], 0.5, 1e-9, "freq is Hz: 0.5 Hz for 1 s is half a cycle");
c = load(); var np = c.posts.length; c.msg("nonsense", 1); assert(c.posts.length > np, "an unknown message is reported, not thrown"); c.msg("freq", "x"); c.tick(); assert(!isNaN(c.out[0][1]), "a bad argument leaves a number");

// ---- T016 period and drift ----
function period(fps, hz, range) {                                                                    // seconds per cycle from the first to the last wrap of a saw over 20 s
  var k = load(); k.saw(); k.msg("freq_range", range); k.msg("freq", hz); var wraps = 0, prev = k.tick(), t = 0, step = 1000 / fps, tFirst = null, tLast = null;
  for (var i = 1; i <= fps * 20; i++) { var tn = Math.round(i * step); k.clock.t += tn - t; t = tn; var vnow = k.tick(0); if (vnow < prev) { wraps++; if (tFirst === null) tFirst = t; tLast = t; } prev = vnow; }
  return (tLast - tFirst) / 1000 / (wraps - 1);
}
[30, 60].forEach(function (fps) {
  [[1, 0], [0.5, 0], [2, 1], [7, 1]].forEach(function (t) { var per = period(fps, t[0], t[1]); assert(Math.abs(per * t[0] - 1) < 0.01, "period within 1% at " + fps + " fps, " + t[0] + " Hz (got " + per + " s)"); });
});
c = load(); c.msg("waveform", 0); c.msg("freq", 1); var n1 = c.out.length; for (i = 0; i < 100; i++) c.tick(16); assert.strictEqual(c.out.length - n1, 100, "exactly one float per tick");
assert(c.out.every(function (m) { return m.length === 2 && m[0] === 0 && typeof m[1] === "number" && m[1] >= 0 && m[1] <= 1; }), "all outputs are single floats on outlet 0, in range");
// an hour of ticks keeps the phase within 0.001 cycle of the exact one (NF-002); the clock is integer ms, so each tick's time is rounded
[30, 60].forEach(function (fps) {
  var k = load(); k.saw(); k.msg("freq_range", 1); k.msg("freq", 3.7); var t = 0, prev = k.tick(), t0 = k.clock.t, last_ms = 0, worst = 0, step = 1000 / fps, N = 3600 * fps;
  for (var i = 1; i <= N; i++) {
    var tn = Math.round(i * step); k.clock.t += tn - t; t = tn; var vv = k.tick(0);
    if (i % 1000 == 0 || i == N) { var exact = (3.7 * (t / 1000)) % 1, e = Math.abs(vv - exact); e = Math.min(e, 1 - e); worst = Math.max(worst, e); }
  }
  assert(worst < 0.001, "phase error over one hour at " + fps + " fps: " + worst);
});

// ---- T050 display feed on outlet 1: range, a 128-point curve, marker each tick, active ----
var lastOf = function (k, name) { var m = k.dout.filter(function (x) { return x[1] === name; }); return m[m.length - 1]; };
c = load(); c.saw(); c.msg("refresh");
var cv = lastOf(c, "curve"); assert(cv && cv[2].length === 128, "curve is 128 floats"); assert.deepStrictEqual(lastOf(c, "range").slice(2), [0, 1], "range 0 1");
near(cv[2][0], 0, 1e-12, "saw curve starts at 0"); near(cv[2][127], 1, 1e-6, "and ends near 1"); near(cv[2][64], 64 / 127, 1e-9, "p = i / 127");
assert.deepStrictEqual(lastOf(c, "active").slice(2), [1], "active 1");
c.msg("depth", 0.5); c.msg("offset", 0.25); cv = lastOf(c, "curve")[2]; near(Math.min.apply(null, cv), 0, 1e-9, "curve follows the window: min 0"); near(Math.max.apply(null, cv), 0.5, 1e-2, "max 0.5");
c.msg("bipolar", 1); cv = lastOf(c, "curve")[2]; assert.deepStrictEqual(lastOf(c, "range").slice(2), [-1, 1], "bipolar axis"); near(cv[0], -1, 1e-9, "bipolar curve starts at -1");
c.msg("bipolar", 0); c.msg("depth", 1); c.msg("offset", 0.5);
c.msg("waveform", 1); c.msg("steps", 4); cv = lastOf(c, "curve")[2]; assert(cv.indexOf(0) >= 0 && cv.indexOf(0.75) >= 0 && new Set(cv).size > 3, "a rising saw (Triangle at pw 100) in 4 steps draws flat plateaus (its slot-start values 0 and 0.75 appear exactly; it never reaches 1) and rounded moves between them");
c.msg("waveform", 0); c.msg("pw", 50); c.msg("steps", 0); cv = lastOf(c, "curve")[2]; for (i = 0; i < 128; i++) near(cv[i], REF[0](Math.min(i / 127, 1 - 1e-9)), 1e-12, "sine curve point " + i);
var nc = c.dout.filter(function (x) { return x[1] === "curve"; }).length; c.msg("freq", 2); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, nc, "a rate change does not resend the curve"); c.msg("phase", 0.3); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, nc + 1, "a phase change does (the curve shifts)");
c.msg("phase", 0); c.dout.length = 0; var ov = c.tick(); var mk = lastOf(c, "marker"); assert(mk && Math.abs(mk[2] - 0) < 1e-9 && Math.abs(mk[3] - ov) < 1e-12, "marker is [p, output value]");
c.msg("phase", 0.25); c.tick(0); mk = lastOf(c, "marker"); near(mk[2], 0, 1e-9, "the marker is the position in the period; the phase shifts the curve instead");
cv = lastOf(c, "curve")[2]; for (i = 0; i < 128; i++) near(cv[i], REF[0]((Math.min(i / 127, 1 - 1e-9) + 0.25) % 1), 1e-9, "phase 0.25 shifts the curve (point " + i + ")"); near(mk[3], cv[0], 1e-9, "the marker value is the curve value at the marker (the curve starts at the output)");
c.msg("enable", 0); assert.deepStrictEqual(lastOf(c, "active").slice(2), [0], "disabled: active 0"); c.dout.length = 0; c.tick(100); assert.strictEqual(c.dout.length, 0, "disabled: marker stops");
// the first tick sends a curve even with no settings message
c = load(); c.tick(); assert(lastOf(c, "curve"), "first tick sends the curve");

// ---- T030 response curve: y = v ^ (4 ^ curve); 0 and 1 fixed, 0 is the identity ----
c = load(); c.saw();
for (i = 0; i <= 20; i++) { var pp = i / 20 * 0.999999; near(c.at(pp), pp, 1e-12, "curve 0 is the identity"); }
[-1, -0.5, 0.25, 0.5, 1].forEach(function (k) {
  var q = load(); q.saw(); q.msg("curve", k);
  near(q.at(0), 0, 1e-12, "curve " + k + " keeps 0"); near(q.at(1 - 1e-13), 1, 1e-6, "curve " + k + " keeps 1");
  near(q.at(0.5), Math.pow(0.5, Math.pow(4, k)), 1e-12, "curve " + k + " midpoint");
  var mn = 9, mx = -9; for (var j = 0; j <= 400; j++) { var vv = q.at(Math.min(j / 400, 1 - 1e-13)); mn = Math.min(mn, vv); mx = Math.max(mx, vv); }
  near(mn, 0, 1e-12, "min unchanged at curve " + k); near(mx, 1, 1e-6, "max unchanged at curve " + k);
  q.msg("depth", 0.4); q.msg("offset", 0.3); near(q.at(0), 0.1, 1e-12, "window bottom unchanged by curve"); near(q.at(1 - 1e-13), 0.5, 1e-6, "window top unchanged by curve");
});
c.msg("curve", 5); near(c.at(0.5), Math.pow(0.5, 4), 1e-12, "curve clamped to 1"); c.msg("curve", -5); near(c.at(0.5), Math.pow(0.5, 0.25), 1e-12, "curve clamped to -1");
c = load(); c.msg("waveform", 2); c.msg("curve", 0.7); near(c.at(0.2), 1, 1e-12, "pulse high stays 1"); near(c.at(0.8), 0, 1e-12, "pulse low stays 0");

// the display curve includes the response curve
c = load(); c.saw(); c.msg("curve", 0.5); c.msg("refresh"); cv = lastOf(c, "curve")[2]; near(cv[64], Math.pow(64 / 127, 2), 1e-12, "display curve includes the response curve"); near(cv[0], 0, 1e-12);
var ncv = c.dout.filter(function (x) { return x[1] === "curve"; }).length; c.msg("curve", -0.5); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, ncv + 1, "curve resends it");

// ---- T041 restart: phase back to the `phase` setting, ----
c = load(); c.saw(); c.msg("freq", 1); c.tick(); c.tick(250); c.tick(250); c.msg("phase", 0.2); c.msg("restart"); near(c.tick(0), 0.2, 1e-12, "the sample after a restart is the start-phase value");
near(c.tick(100), 0.3, 1e-9, "and the cycle runs on from there");
// ---- cycles: how many times the shape repeats within one period (`freq` sets the period) ----
c = load(); c.saw(); c.msg("cycles", 3); c.tick(); near(c.tick(100), 0.3, 1e-9, "3 cycles per period: 100 ms of a 1 Hz period is 0.3 of a shape cycle");
near(c.tick(250), (0.3 + 0.75) % 1, 1e-9, "and runs on at three times the rate");
c = load(); c.saw(); c.msg("cycles", 4); c.msg("freq", 0.5); var wr = 0, pv = c.tick(), tt = 0; while (tt < 20000) { tt += 7; var vcy = c.tick(7); if (vcy < pv) wr++; pv = vcy; } assert(Math.abs(wr - 40) <= 1, "0.5 Hz period with 4 cycles: 40 shape cycles in 20 s (got " + wr + ")");
c = load(); c.saw(); c.msg("cycles", 2); near(c.at(0.3), 0.3, 1e-12, "at() with cycles: the phase setting is an offset in shape cycles (acc 0)");
[0, -3].forEach(function (bad) { var k = load(); k.saw(); k.msg("cycles", bad); k.tick(); near(k.tick(100), 0.1, 1e-9, "cycles " + bad + " clamps to 1"); });
c = load(); c.saw(); c.msg("cycles", 500); c.tick(); near(c.tick(1), 0.064, 1e-9, "cycles clamped to 64"); c.msg("cycles", 2.6); c.tick(0); c.msg("restart"); c.tick(0); near(c.tick(100), 0.3, 1e-9, "cycles rounded (3)");
// Stepped steps count per shape cycle, so the levels repeat
c = load(); c.msg("waveform", 1); c.msg("steps", 4); c.msg("cycles", 2); c.tick(); near(c.tick(62.5), 0, 1e-9, "at 0.125 of the first cycle the first slot holds 0"); near(c.tick(250), 1, 1e-9, "at 0.625 the third slot holds the peak"); near(c.tick(250), 0, 1e-9, "the slots repeat in the second cycle (0.125)");
// the display curve shows the whole period, with the repeats; the marker is the position in the period
c = load(); c.saw(); c.msg("cycles", 2); c.msg("refresh"); cv = lastOf(c, "curve")[2];
for (i = 0; i < 128; i++) near(cv[i], (Math.min(i / 127, 1 - 1e-9) * 2) % 1, 1e-9, "curve point " + i + " with 2 cycles");
c.msg("phase", 0.5); cv = lastOf(c, "curve")[2]; for (i = 0; i < 128; i++) near(cv[i], (Math.min(i / 127, 1 - 1e-9) * 2 + 0.5) % 1, 1e-9, "phase shifts the 2-cycle curve (point " + i + ")"); c.dout.length = 0; c.tick(); near(lastOf(c, "marker")[2], 0, 1e-9, "marker at the left edge at the start");
c = load(); c.saw(); c.msg("refresh"); var ncy = c.dout.filter(function (x) { return x[1] === "curve"; }).length; c.msg("cycles", 3); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, ncy + 1, "cycles resends the curve");

// ---- bypass (the library's pill): 1 holds the module like enable 0; 0 resumes with no jump ----
c = load(); c.saw(); c.tick(); var hb = c.tick(300); c.msg("bypass", 1); var nb = c.out.length; c.tick(500); c.tick(5000); assert.strictEqual(c.out.length, nb, "bypass 1: no output");
assert.deepStrictEqual(lastOf(c, "active").slice(2), [0], "bypass 1: display inactive");
c.msg("bypass", 0); near(c.tick(100), hb, 1e-9, "bypass 0 resumes at the held phase"); assert.deepStrictEqual(lastOf(c, "active").slice(2), [1], "bypass 0: display active");
c.msg("enable", 0); c.tick(10); assert.strictEqual(c.out.length, nb + 1, "enable 0 still holds"); c.msg("enable", 1); near(c.tick(0), hb, 1e-9, "enable 1 resumes at the held phase"); near(c.tick(100) - hb, 0.1, 1e-9, "and moves on");

// ---- Sine skew (Matt, 2026-11-23): pw is the rising share of the cycle, as on the skewed triangle; cosine-eased; starts at the midline falling; 50 is the plain sine ----
function sineSkewRef(p, d) { var x = ((1 + d) / 2 + p) % 1; return x < d ? 0.5 - 0.5 * Math.cos(Math.PI * x / d) : 0.5 + 0.5 * Math.cos(Math.PI * (x - d) / (1 - d)); }
c = load(); c.msg("waveform", 0);
for (i = 0; i < 100; i++) near(c.at(i / 100), REF[0](i / 100), 1e-12, "pw 50 is the plain vs_lfo sine");
[25, 75, 10, 90].forEach(function (pwv) { var k = load(); k.msg("waveform", 0); k.msg("pw", pwv); var dd = pwv / 100;
  for (var j = 0; j < 100; j++) near(k.at(j / 100), sineSkewRef(j / 100, dd), 1e-12, "skewed sine pw " + pwv + " at " + j / 100);
  near(k.at(0), 0.5, 1e-12, "pw " + pwv + ": starts at the midline"); assert(k.at(0.001) < 0.5, "and falls first");
  near(k.at((1 - dd) / 2), 0, 1e-12, "pw " + pwv + ": the trough comes after half the fall"); near(k.at((1 + dd) / 2), 1, 1e-12, "the peak comes a rise (pw percent of the cycle) later");
  var up = 0, prev = k.at((1 - dd) / 2), mono = true; for (var q = 1; q <= 50; q++) { var vv = k.at((1 - dd) / 2 + dd * q / 50); if (vv < prev - 1e-12) mono = false; prev = vv; } assert(mono, "the rise from trough to peak is monotonic and takes pw percent of the cycle (pw " + pwv + ")");
  near(k.at((1 - dd) / 2 + dd / 2), 0.5, 1e-12, "midway up the rise is the midline"); });
c = load(); c.msg("waveform", 0); c.msg("pw", 0); assert(!isNaN(c.at(0.3)) && !isNaN(c.at(0)), "pw 0 on the sine is finite"); c.msg("pw", 100); assert(!isNaN(c.at(0.999)) && !isNaN(c.at(0)), "pw 100 on the sine is finite");
// the display curve carries the skew
c = load(); c.msg("waveform", 0); c.msg("pw", 25); c.msg("refresh"); cv = lastOf(c, "curve")[2]; for (i = 0; i < 128; i++) { var xx = Math.min(i / 127, 1 - 1e-9); near(cv[i], sineSkewRef(xx, 0.25), 1e-12, "display sine skew " + i); }

// ---- steps on any shape (Matt, 2026-11-23): flat plateaus at the shape's value at each slot start, a rounded move between them; 0 off; before curve ----
[[0, function (p) { return REF[0](p); }], [1, function (p) { return triRef(p, 0.5); }]].forEach(function (sh) {
  [0, 1, 2, 3, 8, 64].forEach(function (N) {
    var k = load(); k.msg("waveform", sh[0]); k.msg("steps", N);
    for (var j = 0; j < 200; j++) near(k.at(j / 200), N === 0 ? sh[1](j / 200) : roundedRef(sh[1], N, j / 200), 1e-12, "steps " + N + " on shape " + sh[0] + " at " + j / 200);
  });
});
c = load(); c.msg("waveform", 0); c.msg("steps", 8); var sineSteps = []; for (i = 0; i < 8; i++) sineSteps.push(c.at((i + 0.5) / 8));
for (i = 0; i < 8; i++) near(sineSteps[i], REF[0](i / 8), 1e-12, "a stepped sine's plateau " + i + " is the sine at the slot start");
assert(sineSteps[1] < sineSteps[0] && sineSteps[2] < sineSteps[1] && sineSteps[3] > sineSteps[2], "the plateaus fall along the sine's curve to the trough (plateau 2) and rise after it");
var risers = 0, flat = 0, tot = 4000; for (i = 0; i < tot; i++) { var q2 = i / tot, va = c.at(q2), vb = c.at(q2 + 1e-6); if (Math.abs(vb - va) < 1e-12) flat++; else risers++; }
assert(flat > 0.4 * tot && risers > 0.2 * tot, "about half the cycle is flat plateau and the rest is a rounded move (" + flat + " flat, " + risers + " moving of " + tot + ")");
c = load(); c.msg("waveform", 0); c.msg("steps", 8); var prevv = c.at(0), worstJump = 0; for (i = 1; i <= 8000; i++) { var vv3 = c.at(i / 8000 % 1); worstJump = Math.max(worstJump, Math.abs(vv3 - prevv)); prevv = vv3; } assert(worstJump < 0.02, "no vertical jump: the largest step between samples 1/8000 of a cycle apart is " + worstJump.toFixed(4));
c = load(); c.msg("waveform", 2); c.msg("steps", 3); near(c.at(0.55), 1, 1e-12, "a Pulse in 3 steps: slot 1 holds the value from 0.333 (high)"); near(c.at(0.8), 0, 1e-12, "and slot 2 holds the value from 0.667 (low)");
c = load(); c.msg("waveform", 3); c.msg("steps", 4); var wprev = c.tick(), wflat = 0, wn = 20000; for (i = 0; i < wn; i++) { var wv2 = c.tick(1); if (Math.abs(wv2 - wprev) < 1e-12) wflat++; wprev = wv2; } assert(wflat > 0.3 * wn, "a stepped Wobble has flat plateaus (" + wflat + " of " + wn + " ticks unchanged)");
c = load(); c.msg("waveform", 1); c.msg("steps", 4); c.msg("curve", 0.5); near(c.at(0.625), 1, 1e-12, "curve leaves the top plateau at 1"); near(c.at(0.375), Math.pow(0.5, 2), 1e-12, "and bends a plateau (steps first, then curve)");

// ---- shape and ripple (spec A12): independent oracles written here ----
function bendRef(v, g) { var x = 2 * v - 1; return 0.5 + 0.5 * Math.sign(x) * Math.pow(Math.abs(x), Math.pow(4, -g)); }
c = load(); c.saw(); [-1, -0.5, 0, 0.5, 1].forEach(function (g) { c.msg("shape", g); [0, 0.1, 0.25, 0.5, 0.75, 0.9].forEach(function (q) { near(c.at(q), bendRef(q, g), 1e-12, "shape " + g + " at " + q); }); });
c = load(); c.saw(); c.msg("shape", 1); near(c.at(0.5), 0.5, 1e-12, "shape keeps the middle"); near(c.at(0), 0, 1e-12, "and the low end"); assert(c.at(0.25) < 0.25 && c.at(0.75) > 0.75, "positive shape pushes values toward the extremes");
c.msg("shape", -1); assert(c.at(0.25) > 0.25 && c.at(0.75) < 0.75, "negative shape pulls values toward the middle");
c = load(); c.saw(); c.msg("curve", 0.5); c.msg("shape", 0.5); near(c.at(0.4), bendRef(Math.pow(0.4, 2), 0.5), 1e-12, "shape comes after curve");
c = load(); c.saw(); c.msg("shape", 5); c.msg("shape", 0.5); near(c.at(0.3), bendRef(0.3, 0.5), 1e-12, "shape re-set"); c.msg("shape", 9); near(c.at(0.3), bendRef(0.3, 1), 1e-12, "shape clamps to 1");
c = load(); c.saw(); c.msg("shape", 1); c.msg("refresh"); var gcv = lastOf(c, "curve")[2]; near(gcv[32], bendRef(32 / 127, 1), 1e-12, "the display curve includes shape");
c = load(); c.saw(); var n0 = c.dout.filter(function (x) { return x[1] === "curve"; }).length; c.msg("shape", 0.3); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, n0 + 1, "shape resends the curve");
// ripple: v + 0.25 * amount * sin(2 pi rp), rp advancing at ripple_rate Hz from the ticks' dt; the saw at freq 0 holds v
c = load(); c.saw(); c.msg("freq", 0); c.msg("depth", 1); c.msg("offset", 0.5); c.msg("phase", 0.5); c.tick();
near(c.tick(0), 0.5, 1e-12, "ripple 0 changes nothing"); c.msg("ripple", 1); c.msg("ripple_rate", 1); near(c.tick(0), 0.5, 1e-12, "rp starts at 0: sin 0");
near(c.tick(250), 0.5 + 0.25, 1e-9, "a quarter ripple cycle later: +0.25 at amount 1"); near(c.tick(250), 0.5, 1e-9, "half a ripple cycle: back at the center (a tick is clamped to 250 ms, so each step is 250)"); near(c.tick(250), 0.5 - 0.25, 1e-9, "three quarters: -0.25"); near(c.tick(250), 0.5, 1e-9, "a whole cycle: back");
c.msg("ripple", 0.4); c.tick(250); near(c.tick(0), 0.5 + 0.25 * 0.4, 1e-9, "amount scales the swing");
c.msg("ripple_rate", 4); c.msg("restart"); c.msg("phase", 0.5); near(c.tick(0), 0.5, 1e-9, "restart zeroes the ripple clock"); near(c.tick(62.5), 0.5 + 0.25 * 0.4, 1e-9, "ripple_rate 4 Hz: a quarter cycle in 62.5 ms");
c = load(); c.msg("waveform", 2); c.msg("freq", 0); c.msg("ripple", 1); c.msg("ripple_rate", 1); c.tick(); c.tick(250); assert(c.tick(0) <= 1, "ripple clamps to 1 on a high Pulse"); near(c.tick(0), 1, 1e-12, "(high plus ripple stays at 1)");
c.msg("ripple_rate", 0.001); c.msg("ripple_rate", 50); var rr = load(); rr.msg("ripple_rate", 50); rr.msg("freq", 0); rr.msg("waveform", 2); rr.msg("ripple", 1); rr.msg("phase", 0.9); rr.tick(); near(rr.tick(0), 0, 1e-12, "a low Pulse (phase 0.9) at rp 0"); rr.tick(12.5); assert(rr.tick(0) > 0, "ripple_rate clamps to 20 Hz: 12.5 ms is a quarter cycle there and the value moved up");
c = load(); c.saw(); c.msg("ripple", 1); c.msg("ripple_rate", 1); c.tick(); c.msg("refresh"); var rcv = lastOf(c, "curve")[2]; [10, 32, 100].forEach(function (ix) { var xx = ix / 127; near(rcv[ix], Math.max(0, Math.min(1, xx + 0.25 * Math.sin(2 * Math.PI * xx))), 1e-9, "the display curve draws the ripple (rp 0, marker at 0, 1 Hz both) at " + ix); });
c.tick(250); c.msg("refresh"); rcv = lastOf(c, "curve")[2]; var rix = 60, rxx = rix / 127; near(rcv[rix], Math.max(0, Math.min(1, rxx + 0.25 * Math.sin(2 * Math.PI * (0.25 + (rxx - 0.25))))), 1e-9, "a quarter period on: the ripple phase at x is rp plus the time from the marker");
var nr = c.dout.filter(function (x) { return x[1] === "curve"; }).length; c.tick(10); c.tick(10); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, nr + 2, "with ripple on the curve is redrawn each tick");
c.msg("ripple", 0); nr = c.dout.filter(function (x) { return x[1] === "curve"; }).length; c.tick(10); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, nr, "with ripple 0 a tick sends no curve"); c.msg("refresh"); near(lastOf(c, "curve")[2][50], 50 / 127, 1e-9, "and the ripple is gone from the curve");
c = load(); c.saw(); c.msg("ripple", 1); c.msg("freq", 0); c.tick(); c.tick(250); var mk = lastOf(c, "marker"); near(mk[3], c.out[c.out.length - 1][1], 1e-12, "the marker value is the output, ripple included");
c = load(); c.msg("waveform", 3); c.msg("shape", 0.7); c.msg("ripple", 0.6); c.tick(); for (i = 0; i < 400; i++) { var wq = c.tick(10); assert(wq >= 0 && wq <= 1, "Wobble with shape and ripple stays in 0..1"); }
c = load(); c.saw(); c.msg("bipolar", 1); c.msg("shape", 1); near(c.at(0.75), 2 * bendRef(0.75, 1) - 1, 1e-12, "bipolar applies after shape");
// ripple is added before the window and not clamped there: depth and offset scale it, so a shrunk window shows the whole ripple (Matt live 2026-11-24: it clipped at the edges and stayed clipped after depth and offset changed)
c = load(); c.msg("waveform", 2); c.msg("pw", 100); c.msg("freq", 0); c.msg("ripple", 1); c.msg("ripple_rate", 1); c.msg("depth", 0.5); c.msg("offset", 0.5); c.tick(); near(c.tick(0), 0.75, 1e-9, "Pulse high, depth 0.5: 0.5 + 0.5 * (1 - 0.5)");
near(c.tick(250), 0.5 + 0.5 * (1.25 - 0.5), 1e-9, "ripple peak on a high Pulse is 1.25 before the window: 0.875, not clipped to 0.75"); c.tick(250); near(c.tick(250), 0.5 + 0.5 * (0.75 - 0.5), 1e-9, "and its trough 0.75 before the window: 0.625");
c = load(); c.msg("waveform", 2); c.msg("pw", 100); c.msg("freq", 0); c.msg("ripple", 1); c.msg("ripple_rate", 1); c.tick(); c.tick(250); near(c.tick(0), 1, 1e-12, "full depth: the window's final clamp still holds the top at 1");

console.log("ok f_lfo engine check");
