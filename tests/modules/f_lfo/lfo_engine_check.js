// node lfo_engine_check.js : offline check of package/javascript/f_lfo.js under a tiny Max-js shim and a fake clock (T010-T016).
// Tier 1 only. The shape oracle is written here, independently of the engine, from the Reference formulas in
// .specify/f_lfo/tasks.md (Phase 0 notes, read from the vs_lfo gens by Claude, offline, 2026-11-23).
var fs = require("fs"), vm = require("vm"), path = require("path"), assert = require("assert");

function load() {
  var out = [], dout = [], posts = [], clock = {t: 1000000};
  function FakeDate() { this.getTime = function () { return clock.t; }; }
  var ctx = {outlet: function () { var a = Array.prototype.slice.call(arguments); (a[0] === 0 ? out : dout).push(a); }, post: function () { posts.push(Array.prototype.slice.call(arguments).join(" ")); },
             arrayfromargs: function (x) { return Array.prototype.slice.call(x); }, Date: FakeDate, Math: Math, messagename: ""};
  vm.createContext(ctx);
  vm.runInContext(fs.readFileSync(path.join(__dirname, "../../../package/javascript/f_lfo.js"), "utf8"), ctx);
  ctx.out = out; ctx.dout = dout; ctx.posts = posts; ctx.clock = clock;
  ctx.msg = function (n) { ctx.messagename = n; ctx.anything.apply(ctx, Array.prototype.slice.call(arguments, 1)); };
  ctx.tick = function (advance_ms) { if (advance_ms) clock.t += advance_ms; var n = out.length; ctx.msg("tick"); return out.length > n ? out[out.length - 1][1] : undefined; };
  ctx.saw = function () { ctx.msg("waveform", 3); ctx.msg("pw", 100); };       // a rising saw: the Skewed triangle at pw 100
  ctx.at = function (p) { ctx.msg("phase", p); return ctx.tick(0); };         // value at phase p (dt 0 on a repeated clock reading)
  return ctx;
}
var near = function (a, b, tol, what) { assert(Math.abs(a - b) <= (tol || 1e-9), (what || "") + " expected " + b + " got " + a); };

