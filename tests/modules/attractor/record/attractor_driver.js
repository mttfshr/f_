const PLAN = [{"mark": 1, "name": "chua steady", "secs": 5, "events": [[0, {"circuit": 0, "chaos": 0.15, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 2, "name": "chua doubled", "secs": 5, "events": [[0, {"circuit": 0, "chaos": 0.42, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 3, "name": "chua rough", "secs": 5, "events": [[0, {"circuit": 0, "chaos": 0.6, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 4, "name": "chua noise-like", "secs": 5, "events": [[0, {"circuit": 0, "chaos": 0.9, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 5, "name": "duffing steady", "secs": 5, "events": [[0, {"circuit": 1, "chaos": 0.15, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 6, "name": "duffing doubled", "secs": 5, "events": [[0, {"circuit": 1, "chaos": 0.42, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 7, "name": "duffing rough", "secs": 5, "events": [[0, {"circuit": 1, "chaos": 0.6, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 8, "name": "duffing noise-like", "secs": 5, "events": [[0, {"circuit": 1, "chaos": 0.9, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 9, "name": "lorenz steady", "secs": 5, "events": [[0, {"circuit": 2, "chaos": 0.15, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 10, "name": "lorenz doubled", "secs": 5, "events": [[0, {"circuit": 2, "chaos": 0.42, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 11, "name": "lorenz rough", "secs": 5, "events": [[0, {"circuit": 2, "chaos": 0.6, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 12, "name": "lorenz noise-like", "secs": 5, "events": [[0, {"circuit": 2, "chaos": 0.9, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 13, "name": "low note", "secs": 5, "events": [[0, {"circuit": 0, "chaos": 0.15, "hz": 55, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 14, "name": "high note", "secs": 5, "events": [[0, {"circuit": 0, "chaos": 0.15, "hz": 880, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 15, "name": "a tune, doubled", "secs": 8, "events": [[0, {"circuit": 0, "chaos": 0.42, "hz": 220, "bright": 0, "push": 0, "bypass": 0}], [0.5, {"hz": 261.63}], [1.0, {"hz": 329.63}], [1.5, {"hz": 392}], [2.0, {"hz": 440}], [2.5, {"hz": 392}], [3.0, {"hz": 329.63}], [3.5, {"hz": 261.63}], [4.0, {"hz": 220}], [4.5, {"hz": 261.63}], [5.0, {"hz": 329.63}], [5.5, {"hz": 392}], [6.0, {"hz": 440}], [6.5, {"hz": 392}], [7.0, {"hz": 329.63}], [7.5, {"hz": 261.63}]]}, {"mark": 16, "name": "chua dial jumps", "secs": 9, "events": [[0, {"circuit": 0, "chaos": 0.15, "hz": 220, "bright": 0, "push": 0, "bypass": 0}], [1.0, {"chaos": 0.9}], [2.0, {"chaos": 0.42}], [3.0, {"chaos": 0.6}], [4.0, {"chaos": 0.15}], [5.0, {"chaos": 0.9}], [6.0, {"chaos": 0.42}], [7.0, {"chaos": 0.6}], [8.0, {"chaos": 0.15}]]}, {"mark": 17, "name": "duffing dial jumps", "secs": 9, "events": [[0, {"circuit": 1, "chaos": 0.15, "hz": 220, "bright": 0, "push": 0, "bypass": 0}], [1.0, {"chaos": 0.9}], [2.0, {"chaos": 0.42}], [3.0, {"chaos": 0.6}], [4.0, {"chaos": 0.15}], [5.0, {"chaos": 0.9}], [6.0, {"chaos": 0.42}], [7.0, {"chaos": 0.6}], [8.0, {"chaos": 0.15}]]}, {"mark": 18, "name": "lorenz dial jumps", "secs": 9, "events": [[0, {"circuit": 2, "chaos": 0.15, "hz": 220, "bright": 0, "push": 0, "bypass": 0}], [1.0, {"chaos": 0.9}], [2.0, {"chaos": 0.42}], [3.0, {"chaos": 0.6}], [4.0, {"chaos": 0.15}], [5.0, {"chaos": 0.9}], [6.0, {"chaos": 0.42}], [7.0, {"chaos": 0.6}], [8.0, {"chaos": 0.15}]]}, {"mark": 19, "name": "switches under a held note", "secs": 19.5, "events": [[0, {"circuit": 0, "chaos": 0.15, "hz": 220, "bright": 0, "push": 0, "bypass": 0}], [1.5, {"circuit": 1, "chaos": 0.15}], [3.0, {"circuit": 2, "chaos": 0.15}], [4.5, {"circuit": 0, "chaos": 0.15}], [6.0, {"circuit": 1, "chaos": 0.42}], [7.5, {"circuit": 2, "chaos": 0.42}], [9.0, {"circuit": 0, "chaos": 0.42}], [10.5, {"circuit": 1, "chaos": 0.6}], [12.0, {"circuit": 2, "chaos": 0.6}], [13.5, {"circuit": 0, "chaos": 0.6}], [15.0, {"circuit": 1, "chaos": 0.9}], [16.5, {"circuit": 2, "chaos": 0.9}], [18.0, {"circuit": 0, "chaos": 0.9}]]}, {"mark": 20, "name": "chua, no push", "secs": 6, "events": [[0, {"circuit": 0, "chaos": 0.6, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 23, "name": "chua, pushed by the bars", "secs": 6, "events": [[0, {"circuit": 0, "chaos": 0.6, "hz": 220, "bright": 0, "push": 1, "bypass": 0}]]}, {"mark": 21, "name": "duffing, no push", "secs": 6, "events": [[0, {"circuit": 1, "chaos": 0.6, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 24, "name": "duffing, pushed by the bars", "secs": 6, "events": [[0, {"circuit": 1, "chaos": 0.6, "hz": 220, "bright": 0, "push": 1, "bypass": 0}]]}, {"mark": 22, "name": "lorenz, no push", "secs": 6, "events": [[0, {"circuit": 2, "chaos": 0.9, "hz": 220, "bright": 0, "push": 0, "bypass": 0}]]}, {"mark": 25, "name": "lorenz, pushed by the bars", "secs": 6, "events": [[0, {"circuit": 2, "chaos": 0.9, "hz": 220, "bright": 0, "push": 1, "bypass": 0}]]}, {"mark": 26, "name": "Bright up", "secs": 4, "events": [[0, {"circuit": 0, "chaos": 0.42, "hz": 220, "bright": 0, "push": 0, "bypass": 0}], [0.1, {"bright": 0.03333333333333333}], [0.2, {"bright": 0.06666666666666667}], [0.30000000000000004, {"bright": 0.1}], [0.4, {"bright": 0.13333333333333333}], [0.5, {"bright": 0.16666666666666666}], [0.6000000000000001, {"bright": 0.2}], [0.7000000000000001, {"bright": 0.23333333333333334}], [0.8, {"bright": 0.26666666666666666}], [0.9, {"bright": 0.3}], [1.0, {"bright": 0.3333333333333333}], [1.1, {"bright": 0.36666666666666664}], [1.2000000000000002, {"bright": 0.4}], [1.3, {"bright": 0.43333333333333335}], [1.4000000000000001, {"bright": 0.4666666666666667}], [1.5, {"bright": 0.5}], [1.6, {"bright": 0.5333333333333333}], [1.7000000000000002, {"bright": 0.5666666666666667}], [1.8, {"bright": 0.6}], [1.9000000000000001, {"bright": 0.6333333333333333}], [2.0, {"bright": 0.6666666666666666}], [2.1, {"bright": 0.7}], [2.2, {"bright": 0.7333333333333333}], [2.3000000000000003, {"bright": 0.7666666666666667}], [2.4000000000000004, {"bright": 0.8}], [2.5, {"bright": 0.8333333333333334}], [2.6, {"bright": 0.8666666666666667}], [2.7, {"bright": 0.9}], [2.8000000000000003, {"bright": 0.9333333333333333}], [2.9000000000000004, {"bright": 0.9666666666666667}], [3.0, {"bright": 1.0}]]}, {"mark": 27, "name": "bypass", "secs": 3, "events": [[0, {"circuit": 0, "chaos": 0.15, "hz": 220, "bright": 0, "push": 0, "bypass": 0}], [1.0, {"bypass": 1}], [2.0, {"bypass": 0}]]}];
// GENERATED by .specify/max_probes/build_attractor_record.py
// Out: 0 to f_attractor.js, 1 the recording's section mark, 2 its event count, 3 to sfrecord~, 4 report, 5 bang to adstatus and dspstate~
inlets = 1; outlets = 6;
const RESULT = "attractor_record.txt", LEVEL = 0.5;
let at = -1, ev = 0, t0 = 0, state = "wait", frames = 0, events = 0, last = 0, dsp = 0, sr = 48000, shown = 0;
let lines = [], gaps = [], cpu = [], draws = [], eye = [0, 0, 0], eyes = 0, bad = 0;
const now = () => Date.now();
function save() { const f = new File(this_folder() + RESULT, "write", "TEXT"); f.eof = 0; lines.forEach(l => f.writeline(l)); f.close(); }
function this_folder() { return me.patcher.filepath.replace(/[^\/]*$/, ""); }
const me = this;
function say(s) { lines.push(s); outlet(4, shown % 24, "set", s); shown++; save(); }
const status = s => outlet(4, 24, "set", s);
const send = o => { for (const k in o) outlet(0, k, o[k]); };
const mid = a => a.length ? a.slice().sort((x, y) => x - y)[Math.floor(a.length / 2)] : -1;
function run() { at = -1; state = "wait"; frames = 0; lines = []; shown = 0; bad = 0; }
// attractor_state.txt: written from the moment the patch opens, so a run that never starts can be read without Max
function tick() {
    if (state === "go") return;
    const f = new File(this_folder() + "attractor_state.txt", "write", "TEXT"); f.eof = 0;
    f.writeline("state " + state + ", draw frames " + frames + ", audio " + (dsp ? "on" : "off or not yet asked") + ", sample rate " + sr + ", " + new Date().toString());
    f.close(); outlet(5, "bang");
}
function stop(why) { state = "done"; outlet(3, 0); send({ bypass: 1 }); say(why); }
function row(n) {
    at++; ev = 0; t0 = n; gaps = []; cpu = []; draws = []; eye = [0, 0, 0]; eyes = 0;
    const r = PLAN[at]; outlet(1, r.mark / 100); status((at + 1) + " of " + PLAN.length + ": " + r.name);
}
function frame() {
    const n = now(), gap = last ? n - last : 0; last = n;
    const a = now(); outlet(0, "bang"); const cost = now() - a;                 // the script draws inside this call
    if (state === "done") return;
    if (++frames % 30 === 0) outlet(5, "bang");
    if (state === "wait") {
        if (!dsp) { status("Turn audio on (the speaker button). The speaker volume starts low."); return; }
        if (frames < 90) return;
        outlet(0, "sr", sr); outlet(0, "level", LEVEL); send(PLAN[0].events[0][1]);
        outlet(3, "samptype", "int24"); outlet(3, "open", this_folder() + "attractor_record.wav", "wave"); outlet(3, 1);
        say("sample rate " + sr); state = "go"; row(n); return;
    }
    gaps.push(gap); draws.push(cost);
    const r = PLAN[at], t = (n - t0) / 1000;
    while (ev + 1 < r.events.length && t >= r.events[ev + 1][0]) { ev++; outlet(2, (++events % 100) / 100); send(r.events[ev][1]); }
    if (t < r.secs) return;
    const c = cpu.slice(1);
    say(r.name + ": audio load " + (c.length ? (c.reduce((x, y) => x + y, 0) / c.length).toFixed(1) : "not reported") + ", frame gap " + mid(gaps) + " ms (longest " + Math.max(...gaps) + "), script " + mid(draws) + " ms (longest " + Math.max(...draws) + "), brightest drawn " + eye[0].toFixed(3) + ", after the fade " + eye[1].toFixed(3) + ", on screen " + eye[2].toFixed(3) + " (" + eyes + " readbacks), restarts " + bad);
    if (at + 1 >= PLAN.length) { stop("ALL DONE: you can close the patch"); return; }
    row(n); outlet(2, (++events % 100) / 100); send(PLAN[at].events[0][1]);
}
function eyem(m) { const k = m.dim[0] * m.dim[1], a = new Float32Array(k * 4); m.copymatrixtoarray(a); for (let i = 0; i < k; i++) for (let c = 0; c < 3; c++) if (a[i * 4 + 1 + c] > eye[c]) eye[c] = a[i * 4 + 1 + c]; eyes++; }
function bang() { frame(); }
function anything(...a) {
    const w = messagename;
    if (w === "eye") eyem(new JitterMatrix(a[a.length - 1])); else if (w === "dsp") dsp = a[0]; else if (w === "sr") sr = a[0];
    else if (w === "bad") bad = a[0]; else if (w === "cpu") { const v = a.filter(x => typeof x === "number").pop(); if (v !== undefined) cpu.push(v); }
}
