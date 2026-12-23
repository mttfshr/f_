// Meshes and their exact answers. No Max calls. W x H = the capture; meshes in -1..1, y up; pictures y down.
const W = 1280, H = 720, FAN = 12, VERTS = 12 + 2 * FAN * 3, KMAX = 9;       // KMAX: the largest radius + 1 the depth range is set for

// S: x0 y0 x1 y1 radius brightness per segment, pixels. Color: R = (round(8 r) + (x0/W + .25)/1.5)/256, G = (round(200 b) + (y0/H + .25)/1.5)/256, B, A = the other end.
// Depth = distance inside the line's own outline, on one scale for all, so the thicker line wins inside its own body (f_branch P-5).
function buildSegs(S, n, V, C) {
    const Math = globalThis.Math, sx = 2 / 1280, sy = 2 / 720, fan = FAN, verts = VERTS, cosn = [], sinn = [], wide = 1 / Math.cos(Math.PI / (2 * FAN)), k0 = 0.9 / (KMAX * wide);
    for (let k = 0; k <= fan; k++) { cosn.push(Math.cos(Math.PI * k / fan)); sinn.push(Math.sin(Math.PI * k / fan)); }
    let p = 0, q = 0;
    for (let i = 0; i < n; i++) {
        const o = i * 6, ax = S[o], ay = S[o + 1], bx = S[o + 2], by = S[o + 3], r = S[o + 4], RR = r + 1, Q = RR * wide, za = k0 * Q, edge = k0 * (Q - RR);
        let ux = bx - ax, uy = by - ay; const L = Math.sqrt(ux * ux + uy * uy);
        if (L > 1e-6) { ux /= L; uy /= L; } else { ux = 1; uy = 0; }
        const nx = -uy, ny = ux, a0 = ax * sx - 1, a1 = 1 - ay * sy, b0 = bx * sx - 1, b1 = 1 - by * sy;
        for (let side = -1; side <= 1; side += 2) {
            const ox = nx * RR * side, oy = ny * RR * side, c0 = (ax + ox) * sx - 1, c1 = 1 - (ay + oy) * sy, d0 = (bx + ox) * sx - 1, d1 = 1 - (by + oy) * sy;
            V[p++] = a0; V[p++] = a1; V[p++] = za; V[p++] = b0; V[p++] = b1; V[p++] = za; V[p++] = c0; V[p++] = c1; V[p++] = edge;
            V[p++] = c0; V[p++] = c1; V[p++] = edge; V[p++] = b0; V[p++] = b1; V[p++] = za; V[p++] = d0; V[p++] = d1; V[p++] = edge;
        }
        for (let e = 0; e < 2; e++) {
            const x = e ? bx : ax, y = e ? by : ay, s = e ? Q : -Q;
            for (let k = 0; k < fan; k++) {
                V[p++] = x * sx - 1; V[p++] = 1 - y * sy; V[p++] = za;
                for (let j = k; j < k + 2; j++) { V[p++] = (x + nx * Q * cosn[j] + ux * s * sinn[j]) * sx - 1; V[p++] = 1 - (y + ny * Q * cosn[j] + uy * s * sinn[j]) * sy; V[p++] = 0; }
            }
        }
        const c0 = (Math.round(r * 8) + (ax / 1280 + 0.25) / 1.5) / 256, c1 = (Math.round(S[o + 5] * 200) + (ay / 720 + 0.25) / 1.5) / 256, c2 = (bx / 1280 + 0.25) / 1.5, c3 = (by / 720 + 0.25) / 1.5;
        for (let k = 0; k < verts; k++) { C[q++] = c0; C[q++] = c1; C[q++] = c2; C[q++] = c3; }
    }
}

function randomizer(seed) { let s = seed >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }

