// f_panel_graph.js -- the collapsible drawing under a module panel: what the controls do, alone or together.
// Clicking the bar at the top opens or closes it by resizing the enclosing bpatcher; the drawing itself never moves, a
// closed bpatcher just clips it. So the open state is saved with the parent patch as the bpatcher's height.
// The math is copied by hand from each module's codebox and nothing checks that the two still agree; these are not
// renders of the output. Controls are polled by scripting name, so a drag, a message or a preset all show.
//
// jsarguments after the file name: <kind> <closed height> <open height> <width>   (panel pixels; see "panel_graph" in
// build/spec.md).  Kinds are the keys of DRAW; NAMES lists the controls each one reads.
autowatch = 1;
inlets = 1;
outlets = 0;
mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var KIND = String(jsarguments[1]), CLOSED = +jsarguments[2], OPEN = +jsarguments[3], WIDTH = +jsarguments[4];
// A fifth argument "inline": the drawing sits in the panel, with no bar and nothing to open.  It is drawn at
// WIDTH x OPEN and scaled into the box, keeping its shape.
var INLINE = jsarguments.length > 5 && String(jsarguments[5]) === "inline";
var BAR = 12, Y0 = BAR + 4, POLL_MS = 50, TAU = 2 * Math.PI, PI = Math.PI;
var NAMES = {
    dynamics: ["mode", "attack", "release", "threshold", "ratio", "hold", "hysteresis", "floor_gain", "knee", "makeup"],
    resonate: ["radius", "freq", "decay", "phase", "taps", "direction", "spacing", "echoes", "echo_decay", "kernel"],
    crossover: ["gain_low", "gain_mid", "gain_high", "mode", "crossover_low", "crossover_high"],
    grader: ["r_lift", "r_gamma", "r_gain", "g_lift", "g_gamma", "g_gain", "b_lift", "b_gamma", "b_gain", "m_lift", "m_gamma", "m_gain"],
    tone_curve: ["shadows", "midtones", "highlights", "edge_falloff", "low_mid", "mid_high"],
    blend: ["lvl_a", "lvl_b", "master", "dissolve_share", "mode"],
    stamp: ["threshold", "softness", "amount", "force", "rim", "attack", "release", "invert", "impulse"],
    timemap: ["depth", "offset"],
    vortex: ["cx", "cy", "convergence", "curl", "falloff"],
    flow: ["angle", "spread"],
    axisflow: ["mode", "angle", "gain"],
    stereo: ["lon", "lat", "spin", "proj", "circ"],
    lbm: ["omega", "inflow", "tilt"],
    gs: ["regime"],
    ripple: ["band", "mod_type", "depth", "tmr", "smr_mean", "smr_range", "smr_cycle"],
    purr: ["rate_hz", "amp_jit", "decay_ms", "tilt", "res_hz", "res_q", "breath_hz", "breath_skew", "breath_depth", "breath_rate_mod", "breath_shape"]
};
var p = {}, last = "", ready = false;
// A drawing that costs tens of ms to paint would stall Max while an LFO drives its controls, so while the values keep
// changing it is redrawn at most every SLOW ms, coarsely; the full drawing follows once they settle.
var SLOW = { stereo: 200 }, drawn = 0, moving = false;
var g = mgraphics;

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function mix(a, b, t) { return a + (b - a) * t; }
function fract(x) { return x - Math.floor(x); }
function smooth(a, b, x) { var t; if (b <= a) return x < a ? 0 : 1; t = clamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); }
function fit() {                          // inline: scale and offset from the drawing to the box
    var bw = mgraphics.size[0], bh = mgraphics.size[1], s = Math.min(bw / WIDTH, bh / (OPEN - CLOSED));
    return { s: s, x: (bw - WIDTH * s) / 2, y: (bh - (OPEN - CLOSED) * s) / 2 };
}
fit.local = 1;
function isOpen() {                       // standalone (no bpatcher): the whole window shows it
    var b = this.patcher.box, r;
    if (INLINE) return 1;
    if (!b) return 1;
    r = b.rect;
    return (r[3] - r[1]) > (CLOSED + OPEN) / 2 ? 1 : 0;
}
isOpen.local = 1;

function poll() {
    var i, o, v, key = "", names = NAMES[KIND];
    for (i = 0; i < names.length; i++) {
        o = this.patcher.getnamed(names[i]);
        if (!o) return;
        v = o.getvalueof();
        if (v instanceof Array) v = v[0];
        p[names[i]] = +v;
        key += v + " ";
    }
    ready = true;
    key += isOpen.call(this);
    var now = Date.now();
    if (key !== last) {
        if (SLOW[KIND]) {
            if (now - drawn < SLOW[KIND]) return;    // `last` is left alone, so this change is drawn later
            moving = now - drawn < 2 * SLOW[KIND];
            drawn = now;
        }
        last = key; mgraphics.redraw();
    } else if (moving && now - drawn >= 2 * SLOW[KIND]) { moving = false; mgraphics.redraw(); }
}
var task = new Task(poll, this);
task.interval = POLL_MS;
task.repeat();
function freebang() { task.cancel(); }
function notifydeleted() { task.cancel(); }

function set_control(name, v) {
    var o = this.patcher.getnamed(name);
    if (o) o.message("float", v);
}
set_control.local = 1;

