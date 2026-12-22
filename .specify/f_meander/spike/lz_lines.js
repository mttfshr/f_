// v8. Line-renderer spike, goal 2 (ideas/beyond_pix.md): segments drawn as tents with cone ends, nearest kept by the depth test.
// One mesh of triangles; every vertex of a segment carries its endpoints as the color (x0, y0, x1, y1, 0..1, y down).
// In:  bang per frame; cap / comp + jit_matrix <name> (readbacks, planes A R G B); segments, radius, scene, depth, check
// Out: 0 vertices, 1 colors, 2 mesh messages, 3 radius for the pix, 4 readback on/off, 5 report lines
autowatch = 1;
inlets = 1;
outlets = 6;

const W = 1280, H = 720, PAD = 1, FAN = 12, VERTS = 12 + 2 * FAN * 3, MAXSEG = 3000;

// ---- math, no Max calls ----
// S: x0 y0 x1 y1 per segment, pixels, y down. r: line radius in pixels. za: height of the center line (its sign = toward the viewer?).
function build(S, n, r, za, V, C) {
    const Math = globalThis.Math, W = 1280, H = 720;       // locals: script globals read in these loops cost 12 times the step in Max
    const sx = 2 / W, sy = 2 / H, R = r + PAD, Q = R / Math.cos(Math.PI / (2 * FAN)), cs = [], sn = [], edge = za * (1 - R / Q);
    for (let k = 0; k <= FAN; k++) { cs.push(Q * Math.cos(Math.PI * k / FAN)); sn.push(Q * Math.sin(Math.PI * k / FAN)); }
    let p = 0, q = 0;
    for (let i = 0; i < n; i++) {
        const ax = S[i * 4], ay = S[i * 4 + 1], bx = S[i * 4 + 2], by = S[i * 4 + 3];
        let ux = bx - ax, uy = by - ay;
        const L = Math.sqrt(ux * ux + uy * uy);
        if (L > 1e-6) { ux /= L; uy /= L; } else { ux = 1; uy = 0; }
        const nx = -uy, ny = ux;
        for (let side = -1; side <= 1; side += 2) {                 // two slopes of the tent
            const ox = nx * R * side, oy = ny * R * side;
            const a0 = ax * sx - 1, a1 = 1 - ay * sy, b0 = bx * sx - 1, b1 = 1 - by * sy;
            const c0 = (ax + ox) * sx - 1, c1 = 1 - (ay + oy) * sy, d0 = (bx + ox) * sx - 1, d1 = 1 - (by + oy) * sy;
            V[p++] = a0; V[p++] = a1; V[p++] = za; V[p++] = b0; V[p++] = b1; V[p++] = za; V[p++] = c0; V[p++] = c1; V[p++] = edge;
            V[p++] = c0; V[p++] = c1; V[p++] = edge; V[p++] = b0; V[p++] = b1; V[p++] = za; V[p++] = d0; V[p++] = d1; V[p++] = edge;
        }
        for (let e = 0; e < 2; e++) {                               // half a cone at each end, facing away from the body
            const x = e ? bx : ax, y = e ? by : ay, s = e ? 1 : -1;
            for (let k = 0; k < FAN; k++) {
                V[p++] = x * sx - 1; V[p++] = 1 - y * sy; V[p++] = za;
                for (let j = k; j < k + 2; j++) {
                    V[p++] = (x + nx * cs[j] + ux * s * sn[j]) * sx - 1;
                    V[p++] = 1 - (y + ny * cs[j] + uy * s * sn[j]) * sy;
                    V[p++] = 0;
                }
            }
        }
        const c0 = ax / W, c1 = ay / H, c2 = bx / W, c3 = by / H;
        for (let k = 0; k < VERTS; k++) { C[q++] = c0; C[q++] = c1; C[q++] = c2; C[q++] = c3; }
    }
}