// n segments as a tree has them: short, joined end to end, thinner and dimmer outward. Radii and brightnesses are ones the color can carry.
function treeSegs(n, seed) {
    const rnd = randomizer(seed), S = new Float64Array(n * 6), len = n > 2000 ? 11 : 16;
    for (let i = 0; i < n; i++) {
        const o = i * 6, p = i < 8 ? -1 : Math.floor(i * (0.3 + 0.7 * rnd())) * 6; let a, x, y;
        if (p < 0) { x = 100 + i * 150; y = 700; a = -Math.PI / 2; } else { x = S[p + 2]; y = S[p + 3]; a = Math.atan2(S[p + 3] - S[p + 1], S[p + 2] - S[p]) + (rnd() - 0.5) * 1.8; }
        S[o] = x; S[o + 1] = y; S[o + 2] = Math.max(5, Math.min(1275, x + len * Math.cos(a))); S[o + 3] = Math.max(5, Math.min(715, y + len * Math.sin(a)));
        S[o + 4] = Math.round(8 * (0.5 + 6 * Math.pow(1 - i / n, 6) + 0.5 * rnd())) / 8; S[o + 5] = Math.round(200 * (0.45 + 0.55 * rnd())) / 200;
    }
    return S;
}
const cover = d => d > 0.5 ? 0 : d < -0.5 ? 1 : 0.5 - d;
function judgeSegs(cap, S, n) {
    const best = new Float32Array(W * H).fill(-1e9), who = new Int32Array(W * H).fill(-1), near2 = new Float32Array(W * H).fill(-1e9);
    const inside = (x, y, i) => { const o = i * 6, ax = S[o], ay = S[o + 1], dx = S[o + 2] - ax, dy = S[o + 3] - ay, t = Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / Math.max(dx * dx + dy * dy, 1e-9))), ex = x - ax - t * dx, ey = y - ay - t * dy; return S[o + 4] - Math.sqrt(ex * ex + ey * ey); };
    for (let i = 0; i < n; i++) {
        const o = i * 6, r = S[o + 4] + 1.5, x1 = Math.min(W, Math.max(S[o], S[o + 2]) + r), y1 = Math.min(H, Math.max(S[o + 1], S[o + 3]) + r);
        for (let y = Math.max(0, Math.floor(Math.min(S[o + 1], S[o + 3]) - r)); y < y1; y++) for (let x = Math.max(0, Math.floor(Math.min(S[o], S[o + 2]) - r)); x < x1; x++) {
            const q = inside(x + 0.5, y + 0.5, i), k = y * W + x; if (q > best[k]) { near2[k] = best[k]; best[k] = q; who[k] = i; } else if (q > near2[k]) near2[k] = q;
        }
    }
    const key = (a, b, c, d) => a + "," + b + "," + c + "," + d, F = Math.fround, codes = new Map();
    for (let i = 0; i < n; i++) { const o = i * 6; codes.set(key(F((Math.round(S[o + 4] * 8) + (S[o] / W + 0.25) / 1.5) / 256), F((Math.round(S[o + 5] * 200) + (S[o + 1] / H + 0.25) / 1.5) / 256), F((S[o + 2] / W + 0.25) / 1.5), F((S[o + 3] / H + 0.25) / 1.5)), i); }
    const o = { flip: 0, line: 0, lit: 0, exact: 0, off: 0, worst: 0, bright: 0 }, hits = [0, 0];
    for (let y = 0; y < H; y += 3) for (let x = 0; x < W; x += 3) if (best[y * W + x] > 0) for (let f = 0; f < 2; f++) if (cap[((f ? H - 1 - y : y) * W + x) * 4 + 1]) hits[f]++;
    o.flip = hits[1] > hits[0] ? 1 : 0;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
        const k = y * W + x, c = ((o.flip ? H - 1 - y : y) * W + x) * 4, t = cover(-best[k]); let v = 0, i = -1;
        if (cap[c + 1] || cap[c + 2] || cap[c + 3] || cap[c]) { o.lit++; i = codes.get(key(cap[c + 1], cap[c + 2], cap[c + 3], cap[c])); if (i !== undefined) { o.exact++; v = cover(-inside(x + 0.5, y + 0.5, i)); } else i = -1; }
        if (t > 0) { o.line++; if (i >= 0 && best[k] - near2[k] > 0.1 && Math.abs(S[i * 6 + 5] - S[who[k] * 6 + 5]) > 1e-6) o.bright++; }
        const e = Math.abs(v - t); if (e > o.worst) o.worst = e; if (e > 0.1) o.off++;
    }
    return o;
}