// ---- independent oracle (tasks.md Reference formulas) ----
function sstep(x, e0, e1) { var t = Math.max(0, Math.min(1, (x - e0) / (e1 - e0))); return t * t * (3 - 2 * t); }
var REF = [
  function (p) { return 0.5 - 0.5 * Math.sin(2 * Math.PI * p); },                                   // 0 Sine, falls first from 0.5
  function (p) { var q = (p + 0.25) - Math.floor(p + 0.25); return 1 - Math.abs(2 * q - 1); },     // 1 Triangle
  function (p) { return p; },                                                                       // 2 Sawtooth rises
  function (p) { return 1 - p; },                                                                   // 3 Ramp falls
];
function refPulse(p, pwPct) { return 1 - sstep(p + 0.5 - pwPct / 100, 0.499, 0.5001); }            // 4 Pulse (the gen's smoothstep edge)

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
c = load(); c.msg("waveform", 3); c.msg("pw", 0); for (i = 0; i < 200; i++) near(c.at(i / 200), REF[3](i / 200), 1e-12, "at pw 0 it is the vs_lfo Ramp");
c = load(); c.msg("waveform", 3); for (i = 0; i < 200; i++) near(c.at(((i / 200) + 0.25) % 1), REF[1](i / 200), 1e-12, "at pw 50 it is the vs_lfo Triangle shifted a quarter cycle");
// Pulse: duty = pw percent; compared with the gen's smoothstep edge except within 0.002 of the edge (the gen's edge is about 0.0011 wide)
[50, 25, 80, 10].forEach(function (pw) {
  c = load(); c.msg("waveform", 1); c.msg("pw", pw);
  for (var i = 0; i < 400; i++) { var p = i / 400; if (Math.abs(p - pw / 100) < 0.002) continue; near(c.at(p), refPulse(p, pw), 1e-9, "pulse pw " + pw + " at " + p); assert(c.at(p) === 0 || c.at(p) === 1, "pulse is hard"); }
});
c = load(); c.msg("waveform", 1); near(c.at(0.49), 1, 0, "pulse default duty 50: high before the half"); near(c.at(0.51), 0, 0, "low after");
// pw is inert on S&H and Stepped; Sine, Pulse and the Skewed triangle take it
[2, 4].forEach(function (wv) { c = load(); c.msg("waveform", wv); var a = c.at(0.3); c.msg("pw", 20); near(c.at(0.3), a, 0, "pw inert on shape " + wv); });
// S&H: seeded PRNG, held for each cycle, new value each cycle, in 0..1, same seed same stream, other seed other stream
function shRun(seed, cycles) {                                                                       // 1 Hz, ticks of 31 ms (never lands on a cycle boundary before 31 s)
  var k = load(); k.msg("waveform", 2); if (seed !== undefined) k.msg("seed", seed);
  var byCycle = {}, T = 0; byCycle[0] = [k.tick()];
  while (T < cycles * 1000) { T += 31; var cy = Math.floor(T / 1000); (byCycle[cy] = byCycle[cy] || []).push(k.tick(31)); }
  var vals = [];
  for (var key in byCycle) { var g = byCycle[key]; assert(g.every(function (x) { return x === g[0]; }), "S&H holds within cycle " + key); vals.push(g[0]); }
  return vals;
}
var s1 = shRun(7, 12), s1b = shRun(7, 12), s2 = shRun(8, 12);
assert.deepStrictEqual(s1, s1b, "same seed, same S&H stream"); assert.notDeepStrictEqual(s1, s2, "another seed, another stream");
assert(s1.every(function (x) { return x >= 0 && x < 1; }), "S&H in 0..1"); assert(new Set(s1).size === s1.length && s1.length >= 12, "S&H draws a new value each cycle");
(function () {                                                                                     // one cycle holds one value; the next cycle changes it
  var k = load(); k.msg("waveform", 2); k.tick(); var a = k.tick(100), b = k.tick(100), d = k.tick(100);   // 1 Hz: 100 ms steps stay inside the cycle
  assert.strictEqual(a, b, "held in a cycle"); assert.strictEqual(b, d, "held in a cycle");
  for (var i = 0; i < 7; i++) k.tick(100); var e = k.tick(100); assert.notStrictEqual(a, e, "a new value after the cycle wraps");
})();

