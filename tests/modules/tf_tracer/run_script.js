// Runs the math of package/javascript/f_tf_tracer.js in Node.  Called by test_tracer.py:  node run_script.js job.json
// job: fields (a file of raw grids, float32, planes A R G B), aspect, seed, dt, opts, frames (to run; the last field is held),
// shots (frames to report).  Each shot: the dots as [slot, born, x, y, age, end, drawn area], the alive count, and whether
// every corner is finite and every dead dot's corners are zero.  Also the "has changed" grid if job.moved lists frames.
// With job.room 21 the arrays have the links' corners too, and each shot has the links as slot pairs.
const fs = require("fs"), vm = require("vm"), path = require("path");
const job = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));

function seeded(s) { s = s >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }

const box = {};
vm.createContext(box);
vm.runInContext(fs.readFileSync(path.join(__dirname, "../../../package/javascript/f_tf_tracer.js"), "utf8")
    + "\nthis.K = { makeDrift, makeBeads, gridFor, control, DEFAULTS, BEADS, BLONG };", box, { filename: "f_tf_tracer.js" });
const { makeDrift, makeBeads, gridFor, control, DEFAULTS, BEADS, BLONG } = box.K;
const beads = job.mode === "beads";

const opts = {};
for (const k in DEFAULTS) opts[k] = control(k, k in job.opts ? job.opts[k] : beads && k in BEADS ? BEADS[k] : DEFAULTS[k]);
const [gw, gh] = gridFor(job.aspect, beads ? BLONG : undefined), size = gw * gh * 4;
const buf = fs.readFileSync(job.fields), all = new Float32Array(buf.buffer, buf.byteOffset, buf.length / 4);
const nFields = all.length / size;
const sim = beads ? makeBeads(job.aspect) : makeDrift(job.aspect, seeded(job.seed || 7));
const room = job.room || 12;                                   // corners a dot: 21 leaves space for the links
const V = new Float32Array(opts.count * room * 3), C = new Float32Array(opts.count * room * 4);
const out = { grid: [gw, gh], opts, shots: {}, moved: {} };
// The center map, filled with rubbish first so that what draw leaves is what it wrote
const SV = new Float32Array(opts.count * 18).fill(7), SC = new Float32Array(opts.count * 24).fill(7);

// Each slot's square that has an area: [slot, center x, center y, half width, half height, R, G, B, A], frame heights, y down
function squares() {
    const rows = [];
    for (let i = 0; i < opts.count; i++) {
        const xs = [], ys = [];
        for (let v = 6 * i; v < 6 * i + 6; v++) { xs.push((SV[3 * v] + 1) / 2 * job.aspect); ys.push((1 - SV[3 * v + 1]) / 2); }
        const w = Math.max(...xs) - Math.min(...xs), h = Math.max(...ys) - Math.min(...ys);
        if (SV.subarray(18 * i, 18 * i + 18).every(x => x === 0)) continue;
        rows.push([i, Math.min(...xs) + w / 2, Math.min(...ys) + h / 2, w / 2, h / 2, ...SC.subarray(24 * i, 24 * i + 4)]);
    }
    return rows;
}

// Beads: dots as [slot, path, x, y, fade, drawn area, way]; the singularities and the lines
function area(i) {
    let sum = 0;
    for (let t = 0; t < 4; t++) {
        const a = i * 36 + t * 9;
        sum += Math.abs((V[a + 3] - V[a]) * (V[a + 7] - V[a + 1]) - (V[a + 6] - V[a]) * (V[a + 4] - V[a + 1])) / 2;
    }
    return sum;
}
function beadShot(alive) {
    const dots = [];
    for (let i = 0; i < alive; i++) dots.push([i, sim.ON[i], sim.PX[i], sim.PY[i], sim.FADE[i], area(i), sim.WAY[i]]);
    return { alive, dots, finite: V.every(isFinite), deadZero: V.subarray(alive * 36).every(x => x === 0), retraces: sim.retraces,
        sing: sim.sing.map(q => [q.x, q.y, q.s, q.exits]), paths: sim.paths.map(p => p.X.map((x, m) => [x, p.Y[m]])) };
}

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
    sim.draw(opts, job.dt, V, C, SV, SC);
    if (job.shots.includes(f)) out.shots[f] = Object.assign(beads ? beadShot(alive) : shot(alive),
        { squares: squares(), corners: Array.from(V), links: Array.from({ length: sim.linker.n }, (_, k) => [sim.linker.A[k], sim.linker.B[k]]) });
    if ((job.moved || []).includes(f)) out.moved[f] = Array.from(sim.field.moved);
}
process.stdout.write(JSON.stringify(out));
