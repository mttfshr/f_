// f_lfo.js -- CPU engine of f_lfo: one float per `tick`. Spec: .specify/f_lfo/spec.md; plan: .specify/f_lfo/plan.md (ADR-3, ADR-4).
//
// Inlet 0 messages (Phase 1; later phases add curve, smoothing, note values, restart, jitter):
//   tick                          one draw tick: advance the phase by the measured time, send the float out of outlet 0
//   enable 0|1                    off: tick does nothing, the last value stays; on: resumes with no jump (first tick after enabling has dt 0)
//   waveform 0..7                 0 Sine, 1 Triangle, 2 Sawtooth, 3 Ramp, 4 Pulse, 5 S&H (the vs_lfo six, same order), 6 Skewed triangle, 7 Stepped
//   freq <Hz>                     rate in Hz, clamped to the active range (freq_range 0: 0-1 Hz, 1: 0-10 Hz); the raw value is kept
//   freq_range 0|1                x1 or x10, as vs_lfo
//   pw <percent>                  0-100, default 50, as vs_lfo: Pulse duty and the Skewed triangle's rise share; unused on the other shapes
//   steps <n>                     1-64, Stepped levels (rounded)
//   depth <0..1>, offset <0..1>   window = offset + depth * (v - 0.5), clamped to 0..1 (offset is the window's center)
//   phase <0..1>                  start offset in cycles
//   curve <-1..1>                 response curve v ^ (4 ^ curve) on the 0..1 shape: 0 is the identity, 0 and 1 stay fixed (ADR-4)
//   rise <ms>, fall <ms>          one-pole smoothing after the shape and curve, before the window; 0 is off (instant), 0-5000 ms; rise applies upward, fall downward
//   bipolar 0|1                   2v - 1 on the final value
//   seed <int>                    seeds the S&H stream (and redraws the held value)
//   refresh                       resend the display's state (curve, range, active)
// Outlet 0: the float. Outlet 1: to the jsui display (f_lfo_display.js):
//   range <lo> <hi>   the value axis (0 1, or -1 1 when bipolar), sent before a curve
//   curve <128 floats> one cycle of the output window (shape, then window, then bipolar; no phase offset), at p = i / 127; sent on any shape-relevant
//                     change and, for S&H, at each new value
//   marker <p> <y>    each tick: the position in the cycle (with the phase offset) and the output value
//   active 0|1        enable
// Shapes are 0..1 functions of the phase p in [0,1). Time comes from (new Date()).getTime(), dt clamped to 250 ms (ADR-3).
inlets = 1; outlets = 2;
var G0 = this;
function anything() {
  try { V.anything(messagename, arrayfromargs(arguments)); }
  catch (e) { post("f_lfo: error handling '" + messagename + "': " + e + "\n"); }
}
var V = (function () {
var S = {enable: 1, waveform: 0, freq: 1, freq_range: 0, pw: 50, steps: 8, depth: 1, offset: 0.5, curve: 0, rise: 0, fall: 0, phase: 0, bipolar: 0, seed: 1};
var acc = 0, last = null, held = 0, rng = {s: 1}, y = 0, haveY = false, out = null, needCurve = true, NPTS = 128;
var DT_MAX = 250;                                             // ms

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function now() { return (new Date()).getTime(); }
function nxt(r) { r.s = (r.s * 1664525 + 1013904223) % 4294967296; return r.s / 4294967296; }   // LCG as f_util_vary
function mul32(a, b) { return ((((a >>> 16) * b) % 65536) * 65536 + (a & 65535) * b) % 4294967296; }
function reseed() { rng = {s: mul32(S.seed >>> 0, 2654435761) || 1}; for (var i = 0; i < 3; i++) nxt(rng); held = nxt(rng); }

function shape(p) {                                           // p in [0,1) -> 0..1
  var w = S.waveform, d = S.pw / 100, k;
  switch (w) {
    case 0: return 0.5 - 0.5 * Math.sin(2 * Math.PI * p);
    case 1: var q = (p + 0.25) % 1; return 1 - Math.abs(2 * q - 1);
    case 2: return p;
    case 3: return 1 - p;
    case 4: return p < d ? 1 : 0;
    case 5: return held;
    case 6: return p < d ? p / d : (1 - p) / (1 - d);
    case 7: if (S.steps <= 1) return 0.5; k = Math.min(S.steps - 1, Math.floor(p * S.steps)); return k / (S.steps - 1);
  }
  return 0;
}
function windowed(v) {
  v = clamp(S.offset + S.depth * (v - 0.5), 0, 1);
  return S.bipolar ? 2 * v - 1 : v;
}
function shaped(p) { var v = shape(p); return S.curve === 0 ? v : Math.pow(v, Math.pow(4, S.curve)); }   // shape, then the response curve
function smooth(target, dt) {                                // one pole, tau by direction in ms; 0 is instant; the first call starts at the target
  var tau = target > y ? S.rise : S.fall;
  if (!haveY) { y = target; haveY = true; }
  else if (tau <= 0) y = target;
  else y += (1 - Math.exp(-dt / tau)) * (target - y);
  return y;
}
function value(dt) { return windowed(smooth(shaped((acc + S.phase) % 1), dt)); }
function sendCurve() {                                       // the display's curve: one cycle of the output window, no phase offset
  var c = [], i;
  for (i = 0; i < NPTS; i++) c.push(windowed(shaped(Math.min(i / (NPTS - 1), 1 - 1e-9))));
  outlet(1, "range", S.bipolar ? -1 : 0, 1);
  outlet(1, "curve", c);
  needCurve = false;
}
function sendState() { outlet(1, "active", S.enable); sendCurve(); }
function tick() {
  if (!S.enable) return;
  var t = now(), dt = last === null ? 0 : clamp(t - last, 0, DT_MAX);
  last = t;
  var f = clamp(S.freq, 0, S.freq_range ? 10 : 1), total = acc + dt / 1000 * f, n = Math.floor(total), i;
  acc = total - n;
  for (i = 0; i < Math.min(n, 64); i++) held = nxt(rng);      // S&H: a new value each cycle
  out = value(dt);
  outlet(0, out);
  if (needCurve || (n > 0 && S.waveform == 5)) sendCurve();
  outlet(1, "marker", (acc + S.phase) % 1, out);
}
function num(a, d) { var v = Number(a[0]); return (a[0] === undefined || isNaN(v)) ? d : v; }
function anything_(name, a) {
  switch (name) {
    case "tick": tick(); break;
    case "enable": S.enable = num(a, 1) ? 1 : 0; if (!S.enable) last = null; break;   // re-enabling restarts the clock: no jump
    case "waveform": S.waveform = clamp(Math.round(num(a, 0)), 0, 7); break;
    case "freq": S.freq = Math.max(0, num(a, 1)); break;
    case "freq_range": S.freq_range = num(a, 0) ? 1 : 0; break;
    case "pw": S.pw = clamp(num(a, 50), 0, 100); break;
    case "steps": S.steps = clamp(Math.round(num(a, 8)), 1, 64); break;
    case "depth": S.depth = clamp(num(a, 1), 0, 1); break;
    case "offset": S.offset = clamp(num(a, 0.5), 0, 1); break;
    case "phase": S.phase = ((num(a, 0) % 1) + 1) % 1; break;
    case "curve": S.curve = clamp(num(a, 0), -1, 1); break;
    case "rise": S.rise = clamp(num(a, 0), 0, 5000); break;
    case "fall": S.fall = clamp(num(a, 0), 0, 5000); break;
    case "bipolar": S.bipolar = num(a, 0) ? 1 : 0; break;
    case "seed": S.seed = Math.round(num(a, 1)); reseed(); break;
    case "refresh": sendState(); return;
    default: post("f_lfo: unknown message '" + name + "'\n"); return;
  }
  if (name == "enable") outlet(1, "active", S.enable);
  else if (name != "tick" && name != "phase" && name != "freq" && name != "freq_range" && name != "rise" && name != "fall") sendCurve();   // phase and rate move the marker only; rise and fall are not in the curve (ADR-2)
}
reseed();
return {anything: anything_};
})();