// A closed line that folds many times; it may cross itself, which the even-odd rule allows.
function loop(n) { const P = new Float64Array(n * 2); for (let i = 0; i < n; i++) { const t = 2 * Math.PI * i / n, q = 210 + 90 * Math.sin(9 * t) + 35 * Math.sin(31 * t); P[i * 2] = 640 + 1.7 * q * Math.cos(t + 0.35 * Math.sin(13 * t)); P[i * 2 + 1] = 360 + q * Math.sin(t + 0.35 * Math.sin(13 * t)); } return P; }
function buildFan(P, n, V, C) {
    let p = 0, q = 0;
    for (let i = 0; i < n; i++) {
        const j = (i + 1) % n, ax = P[i * 2], ay = P[i * 2 + 1], bx = P[j * 2], by = P[j * 2 + 1], s = (ax - 640) * (by - 360) - (ay - 360) * (bx - 640) > 0 ? 1 : 0;
        V[p++] = 0; V[p++] = 0; V[p++] = 0; V[p++] = ax / 640 - 1; V[p++] = 1 - ay / 360; V[p++] = 0; V[p++] = bx / 640 - 1; V[p++] = 1 - by / 360; V[p++] = 0;
        for (let k = 0; k < 3; k++) { C[q++] = s; C[q++] = 1 - s; C[q++] = 0; C[q++] = 1; }
    }
}
function judgeFan(cap, P, n) {
    const m = new Uint8Array(W * H), near = new Uint8Array(W * H), rows = [];
    for (let y = 0; y < H; y++) rows.push([]);
    for (let i = 0; i < n; i++) {
        const j = (i + 1) % n, ax = P[i * 2], ay = P[i * 2 + 1], bx = P[j * 2], by = P[j * 2 + 1], dx = bx - ax, dy = by - ay, L = dx * dx + dy * dy || 1e-12;
        if (dy) for (let y = Math.max(0, Math.ceil(Math.min(ay, by) - 0.5)); y < H && y + 0.5 < Math.max(ay, by); y++) rows[y].push(ax + (y + 0.5 - ay) / dy * dx);
        for (let y = Math.max(0, Math.floor(Math.min(ay, by) - 2)); y < Math.min(H, Math.max(ay, by) + 2); y++) for (let x = Math.max(0, Math.floor(Math.min(ax, bx) - 2)); x < Math.min(W, Math.max(ax, bx) + 2); x++) {
            const t = Math.max(0, Math.min(1, ((x + 0.5 - ax) * dx + (y + 0.5 - ay) * dy) / L)), ex = x + 0.5 - ax - t * dx, ey = y + 0.5 - ay - t * dy; if (ex * ex + ey * ey <= 1) near[y * W + x] = 1;
        }
    }
    let inside = 0; for (let y = 0; y < H; y++) { const r = rows[y].sort((a, b) => a - b); for (let k = 0; k + 1 < r.length; k += 2) for (let x = Math.max(0, Math.ceil(r[k] - 0.5)); x < W && x + 0.5 < r[k + 1]; x++) { m[y * W + x] = 1; inside++; } }
    const o = { flip: 0, inside, wrong: 0, wrongNear: 0, gray: 0, most: 0, near: 0 }, bad = [0, 0];
    const read = (x, y, f) => { const c = ((f ? H - 1 - y : y) * W + x) * 4; return cap[c + 1] + cap[c + 2]; };
    for (let f = 0; f < 2; f++) for (let y = 0; y < H; y += 3) for (let x = 0; x < W; x += 3) if (!near[y * W + x] && (Math.round(read(x, y, f)) & 1) !== m[y * W + x]) bad[f]++;
    o.flip = bad[1] < bad[0] ? 1 : 0;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
        const k = y * W + x, v = read(x, y, o.flip), g = Math.round(v); if (v > o.most) o.most = v; if (Math.abs(v - g) > 1e-4) o.gray++; o.near += near[k];
        if ((g & 1) !== m[k]) { if (near[k]) o.wrongNear++; else o.wrong++; }
    }
    return o;
}

