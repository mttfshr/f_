// Out: 0 param to the ring, 1 to the player gen~, 2 to the circle gen~, 3 which picture (1 or 2), 4 to sfrecord~, 5 bang to the cpu object, 6 report
const RESULT = "orbit_result.txt", ASK = 5, REPORT = 6; outlets = 7;
const SLOTS = 8, left = new Float64Array(PTS), right = new Float64Array(PTS), WL = new Float32Array(LONG * VERS), WR = new Float32Array(LONG * VERS);
let raw = null, buf = null, slot = 0, label = 0, aspect = 16 / 9, fresh = false, fade = 20, S = null, lastAt = 0, lastLabel = -1, frozen = false, slow = false, block = 0, flips = 0;
const clearStats = () => { S = { gap: [], drop: 0, same: 0, age: [], calc: 0, poke: 0, n: 0 }; lastLabel = -1; lastAt = 0; };
const set = (k, v) => outlet(1, k, v), hz = v => { set("hz", v); outlet(2, "hz", v); }, reader = v => set("reader", v);
function begin() { buf = new Buffer("orb_wave"); if (!testBuffer(buf)) return false; say("sample rate " + sr + ", picture shape " + aspect.toFixed(3)); return true; }
function stopAll() { set("sound_on", 0); outlet(4, 0); frozen = slow = false; }
function stage(mark, pic, rd) { return () => { set("mark", mark); outlet(3, pic); reader(rd); hz(98); set("sound_on", 1); frozen = slow = false; }; }
const TUNE = [98, 116.54, 146.83, 174.61, 196, 174.61, 146.83, 116.54], tune = t => hz(TUNE[Math.floor(t * 2) % 8]);
const PLAN = [
    { name: "silent, pictures developing", secs: 40, start: () => { set("sound_on", 0); outlet(3, 1); outlet(0, "param", "aspect", aspect); outlet(2, "aspect", aspect); hz(98); } },
    { name: "f_ks, Vsynth's own reader", secs: 12, start: () => { outlet(4, "samptype", "int16"); outlet(4, "open", folder() + "orbit_rec.wav", "wave"); outlet(4, 1); stage(1, 1, 0)(); } },
    { name: "f_ks, with the crossfade", secs: 12, start: stage(2, 1, 1) },
    { name: "f_cgl, Vsynth's own reader", secs: 12, start: stage(3, 2, 0) },
    { name: "f_cgl, with the crossfade", secs: 12, start: stage(4, 2, 1) },
    { name: "f_cgl, a tune, Vsynth's own reader", secs: 8, start: stage(5, 2, 0), each: tune },
    { name: "f_cgl, a tune, with the crossfade", secs: 8, start: stage(6, 2, 1), each: tune },
    { name: "f_cgl, picture frozen, with the crossfade", secs: 8, start: () => { stage(7, 2, 1)(); frozen = true; } },
    { name: "f_cgl, frames made slow and uneven on purpose, with the crossfade", secs: 30, start: () => { stage(8, 2, 1)(); slow = true; block = 0; } },
];
const CHECK = 0, WANTS = "no picture strips are reaching the script", arrived = () => S.gap.length > 10;
function takeStrip(m) {                                       // must not be called strip: Max sends the message "strip" to a function of that name
    const k = m.dim[0] * m.dim[1]; if (m.planecount !== 4 || m.dim[0] !== PTS || m.dim[1] !== 2) return;
    if (!raw) raw = new Float32Array(k * 4); m.copymatrixtoarray(raw);
    const n = now(), l = raw[2], upside = raw[3] > .5 ? 1 : 0; if (!S) return; flips = upside;
    if (lastAt) S.gap.push(n - lastAt); if (lastLabel >= 0) { if (l === lastLabel) S.same++; else if (l > lastLabel + 1) S.drop += l - lastLabel - 1; } S.age.push(label - l); lastAt = n; lastLabel = l;
    if (!frozen) unpack(upside); fresh = true;
}
function unpack(upside) { const a = upside * PTS * 4, b = (1 - upside) * PTS * 4; for (let i = 0; i < PTS; i++) { left[i] = raw[a + i * 4 + 1]; right[i] = raw[b + i * 4 + 1]; } }
function play() {
    const a = now(); makeWaves(left, right, WL, WR); const b = now(); slot = (slot + 1) % SLOTS; const o = slot * VERS * LONG; pokeAll(buf, 1, o, WL); pokeAll(buf, 2, o, WR); const c = now();
    const g = S.gap.length ? Math.min(100, S.gap[S.gap.length - 1]) : 17; fade += .1 * (g - fade); set("fade_ms", Math.max(8, Math.min(100, fade))); set("slot", slot); S.calc += b - a; S.poke += c - b; S.n++;
}
function frame(t, gap, p) {
    outlet(0, "param", "frame", ++label);
    if (fresh) { fresh = false; play(); }
    if (slow) { const e = now() + (++block % 60 === 0 ? 120 : 14); while (now() < e); }
}
function report(p) {
    say(p.name + ": strips every " + pick(S.gap, .5) + " ms (99% " + pick(S.gap, .99) + ", longest " + pick(S.gap, 1) + "), " + S.gap.length + " came, " + S.drop + " missed, " + S.same + " twice, " + pick(S.age, .5) + " frames late (up to " + pick(S.age, 1) + ")");
    say("     waves " + (S.calc / Math.max(1, S.n)).toFixed(2) + " ms, writing " + (S.poke / Math.max(1, S.n)).toFixed(2) + " ms, fade " + fade.toFixed(0) + " ms, " + frameText() + ", " + cpuText());
}
function anything(...a) {
    const w = messagename;
    if (w === "strip") takeStrip(new JitterMatrix(a[a.length - 1])); else if (w === "dim" && a[1] > 0) aspect = a[0] / a[1]; else if (w === "dsp") dsp = a[0]; else if (w === "sr") sr = a[0]; else if (w === "cpu") gotCpu(a);
}
