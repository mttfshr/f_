// f_dial_glyphs.js -- a strip jsui drawing a small glyph beside each control of one panel row; a glyph is also a drag handle.
// A Task polls each control by scripting name, so a drag, a message, a preset or a pattr recall
// all show, with no patch cords. Redraws only when a value changed, at most every POLL_MS.
// Drag a glyph up or down to change its control (Shift = fine). The value is sent to the control as a float message, so the
// control does what it does for any message. Keep the strip clear of the controls, or it takes their clicks.
//
// jsarguments after the file name, six per glyph: <control varname> <glyph> <lo> <hi> <x> <y>
//   x y   top left of the 28 x 12 glyph, in this box's own pixels
// Glyphs are symbols of what a control does, not renders of the output.
// Idea: the Shape and Morph dial glyphs on Vsynth's Polarizer waveform generator (Kevin Kripper).
autowatch = 1;
inlets = 1;
outlets = 0;
mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var POLL_MS = 50, W = 28, H = 12, TAU = 2 * Math.PI;
var items = [], vals = {}, ox = 0, oy = 0, k = 1;
var g = mgraphics;

(function () {
    for (var i = 1; i + 5 < jsarguments.length; i += 6) {
        items.push({ name: String(jsarguments[i]), type: String(jsarguments[i + 1]), lo: +jsarguments[i + 2],
                     hi: +jsarguments[i + 3], x: +jsarguments[i + 4], y: +jsarguments[i + 5] });
    }
})();

function poll() {
    var changed = false, i, it, o, v;
    for (i = 0; i < items.length; i++) {
        it = items[i];
        o = this.patcher.getnamed(it.name);
        if (!o) continue;
        if (it.off !== !!o.hidden) { it.off = !!o.hidden; changed = true; }     // a hidden control has no glyph
        v = o.getvalueof();
        if (v instanceof Array) v = v[0];
        if (vals[it.name] !== v) { vals[it.name] = v; changed = true; }
    }
    if (changed) mgraphics.redraw();
}
var task = new Task(poll, this);
task.interval = POLL_MS;
task.repeat();

function freebang() { task.cancel(); }
function notifydeleted() { task.cancel(); }

// ---- dragging: up raises, DRAG_PX covers the whole range ----
var DRAG_PX = 150, FINE = 8, held = null, lastY = 0, pos = 0;
function onclick(x, y, but, cmd, shift) {
    var i, it;
    held = null;
    for (i = 0; i < items.length; i++) {
        it = items[i];
        if (!it.off && x >= it.x - 3 && x <= it.x + W + 3 && vals[it.name] !== undefined) { held = it; break; }
    }
    if (!held) return;
    lastY = y;
    pos = clamp((vals[held.name] - held.lo) / (held.hi - held.lo), 0, 1);
}
function ondrag(x, y, but, cmd, shift) {
    var o, v;
    if (!held) return;
    pos = clamp(pos + (lastY - y) / (DRAG_PX * (shift ? FINE : 1)), 0, 1);     // unrounded, so a stepped control still moves
    lastY = y;
    o = this.patcher.getnamed(held.name);
    if (o) {
        v = held.lo + pos * (held.hi - held.lo);
        o.message("float", v);
        poll.call(this);
    }
    if (!but) held = null;
}
onclick.local = 1;
ondrag.local = 1;

// ---- drawing primitives, all in the glyph's own 28 x 12 space ----
function ink(a) { g.set_source_rgba(0.95, 0.65, 0.30, a === undefined ? 1 : a); }
function wheel(h, s) {                                               // a hue 0..1 at saturation s
    function c(o) { var t = (h + o) % 1; return 0.9 * (1 - s * (1 - clamp(Math.abs(t * 6 - 3) - 1, 0, 1))); }
    g.set_source_rgba(c(1), c(2 / 3), c(1 / 3), 1);
}
function grey(q) { g.set_source_rgba(q, q, q, 1); }
function seg(x0, y0, x1, y1, w) { g.set_line_width((w || 1) * k); g.move_to(ox + x0 * k, oy + y0 * k); g.line_to(ox + x1 * k, oy + y1 * k); g.stroke(); }
function rect(x, y, w, h) { g.rectangle(ox + x * k, oy + y * k, w * k, h * k); g.fill(); }
function clipRect(x, y, w, h) { var a = clamp(x, 0, W), b = clamp(x + w, 0, W); if (b > a) rect(a, y, b - a, h); }
function dot(x, y, r) { g.arc(ox + x * k, oy + y * k, r * k, 0, TAU); g.fill(); }
function ring(x, y, r, w) { g.set_line_width(w * k); g.arc(ox + x * k, oy + y * k, r * k, 0, TAU); g.stroke(); }
function curve(fn, w) {
    g.set_line_width((w || 1.1) * k);
    g.move_to(ox, oy + fn(0) * k);
    for (var x = 1; x <= W; x++) g.line_to(ox + x * k, oy + fn(x) * k);
    g.stroke();
}
function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function hatch(ang, gap, w) {                                       // parallel lines, clipped to the glyph box
    var dx = Math.cos(ang), dy = Math.sin(ang), i, t0, t1;
    function cut(p, d, lo, hi) {
        if (Math.abs(d) < 1e-9) { if (p < lo || p > hi) t1 = t0 - 1; return; }
        var a = (lo - p) / d, b = (hi - p) / d;
        t0 = Math.max(t0, Math.min(a, b)); t1 = Math.min(t1, Math.max(a, b));
    }
    for (i = -15; i <= 15; i++) {
        var px = W / 2 - dy * i * gap, py = H / 2 + dx * i * gap;
        t0 = -40; t1 = 40;
        cut(px, dx, 0, W); cut(py, dy, 0, H);
        if (t1 > t0) seg(px + dx * t0, py + dy * t0, px + dx * t1, py + dy * t1, w || 1);
    }
}
function edge(soft, y, h) {                                         // a step from off to on, blurred by soft 0..1
    for (var x = 0; x < W; x++) { var a = clamp(0.5 + (x - 14) / (1 + soft * 24), 0, 1); if (a > 0) { ink(a); rect(x, y, 1, h); } }
}
function byName(n) { for (var i = 0; i < items.length; i++) if (items[i].name === n) return vals[n]; return undefined; }
function toneRange(mark) {
    var a = byName("tone_lo"), b = byName("tone_hi"), lo, hi, x, t;
    if (a === undefined) a = 0;
    if (b === undefined) b = 1;
    lo = Math.min(a, b); hi = Math.max(a, b);
    for (x = 0; x < W; x++) { t = x / (W - 1); if (t >= lo && t <= hi) ink(); else grey(t / 3); rect(x, 3, 1, 6); }
    grey(1); seg(mark * (W - 1), 0, mark * (W - 1), H, 1);
}

