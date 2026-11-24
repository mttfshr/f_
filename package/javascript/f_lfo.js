// f_lfo.js -- CPU engine of f_lfo: one float per `tick`. Spec: .specify/f_lfo/spec.md; plan: .specify/f_lfo/plan.md (ADR-3, ADR-4).
//
// Inlet 0 messages (Phase 1; later phases add curve, restart):
//   tick                          one draw tick: advance the phase by the measured time, send the float out of outlet 0
//   enable 0|1                    off: tick does nothing, the last value stays; on: resumes with no jump (first tick after enabling has dt 0)
//   bypass 0|1                    the library's bypass pill: 1 is the same as enable 0 (held), 0 the same as enable 1
//   waveform 0..4                 0 Sine, 1 Triangle (pw 100 is a saw, 0 a ramp, 50 a triangle), 2 Pulse, 3 Wobble (random points, cosine glide), 4 Drunk (a bounded random walk, cosine glide). vs_lfo's Sawtooth, Ramp and S&H are gone, and Stepped is the Triangle with `steps` (Matt, 2026-11-23), so the indices differ from vs_lfo's
//   freq <Hz>                     rate in Hz, clamped to the active range (freq_range 0: 0-1 Hz, 1: 0-10 Hz); the raw value is kept
//   freq_range 0|1                x1 or x10, as vs_lfo
//   pw <percent>                  0-100, default 50, as vs_lfo: Pulse duty, the Skewed triangle's rise share, and the Sine's skew (the share of the cycle its rise takes, as on the Skewed triangle); unused on the other shapes
//   steps <0..64>                 steps per cycle, any shape: flat plateaus at the shape's value at each of n equal slot starts, with a rounded (cosine) move between them, so a stepped sine keeps its curve where it is not flat; 0 is off (the default)
//   depth <0..1>, offset <0..1>   window = offset + depth * (v - 0.5), clamped to 0..1 (offset is the window's center)
//   phase <0..1>                  start offset in shape cycles; shifts the displayed curve left or right
//   curve <-1..1>                 response curve v ^ (4 ^ curve) on the 0..1 shape: 0 is the identity, 0 and 1 stay fixed (ADR-4)
//   shape <-1..1>               symmetric bend about 0.5, after `curve`: x = 2v-1, v = 0.5 + 0.5 * sign(x) * |x| ^ (4 ^ -shape); positive pulls values toward 0 and 1, negative toward the middle, 0 is off
//   ripple <0..1>                 a sine added before the window: 0.25 * ripple * sin(2 pi rp), not clamped there (depth and offset scale it, the window's final clamp to 0..1 is the only one); 0 is off. Drawn in the display curve as the next period from the marker (the curve is redrawn every tick while ripple > 0); the marker and both outputs have it
//   ripple_rate <0.05..20>        Hz, default 4: the ripple's own free-running clock rp (independent of the period; `restart` zeroes it)
//   restart                       phase back to the `phase` setting; smoothing and the Wobble and Drunk points keep going
//   cycles <1..64>                how many times the shape repeats within one period (`freq` sets the period, so the output rate is freq * cycles); Stepped, Wobble and Drunk follow the shape cycle; jitter is per period
//   bipolar 0|1                   2v - 1 on the final value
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
var S = {enable: 1, waveform: 0, freq: 1, freq_range: 0, pw: 50, steps: 0, depth: 1, offset: 0.5, curve: 0, shape: 0, ripple: 0, ripple_rate: 4, cycles: 1, phase: 0, bipolar: 0, seed: 1};
var acc = 0, rp = 0, last = null, wa = 0, wb = 0, segPos = 0, segLen = 1, rng = {s: 1}, out = null, needCurve = true, NPTS = 128;
var DT_MAX = 250;                                             // ms

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function now() { return (new Date()).getTime(); }
function nxt(r) { r.s = (r.s * 1664525 + 1013904223) % 4294967296; return r.s / 4294967296; }   // LCG as f_util_vary
function mul32(a, b) { return ((((a >>> 16) * b) % 65536) * 65536 + (a & 65535) * b) % 4294967296; }
function rate() {                                            // Hz: the `freq` dial within its range
  return clamp(S.freq, 0, S.freq_range ? 10 : 1);
}
function drunk(x) {                                          // a bounded random walk: a step of up to 0.35 of the range either way, reflected at 0 and 1
  var r = x + 0.35 * (2 * nxt(rng) - 1);
  if (r < 0) r = -r;
  if (r > 1) r = 2 - r;
  return clamp(r, 0, 1);
}
function reseed() { S.seed = now(); rng = {s: mul32(S.seed >>> 0, 2654435761) || 1}; for (var i = 0; i < 3; i++) nxt(rng); wa = nxt(rng); wb = nxt(rng); segLen = 0.5 + nxt(rng); }   // seeded from the clock at load, so each instance wanders differently (and a test with a fixed clock repeats)

