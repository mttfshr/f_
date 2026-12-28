// The recording patch's timeline, after .specify/max_probes/sound_side.js (report, timeline, DSP and load).
// Out: 0 param and bang to the picture, 1 to the player gen~, 2 to sfrecord~, 3 to the ring, 5 ask dsp and load, 6 report
const RESULT = "stylus_result.txt", ASK = 5, REPORT = 6; outlets = 7;
const NOTE = 98, LEVEL = 0.25;
let clock = 0, frozen = false, strips = 0, lastFade = 0, peak = 0;
const clearStats = () => { strips = 0; peak = 0; };
const set = (k, v) => outlet(1, k, v);
function begin() {
    set("hz", NOTE); set("level", LEVEL); set("bypass_gate", 0);
    outlet(3, "param", "fw", 1280); outlet(3, "param", "fh", 720);
    say("sample rate " + sr);
    return true;
}
function stopAll() { outlet(2, 0); set("level", 0); frozen = false; }
function record(name, hold) {
    return () => {
        frozen = hold;
        outlet(2, "samptype", "float32"); outlet(2, "open", folder() + name, "wave"); outlet(2, 1);
    };
}
const PLAN = [
    { name: "warming up", secs: 8, start: () => { frozen = false; } },
    { name: "picture moving, recorded", secs: 10, start: record("stylus_moving.wav", false) },
    { name: "picture still, recorded", secs: 6, start: () => { outlet(2, 0); record("stylus_frozen.wav", true)(); } },
];
const CHECK = 0, WANTS = "no waves are reaching the player: see the Max window", arrived = () => strips > 10;
function frame(t, gap, p) {
    if (!frozen) clock += Math.min(gap, 250) / 1000;
    outlet(0, "param", "clock", clock); outlet(0, "bang");
}
function report(p) {
    const b = new Buffer("f_stylus_wave");
    say(p.name + ": " + strips + " waves in " + p.secs + " s, fade " + lastFade.toFixed(1) + " ms, buffer " + b.framecount() + " x " + b.channelcount() + ", player's peak " + peak.toFixed(3));
    say("     " + frameText() + ", " + cpuText());
}
function anything(...a) {
    const w = messagename;
    if (w === "wrote") { if (a[0] === "slot") strips++; else if (a[0] === "fade_ms") lastFade = a[1]; }
    else if (w === "peak") peak = Math.max(peak, a[0]); else if (w === "dsp") dsp = a[0]; else if (w === "sr") sr = a[0]; else if (w === "cpu") gotCpu(a);
}
