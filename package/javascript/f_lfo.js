// f_lfo.js -- CPU engine of f_lfo: one float per `tick`. Spec: .specify/f_lfo/spec.md; plan: .specify/f_lfo/plan.md (ADR-3, ADR-4).
//
// Inlet 0 messages (Phase 1; later phases add curve, smoothing, note values, restart, jitter):
//   tick                          one draw tick: advance the phase by the measured time, send the float out of outlet 0
//   enable 0|1                    off: tick does nothing, the last value stays; on: resumes with no jump (first tick after enabling has dt 0)
//   bypass 0|1                    the library's bypass pill: 1 is the same as enable 0 (held), 0 the same as enable 1
//   waveform 0..5                 0 Sine, 1 Triangle (pw 100 is a saw, 0 a ramp, 50 a triangle), 2 Pulse, 3 Stepped, 4 Wobble (random points, cosine glide), 5 Drunk (a bounded random walk, cosine glide). vs_lfo's Sawtooth, Ramp and S&H are gone (Matt, 2026-11-23), so the indices differ from vs_lfo's
//   freq <Hz>                     rate in Hz, clamped to the active range (freq_range 0: 0-1 Hz, 1: 0-10 Hz); the raw value is kept
//   freq_range 0|1                x1 or x10, as vs_lfo
//   pw <percent>                  0-100, default 50, as vs_lfo: Pulse duty, the Skewed triangle's rise share, and the Sine's skew (the share of the cycle its rise takes, as on the Skewed triangle); unused on the other shapes
//   steps <n>                     1-64, Stepped levels (rounded)
//   depth <0..1>, offset <0..1>   window = offset + depth * (v - 0.5), clamped to 0..1 (offset is the window's center)
//   phase <0..1>                  start offset in shape cycles; shifts the displayed curve left or right
//   curve <-1..1>                 response curve v ^ (4 ^ curve) on the 0..1 shape: 0 is the identity, 0 and 1 stay fixed (ADR-4)
//   rise <ms>, fall <ms>          one-pole smoothing after the shape and curve, before the window; 0 is off (instant), 0-5000 ms; rise applies upward, fall downward
//   rate_mode hz|note (or 0|1)   Hz from `freq`, or from a note value and the BPM sent in (never a clock)
//   note <0..26>                  index = 3 * base + type; base 0-8: 1/32, 1/16, 1/8, 1/4, 1/2, 1 bar, 2, 4, 8 bars; type 0 straight, 1 dotted (x1.5 length), 2 triplet (x2/3). Default 9 (1/4)
//   bpm <n>                       default 120; 0 or less is ignored. freq = (bpm / 60) / beats, a quarter being one beat
//   restart                       phase back to the `phase` setting; the Wobble and Drunk streams and the jitter stream reseeded from `seed` (so a restart repeats the stream); smoothing keeps its state
//   jitter <0..1>                 each cycle's length is 1 + jitter * u (u in -1..1 from a seeded stream of its own), floored at 0.1; 0 is exact
//   cycles <1..64>                how many times the shape repeats within one period (`freq` or the note sets the period, so the output rate is freq * cycles); Stepped, Wobble and Drunk follow the shape cycle; jitter is per period
//   bipolar 0|1                   2v - 1 on the final value
//   seed <int>                    seeds the Wobble, Drunk and jitter streams (and redraws the current glide)
//   refresh                       resend the display's state (curve, range, active)
// Outlet 0: the float. Outlet 1: to the jsui display (f_lfo_display.js):
//   range <lo> <hi>   the value axis (0 1, or -1 1 when bipolar), sent before a curve
//   curve <128 floats> one period of the output window (shape, `cycles`, `phase`, window, bipolar), at x = i / 127; sent on any shape-relevant
//                     change and, for Wobble and Drunk, at each new point
//   marker <x> <y>    each tick: the position in the period (0 at the left; `phase` shifts the curve, not the marker) and the output value
//   active 0|1        enable
// Shapes are 0..1 functions of the phase p in [0,1). Time comes from (new Date()).getTime(), dt clamped to 250 ms (ADR-3).
inlets = 1; outlets = 2;
var G0 = this;
function anything() {
  try { V.anything(messagename, arrayfromargs(arguments)); }
  catch (e) { post("f_lfo: error handling '" + messagename + "': " + e + "\n"); }
}
var V = (function () {
var S = {enable: 1, waveform: 0, freq: 1, freq_range: 0, pw: 50, steps: 8, depth: 1, offset: 0.5, curve: 0, rise: 0, fall: 0, rate_mode: 0, note: 9, cycles: 1, bpm: 120, jitter: 0, phase: 0, bipolar: 0, seed: 1};
var acc = 0, last = null, wa = 0, wb = 0, rng = {s: 1}, jrng = {s: 1}, cycleLen = 1, y = 0, haveY = false, out = null, needCurve = true, NPTS = 128;
var DT_MAX = 250;                                             // ms

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function now() { return (new Date()).getTime(); }
function nxt(r) { r.s = (r.s * 1664525 + 1013904223) % 4294967296; return r.s / 4294967296; }   // LCG as f_util_vary
function mul32(a, b) { return ((((a >>> 16) * b) % 65536) * 65536 + (a & 65535) * b) % 4294967296; }
var BEATS = [0.125, 0.25, 0.5, 1, 2, 4, 8, 16, 32];
function rate() {                                            // Hz: from the note and BPM, or the `freq` dial within its range
  if (S.rate_mode) { var b = BEATS[Math.floor(S.note / 3)], t = S.note % 3; if (t === 1) b *= 1.5; else if (t === 2) b *= 2 / 3; return Math.min(1000, (S.bpm / 60) / b); }
  return clamp(S.freq, 0, S.freq_range ? 10 : 1);
}
function drunk(x) {                                          // a bounded random walk: a step of up to 0.35 of the range either way, reflected at 0 and 1
  var r = x + 0.35 * (2 * nxt(rng) - 1);
  if (r < 0) r = -r;
  if (r > 1) r = 2 - r;
  return clamp(r, 0, 1);
}
function reseed() { rng = {s: mul32(S.seed >>> 0, 2654435761) || 1}; for (var i = 0; i < 3; i++) nxt(rng); wa = nxt(rng); wb = nxt(rng); jrng = {s: mul32((S.seed >>> 0) + 1013904223, 2246822519) || 1}; for (i = 0; i < 3; i++) nxt(jrng); }

function shape(p) {                                           // p in [0,1) -> 0..1
  var w = S.waveform, d = S.pw / 100, k, x;
  switch (w) {
    case 0: x = (((1 + d) / 2) + p) % 1; return x < d ? 0.5 - 0.5 * Math.cos(Math.PI * x / d) : 0.5 + 0.5 * Math.cos(Math.PI * (x - d) / (1 - d));   // a skewed sine: a cosine-eased rise over `pw` percent of the cycle (trough to peak) and fall over the rest, started at the midline on the fall so that 50 is exactly vs_lfo's sine
    case 1: return p < d ? p / d : (1 - p) / (1 - d);        // Triangle: rises over pw percent of the cycle, falls over the rest (pw 100 is a saw, 0 a ramp, 50 a symmetric triangle)
    case 2: return p < d ? 1 : 0;                              // Pulse: duty pw percent
    case 3: if (S.steps <= 1) return 0.5; k = Math.min(S.steps - 1, Math.floor(p * S.steps)); return k / (S.steps - 1);
    case 4: case 5: return wa + (wb - wa) * (0.5 - 0.5 * Math.cos(Math.PI * p));   // Wobble and Drunk: a cosine glide from this cycle's point to the next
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
function value(dt) { return windowed(smooth(shaped((acc * S.cycles + S.phase) % 1), dt)); }
function sendCurve() {                                       // the display's curve: one cycle of the output window, no phase offset
  var c = [], i;
  for (i = 0; i < NPTS; i++) c.push(windowed(shaped((Math.min(i / (NPTS - 1), 1 - 1e-9) * S.cycles + S.phase) % 1)));   // one whole period, so `cycles` repeats show; `phase` shifts it left or right
  outlet(1, "range", S.bipolar ? -1 : 0, 1);
  outlet(1, "curve", c);
  needCurve = false;
}
function sendState() { outlet(1, "active", S.enable); sendCurve(); }
function tick() {
  if (!S.enable) return;
  var t = now(), dt = last === null ? 0 : clamp(t - last, 0, DT_MAX);
  last = t;
  var f = rate(), total = acc + dt / 1000 * f / cycleLen, n = Math.floor(total), sw = Math.floor(total * S.cycles + S.phase) - Math.floor(acc * S.cycles + S.phase), i;
  acc = total - n;
  for (i = 0; i < Math.min(sw, 64); i++) {                     // Wobble and Drunk: the next point of the glide, at each shape cycle (drawn whatever the shape, so the stream does not depend on it)
    wa = wb;
    wb = S.waveform == 5 ? drunk(wa) : nxt(rng);
  }
  for (i = 0; i < Math.min(n, 64); i++)                        // jitter: the next period's length, drawn at each period wrap
    cycleLen = S.jitter > 0 ? Math.max(0.1, 1 + S.jitter * (nxt(jrng) * 2 - 1)) : 1;
  out = value(dt);
  outlet(0, out);
  if (needCurve || (sw > 0 && S.waveform >= 4)) sendCurve();
  outlet(1, "marker", acc, out);   // the position in the period; the curve is already shifted by `phase`, so the marker sits on it
}
var NOCURVE = {tick: 1, freq: 1, freq_range: 1, rise: 1, fall: 1, rate_mode: 1, note: 1, bpm: 1, jitter: 1};   // rate moves the marker only (phase shifts the curve); rise and fall are not in the curve (ADR-2)
function num(a, d) { var v = Number(a[0]); return (a[0] === undefined || isNaN(v)) ? d : v; }
function anything_(name, a) {
  switch (name) {
    case "tick": tick(); break;
    case "enable": S.enable = num(a, 1) ? 1 : 0; if (!S.enable) last = null; break;   // re-enabling restarts the clock: no jump
    case "bypass": S.enable = num(a, 0) ? 0 : 1; if (!S.enable) last = null; break;                // the library bypass pill: 1 holds the module (same as enable 0)
    case "waveform": S.waveform = clamp(Math.round(num(a, 0)), 0, 5); break;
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
    case "rate_mode": S.rate_mode = (a[0] === "note" || Number(a[0]) === 1) ? 1 : 0; break;
    case "note": S.note = clamp(Math.round(num(a, 9)), 0, 26); break;
    case "bpm": if (num(a, 0) > 0) S.bpm = num(a, 120); break;
    case "jitter": S.jitter = clamp(num(a, 0), 0, 1); if (S.jitter === 0) cycleLen = 1; break;
    case "restart": acc = 0; cycleLen = 1; reseed(); break;
    case "cycles": S.cycles = clamp(Math.round(num(a, 1)), 1, 64); break;
    case "bipolar": S.bipolar = num(a, 0) ? 1 : 0; break;
    case "seed": S.seed = Math.round(num(a, 1)); reseed(); break;
    case "refresh": sendState(); return;
    default: post("f_lfo: unknown message '" + name + "'\n"); return;
  }
  if (name == "enable" || name == "bypass") outlet(1, "active", S.enable);
  else if (!NOCURVE[name]) sendCurve();
}
reseed();
return {anything: anything_};
})();
