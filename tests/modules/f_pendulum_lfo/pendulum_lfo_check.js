// node pendulum_lfo_check.js : offline check of package/javascript/f_pendulum_lfo.js under a tiny Max-js shim and a fake clock (tasks.md T010 to T017).
// Tier 1 only. The oracle for the motion is golden.json, written by gen_golden.py from tests/modules/pendulum_field/pf_mirror.py (float64 RK4);
// the sources, window and encoding are checked against formulas written here, independently of the engine. Offline only: Max's own js handling is not covered.
var fs = require("fs"), vm = require("vm"), path = require("path"), assert = require("assert");
var DEG = 180 / Math.PI;

function load() {
  var o = [[], [], [], [], []], posts = [], clock = {t: 1000000};
  function FakeDate() { this.getTime = function () { return clock.t; }; }
  var ctx = {outlet: function () { var a = Array.prototype.slice.call(arguments); o[a[0]].push(a.slice(1)); },
             post: function () { posts.push(Array.prototype.slice.call(arguments).join("")); },
             arrayfromargs: function (x) { return Array.prototype.slice.call(x); }, Date: FakeDate, Math: Math, messagename: ""};
  vm.createContext(ctx);
  vm.runInContext(fs.readFileSync(path.join(__dirname, "../../../package/javascript/f_pendulum_lfo.js"), "utf8"), ctx);
  ctx.o = o; ctx.posts = posts; ctx.clock = clock;
  ctx.msg = function (n) { ctx.messagename = n; ctx.anything.apply(ctx, Array.prototype.slice.call(arguments, 1)); };
  ctx.tick = function (ms) { if (ms) clock.t += ms; var n = o[0].length; ctx.msg("tick"); return o[0].length > n ? o[0][o[0].length - 1][0] : null; };
  ctx.steps = function (n) { for (var i = 0; i < n; i++) ctx.tick(20); };            // at speed 50: 20 ms is exactly one step
  ctx.dump = function () { var n = o[2].length; ctx.msg("dump"); var d = o[2][o[2].length - 1]; assert.strictEqual(d[0], "dump"); return {t1: d[1], t2: d[2], w1: d[3], w2: d[4], n: d[5]}; };
  ctx.last = function (i, name) { var m = o[i].filter(function (x) { return x[0] === name; }); return m[m.length - 1]; };
  return ctx;
}
var near = function (a, b, tol, what) { assert(Math.abs(a - b) <= (tol || 1e-9), (what || "") + ": expected " + b + " got " + a + " (tol " + tol + ")"); };
function tanhRef(x) { return (Math.exp(x) - Math.exp(-x)) / (Math.exp(x) + Math.exp(-x)); }

// ---- T011 skeleton: one float and one list per tick, the dt clamp, steps from the accumulator ----
var c = load();
assert.strictEqual(c.o[0].length, 0, "nothing before a tick");
var v0 = c.tick(); assert(Array.isArray(v0) && v0.length === 4 && v0.every(function (x) { return typeof x === "number" && !isNaN(x); }), "first tick gives a list of four numbers");
assert.strictEqual(c.o[0].length, 1, "one list on outlet 0 per tick"); assert.strictEqual(c.o[1].length, 1, "one matrix list per tick");
assert.strictEqual(c.dump().n, 0, "the first tick has dt 0: no step");
c = load(); c.msg("speed", 50); c.tick(); c.tick(5000); assert.strictEqual(c.dump().n, 12, "a 5 s stall is clamped to 250 ms: 12 steps at 50 steps/s (12.5, fraction kept)");
c = load(); c.msg("speed", 500); c.tick(); c.tick(5000); assert.strictEqual(c.dump().n, 50, "speed clamps to 200: 250 ms is 50 steps (under the cap of 64)");
c = load(); c.msg("speed", 0); c.tick(); var z0 = c.dump(); c.tick(1000); c.tick(1000); var z1 = c.dump(); assert.deepStrictEqual(z1, z0, "speed 0 holds the state");
c = load(); c.msg("speed", 30); c.tick(); for (var i = 0; i < 10; i++) c.tick(20); assert.strictEqual(c.dump().n, 6, "the fraction carries: 10 ticks of 0.6 steps are 6 steps");
c = load(); c.msg("speed", 100); c.tick(); c.tick(10); c.tick(10); assert.strictEqual(c.dump().n, 2, "100 steps/s: 10 ms is one step");