// Bumps: a pear-shaped patch per drop, in STRIPS slices, each split along the middle, so the flat triangles follow the pear. Texture coordinates run -1..1 over the bump.
const STRIPS = 8, BVERT = STRIPS * 12;
// D: x y (heights, x to 16/9), radius, stretch e1 e2, sag. T: two texture numbers a corner. C: 1, radius
function buildBumps(D, n, V, T, C) {
    const Math = globalThis.Math, ns = STRIPS; let p = 0, t = 0, q = 0;
    for (let i = 0; i < n; i++) {
        const o = i * 6, r = D[o + 2], l = Math.sqrt(D[o + 3] * D[o + 3] + D[o + 4] * D[o + 4]), e = Math.exp(l), an = 0.5 * Math.atan2(D[o + 4], D[o + 3]), c = Math.cos(an), s = Math.sin(an), w = 1.49 * r, sag = D[o + 5];
        const put = (u, v) => { const dx = u * e, dy = v * Math.max(1 + 1.5 * sag * u, 0.3) / e; V[p++] = (D[o] + w * (c * dx - s * dy)) * 1.125 - 1; V[p++] = 1 - 2 * (D[o + 1] + w * (s * dx + c * dy)); V[p++] = 0; T[t++] = 0.5 + 0.5 * u; T[t++] = 0.5 + 0.5 * v; };
        for (let k = 0; k < ns; k++) { const a = -1 + 2 * k / ns, b = -1 + 2 * (k + 1) / ns; for (let h = -1; h < 2; h += 2) { put(a, 0); put(b, 0); put(a, h); put(a, h); put(b, 0); put(b, h); } }
        for (let k = 0; k < ns * 12; k++) { C[q++] = 1; C[q++] = r; C[q++] = 0; C[q++] = 1; }
    }
}
function someBumps(n, seed, pear) { const rnd = randomizer(seed), D = new Float64Array(n * 6); for (let i = 0; i < n; i++) { const r = 0.005 + 0.025 * rnd() ** 3, l = 0.45 * rnd(), a = Math.PI / 2 + (rnd() - 0.5); D.set([rnd() * 16 / 9, rnd(), r, l * Math.cos(2 * a), l * Math.sin(2 * a), pear * 0.45 * rnd()], i * 6); } return D; }
// The sum the rain script makes (splat), not the triangles: so the error holds the slices, the texture's steps and the blending together
function judgeBumps(cap, D, n) {
    const S = new Float64Array(W * H), G = new Float64Array(W * H);
    for (let i = 0; i < n; i++) {
        const o = i * 6, r = D[o + 2], l = Math.sqrt(D[o + 3] ** 2 + D[o + 4] ** 2), e = Math.exp(l), an = 0.5 * Math.atan2(D[o + 4], D[o + 3]), c = Math.cos(an), s = Math.sin(an), w = 1.49 * r * H, cx = D[o] * H - 0.5, cy = D[o + 1] * H - 0.5, b = w * e * 1.7 + 1;
        for (let y = Math.max(0, Math.floor(cy - b)); y < Math.min(H, cy + b); y++) for (let x = Math.max(0, Math.floor(cx - b)); x < Math.min(W, cx + b); x++) { const dx = (x - cx) / w, dy = (y - cy) / w, u = (c * dx + s * dy) / e, v = (-s * dx + c * dy) * e / Math.max(1 + 1.5 * D[o + 5] * u, 0.3), k = u * u + v * v; if (k < 1) { const a = (1 - k) ** 2; S[y * W + x] += a; G[y * W + x] += a * r; } }
    }
    const o = { flip: 0, most: 0, worst: 0, worstG: 0, off: 0, wet: 0 }, sum = [0, 0];
    for (let f = 0; f < 2; f++) for (let y = 0; y < H; y += 3) for (let x = 0; x < W; x += 3) sum[f] += Math.abs(cap[((f ? H - 1 - y : y) * W + x) * 4 + 1] - S[y * W + x]);
    o.flip = sum[1] < sum[0] ? 1 : 0;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const k = y * W + x, c = ((o.flip ? H - 1 - y : y) * W + x) * 4, d = Math.abs(cap[c + 1] - S[k]); if (S[k] > 0) o.wet++; if (S[k] > o.most) o.most = S[k]; if (d > o.worst) o.worst = d; if (d > 0.02) o.off++; o.worstG = Math.max(o.worstG, Math.abs(cap[c + 2] - G[k]) / 0.03); }
    return o;
}

