// Runs the math of package/javascript/f_tf_tracer.js in Node.  Called by test_tracer.py:  node run_script.js job.json
// job: fields (a file of raw grids, float32, planes A R G B), aspect, seed, dt, opts, frames (to run; the last field is held),
// shots (frames to report).  Each shot: the dots as [slot, born, x, y, age, end, drawn area], the alive count, and whether
// every corner is finite and every dead dot's corners are zero.  Also the "has changed" grid if job.moved lists frames.
const fs = require("fs"), vm = require("vm"), path = require("path");
const job = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));

function seeded(s) { s = s >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }

const box = {};
vm.createContext(box);
vm.runInContext(fs.readFileSync(path.join(__dirname, "../../../package/javascript/f_tf_tracer.js"), "utf8")
    + "\nthis.K = { makeDrift, gridFor, control, DEFAULTS, LIMITS };", box, { filename: "f_tf_tracer.js" });
const { makeDrift, gridFor, control, DEFAULTS } = box.K;

const opts = {};
for (const k in DEFAULTS) opts[k] = control(k, k in job.opts ? job.opts[k] : DEFAULTS[k]);
const [gw, gh] = gridFor(job.aspect), size = gw * gh * 4;
const buf = fs.readFileSync(job.fields), all = new Float32Array(buf.buffer, buf.byteOffset, buf.length / 4);
const nFields = all.length / size;
const sim = makeDrift(job.aspect, seeded(job.seed || 7));
const V = new Float32Array(opts.count * 36), C = new Float32Array(opts.count * 48);
const out = { grid: [gw, gh], opts, shots: {}, moved: {} };

function shot(alive) {
    const dots = [];
    let finite = true, deadZero = true;
    for (let i = 0; i < opts.count; i++) {
        const live = sim.AGE[i] < sim.END[i];
        for (let v = i * 36; v < (i + 1) * 36; v++) { if (!isFinite(V[v])) finite = false; if (!live && V[v] !== 0) deadZero = false; }
        if (!live) continue;
        let area = 0;
        for (let t = 0; t < 4; t++) {
            const a = i * 36 + t * 9;
            area += Math.abs((V[a + 3] - V[a]) * (V[a + 7] - V[a + 1]) - (V[a + 6] - V[a]) * (V[a + 4] - V[a + 1])) / 2;
        }
        dots.push([i, sim.BORN[i], sim.X[i], sim.Y[i], sim.AGE[i], sim.END[i], area]);
    }
    return { alive, dots, finite, deadZero };
}

for (let f = 0; f < job.frames; f++) {
    const at = Math.min(f, nFields - 1);
    sim.read(all.subarray(at * size, (at + 1) * size), job.dt);
    const alive = sim.step(opts, job.dt);
    sim.draw(opts, job.dt, V, C);
    if (job.shots.includes(f)) out.shots[f] = shot(alive);
    if ((job.moved || []).includes(f)) out.moved[f] = Array.from(sim.field.moved);
}
process.stdout.write(JSON.stringify(out));
