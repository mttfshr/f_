// f_attractor.js -- the script of f_attractor (v8): fills the gen~'s buffers, draws the figure's lines, hands the small picture to the push.
// Spec: .specify/stable/f_attractor/spec.md; plan.md P-3, P-6, P-7, P-9. Mirror: tests/modules/attractor/attractor_mirror.py (Figure).
// Start: v8 f_attractor.js <prefix>   the three buffer~ objects are <prefix>_att_tab (5 channels), <prefix>_att_st (5), <prefix>_att_pic (1).
//
// Inlet 0:
//   bang                      one frame: draw what arrived since the last
//   aud <matrix>              from jit.catch~ 2 @mode 0, before the frame's bang: the pair before Level
//   pic <matrix>              the small picture read back (128 x 72, planes ARGB); used while Push is above 0
//   sr <Hz>, dim <w> <h>      the audio rate; the size the lines are drawn at
//   circuit <0|1|2>, chaos <0..1>, hz <Hz>, note <MIDI>, bright <0..1>, level <0..1>, push <0..1>, size <0.2..2>
//   fade <0.25..4>, gray <0|1>, bypass <0|1>
// Outlets: 0 mesh vertices; 1 mesh colors; 2 to the gen~; 3 to the fade pix; 4 to the look pix.
// On a frame the order is: fade's kr, kg, kb; colors; vertices.
inlets = 1; outlets = 5;
var PREFIX = (typeof jsarguments !== "undefined" && jsarguments.length > 1) ? String(jsarguments[1]) : "f";
var NAMES = ["chua", "duffing", "lorenz"], KEYS = ["number", "rate", "gain_l", "gain_r", "peak"];
var SCALE = [1.083, 1.083, 0.833];                      // frame heights per unit of output, by circuit
var TAUS = [0.55, 0.35, 0.2], TINT = [0.5, 0.75, 1], LIGHT = 0.04, LINES = 800, HALF = 1.5, CORNERS = 12, KEEP = 8192;
var PW = 128, PH = 72;
var S = {circuit: 0, hz: 220, fade: 1, size: 1, push: 0, sr: 48000, w: 1280, h: 720};
var hx = new Float64Array(KEEP), hy = new Float64Array(KEEP), head = 0, fresh = 0;
var filled = false, last = null, aud = null, picRaw = null;
var verts = null, cols = null, vm = null, cm = null;

function now() { return (new Date()).getTime(); }

function readText(name) {
    var f = new File(name, "read"), s = "";
    if (!f.isopen) return null;
    while (f.position < f.eof) s += f.readstring(32767);
    f.close();
    return s;
}

function fill(suffix, channels) {                       // channels: equal-length lists, one a buffer~ channel
    var b = new Buffer(PREFIX + suffix), n = channels[0].length, c, i;
    b.send("sizeinsamps", n);
    for (c = 0; c < channels.length; c++) for (i = 0; i < n; i += 4000) b.poke(c + 1, i, channels[c].slice(i, i + 4000));
    return b;
}

function load() {
    var text = readText("f_attractor_tables.json");
    if (text === null) { post("f_attractor: f_attractor_tables.json not found\n"); return false; }
    var t = JSON.parse(text), tab = [[], [], [], [], []], st = [[], [], [], [], []], k, q, i, zeros = [];
    for (k = 0; k < 3; k++) {
        for (q = 0; q < 5; q++) tab[q] = tab[q].concat(t[NAMES[k]][KEYS[q]]);
        for (q = 0; q < 5; q++) for (i = 0; i < 41; i++) st[q].push(t[NAMES[k]].settled[i][q]);
    }
    for (i = 0; i < PW * PH; i++) zeros.push(0);
    outlet(2, "att_tab", PREFIX + "_att_tab");          // this instance's buffers, by name
    outlet(2, "att_st", PREFIX + "_att_st");
    outlet(2, "att_pic", PREFIX + "_att_pic");
    fill("_att_st", st);
    fill("_att_pic", [zeros]);
    fill("_att_tab", tab);                              // last: the gen~ starts when this one has numbers
    outlet(2, "aspect", S.w / S.h);
    return true;
}

function takeAudio(m) {                                 // 2 planes: left, right
    if (m.planecount !== 2) return;
    var n = typeof m.dim === "number" ? m.dim : m.dim[0], i;
    if (!aud || aud.length !== n * 2) aud = new Float32Array(n * 2);
    m.copymatrixtoarray(aud);
    for (i = 0; i < n; i++) { hx[head & (KEEP - 1)] = aud[i * 2]; hy[head & (KEEP - 1)] = aud[i * 2 + 1]; head++; }
    fresh += n;
}

