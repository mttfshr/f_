// Runs package/javascript/f_slip.js in Node with a stand-in for JitterMatrix, outlet() and the clock.  Called by test_slip.py:
//   node run_script.js '<path to {"videos": {name: strips}, "jobs": [...]}>'
// job: fps, frames, set {control: value}, at {frame: [[message, ...args], ...]}, strips (a video's name, or null; a video is a list of [edge rows, whole rows]),
//      hold (frames each strip stays), warm (bangs before the first strip), whole (1: a clock of whole ms, as in Max), keep (0|1)
// result: S (frames x 540, if keep), roll, laps (slips per frame), widest (per frame, widths), bad (values not finite), ms
const fs = require("fs"), vm = require("vm"), path = require("path");
const FILE = path.join(__dirname, "../../../package/javascript/f_slip.js"), code = fs.readFileSync(FILE, "utf8"), ROWS = 540;

function load(clock) {
    const reg = {}, out = [];
    let id = 0;
    class JitterMatrix {
        constructor(planes, type, ...d) {
            if (typeof planes === "string") return reg[planes];
            this.planecount = planes; this.type = type; this.dim = d.length > 1 ? d : d[0]; this.name = "m" + id++;
            this.data = new Float32Array(planes * d.reduce((a, b) => a * b));
            reg[this.name] = this;
        }
        copymatrixtoarray(a) { if (a.length !== this.data.length) throw Error("size"); a.set(this.data); }
        copyarraytomatrix(a) { if (a.length !== this.data.length) throw Error("size"); this.data.set(a); }
    }
    const box = { JitterMatrix, Date: { now: () => clock.whole ? Math.floor(clock.t) : clock.t }, outlet: (o, ...a) => out.push([o, ...a]) };
    vm.createContext(box);
    vm.runInContext(code, box, { filename: FILE });
    return { box, reg, out, JitterMatrix };
}

function play(q, videos) {
    const strips = q.strips && videos[q.strips];
    const clock = { t: 5000, whole: q.whole }, w = load(clock), m = new w.JitterMatrix(4, "float32", 1, ROWS), res = { roll: [], laps: [], widest: [], bad: 0 };
    if (q.keep) res.S = [];
    const step = () => { clock.t += 1000 / q.fps; w.out.length = 0; w.box.bang(); };
    for (const k in q.set || {}) w.box[k](q.set[k]);
    for (let i = 0; i < (q.warm || 0); i++) step();
    const t = process.hrtime.bigint();
    for (let i = 0; i < q.frames; i++) {
        const s = strips && strips[Math.floor(i / (q.hold || 1)) % strips.length];
        if (s) {
            for (let r = 0; r < ROWS; r++) { m.data[r * 4] = 1; m.data[r * 4 + 1] = s[0][r] === null ? NaN : s[0][r]; m.data[r * 4 + 2] = s[1][r] === null ? NaN : s[1][r]; }
            w.box.jit_matrix(m.name);
        }
        for (const [name, ...a] of (q.at && q.at[i]) || []) { if (name === "wait") clock.t += a[0]; else w.box[name](...a); }
        step();
        const d = w.reg[w.out.find(x => x[0] === 0)[2]].data;
        let laps = 0, was = 0, widest = 0;
        for (let r = 0; r < ROWS; r++) {
            const x = -d[r], lap = Math.floor(x + 0.5);
            if (!Number.isFinite(x)) res.bad++;
            laps += Math.abs(lap - was); was = lap;
            widest = Math.max(widest, Math.abs(x));
        }
        res.laps.push(laps); res.widest.push(widest); res.roll.push(w.out.find(x => x[0] === 1)[1]);
        if (q.keep) res.S.push(Array.from(d));
    }
    res.ms = Number(process.hrtime.bigint() - t) / 1e6 / q.frames;
    return res;
}
const input = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
console.log(JSON.stringify(input.jobs.map(q => play(q, input.videos))));
