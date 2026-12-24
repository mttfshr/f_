// f_points_pad.js -- a drag pad for up to four numbered points (first used by f_tf_author).
// The pad holds no state: it polls number controls by scripting name and sends drags back to them, so a drag, a message,
// a preset or a pattr recall all show. A point whose type control reads 0 (Off) is hidden and can't be grabbed.
//
// Controls read: type_a x_a y_a ... type_d x_d y_d, positions 0 to 1 from the top left. A point set outside the frame is
// drawn on the pad's edge, hollow. Shift = fine.
autowatch = 1;
inlets = 1;
outlets = 0;
mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var KEYS = ["a", "b", "c", "d"], POLL_MS = 50, INSET = 7, GRAB = 14, FINE = 8, TAU = 2 * Math.PI;
var pts = [], last = "", held = -1, px = 0, py = 0, fx = 0, fy = 0;
var g = mgraphics;

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }

function read(name) {
    var o = this.patcher.getnamed(name), v;
    if (!o) return 0;
    v = o.getvalueof();
    return +(v instanceof Array ? v[0] : v);
}
read.local = 1;

function poll() {
    var i, now = [];
    for (i = 0; i < KEYS.length; i++) {
        now.push([read.call(this, "type_" + KEYS[i]), read.call(this, "x_" + KEYS[i]), read.call(this, "y_" + KEYS[i])]);
    }
    if (now.join() === last) return;
    last = now.join();
    pts = now;
    mgraphics.redraw();
}
var task = new Task(poll, this);
task.interval = POLL_MS;
task.repeat();
function freebang() { task.cancel(); }
function notifydeleted() { task.cancel(); }

function wide() { return mgraphics.size[0] - 2 * INSET; }
function tall() { return mgraphics.size[1] - 2 * INSET; }
function at(i) { return [INSET + clamp(pts[i][1], 0, 1) * wide(), INSET + clamp(pts[i][2], 0, 1) * tall()]; }

function nearest_point(x, y) {
    var i, q, d, best = GRAB, hit = -1;
    for (i = 0; i < pts.length; i++) {
        if (pts[i][0] < 0.5) continue;
        q = at(i);
        d = Math.sqrt((q[0] - x) * (q[0] - x) + (q[1] - y) * (q[1] - y));
        if (d < best) { best = d; hit = i; }
    }
    return hit;
}
nearest_point.local = 1;

function onclick(x, y) {
    held = nearest_point(x, y);
    if (held < 0) return;
    px = x;
    py = y;
    fx = clamp(pts[held][1], 0, 1);
    fy = clamp(pts[held][2], 0, 1);
    mgraphics.redraw();
}
onclick.local = 1;

function send(name, v) {
    var o = this.patcher.getnamed(name);
    if (o) o.message("float", v);
}
send.local = 1;

function ondrag(x, y, but, cmd, shift) {
    var k = shift ? FINE : 1;
    if (held < 0) return;
    if (x !== px || y !== py) {                  // the release event repeats the last position: nothing to send
        fx = clamp(fx + (x - px) / (wide() * k), 0, 1);
        fy = clamp(fy + (y - py) / (tall() * k), 0, 1);
        px = x;
        py = y;
        send.call(this, "x_" + KEYS[held], fx);
        send.call(this, "y_" + KEYS[held], fy);
        poll.call(this);
    }
    if (!but) { held = -1; mgraphics.redraw(); }
}
ondrag.local = 1;

function draw_point(i) {
    var q = at(i), out = pts[i][1] < 0 || pts[i][1] > 1 || pts[i][2] < 0 || pts[i][2] > 1, dark = out ? 0.95 : 0.05;
    g.set_source_rgba(0.95, 0.65, 0.30, i === held ? 1 : 0.85);
    g.arc(q[0], q[1], 6, 0, TAU);
    if (out) { g.set_line_width(1); g.stroke(); } else g.fill();
    g.set_source_rgba(dark, dark, dark, 1);
    g.select_font_face("Ableton Sans Light");
    g.set_font_size(9.5);
    g.move_to(q[0] - 2.6, q[1] + 3.4);
    g.show_text(String(i + 1));
    g.new_path();
}
draw_point.local = 1;

function paint() {
    var i;
    g.set_source_rgba(0.07, 0.07, 0.07, 1);
    g.rectangle(0, 0, mgraphics.size[0], mgraphics.size[1]);
    g.fill();
    g.set_source_rgba(0.25, 0.25, 0.25, 1);
    g.set_line_width(1);
    g.rectangle(INSET, INSET, wide(), tall());
    g.stroke();
    for (i = pts.length - 1; i >= 0; i--) if (pts[i][0] >= 0.5) draw_point(i);
}
