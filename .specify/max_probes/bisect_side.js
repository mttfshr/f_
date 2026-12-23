// Drawing test: from a triangle that shows (attractor_result_4.txt) to a circle of lines that does not, one difference at a time. No sound, runs itself.
// Out: 0 vertices and settings, 1 colors, 2 to the window (close)
autowatch = 0; inlets = 1; outlets = 3; const me = this, N = 800, LV = 12, FRAMES = 60, SKIP = 20;
const lines = [], folder = () => me.patcher.filepath.replace(/[^\/]*$/, "");
function save() { const f = new File(folder() + "bisect_result.txt", "write", "TEXT"); f.eof = 0; lines.forEach(l => f.writeline(l)); f.close(); }
function say(s) { lines.push(s); save(); }
// one case: n items of 3 corners; put(v, c, f) fills them on frame f
const tri = (v, k, p) => { for (let i = 0; i < 9; i++) v[k * 9 + i] = p[i]; };
const paint = (c, k, r, a) => { for (let i = 0; i < 3; i++) { const q = (k * 3 + i) * 4; c[q] = c[q + 1] = c[q + 2] = r; c[q + 3] = a; } };
const BIG = [-.5, -.5, 0, .5, -.5, 0, 0, .5, 0];
function circle(v, c, o) {                                     // lines across a circle, as in the figure
    for (let j = 0; j < (o.n || N); j++) {
        const t = (o.turn || 0) + j * 2.399, x = .2 * Math.cos(t), y = .2 * Math.sin(t), X = .2 * Math.cos(t + 2.09), Y = .2 * Math.sin(t + 2.09), dx = X - x, dy = Y - y, d = Math.sqrt(dx * dx + dy * dy), s = (o.half || 10) / 780 / d, nx = -dy * s, ny = dx * s, z = o.z || 0;
        const P = (a, b) => [a * 1.21875, b * 2.1666667, z];
        [[x, y, X, Y, X + nx, Y + ny], [x, y, X + nx, Y + ny, x + nx, y + ny], [x, y, X, Y, X - nx, Y - ny], [x, y, X - nx, Y - ny, x - nx, y - ny]].forEach((q, i) => {
            const p = [P(q[0], q[1]), P(q[2], q[3]), P(q[4], q[5])], k = j * 4 + i; if (o.flip) p.reverse(); tri(v, k, p.flat()); if (o.fade) { const r = o.r; (o.last ? [0, i % 2 ? 0 : r, r] : [r, i % 2 ? 0 : r, 0]).forEach((g, m) => { const w = (k * 3 + m) * 4; c[w] = c[w + 1] = c[w + 2] = g; c[w + 3] = 1; }); } else paint(c, k, o.r === undefined ? 1 : o.r, 1);
        });
    }
}
const still = o => (v, c, f) => circle(v, c, o), moving = o => (v, c, f) => circle(v, c, Object.assign({}, o, { turn: f * .3 }));
const CASES = [
    ["triangle, still", 0, (v, c) => { tri(v, 0, BIG); paint(c, 0, 1, 1); }],
    ["triangle, adding on", 1, (v, c) => { tri(v, 0, BIG); paint(c, 0, 1, 1); }],
    ["triangle, moving", 0, (v, c, f) => { tri(v, 0, BIG.map((x, i) => i % 3 === 0 ? x + .1 * Math.sin(f * .3) : x)); paint(c, 0, 1, 1); }],
    ["triangle, changing brightness", 0, (v, c, f) => { tri(v, 0, BIG); paint(c, 0, .6 + .3 * Math.sin(f * .3), 1); }],
    ["triangle, dim .01", 0, (v, c) => { tri(v, 0, BIG); paint(c, 0, .01, 1); }],
    ["one wide line, still", 0, still({ n: 1 })],
    ["ten wide lines, still", 0, still({ n: 10 })],
    ["800 wide lines, still", 0, still({})],
    ["800 wide lines, still, adding", 1, still({})],
    ["800 wide lines, moving", 0, moving({})],
    ["800 wide lines, moving, adding", 1, moving({})],
    ["the same, corners in the other order", 1, moving({ flip: true })],
    ["the same, z .1", 1, moving({ z: .1 })],
    ["the same, fading to the edges", 1, moving({ fade: true, r: 1 })],
    ["the same, 1.5 px", 1, moving({ fade: true, r: 1, half: 1.5 })],
    ["the same, dim .01 (the figure)", 1, moving({ fade: true, r: .01, half: 1.5 })],
    ["smooth shading: fading to the edges, 10 px", 1, moving({ fade: true, r: 1 }), 1],
    ["smooth shading: 1.5 px", 1, moving({ fade: true, r: 1, half: 1.5 }), 1],
    ["smooth shading: dim .01 (the figure)", 1, moving({ fade: true, r: .01, half: 1.5 }), 1],
    ["flat, but the last corner lit (reversed)", 1, moving({ fade: true, r: 1, last: true }), 0],
    ["triangle again", 0, (v, c) => { tri(v, 0, BIG); paint(c, 0, 1, 1); }],
];
const V = new Float32Array(N * LV * 3), C = new Float32Array(N * LV * 4), MV = new JitterMatrix(3, "float32", N * LV), MC = new JitterMatrix(4, "float32", N * LV);
let at = 0, f = 0, top = 0, lit = 0, seen = 0, raw = null, done = false, warm = 0;
function bang() {
    if (done || warm++ < 60) return; const k = CASES[at];
    if (f === 0) { V.fill(0); C.fill(0); top = lit = seen = 0; outlet(0, "blend_enable", k[1]); outlet(0, "smooth_shading", k[3] || 0); }
    k[2](V, C, f); MC.copyarraytomatrix(C); MV.copyarraytomatrix(V); outlet(1, "jit_matrix", MC.name); outlet(0, "jit_matrix", MV.name);
    if (++f < FRAMES) return;
    say((top > 0 ? "SHOWS " : "BLANK ") + k[0] + ": brightest " + top.toFixed(4) + ", lit blocks " + lit + " of 9216, " + seen + " readbacks"); f = 0;
    if (++at >= CASES.length) { done = true; say("ALL DONE"); outlet(2, "wclose"); }
}
function takeEye(m) {
    if (m.planecount !== 4 || !m.dim.length) return; const n = m.dim[0] * m.dim[1]; if (!raw) raw = new Float32Array(n * 4); m.copymatrixtoarray(raw); seen++; if (f < SKIP) return; let l = 0;
    for (let i = 0; i < n; i++) { const x = raw[i * 4 + 1]; if (x > 0) l++; if (x > top) top = x; } if (l > lit) lit = l;
}
function anything(...a) { if (messagename === "eye") takeEye(new JitterMatrix(a[a.length - 1])); }
