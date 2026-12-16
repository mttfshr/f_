// f_graph_dynamics.js -- the collapsible drawing under the f_dynamics panel: what the dials do together.
// Left: level in to level out. Right: a fixed test signal (gray) and the result (orange) over 2 s.
// The math is copied from src/f_dynamics/codebox_state.gen (gray input, no sidechain); it is not a render of the output.
// Clicking the bar at the top opens or closes it by resizing the enclosing bpatcher; the drawing itself never moves,
// a closed bpatcher just clips it. So the open state is saved with the parent patch as the bpatcher's height.
//
// jsarguments after the file name: <closed height> <open height>   (both in panel pixels; the bar starts BAR above closed)
autowatch = 1;
inlets = 1;
outlets = 0;
mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var CLOSED = +jsarguments[1], OPEN = +jsarguments[2], BAR = 12, POLL_MS = 50;
var NAMES = ["mode", "attack", "release", "threshold", "ratio", "hold", "hysteresis", "floor_gain", "knee", "makeup"];
var p = {}, last = "";
var g = mgraphics;

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function isOpen() {                       // standalone (no bpatcher): the whole window shows it
    var b = this.patcher.box, r;
    if (!b) return 1;
    r = b.rect;
    return (r[3] - r[1]) > (CLOSED + OPEN) / 2 ? 1 : 0;
}
isOpen.local = 1;

function poll() {
    var i, o, v, key = "";
    for (i = 0; i < NAMES.length; i++) {
        o = this.patcher.getnamed(NAMES[i]);
        if (!o) return;
        v = o.getvalueof();
        if (v instanceof Array) v = v[0];
        p[NAMES[i]] = v;
        key += v + " ";
    }
    key += isOpen.call(this);
    if (key !== last) { last = key; mgraphics.redraw(); }
}
var task = new Task(poll, this);
task.interval = POLL_MS;
task.repeat();
function freebang() { task.cancel(); }
function notifydeleted() { task.cancel(); }

function onclick(x, y) {
    var b = this.patcher.box, r, h, pr;
    if (y > BAR || !b) return;
    h = isOpen.call(this) ? CLOSED : OPEN;
    r = b.rect;
    b.rect = [r[0], r[1], r[2], r[1] + h];
    if (b.getattr("presentation")) {
        pr = b.getattr("presentation_rect");
        b.setattr("presentation_rect", pr[0], pr[1], pr[2], h);
    }
    poll.call(this);
}
onclick.local = 1;

// ---- the math --------------------------------------------------------------------------------------------------------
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

// ---- drawing ---------------------------------------------------------------------------------------------------------
function ink() { g.set_source_rgba(0.95, 0.65, 0.30, 1); }
function gray(q) { g.set_source_rgba(q, q, q, 1); }
function seg(x0, y0, x1, y1, w) { g.set_line_width(w || 1); g.move_to(x0, y0); g.line_to(x1, y1); g.stroke(); }
function path(pts, w) {
    var i;
    g.set_line_width(w);
    g.move_to(pts[0][0], pts[0][1]);
    for (i = 1; i < pts.length; i++) g.line_to(pts[i][0], pts[i][1]);
    g.stroke();
}
function frame(x, y, w, h) { gray(0.07); g.rectangle(x, y, w, h); g.fill(); gray(0.2); g.rectangle(x, y, w, h); g.set_line_width(1); g.stroke(); }
function label(s, x, y) { gray(0.7); g.select_font_face("Ableton Sans Light"); g.set_font_size(9.5); g.move_to(x, y); g.show_text(s); g.new_path(); }

function paint() {
    var w = box.rect[2] - box.rect[0], open = isOpen.call(this);
    label((open ? "▾" : "▸") + " graph", 6, 9);
    if (p.mode === undefined) return;
    var X = 4, Y = BAR + 4, W = 66, H = 80;
    var TX = X + W + 4, TW = 186 - TX, T = p.threshold, hi, lo, i, x, out, pts_in = [], pts_out = [], curve = [];
    function px(v) { return X + 4 + v * (W - 8); }
    function py(v) { return Y + H - 4 - clamp(v, 0, 1) * (H - 8); }
    gray(0); g.rectangle(0, BAR, 190, OPEN - CLOSED); g.fill();
    g.set_source_rgba(0, 0.035, 0.227, 1); g.rectangle(1, BAR, 188, OPEN - CLOSED - 1); g.set_line_width(2); g.stroke();
    frame(X, Y, W, H);
    gray(0.3); seg(px(0), py(0), px(1), py(1));
    if (p.mode === 3) {
        gray(0.55); seg(px(T), Y + 3, px(T), Y + H - 3);
        for (i = 0; i <= 50; i++) curve.push([px(i / 50), py(knee_out(i / 50) * p.makeup)]);
    } else if (p.mode === 1) {
        hi = Math.min(T + p.hysteresis * 0.5, 1); lo = Math.max(T - p.hysteresis * 0.5, 0);
        gray(0.55); seg(px(hi), Y + 3, px(hi), Y + H - 3); gray(0.35); seg(px(lo), Y + 3, px(lo), Y + H - 3);
        for (i = 0; i <= 50; i++) curve.push([px(i / 50), py(i / 50 * closed_gain(i / 50))]);
    } else {
        for (i = 0; i <= 50; i++) curve.push([px(i / 50), py(i / 50)]);
    }
    ink(); path(curve, 1.4);
    frame(TX, Y, TW, H);
    out = trace();
    for (i = 0; i < out.length; i++) {
        x = TX + 3 + i / (out.length - 1) * (TW - 6);
        pts_in.push([x, py(out[i][0])]); pts_out.push([x, py(out[i][1])]);
    }
    gray(0.4); path(pts_in, 1);
    ink(); path(pts_out, 1.4);
    label("in → out", X + 2, Y + H + 10);
    label("over 2 s", TX + 2, Y + H + 10);
}