function takePicture(m) {
    if (!(S.push > 0) || m.planecount !== 4) return;
    if (!picRaw) picRaw = new Float32Array(PW * PH * 4);
    m.copymatrixtoarray(picRaw);
    var v = new Array(PW * PH), i;
    for (i = 0; i < PW * PH; i++) v[i] = picRaw[i * 4 + 1];
    new Buffer(PREFIX + "_att_pic").poke(1, 0, v);
}

function at(h, t) { var i = Math.floor(t), f = t - i; return h[i & (KEEP - 1)] * (1 - f) + h[(i + 1) & (KEEP - 1)] * f; }

function corner(k, x, y, l, sx, sy) {
    verts[k * 3] = x * sx; verts[k * 3 + 1] = y * sy; verts[k * 3 + 2] = 0;
    cols[k * 4] = TINT[0] * l; cols[k * 4 + 1] = TINT[1] * l; cols[k * 4 + 2] = TINT[2] * l; cols[k * 4 + 3] = 1;
}

// One line, bright along its middle and dark at its edges (HALF pixels to each side), carrying `light` in pixels of full brightness.
function line(k, x, y, X, Y, light, px, sx, sy) {
    var dx = X - x, dy = Y - y, d = Math.sqrt(dx * dx + dy * dy), l = light / (HALF * (d * px + 1));
    var nx = -dy * HALF / px / Math.max(d, 1e-9), ny = dx * HALF / px / Math.max(d, 1e-9), side;
    for (side = 0; side < 2; side++) {
        corner(k, x, y, l, sx, sy); corner(k + 1, X, Y, l, sx, sy); corner(k + 2, X + nx, Y + ny, 0, sx, sy);
        corner(k + 3, x, y, l, sx, sy); corner(k + 4, X + nx, Y + ny, 0, sx, sy); corner(k + 5, x + nx, y + ny, 0, sx, sy);
        k += 6; nx = -nx; ny = -ny;
    }
}

function frame() {
    if (!filled) { filled = load(); if (!filled) return; }
    var t = now(), wall = last === null ? 0 : Math.min(t - last, 200) / 1000, n = fresh, j;
    last = t; fresh = 0;
    var gap = n > 1 ? n / S.sr : wall;
    outlet(3, "param", "kr", Math.exp(-gap / (TAUS[0] * S.fade)));
    outlet(3, "param", "kg", Math.exp(-gap / (TAUS[1] * S.fade)));
    outlet(3, "param", "kb", Math.exp(-gap / (TAUS[2] * S.fade)));
    if (!vm) {
        vm = new JitterMatrix(3, "float32", LINES * CORNERS); cm = new JitterMatrix(4, "float32", LINES * CORNERS);
        verts = new Float32Array(LINES * CORNERS * 3); cols = new Float32Array(LINES * CORNERS * 4);
    }
    if (n > 1) {
        var px = SCALE[S.circuit] * S.size * S.h;       // pixels per unit of output
        var sx = 2 * px / S.w, sy = 2 * px / S.h;       // units of output to the mesh's -1..1
        var span = Math.min(n, 4000), lag = Math.min(4000, S.sr / S.hz / 3), light = LIGHT * S.h * S.h / LINES;
        for (j = 0; j < LINES; j++) {
            var a = head - span + (j + 0.5) * (span - 1) / LINES, b = a - lag;
            line(j * CORNERS, at(hx, a), at(hy, a), at(hx, b), at(hy, b), light, px, sx, sy);
        }
    } else cols.fill(0);
    cm.copyarraytomatrix(cols); vm.copyarraytomatrix(verts);
    outlet(1, "jit_matrix", cm.name); outlet(0, "jit_matrix", vm.name);
}

function bang() { frame(); }
function bypass(v) { S.bypass = v; outlet(2, "bypass_gate", v ? 1 : 0); outlet(4, "param", "bypass_gate", v ? 1 : 0); }

function anything() {
    var a = arrayfromargs(arguments), w = messagename, v = a[0];
    if (w === "aud") takeAudio(new JitterMatrix(a[a.length - 1]));
    else if (w === "pic") takePicture(new JitterMatrix(a[a.length - 1]));
    else if (w === "sr") S.sr = v;
    else if (w === "dim") { S.w = a[0]; S.h = a[1]; outlet(2, "aspect", S.w / S.h); }
    else if (w === "circuit") { S.circuit = Math.max(0, Math.min(2, Math.round(v))); outlet(2, "circuit", S.circuit); }
    else if (w === "hz" || w === "note") { var f = w === "note" ? 440 * Math.pow(2, (v - 69) / 12) : v; if (f > 0) { S.hz = f; outlet(2, "hz", f); } }
    else if (w === "chaos" || w === "bright" || w === "level") outlet(2, w, v);
    else if (w === "push") { S.push = v; outlet(2, "push_amt", v); }
    else if (w === "size") { S.size = v; outlet(2, "figsize", v); }
    else if (w === "fade") S.fade = Math.max(0.01, v);
    else if (w === "gray") outlet(4, "param", "gray", v ? 1 : 0);
}