var dragging = false;
function onclick(x, y) {
    var b = this.patcher.box, r, h, pr;
    dragging = false;
    if (INLINE) { var f = fit(); x = (x - f.x) / f.s; y = (y - f.y) / f.s + BAR; }
    if (!INLINE && y <= BAR) {
        if (!b) return;
        h = isOpen.call(this) ? CLOSED : OPEN;
        r = b.rect;
        b.rect = [r[0], r[1], r[2], r[1] + h];
        if (b.getattr("presentation")) {
            pr = b.getattr("presentation_rect");
            b.setattr("presentation_rect", pr[0], pr[1], pr[2], h);
        }
    } else if (KIND === "vortex") {
        dragging = true;
        point.call(this, x, y);
    } else if (KIND === "gs" && ready && y < Y0 + 36) {
        set_control.call(this, "regime", clamp(Math.floor((x - 4) / ((WIDTH - 8) / 5)), 0, 4));
    }
    poll.call(this);
}
function ondrag(x, y, but) {
    if (!dragging) return;
    if (INLINE) { var f = fit(); x = (x - f.x) / f.s; y = (y - f.y) / f.s + BAR; }
    point.call(this, x, y);
    poll.call(this);
    if (!but) dragging = false;
}
function point(x, y) {                    // drag in the vortex picture: move the center
    set_control.call(this, "cx", clamp((x - 4) / (WIDTH - 8), 0, 1));
    set_control.call(this, "cy", clamp((y - Y0) / 106, 0, 1));
}
onclick.local = 1;
ondrag.local = 1;
point.local = 1;

// ---- drawing primitives ----------------------------------------------------------------------------------------------
function rgb(r, gg, b, a) { g.set_source_rgba(r, gg, b, a === undefined ? 1 : a); }
function ink(a) { rgb(0.95, 0.65, 0.30, a); }
function cool() { rgb(0.35, 0.80, 0.80); }
function gray(q) { rgb(q, q, q); }
function rect(x, y, w, h) { g.rectangle(x, y, w, h); g.fill(); }
function seg(x0, y0, x1, y1, w) { g.set_line_width(w || 1); g.move_to(x0, y0); g.line_to(x1, y1); g.stroke(); }
function dot(x, y, r) { g.arc(x, y, r, 0, TAU); g.fill(); }
function path(pts, w) {
    var i;
    g.set_line_width(w);
    g.move_to(pts[0][0], pts[0][1]);
    for (i = 1; i < pts.length; i++) g.line_to(pts[i][0], pts[i][1]);
    g.stroke();
}
function frame(x, y, w, h) { gray(0.07); rect(x, y, w, h); gray(0.2); g.rectangle(x, y, w, h); g.set_line_width(1); g.stroke(); }
var SCALE = 1;                            // inline drawings are scaled; text stays at least 7 px on screen
function label(s, x, y, q, size) { gray(q === undefined ? 0.7 : q); g.select_font_face("Ableton Sans Light"); g.set_font_size(Math.max(size || 9.5, 7 / SCALE)); g.move_to(x, y); g.show_text(s); g.new_path(); }
function arrow(x, y, a, len, w) {
    var ex = x + len * Math.cos(a), ey = y + len * Math.sin(a);
    seg(x, y, ex, ey, w);
    seg(ex, ey, ex - 3 * Math.cos(a - 0.6), ey - 3 * Math.sin(a - 0.6), w);
    seg(ex, ey, ex - 3 * Math.cos(a + 0.6), ey - 3 * Math.sin(a + 0.6), w);
}
function plot(X, Y, W, H, lo, hi, fn, w, n) {          // fn(0..1) -> value in lo..hi, clipped to the box
    var i, pts = [];
    n = n || 100;
    for (i = 0; i <= n; i++) pts.push([X + 2 + (W - 4) * i / n, Y + H - 3 - (H - 6) * clamp((fn(i / n) - lo) / (hi - lo), 0, 1)]);
    path(pts, w || 1.3);
}
function cells(X, Y, W, H, nx, ny, fn) {               // fn(u, v) -> [r, g, b]
    var i, j, c;
    for (j = 0; j < ny; j++) for (i = 0; i < nx; i++) {
        c = fn((i + 0.5) / nx, (j + 0.5) / ny);
        rgb(clamp(c[0], 0, 1), clamp(c[1], 0, 1), clamp(c[2], 0, 1));
        rect(X + i * W / nx, Y + j * H / ny, W / nx + 0.5, H / ny + 0.5);
    }
}

