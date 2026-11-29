// cores_count.js -- the CPU half of f_cores' count outlets (merged 2026-11-29; Matt: count and rate are floats,
// went up and went down are bangs). A 1 x 1 matrix cell arrives from jit.gl.asyncread: the core count, an exact integer
// (the GPU's block sums, src/f_cores/codebox_sum.gen and codebox_pack.gen). This script turns it into:
//   outlet 0  float  count / Scale
//   outlet 1  bang   the count rose since the previous frame
//   outlet 2  bang   the count fell since the previous frame
//   outlet 3  float  rate / Scale, rate = a one-pole of abs(count change), counts per frame, smoothed over Smooth ms
// Mirror: tests/modules/cores/cores_count_mirror.py counter_step() (the same rules; tests/modules/cores/test_cores_count.py
// runs this file under node against it). The frame arrives one frame late (asyncread's interleaved mode).
// Messages: `full_scale <n>` (Scale), `rate_ms <n>` (Smooth), `param bypass_gate <0|1>` (the bypass toggle), `reset`.
// Bypass: outlets 0 and 3 send 0 and no bangs; the state keeps following the count.
// First frame after load or a reset: no bangs, the rate stays as it was.
inlets = 1;
outlets = 4;

var scale = 64;
var tau = 250;          // ms
var bypass = 0;
var prev = null;
var rate = 0;
var lastTime = null;
var DT_MAX = 0.25;      // seconds, the f_lfo clamp

function full_scale(v) { scale = Math.max(1, Number(v)); }
function rate_ms(v) { tau = Math.max(0, Number(v)); }
function param(name, v) { if (name === "bypass_gate") bypass = Number(v) >= 0.5 ? 1 : 0; }
function reset() { prev = null; rate = 0; lastTime = null; }

function jit_matrix(name) {
    var m = new JitterMatrix(name);
    var cell = m.getcell(0, 0);
    var c = Math.round(Number(cell[1] !== undefined ? cell[1] : cell));
    if (!isFinite(c)) c = 0;
    var now = Date.now();
    var dt = lastTime === null ? 0 : Math.min(Math.max((now - lastTime) / 1000, 0), DT_MAX);
    lastTime = now;
    var up = 0, down = 0;
    if (prev !== null) {
        var d = c - prev;
        up = d > 0.5 ? 1 : 0;
        down = d < -0.5 ? 1 : 0;
        var a = tau <= 0 ? 1 : 1 - Math.exp(0 - dt / (tau * 0.001));
        rate = rate + a * (Math.abs(d) - rate);
    }
    prev = c;
    if (bypass) {
        outlet(3, 0);
        outlet(0, 0);
        return;
    }
    outlet(3, rate / scale);
    if (down) bang_out(2);
    if (up) bang_out(1);
    outlet(0, c / scale);
}

function bang_out(i) { outlet(i, "bang"); }
