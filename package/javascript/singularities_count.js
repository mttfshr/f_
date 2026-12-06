// singularities_count.js -- the CPU half of f_singularities' count outlets (merged 2026-11-29; Matt: count and rate are floats,
// went up and went down are bangs; Smooth removed the same day, smooth the rate downstream). A 1 x 1 matrix cell arrives from
// jit.gl.asyncread: the core count, an exact integer (the GPU's block sums, src/f_singularities/codebox_sum.gen and codebox_pack.gen).
// This script turns it into:
//   outlet 0  float  count / Scale
//   outlet 1  bang   the count rose since the previous frame
//   outlet 2  bang   the count fell since the previous frame
//   outlet 3  float  abs(count change since the previous frame) / Scale, 0 on the first frame: unsmoothed
// Mirror: tests/modules/singularities/singularities_count_mirror.py counter_step() (the same rules; tests/modules/singularities/test_singularities_count.py
// runs this file under node against it). The frame arrives one frame late (asyncread's interleaved mode).
// Debounce (Matt, 2026-11-29): a bang is dropped if the same kind of bang fired less than `debounce` ms ago (0 = every change; a
// dropped change is not queued, and the count and rate outlets are not debounced). Up and down have separate timers.
// Messages: `full_scale <n>` (Scale), `debounce <ms>` (Debounce), `param bypass_gate <0|1>` (the bypass toggle), `reset`.
// Bypass: outlets 0 and 3 send 0 and no bangs; the state keeps following the count.
// First frame after load or a reset: no bangs, rate 0.
inlets = 1;
outlets = 4;

var scale = 64;
var bypass = 0;
var prev = null;
var gap = 0;            // ms
var lastUp = null;
var lastDown = null;

function full_scale(v) { scale = Math.max(1, Number(v)); }
function param(name, v) { if (name === "bypass_gate") bypass = Number(v) >= 0.5 ? 1 : 0; }
function debounce(v) { gap = Math.max(0, Number(v)); }
function reset() { prev = null; lastUp = null; lastDown = null; }

function jit_matrix(name) {
    var m = new JitterMatrix(name);
    var cell = m.getcell(0, 0);
    var c = Math.round(Number(cell[1] !== undefined ? cell[1] : cell));
    if (!isFinite(c)) c = 0;
    var up = 0, down = 0, change = 0;
    if (prev !== null) {
        var d = c - prev;
        up = d > 0.5 ? 1 : 0;
        down = d < -0.5 ? 1 : 0;
        change = Math.abs(d);
    }
    prev = c;
    var now = Date.now();
    if (up && lastUp !== null && now - lastUp < gap) up = 0;
    if (down && lastDown !== null && now - lastDown < gap) down = 0;
    if (up) lastUp = now;
    if (down) lastDown = now;
    if (bypass) {
        outlet(3, 0);
        outlet(0, 0);
        return;
    }
    outlet(3, change / scale);
    if (down) bang_out(2);
    if (up) bang_out(1);
    outlet(0, c / scale);
}

function bang_out(i) { outlet(i, "bang"); }