// ---- f_dynamics ------------------------------------------------------------------------------------------------------
function knee_out(x) {                    // compressor static curve
    var kw = Math.max(p.knee, 1e-6), T = p.threshold, R = p.ratio, q;
    if (x > T + p.knee * 0.5) return T + (x - T) / R;
    if (x <= T - p.knee * 0.5) return x;
    q = x - T + kw * 0.5;
    return x + (1 / R - 1) * q * q / (kw * 2);
}
function closed_gain(x) {                 // gate / expander gain of a closed gate
    if (x <= 0) return p.floor_gain;
    return Math.max(Math.min(Math.pow(Math.max(x, 1e-6) / Math.max(p.threshold, 1e-6), Math.max(p.ratio - 1, 0)), 1), p.floor_gain);
}
function test_signal(t) { return t < 150 ? 0.08 : t < 450 ? 0.9 : t < 800 ? 0.15 : t < 880 ? 0.7 : t < 1200 ? 0.08 : t < 1600 ? 0.55 : 0.08; }
function trace() {                        // [input, output] per 1/60 s frame
    var dt = 1000 / 60, ka = p.attack > 0 ? 1 - Math.exp(-dt / p.attack) : 1, kr = p.release > 0 ? 1 - Math.exp(-dt / p.release) : 1;
    var v = 0.08, hold = 0, gg = 0, flag = 0, cg = 1, out = [], t, x, o, up, open, band, tick, c, gt;
    for (t = 0; t < 2000; t += dt) {
        x = test_signal(t);
        if (p.mode === 0) { v += (x > v ? ka : kr) * (x - v); o = v; }
        else if (p.mode === 2) {
            up = x >= v;
            hold = up ? p.hold : Math.max(hold > 0 ? hold - dt : hold, 0);
            if (up) v += ka * (x - v); else if (hold <= 0) v += kr * (x - v);
            o = v;
        } else if (p.mode === 1) {
            open = x >= p.threshold + p.hysteresis * 0.5;
            band = flag > 0 && x >= Math.max(p.threshold - p.hysteresis * 0.5, 0);
            tick = flag > 0 && hold > 0;
            flag = (open || band || tick) ? 1 : 0;
            hold = (open || band) ? p.hold : Math.max(tick ? hold - dt : hold, 0);
            gg += (flag > gg ? ka : kr) * (flag - gg);
            c = closed_gain(x);
            o = x * (c + gg * (1 - c));
        } else {
            gt = x > 1e-6 ? knee_out(x) / x : 1;
            cg += (gt < cg ? ka : kr) * (gt - cg);
            o = clamp(x * cg * p.makeup, 0, 1);
        }
        out.push([x, o]);
    }
    return out;
}


var DRAW = {};
DRAW.dynamics = function () {             // level in to level out; a fixed test signal and the result over 2 s
    var X = 4, Y = Y0, W = 66, H = 80, TX = X + W + 4, TW = WIDTH - 4 - TX, T = p.threshold, hi, lo, i, x, out, a = [], b = [], c = [];
    function px(v) { return X + 4 + v * (W - 8); }
    function py(v) { return Y + H - 4 - clamp(v, 0, 1) * (H - 8); }
    frame(X, Y, W, H);
    gray(0.3); seg(px(0), py(0), px(1), py(1));
    if (p.mode === 3) {
        gray(0.55); seg(px(T), Y + 3, px(T), Y + H - 3);
        for (i = 0; i <= 50; i++) c.push([px(i / 50), py(knee_out(i / 50) * p.makeup)]);
    } else if (p.mode === 1) {
        hi = Math.min(T + p.hysteresis * 0.5, 1); lo = Math.max(T - p.hysteresis * 0.5, 0);
        gray(0.55); seg(px(hi), Y + 3, px(hi), Y + H - 3); gray(0.35); seg(px(lo), Y + 3, px(lo), Y + H - 3);
        for (i = 0; i <= 50; i++) c.push([px(i / 50), py(i / 50 * closed_gain(i / 50))]);
    } else {
        for (i = 0; i <= 50; i++) c.push([px(i / 50), py(i / 50)]);
    }
    ink(); path(c, 1.4);
    frame(TX, Y, TW, H);
    out = trace();
    for (i = 0; i < out.length; i++) {
        x = TX + 3 + i / (out.length - 1) * (TW - 6);
        a.push([x, py(out[i][0])]); b.push([x, py(out[i][1])]);
    }
    gray(0.4); path(a, 1);
    ink(); path(b, 1.4);
    label("in → out", X + 2, Y + H + 10);
    label("over 2 s", TX + 2, Y + H + 10);
};

DRAW.resonate = function () {             // the weights sampled along the field, against distance (axis: Radius maximum)
    var X = 4, Y = Y0, W = WIDTH - 8, H = 70, mid = Y + H / 2, cx = X + W / 2, sc = (W / 2 - 4) / 0.3;
    var taps = Math.round(p.taps), fwd = Math.round(p.direction) <= 1, bwd = Math.round(p.direction) !== 1;
    var comb = p.kernel > 0.5, ph = p.phase * TAU, i, n;
    function stem(d, h) {
        var s, x, list = [fwd ? 1 : 0, bwd ? -1 : 0];
        if (d > 0.3) return;
        for (s = 0; s < 2; s++) if (list[s]) {
            x = cx + list[s] * d * sc;
            seg(x, mid, x, mid - h * (H / 2 - 5), comb ? 2 : 1);
            if (comb) dot(x, mid - h * (H / 2 - 5), 1.6);
        }
    }
    frame(X, Y, W, H);
    gray(0.27); seg(X + 2, mid, X + W - 2, mid);
    n = comb ? Math.round(p.echoes) : taps;
    ink();
    for (i = 1; i < n; i++) {
        if (comb) stem(i * Math.round(p.spacing) * p.radius / taps, Math.pow(Math.abs(p.echo_decay), i) * (p.echo_decay < 0 && i % 2 ? -1 : 1));
        else stem(i * p.radius / taps, Math.exp(-p.decay * i / taps) * Math.cos(TAU * Math.min(p.freq, taps / 2) * i / taps + ph));
    }
    gray(1); seg(cx, mid, cx, mid - (comb ? 1 : Math.cos(ph)) * (H / 2 - 5), 2);
    if (bwd) label("← behind", X + 2, Y + H + 10, 0.5);
    label("pixel", cx - 11, Y + H + 10);
    if (fwd) label("ahead →", X + W - 36, Y + H + 10, 0.5);
};