// ---- T013 skewed triangle and stepped ----
c = load(); c.msg("waveform", 3);                                                                    // default pw 50: symmetric, 0 at p=0, 1 at 0.5
near(c.at(0), 0, 1e-12, "skewed at 0"); near(c.at(0.5), 1, 1e-12, "skewed peak at 0.5"); near(c.at(0.25), 0.5, 1e-12);
for (i = 1; i < 50; i++) near(c.at(0.5 - i / 100), c.at(0.5 + i / 100), 1e-12, "pw 50 symmetric");
c.msg("pw", 25); near(c.at(0.25), 1, 1e-12, "pw 25: peak at 0.25"); near(c.at(0.125), 0.5, 1e-12, "rises over the first quarter"); near(c.at(0.625), 0.5, 1e-12, "falls over the rest"); near(c.at(0.99), (1 - 0.99) / 0.75, 1e-12);
c.msg("pw", 75); near(c.at(0.75), 1, 1e-12, "pw 75: peak at 0.75");
// stepped: N levels k/(N-1), N distinct per cycle, 1 step is 0.5
[2, 3, 8, 64].forEach(function (N) {
  var k = load(); k.msg("waveform", 4); k.msg("steps", N); var lv = {};
  for (var i = 0; i < 1000; i++) lv[k.at(i / 1000)] = 1;
  var keys = Object.keys(lv).map(Number).sort(function (a, b) { return a - b; });
  assert.strictEqual(keys.length, N, N + " distinct levels"); keys.forEach(function (x, j) { near(x, j / (N - 1), 1e-12, "level " + j + " of " + N); });
  near(k.at(0), 0, 0, "first step is 0"); near(k.at(0.999), 1, 0, "last step is 1");
});
c = load(); c.msg("waveform", 4); c.msg("steps", 1); near(c.at(0.1), 0.5, 0, "1 step is 0.5"); near(c.at(0.9), 0.5, 0, "constant");
c.msg("steps", 3.4); near(c.at(0.9), 1, 0, "steps rounded (3)"); c.msg("steps", 500); near(c.at(0.9999), 1, 0, "steps clamped to 64"); assert.strictEqual(Object.keys(function () { var o = {}; for (var i = 0; i < 2000; i++) o[c.at(i / 2000)] = 1; return o; }()).length, 64);
c.msg("steps", 0); near(c.at(0.2), 0.5, 0, "steps clamped to 1");
c = load(); c.msg("waveform", 4); c.msg("depth", 0.5); c.msg("offset", 0.3);                         // steps change while running: stays in the window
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
c = load(); c.msg("waveform", 3); c.msg("depth", 0.25); near(c.at(0.5), 0.625, 1e-12, "depth 0.25 offset 0.5: top 0.625"); near(c.at(0), 0.375, 1e-12, "bottom 0.375");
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
c = load(); c.msg("waveform", 3); c.msg("pw", 25); near(c.at(0.25), 1, 1e-12, "waveform index 3 is the Skewed triangle");
c = load(); c.msg("waveform", 4); c.msg("steps", 2); near(c.at(0.9), 1, 0, "index 4 is Stepped"); c.msg("waveform", 9); near(c.at(0.9), 1, 0, "waveform clamped to 4"); c.msg("waveform", -2); near(c.at(0.4), REF[0](0.4), 1e-12, "and to 0 (Sine)");
c = load(); c.msg("waveform", 1); near(c.at(0.2), 1, 0, "index 1 is Pulse"); c.msg("waveform", 2); c.tick(0); assert(c.at(0.2) >= 0 && c.at(0.2) < 1, "index 2 is S&H");
c.msg("pw", 100); c.msg("waveform", 1); near(c.at(0.99), 1, 0, "pw 100: always high"); c.msg("pw", 0); near(c.at(0.01), 0, 0, "pw 0: always low");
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
c.msg("waveform", 4); c.msg("steps", 4); cv = lastOf(c, "curve")[2]; assert.strictEqual(new Set(cv).size, 4, "stepped curve has 4 levels");
c.msg("waveform", 0); c.msg("pw", 50); cv = lastOf(c, "curve")[2]; for (i = 0; i < 128; i++) near(cv[i], REF[0](Math.min(i / 127, 1 - 1e-9)), 1e-12, "sine curve point " + i);
var nc = c.dout.filter(function (x) { return x[1] === "curve"; }).length; c.msg("freq", 2); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, nc, "a rate change does not resend the curve"); c.msg("phase", 0.3); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, nc + 1, "a phase change does (the curve shifts)");
c.msg("phase", 0); c.dout.length = 0; var ov = c.tick(); var mk = lastOf(c, "marker"); assert(mk && Math.abs(mk[2] - 0) < 1e-9 && Math.abs(mk[3] - ov) < 1e-12, "marker is [p, output value]");
c.msg("phase", 0.25); c.tick(0); mk = lastOf(c, "marker"); near(mk[2], 0, 1e-9, "the marker is the position in the period; the phase shifts the curve instead");
cv = lastOf(c, "curve")[2]; for (i = 0; i < 128; i++) near(cv[i], REF[0]((Math.min(i / 127, 1 - 1e-9) + 0.25) % 1), 1e-9, "phase 0.25 shifts the curve (point " + i + ")"); near(mk[3], cv[0], 1e-9, "the marker value is the curve value at the marker (the curve starts at the output)");
c.msg("enable", 0); assert.deepStrictEqual(lastOf(c, "active").slice(2), [0], "disabled: active 0"); c.dout.length = 0; c.tick(100); assert.strictEqual(c.dout.length, 0, "disabled: marker stops");
// S&H: the curve is resent when the held value changes (each cycle), and not otherwise
c = load(); c.msg("waveform", 2); c.msg("refresh"); c.tick(); var c0 = lastOf(c, "curve")[2][0]; c.tick(500); assert.strictEqual(lastOf(c, "curve")[2][0], c0, "same value within the cycle");
c.tick(250); c.tick(250); c.tick(250); assert.notStrictEqual(lastOf(c, "curve")[2][0], c0, "new S&H value sends a new curve"); assert(lastOf(c, "curve")[2].every(function (x) { return x === lastOf(c, "curve")[2][0]; }), "S&H curve is flat");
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
c = load(); c.msg("waveform", 1); c.msg("curve", 0.7); near(c.at(0.2), 1, 1e-12, "pulse high stays 1"); near(c.at(0.8), 0, 1e-12, "pulse low stays 0");