function scenery(kind, n, a, S) {
    let px = 0, py = 0;
    for (let i = 0; i <= n; i++) {
        let x, y;
        if (kind === 1) {                                           // closed loop
            const t = 2 * Math.PI * (i % n) / n, q = 220 + 70 * Math.sin(7 * t + a);
            x = W / 2 + 1.6 * q * Math.cos(t + a * 0.2); y = H / 2 + q * Math.sin(t + a * 0.2);
        } else {                                                    // zigzag that folds, crosses itself and opens again
            const u = i / n, fold = 0.5 + 0.5 * Math.sin(a * 0.7);
            x = 120 + (W - 240) * u + (i % 2 ? 1 : -1) * 260 * fold * Math.sin(Math.PI * u);
            y = H / 2 + (i % 2 ? 1 : -1) * (230 - 60 * Math.sin(a + 5 * u));
        }
        if (i) { const k = (i - 1) * 4; S[k] = px; S[k + 1] = py; S[k + 2] = x; S[k + 3] = y; }
        px = x; py = y;
    }
}

function segdist(x, y, ax, ay, bx, by) {
    const dx = bx - ax, dy = by - ay, t = Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / Math.max(dx * dx + dy * dy, 1e-9)));
    const ex = x - ax - t * dx, ey = y - ay - t * dy;
    return Math.sqrt(ex * ex + ey * ey);
}
function cover(d, r) { return Math.max(0, Math.min(1, 0.5 - (d - r))); }

// Compares the raw capture and the finished picture with the exact nearest segment, at every other pixel.
function judge(cap, comp, S, n, r) {
    const o = { flip: 0, worst: 0, off: 0, line: 0, cworst: 0, coff: 0, lit: 0, exact: 0 };
    const truth = new Float32Array(W * H / 4), hits = [0, 0];
    for (let y = 0; y < H; y += 2) for (let x = 0; x < W; x += 2) {
        let d = 1e9;
        for (let i = 0; i < n; i++) d = Math.min(d, segdist(x + 0.5, y + 0.5, S[i * 4], S[i * 4 + 1], S[i * 4 + 2], S[i * 4 + 3]));
        truth[(y >> 1) * (W >> 1) + (x >> 1)] = cover(d, r);
        for (let f = 0; f < 2; f++) { const k = ((f ? H - 1 - y : y) * W + x) * 4; if (d < r && (cap[k + 1] || cap[k + 2] || cap[k + 3])) hits[f]++; }
    }
    o.flip = hits[1] > hits[0] ? 1 : 0;
    for (let y = 0; y < H; y += 2) for (let x = 0; x < W; x += 2) {
        const t = truth[(y >> 1) * (W >> 1) + (x >> 1)], k = ((o.flip ? H - 1 - y : y) * W + x) * 4;
        const e = [cap[k + 1], cap[k + 2], cap[k + 3], cap[k]];     // planes A R G B -> R G B A
        let c = 0;
        if (e[0] || e[1] || e[2] || e[3]) {
            c = cover(segdist(x + 0.5, y + 0.5, e[0] * W, e[1] * H, e[2] * W, e[3] * H), r);
            o.lit++;
            let best = 1;
            for (let i = 0; i < n; i++) best = Math.min(best, Math.max(Math.abs(e[0] - S[i * 4] / W), Math.abs(e[1] - S[i * 4 + 1] / H), Math.abs(e[2] - S[i * 4 + 2] / W), Math.abs(e[3] - S[i * 4 + 3] / H)));
            if (best < 1e-5) o.exact++;
        }
        if (t > 0) o.line++;
        const a = Math.abs(c - t), b = Math.abs(comp[k + 1] - t);
        o.worst = Math.max(o.worst, a); if (a > 0.1) o.off++;
        o.cworst = Math.max(o.cworst, b); if (b > 0.1) o.coff++;
    }
    return o;
}

// ---- Max side ----
const A = {};
const p = { segments: 24, radius: 12, scene: 0, depth: 1 };
// [label, height of the center line, depth test]
const TRIES = [["toward +z", 0.5, 1], ["toward -z", -0.5, 1], ["toward +z, shallow", 0.05, 1], ["toward -z, shallow", -0.05, 1], ["no depth test (seams expected)", 0.5, 0]];
const LOADS = [100, 300, 1000, 3000], WAIT = 30, RUN = 90;
let S = new Float32Array(MAXSEG * 4), V = null, C = null, MV = null, MC = null, n = 0;
let t = -1, phase = "wait", idx = 0, za = 0.5, best = null, lines = [], angle = 0, last = 0, spent = 0, spent0 = 0;

function say(s) { if (lines.length < 14) outlet(5, lines.length, "set", s); lines.push(s); }