DRAW.crossover = function () {            // the three bands against spatial frequency (log); white is outlet 0
    var X = 4, Y = Y0, W = WIDTH - 8, H = 80, lo = Math.min(p.crossover_low, p.crossover_high), hi = Math.max(p.crossover_low, p.crossover_high);
    var cuts = [lo, hi], i, x;
    function resp(t, c) { var f = Math.pow(2, t * 8) / c; return Math.exp(-Math.LN2 * f * f); }
    function low(t) { return resp(t, lo); }
    function upto(t) { return resp(t, hi); }
    frame(X, Y, W, H);
    for (i = 0; i < 2; i++) {
        x = X + 2 + (W - 4) * Math.log(cuts[i]) / Math.LN2 / 8;
        gray(0.4); seg(x, Y + 2, x, Y + H - 2);
        label(String(Math.round(cuts[i])), x - 6, Y + H + 10, 0.6);
    }
    rgb(0.35, 0.47, 0.9); plot(X, Y, W, H, 0, 2.2, function (t) { return p.gain_low * low(t); });
    cool(); plot(X, Y, W, H, 0, 2.2, function (t) { return p.gain_mid * (upto(t) - low(t)); });
    ink(); plot(X, Y, W, H, 0, 2.2, function (t) { return p.gain_high * (1 - upto(t)); });
    gray(0.85); plot(X, Y, W, H, 0, 2.2, function (t) {
        return p.mode > 0.5 ? p.gain_low * low(t) + p.gain_mid * (upto(t) - low(t)) + p.gain_high * (1 - upto(t)) : 1; }, 1);
    label("coarse", X + 2, Y + H + 10, 0.5);
    label("fine", X + W - 18, Y + H + 10, 0.5);
};

function grade_curve(c, x) {
    var v = Math.pow(2, p[c + "_gain"]) * Math.pow(clamp(x + p[c + "_lift"], 0, 1), 1 / Math.max(Math.pow(2, p[c + "_gamma"]), 0.001));
    return Math.pow(2, p.m_gain) * Math.pow(clamp(v + p.m_lift, 0, 1), 1 / Math.max(Math.pow(2, p.m_gamma), 0.001));
}
DRAW.grader = function () {               // R, G, B transfer curves with master applied; a gray ramp before and after
    var X = 4, Y = Y0, W = WIDTH - 8, H = 90;
    frame(X, Y, W, H);
    gray(0.27); seg(X + 2, Y + H - 3, X + W - 2, Y + 3);
    rgb(0.92, 0.31, 0.31); plot(X, Y, W, H, 0, 1, function (x) { return grade_curve("r", x); });
    rgb(0.31, 0.78, 0.35); plot(X, Y, W, H, 0, 1, function (x) { return grade_curve("g", x); });
    rgb(0.35, 0.51, 1.0, 0.85); plot(X, Y, W, H, 0, 1, function (x) { return grade_curve("b", x); });
    cells(X, Y + H + 3, W, 10, 48, 1, function (x) { return [x, x, x]; });
    cells(X, Y + H + 15, W, 10, 48, 1, function (x) { return [grade_curve("r", x), grade_curve("g", x), grade_curve("b", x)]; });
};

DRAW.tone_curve = function () {           // the resulting curve with the middle band shaded, and a gray ramp
    var X = 4, Y = Y0, W = WIDTH - 8, H = 94, e = p.edge_falloff, lm = Math.min(p.low_mid, p.mid_high), mh = Math.max(p.low_mid, p.mid_high);
    function f(x) {
        var sw = 1 - smooth(lm - e, lm + e, x), hw = smooth(mh - e, mh + e, x), mw = Math.max(1 - sw - hw, 0);
        return clamp(x + p.shadows * sw + p.midtones * mw + p.highlights * hw, 0, 1);
    }
    frame(X, Y, W, H);
    rgb(1, 1, 1, 0.06); rect(X + 2 + (W - 4) * lm, Y + 2, (W - 4) * (mh - lm), H - 4);
    gray(0.27); seg(X + 2, Y + H - 3, X + W - 2, Y + 3);
    ink(); plot(X, Y, W, H, 0, 1, f, 1.5, 150);
    cells(X, Y + H + 3, W, 12, 48, 1, function (x) { var y = f(x); return [y, y, y]; });
};

