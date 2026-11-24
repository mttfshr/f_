// f_lfo_display.js -- jsui waveform display for f_lfo. It holds no shape math: the engine (f_lfo.js) sends everything.
//   range <lo> <hi>    value axis (0 1, or -1 1 when bipolar)
//   curve <floats>     one cycle of the output window, evenly spaced from phase 0 to the end of the cycle
//   marker <p> <y>     position in the cycle (0..1) and the current output value
//   active 0|1         0 dims the drawing and the marker
inlets = 1; outlets = 0;
autowatch = 1;
mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var lo = 0, hi = 1, pts = [], mp = 0, my = 0.5, haveMarker = false, active = 1;

function range(a, b) { lo = Number(a); hi = Number(b); if (!(hi > lo)) { lo = 0; hi = 1; } mgraphics.redraw(); }
function curve() { pts = arrayfromargs(arguments).map(Number); mgraphics.redraw(); }
function marker(p, y) { mp = Number(p); my = Number(y); haveMarker = true; mgraphics.redraw(); }
function active_(v) { }
function anything() { if (messagename == "active") { active = Number(arguments[0]) ? 1 : 0; mgraphics.redraw(); } }
function msg_int(v) { }

var posted = "";
function dims() {                                            // the drawing area: the smaller of box.rect and mgraphics.size (Matt saw the curve and marker span only half the box, 2026-11-23)
  var w = box.rect[2] - box.rect[0], h = box.rect[3] - box.rect[1], sz = null, note;
  try { sz = mgraphics.size; } catch (e) { sz = null; }
  if (sz && sz.length >= 2 && sz[0] > 0 && sz[1] > 0) { w = Math.min(w, sz[0]); h = Math.min(h, sz[1]); }
  note = "f_lfo_display: box.rect " + box.rect.join(" ") + ", mgraphics.size " + (sz ? sz.join(" ") : "none") + ", using " + w + " x " + h + "\n";
  if (note !== posted) { post(note); posted = note; }
  return [w, h];
}
function paint() {
  var d = dims(), g = mgraphics, w = d[0], h = d[1], pad = 4, x0 = pad, x1 = w - pad, y0 = pad, y1 = h - pad;
  var a = active ? 1 : 0.35, i, n = pts.length;
  function X(p) { return x0 + (x1 - x0) * p; }
  function Y(v) { return y1 - (y1 - y0) * (v - lo) / (hi - lo); }
  g.set_source_rgba(0.05, 0.05, 0.05, 1); g.rectangle(0, 0, w, h); g.fill();
  g.set_source_rgba(0, 0.035, 0.227, 1); g.set_line_width(1); g.rectangle(0.5, 0.5, w - 1, h - 1); g.stroke();
  // guides: the bottom and top of the axis, and zero when bipolar
  g.set_source_rgba(0.3, 0.3, 0.3, 0.6 * a); g.set_line_width(1);
  g.move_to(x0, Y(lo)); g.line_to(x1, Y(lo)); g.move_to(x0, Y(hi)); g.line_to(x1, Y(hi));
  if (lo < 0 && hi > 0) { g.move_to(x0, Y(0)); g.line_to(x1, Y(0)); }
  g.stroke();
  if (n > 1) {
    g.set_source_rgba(0.35, 0.8, 0.8, a); g.set_line_width(1.5);
    g.move_to(X(0), Y(pts[0]));
    for (i = 1; i < n; i++) g.line_to(X(i / (n - 1)), Y(pts[i]));
    g.stroke();
  }
  if (haveMarker) {
    var mx = X(mp), yy = Y(my);
    g.set_source_rgba(0.8, 0.8, 0.8, 0.5 * a); g.set_line_width(1); g.move_to(mx, y0); g.line_to(mx, y1); g.stroke();
    g.set_source_rgba(1, 1, 1, a); g.arc(mx, yy, 3, 0, 2 * Math.PI); g.fill();
  }
}
