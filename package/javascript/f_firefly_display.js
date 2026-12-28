// f_firefly_display.js -- jsui ring of f_firefly's clocks (8, 12 or 16). It holds no clock math: f_firefly.js sends everything.
//   ring <N fills> <N flashes>   how full each clock is (0..1) and its flash (1 on firing, fading to 0)
//   active 0|1                   0 dims the drawing
// Clock 0 is at the top, the rest clockwise; neighbors in the ring are the neighbors that pull each other.
inlets = 1; outlets = 0;
autowatch = 1;
mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var N = 8, fills = [], flashes = [], on = 1, shown = "";

function ring() {
  var a = arrayfromargs(arguments).map(Number), key;
  if (a.length < 16) return;
  key = a.map(function (v) { return Math.round(v * 50); }).join(",");     // redraw only when something visible changed (P-7)
  if (key === shown) return;
  shown = key; N = a.length / 2; fills = a.slice(0, N); flashes = a.slice(N, 2 * N);
  mgraphics.redraw();
}
function anything() { if (messagename == "active") { on = Number(arguments[0]) ? 1 : 0; mgraphics.redraw(); } }

function dims() {                                                          // the smaller of box.rect and mgraphics.size, as f_lfo_display.js
  var w = box.rect[2] - box.rect[0], h = box.rect[3] - box.rect[1], sz = null;
  try { sz = mgraphics.size; } catch (e) { sz = null; }
  if (sz && sz.length >= 2 && sz[0] > 0 && sz[1] > 0) { w = Math.min(w, sz[0]); h = Math.min(h, sz[1]); }
  return [w, h];
}
function paint() {
  var d = dims(), g = mgraphics, w = d[0], h = d[1], a = on ? 1 : 0.35, i, t;
  var cx = w / 2, cy = h / 2, big = Math.min(w, h) * 0.88 / N, R = Math.min(w, h) / 2 - big - 2;
  function X(k) { return cx + R * Math.sin(2 * Math.PI * k / N); }
  function Y(k) { return cy - R * Math.cos(2 * Math.PI * k / N); }
  g.set_source_rgba(0.05, 0.05, 0.05, 1); g.rectangle(0, 0, w, h); g.fill();
  g.set_source_rgba(0, 0.035, 0.227, 1); g.set_line_width(1); g.rectangle(0.5, 0.5, w - 1, h - 1); g.stroke();
  for (i = 0; i < N; i++) {                                                // links, brighter when either end flashes
    t = Math.max(flashes[i] || 0, flashes[(i + 1) % N] || 0);
    g.set_source_rgba(0.35, 0.8, 0.8, (0.2 + 0.6 * t) * a); g.set_line_width(1);
    g.move_to(X(i), Y(i)); g.line_to(X((i + 1) % N), Y((i + 1) % N)); g.stroke();
  }
  for (i = 0; i < N; i++) {                                                // a rim, a core that grows as the clock fills, a white flash
    t = flashes[i] || 0;
    g.set_source_rgba(0.35, 0.8, 0.8, 0.5 * a); g.arc(X(i), Y(i), big * 0.8, 0, 2 * Math.PI); g.stroke();
    g.set_source_rgba(0.35, 0.8, 0.8, 0.7 * a); g.arc(X(i), Y(i), big * 0.8 * (fills[i] || 0), 0, 2 * Math.PI); g.fill();
    if (t > 0) { g.set_source_rgba(1, 1, 1, t * a); g.arc(X(i), Y(i), big * (0.7 + 0.3 * t), 0, 2 * Math.PI); g.fill(); }
  }
}
