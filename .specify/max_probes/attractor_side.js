// Out: 0 vertices, 1 colors, 2 to the gen~, 3 to the glow pix, 4 to sfrecord~, 5 bang to the cpu object, 6 report
const RESULT = "attractor_result.txt", ASK = 5, REPORT = 6; outlets = 7;
let buf = null, hzNow = 220, count = 800, aud = null, got = 0, S = null, caught = 0, stop = false, rec = 0, restarts = 0, wild = 0;
const clearStats = () => { S = { eye: null, eyes: 0, got: [], total: 0, draw: 0, n: 0, first: now() }; };
const set = (k, v) => outlet(2, k, v), hz = v => { hzNow = v; set("hz", v); };
function begin() {
    buf = new Buffer("att_tab"); if (!testBuffer(buf)) return false; for (let c = 0; c < 4; c++) pokeAll(buf, c + 1, 0, new Float32Array(TABLE[c]));
    const r = buf.peek(1, 400, 1), v = Array.isArray(r) || (r && r.length !== undefined) ? r[0] : r; if (Math.abs(v - TABLE[0][400]) > 1e-4) { say("FAIL the table did not arrive: " + r); return false; } say("sample rate " + sr); return true;
}
function stopAll() { set("go", 0); outlet(4, 0); }
const row = (name, secs, o) => ({ name, secs, start: () => { if (o.way) setWay(3); if (o.rec) { outlet(4, "samptype", "int16"); outlet(4, "open", folder() + "attractor_rec.wav", "wave"); outlet(4, 1); } if (o.norec) outlet(4, 0); set("mark", o.mark || 0); set("go", o.off ? 0 : 1); set("reps", o.reps || 1); hz(o.hz || 220); if (o.chaos !== undefined) set("chaos", o.chaos); count = o.count || 800; }, each: o.each });
const TUNE = [220, 261.63, 329.63, 392, 440, 392, 329.63, 261.63], JUMP = [.15, .9, .42, .6];
// Self-test, 1.5 s each: lines from a made-up circle, then from the circuit.
const WAYS = [["a made-up circle, bright and wide", true, true, 100, 10], ["a made-up circle", true, true], ["the circuit, faint alpha", false, false], ["the circuit", true, false]]; let fake = false, boost = 1, using = -1, made = new Float32Array(1600), turn = 0;
function setWay(i) { solid = WAYS[i][1]; fake = WAYS[i][2]; boost = WAYS[i][3] || 1; HALF = WAYS[i][4] || 1.5; }
const trial = i => ({ name: "drawing test, " + WAYS[i][0], secs: 1.5, trial: i, start: () => { if (i === 0) { how = -1; tries = 0; ringAt = -1; } set("go", 1); hz(220); set("chaos", .15); count = 800; setWay(i); } });
const PLAN = [
    trial(0), trial(1), trial(2), trial(3),
    row("warm-up, one circuit", 10, { chaos: .15, way: 1 }),
    row("Chaos swept up and back, 220 Hz", 24, { rec: 1, mark: 1, chaos: 0, each: t => set("chaos", t < 12 ? t / 12 : 2 - t / 12) }),
    row("steady, .15", 6, { mark: 2, chaos: .15 }), row("doubled, .42", 6, { mark: 3, chaos: .42 }), row("rough, .60", 6, { mark: 4, chaos: .6 }), row("noise-like, .90", 6, { mark: 5, chaos: .9 }),
    row("low note, 55 Hz, steady", 6, { mark: 6, chaos: .15, hz: 55 }), row("high note, 880 Hz, steady", 6, { mark: 7, chaos: .15, hz: 880 }),
    row("a tune, doubled", 8, { mark: 8, chaos: .42, each: t => hz(TUNE[Math.floor(t * 2) % 8]) }), row("Chaos jumping twice a second", 8, { mark: 9, each: t => set("chaos", JUMP[Math.floor(t * 2) % 4]) }),
    row("1,600 lines", 6, { norec: 1, chaos: .6, count: 1600 }), row("3,200 lines", 6, { chaos: .6, count: 3200 }), row("6,400 lines", 6, { chaos: .6, count: 6400 }),
];
let WANTS = "", eyeRaw = null; const CHECK = 4;
function arrived() {                                           // sound in, then the figure as drawn, after the fade and as shown
    const e = S.eye || [0, 0, 0];
    WANTS = S.total <= 1000 ? "no sound samples" : S.eyes < 40 ? "no figure readback" : !(e[0] > 0) ? "the figure is not being drawn (mesh or capture)" : !(e[1] > 0) ? "the figure is lost in the fade (glow)" : !(e[2] > .02) ? "the figure is too dark on screen (look)" : "";
    return !WANTS;
}
function takeEye(m) { if (!S || m.planecount !== 4) return; const n = across(m) * m.dim[1]; if (!eyeRaw || eyeRaw.length !== n * 4) eyeRaw = new Float32Array(n * 4); m.copymatrixtoarray(eyeRaw); if (!S.eye) S.eye = [0, 0, 0]; if (++S.eyes < 20) return; for (let i = 0; i < n; i++) for (let k = 0; k < 3; k++) if (eyeRaw[i * 4 + 1 + k] > S.eye[k]) S.eye[k] = eyeRaw[i * 4 + 1 + k]; }
// Four ways to get the sound into the script. The first that gives real sound is kept; what each gave is logged.
const FOUR = ["copied straight from jit.catch~", "through a matrix of our own", "cell by cell", "through a buffer~"]; let how = -1, tries = 0, mine = null, ringAt = -1, ringBuf = null;
const TAKE = [
    (m, n, a) => m.copymatrixtoarray(a),
    (m, n, a) => { if (!mine || mine.n !== n) { if (mine) mine.m.freepeer(); mine = { n, m: new JitterMatrix(2, "float32", n) }; } mine.m.frommatrix(m); mine.m.copymatrixtoarray(a); },
    (m, n, a) => { for (let i = 0; i < n; i++) { const c = m.getcell(i); a[i * 2] = c[0]; a[i * 2 + 1] = c[1]; } },
];
function facts(a, k) { let lo = Infinity, hi = -Infinity, bad = 0; for (let i = 0; i < k; i++) { const x = a[i]; if (!(Math.abs(x) < 1e6)) bad++; else { if (x < lo) lo = x; if (x > hi) hi = x; } } return { lo, hi, bad, real: !bad && hi - lo > 1e-3 && hi < 2 && lo > -2, text: (bad ? bad + " of " + k + " not usable, " : "") + "from " + lo.toPrecision(3) + " to " + hi.toPrecision(3) }; }
const listOf = r => r === undefined || r === null ? [] : r.length === undefined ? [r] : r;
function ringRead() {                                          // what was written since the last frame
    if (!ringBuf) ringBuf = new Buffer("att_ring"); const w = Math.round(listOf(ringBuf.peek(3, 0, 1))[0] || 0); if (ringAt < 0) { ringAt = w; return null; }
    const n = (w - ringAt + 8192) & 8191; if (n < 2) return null; const a = new Float32Array(n * 2), one = Math.min(n, 8192 - ringAt);
    for (let c = 0; c < 2; c++) { const p = listOf(ringBuf.peek(c + 1, ringAt, one)), q = n > one ? listOf(ringBuf.peek(c + 1, 0, n - one)) : []; for (let i = 0; i < n; i++) a[i * 2 + c] = i < one ? p[i] : q[i - one]; }
    ringAt = w; return a;
}
function choose(m, n) {
    say("sound matrix: type " + m.type + ", " + m.planecount + " planes, size " + JSON.stringify(m.dim) + ", " + n + " samples");
    for (let w = 0; w < 4; w++) { let t = ""; try { let a = new Float32Array(n * 2); if (w < 3) TAKE[w](m, n, a); else a = ringRead() || a; const f = facts(a, a.length); t = f.text; if (f.real && how < 0) how = w; t = (f.real ? "GOOD " : "BAD  ") + t; } catch (e) { t = "BAD  " + e; } say("  " + FOUR[w] + ": " + t); }
    say(how < 0 ? "FAIL no way gives real sound" : "using: " + FOUR[how]);
}
function sound(m) {
    if (m.planecount !== 2) return; const n = across(m); if (S) { S.got.push(n); S.total += n; } if (state !== "go") return;
    if (how < 0) { if (++tries === 1) ringRead(); if (tries === 30) choose(m, n); return; }
    if (how === 3) return; const k = n * 2; if (!aud || aud.length !== k) aud = new Float32Array(k); TAKE[how](m, n, aud); got = n; remember(aud, n);
}
const M = {}; function mat(k, planes, n) { if (!M[k] || M[k].n !== n) { if (M[k]) M[k].m.freepeer(); M[k] = { m: new JitterMatrix(planes, "float32", n), n, a: new Float32Array(planes * n) }; } return M[k]; }
function frame(t, gap, p) {
    const a = now(), g = Math.min(gap, 200) / 1000; outlet(3, "param", "kr", Math.exp(-g / .55)); outlet(3, "param", "kg", Math.exp(-g / .35)); outlet(3, "param", "kb", Math.exp(-g / .2));
    if (fake) { for (let i = 0; i < 800; i++) { turn += 2 * Math.PI * 220 / 48000; made[i * 2] = .2 * Math.cos(turn); made[i * 2 + 1] = .2 * Math.sin(turn); } remember(made, 800); got = 800; } else if (how === 3) { const q = ringRead(); if (q) { got = q.length / 2; remember(q, got); } }
    const v = mat("v", 3, count * LV), c = mat("c", 4, count * LV); if (got > 1) buildVeil(v.a, c.a, got, count, Math.min(4000, sr / hzNow / 3), boost * LIGHT * got / count); else c.a.fill(0);
    if (got > 1 && p.trial !== undefined) { S.vf = facts(v.a, v.a.length); S.cf = facts(c.a, c.a.length); }
    got = 0; c.m.copyarraytomatrix(c.a); v.m.copyarraytomatrix(v.a); outlet(1, "jit_matrix", c.m.name); outlet(0, "jit_matrix", v.m.name); S.draw += now() - a; S.n++;
}
const LIGHT = 5;
function report(p) {
    if (p.trial !== undefined) { const e = S.eye || [0, 0, 0], ok = e[0] > 0; say((ok ? "SHOWS  " : "BLANK  ") + p.name + ": drawn " + e[0].toFixed(4) + ", after the fade " + e[1].toFixed(4) + ", on screen " + e[2].toFixed(4) + ", " + S.eyes + " readbacks; corners " + (S.vf ? S.vf.text : "none") + "; colors " + (S.cf ? S.cf.text : "none")); return; }
    const s = (now() - S.first) / 1000;
    say(p.name + ": " + cpuText() + ", " + frameText() + ", figure " + count + " lines " + (S.draw / Math.max(1, S.n)).toFixed(2) + " ms, samples a frame median " + pick(S.got, .5) + " (up to " + pick(S.got, 1) + "), caught " + (100 * S.total / (s * sr)).toFixed(1) + "% of the sound, restarts " + restarts + ", brightest drawn " + (S.eye || [0])[0].toFixed(3) + ", after the fade " + (S.eye || [0, 0])[1].toFixed(3) + ", on screen " + (S.eye || [0, 0, 0])[2].toFixed(3));
}
function anything(...a) {
    const w = messagename;
    if (w === "eye") takeEye(new JitterMatrix(a[a.length - 1])); else if (w === "aud") sound(new JitterMatrix(a[a.length - 1])); else if (w === "dsp") dsp = a[0]; else if (w === "sr") sr = a[0]; else if (w === "cpu") gotCpu(a); else if (w === "bad") restarts = a[0];
}