// ---- T012 the integrator against the oracle (golden.json) ----
var G = JSON.parse(fs.readFileSync(path.join(__dirname, "golden.json"), "utf8")), skipped = [], checkedN = 0;
G.cases.forEach(function (cs) {
  if (cs.start[2] !== 0 || cs.start[3] !== 0) { skipped.push(cs.name + " (starts with speed; no message sets a speed)"); return; }
  var e = load(); e.msg("speed", 50); e.msg("theta1", cs.start[0] * DEG); e.msg("theta2", cs.start[1] * DEG); e.tick();
  var k = 0;
  G.check_steps.forEach(function (target) {
    var cp = cs.checkpoints[String(target)]; e.steps(target - k); k = target;
    var d = e.dump(); assert.strictEqual(d.n, target, cs.name + ": step count");
    if (!cp.checked) { skipped.push(cs.name + " at " + target + " steps (past its chaos horizon, tol " + cp.tol.toExponential(1) + ")"); return; }
    near(Math.sin(d.t1), cp.s1, cp.tol, cs.name + " sin th1 @" + target); near(Math.cos(d.t1), cp.c1, cp.tol, cs.name + " cos th1 @" + target);
    near(Math.sin(d.t2), cp.s2, cp.tol, cs.name + " sin th2 @" + target); near(Math.cos(d.t2), cp.c2, cp.tol, cs.name + " cos th2 @" + target);
    near(d.w1, cp.w1, cp.tol, cs.name + " w1 @" + target); near(d.w2, cp.w2, cp.tol, cs.name + " w2 @" + target);
    var E = d.w1 * d.w1 + 0.5 * d.w2 * d.w2 + d.w1 * d.w2 * Math.cos(d.t1 - d.t2) - 2 * Math.cos(d.t1) - Math.cos(d.t2);
    near(E, cp.E, Math.max(cp.tol, 1e-9), cs.name + " energy @" + target); checkedN++;
  });
  if (cs.name === "far_angles_calm") assert(Math.abs(e.dump().t1) <= 4, "the far start was reduced by a shared multiple of 2 pi (|th1| = " + Math.abs(e.dump().t1) + ")");
  if (cs.name === "both_zero") { var dz = e.dump(); assert(dz.t1 === 0 && dz.t2 === 0 && dz.w1 === 0 && dz.w2 === 0, "both-zero start stays at rest"); near(e.tick(20)[0], 0.5, 1e-15, "at rest the angle source is 0.5"); }
});
assert(checkedN >= 15, "golden checkpoints compared: " + checkedN);
// energy drift over 3000 steps at the default energy (the engine's own energy, no oracle)
c = load(); c.msg("speed", 50); c.tick(); var d0 = c.dump(), E0 = -2 * Math.cos(d0.t1) - Math.cos(d0.t2); c.steps(3000); var dd = c.dump();
var E1 = dd.w1 * dd.w1 + 0.5 * dd.w2 * dd.w2 + dd.w1 * dd.w2 * Math.cos(dd.t1 - dd.t2) - 2 * Math.cos(dd.t1) - Math.cos(dd.t2);
assert(Math.abs(E1 - E0) / 6 < 1e-4, "energy drift over 3000 steps at the default start: " + Math.abs(E1 - E0) / 6);
// the speed clamp: a state set past +-60 comes back to the clamp after one step
c = load(); c.msg("speed", 50); c.tick(); c.o[0].length = 0; c.V = c.V; c.V._set([0.3, 0.2, 500, -500]); c.tick(20); var dc = c.dump(); assert(Math.abs(dc.w1) <= 60 && Math.abs(dc.w2) <= 60, "speeds clamp at +-60");

