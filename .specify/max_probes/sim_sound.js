// Runs a sound probe in a stand-in Max at 48 kHz: its script, its gen~ code (turned into JavaScript) and made-up pictures. Writes the same report and .wav as the patch.
// node sim_sound.js orbit|attractor OUTFOLDER [fault]     faults: nofade, late (strips skip), nobuffer, typed (the buffer refuses typed arrays), noaudio
const fs = require("fs"), vm = require("vm"), path = require("path"), which = process.argv[2], OUTDIR = process.argv[3], fault = process.argv[4] || "", SR = 48000, SRC = path.join(__dirname, "../../scratch/probes/");
const bufs = { orb_wave: [new Float32Array(5 * SR), new Float32Array(5 * SR)], att_tab: [0, 1, 2, 3].map(() => new Float32Array(SR / 10)), att_ring: [0, 1, 2].map(() => new Float32Array(SR * .4)) };
function gen(file) {
    let s = fs.readFileSync(path.join(__dirname, file), "utf8").replace(/\/\/.*/g, ""), P = {}, head = "", nout = 0;
    s = s.replace(/^Buffer (\w+)\("(\w+)"\);/gm, (m, a, b) => { head += `const ${a}=B.${b};`; return ""; }).replace(/^(Param|History) (\w+)\(([^)]*)\);/gm, (m, k, n, v) => { if (k === "Param") P[n] = 1; head += `let ${n}=${v};`; return ""; });
    const fun = []; s = s.replace(/^\w+\([\w, ]*\) \{[\s\S]*?^\}/gm, m => { fun.push("function " + m); return ""; });
    const names = new Set([...s.matchAll(/(?:^|\(|\s)([a-z]\w*) \+?= /g)].map(m => m[1]).filter(n => !new RegExp("let " + n + "=").test(head)));
    nout = Math.max(...[...s.matchAll(/out(\d) =/g)].map(m => +m[1]));
    return new Function("B", "samplerate", `const {cos,sin,floor,exp,min,max,abs,ceil,log2}=Math,twopi=2*Math.PI,clamp=(x,a,b)=>x<a?a:x>b?b:x,poke=(b,v,i,c)=>{b[c][Math.floor(i)]=v;},peek=(b,i,c)=>{i=Math.floor(i);return i<0||i>=b[c].length?0:b[c][i];};${head}let ${[...names].join(",")};${fun.join("\n")}
        return {set(k,v){switch(k){${Object.keys(P).map(n => `case "${n}":${n}=v;break;`).join("")}default:throw new Error("no Param "+k);}},tick(in1,in2,o){${s};${Array.from({ length: nout }, (_, i) => `o[${i}]=out${i + 1};`).join("")}}};`)(bufs, SR);
}
const M = {}; let id = 0, T = 0, saved = [], rec = null, pcm = [], js = {};
class JitterMatrix { constructor(a, type, ...d) { if (typeof a === "string") return M[a]; this.planecount = a; this.type = type; this.dim = d.flat(); this.cells = this.dim.reduce((x, y) => x * y, 1); if (this.dim.length === 1) this.dim = this.dim[0]; this.name = "m" + id++; M[this.name] = this; } copyarraytomatrix(a) { if (a.length !== this.planecount * this.cells) throw new Error("size"); this.a = a; } copymatrixtoarray(o) { if (this.raw && +fault.slice(5) > 0) o.fill(NaN); else o.set(this.a); } frommatrix(m) { this.a = m.a.slice(); this.raw = m.raw && +fault.slice(5) > 1; } getcell(i) { if (this.raw && +fault.slice(5) > 2) return [0, 0]; return [this.a[i * 2], this.a[i * 2 + 1]]; } freepeer() { delete M[this.name]; } }
class Buffer { constructor(n) { this.b = bufs[n]; } poke(c, at, a) { if (fault === "nobuffer") return; if (fault === "typed" && !Array.isArray(a)) return; if (at + a.length > this.b[c - 1].length) throw new Error("past the end"); this.b[c - 1].set(a, at); } peek(c, at, n) { return Array.from(this.b[c - 1].slice(at, at + n)); } framecount() { return this.b[0].length; } channelcount() { return this.b.length; } }
const orbit = which === "orbit", G = orbit ? { play: gen("codebox_player.gen"), circ: gen("codebox_circle.gen") } : { circ: gen("codebox_circuit.gen") }, ring = { frame: 0, aspect: 1.778 }; let pic = 1, asks = 0, verts = null, cols = null;
// As Max does: a message goes to the function of that name if the script has one, else to anything()
const send = (n, ...a) => { ctx.messagename = n; return typeof ctx[n] === "function" ? ctx[n](...a) : ctx.anything(...a); };
const put = (o, a) => {
    if (o === 4) { if (a[0] === "open") { rec = a[1]; pcm = []; } else if (a[0] === 1) rec = rec || "x"; else if (a[0] === 0 && rec) { writeWav(); rec = null; } return; }
    if (o === 5) { asks++; send("cpu", "set", 7); send("cpu", 7); send("dsp", fault === "noaudio" ? 0 : 1); send("sr", SR); return; }
    if (o === 6) return; if (orbit) { if (o === 0) ring[a[1]] = a[2]; if (o === 1) G.play.set(a[0], fault === "nofade" && a[0] === "fade_ms" ? .01 : a[1]); if (o === 2) G.circ.set(a[0], a[1]); if (o === 3) pic = a[0]; }
    else { if (o === 0 && a[0] !== "jit_matrix") return; if (o === 0) verts = M[a[1]].a; if (o === 1) cols = M[a[1]].a; if (o === 2) G.circ.set(a[0], a[1]); }
};
function writeWav() { const nc = orbit ? 4 : 3, n = pcm.length, b = global.Buffer.alloc(44 + n * 2); b.write("RIFF", 0); b.writeUInt32LE(36 + n * 2, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(nc, 22); b.writeUInt32LE(SR, 24); b.writeUInt32LE(SR * nc * 2, 28); b.writeUInt16LE(nc * 2, 32); b.writeUInt16LE(16, 34); b.write("data", 36); b.writeUInt32LE(n * 2, 40); for (let i = 0; i < n; i++) b.writeInt16LE(Math.round(Math.max(-1, Math.min(.99997, pcm[i])) * 32768), 44 + i * 2); fs.writeFileSync(path.join(OUTDIR, which + "_rec.wav"), b); }
const DateS = { now: () => { return Math.round(T + spent()); } }; let t1 = 0; const spent = () => (busy += busyOn ? .2 : 0); let busy = 0, busyOn = 0;
const ctx = { JitterMatrix, Buffer, Date: DateS, console, messagename: "", patcher: { filepath: "/x/y.maxpat" }, File: class { constructor() { saved = []; } writeline(l) { saved.push(l); } close() {} }, outlet: (o, ...a) => put(o, a) };
vm.createContext(ctx); vm.runInContext(fs.readFileSync(SRC + which + "_probe.js", "utf8") + "\nthis.SLOW = () => typeof slow !== 'undefined' && slow; this.AT = () => at; this.STATE = () => state;", ctx);
// made-up moving picture: a few drifting waves (1), finer ones (2)
const lum = (p, x, y, t) => p === 1 ? .5 + .2 * Math.sin(19 * x + 2 * t) * Math.cos(23 * y - 1.3 * t) + .15 * Math.sin(31 * (x + y) + 3 * t) : .5 + .2 * Math.sin(45 * x + 14 * Math.sin(3 * y + t)) + .15 * Math.cos(52 * y - 2.2 * t);
const give = (n, m) => { try { send(n, "jit_matrix", m.name); } catch (e) { if (!threw++) console.log("SCRIPT ERROR on " + n + ": " + e.message); } m.freepeer(); }; let threw = 0;
const o = new Float64Array(6), o2 = new Float64Array(6); let queue = [], cat = [], done = 0, heard = [], look = {};
for (let f = 0; f < 60 * 400 && !(saved.at(-1) || "").startsWith("ALL DONE") && !(fault === "noaudio" && f > 600) && !(saved.at(-1) || "").startsWith("stopped"); f++) {
    if (orbit) {
        const s = new Float32Array(1024 * 2 * 4); for (let r = 0; r < 2; r++) for (let i = 0; i < 1024; i++) { const th = 2 * Math.PI * (i + .5) / 1024, q = (r * 1024 + i) * 4; s[q + 1] = lum(pic, .5 + r * .04 + .2 * Math.cos(th) / ring.aspect, .5 + r * .03 + .2 * Math.sin(th), T / 1000); s[q + 2] = ring.frame; s[q + 3] = r; }
        queue.push(s); if (queue.length > 1) { const a = queue.shift(); if (!(fault === "late" && f % 7 < 3)) { const m = new JitterMatrix(4, "float32", 1024, 2); m.a = a; give("strip", m); } }
    } else { const m = new JitterMatrix(2, "float32", Math.max(1, cat.length / 2)); m.a = Float32Array.from(cat.length ? cat : [0, 0]); cat = []; m.raw = fault.startsWith("catch"); give("aud", m); const e = new JitterMatrix(4, "float32", 128, 72); e.a = new Float32Array(128 * 72 * 4).fill(fault === "nofigure" || !cols || !cols.some(x => x > 0 && x < 1) ? 0 : .5); give("eye", e); }
    busy = 0; busyOn = orbit; ctx.bang(); busyOn = 0; if (look[ctx.AT()] === undefined && ctx.AT() >= 0) look[ctx.AT()] = 0; if (ctx.AT() >= 0 && ++look[ctx.AT()] === 240 && !orbit && verts) fs.writeFileSync(path.join(OUTDIR, "veil_" + ctx.AT() + ".bin"), global.Buffer.concat([global.Buffer.from(verts.buffer), global.Buffer.from(cols.buffer)]));
    const before = T; T += Math.max(1000 / 60, busy); const n0 = Math.round(before * 48), n1 = Math.round(T * 48);
    for (let i = n0; i < n1; i++) {
        if (orbit) { if (!rec) { continue; } G.circ.tick(0, 0, o2); const v = Math.round(lum(pic, o2[0], o2[1], Math.floor(i / 800) / 60) * 255) / 255; G.play.tick(0, v, o); pcm.push(o[0], o[1], o[2], o[3]); }
        else { if (ctx.STATE() === "wait") continue; G.circ.tick(0, 0, o); cat.push(o[0], o[1]); if (rec) pcm.push(o[0], o[1], o[2]); if (o[3]) heard.push(o[3]); }
    }
}
console.log("== " + which + " " + (fault || "all well") + "\n" + saved.join("\n") + (heard.length ? "\nRESTARTS " + heard.at(-1) : ""));
