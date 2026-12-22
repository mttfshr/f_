// Times the growth step of a script the way Max runs it (top-level script in its own context), bright picture, near 2,900 points.
const fs = require("fs"), vm = require("vm"), M = {}; let id = 0;
class JitterMatrix { constructor(a, type, n) { if (typeof a === "string") return M[a]; this.planecount = a; this.type = type; this.dim = Array.isArray(n) ? n : [n]; this.name = "m" + id++; M[this.name] = this; } copyarraytomatrix() {} copymatrixtoarray(o) { o.set(this.a); } freepeer() {} }
for (const file of process.argv.slice(2)) for (const turn of [0, 1]) {
    const ctx = { JitterMatrix, messagename: "", patcher: { filepath: "/x/y" }, File: class { writeline() {} close() {} }, outlet() {} };
    vm.createContext(ctx); vm.runInContext(fs.readFileSync(__dirname + "/" + file, "utf8") + "\nthis.G = () => g;", ctx);
    const m = new JitterMatrix(4, "float32", [64, 36]); m.a = new Float32Array(64 * 36 * 4);
    for (let j = 0; j < 36; j++) for (let i = 0; i < 64; i++) m.a[(j * 64 + i) * 4 + 1] = Math.hypot(i - 32, j - 18) < 17 ? 0.9 : 0.1;
    ctx.messagename = "pic"; ctx.anything("jit_matrix", m.name); ctx.spacing(30); ctx.grow(0.05);
    for (let i = 0; i < 40; i++) ctx.bang();
    for (let i = 0; i < 2500; i++) { if (turn && i % 50 === 0) ctx.stiffness(i % 100 ? 0.3 : 0.25); ctx.step(ctx.G()); }
    const v = []; for (let i = 0; i < 300; i++) { const t = process.hrtime.bigint(); ctx.step(ctx.G()); v.push(Number(process.hrtime.bigint() - t) / 1e6); }
    v.sort((a, b) => a - b); console.log(`${file}${turn ? ", controls moved" : ""}: ${ctx.G().n} points, median ${v[150].toFixed(2)} ms, slowest 1% ${v[297].toFixed(2)} ms`);
}
