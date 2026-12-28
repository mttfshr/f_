// f_stylus.js: turns the strip read from the picture (1024 x 2 float32: a circle for left, a circle for right) into
// waves for the gen~ player. Runs in v8. Load with the name of this copy's buffer~: v8 f_stylus.js <name>.
// In:  jit_matrix <name> (the strip, planes A R G B: R brightness, B which row), bypass <0|1>, refresh
// Out: 0 to the player gen~ ("fade_ms f", then "slot n"), 1 to the buffer~ ("sizeinsamps n 2"),
//      2 to the panel's display ("left ...", "right ...": the newest wave, thinned, ten times a second)
//
// Each strip becomes ten versions of one cycle, each keeping half the harmonics of the one before, so the player can
// pick the one that does not alias at its pitch. Version v keeps 512 >> v harmonics (version 0: 511) in 16 points
// per harmonic, never under 512: the player's four-point reading is then clean. The average is dropped.
// SLOTS waves are kept. A slot is written only when the player can no longer be reading it.
autowatch = 1;
inlets = 1;
outlets = 3;

const PTS = 1024, VERS = 10, SLOTS = 16;
const FADE_MIN = 8, FADE_MAX = 100, FADE_FIRST = 17, FADE_FOLLOW = 0.1;   // ms; how fast the fade follows the gaps
const DRAWN = 128, DRAW_EVERY = 100;                                      // points the panel draws; ms between
const MARGIN = 12;                                                       // ms of slack on top of two fades
const LEN = [], OFF = [];
let TOTAL = 0;
for (let v = 0; v < VERS; v++) { LEN[v] = Math.max(8192 >> v, 512); OFF[v] = TOTAL; TOTAL += LEN[v]; }
const SIZE = SLOTS * TOTAL;                             // the buffer~, per channel

// ---- transform ----
function makeFFT(n) {
    const c = new Float64Array(n / 2), s = new Float64Array(n / 2), rev = new Uint32Array(n), bits = Math.round(Math.log2(n));
    for (let i = 0; i < n / 2; i++) { c[i] = Math.cos(2 * Math.PI * i / n); s[i] = Math.sin(2 * Math.PI * i / n); }
    for (let i = 0; i < n; i++) { let r = 0; for (let b = 0; b < bits; b++) r |= ((i >> b) & 1) << (bits - 1 - b); rev[i] = r; }
    return { n: n, c: c, s: s, rev: rev, re: new Float64Array(n), im: new Float64Array(n) };
}
function shuffle(F, re, im) {
    const rev = F.rev, n = F.n;
    for (let i = 0; i < n; i++) {
        const j = rev[i];
        if (j > i) { let t = re[i]; re[i] = re[j]; re[j] = t; t = im[i]; im[i] = im[j]; im[j] = t; }
    }
}
function butterflies(F, re, im, a, half, jump, sign) {
    const c = F.c, s = F.s;
    for (let k = 0, w = 0; k < half; k++, w += jump) {
        const i = a + k, j = i + half, wr = c[w], wi = sign * s[w];
        const x = re[j] * wr - im[j] * wi, y = re[j] * wi + im[j] * wr;
        re[j] = re[i] - x; im[j] = im[i] - y; re[i] += x; im[i] += y;
    }
}
function fft(F, re, im, sign) {
    const n = F.n;
    shuffle(F, re, im);
    for (let half = 1; half < n; half *= 2)
        for (let a = 0; a < n; a += 2 * half) butterflies(F, re, im, a, half, n / 2 / half, sign);
}

// ---- waves ----
const SPEC = makeFFT(PTS), PLANS = {};
for (let v = 0; v < VERS; v++) if (!PLANS[LEN[v]]) PLANS[LEN[v]] = makeFFT(LEN[v]);
const waveL = new Float32Array(TOTAL), waveR = new Float32Array(TOTAL);