// ---- T031 smoothing: one-pole, tau = rise (up) or fall (down) in ms, on the 0..1 shape before the window ----
// a step input: Pulse with the rate at 0, the step made by moving `phase` (0.75 is low, 0.25 is high); 1 ms ticks
function stepRig(rise, fall) { var k = load(); k.msg("waveform", 1); k.msg("freq", 0); k.msg("rise", rise); k.msg("fall", fall); k.at(0.75); return k; }
function runMs(k, ms) { var v; for (var j = 0; j < ms; j++) v = k.tick(1); return v; }
c = stepRig(100, 0); c.msg("phase", 0.25); near(runMs(c, 100), 1 - Math.exp(-1), 1e-9, "rise 100 ms: 63% after 100 ms");
near(runMs(c, 100), 1 - Math.exp(-2), 1e-9, "86% after 200 ms"); c.msg("phase", 0.75); near(c.tick(0), 0, 1e-12, "fall 0: the downward edge is hard even with a rise time");
c = stepRig(0, 200); c.msg("phase", 0.25); near(c.tick(1), 1, 1e-12, "rise 0: the upward edge is hard even with a fall time");
c.msg("phase", 0.75); near(runMs(c, 200), Math.exp(-1), 1e-9, "fall 200 ms: 37% left after 200 ms");
c = stepRig(100, 300); c.msg("phase", 0.25); near(runMs(c, 100), 1 - Math.exp(-1), 1e-9, "separate times: rise"); runMs(c, 2000); near(c.tick(0), 1 - 0, 1e-6, "settles at 1");
c.msg("phase", 0.75); near(runMs(c, 300), Math.exp(-1), 1e-6, "separate times: fall");
// 0/0 is the unsmoothed shape (explicit), on every shape
[0, 3].forEach(function (wv) { var k = load(); k.msg("waveform", wv); k.msg("rise", 0); k.msg("fall", 0); k.msg("freq", 0); for (var j = 0; j < 50; j++) { var pq = j / 50; k.msg("phase", pq); var vq = k.tick(5); near(vq, wv === 0 ? REF[0](pq) : (pq < 0.5 ? 2 * pq : 2 * (1 - pq)), 1e-12, "0/0 identity on shape " + wv); } });
// times are in time, not frames: the same elapsed time gives the same value at 30 and 60 fps-like tick sizes
var sa = stepRig(100, 100), sb = stepRig(100, 100); sa.msg("phase", 0.25); sb.msg("phase", 0.25);
var va, vb; for (i = 0; i < 4; i++) va = sa.tick(25); for (i = 0; i < 10; i++) vb = sb.tick(10); near(va, vb, 1e-9, "same smoothed value for the same elapsed time");
// smoothing is on the 0..1 shape before the window: depth does not change the times
c = stepRig(100, 100); c.msg("depth", 0.5); c.msg("phase", 0.25); near(runMs(c, 100), 0.5 + 0.5 * (1 - Math.exp(-1) - 0.5), 1e-9, "window applied after smoothing");
// never leaves the window; S&H and stepped included
[2, 4].forEach(function (wv) { var k = load(); k.msg("waveform", wv); k.msg("depth", 0.3); k.msg("offset", 0.5); k.msg("freq_range", 1); k.msg("freq", 5); k.msg("rise", 50); k.msg("fall", 80);
  for (var j = 0; j < 2000; j++) { var vz = k.tick(7); assert(vz >= 0.35 - 1e-12 && vz <= 0.65 + 1e-12, "smoothed output stays in the window on shape " + wv); } });
