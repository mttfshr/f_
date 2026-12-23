// Strip of brightness -> ten clean waves of 2048 points, each cut an octave lower. Left and right go through one transform as its two halves.
const PTS = 1024, LONG = 2048, VERS = 10;
function makeFFT(n) {
    const c = new Float64Array(n / 2), s = new Float64Array(n / 2), rev = new Uint32Array(n), bits = Math.log2(n);
    for (let i = 0; i < n / 2; i++) { c[i] = Math.cos(2 * Math.PI * i / n); s[i] = Math.sin(2 * Math.PI * i / n); }
    for (let i = 0; i < n; i++) { let r = 0; for (let b = 0; b < bits; b++) r |= ((i >> b) & 1) << (bits - 1 - b); rev[i] = r; }
    return { n, c, s, rev };
}
function shuffle(F, re, im) { for (let i = 0; i < F.n; i++) { const j = F.rev[i]; if (j > i) { let t = re[i]; re[i] = re[j]; re[j] = t; t = im[i]; im[i] = im[j]; im[j] = t; } } }
function pass(F, re, im, a, half, jump, sign) {
    const c = F.c, s = F.s;
    for (let k = 0, w = 0; k < half; k++, w += jump) { const i = a + k, j = i + half, wr = c[w], wi = sign * s[w], x = re[j] * wr - im[j] * wi, y = re[j] * wi + im[j] * wr; re[j] = re[i] - x; im[j] = im[i] - y; re[i] += x; im[i] += y; }
}
function fft(F, re, im, sign) { shuffle(F, re, im); for (let half = 1; half < F.n; half *= 2) for (let a = 0; a < F.n; a += 2 * half) pass(F, re, im, a, half, F.n / 2 / half, sign); }
const F1 = makeFFT(PTS), F2 = makeFFT(LONG), ar = new Float64Array(PTS), ai = new Float64Array(PTS), br = new Float64Array(LONG), bi = new Float64Array(LONG);
function keep(top) { br.fill(0); bi.fill(0); for (let k = 1; k <= top; k++) { br[k] = ar[k]; bi[k] = ai[k]; br[LONG - k] = ar[PTS - k]; bi[LONG - k] = ai[PTS - k]; } }
function lay(v, L, R) { const o = v * LONG, g = 2 / PTS; for (let i = 0; i < LONG; i++) { L[o + i] = br[i] * g; R[o + i] = bi[i] * g; } }
function makeWaves(left, right, L, R) { ar.set(left); ai.set(right); fft(F1, ar, ai, -1); for (let v = 0; v < VERS; v++) { keep(Math.min(PTS / 2 - 1, PTS / 2 >> v)); fft(F2, br, bi, 1); lay(v, L, R); } }
