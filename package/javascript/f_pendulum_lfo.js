// f_pendulum_lfo.js -- CPU engine of f_pendulum_lfo: a double pendulum stepped each `tick`, four sources from its state.
// Spec: .specify/stable/f_pendulum_lfo/spec.md; plan: .specify/stable/f_pendulum_lfo/plan.md (ADR-1 to ADR-6). Pattern of f_lfo.js (message dispatch, dt clamp, enable).
//
// Inlet 0 messages:
//   tick                  one draw tick: dt from the clock (clamped to 250 ms), acc += dt * speed, n = floor(acc) RK4 steps (at most 64), then output
//   enable 0|1, bypass 0|1   off (bypass 1): tick does nothing and the last output stays; on: resumes with no jump (the first tick has dt 0)
//   speed <steps/s>       0 to 200, default 100; one step is DT = 0.02 time units (g = l = m = 1)
//   energy <0..1>         sets both start angles to acos(1 - 2 e) and restarts; echoes theta1 and theta2 (degrees) on outlet 3
//   theta1, theta2 <deg>  start angles, -180 to 180 (any number is taken); restarts; echoes `energy` on outlet 3
//                         (energy, theta1 and theta2 do nothing when the value repeats the current one: the echoes come back through the panel)
//   restart               back to the start angles, speeds 0, step count 0, accumulator 0
//   source <0..3>         which value the gray texture carries: 0 angle 1, 1 angle 2, 2 speed 1, 3 speed 2
//   map <0|1>             angle sources: 0 is 0.5 + 0.5 sin(theta), 1 is the wrapped angle theta / 2 pi mod 1
//   depth <0..1>, offset <0..1>, bipolar <0|1>   the f_lfo window on all four sources: offset + depth * (v - 0.5), clamped; bipolar 2v - 1
//   refresh               resend the display state and the panel echoes;   dump   one `dump` line on outlet 2 (test and debug hook)
// Outlets: 0 a list of the four values `angle1 angle2 speed1 speed2` (after the window); 4 a float, the value the `source` message chose (the patcher makes it the gray texture); 1 list `a r g b` for the 1x1 ARGB matrix = src3 src0 src1 src2 (alpha carries speed 2); 2 display
//   (`state th1 th2 s0 s1 s2 s3`, `active 0|1`, `range lo hi`, `clear` (a restart by message), `dump th1 th2 w1 w2 steps`); 3 panel echoes (`theta1 <deg>`, `theta2 <deg>`, `energy <e>`).
// Speeds 2 and 3 are 0.5 + 0.5 tanh(w / 4), the encoding of f_pendulum_field's outlet 1. The equations are the field's (pf_mirror.accel and rk4).
inlets = 1; outlets = 5;
function anything() {
  try { V.anything(messagename, arrayfromargs(arguments)); }
  catch (e) { post("f_pendulum_lfo: error handling '" + messagename + "': " + e + "\n"); }
}
var V = (function () {
var DT = 0.02, DT_MAX = 250, MAX_STEPS = 64, W_MAX = 60, W_REF = 4, RED = 1000, TWO_PI = 2 * Math.PI, DEG = 180 / Math.PI;
var S = {enable: 1, speed: 100, source: 0, theta1: 126.86989764584402, theta2: 126.86989764584402, map: 0, depth: 1, offset: 0.5, bipolar: 0};
var y = [0, 0, 0, 0], acc = 0, steps = 0, last = null;

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function now() { return (new Date()).getTime(); }
function num(a, d) { var v = a.length ? Number(a[0]) : NaN; return isNaN(v) ? d : v; }
function tanh(x) { if (x > 20) return 1; if (x < -20) return -1; var e = Math.exp(2 * x); return (e - 1) / (e + 1); }

function accel(t1, t2, w1, w2) {                              // the mass-matrix form of the field's plan, "Equations of motion"
  var s1 = Math.sin(t1), c1 = Math.cos(t1), s2 = Math.sin(t2), c2 = Math.cos(t2);
  var sd = s1 * c2 - c1 * s2, cd = c1 * c2 + s1 * s2;
  var r1 = -w2 * w2 * sd - 2 * s1, r2 = w1 * w1 * sd - s2, det = 2 - cd * cd;
  return [(r1 - cd * r2) / det, (2 * r2 - cd * r1) / det];
}
function deriv(s) { var a = accel(s[0], s[1], s[2], s[3]); return [s[2], s[3], a[0], a[1]]; }
function axpy(s, h, k) { return [s[0] + h * k[0], s[1] + h * k[1], s[2] + h * k[2], s[3] + h * k[3]]; }
function rk4(s) {
  var h = DT / 2, k1 = deriv(s), k2 = deriv(axpy(s, h, k1)), k3 = deriv(axpy(s, h, k2)), k4 = deriv(axpy(s, DT, k3)), d = DT / 6, o = [], i;
  for (i = 0; i < 4; i++) o.push(s[i] + d * (k1[i] + 2 * k2[i] + 2 * k3[i] + k4[i]));
  return o;
}

function restart() {
  y = [S.theta1 / DEG, S.theta2 / DEG, 0, 0]; acc = 0; steps = 0;
}
function restartMsg() { restart(); outlet(2, "clear"); }          // a restart by message tells the display to forget its history (the load-time restart is silent)
function energyOf() { return clamp((3 - 2 * Math.cos(S.theta1 / DEG) - Math.cos(S.theta2 / DEG)) / 6, 0, 1); }
function echoAngles() { outlet(3, "theta1", S.theta1); outlet(3, "theta2", S.theta2); }
function echoEnergy() { outlet(3, "energy", energyOf()); }

function sources() {                                          // the four raw sources, 0..1, before the window
  var a, b;
  if (S.map) { a = y[0] / TWO_PI; a -= Math.floor(a); b = y[1] / TWO_PI; b -= Math.floor(b); }
  else { a = 0.5 + 0.5 * Math.sin(y[0]); b = 0.5 + 0.5 * Math.sin(y[1]); }
  return [a, b, 0.5 + 0.5 * tanh(y[2] / W_REF), 0.5 + 0.5 * tanh(y[3] / W_REF)];
}
function windowed(v) { var w = clamp(S.offset + S.depth * (v - 0.5), 0, 1); return S.bipolar ? 2 * w - 1 : w; }

function sendRange() { if (S.bipolar) outlet(2, "range", -1, 1); else outlet(2, "range", 0, 1); }
function sendOut(emitDisplay) {
  var r = sources(), w = [windowed(r[0]), windowed(r[1]), windowed(r[2]), windowed(r[3])];
  outlet(1, [w[3], w[0], w[1], w[2]]);
  outlet(4, w[S.source]);
  outlet(0, w);
  if (emitDisplay !== false) outlet(2, "state", y[0], y[1], w[0], w[1], w[2], w[3]);
}

function reduce() {                                           // a shared 2 pi multiple leaves every sin, cos and difference unchanged (plan ADR-3)
  if (Math.abs(y[0]) > RED || Math.abs(y[1]) > RED) { var k = Math.round(y[0] / TWO_PI) * TWO_PI; y[0] -= k; y[1] -= k; }
}
function tick() {
  if (!S.enable) return;
  var t = now(), dt = last === null ? 0 : clamp(t - last, 0, DT_MAX);
  last = t;
  acc += dt / 1000 * S.speed;
  var n = Math.min(Math.floor(acc + 1e-9), MAX_STEPS), i;
  for (i = 0; i < n; i++) { y = rk4(y); y[2] = clamp(y[2], -W_MAX, W_MAX); y[3] = clamp(y[3], -W_MAX, W_MAX); }
  steps += n;
  acc -= Math.floor(acc + 1e-9);                              // keep the fraction; a backlog beyond the cap is dropped, not queued
  reduce();
  sendOut();
}

var NUMERIC = {enable: 1, bypass: 1, speed: 1, theta1: 1, theta2: 1, energy: 1, source: 1, map: 1, depth: 1, offset: 1, bipolar: 1};
function anything_(name, a) {
  if (NUMERIC[name] === 1 && (a.length < 1 || isNaN(Number(a[0])))) { post("f_pendulum_lfo: '" + name + "' needs a number\n"); return; }
  switch (name) {
    case "tick": tick(); break;
    case "enable": S.enable = num(a, 1) ? 1 : 0; if (!S.enable) last = null; outlet(2, "active", S.enable); break;
    case "bypass": S.enable = num(a, 0) ? 0 : 1; if (!S.enable) last = null; outlet(2, "active", S.enable); break;
    case "speed": S.speed = clamp(num(a, 100), 0, 200); break;
    // a message that repeats the current value is ignored (no restart, no echo): the panel feeds the echoes back into its controls, so this ends the loop
    case "theta1": var v1 = Number(a[0]); if (Math.abs(v1 - S.theta1) < 1e-9) break; S.theta1 = v1; restartMsg(); echoEnergy(); break;
    case "theta2": var v2 = Number(a[0]); if (Math.abs(v2 - S.theta2) < 1e-9) break; S.theta2 = v2; restartMsg(); echoEnergy(); break;
    case "energy": var e = clamp(Number(a[0]), 0, 1); if (Math.abs(e - energyOf()) < 1e-6) break; S.theta1 = S.theta2 = Math.acos(1 - 2 * e) * DEG; restartMsg(); echoAngles(); break;
    case "restart": restartMsg(); break;
    case "source": var sv = Math.round(Number(a[0])); if (sv < 0 || sv > 3) { post("f_pendulum_lfo: source must be 0 to 3\n"); break; } S.source = sv; break;
    case "map": S.map = num(a, 0) ? 1 : 0; break;
    case "depth": S.depth = clamp(num(a, 1), 0, 1); break;
    case "offset": S.offset = clamp(num(a, 0.5), 0, 1); break;
    case "bipolar": S.bipolar = num(a, 0) ? 1 : 0; sendRange(); break;
    case "refresh": sendRange(); outlet(2, "active", S.enable); echoAngles(); echoEnergy(); sendOut(); return;
    case "dump": outlet(2, "dump", y[0], y[1], y[2], y[3], steps); return;
    default: post("f_pendulum_lfo: unknown message '" + name + "'\n");
  }
}
restart();
return {anything: anything_, _set: function (st) { y = st.slice(0, 4); }};   // _set: a test hook, not reachable by a message
})();