// the smoother keeps its state across a rate change; the first tick has no smoothing to apply (y starts at the shape)
c = load(); c.msg("waveform", 2); c.msg("rise", 200); c.msg("fall", 200); c.msg("freq_range", 1); c.msg("freq", 3); for (i = 0; i < 20; i++) c.tick(10);
var yb = c.tick(0); c.msg("freq", 8); near(c.tick(0), yb, 1e-12, "no jump when the rate changes"); c.msg("freq", 3);
c = load(); c.msg("rise", 500); c.msg("fall", 500); c.saw(); near(c.tick(), 0, 1e-12, "first tick is the shape value");
c.msg("rise", -5); c.msg("fall", 99999); c.msg("waveform", 1); c.msg("freq", 0); c.at(0.25); c.msg("phase", 0.75); assert(runMs(c, 50) > 0.9, "fall clamped to 5000 ms (barely moves in 50 ms)");
// curve before smoothing: the display curve shows the curved shape, not the smoothed trace
c = load(); c.saw(); c.msg("curve", 0.5); c.msg("rise", 800); cv = lastOf(c, "curve")[2]; near(cv[64], Math.pow(64 / 127, 2), 1e-12, "display curve includes the response curve"); near(cv[0], 0, 1e-12);
var ncv = c.dout.filter(function (x) { return x[1] === "curve"; }).length; c.msg("rise", 100); c.msg("fall", 100); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, ncv, "rise and fall do not resend the curve");
c.msg("curve", -0.5); assert.strictEqual(c.dout.filter(function (x) { return x[1] === "curve"; }).length, ncv + 1, "curve resends it");

// ---- T040 note values and BPM: freq = (bpm / 60) / beats; a quarter is one beat, a bar is four; dotted x1.5 length, triplet x2/3 length ----
var NOTE_BEATS = [0.125, 0.25, 0.5, 1, 2, 4, 8, 16, 32];                                             // 1/32 .. 8 bars (the oracle, written here)
function noteFreq(bpm, idx) { var b = NOTE_BEATS[Math.floor(idx / 3)], t = idx % 3; if (t === 1) b *= 1.5; if (t === 2) b *= 2 / 3; return (bpm / 60) / b; }
[60, 90, 120, 150].forEach(function (bpm) {
  for (var idx = 0; idx < 27; idx++) {
    var k = load(); k.saw(); k.msg("rate_mode", "note"); k.msg("bpm", bpm); k.msg("note", idx); k.tick(); var vq = k.tick(10);
    near(vq, noteFreq(bpm, idx) * 0.01 % 1, 1e-9, "note " + idx + " at " + bpm + " bpm");
  }
});
c = load(); c.saw(); c.msg("rate_mode", "note"); c.msg("note", 9); c.msg("bpm", 120); c.tick(); near(c.tick(250), 0.5, 1e-9, "1/4 at 120 BPM: period 0.5 s");
c = load(); c.saw(); c.msg("rate_mode", "note"); c.tick(); near(c.tick(125), 0.25, 1e-9, "default BPM is 120 and default note 1/4");
c = load(); c.saw(); c.msg("rate_mode", 1); c.msg("bpm", 120); c.tick(); near(c.tick(100), 0.2, 1e-9, "rate_mode accepts 1"); c.msg("rate_mode", 0); c.msg("freq", 1); near(c.tick(100), 0.3, 1e-9, "rate_mode 0 is Hz again (0.2 + 0.1)");
c = load(); c.saw(); c.msg("freq", 1); c.msg("bpm", 240); c.msg("note", 20); c.tick(); near(c.tick(100), 0.1, 1e-9, "Hz mode ignores bpm and note");
c = load(); c.saw(); c.msg("rate_mode", "note"); c.msg("bpm", 120); c.msg("bpm", 0); c.msg("bpm", -30); c.tick(); near(c.tick(125), 0.25, 1e-9, "bpm 0 and negative are ignored, the last valid bpm stays");
c = load(); c.saw(); c.msg("rate_mode", "note"); c.msg("bpm", 60); c.tick(); var pa = c.tick(250); c.msg("bpm", 240); near(c.tick(0), pa, 1e-12, "a bpm change leaves the phase where it was"); near(c.tick(100) - pa, 0.4, 1e-9, "then runs at the new rate (4 Hz)");
c.msg("note", 99); c.msg("note", -4); c.tick(); assert(!isNaN(c.tick(10)), "note index clamped");

