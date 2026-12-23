// ---- shared by the two sound patches: report, timeline, buffer writing ----
autowatch = 0; inlets = 1; const me = this;
const now = () => Date.now();
const lines = []; let shown = 0;
const folder = () => me.patcher.filepath.replace(/[^\/]*$/, "");
function save() { try { const f = new File(folder() + RESULT, "write", "TEXT"); f.eof = 0; lines.forEach(l => f.writeline(l)); f.close(); } catch (e) { outlet(REPORT, 24, "set", "could not save the results: " + e); } }
function say(s) { lines.push(s); outlet(REPORT, shown % 24, "set", s); shown++; save(); }
const status = s => outlet(REPORT, 24, "set", s);
const pick = (a, q) => a.length ? a.slice().sort((x, y) => x - y)[Math.min(a.length - 1, Math.floor(q * a.length))] : -1;

let plainArrays = 0;                                          // Buffer.poke may or may not take a Float32Array: tested once
function testBuffer(b) {
    for (plainArrays = 0; plainArrays < 2; plainArrays++) {
        try { pokeAll(b, 1, 0, new Float32Array([.25, -.5, .75])); const r = b.peek(1, 0, 3); if (r && Math.abs(r[0] - .25) + Math.abs(r[1] + .5) + Math.abs(r[2] - .75) < 1e-6) { say("PASS writing a buffer from the script (" + (plainArrays ? "plain" : "typed") + " arrays), " + b.framecount() + " samples, " + b.channelcount() + " channels"); return true; } } catch (e) { say("  buffer writing, try " + plainArrays + ": " + e); }
    }
    say("FAIL writing a buffer from the script"); return false;
}
function pokeAll(b, ch, at, a) { b.poke(ch, at, plainArrays ? Array.from(a) : a); }

const across = m => typeof m.dim === "number" ? m.dim : m.dim[0];   // Max gives the size of a one-dimensional matrix as a plain number
let sr = 48000, dsp = 0, cpu = [], cpuRaw = "";
function gotCpu(a) { const v = a.filter(x => typeof x === "number").pop(); if (v !== undefined) { cpu.push(v); cpuRaw = a.join(" "); } }

// PLAN rows: { name, secs, start(), each(t) }. Waits for audio, then runs the rows in order.
let at = -1, t0 = 0, state = "wait", frames = 0, last = 0, gaps = [];
function run() { if (state === "go") finish(false); at = -1; state = "wait"; lines.length = 0; shown = 0; }
function finish(whole) { state = "done"; stopAll(); say(whole ? "ALL DONE: you can close the patch" : "stopped early"); }
function bang() {
    const n = now(), gap = last ? n - last : 0; last = n; frames++;
    if (frames % 30 === 0) outlet(ASK, "bang");
    if (state === "go" && !dsp) { finish(false); status("Audio was turned off. Press run to start again."); return; }
    if (state === "wait") { status(dsp ? "starting" : "Turn audio on (the speaker button). Volume starts low."); if (!dsp || frames < 60) return; state = "go"; if (!begin()) { finish(false); return; } next(n); }
    if (state !== "go") return;
    gaps.push(gap); const t = (n - t0) / 1000, p = PLAN[at];
    if (t >= p.secs) { report(p); if (at + 1 >= PLAN.length) { finish(true); return; } next(n); return; }
    if (p.each) p.each(t);
    if (at === 0 && t > 5 && !arrived()) { say("FAIL nothing is reaching the script: " + WANTS); finish(false); return; }
    frame(t, gap, p);
}
function next(n) { at++; t0 = n; gaps = []; cpu = []; status((at + 1) + " of " + PLAN.length + ": " + PLAN[at].name); clearStats(); PLAN[at].start(); }
const frameText = () => "frame gap median " + pick(gaps, .5) + ", 99% " + pick(gaps, .99) + ", longest " + pick(gaps, 1) + " ms";
const cpuText = () => "audio load " + (cpu.length ? (cpu.slice(1).reduce((a, b) => a + b, 0) / Math.max(1, cpu.length - 1)).toFixed(1) + " (highest " + pick(cpu, 1) + ")" : "not reported");
