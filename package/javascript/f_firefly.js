// f_firefly.js -- engine of f_firefly: 8, 12 or 16 clocks in a ring, each nudging the others when it fires.
// Spec: .specify/stable/f_firefly/spec.md; plan: .specify/stable/f_firefly/plan.md (P-1 to P-6). Mirror: tests/modules/f_firefly/firefly_mirror.py.
//
// Inlet 0 messages:
//   tick                  one draw tick: advance the clocks by the measured time (a stall counts as at most 250 ms)
//   rate <0.05..4>        Hz, average speed of a clock (default 1)
//   spread <0..1>         how different the speeds are (default 0.5)
//   coupling <0..0.38>    how hard a firing pulls the two neighbors (default 0.3)
//   balance <0..1.25>     how hard it pushes the five others, as a share of the pull (default 1)
//   clocks <8|12|16>      how many clocks (default 8); clocks already running keep their places
//   clockmenu <0..2>      the panel menu's index: 8, 12, 16
//   scatter               every clock moves to a random place in its cycle
//   nudge [0..0.5]        on the next tick every clock is pulled closer to firing (0.1 if no number)
//   bypass 0|1            1 holds the clocks and sends nothing; 0 carries on with no jump
//   phases <N floats>      put the clocks at these places in their cycles (tests, repeatable starts)
//   refresh               resend the display's state
// Outlets: 0 an N x 1 float32 texture (R how full, G flash fading to 0, B 0); 1 to 8 a bang for each of clocks 1 to 8; 9 how many clocks
// fired on this tick (only if any); 10 the number (1 to N) of every clock that fired, one int each;
// 11 to f_firefly_display.js: `active 0|1`, `ring <N fills> <N flashes>`.
// On a tick the order is: count, bangs, clock numbers, texture, display.
inlets = 1; outlets = 12;
var G0 = this;
function anything() {
  try { V.anything(messagename, arrayfromargs(arguments)); }
  catch (e) { post("f_firefly: error handling '" + messagename + "': " + e + "\n"); }
}
var V = (function () {
var N = 8, COUNTS = [8, 12, 16];
var B = 3, E = Math.exp(3) - 1;                               // the fill curve (Mirollo and Strogatz 1990, eq. 2.15)
var BUDGET = 2;                                               // guard: push-back a clock accepts per cycle, in cycles
var UNLOCK = 0.1;                                             // all clocks on one step: each starts its next cycle ahead by its own share of this
var ORDERS = {8: [5, 0, 1, 4, 2, 6, 3, 7], 12: [8, 11, 4, 7, 5, 0, 1, 9, 2, 10, 6, 3],
              16: [1, 12, 7, 10, 14, 4, 5, 8, 0, 9, 2, 13, 11, 6, 3, 15]};   // which clock is slow and which fast, fixed for each count (0 slowest)
var STEP_HZ = 60, DT_MAX = 250, FLASH_DECAY = 6;
var S = {rate: 1, spread: 0.5, coupling: 0.3, balance: 1, bypass: 0};
var p = [], debt = [], flash = [], last = null, kick = 0, tex = null;

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function now() { return (new Date()).getTime(); }
function num(a, i, d) { var v = Number(a[i]); return (a[i] === undefined || isNaN(v)) ? d : v; }
function scatter() { for (var i = 0; i < N; i++) { p[i] = Math.random(); debt[i] = 0; } }

// One step of h seconds. `fired` collects the clocks that fired; `nudge` is applied to every clock not already due.
function step(h, nudge, freq, fired) {
  var here = [], q = [], i, j, k, w, d, nw, near;
  for (i = 0; i < N; i++) {
    p[i] += freq[i] * h;
    if (nudge > 0 && p[i] < 1) p[i] = (Math.exp(B * (Math.log(1 + E * p[i]) / B + nudge)) - 1) / E;
    here[i] = p[i] >= 1;
    if (here[i]) q.push(i);
  }
  for (k = 0; k < q.length; k++) {                            // a firing can set off others on the same step
    i = q[k]; fired[i] = true;
    for (j = 0; j < N; j++) {
      if (here[j] || j === i) continue;
      d = (i - j + N) % N; near = Math.min(d, N - d) === 1;
      w = near ? S.coupling / 2 : -S.coupling * S.balance / (N - 3);
      nw = (Math.exp(B * Math.max(Math.log(1 + E * p[j]) / B + w, 0)) - 1) / E;
      if (nw < p[j]) { nw = Math.max(nw, p[j] - Math.max(BUDGET - debt[j], 0)); debt[j] += p[j] - nw; }
      p[j] = nw;
      if (p[j] >= 1) { here[j] = true; q.push(j); }
    }
  }
  var all = q.length === N;
  for (i = 0; i < N; i++) {
    if (!here[i]) continue;
    p[i] = Math.min(Math.max(p[i] - 1, 0), freq[i] * h) + (all ? UNLOCK * Math.min(S.balance, 1) * ((5 * i) % N) / (N - 1) : 0);
    debt[i] = 0;
  }
}

function sendRing() {
  var m = ["ring"], i;
  for (i = 0; i < N; i++) m.push(clamp(p[i], 0, 1));
  for (i = 0; i < N; i++) m.push(flash[i]);
  outlet.apply(G0, [11].concat(m));
}

function tick() {
  if (S.bypass) return;
  var t = now(), dt = last === null ? 0 : clamp(t - last, 0, DT_MAX) / 1000;
  last = t;
  var n = Math.max(1, Math.ceil(dt * STEP_HZ - 1e-9)), freq = [], fired = [], count = 0, i, s;   // long frames are split (P-3)
  for (i = 0; i < N; i++) { freq[i] = S.rate * Math.exp(0.5 * S.spread * (-1 + 2 * ORDERS[N][i] / (N - 1))); fired[i] = false; }
  for (s = 0; s < n; s++) step(dt / n, s === 0 ? kick : 0, freq, fired);
  kick = 0;
  for (i = 0; i < N; i++) {
    flash[i] = fired[i] ? 1 : flash[i] * Math.exp(-FLASH_DECAY * dt);
    if (flash[i] < 0.004) flash[i] = 0;
    if (fired[i]) count++;
  }
  if (count) outlet(9, count);
  for (i = 0; i < 8; i++) if (fired[i]) outlet(1 + i, "bang");
  for (i = 0; i < N; i++) if (fired[i]) outlet(10, i + 1);
  if (!tex) tex = new JitterMatrix(4, "float32", N, 1);
  for (i = 0; i < N; i++) tex.setcell2d(i, 0, 1, clamp(p[i], 0, 1), flash[i], 0);   // planes A R G B
  outlet(0, "jit_matrix", tex.name);
  sendRing();
}

function setClocks(n) {                                       // added clocks start at random places
  if (COUNTS.indexOf(n) < 0 || n === N) return;
  for (var i = N; i < n; i++) { p[i] = Math.random(); debt[i] = 0; flash[i] = 0; }
  p.length = debt.length = flash.length = N = n;
  tex = null;
}

function message(name, a) {
  var i;
  switch (name) {
    case "tick": tick(); break;
    case "rate": S.rate = clamp(num(a, 0, 1), 0.05, 4); break;
    case "spread": S.spread = clamp(num(a, 0, 0.5), 0, 1); break;
    case "coupling": S.coupling = clamp(num(a, 0, 0.3), 0, 0.38); break;
    case "balance": S.balance = clamp(num(a, 0, 1), 0, 1.25); break;
    case "clocks": setClocks(Math.round(num(a, 0, 8))); break;
    case "clockmenu": setClocks(COUNTS[Math.round(num(a, 0, 0))]); break;
    case "scatter": if (!S.bypass) scatter(); break;
    case "nudge": if (!S.bypass) kick = Math.max(kick, clamp(num(a, 0, 0.1), 0, 0.5)); break;
    case "bypass": S.bypass = num(a, 0, 0) ? 1 : 0; if (S.bypass) { last = null; kick = 0; } outlet(11, "active", 1 - S.bypass); break;
    case "phases": for (i = 0; i < N; i++) { p[i] = clamp(num(a, i, 0), 0, 0.999999); debt[i] = 0; flash[i] = 0; } last = null; break;
    case "refresh": outlet(11, "active", 1 - S.bypass); sendRing(); break;
    default: post("f_firefly: unknown message '" + name + "'\n");
  }
}
scatter();
for (var i = 0; i < N; i++) flash[i] = 0;
return {anything: message};
})();