// ---- T041 restart: phase back to the `phase` setting, S&H and the streams reseeded ----
c = load(); c.saw(); c.msg("freq", 1); c.tick(); c.tick(250); c.tick(250); c.msg("phase", 0.2); c.msg("restart"); near(c.tick(0), 0.2, 1e-12, "the sample after a restart is the start-phase value");
near(c.tick(100), 0.3, 1e-9, "and the cycle runs on from there");
c = load(); c.msg("waveform", 2); c.msg("seed", 7); var fresh = c.tick(); c.tick(2000); c.tick(250); c.tick(250); c.tick(250); c.tick(250); assert(c.tick(250) !== fresh, "S&H moved on"); c.msg("restart"); near(c.tick(0), fresh, 0, "restart redraws S&H from the seeded stream (the same first value as a fresh start)");
c = load(); c.saw(); c.msg("rate_mode", "note"); c.msg("note", 9); c.msg("bpm", 120); c.msg("restart"); near(c.tick(), 0, 1e-12, "restart in note mode");
// ---- T042 jitter and seed ----
function wrapTimes(k, jit, secs, step) { var ts = [], prev = k.tick(), t = 0; while (t < secs * 1000) { t += step; var vw = k.tick(step); if (vw < prev) ts.push(t); prev = vw; } return ts; }
function intervals(ts) { var r = []; for (var j = 1; j < ts.length; j++) r.push(ts[j] - ts[j - 1]); return r; }
c = load(); c.saw(); c.msg("freq", 1); c.msg("jitter", 0); var iv0 = intervals(wrapTimes(c, 0, 40, 7)); assert(iv0.length >= 38 && iv0.every(function (x) { return Math.abs(x - 1000) <= 7; }), "jitter 0: the period is exact (to the tick size)");
c = load(); c.saw(); c.msg("freq", 1); c.msg("jitter", 0.5); c.msg("seed", 3); var iv1 = intervals(wrapTimes(c, 0.5, 60, 7));
assert(iv1.length > 30 && iv1.every(function (x) { return x >= 500 - 20 && x <= 1500 + 20; }), "jitter 0.5: each cycle is 0.5 to 1.5 times the period");
assert(Math.max.apply(null, iv1) - Math.min.apply(null, iv1) > 200, "and the periods differ from cycle to cycle");
c = load(); c.saw(); c.msg("freq", 1); c.msg("jitter", 1); c.msg("seed", 4); var iv2 = intervals(wrapTimes(c, 1, 60, 7)); assert(iv2.every(function (x) { return x >= 100 - 20 && isFinite(x); }), "jitter 1 never stalls or divides by zero (cycle factor floored at 0.1)");
function jrun(seed, jit) { var k = load(); k.saw(); k.msg("freq_range", 1); k.msg("freq", 4); k.msg("jitter", jit); if (seed !== null) k.msg("seed", seed); var o = []; k.tick(); for (var j = 0; j < 600; j++) o.push(k.tick(9)); return o; }
assert.deepStrictEqual(jrun(11, 0.6), jrun(11, 0.6), "same seed, same jittered stream"); assert.notDeepStrictEqual(jrun(11, 0.6), jrun(12, 0.6), "another seed, another stream");
assert.notDeepStrictEqual(jrun(11, 0.6), jrun(11, 0), "jitter changes the stream");
c = load(); c.saw(); c.msg("freq_range", 1); c.msg("freq", 4); c.msg("jitter", 0.6); c.msg("seed", 5); c.tick(); var A = [], B = []; for (i = 0; i < 300; i++) A.push(c.tick(9)); c.msg("restart"); for (i = 0; i < 300; i++) B.push(c.tick(9));
assert.deepStrictEqual(A, B, "with jitter and a fixed seed, a restart repeats the stream");
c = load(); c.saw(); c.msg("freq_range", 1); c.msg("freq", 4); c.msg("jitter", 0.6); c.msg("seed", 5); c.tick(); for (i = 0; i < 50; i++) c.tick(9); var sb = c.tick(0); c.msg("seed", 99); near(c.tick(0), sb, 1e-12, "a seed change mid-run does not move the output");
// jitter does not change S&H values (separate stream), and the S&H stream is the same with and without jitter
function shVals(jit) { var k = load(); k.msg("waveform", 2); k.msg("seed", 8); k.msg("jitter", jit); k.msg("freq_range", 1); k.msg("freq", 10); var o = [k.tick()]; for (var j = 0; j < 40; j++) { var vv = k.tick(23); if (vv !== o[o.length - 1]) o.push(vv); } return o; }
var sh0 = shVals(0), sh1 = shVals(0.4); assert.deepStrictEqual(sh0.slice(0, 5), sh1.slice(0, 5), "the S&H sequence of values does not depend on jitter");
c = load(); c.msg("jitter", 0.5); c.msg("jitter", 0); c.saw(); c.msg("freq", 1); c.tick(); near(c.tick(250), 0.25, 1e-9, "jitter back to 0 is exact at once");

