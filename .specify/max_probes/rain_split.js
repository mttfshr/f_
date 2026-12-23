// The same as rain_step.js with each loop body in its own function (made from it by hand edits; check_fix.js compares them).
// step() of ideas/rain_glass_spike.py, line for line (float64, same order), for timing in Max. Checked against the Python by check_rain.py.
// D: 12 numbers a drop. Returns the new count. land: x, y, radius, seed per new drop.
function makeRain(cap, glass, GW, GH, old) {           // old: take over this one's drops and wetness
    const Math = globalThis.Math, WX = 16 / 9, DT = 1 / 60, RC = 0.024, X = 0, Y = 1, VX = 2, VY = 3, VOL = 4, FEED = 5, E1 = 6, E2 = 7, SEED = 8, RUN = 9, DIST = 10, AGE = 11;
    const D = old ? old.D : new Float64Array(cap * 12), wet = old ? old.wet : new Float64Array(GW * GH), R = new Float64Array(cap), al = new Uint8Array(cap), nxt = new Int32Array(cap), cx = new Int32Array(cap), cy = new Int32Array(cap);
    let head = new Int32Array(1024);
    const cell = (x, y) => { let a = Math.trunc(y * GH), b = Math.trunc(x / WX * GW); a = a < 0 ? 0 : a > GH - 1 ? GH - 1 : a; b = b < 0 ? 0 : b > GW - 1 ? GW - 1 : b; return a * GW + b; };
    const rnd = d => { D[d + SEED] = (D[d + SEED] * 997.13 + 0.61803) % 1; return D[d + SEED]; };
    let m = 0, mist = 0, dry = 0, ux = 0, uy = 0, ga = 0, nx = 0, ny = 0, cs = 0, c = 0;
    function begin(land, count) {
        for (let k = 0; k < count && m < cap; k++) { const d = m++ * 12; D.fill(0, d, d + 12); D[d + X] = land[k * 4]; D[d + Y] = land[k * 4 + 1]; D[d + VOL] = land[k * 4 + 2] ** 3; D[d + SEED] = land[k * 4 + 3]; }
    }
    function fade() { for (let i = 0; i < wet.length; i++) wet[i] *= 1 - DT / 4; }
    function one(i) {
            const d = i * 12; let r = Math.pow(D[d + VOL], 1 / 3), g = mist * r * r * DT; D[d + VOL] += g;
            g = D[d + FEED] * Math.min(1, DT / 0.35); D[d + FEED] -= g; D[d + VOL] += g;
            g = Math.min(dry * r * DT, D[d + VOL]); D[d + VOL] -= g; r = Math.pow(D[d + VOL], 1 / 3); D[d + AGE] += DT;
            const c0 = cell(D[d + X], D[d + Y]), th = (1 + 0.25 * Math.sin(6.28 * D[d + SEED]) * (D[d + RUN] === 0 ? 1 : 0) + 0.18 * glass[c0]) * (1 - 0.35 * Math.min(wet[c0], 1)), q = (r / RC) ** 2 * ga / Math.max(th, 0.1);
            if (D[d + RUN] === 0 && q > 1 && D[d + AGE] > 0.2) { D[d + RUN] = 1; D[d + DIST] = 0; } else if (D[d + RUN] === 1 && q < 0.45) D[d + RUN] = 0;
            const run = D[d + RUN] === 1, v = run ? 0.9 * Math.min(q - 0.3, 1.6) : 0, k = Math.min(1, DT * (run ? 5 : 12)); let tx = v * ux, ty = v * uy;
            if (run) {
                const px = -uy, py = ux, a = cell(D[d + X] + 1.5 * r * ux + 0.03 * px, D[d + Y] + 1.5 * r * uy + 0.03 * py), b = cell(D[d + X] + 1.5 * r * ux - 0.03 * px, D[d + Y] + 1.5 * r * uy - 0.03 * py);
                const s = v * Math.min(Math.max(0.5 * (wet[a] - wet[b]) - 0.35 * (glass[a] - glass[b]), -0.6), 0.6); tx += s * px; ty += s * py;
            }
            D[d + VX] += (tx - D[d + VX]) * k; D[d + VY] += (ty - D[d + VY]) * k; let sp = Math.sqrt(D[d + VX] * D[d + VX] + D[d + VY] * D[d + VY]);
            if (sp < 0.002) { D[d + VX] = D[d + VY] = 0; sp = 0; }
            D[d + X] += D[d + VX] * DT; D[d + Y] += D[d + VY] * DT;
            if (run) wet[c0] = Math.min(wet[c0] + 8 * DT, 1);
            let s, c, z, tau; if (sp > 0.05) { s = Math.min(0.55, 0.7 * sp); c = D[d + VX] / sp; z = D[d + VY] / sp; tau = 0.1; } else { s = 0.1 * Math.min((r / RC) ** 2, 1.5); c = ux; z = uy; tau = 3; }
            D[d + E1] += (s * (c * c - z * z) - D[d + E1]) * Math.min(1, DT / tau); D[d + E2] += (s * 2 * c * z - D[d + E2]) * Math.min(1, DT / tau);
            if (run && sp > 0.05) {
                D[d + DIST] -= sp * DT;
                if (D[d + DIST] <= 0 && m < cap) {
                    const rb = r * (0.16 + 0.2 * rnd(d)); D[d + DIST] = r * (1.1 + 1.8 * rnd(d)); const o = m * 12, vb = rb ** 3; D.fill(0, o, o + 12); D[d + VOL] -= vb; D[o + VOL] = 0.2 * vb; D[o + FEED] = 0.8 * vb; const j = (rnd(d) - 0.5) * 0.5 * r;
                    D[o + X] = D[d + X] - D[d + VX] / sp * 1.35 * (r + rb) - j * D[d + VY] / sp; D[o + Y] = D[d + Y] - D[d + VY] / sp * 1.35 * (r + rb) + j * D[d + VX] / sp; D[o + SEED] = rnd(d); m++;
                }
            }
    }
    function sizes() { let big = 0; for (let i = 0; i < m; i++) { R[i] = Math.pow(D[i * 12 + VOL], 1 / 3); if (R[i] > big) big = R[i]; al[i] = 1; }
        cs = Math.max(2 * big, 0.02); nx = Math.trunc((WX + 0.2) / cs) + 3; ny = Math.trunc(1.2 / cs) + 3; if (head.length < nx * ny) head = new Int32Array(nx * ny); head.fill(-1);
    }
    function sort() { for (let i = 0; i < m; i++) { cx[i] = Math.min(Math.max(Math.trunc((D[i * 12] + 0.1) / cs) + 1, 0), nx - 1); cy[i] = Math.min(Math.max(Math.trunc((D[i * 12 + 1] + 0.1) / cs) + 1, 0), ny - 1); const h = cy[i] * nx + cx[i]; nxt[i] = head[h]; head[h] = i; }
    }
    function touch(i) { for (let jy = Math.max(cy[i] - 1, 0); jy < Math.min(cy[i] + 2, ny); jy++) for (let jx = Math.max(cx[i] - 1, 0); jx < Math.min(cx[i] + 2, nx); jx++) for (let j = head[jy * nx + jx]; j >= 0; j = nxt[j]) meet(i, j);
    }
    function meet(i, j) {
            if (j <= i || !al[i] || !al[j]) return;
            const dx = D[j * 12] - D[i * 12], dy = D[j * 12 + 1] - D[i * 12 + 1], s = 0.95 * (R[i] + R[j]), q2 = dx * dx + dy * dy; if (q2 >= s * s) return;
            const one = D[i * 12 + VOL] >= D[j * 12 + VOL], ia = one ? i : j, ib = one ? j : i, a = ia * 12, b = ib * 12, va = D[a + VOL], vb = D[b + VOL], f = vb / (va + vb);
            if (q2 > 1e-12) { const e = 0.5 * (R[ib] / R[ia]) ** 2, q1 = 1 / q2; D[a + E1] = (1 - f) * D[a + E1] + f * D[b + E1] + e * (dx * dx - dy * dy) * q1; D[a + E2] = (1 - f) * D[a + E2] + f * D[b + E2] + e * 2 * dx * dy * q1; const l = Math.sqrt(D[a + E1] ** 2 + D[a + E2] ** 2), z = Math.min(1, 0.6 / Math.max(l, 1e-9)); D[a + E1] *= z; D[a + E2] *= z; }
            for (let c = 0; c < 4; c++) D[a + c] = (1 - f) * D[a + c] + f * D[b + c];
            D[a + VOL] = va + vb; D[a + FEED] += D[b + FEED]; D[a + RUN] = Math.max(D[a + RUN], D[b + RUN]); D[a + AGE] = Math.max(D[a + AGE], D[b + AGE]); R[ia] = Math.pow(D[a + VOL], 1 / 3); al[ib] = 0;
    }
    function keep(i) {
        if (!al[i]) return; const d = i * 12, r = R[i]; if (D[d + Y] - r > 1 || D[d + Y] + r < -0.02 || D[d + X] - r > WX || D[d + X] + r < 0 || (D[d + VOL] < 1e-9 && D[d + FEED] < 1e-9)) return; if (c !== i) D.copyWithin(c * 12, d, d + 12); c++;
    }
    function step(m0, land, count, mist0, dry0, gx, gy) {
        m = m0; mist = mist0; dry = dry0; begin(land, count); ga = Math.sqrt(gx * gx + gy * gy) + 1e-9; ux = gx / ga; uy = gy / ga; fade();
        const n0 = m; for (let i = 0; i < n0; i++) one(i);
        sizes(); sort(); for (let i = 0; i < m; i++) touch(i);
        c = 0; for (let i = 0; i < m; i++) keep(i);
        return c;
    }
    return { D, wet, step };
}
if (typeof module !== "undefined") module.exports = { makeRain };