function lum(c) { return 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]; }
function hard(a, b) { return b <= 0.5 ? 2 * a * b : 1 - 2 * (1 - a) * (1 - b); }
function sep(a, b, m) {
    var d;
    switch (m) {
    case 0: return a + b;
    case 2: return Math.min(a, b);
    case 3: return a * b;
    case 4: return a === 1 ? 1 : b === 0 ? 0 : 1 - Math.min(1, (1 - a) / Math.max(b, 1e-6));
    case 5: return a + b - 1;
    case 7: return Math.max(a, b);
    case 8: return 1 - (1 - a) * (1 - b);
    case 9: return a === 0 ? 0 : b === 1 ? 1 : Math.min(1, a / Math.max(1 - b, 1e-6));
    case 11: return a <= 0.5 ? 2 * a * b : 1 - 2 * (1 - a) * (1 - b);
    case 12: d = a <= 0.25 ? ((16 * a - 12) * a + 4) * a : Math.sqrt(Math.max(a, 0));
        return b <= 0.5 ? a - (1 - 2 * b) * a * (1 - a) : a + (2 * b - 1) * (d - a);
    case 13: return hard(a, b);
    case 14: return b <= 0.5 ? 1 - (1 - a) / Math.max(2 * b, 1e-6) : a / Math.max(2 * (1 - b), 1e-6);
    case 15: return a + 2 * b - 1;
    case 16: return b <= 0.5 ? Math.min(a, 2 * b) : Math.max(a, 2 * b - 1);
    case 17: return a + b >= 1 ? 1 : 0;
    case 18: return Math.abs(a - b);
    case 19: return a + b - 2 * a * b;
    case 20: return a - b;
    case 21: return b <= 1e-6 ? 1 : a / b;
    }
    return b;
}
function setlum(c, l) {
    var d = l - lum(c), o = [c[0] + d, c[1] + d, c[2] + d], L = lum(o), n = Math.min(o[0], o[1], o[2]), x = Math.max(o[0], o[1], o[2]), i;
    for (i = 0; i < 3; i++) {
        if (n < 0) o[i] = L + (o[i] - L) * L / Math.max(L - n, 1e-6);
        if (x > 1) o[i] = L + (o[i] - L) * (1 - L) / Math.max(x - L, 1e-6);
    }
    return o;
}
function sat(c) { return Math.max(c[0], c[1], c[2]) - Math.min(c[0], c[1], c[2]); }
function setsat(c, s) {
    var n = Math.min(c[0], c[1], c[2]), x = Math.max(c[0], c[1], c[2]);
    return [x > n ? (c[0] - n) * s / (x - n) : 0, x > n ? (c[1] - n) * s / (x - n) : 0, x > n ? (c[2] - n) * s / (x - n) : 0];
}
function blend_px(a, b, m, u, v) {
    if (m === 1) return fract(Math.sin(u * 127.1 + v * 311.7) * 43758.5453) < 1 ? b : a;
    if (m === 6) return lum(b) < lum(a) ? b : a;
    if (m === 10) return lum(b) > lum(a) ? b : a;
    if (m === 22) return setlum(setsat(b, sat(a)), lum(a));
    if (m === 23) return setlum(setsat(a, sat(b)), lum(a));
    if (m === 24) return setlum(b, lum(a));
    if (m === 25) return setlum(a, lum(b));
    return [sep(a[0], b[0], m), sep(a[1], b[1], m), sep(a[2], b[2], m)];
}
DRAW.blend = function () {                // out against base, a line per layer level; two color ramps blended
    var X = 4, Y = Y0, H = 82, LW = Math.floor((WIDTH - 12) / 2), RX = X + LW + 4, RW = WIDTH - 4 - RX, m = Math.round(p.mode), op = p.master, share = p.dissolve_share / 100, k;
    function one(x, y) { var a = x * p.lvl_a, b = y * p.lvl_b; return clamp(blend_px([a, a, a], [b, b, b], m, x, y)[0] * op, 0, 1); }
    function hue(h, l) { return [clamp(l + 0.45 * Math.cos(TAU * h), 0, 1), clamp(l + 0.45 * Math.cos(TAU * (h - 1 / 3)), 0, 1), clamp(l + 0.45 * Math.cos(TAU * (h - 2 / 3)), 0, 1)]; }
    function curve(y) { rgb(0.25 + y * 0.7, 0.5 + y * 0.43, 0.55 + y * 0.4); plot(X, Y, LW, H, 0, 1, function (x) { return one(x, y); }, 1.1, 60); }
    frame(X, Y, LW, H);
    if (m !== 1 && m < 22 && m !== 6 && m !== 10) for (k = 0; k <= 4; k++) curve(k / 4);
    else label(m === 1 ? "random pick" : "color mode", X + 14, Y + H / 2 + 3, 0.55);
    cells(RX, Y, RW, H, 30, 28, function (u, v) {
        var a = hue(u * 0.8, 0.5), b = hue(0.55 - v * 0.5, 0.15 + v * 0.7), c, i;
        for (i = 0; i < 3; i++) { a[i] *= p.lvl_a; b[i] *= p.lvl_b; }
        if (m === 1) c = fract(Math.sin(Math.floor(u * 30) * 127.1 + Math.floor(v * 28) * 311.7) * 43758.5453) < share ? b : a;
        else c = blend_px(a, b, m, u, v);
        return [c[0] * op, c[1] * op, c[2] * op];
    });
    label("base →", X + 1, Y + H + 10, 0.5);
    label("layer ↓ on base →", RX, Y + H + 10, 0.5);
};