// ---- cycles: how many times the shape repeats within one period (`freq` and the note set the period) ----
c = load(); c.saw(); c.msg("cycles", 3); c.tick(); near(c.tick(100), 0.3, 1e-9, "3 cycles per period: 100 ms of a 1 Hz period is 0.3 of a shape cycle");
near(c.tick(250), (0.3 + 0.75) % 1, 1e-9, "and runs on at three times the rate");
c = load(); c.saw(); c.msg("cycles", 4); c.msg("freq", 0.5); var wr = 0, pv = c.tick(), tt = 0; while (tt < 20000) { tt += 7; var vcy = c.tick(7); if (vcy < pv) wr++; pv = vcy; } assert(Math.abs(wr - 40) <= 1, "0.5 Hz period with 4 cycles: 40 shape cycles in 20 s (got " + wr + ")");
c = load(); c.saw(); c.msg("cycles", 2); near(c.at(0.3), 0.3, 1e-12, "at() with cycles: the phase setting is an offset in shape cycles (acc 0)");
[0, -3].forEach(function (bad) { var k = load(); k.saw(); k.msg("cycles", bad); k.tick(); near(k.tick(100), 0.1, 1e-9, "cycles " + bad + " clamps to 1"); });
c = load(); c.saw(); c.msg("cycles", 500); c.tick(); near(c.tick(1), 0.064, 1e-9, "cycles clamped to 64"); c.msg("cycles", 2.6); c.tick(0); c.msg("restart"); c.tick(0); near(c.tick(100), 0.3, 1e-9, "cycles rounded (3)");
// the period rate is still the rate: freq 0.5 with note mode too
c = load(); c.saw(); c.msg("cycles", 2); c.msg("rate_mode", "note"); c.msg("bpm", 120); c.tick(); near(c.tick(125), 0.5, 1e-9, "note mode: a 1/4 period at 120 BPM is 0.5 s, so 2 cycles per 0.5 s");
// Stepped steps count per shape cycle, so the levels repeat
c = load(); c.msg("waveform", 4); c.msg("steps", 4); c.msg("cycles", 2); c.tick(); near(c.tick(100), 0, 1e-9, "step 0 at 0.2 of the first cycle"); near(c.tick(200), 2 / 3, 1e-9, "step 2 at 0.6"); near(c.tick(300), 0, 1e-9, "the levels repeat in the second cycle (0.2)");
// S&H takes a new value at each shape cycle, not each period
c = load(); c.msg("waveform", 2); c.msg("cycles", 2); var hv = [c.tick()], tcy = 0;
while (tcy < 2000) { tcy += 31; hv.push(c.tick(31)); }
var changes = hv.filter(function (x, j) { return j > 0 && x !== hv[j - 1]; }).length; assert(changes === 3 || changes === 4, "S&H changes about every half period with 2 cycles (got " + changes + " changes in 2 s)");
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

console.log("ok f_lfo engine check");
