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
const row = (name, secs, o) => ({ name, secs, start: () => { if (o.way) setWay(Math.max(0, using)); if (o.rec) { outlet(4, "samptype", "int16"); outlet(4, "open", folder() + "attractor_rec.wav", "wave"); outlet(4, 1); } if (o.norec) outlet(4, 0); set("mark", o.mark || 0); set("go", o.off ? 0 : 1); set("reps", o.reps || 1); hz(o.hz || 220); if (o.chaos !== undefined) set("chaos", o.chaos); count = o.count || 800; }, each: o.each });
const TUNE = [220, 261.63, 329.63, 392, 440, 392, 329.63, 261.63], JUMP = [.15, .9, .42, .6];
// Self-test: the same figure four ways, 1.5 s each. The first way that shows up is used for the rest.
const WAYS = [["alpha 1, adding", true, 1, false], ["alpha as faint as the light, adding", false, 1, false], ["alpha 1, adding off", true, 0, false], ["one large bright triangle", true, 0, true]]; let big = false, using = -1;
function setWay(i) { solid = WAYS[i][1]; big = WAYS[i][3]; outlet(0, "blend_enable", WAYS[i][2]); }
const trial = i => ({ name: "drawing test, " + WAYS[i][0], secs: 1.5, trial: i, start: () => { if (i === 0) using = -1; set("go", 1); hz(220); set("chaos", .15); count = 800; setWay(i); } });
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
function sound(m) { if (m.planecount !== 2) return; got = across(m); const k = got * 2; if (!aud || aud.length !== k) aud = new Float32Array(k); m.copymatrixtoarray(aud); remember(aud, got); if (S) { S.got.push(got); S.total += got; } }
const M = {}; function mat(k, planes, n) { if (!M[k] || M[k].n !== n) { if (M[k]) M[k].m.freepeer(); M[k] = { m: new JitterMatrix(planes, "float32", n), n, a: new Float32Array(planes * n) }; } return M[k]; }
function frame(t, gap, p) {
    const a = now(), g = Math.min(gap, 200) / 1000; outlet(3, "param", "kr", Math.exp(-g / .55)); outlet(3, "param", "kg", Math.exp(-g / .35)); outlet(3, "param", "kb", Math.exp(-g / .2));
    const v = mat("v", 3, count * LV), c = mat("c", 4, count * LV); if (got > 1) buildVeil(v.a, c.a, got, count, Math.min(4000, sr / hzNow / 3), LIGHT * got / count); else c.a.fill(0);
    if (big) { c.a.fill(0); v.a.fill(0); [-.5, -.5, 0, .5, -.5, 0, 0, .5, 0].forEach((x, i) => v.a[i] = x); c.a.fill(1, 0, 12); }
    got = 0; c.m.copyarraytomatrix(c.a); v.m.copyarraytomatrix(v.a); outlet(1, "jit_matrix", c.m.name); outlet(0, "jit_matrix", v.m.name); S.draw += now() - a; S.n++;
}
const LIGHT = 5;
function report(p) {
    if (p.trial !== undefined) { const e = S.eye || [0, 0, 0], ok = e[0] > 0; if (ok && using < 0 && p.trial < 3) using = p.trial; say((ok ? "SHOWS  " : "BLANK  ") + p.name + ": drawn " + e[0].toFixed(4) + ", after the fade " + e[1].toFixed(4) + ", on screen " + e[2].toFixed(4) + ", " + S.eyes + " readbacks"); return; }
    const s = (now() - S.first) / 1000;
    say(p.name + ": " + cpuText() + ", " + frameText() + ", figure " + count + " lines " + (S.draw / Math.max(1, S.n)).toFixed(2) + " ms, samples a frame median " + pick(S.got, .5) + " (up to " + pick(S.got, 1) + "), caught " + (100 * S.total / (s * sr)).toFixed(1) + "% of the sound, restarts " + restarts + ", brightest drawn " + (S.eye || [0])[0].toFixed(3) + ", after the fade " + (S.eye || [0, 0])[1].toFixed(3) + ", on screen " + (S.eye || [0, 0, 0])[2].toFixed(3));
}
function anything(...a) {
    const w = messagename;
    if (w === "eye") takeEye(new JitterMatrix(a[a.length - 1])); else if (w === "aud") sound(new JitterMatrix(a[a.length - 1])); else if (w === "dsp") dsp = a[0]; else if (w === "sr") sr = a[0]; else if (w === "cpu") gotCpu(a); else if (w === "bad") restarts = a[0];
}