DRAW.stamp = function () {                // the envelope for a 20-frame press; a test disc as ink, with rim impulses
    var X = 4, Y = Y0, H = 76, LW = Math.floor((WIDTH - 12) / 2), RX = X + LW + 4, RW = WIDTH - 4 - RX;
    var e = 0, pts = [], i, j, on, k, lo, hi, rr, x, y, dx, dy, t, m;
    function rate(f) { return f <= 0 ? 1 : 1 - Math.exp(-1 / f); }
    function cov(u, v) {
        var l = clamp(1 - Math.sqrt(Math.pow((u - 0.5) * RW / H, 2) + Math.pow(v - 0.5, 2)) / 0.42, 0, 1), c = smooth(lo, Math.max(hi, lo + 1e-5), l);
        return p.invert > 0.5 ? 1 - c : c;
    }
    frame(X, Y, LW, H);
    for (i = 0; i < 60; i++) {
        on = i >= 4 && i < 24 ? 1 : 0;
        k = rate(on > e ? p.attack : p.release);
        e += (on - e) * k;
        if (e < 0.001) e = 0;
        pts.push([X + 2 + (LW - 4) * i / 59, Y + H - 4 - (H - 8) * e]);
    }
    rgb(1, 1, 1, 0.07); rect(X + 2 + (LW - 4) * 4 / 59, Y + 2, (LW - 4) * 20 / 59, H - 4);
    ink(); path(pts, 1.5);
    lo = Math.max(p.threshold - p.softness / 2, 0); hi = p.threshold + p.softness / 2;
    frame(RX, Y, RW, H);
    cells(RX + 1, Y + 1, RW - 2, H - 2, 34, 28, function (u, v) { var c = Math.min(1, cov(u, v) * p.amount); return [c, c, c]; });
    rr = Math.max(0.02, p.rim * 4);
    ink();
    for (j = 1; j < 8; j++) for (i = 1; i < 9; i++) {
        x = i / 9; y = j / 8;
        dx = cov(x - rr, y) - cov(x + rr, y); dy = cov(x, y - rr) - cov(x, y + rr);
        if (p.impulse > 0.5) { t = dx; dx = -dy; dy = t; }
        m = Math.sqrt(dx * dx + dy * dy) * p.force;
        if (m > 0.05) arrow(RX + 1 + (RW - 2) * x, Y + 1 + (H - 2) * y, Math.atan2(dy, dx), 3 + 7 * Math.min(m, 1), 1);
    }
    label("press → level", X + 1, Y + H + 10, 0.5);
    label("ink + impulse", RX + 1, Y + H + 10, 0.5);
};

DRAW.timemap = function () {              // which part of the 121 stored frames is in reach
    var W = WIDTH - 8, o = clamp(p.offset, 0, 120), e = clamp(p.offset + p.depth, 0, 120);
    function at(f) { return 6 + (W - 4) * (1 - f / 120); }
    frame(4, Y0, W, 20);
    ink(); rect(at(e), Y0 + 4, at(o) - at(e), 12);
    label("120 frames ago", 5, Y0 + 30, 0.5);
    label("now", W - 14, Y0 + 30, 0.5);
};

function vortex_kind() {
    var a = Math.abs(p.convergence), b = Math.abs(p.curl), m = p.convergence > 0 ? "sink" : "source";
    if (a < 0.05 && b < 0.05) return "no field";
    if (b < a * 0.25) return m;
    if (a < b * 0.25) return "center (pure swirl)";
    return "spiral " + m;
}
DRAW.vortex = function () {               // the field from the dials (modulation inputs not shown); drag to move it
    var X = 4, Y = Y0, W = WIDTH - 8, H = 106, i, j, u, v, dx, dy, r, rs, rx, ry, s, fx, fy, m;
    frame(X, Y, W, H);
    ink();
    var nx = W > H * 1.3 ? 12 : 9, ny = W > H * 1.3 ? 7 : 9;
    for (j = 0; j < ny; j++) for (i = 0; i < nx; i++) {
        u = (i + 0.5) / nx; v = (j + 0.5) / ny;
        dx = u - p.cx; dy = v - p.cy; r = Math.sqrt(dx * dx + dy * dy); rs = Math.max(r, 1e-4);
        rx = dx / rs; ry = dy / rs; s = Math.exp(-r * Math.max(p.falloff, 0));
        fx = (-p.convergence * rx - p.curl * ry) * s; fy = (-p.convergence * ry + p.curl * rx) * s;
        m = Math.sqrt(fx * fx + fy * fy);
        if (m >= 0.01) arrow(X + u * W, Y + v * H, Math.atan2(fy * H, fx * W), 2 + 8 * Math.min(m, 1), 1);
    }
    gray(1); dot(X + clamp(p.cx, 0, 1) * W, Y + clamp(p.cy, 0, 1) * H, 2.5);
    label(vortex_kind(), X + 1, Y + H + 11, 0.8);
};

DRAW.flow = function () {                 // arrows over a black-to-white ramp: Angle turns all, Spread bends by level
    var X = 4, W = WIDTH - 8, i, j, u, a, x, y;
    cells(X, Y0, W, 54, 32, 1, function (q) { return [q * 0.55, q * 0.55, q * 0.55]; });
    ink();
    for (j = 0; j < 3; j++) for (i = 0; i < 10; i++) {
        u = (i + 0.5) / 10; a = p.angle * TAU + (u - 0.5) * p.spread * TAU; x = X + W * u; y = Y0 + 10 + j * 17;
        arrow(x - 5 * Math.cos(a), y - 5 * Math.sin(a), a, 10, 1.2);
    }
};