// ---- T013 the four sources, map, the speed encoding, the list on outlet 0 ----
function srcs(e) { var l = e.o[1][e.o[1].length - 1][0]; return [l[1], l[2], l[3], l[0]]; }     // list is src3 src0 src1 src2
c = load(); c.msg("speed", 0); c.msg("depth", 1); c.msg("offset", 0.5);
c.V._set([0, 0, 0, 0]); c.tick(); var s = srcs(c); near(s[0], 0.5, 1e-12, "sin map at theta 0"); near(s[2], 0.5, 1e-12, "speed 0 maps to 0.5");
c.V._set([Math.PI / 2, -Math.PI / 2, 4, -4]); c.tick(20); s = srcs(c);
near(s[0], 1, 1e-12, "sin map at +90 degrees"); near(s[1], 0, 1e-12, "sin map at -90 degrees"); near(s[2], 0.5 + 0.5 * tanhRef(1), 1e-12, "w1 = 4 -> 0.5 + 0.5 tanh(1)"); near(s[3], 0.5 - 0.5 * tanhRef(1), 1e-12, "w2 = -4");
c.V._set([0, 0, 1e6, -1e6]); c.tick(20); s = srcs(c); near(s[2], 1, 1e-12, "a huge speed saturates at 1"); near(s[3], 0, 1e-12, "and -1e6 at 0");     // 1e6 is clamped by the integrator only when stepping (speed 0 here: no step)
c.msg("map", 1); c.V._set([Math.PI / 2, -Math.PI / 2, 0, 0]); c.tick(20); s = srcs(c);
near(s[0], 0.25, 1e-12, "wrapped map at +90 degrees"); near(s[1], 0.75, 1e-12, "wrapped map at -90 degrees (wraps to 0.75)");
c.V._set([Math.PI, 3 * Math.PI, 0, 0]); c.tick(20); s = srcs(c); near(s[0], 0.5, 1e-12, "wrapped map at pi"); near(s[1], 0.5, 1e-12, "wrapped map is periodic (3 pi)");
c.V._set([-Math.PI / 2, 5 * Math.PI, 0, 0]); c.tick(20); s = srcs(c); near(s[0], 0.75, 1e-12, "wrapped map of angle 1 below zero"); near(s[1], 0.5, 1e-12, "wrapped map of angle 2 above 2 pi");
c.V._set([2 * Math.PI - 1e-9, 0, 0, 0]); c.tick(20); s = srcs(c); assert(s[0] > 0.999999 && s[1] === 0, "wrapped map jumps at the boundary by design (spec D2)");
c.msg("map", 0); c.V._set([0.9, 0.2, 1.2, -0.7]); c.tick(20); s = srcs(c);
var outl = c.tick(0); for (var src = 0; src < 4; src++) near(outl[src], s[src], 1e-12, "outlet 0's list carries source " + src + " in the order angle 1, angle 2, speed 1, speed 2");
var matl = c.o[1][c.o[1].length - 1][0]; assert.strictEqual(JSON.stringify([matl[1], matl[2], matl[3], matl[0]]), JSON.stringify(outl), "outlet 1's matrix list is the same four values in ARGB order (alpha first)");
// the gray texture's value (js outlet 4, a float): the windowed source the `source` message chose, angle 1 by default
near(c.o[4][c.o[4].length - 1][0], s[0], 1e-12, "outlet 4 carries angle 1 by default");
for (var sc = 0; sc < 4; sc++) { c.msg("source", sc); c.tick(0); near(c.o[4][c.o[4].length - 1][0], s[sc], 1e-12, "outlet 4 carries source " + sc); }
assert.strictEqual(c.o[4].length, c.o[0].length, "one gray value per tick");
var np = c.posts.length; c.msg("source", 7); c.msg("source", "x"); c.msg("source"); assert.strictEqual(c.posts.length, np + 3, "bad source messages are ignored with a console line each");
c.msg("source", 3); c.tick(0); near(c.o[4][c.o[4].length - 1][0], s[3], 1e-12, "source is still 3 after bad messages"); c.msg("source", 0);

// ---- T014 the window and bipolar ----
c = load(); c.msg("speed", 0); c.V._set([0.9, 0.2, 1.2, -0.7]); c.msg("depth", 0); c.msg("offset", 0.3); c.tick(); s = srcs(c);
s.forEach(function (v, i) { near(v, 0.3, 1e-12, "depth 0 gives a constant at offset, source " + i); });
c.msg("depth", 0.5); c.msg("offset", 0.5); c.V._set([Math.PI / 2, 0, 0, 0]); c.tick(20); s = srcs(c); near(s[0], 0.5 + 0.5 * (1 - 0.5), 1e-12, "window: offset + depth * (v - 0.5)");
c.msg("depth", 1); c.msg("offset", 1); c.tick(20); s = srcs(c); near(s[0], 1, 1e-12, "the window clamps at 1"); c.msg("offset", 0); c.V._set([-Math.PI / 2, 0, 0, 0]); c.tick(20); s = srcs(c); near(s[0], 0, 1e-12, "and at 0");
c.msg("offset", 0.5); c.msg("bipolar", 1); c.V._set([Math.PI / 2, -Math.PI / 2, 4, -4]); c.tick(20); s = srcs(c);
near(s[0], 1, 1e-12, "bipolar: +1"); near(s[1], -1, 1e-12, "bipolar: -1"); near(s[2], 2 * (0.5 + 0.5 * tanhRef(1)) - 1, 1e-12, "bipolar applies to the speeds too");
var rg = c.last(2, "range"); assert.deepStrictEqual([rg[1], rg[2]], [-1, 1], "range -1 1 when bipolar"); c.msg("bipolar", 0); rg = c.last(2, "range"); assert.deepStrictEqual([rg[1], rg[2]], [0, 1], "range 0 1 otherwise");