function shape(p) {                                           // p in [0,1) -> 0..1
  var w = S.waveform, d = S.pw / 100, k, x;
  switch (w) {
    case 0: x = (((1 + d) / 2) + p) % 1; return x < d ? 0.5 - 0.5 * Math.cos(Math.PI * x / d) : 0.5 + 0.5 * Math.cos(Math.PI * (x - d) / (1 - d));   // a skewed sine: a cosine-eased rise over `pw` percent of the cycle (trough to peak) and fall over the rest, started at the midline on the fall so that 50 is exactly vs_lfo's sine
    case 1: return p < d ? p / d : (1 - p) / (1 - d);        // Triangle: rises over pw percent of the cycle, falls over the rest (pw 100 is a saw, 0 a ramp, 50 a symmetric triangle)
    case 2: return p < d ? 1 : 0;                              // Pulse: duty pw percent
    case 3: case 4: return wa + (wb - wa) * (0.5 - 0.5 * Math.cos(Math.PI * p));   // Wobble and Drunk: a cosine glide from this cycle's point to the next
  }
  return 0;
}
function windowed(v) {
  v = clamp(S.offset + S.depth * (v - 0.5), 0, 1);
  return S.bipolar ? 2 * v - 1 : v;
}
var ROUND = 0.5;                                              // the share of a slot taken by the rounded move between two plateaus (the plateau is the other half)
function ease(x) { return 0.5 - 0.5 * Math.cos(Math.PI * x); }
function steppedShape(p) {                                    // `steps` slots per cycle: the shape's value at each slot start is a flat plateau; the move between plateaus is a cosine glide centered on the slot edge, so a stepped sine is rounded where it is not flat
  var N = S.steps, u = p * N, j = Math.floor(u), f = u - j, g = ROUND / 2, a = shape(j / N), b;
  if (f < g) { b = shape(((j - 1 + N) % N) / N); return b + (a - b) * ease(0.5 + f / ROUND); }
  if (f > 1 - g) { b = shape(((j + 1) % N) / N); return a + (b - a) * ease((f - (1 - g)) / ROUND); }
  return a;
}
function bend(v) {                                        // symmetric bend about 0.5: ends and the middle crossing stay, values move toward the extremes (shape > 0) or the middle (< 0)
  if (S.shape === 0) return v;
  var x = 2 * v - 1, m = Math.pow(Math.abs(x), Math.pow(4, -S.shape));
  return 0.5 + 0.5 * (x < 0 ? -m : m);
}
function shaped(p) { var v = S.steps > 0 ? steppedShape(p) : shape(p); return bend(S.curve === 0 ? v : Math.pow(v, Math.pow(4, S.curve))); }   // shape (in `steps` rounded steps if set), the response curve, then shape
function rippled(v, ph) { return S.ripple === 0 ? v : v + 0.25 * S.ripple * Math.sin(2 * Math.PI * ph); }   // the ripple: a small sine on its own clock, added before the window and NOT clamped here (v may leave 0..1), so depth and offset scale it and only the window's final clamp can cut it
function irregular() { return S.waveform >= 3; }              // Wobble and Drunk time their own segments (below)
function value() { return windowed(rippled(shaped(irregular() ? segPos / segLen : (acc * S.cycles + S.phase) % 1), rp)); }
function sendCurve() {                                       // the display's curve
  var c = [], i, x, pos = irregular() ? segPos / segLen : acc, f = rate(), span = f > 0 ? (irregular() ? segLen / (f * S.cycles) : 1 / f) : 0;   // span: seconds the display's width covers, for the ripple
  for (i = 0; i < NPTS; i++) {
    x = Math.min(i / (NPTS - 1), 1 - 1e-9);                  // Wobble and Drunk: the current glide across the whole width; the others: one whole period, so `cycles` repeats show and `phase` shifts it
    c.push(windowed(rippled(shaped(irregular() ? x : (x * S.cycles + S.phase) % 1), rp + (x - pos) * span * S.ripple_rate)));   // the ripple drawn so the marker sits on it: its phase at x is rp plus the time from the marker to x
  }
  outlet(1, "range", S.bipolar ? -1 : 0, 1);
  outlet(1, "curve", c);
  needCurve = false;
}
function sendState() { outlet(1, "active", S.enable); sendCurve(); }
function tick() {
  if (!S.enable) return;
  var t = now(), dt = last === null ? 0 : clamp(t - last, 0, DT_MAX);
  last = t;
  var f = rate(), total = acc + dt / 1000 * f, n = Math.floor(total), sw = 0, i;
  acc = total - n;
  rp = (rp + dt / 1000 * S.ripple_rate) % 1;
  if (irregular()) {                                         // a new point at the end of each segment; each segment is 0.5 to 1.5 times the nominal length (1 / (freq * cycles)), so the timing is irregular too
    segPos += dt / 1000 * f * S.cycles;
    for (i = 0; i < 64 && segPos >= segLen; i++) {
      segPos -= segLen; wa = wb; wb = S.waveform == 4 ? drunk(wa) : nxt(rng); segLen = 0.5 + nxt(rng); sw++;
    }
    if (segPos >= segLen) segPos = 0;
  }
  out = value();
  outlet(0, out);
  if (needCurve || S.ripple > 0 || (sw > 0 && S.waveform >= 3)) sendCurve();   // with ripple on, the curve is redrawn every tick
  outlet(1, "marker", irregular() ? segPos / segLen : acc, out);   // the position in the period; the curve is already shifted by `phase`, so the marker sits on it
}
var NOCURVE = {tick: 1, freq: 1, freq_range: 1};   // rate moves the marker only (phase shifts the curve)
function num(a, d) { var v = Number(a[0]); return (a[0] === undefined || isNaN(v)) ? d : v; }
function anything_(name, a) {
  switch (name) {
    case "tick": tick(); break;
    case "enable": S.enable = num(a, 1) ? 1 : 0; if (!S.enable) last = null; break;   // re-enabling restarts the clock: no jump
    case "bypass": S.enable = num(a, 0) ? 0 : 1; if (!S.enable) last = null; break;                // the library bypass pill: 1 holds the module (same as enable 0)
    case "waveform": S.waveform = clamp(Math.round(num(a, 0)), 0, 4); break;
    case "freq": S.freq = Math.max(0, num(a, 1)); break;
    case "freq_range": S.freq_range = num(a, 0) ? 1 : 0; break;
    case "pw": S.pw = clamp(num(a, 50), 0, 100); break;
    case "steps": S.steps = clamp(Math.round(num(a, 0)), 0, 64); break;
    case "depth": S.depth = clamp(num(a, 1), 0, 1); break;
    case "offset": S.offset = clamp(num(a, 0.5), 0, 1); break;
    case "phase": S.phase = ((num(a, 0) % 1) + 1) % 1; break;
    case "curve": S.curve = clamp(num(a, 0), -1, 1); break;
    case "shape": S.shape = clamp(num(a, 0), -1, 1); break;
    case "ripple": S.ripple = clamp(num(a, 0), 0, 1); break;
    case "ripple_rate": S.ripple_rate = clamp(num(a, 4), 0.05, 20); break;
    case "restart": acc = 0; rp = 0; segPos = 0; break;
    case "cycles": S.cycles = clamp(Math.round(num(a, 1)), 1, 64); break;
    case "bipolar": S.bipolar = num(a, 0) ? 1 : 0; break;
    case "refresh": sendState(); return;
    default: post("f_lfo: unknown message '" + name + "'\n"); return;
  }
  if (name == "enable" || name == "bypass") outlet(1, "active", S.enable);
  else if (!NOCURVE[name]) sendCurve();
}
reseed();
return {anything: anything_};
})();
