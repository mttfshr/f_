// f_stylus_display.js -- the Stylus panel's wave: one cycle of what is being played, left bright and right dim.
//   left <floats> / right <floats>   the newest wave, -1..1 (sent by f_stylus.js)
//   dsp 0|1       audio off says so over the wave; the module never switches it on
//   bypass 0|1    1 dims the drawing
inlets = 1; outlets = 0;
autowatch = 1;
mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var waves = {left: [], right: []}, audio = 0, dim = 0;

function left() { waves.left = arrayfromargs(arguments); mgraphics.redraw(); }
function right() { waves.right = arrayfromargs(arguments); mgraphics.redraw(); }
function dsp(v) { audio = v ? 1 : 0; mgraphics.redraw(); }
function bypass(v) { dim = v ? 1 : 0; mgraphics.redraw(); }

function trace(pts, gray, a) {
    var g = mgraphics, w = box.rect[2] - box.rect[0], h = box.rect[3] - box.rect[1], n = pts.length;
    if (n < 2) return;
    function Y(v) { return h / 2 - (h / 2 - 3) * Math.max(-1, Math.min(1, v)); }
    g.set_source_rgba(gray, gray, gray, a); g.set_line_width(1);
    g.move_to(3, Y(pts[0]));
    for (var i = 1; i <= n; i++) g.line_to(3 + (w - 6) * i / n, Y(pts[i % n]));
    g.stroke();
}
function paint() {
    var g = mgraphics, w = box.rect[2] - box.rect[0], h = box.rect[3] - box.rect[1], a = dim ? 0.3 : 1;
    g.set_source_rgba(0.05, 0.05, 0.05, 1); g.rectangle(0, 0, w, h); g.fill();
    g.set_source_rgba(0, 0.035, 0.227, 1); g.set_line_width(1); g.rectangle(0.5, 0.5, w - 1, h - 1); g.stroke();
    g.set_source_rgba(0.3, 0.3, 0.3, 0.6); g.move_to(3, h / 2); g.line_to(w - 3, h / 2); g.stroke();
    trace(waves.right, 0.45, a);
    trace(waves.left, 0.9, a);
    if (!audio) {
        g.set_source_rgba(0.05, 0.05, 0.05, 0.8); g.rectangle(w / 2 - 34, h / 2 - 8, 68, 16); g.fill();
        g.select_font_face("Ableton Sans Light"); g.set_font_size(9.5); g.set_source_rgba(0.8, 0.8, 0.8, 1);
        g.move_to(w / 2 - g.text_measure("audio is off")[0] / 2, h / 2 + 3); g.show_text("audio is off");
    }
}