// ---- T015 restart, theta, energy ----
c = load(); c.msg("energy", 0.3); c.msg("energy", 0.8);
var th = Math.acos(-0.6) * DEG; near(c.last(3, "theta1")[1], th, 1e-9, "energy 0.8 echoes theta1 = acos(-0.6)"); near(c.last(3, "theta2")[1], th, 1e-9, "and theta2");
c.msg("energy", 0); near(c.last(3, "theta1")[1], 0, 1e-9, "energy 0 is 0 degrees"); c.msg("energy", 1); near(c.last(3, "theta1")[1], 180, 1e-9, "energy 1 is 180 degrees");
c.msg("theta1", 90); c.msg("theta2", 0); near(c.last(3, "energy")[1], (3 - 0 - 1) / 6, 1e-12, "energy read back after theta messages: (3 - 2 cos th1 - cos th2) / 6");
c.msg("energy", 0.4); c.msg("theta1", 126.8698976); near(c.last(3, "energy")[1], (3 - 2 * Math.cos(126.8698976 / DEG) - Math.cos(Math.acos(1 - 0.8))) / 6, 1e-9, "the readback uses the current theta2");
// a repeated value is ignored, so the panel's echo loop ends: energy -> echo thetas -> the same thetas back; theta1 -> echo energy -> the same energy back
c = load(); c.msg("speed", 50); c.tick(); c.steps(7); var ne = c.o[3].length;
c.msg("theta1", c.last(3, "theta1") ? c.last(3, "theta1")[1] : 126.86989764584402); assert.strictEqual(c.dump().n, 7, "a theta1 that repeats the current value does not restart");
c.msg("energy", 0.8); assert.strictEqual(c.dump().n, 7, "an energy equal to the current one does not restart"); assert.strictEqual(c.o[3].length, ne, "and sends no echo");
c.msg("theta1", 100); c.steps(3); var ee = c.last(3, "energy")[1]; c.msg("energy", ee); assert.strictEqual(c.dump().n, 3, "the energy echoed after a theta change, sent back, does not restart or reset the angles");
near(c.dump().t1, 100 / DEG, 0.01, "theta1 still near 100 degrees after the echo came back (three steps of motion)"); near(c.dump().t2, Math.acos(-0.6), 0.01, "theta2 untouched (three steps of motion)");
c.msg("energy", 0.5); assert.strictEqual(c.dump().n, 0, "a different energy restarts"); near(c.dump().t2, Math.acos(0), 1e-12, "and sets both arms");
c = load(); c.msg("speed", 50); c.tick(); c.steps(200); var runA = c.o[0].map(function (x) { return x[0]; }).slice(); assert.strictEqual(c.dump().n, 200);
c.msg("restart"); var dr = c.dump(); assert(dr.n === 0 && dr.w1 === 0 && dr.w2 === 0, "restart zeroes the step count and the speeds"); near(dr.t1, Math.acos(-0.6), 1e-12, "and returns to the start angles");
c.o[0].length = 0; c.tick(); c.steps(200); var runB = c.o[0].map(function (x) { return x[0]; });
runA = runA.slice(1, 202); runB = runB.slice(1, 202); assert.deepStrictEqual(runB, runA, "two runs from the same start give identical outputs, bit for bit");
c.steps(50); c.msg("theta1", 100); assert.strictEqual(c.dump().n, 0, "a theta message restarts"); c.steps(5); c.msg("energy", 0.5); assert.strictEqual(c.dump().n, 0, "an energy message restarts");