// name -> draw(value, position of the value in its range 0..1)
var GLYPHS = {
    line_pitch: function (v, n) { hatch(0, 2.2 + n * 7); },
    dash_length: function (v, n) {
        var l = n > 0.995 ? 40 : 2 + v * 7, y, x;
        for (y = 3; y <= 9; y += 6) for (x = y - 3; x < W; x += l + 3) seg(x, y, Math.min(W, x + l), y, 1.6);
    },
    hatch_angle: function (v) { hatch(v * Math.PI / 180, 3.5); },
    agreement: function (v, n) {
        for (var i = 0; i < 12; i++) {
            var x = (i % 4) * 7 + 3.5, y = Math.floor(i / 4) * 4 + 2, a = (1 - n) * Math.sin(i * 12.9) * 3;
            seg(x - 3 * Math.cos(a), y - 3 * Math.sin(a), x + 3 * Math.cos(a), y + 3 * Math.sin(a), 1.1);
        }
    },
    lines_to_dots: function (v, n) {
        var y, x, l = 6 * (1 - n);
        for (y = 3; y <= 9; y += 6) for (x = 3; x < W; x += 6) {
            if (l > 0.3) seg(x - l / 2, y, x + l / 2, y, 1.5);
            if (n > 0.05) dot(x, y, n * 1.8);
        }
    },
    steps: function (v) {
        var m = Math.max(2, Math.round(v)), i, q;
        for (i = 0; i < m; i++) { q = 1 - i * 0.8 / (m - 1); g.set_source_rgba(0.95 * q, 0.65 * q, 0.30 * q, 1); rect(i * W / m, 1, W / m - 0.5, 10); }
    },
    soft_edge: function (v, n) { edge(n, 1, 10); },
    spread: function (v, n) {
        for (var i = -2; i <= 2; i++) {
            var a = i * n * 0.55 - Math.PI / 2, x = 14 + i * 2 * (1 - n);
            seg(x, 11, x + 10 * Math.cos(a), 11 + 10 * Math.sin(a));
        }
    },
    bend: function (v) {
        [2.5, 6, 9.5].forEach(function (y) { curve(function (x) { var t = (x - 14) / 14; return clamp(y + v * 2.2 * (1 - t * t) - v * 1.1, 0.5, 11.5); }); });
    },
    outline: function (v, n) { ink(0.15 + 0.85 * n); ring(14, 6, 4.5, 0.6 + n * 1.4); },
    mark_mix: function (v, n) {                                     // 0 = one kind of mark, 1 = dots, dashes and lines
        var x = 2, i, len;
        for (i = 0; i < 4; i++) {
            len = 4 + n * ([0.2, 2, 5, 7][i] - 4);
            if (len < 1) dot(x + 1, 6, 1.1); else seg(x, 6, x + len, 6, 2);
            x += len + 3;
        }
    },
    swell: function (v) {
        var x, t;
        for (x = 0; x < W; x++) { t = 0.4 + 4.6 * Math.pow(x / (W - 1), v); rect(x, 6 - t, 1.05, 2 * t); }
    },
    thickness: function (v, n) { seg(2, 6, 26, 6, 0.4 + n * 4.5); },
    spacing_follow: function (v, n) {                               // 0 = even, 1 = tight at one end, wide at the other
        var y = 1, i = 0;
        while (y < 12) { seg(0, y, W, y, 1); y += 3 + n * (1.4 + i * 1.2 - 3); i++; }
    },
    cross: function (v, n) { ink(); hatch(0.7, 4); if (n > 0.01) { ink(n); hatch(-0.7, 4); } },
    range_lo: function (v) { toneRange(v); },
    range_hi: function (v) { toneRange(v); },
    soft_range: function (v, n) { edge(n, 3, 6); },
    push_arrows: function (v, n) {
        var i, x, a = -n * 0.9, x1, y1;
        for (i = 0; i < 3; i++) {
            x = 3 + i * 9; x1 = x + 6 * Math.cos(a); y1 = 9 + 6 * Math.sin(a);
            seg(x, 9, x1, y1, 1.2);
            seg(x1, y1, x1 - 2.8 * Math.cos(a - 0.55), y1 - 2.8 * Math.sin(a - 0.55), 1.2);
            seg(x1, y1, x1 - 2.8 * Math.cos(a + 0.55), y1 - 2.8 * Math.sin(a + 0.55), 1.2);
        }
    },
    // f_weave
    line_count: function (v, n) { var c = Math.round(2 + n * 9), i; for (i = 0; i < c; i++) rect((i + 0.5) * W / c - 0.5, 1, 1, 10); },
    row_offset: function (v, n) { var i; for (i = -1; i < 4; i++) { clipRect(i * 8, 2, 5, 3); clipRect(i * 8 + n * 4, 7, 5, 3); } },
    noise_freq: function (v, n) { curve(function (x) { return 6 + 4 * Math.sin(x * (0.15 + n * 1.3)); }); },
    wobble: function (v, n) { curve(function (x) { return 6 + 4.5 * n * Math.sin(x * 0.45) * Math.cos(x * 0.17); }); },
    mark_length: function (v, n) { var l = 2 + n * 12; rect(7 - l / 2, 4, l, 4); rect(21 - l / 2, 4, l, 4); },
    feather: function (v, n) {
        for (var x = 0; x < W; x++) { var a = clamp(0.5 + (6 - Math.abs(x + 0.5 - 14)) / (1 + n * 14), 0, 1); if (a > 0) { ink(a); rect(x, 1, 1, 10); } }
    },
    half_turn: function (v, n) { hatch(Math.PI / 2 + n * Math.PI, 4); },
    scroll: function (v) {
        var i; for (i = -1; i < 5; i++) clipRect((i + 0.5 + v * 0.5) * 7 - 1, 1, 2, 10);
        grey(0.45); seg(14, 0, 14, H, 1);
    },
    // f_nematic, f_vf_ch
    stir: function (v, n) { for (var i = 0; i < 8; i++) { var x = (i % 4) * 7 + 3.5, y = Math.floor(i / 4) * 6 + 3, a = n * Math.sin(i * 12.9) * 2.2; seg(x - 3 * Math.cos(a), y - 3 * Math.sin(a), x + 3 * Math.cos(a), y + 3 * Math.sin(a), 1.2); } },
    defects_fewer: function (v, n) { var c = Math.round(6 - n * 4), i; for (i = 0; i < c; i++) dot((i + 0.5) * W / c, i % 2 ? 8.5 : 3.5, 1.6); },
    swirl_calm: function (v, n) { curve(function (x) { return 6 + 4.5 * (1 - 0.8 * n) * Math.sin(x * (0.25 + n * 0.9)); }); },
    grain_count: function (v, n) { var c = 2 + Math.round(n * 4), x, y, r = Math.min(3, 9 / c); for (x = 0; x < c * 2; x++) for (y = 0; y < 2; y++) dot((x + 0.5) * W / (c * 2), 3 + y * 6, r); },
    speed_arrow: function (v, n) { var x = 4 + n * 20; seg(2, 6, x, 6, 1.6); seg(x, 6, x - 3, 3, 1.4); seg(x, 6, x - 3, 9, 1.4); },
    blobs: function (v, n) { var c = Math.round(6 - n * 4), i; for (i = 0; i < c; i++) dot((i + 0.5) * W / c, 6, Math.min(5.5, 11 / c)); },
    deposit: function (v, n) { ink(0.35); ring(14, 6, 5, 0.8); ink(); if (n > 0.02) dot(14, 6, 5 * n); },
    threshold: function (v, n) { var x; for (x = 0; x < W; x++) { if (x / (W - 1) >= v) ink(); else grey(x / (W - 1) / 3); rect(x, 3, 1, 6); } grey(1); seg(v * (W - 1), 0, v * (W - 1), H, 1); },
    pull_home: function (v, n) { grey(0.45); seg(14, 0, 14, H, 1); ink(0.25 + 0.75 * n); var l = 2 + n * 8; [[1, 1], [27, -1]].forEach(function (a) { var x = a[0] + a[1] * l; seg(a[0], 6, x, 6, 1.4); seg(x, 6, x - a[1] * 3, 3, 1.2); seg(x, 6, x - a[1] * 3, 9, 1.2); }); },
    two_parts: function (v, n) { rect(0, 3, n * W, 6); grey(0.35); rect(n * W, 3, (1 - n) * W, 6); },
    a_to_b: function (v, n) { grey(0.45); seg(2, 6, 26, 6, 1); seg(2, 2, 2, 10, 1); seg(26, 2, 26, 10, 1); ink(); dot(2 + n * 24, 6, 3); },
    // f_wave_field, f_particles, f_tf_hatch, f_vf_lk
    reseed: function (v) { var i, h; for (i = 0; i < 9; i++) { h = Math.sin((i + 1) * 12.9898 + v * 7.233) * 43758.5453; h -= Math.floor(h); dot(3 + i * 2.75, 2 + h * 8, 1.3); } },
    gain_bar: function (v, n) { var i; for (i = 0; i < 9; i++) { var h = 1.5 + i * 1.1; if (i / 9 < n + 0.01) ink(); else grey(0.28); rect(i * 3.1, 11 - h, 2.2, h); } },
    fade_tail: function (v, n) { curve(function (x) { return 6 - 5.5 * Math.exp(-x / (30 - 27 * Math.sqrt(n))) * Math.sin(x * 0.9); }); },
    chirp: function (v, n) { var q = n * 1.5 - 0.5; curve(function (x) { return 6 + 4.5 * Math.sin(x * 0.55 + q * 0.035 * (x - 14) * (x - 14)); }); },
    rings: function (v, n) { var i, c = 1 + Math.round(n * 4); ink(n > 0.005 ? 1 : 0.3); for (i = 1; i <= c; i++) ring(14, 6, i * 5.5 / c, 0.8); },
    wall: function (v, n) { grey(0.35); seg(1, 0, 1, H, 1); seg(27, 0, 27, H, 1); ink(n); rect(0, 0, 2 + n * 5, H); rect(W - 2 - n * 5, 0, 2 + n * 5, H); },
    rebirth: function (v, n) { var i, c = Math.round(n * 9); grey(0.45); for (i = 0; i < 6; i++) dot(2 + i * 4.8, 9, 1); ink(); for (i = 0; i < c; i++) dot(1.5 + (i * 11.3) % 25, 1.5 + (i * 3.7) % 5, 1.1); },
    trail: function (v, n) { var i, c = 1 + Math.round(n * 5); for (i = 0; i < c; i++) { ink(1 - i / c * 0.85); dot(24 - i * 4, 6, 2.4); } },
    ease: function (v, n) { var x = 2, i; for (i = 0; i < 6; i++) { dot(x, 6, 1.3); x += 5 * (1 - n * i / 6.5); } },
    curve_expo: function (v) { curve(function (x) { return 11 - 10 * Math.pow(x / W, v); }, 1.3); },
    // f_chladni
    pitch_waves: function (v, n) { curve(function (x) { return 6 - 4.5 * Math.sin(x * (0.25 + n * 1.0)); }); },
    wave_height: function (v, n) { curve(function (x) { return 6 - (0.4 + 5 * n) * Math.sin(x * 0.67); }, 1.3); },
    wave_shift: function (v) { grey(0.35); curve(function (x) { return 6 - 4.5 * Math.sin(x * 0.45); }); ink(); curve(function (x) { return 6 - 4.5 * Math.sin(x * 0.45 + v); }, 1.3); },
    wall_echo: function (v, n) { grey(0.5); seg(26, 0, 26, H, 1.5); ink(); seg(2, 2, 25, 6, 1.2); ink(0.15 + 0.85 * n); seg(25, 6, 2, 10, 1.2); seg(2, 10, 6, 7, 1.2); },
    snap_steps: function (v, n) { curve(function (x) { var t = x / W * 3, f = Math.floor(t), q = t - f, s = q < 0.5 ? 0 : 1; return 11 - (f + q + (s - q) * n) * 10 / 3; }, 1.3); },
    disc_or_strip: function (v, n) { if (n < 0.5) { ring(14, 6, 5.5, 1.2); ring(14, 6, 2.5, 0.8); } else { var i; for (i = 0; i < 4; i++) rect(2 + i * 7, 2, 3, 8); } },
    // f_vf_stamp
    kick_out: function (v, n) { var l = 1 + n * 9; ink(); dot(14, 6, 2); [-1, 1].forEach(function (d) { var a = 14 + d * 3, b = a + d * l; seg(a, 6, b, 6, 1.4); if (n > 0.02) { seg(b, 6, b - d * 3, 3, 1.2); seg(b, 6, b - d * 3, 9, 1.2); } }); },
    rim_width: function (v, n) { ring(14, 6, 4, 0.8 + n * 3.5); },
    rise_time: function (v, n) { var t = 0.8 + n * 14; curve(function (x) { return x < 4 ? 11 : 11 - 10 * (1 - Math.exp(-(x - 3) / t)); }, 1.3); },
    decay_time: function (v, n) { var t = 0.8 + n * 14; curve(function (x) { return x < 4 ? 11 : 11 - 10 * Math.exp(-(x - 4) / t); }, 1.3); },
    // f_wavetable
    freq_mod: function (v, n) { curve(function (x) { return 6 - 4.5 * Math.sin(x * 0.7 + n * 3 * Math.sin(x * 0.3)); }); },
    pulse_width: function (v, n) { var w = 2 + n * 22; seg(1, 10, 1, 2, 1.3); seg(1, 2, 1 + w, 2, 1.3); seg(1 + w, 2, 1 + w, 10, 1.3); seg(1 + w, 10, 27, 10, 1.3); },
    // f_vf_chroma
    hue_cycles: function (v) { var x; for (x = 0; x < W; x++) { wheel(x / W * v, 1); rect(x, 3, 1, 6); } },
    hue_start: function (v, n) { var x; for (x = 0; x < W; x++) { wheel(x / W, 1); rect(x, 4, 1, 6); } grey(1); seg(n * (W - 1), 1, n * (W - 1), H, 1.4); },
    hue_sweep: function (v, n) { var x; for (x = 0; x < W; x++) { wheel(x / W * n, 1); rect(x, 3, 1, 6); } },
    color_amount: function (v, n) { var i; for (i = 0; i < 3; i++) { wheel(i / 3, n); rect(2 + i * 8.5, 2, 7, 8); } },
    dither_bias: function (v, n) { var i; for (i = 0; i < 18; i++) { if ((i * 7) % 18 < n * 18) ink(); else grey(0.28); rect((i % 9) * 3.1, 2 + Math.floor(i / 9) * 4.5, 2.4, 3.6); } },
    band_pick: function (v) { var i; for (i = 1; i <= 7; i++) { if (i === Math.round(v)) ink(); else grey(0.28); rect((i - 1) * 4, 2, 3, 8); } },
    two_sizes: function (v) { dot(9, 6, 1.8); dot(19, 6, Math.min(5.4, 1.8 * v)); },
    fall: function (v, n) { var y = 2 + n * 9; dot(14, 2, 1.6); if (n > 0.02) { seg(14, 2, 14, y, 1.4); seg(14, y, 11, y - 3, 1.4); seg(14, y, 17, y - 3, 1.4); } },
    aim: function (v) { var a = v * Math.PI / 180, x = Math.sin(a), y = Math.cos(a), tx = 14 + 5 * x, ty = 6 + 5 * y; seg(14 - 5 * x, 6 - 5 * y, tx, ty, 1.4); seg(tx, ty, tx - 3 * (x + y) * 0.8, ty - 3 * (y - x) * 0.8, 1.4); seg(tx, ty, tx - 3 * (x - y) * 0.8, ty - 3 * (y + x) * 0.8, 1.4); },
    grip: function (v, n) { ink(0.45); dot(9, 6, 4); dot(19, 6, 4); ink(); if (n > 0.02) seg(14, 6 - 5 * n, 14, 6 + 5 * n, 2); },
    dot_size: function (v) { dot(14, 6, 0.8 + v * 1.2); },
    soft_dot: function (v, n) { var i; for (i = 4; i >= 1; i--) { ink(i > 1 + n * 3 ? 0.2 + 0.8 * n : 1 - (i - 1) * 0.18 * (1 - n)); dot(14, 6, i * 1.4); } },
    dash_reach: function (v, n) { var l = 1 + n * 24; seg(14 - l / 2, 4, 14 + l / 2, 4, 1.5); seg(14 - l / 2, 9, 14 + l / 2, 9, 1.5); },
    hard_lines: function (v, n) { var y; for (y = 3; y <= 9; y += 6) { ink(0.3 * (1 - n)); rect(0, y - 3, W, 6); ink(); seg(0, y, W, y, 3 - 1.8 * n); } },
    hatch_turn: function (v) { hatch(v * Math.PI / 2, 3.5); },
    contrast: function (v, n) { var i; for (i = 0; i < 4; i++) { var q = clamp(0.45 + (i - 1.5) * (0.06 + n * 0.3), 0, 1); g.set_source_rgba(0.95 * q, 0.65 * q, 0.30 * q, 1); rect(i * 7, 1, 6.5, 10); } },
    window: function (v, n) { var d = 2 + Math.abs(n * 2 - 1) * 11; dot(14, 6, 1.5); seg(14 - d, 1, 14 - d, 11, 1.4); seg(14 + d, 1, 14 + d, 11, 1.4); },
    mask_lo: function (v, n) { var x = 2 + n * 24; grey(0.3); rect(0, 9, x, 2); ink(); seg(x, 10, 27, 2, 1.3); seg(x, 1, x, 11, 1); },
    mask_hi: function (v, n) { var x = 2 + n * 24; ink(); seg(1, 10, x, 2, 1.3); rect(x, 1, W - x, 2); seg(x, 1, x, 11, 1); },
    reach_span: function (v, n) { var d = Math.abs(n * 2 - 1) * 4 + 1.5, i; for (i = -2; i <= 2; i++) dot(14 + i * d * 1.3, 6, i ? 1.1 : 2); },
    // flow, seed, quasicrystal and pendulum panels
    persist: function (v, n) { curve(function (x) { return 6 - 5 * Math.exp(-x / (3 + 40 * n * n)) * Math.sin(x * 0.9); }); },
    signed_rate: function (v, n) { grey(0.45); seg(14, 1, 14, 11, 1); ink(); var x = 14 + (n * 2 - 1) * 12, d = x > 14 ? 3 : -3; if (Math.abs(x - 14) < 0.6) dot(14, 6, 2); else { seg(14, 6, x, 6, 1.8); seg(x, 6, x - d, 3, 1.4); seg(x, 6, x - d, 9, 1.4); } },
    octaves: function (v, n) { var i; for (i = 0; i < 7; i++) { var h = 10 * Math.exp(-Math.pow((i - 3) / (0.6 + n * 4), 2)); rect(i * 4, 11 - h, 3, h); } },
    wave_dirs: function (v) { var c = Math.max(1, Math.round(v)), i; for (i = 0; i < c; i++) { var a = i * Math.PI / c + Math.PI / 2, x = 6 * Math.cos(a), y = 6 * Math.sin(a); seg(14 - x, 6 - y * 0.95, 14 + x, 6 + y * 0.95, 1); } },
    springs: function (v, n) { var i; ink(0.15 + 0.85 * n); curve(function (x) { return 6 + 3 * Math.sin(x * 1.4); }, 0.4 + n); ink(); for (i = 0; i < 3; i++) dot(3 + i * 11, 6, 2.2); },
    pulse_height: function (v, n) { var h = n * 9; seg(0, 10, 9, 10, 1); seg(9, 10, 11, 10 - h, 1.2); seg(11, 10 - h, 17, 10 - h, 1.2); seg(17, 10 - h, 19, 10, 1); seg(19, 10, 28, 10, 1); },
    pulse_spacing: function (v, n) { var d = 4 + n * 24, x; for (x = 2; x < W; x += d) rect(x, 1, 2, 10); seg(0, 11, W, 11, 0.8); },
    grain_size: function (v, n) { var r = 1 + n * 3, x, y; for (y = r; y <= 12 - r + 0.01; y += r * 2.4) for (x = r; x <= W - r; x += r * 2.6) dot(x, y, r); },
    swirl: function (v, n) { var i; for (i = -1; i <= 1; i++) { var a = i * 0.7 * (1 - n); ink(1 - n); seg(3, 6, 3 + 9 * Math.cos(a), 6 + 9 * Math.sin(a), 1); } ink(0.15 + 0.85 * n); g.arc(ox + 20 * k, oy + 6 * k, 4.5 * k, 0, TAU * 0.8); g.set_line_width(1.3 * k); g.stroke(); },
    split: function (v, n) { var d = (n * 2 - 1) * 9; dot(14 - d, 3.5, 2.2); grey(0.7); dot(14 + d, 8.5, 2.2); },
    scatter: function (v, n) { var i; for (i = 0; i < 10; i++) dot(3 + (i % 5) * 5.5 + n * 2.6 * Math.sin(i * 12.9), 3 + Math.floor(i / 5) * 6 + n * 2.6 * Math.sin(i * 7.3), 1.3); },
    stretched: function (v, n) { seg(14 - n * 10, 6, 14 + n * 10, 6, 5); dot(14 - n * 10, 6, 2.5); dot(14 + n * 10, 6, 2.5); },
    // f_tf_tracer: two linked dots, farther apart as Link rises (dim at 0, off); a link that stretches longer before it parts
    link_reach: function (v, n) { var d = 2.5 + n * 9; ink(n > 0.005 ? 1 : 0.3); seg(14 - d, 6, 14 + d, 6, 1.2); dot(14 - d, 6, 2.2); dot(14 + d, 6, 2.2); },
    link_snap: function (v, n) { var x = 12 + n * 13, m = (3 + x) / 2; dot(3, 6, 2.2); dot(x, 6, 2.2); seg(3, 6, m - 1.8, 6, 1.4); seg(m + 1.8, 6, x, 6, 1.4); seg(m - 1.8, 6, m - 0.6, 3, 1); seg(m + 1.8, 6, m + 0.6, 9, 1); },
    mark_radius: function (v, n) { ink(0.25); ring(14, 6, 5.5, 0.7); ink(); dot(14, 6, 0.7 + n * 4.8); },
    two_marks: function (v, n) { dot(9, 6, 3); ink(0.15 + 0.85 * n); dot(19, 6, 3); },
    sink: function (v, n) { var s = n * 2 - 1, i; ink(0.3 + 0.7 * Math.abs(s)); dot(14, 6, 1.5); for (i = 0; i < 4; i++) { var a = i * Math.PI / 2 + 0.78, c = Math.cos(a), d = Math.sin(a), tip = s >= 0 ? 2.5 : 6.5, tail = s >= 0 ? 6.5 : 2.5, x = 14 + c * tip * 1.6, y = 6 + d * tip; seg(14 + c * tail * 1.6, 6 + d * tail, x, y, 1); dot(x, y, 1); } },
    curl: function (v, n) { var s = n * 2 - 1, end = TAU * 0.75 * s; ink(0.2); ring(14, 6, 5, 0.6); ink(0.3 + 0.7 * Math.abs(s)); g.set_line_width(1.3 * k); var i; for (i = 0; i <= 20; i++) { var a = -1.57 + end * i / 20, x = ox + (14 + 5 * Math.cos(a)) * k, y = oy + (6 + 5 * Math.sin(a)) * k; if (i) g.line_to(x, y); else g.move_to(x, y); } g.stroke(); dot(14 + 5 * Math.cos(-1.57 + end), 6 + 5 * Math.sin(-1.57 + end), 1.6); },
    falloff: function (v, n) { var x; for (x = 0; x < W; x++) { var h = 10 * Math.exp(-n * Math.abs(x - 14) / 3); rect(x, 11 - h, 1, h); } },
    chroma: function (v, n) { var d = n * 8; g.set_source_rgba(1, 0.3, 0.3, 1); seg(14 - d, 1, 14 - d, 11, 2); g.set_source_rgba(0.3, 1, 0.3, 1); seg(14, 1, 14, 11, 2); g.set_source_rgba(0.4, 0.5, 1, 1); seg(14 + d, 1, 14 + d, 11, 2); },
    offset_copy: function (v, n) { ink(0.4); ring(8, 6, 4, 1); ink(); ring(8 + n * 14, 6, 4, 1.2); },
    ring_radius: function (v, n) { var s = n * 2 - 1; grey(0.45); ring(14, 6, 3.5, 1); ink(); ring(14, 6, Math.max(0.5, 3.5 + s * 2.2), 1.2); },
    push_sign: function (v, n) { var s = n * 2 - 1, i; ink(0.3 + 0.7 * Math.abs(s)); dot(14, 6, 2); [-1, 1].forEach(function (d) { var a = 14 + d * 5, b = 14 + d * 12, tip = s >= 0 ? b : a, back = s >= 0 ? -d : d; seg(a, 6, b, 6, 1.4); seg(tip, 6, tip + back * 3, 3, 1.2); seg(tip, 6, tip + back * 3, 9, 1.2); }); },
    trigger_level: function (v, n) { grey(0.45); var y = 2 + n * 8; seg(0, y, W, y, 1); ink(); curve(function (x) { return 11 - 9 * Math.exp(-Math.pow((x - 14) / 4, 2)); }); },   // 0 = the line sits at the peak (hard to cross), 1 = near rest (a small kick crosses it)
    tight_spiral: function (v, n) { var T = 0.8 + 2.6 * n, i; ink(); g.set_line_width(1.2 * k); for (i = 0; i <= 40; i++) { var t = i / 40, a = t * T * TAU, r = 0.6 + 5.2 * t, x = ox + (14 + r * Math.cos(a)) * k, y = oy + (6 + r * Math.sin(a)) * k; if (i) g.line_to(x, y); else g.move_to(x, y); } g.stroke(); },   // turns grow with n: 0 a wide loose curl, 1 a tight coil
    spiral: function (v, n) { var s = Math.abs(n * 2 - 1), d = v < 0 ? -1 : 1, i, j; for (j = 1; j <= 2; j++) { g.set_line_width(k); for (i = 0; i <= 24; i++) { var t = i / 24, a = d * s * t * TAU * 1.5 + j * Math.PI, r = s < 0.03 ? 2.7 * j : 0.5 + 5.5 * t, aa = s < 0.03 ? t * TAU : a, x = ox + (14 + r * Math.cos(aa)) * k, y = oy + (6 + r * Math.sin(aa)) * k; if (i) g.line_to(x, y); else g.move_to(x, y); } g.stroke(); } },
    arms: function (v) { var c = Math.max(1, Math.round(v)), i; for (i = 0; i < c; i++) { var a = i * TAU / c - Math.PI / 2; seg(14, 6, 14 + 5.8 * Math.cos(a), 6 + 5.8 * Math.sin(a), 1.1); } },
    shift: function (v, n) {
        for (var i = 0; i < 3; i++) { var y = 1 + (i * 4 + n * 4) % 12; seg(0, y, W, y); }
        ink(0.35); seg(0, 1, W, 1);
    },
    // f_mobius, f_halftone, f_lens
    fringe: function (v, n) { var d = v * 8; g.set_source_rgba(1, 0.3, 0.3, 1); seg(14 - d, 1, 14 - d, 11, 2); g.set_source_rgba(0.3, 1, 0.3, 1); seg(14, 1, 14, 11, 2); g.set_source_rgba(0.4, 0.5, 1, 1); seg(14 + d, 1, 14 + d, 11, 2); },
    vignette: function (v, n) { var x; for (x = 0; x < W; x++) { var t = Math.abs(x - 13.5) / 13.5, q = clamp(0.6 - v * 0.55 * t * t + (v < 0 ? v * 0.3 : 0), 0.05, 1); g.set_source_rgba(0.95 * q, 0.65 * q, 0.30 * q, 1); rect(x, 1, 1.05, 10); } },
    ghost_copy: function (v, n) { ink(); ring(9, 6, 4, 1.2); if (v > 0.005) { ink(v); ring(19, 6, 4, 1.2); } else if (v < -0.005) { g.set_source_rgba(0.4, 0.5, 1, -v); ring(19, 6, 4, 1.2); } },
    pos_x: function (v, n) { grey(0.45); seg(2, 6, 26, 6, 1); ink(); dot(2 + n * 24, 6, 3); },
    pos_y: function (v, n) { grey(0.45); seg(14, 0, 14, H, 1); ink(); dot(14, 10 - n * 8, 2.5); },
    inversion: function (v, n) { var t = clamp(v, 0, 1); grey(0.45); ring(14, 6, 4, 1); ink(); dot(14 + 1.5 + t * 7, 6, 1.8); ink(1 - 0.7 * t); dot(14 - 1.5 - (1 - t) * 7, 6, 1.8); },
    // f_rain: dark to bright, marked where the control points; dim at the middle, where it does nothing
    tone_pick: function (v, n) { for (var x = 0; x < W; x++) { grey(x / (W - 1) * 0.6); rect(x, 7, 1.05, 4); } ink(0.3 + 0.7 * Math.abs(n * 2 - 1)); dot(2.5 + n * 23, 3.2, 2.4); },
    // f_splitscreen
    gap_split: function (v, n) { var d = 1 + Math.sqrt(n) * 14; rect(2, 2, 12 - d / 2, 8); rect(14 + d / 2, 2, 12 - d / 2, 8); },
    // f_slip
    crack_run: function (v, n) {                                    // one jagged crack, falling into loose dashes as the number rises
        for (var i = 0; i < 6; i++) { var a = 0.5 * n * 0.7, y0 = 6 + (i % 2 ? 3 : -3), x = 1 + i * 4.4, d = n * 2.5 * Math.sin(i * 5); seg(x + 4.4 * a, y0 + (6 - 2 * (y0 - 3)) * a + d, x + 4.4 * (1 - a), y0 + (6 - 2 * (y0 - 3)) * (1 - a) + d, 1.4); }
    },
    hold_line: function (v, n) { ink(0.45); seg(14, 0, 14, H, 1); ink(); var d = 11 - n * 8; seg(14 - d, 2, 14 - d, 10, 2); seg(14 + d, 2, 14 + d, 10, 2); },     // two jaws close on the line
    row_bend: function (v, n) { for (var y = 0; y < H; y++) rect(12.5 + n * 9 * Math.sin(y * 0.55), y, 3, 1.05); },
    row_slip: function (v, n) { for (var y = 0; y < H; y++) clipRect((((12.5 + (y - 5.5) * n * n * 7) % W) + W) % W, y, 3, 1.05); },   // leans, then runs off one side and back in at the other
    roll_arrow: function (v) { grey(0.45); seg(6, 6, 22, 6, 1); ink(); var y = 6 + v * 5, d = v > 0 ? 3 : -3; if (Math.abs(v) < 0.04) dot(14, 6, 2); else { seg(14, 6, 14, y, 1.6); seg(14, y, 11, y - d, 1.3); seg(14, y, 17, y - d, 1.3); } },
    // f_rulerow
    rule_bits: function (v) {                                       // the rule's eight outputs, neighborhood 111 first
        var i, r = Math.round(v);
        for (i = 0; i < 8; i++) { if ((r >> (7 - i)) & 1) ink(); else grey(0.28); rect(i * 3.5, 3, 3, 6); }
    },
    // f_substitution
    two_blocks: function (v) {                                      // the rule's two 2 x 2 blocks, A's then B's
        var i, r = Math.round(v);
        for (i = 0; i < 8; i++) { if ((r >> i) & 1) ink(); else grey(0.28); rect((i < 4 ? 2 : 16) + (i % 2) * 5, 1 + (Math.floor(i / 2) % 2) * 5, 4.4, 4.4); }
    },
    cell_count: function (v, n) {                                   // more, narrower cells as the number rises
        var i, c = 3 + Math.round(Math.sqrt(n) * 7);
        for (i = 0; i < c; i++) { if (i % 2) grey(0.28); else ink(); rect(i * W / c, 3, W / c - 0.4, 6); }
    },
    dot_square: function (v, n) {
        var r = 4.5, c = r * (1 - n), x;
        for (x = 6; x <= 22; x += 16) {
            g.move_to(ox + (x - r + c) * k, oy + (6 - r) * k);
            g.line_to(ox + (x + r - c) * k, oy + (6 - r) * k); g.line_to(ox + (x + r) * k, oy + (6 - r + c) * k);
            g.line_to(ox + (x + r) * k, oy + (6 + r - c) * k); g.line_to(ox + (x + r - c) * k, oy + (6 + r) * k);
            g.line_to(ox + (x - r + c) * k, oy + (6 + r) * k); g.line_to(ox + (x - r) * k, oy + (6 + r - c) * k);
            g.line_to(ox + (x - r) * k, oy + (6 - r + c) * k); g.close_path(); g.fill();
        }
    }
};

function paint() {
    var w = box.rect[2] - box.rect[0], sz = null, i, it, v, n;
    try { sz = mgraphics.size; } catch (e) { sz = null; }
    if (sz && sz.length >= 2 && sz[0] > 0) w = Math.min(w, sz[0]);
    for (i = 0; i < items.length; i++) {
        it = items[i];
        v = vals[it.name];
        if (it.off || v === undefined || !GLYPHS[it.type]) continue;
        k = 1; ox = it.x; oy = it.y;
        n = clamp((v - it.lo) / (it.hi - it.lo), 0, 1);
        ink();
        GLYPHS[it.type](v, n);
    }
}