function draw(kind, k, r, a, z) {
    if (k !== n) {
        n = k;
        V = new Float32Array(n * VERTS * 3); C = new Float32Array(n * VERTS * 4);
        if (MV) { MV.freepeer(); MC.freepeer(); }
        MV = new JitterMatrix(3, "float32", n * VERTS); MC = new JitterMatrix(4, "float32", n * VERTS);
    }
    scenery(kind, n, a, S);
    build(S, n, r, z, V, C);
    MC.copyarraytomatrix(C); MV.copyarraytomatrix(V);
    outlet(3, "param", "rad_px", r);
    outlet(1, "jit_matrix", MC.name);
    outlet(0, "jit_matrix", MV.name);
}

function anything(...a) {
    const m = new JitterMatrix(a[a.length - 1]), k = m.dim[0] * m.dim[1] * m.planecount;
    if (phase !== "check") return;
    if (!A[messagename] || A[messagename].length !== k) A[messagename] = new Float32Array(k);
    m.copymatrixtoarray(A[messagename]);
}

function check() { phase = "check"; idx = 0; t = 0; best = null; lines = []; delete A.cap; delete A.comp; for (let i = 0; i < 14; i++) outlet(5, i, "set", ""); outlet(4, "enable", 1); say("running, about 10 seconds; do not touch the controls"); }

function bang() {
    const now = Date.now(), dt = Math.min(0.1, (now - last) / 1000);
    last = now;
    if (phase === "wait") { if (++t > 120) check(); return; }
    if (phase === "check") return checking();
    if (phase === "load") return loading(now);
    angle += dt;
    draw(p.scene, p.segments, p.radius, angle, za);
}

function checking() {
    const c = TRIES[idx];
    if (t === 0) outlet(2, "depth_enable", c[2]);
    draw(0, 12, 12, 1.9, c[1]);
    if (++t < WAIT) return;
    if (!A.cap || !A.comp || A.cap.length !== W * H * 4 || A.comp.length !== W * H * 4) { say("FAIL no readback, or a wrong size"); return finish(); }
    const o = judge(A.cap, A.comp, S, 12, 12), share = 100 * o.off / o.line, cshare = 100 * o.coff / o.line;
    const ok = o.lit > 0 && o.exact === o.lit && o.worst <= 0.25 && share <= 0.1 && o.cworst <= 0.25 && cshare <= 0.1;
    say((ok ? "PASS " : "fail ") + c[0] + ": worst " + o.worst.toFixed(3) + ", off " + share.toFixed(2) + "%; picture worst " + o.cworst.toFixed(3) + ", off " + cshare.toFixed(2) + "%; endpoints exact " + o.exact + " of " + o.lit + (o.flip ? "; UPSIDE DOWN" : ""));
    if (ok && c[2] && !best) best = c;
    t = 0;
    if (++idx < TRIES.length) return;
    say(best ? "depth works: " + best[0] : "NO DEPTH SETTING PASSED");
    if (best) za = best[1];
    outlet(2, "depth_enable", 1);
    outlet(4, "enable", 0);
    phase = "load"; idx = 0; t = 0; spent = 0;
}

// Frame time includes whatever else Max is doing and never reads below the screen's own rate.
function loading(now) {
    const k = LOADS[idx];
    if (t === 30) { spent0 = now; spent = 0; }
    const a = Date.now();
    draw(1, k, 3, t * 0.02, za);
    spent += Date.now() - a;
    if (++t <= 30 + RUN) return;
    say(k + " segments: script " + (spent / (RUN + 1)).toFixed(1) + " ms, frame " + ((now - spent0) / RUN).toFixed(1) + " ms");
    t = 0; spent = 0;
    if (++idx === LOADS.length) finish();
}

function finish() {
    outlet(4, "enable", 0);
    outlet(2, "depth_enable", p.depth);
    try {
        const f = new File(this.patcher.filepath.replace(/[^\/]*$/, "") + "zigzag_result.txt", "write", "TEXT");
        f.eof = 0; lines.forEach(l => f.writeline(l)); f.close();
    } catch (e) { say("could not save the results: " + e); }
    phase = "play";
    say("done, now playing");
}

function segments(v) { p.segments = Math.max(1, Math.min(MAXSEG, Math.round(v))); }
function radius(v) { p.radius = Math.max(0.5, Math.min(60, v)); }
function scene(v) { p.scene = v ? 1 : 0; }
function depth(v) { p.depth = v ? 1 : 0; if (phase === "play") outlet(2, "depth_enable", p.depth); }