// the display is told to forget its history when the engine restarts by message
c = load(); c.msg("speed", 50); c.tick(); var ncl = c.o[2].filter(function (x) { return x[0] === "clear"; }).length;
c.msg("restart"); c.msg("theta1", 50); c.msg("theta2", 20); c.msg("energy", 0.2); assert.strictEqual(c.o[2].filter(function (x) { return x[0] === "clear"; }).length, ncl + 4, "restart, theta1, theta2 and energy each send `clear` to the display");
c.msg("energy", 0.2); assert.strictEqual(c.o[2].filter(function (x) { return x[0] === "clear"; }).length, ncl + 4, "a repeated value sends none");
// ---- T016 enable, bypass, display messages ----
c = load(); c.msg("speed", 50); c.tick(); c.steps(5); var nb = c.o[0].length; c.msg("enable", 0); c.tick(20); c.tick(20); assert.strictEqual(c.o[0].length, nb, "enable 0: no output");
assert.deepStrictEqual(c.last(2, "active").slice(1), [0], "active 0 sent"); var dh = c.dump(); c.tick(5000); c.msg("enable", 1); c.tick(5000); assert.strictEqual(c.dump().n, dh.n, "re-enabling: the first tick has dt 0, no jump");
assert.deepStrictEqual(c.last(2, "active").slice(1), [1], "active 1 sent"); c.tick(20); assert.strictEqual(c.dump().n, dh.n + 1, "then it runs again");
c.msg("bypass", 1); nb = c.o[0].length; c.tick(20); assert.strictEqual(c.o[0].length, nb, "bypass 1 holds"); c.msg("bypass", 0); c.tick(5000); c.tick(20); assert.strictEqual(c.dump().n, dh.n + 2, "bypass 0 resumes");
c = load(); c.msg("speed", 50); c.msg("energy", 0.8); c.tick(); c.tick(20); var st = c.last(2, "state"); assert.strictEqual(st.length, 7, "state has th1 th2 and four sources");
var dm = c.dump(); near(st[1], dm.t1, 0, "state th1"); near(st[2], dm.t2, 0, "state th2"); var lst = c.o[1][c.o[1].length - 1][0]; near(st[3], lst[1], 0, "state s0"); near(st[6], lst[0], 0, "state s3 (the list's alpha)");
assert.strictEqual(lst.length, 4, "the list has four numbers"); assert.strictEqual(c.o[0][c.o[0].length - 1][0][0], st[3], "outlet 0's list starts with source 0");
c.msg("refresh"); assert(c.last(2, "range") && c.last(2, "active") && c.last(3, "energy") && c.last(3, "theta1"), "refresh resends range, active and the echoes");
np = c.posts.length; c.msg("speed", "fast"); c.msg("energy"); c.msg("nonsense", 1); assert.strictEqual(c.posts.length, np + 3, "a non-number or unknown message is ignored with a console line");
c.msg("speed", 50); assert.strictEqual(c.dump().n >= 0, true);

// ---- T017 twin by two engines ----
function twinRun(maxSteps) {
  var a = load(), b = load(); [a, b].forEach(function (e) { e.msg("speed", 50); }); b.msg("theta1", Math.acos(-0.6) * DEG + 1e-6);          // the default start is energy 0.8 a.tick(); b.tick();
  var t3 = null, t01 = null, first = 0, i, da, db, df;
  for (i = 1; i <= maxSteps; i++) {
    a.tick(20); b.tick(20); da = a.dump(); db = b.dump(); df = Math.max(Math.abs(da.t1 - db.t1), Math.abs(da.t2 - db.t2));
    if (t3 === null && df > 1e-3) t3 = i; if (t01 === null && df > 0.1) { t01 = i; break; }
  }
  return {t3: t3, t01: t01};
}
var tw = twinRun(20000);
assert(tw.t3 !== null && tw.t01 !== null, "twin: a 1e-6 degree start offset grows past 0.1 within 20000 steps (measured: " + JSON.stringify(tw) + ")");
assert(tw.t3 > 100, "twin: the pair stays within 1e-3 for the first 100 steps");
console.log("twin (energy 0.8, theta1 offset 1e-6 degrees, 50 steps/s): exceeds 1e-3 at step " + tw.t3 + ", exceeds 0.1 at step " + tw.t01);
console.log("golden checkpoints compared: " + checkedN + "; skipped: " + skipped.length); skipped.forEach(function (x) { console.log("  skipped " + x); });
console.log("ok f_pendulum_lfo engine check");