// Strokes: plain rectangles, each with one strength; the depth test must leave the strongest on top.
function someStrokes(n, seed) { const rnd = randomizer(seed), S = new Float64Array(n * 6); for (let i = 0; i < n; i++) { const a = rnd() * 6.283, x = 60 + rnd() * 1160, y = 60 + rnd() * 600, l = 10 + 40 * rnd(); S.set([x, y, x + l * Math.cos(a), y + l * Math.sin(a), 3 + 12 * rnd(), (1 + Math.floor(rnd() * 900)) / 1000], i * 6); } return S; }
function buildStrokes(S, n, V, C) {
    let p = 0, q = 0;
    for (let i = 0; i < n; i++) { const o = i * 6, ax = S[o], ay = S[o + 1], bx = S[o + 2], by = S[o + 3], L = Math.sqrt((bx - ax) ** 2 + (by - ay) ** 2), nx = -(by - ay) / L * S[o + 4], ny = (bx - ax) / L * S[o + 4], h = S[o + 5];
        for (const [x, y] of [[ax + nx, ay + ny], [bx + nx, by + ny], [ax - nx, ay - ny], [ax - nx, ay - ny], [bx + nx, by + ny], [bx - nx, by - ny]]) { V[p++] = x / 640 - 1; V[p++] = 1 - y / 360; V[p++] = h * 0.9; C[q++] = h; C[q++] = 0; C[q++] = 0; C[q++] = 1; } }
}
function judgeStrokes(cap, S, n) {
    const T = new Float32Array(W * H), rim = new Uint8Array(W * H);
    for (let i = 0; i < n; i++) { const o = i * 6, ax = S[o], ay = S[o + 1], dx = S[o + 2] - ax, dy = S[o + 3] - ay, L = Math.sqrt(dx * dx + dy * dy), w = S[o + 4], b = L + w + 2;
        for (let y = Math.max(0, Math.floor(ay - b)); y < Math.min(H, ay + b); y++) for (let x = Math.max(0, Math.floor(ax - b)); x < Math.min(W, ax + b); x++) { const u = ((x + 0.5 - ax) * dx + (y + 0.5 - ay) * dy) / L, v = Math.abs((x + 0.5 - ax) * dy - (y + 0.5 - ay) * dx) / L, z = Math.min(u, L - u, w - v), k = y * W + x; if (z > -0.02 && z < 0.02) rim[k] = 1; if (z > 0 && S[o + 5] > T[k]) T[k] = S[o + 5]; } }
    const o = { flip: 0, covered: 0, wrong: 0, worst: 0 }, sum = [0, 0];
    for (let f = 0; f < 2; f++) for (let y = 0; y < H; y += 3) for (let x = 0; x < W; x += 3) sum[f] += Math.abs(cap[((f ? H - 1 - y : y) * W + x) * 4 + 1] - T[y * W + x]);
    o.flip = sum[1] < sum[0] ? 1 : 0;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const k = y * W + x; if (T[k] > 0) o.covered++; if (rim[k]) continue; const d = Math.abs(cap[((o.flip ? H - 1 - y : y) * W + x) * 4 + 1] - T[k]); if (d > o.worst) o.worst = d; if (d > 1e-5) o.wrong++; }
    return o;
}