DRAW.axisflow = function () {             // gray rings stand in for image edges; arrows are the output field
    var X = 4, Y = Y0, W = WIDTH - 8, H = 104, cx = X + W / 2, cy = Y + H / 2, radii = [16, 32, 48], ra = p.angle * PI / 180;
    var rx = Math.cos(ra), ry = Math.sin(ra), i, j, k, x, y, th, c2, s2, ax, ay, vx, vy, m, pts;
    frame(X, Y, W, H);
    gray(0.27);
    for (k = 0; k < 3; k++) {
        pts = [];
        for (i = 0; i <= 40; i++) pts.push([cx + radii[k] * 1.3 * Math.cos(TAU * i / 40), cy + radii[k] * Math.sin(TAU * i / 40)]);
        path(pts, 2);
    }
    for (j = 0; j < 7; j++) for (i = 0; i < 9; i++) {
        x = X + 9 + i * (W - 18) / 8; y = Y + 8 + j * 15;
        th = Math.atan2((y - cy) * 1.69, x - cx); c2 = Math.cos(2 * th); s2 = Math.sin(2 * th);
        ax = 0.5 * ((1 + c2) * rx + s2 * ry); ay = 0.5 * (s2 * rx + (1 - c2) * ry);
        vx = (p.mode > 0.5 ? ax : rx - ax) * p.gain; vy = (p.mode > 0.5 ? ay : ry - ay) * p.gain;
        m = Math.sqrt(vx * vx + vy * vy);
        ink();
        if (m > 0.06) arrow(x, y, Math.atan2(vy, vx), 2 + 8 * Math.min(m, 1), 1);
        else { gray(0.35); dot(x, y, 1); }
    }
};

DRAW.stereo = function () {               // a latitude / longitude grid through the module formula
    var W = 110, X = (WIDTH - W) / 2, lo = (p.lon - 0.5) * TAU, la = (p.lat - 0.5) * PI, sp = p.spin * TAU;
    var ca = Math.cos(la), sa = Math.sin(la), cb = Math.cos(lo), sb = Math.sin(lo), cs = Math.cos(sp), ss = Math.sin(sp);
    function at(u, v) {
        var zx = (u - 0.5) * 2, zy = (v - 0.5) * 2, r2 = zx * zx + zy * zy, den = 1 + r2, sx, sy, sz, rx, ry, rz, ux, uy;
        if (p.circ > 0.5 && r2 > 1) return [0, 0, 0];
        sx = mix(zx, 2 * zx / den, p.proj); sy = mix(zy, 2 * zy / den, p.proj);
        sz = mix(Math.sqrt(Math.max(1 - r2, 0)), (1 - r2) / den, p.proj);
        rx = cs * cb * sx + (cs * sb * sa - ss * ca) * sy + (cs * sb * ca + ss * sa) * sz;
        ry = ss * cb * sx + (ss * sb * sa + cs * ca) * sy + (ss * sb * ca - cs * sa) * sz;
        rz = -sb * sx + cb * sa * sy + cb * ca * sz;
        ux = Math.atan2(ry, rx) / TAU + 0.5; uy = Math.asin(clamp(rz, -1, 1)) / PI + 0.5;
        if (fract(ux * 12) < 0.07 || fract(uy * 6) < 0.07) return [0.8, 0.8, 0.8];
        return uy < 0.5 ? [0.08, 0.2 + 0.2 * ux, 0.35] : [0.35, 0.16 + 0.15 * ux, 0.08];
    }
    if (moving) { cells(X, Y0, W, W, 55, 55, at); return; }
    cells(X, Y0, W, W, W, W, function (u, v) {      // one cell a point, 2 x 2 samples each, so lines and rim are smooth
        var d = 0.25 / W, a = at(u - d, v - d), b = at(u + d, v - d), c = at(u - d, v + d), e = at(u + d, v + d);
        return [(a[0] + b[0] + c[0] + e[0]) / 4, (a[1] + b[1] + c[1] + e[1]) / 4, (a[2] + b[2] + c[2] + e[2]) / 4];
    });
};

DRAW.lbm = function () {                  // a schematic: the wind meeting an obstacle, and the viscosity Omega gives
    var W = WIDTH - 8, a = p.tilt * PI / 180, len = 6 + p.inflow * 400, nu = (1 / p.omega - 0.5) / 3, i;
    frame(4, Y0, W, 64);
    ink();
    for (i = 0; i < 5; i++) arrow(12, Y0 + 10 + i * 11, a, len, 1);
    gray(0.87); dot(4 + W * 0.45, Y0 + 32, 9);
    label("obstacle (inlet 0)", clamp(16 + len, 4 + W * 0.45 - 36, Math.max(W - 72, 8)), Y0 + 57, 0.5);   // clear of the arrows
    frame(50, Y0 + 72, W - 80, 8);
    ink(); rect(51, Y0 + 73, (W - 82) * clamp(nu / 0.167, 0.005, 1), 6);
    label("viscosity", 5, Y0 + 79, 0.6);
    label(nu.toFixed(3), W - 22, Y0 + 79, 0.6);
};

