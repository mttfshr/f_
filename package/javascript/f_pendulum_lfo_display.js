// f_pendulum_lfo_display.js -- jsui display for f_pendulum_lfo. The engine (f_pendulum_lfo.js) does all the physics and the windowing; this keeps a short
// history of what it was sent (a buffer, not math) and draws it. The only geometry here is the drawing's own: the two arms from the two angles.
//   state <th1> <th2> <s0> <s1> <s2> <s3>   each tick: the raw angles in radians (from hanging straight down) and the four windowed sources
//   range <lo> <hi>   the trace's value axis (0 1, or -1 1 when bipolar)
//   active 0|1        0 dims the drawing
//   clear             forget the history (the engine restarted)
//   dump ...          ignored (a test hook of the engine)
// Top: the pendulum (two arms of equal length about a central pivot, a fading path behind the lower bob). Bottom: the four sources over the last HIST_N * SAMPLE_MS ms
// (angle 1 and 2 solid, speed 1 and 2 thin and dimmer); the marker is the right edge.
inlets = 1; outlets = 0;
autowatch = 1;
mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var HIST_N = 128, SAMPLE_MS = 50, TRAIL_N = 80;                  // 128 samples every 50 ms: the last 6.4 s of the trace
var lo = 0, hi = 1, active = 1, th1 = 0, th2 = 0, have = false, hist = [[], [], [], []], trail = [], lastT = 0;
var COL = [[0.35, 0.8, 0.8], [0.95, 0.65, 0.3], [0.2, 0.5, 0.55], [0.6, 0.4, 0.2]];     // angle 1, angle 2, speed 1, speed 2

function range(a, b) { lo = Number(a); hi = Number(b); if (!(hi > lo)) { lo = 0; hi = 1; } mgraphics.redraw(); }
function clear() { hist = [[], [], [], []]; trail = []; lastT = 0; mgraphics.redraw(); }
function state(a, b, s0, s1, s2, s3) {
  th1 = Number(a); th2 = Number(b); have = true;
  trail.push([th1, th2]); if (trail.length > TRAIL_N) trail.shift();
  var t = (new Date()).getTime();
  if (t - lastT >= SAMPLE_MS) {
    lastT = t;
    var v = [s0, s1, s2, s3], i;
    for (i = 0; i < 4; i++) { hist[i].push(Number(v[i])); if (hist[i].length > HIST_N) hist[i].shift(); }
  }
  mgraphics.redraw();
}
function dump() { }
function anything() { if (messagename == "active") { active = Number(arguments[0]) ? 1 : 0; mgraphics.redraw(); } }
function msg_int(v) { }

function dims() {                                            // the drawing area: the smaller of box.rect and mgraphics.size (f_lfo_display's finding, 2026-11-23)
  var w = box.rect[2] - box.rect[0], h = box.rect[3] - box.rect[1], sz = null;
  try { sz = mgraphics.size; } catch (e) { sz = null; }
  if (sz && sz.length >= 2 && sz[0] > 0 && sz[1] > 0) { w = Math.min(w, sz[0]); h = Math.min(h, sz[1]); }
  return [w, h];
}
function paint() {
  var d = dims(), g = mgraphics, w = d[0], h = d[1], a = active ? 1 : 0.35, i, k;
  g.set_source_rgba(0.05, 0.05, 0.05, 1); g.rectangle(0, 0, w, h); g.fill();
  g.set_source_rgba(0, 0.035, 0.227, 1); g.set_line_width(1); g.rectangle(0.5, 0.5, w - 1, h - 1); g.stroke();
  // ---- the pendulum (top part) ----
  var ph = Math.round(h * 0.68), px = w / 2, py = ph / 2, L = Math.max(4, (Math.min(w, ph) / 2 - 5) / 2);     // the pivot is the center of the pendulum area: a tumbling pendulum swings above it too (the first version pinned it near the top and cut the arms off, Matt's look 2026-12-15)
  if (have) {
    var n = trail.length;
    g.set_line_width(1);
    for (i = 1; i < n; i++) {                                // the lower bob's path, fading to its oldest point
      var x0 = px + L * (Math.sin(trail[i - 1][0]) + Math.sin(trail[i - 1][1])), y0 = py + L * (Math.cos(trail[i - 1][0]) + Math.cos(trail[i - 1][1]));
      var x1 = px + L * (Math.sin(trail[i][0]) + Math.sin(trail[i][1])), y1 = py + L * (Math.cos(trail[i][0]) + Math.cos(trail[i][1]));
      g.set_source_rgba(0.95, 0.65, 0.3, 0.55 * a * i / n); g.move_to(x0, y0); g.line_to(x1, y1); g.stroke();
    }
    var bx = px + L * Math.sin(th1), by = py + L * Math.cos(th1), cx = bx + L * Math.sin(th2), cy = by + L * Math.cos(th2);
    g.set_source_rgba(0.75, 0.75, 0.75, a); g.set_line_width(1.5);
    g.move_to(px, py); g.line_to(bx, by); g.line_to(cx, cy); g.stroke();
    g.set_source_rgba(0.35, 0.8, 0.8, a); g.arc(bx, by, 3, 0, 2 * Math.PI); g.fill();
    g.set_source_rgba(0.95, 0.65, 0.3, a); g.arc(cx, cy, 3.5, 0, 2 * Math.PI); g.fill();
  }
  g.set_source_rgba(0.8, 0.8, 0.8, a); g.arc(px, py, 2, 0, 2 * Math.PI); g.fill();                                   // the pivot
  // ---- the trace (bottom part): the four sources over time, newest at the right edge ----
  var pad = 4, tx0 = pad, tx1 = w - pad, ty0 = ph + pad, ty1 = h - pad;
  function X(j) { return tx1 - (tx1 - tx0) * (hist[0].length - 1 - j) / (HIST_N - 1); }
  function Y(v) { return ty1 - (ty1 - ty0) * (v - lo) / (hi - lo); }
  g.set_source_rgba(0.3, 0.3, 0.3, 0.6 * a); g.set_line_width(1);
  g.move_to(tx0, Y(lo)); g.line_to(tx1, Y(lo)); g.move_to(tx0, Y(hi)); g.line_to(tx1, Y(hi));
  if (lo < 0 && hi > 0) { g.move_to(tx0, Y(0)); g.line_to(tx1, Y(0)); }
  g.stroke();
  for (k = 3; k >= 0; k--) {                                   // speeds first, so the angles draw over them
    var hk = hist[k], m = hk.length;
    if (m < 2) continue;
    g.set_source_rgba(COL[k][0], COL[k][1], COL[k][2], (k < 2 ? 1 : 0.8) * a); g.set_line_width(k < 2 ? 1.5 : 1);
    g.move_to(X(0), Y(hk[0]));
    for (i = 1; i < m; i++) g.line_to(X(i), Y(hk[i]));
    g.stroke();
  }
}
