// Runs package/javascript/f_jam.js in Node with a stand-in for JitterMatrix and outlet().  Called by test_jam.py:
//   node run_script.js layout  '{"n":..,"fill":..,"mix":..,"aspect":..,"seed":..}'   one layout
//   node run_script.js drive   '{"field":"sink|black","aspect":..,"n":..}'           the message flow of a few frames
const fs = require("fs"), vm = require("vm"), path = require("path");
const reg = {};
let id = 0, freed = 0;
class JitterMatrix {
    constructor(planes, type, ...d) {
        if (typeof planes === "string") return reg[planes];
        this.planecount = planes; this.type = type; this.dim = d.length > 1 ? d : d[0]; this.name = "m" + id++;
        this.data = new Float32Array(planes * d.reduce((a, b) => a * b));
        reg[this.name] = this;
    }
    copymatrixtoarray(a) { if (a.length !== this.data.length) throw Error("size"); a.set(this.data); }
    copyarraytomatrix(a) { if (a.length !== this.data.length) throw Error("size"); this.data.set(a); }
    freepeer() { freed++; delete reg[this.name]; }
}
let out = [], clock = 1000;
const FakeDate = { now: () => clock };
const box = { JitterMatrix, messagename: "", Date: FakeDate, outlet: (o, ...a) => out.push([o, ...a]) };
vm.createContext(box);
const S = path.join(__dirname, "../../../package/javascript/f_jam.js");
vm.runInContext(fs.readFileSync(S, "utf8"), box, { filename: S });

function rng(a) {       // mulberry32: repeatable layouts
    return () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a);
        t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
}
const arr = a => Array.from(a);
const mode = process.argv[2], q = JSON.parse(process.argv[3]);

if (mode === "layout") {
    const L = box.layout(q.n, q.fill, q.mix, q.aspect, rng(q.seed || 1));
    const D = { DP: new Float32Array(q.n * 3), DS: new Float32Array(q.n * 3), DC: new Float32Array(q.n * 4) };
    box.drawing(L.P, L.R, L.S, q.n, q.aspect, D.DP, D.DS, D.DC);
    console.log(JSON.stringify({ P: arr(L.P), R: arr(L.R), capped: L.capped, DP: arr(D.DP), DS: arr(D.DS), DC: arr(D.DC), walls: box.walls(q.aspect) }));
} else if (mode === "drive") {
    const last = o => { const m = out.filter(x => x[0] === o).pop(); return m && reg[m[2]] ? arr(reg[m[2]].data) : null; };
    const res = {};
    box.count(q.n);
    res.before_dim = out.length;                         // nothing may go out before the frame size is known
    box.dim(1000 * q.aspect, 1000);
    res.order = out.map(x => x[0]);
    res.walls = out.filter(x => x[1] === "wall").length;
    out = []; box.dim(500 * q.aspect, 500); res.same_shape = out.length;
    box.bang(); res.no_field_force = out.filter(x => x[0] === 2).length;
    out = []; for (let k = 0; k < 5; k++) box.bang(); res.sizes_again = out.filter(x => x[0] === 1).length;
    const W = 128, H = 72, f = new JitterMatrix(4, "float32", W, H);
    if (q.field === "black") for (let k = 0; k < W * H; k++) f.data[k * 4] = q.alpha || 0;
    if (q.field === "sink") for (let j = 0; j < H; j++) for (let i = 0; i < W; i++)
        f.data.set([1, 0.5 + 0.5 * (0.75 - (i + 0.5) / W), 0.5 + 0.5 * (0.25 - (j + 0.5) / H), 0.5], (j * W + i) * 4);   // A, R, G, B: Jitter's plane order
    box.jit_matrix(f.name);
    const pos = new JitterMatrix(3, "float32", q.n);
    for (let i = 0; i < q.n; i++) pos.data.set([(2 * i / q.n - 1) * 10 * q.aspect, ((i * 7919 % q.n) / q.n * 2 - 1) * 10, 0], i * 3);
    box.messagename = "discpos"; box.anything("jit_matrix", pos.name);
    out = out.filter(x => x[0] !== 6);
    clock += 1e6; box.bang();                            // after a long pause
    res.P = arr(pos.data); res.F = last(2);
    res.color = last(5) !== null && last(4) !== null && last(3) !== null;
    res.gravity = out.filter(x => x[1] === "gravity").pop();
    const t = process.hrtime.bigint(); for (let k = 0; k < 300; k++) box.bang();
    res.ms = Number(process.hrtime.bigint() - t) / 3e8;
    out = []; box.count(q.n); res.same_count = out.length;
    box.count(q.n + 5); out = []; box.anything("jit_matrix", pos.name); res.late_frame = out.length;
    res.freed = freed;
    console.log(JSON.stringify(res));
}