// Left and right go through the transforms together, as the real and imaginary halves of one signal.
function keep(F, top) {
    const re = F.re, im = F.im, ar = SPEC.re, ai = SPEC.im, n = F.n, pts = PTS;
    re.fill(0); im.fill(0);
    for (let k = 1; k <= top; k++) { re[k] = ar[k]; im[k] = ai[k]; re[n - k] = ar[pts - k]; im[n - k] = ai[pts - k]; }
}
// Gain 2: a full-contrast sine round the circle comes out at full scale.
function lay(F, at, L, R) {
    const re = F.re, im = F.im, n = F.n, g = 2 / PTS;
    for (let i = 0; i < n; i++) { L[at + i] = re[i] * g; R[at + i] = im[i] * g; }
}
function version(v) {
    const F = PLANS[LEN[v]];
    keep(F, Math.min(PTS / 2 - 1, (PTS / 2) >> v));
    fft(F, F.re, F.im, 1);
    lay(F, OFF[v], waveL, waveR);
}
function makeWaves(left, right) {
    SPEC.re.set(left); SPEC.im.set(right);
    fft(SPEC, SPEC.re, SPEC.im, -1);
    for (let v = 0; v < VERS; v++) version(v);
}

// ---- the strip ----
const raw = new Float32Array(PTS * 2 * 4), left = new Float64Array(PTS), right = new Float64Array(PTS);
function channel(out, from) { const m = raw; for (let i = 0; i < out.length; i++) out[i] = m[from + i * 4 + 1]; }
function unpack() {                                     // plane B says which row of the picture came first
    const flipped = raw[3] > 0.5 ? 1 : 0, row = PTS * 4;
    channel(left, flipped * row);
    channel(right, (1 - flipped) * row);
}

// ---- slots and fade ----
const NAME = jsarguments.length > 1 ? String(jsarguments[1]) : "f_stylus_wave";
const freedAt = [];                                     // when each slot stopped being the newest, and the fade then
const heldFade = [];
let drawnAt = -DRAW_EVERY;
let buf = null, slot = 0, fade = FADE_FIRST, lastStrip = 0, bypassed = false;

function ready() {
    if (!buf) buf = new Buffer(NAME);
    if (buf.framecount() === SIZE && buf.channelcount() === 2) return true;
    outlet(1, "sizeinsamps", SIZE, 2);
    return false;
}
function follow(now) {
    if (lastStrip) {
        const gap = Math.min(FADE_MAX, now - lastStrip);
        fade += FADE_FOLLOW * (gap - fade);
        fade = Math.max(FADE_MIN, Math.min(FADE_MAX, fade));
    }
    lastStrip = now;
}
// The player may hold a slot until two fades after it stopped being the newest.
function free(s, now) {
    return freedAt[s] === undefined || now - freedAt[s] >= 2 * Math.max(heldFade[s], fade) + MARGIN;
}
function thinned(wave) {                                // version 0, which starts the slot
    const out = [], step = LEN[0] / DRAWN;
    for (let i = 0; i < DRAWN; i++) out.push(wave[i * step]);
    return out;
}
function draw(now) {
    if (now - drawnAt < DRAW_EVERY) return;
    drawnAt = now;
    outlet(2, "left", ...thinned(waveL));
    outlet(2, "right", ...thinned(waveR));
}
function publish(now) {
    const next = (slot + 1) % SLOTS;
    if (!free(next, now)) return;                       // the next strip will do
    makeWaves(left, right);
    buf.poke(1, next * TOTAL, waveL);
    buf.poke(2, next * TOTAL, waveR);
    freedAt[slot] = now; heldFade[slot] = fade;
    slot = next;
    outlet(0, "fade_ms", fade);
    outlet(0, "slot", slot);
    draw(now);
}

function jit_matrix(name) {
    if (bypassed) return;
    const m = new JitterMatrix(name);
    if (m.planecount !== 4 || m.type !== "float32" || m.dim[0] !== PTS || m.dim[1] !== 2) return;
    if (!ready()) return;
    m.copymatrixtoarray(raw);
    unpack();
    const now = Date.now();
    follow(now);
    publish(now);
}
function bypass(v) { bypassed = !!v; if (bypassed) lastStrip = 0; }
function refresh() {
    if (!ready()) return;
    outlet(0, "fade_ms", fade);
    outlet(0, "slot", slot);
}
function loadbang() { outlet(1, "sizeinsamps", SIZE, 2); }