var gs_images = null;
DRAW.gs = function () {                   // what each whole value of Regime settles into (stills from the Python mirror)
    var names = ["Gliders", "Maze", "Worms", "Mitosis", "Chaos"], step = (WIDTH - 8) / 5, S = Math.min(28, step - 1), i, x, near = Math.round(p.regime);
    if (!gs_images) {
        gs_images = [];
        for (i = 0; i < 5; i++) gs_images.push(new Image("f_gs_regime_" + i + ".png"));
    }
    for (i = 0; i < 5; i++) {
        x = 4 + i * step;
        g.save(); g.translate(x, Y0 + 6); g.scale(S / 128, S / 128); g.image_surface_draw(gs_images[i]); g.restore();
        if (i === near) { ink(); g.set_line_width(1.2); g.rectangle(x, Y0 + 6, S, S); g.stroke(); }
        label(names[i], x, Y0 + 43, i === near ? 1 : 0.5, 7);
    }
    x = 4 + S / 2 + p.regime * step;
    ink(); g.move_to(x, Y0 + 5); g.line_to(x - 3, Y0); g.line_to(x + 3, Y0); g.close_path(); g.fill();
};

DRAW.ripple = function () {               // the modulated band over one SMR cycle
    var W = WIDTH - 8, H = 80, T = p.smr_cycle, lo = Math.pow(2, (p.band - 1) / 2), hi = Math.pow(2, (p.band + 1) / 2);
    cells(4, Y0, W, H, 150, 36, function (u, v) {
        var t = u * T, S = p.smr_mean + p.smr_range * Math.sin(TAU * t / T), m = Math.sin(TAU * (p.tmr * t + (0.5 - v) * S)), a;
        if (p.mod_type > 0.5) { a = m * 0.5 + 0.5; return [a * p.depth * 0.9, 0.15 + 0.2 * a, 0.4]; }
        a = (1 + p.depth * m) / 2;
        return [a * 0.95, a * 0.65, a * 0.30];
    });
    label(hi.toFixed(1) + " kHz", 6, Y0 + 10, 1);
    label(lo.toFixed(1) + " kHz", 6, Y0 + H - 4, 1);
    label(T.toFixed(1) + " s" + (p.mod_type > 0.5 ? "  (color = phase)" : ""), 4, Y0 + H + 10, 0.6);
};

DRAW.purr = function () {                 // loudness and click rate over two breaths; 200 ms of clicks through the resonator
    var W = WIDTH - 8, fi = 0.5 - 0.4 * p.breath_skew, sr = 4000, n = 800, seed = 7, ph = 1, env = 0, lp = 0, y1 = 0, y2 = 0;
    var co = Math.exp(-1 / (p.decay_ms * 0.001 * sr)), q = Math.pow(p.res_q, 48000 / sr), w0 = TAU * p.res_hz / sr, out = [], pk = 1e-9, i, y, pts = [];
    function rnd() { seed = (seed * 16807) % 2147483647; return seed / 2147483647 * 2 - 1; }
    function breath(x) {
        var a = x < fi ? 0.5 * x / fi : 0.5 + 0.5 * (x - fi) / (1 - fi);
        return mix(0.5 - 0.5 * Math.cos(TAU * a), 0.5 - 0.5 * Math.cos(2 * TAU * a), p.breath_shape);
    }
    frame(4, Y0, W, 56);
    cool(); plot(4, Y0, W, 56, 0, 1, function (t) { return (1 - p.breath_depth) + p.breath_depth * breath(fract(t * 2)); }, 1.5, 150);
    ink(); plot(4, Y0, W, 56, 0, 2, function (t) { return 1 + p.breath_rate_mod * breath(fract(t * 2)); }, 1, 150);
    label("two breaths = " + (2 / p.breath_hz).toFixed(1) + " s", W - 100, Y0 + 66, 0.6);
    frame(4, Y0 + 70, W, 50);
    for (i = 0; i < n; i++) {
        ph += p.rate_hz / sr;
        if (ph >= 1) { ph -= 1; env = 1 + p.amp_jit * rnd(); } else env *= co;
        lp += p.tilt * (rnd() - lp);
        y = lp * env * (1 - q) + 2 * q * Math.cos(w0) * y1 - q * q * y2;
        y2 = y1; y1 = y;
        out.push(y);
        pk = Math.max(pk, Math.abs(y));
    }
    for (i = 0; i < n; i++) pts.push([6 + (W - 4) * i / (n - 1), Y0 + 95 - 22 * out[i] / pk]);
    gray(0.8); path(pts, 0.7);
};

function paint() {
    var open = isOpen.call(this), f;
    if (INLINE) {
        f = fit(); SCALE = f.s;
        g.translate(f.x, f.y - BAR * f.s);
        g.scale(f.s, f.s);
    } else {
        gray(0); rect(0, 0, WIDTH, BAR);
        label((open ? "▾" : "▸") + " graph", 6, 9);
    }
    if (!ready) return;
    gray(0); rect(0, BAR, WIDTH, OPEN - CLOSED);
    rgb(0, 0.035, 0.227); g.rectangle(1, BAR, WIDTH - 2, OPEN - CLOSED - 1); g.set_line_width(2); g.stroke();
    DRAW[KIND]();
}
