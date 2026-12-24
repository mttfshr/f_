// f_branch.js (v8) -- the tree of f_branch: branches that grow from a root toward the bright parts of a picture and pull back when the light
// goes.  .specify/stable/f_branch/plan.md
//
// In:  bang (once per frame); jit_matrix (readback of the picture, any size, 4-plane float32, planes A R G B, row 0 at the top: red =
//      brightness); patched 0|1 (0: two built-in lights instead of the picture); dim W H (the render size: only its shape counts);
//      the controls speed, linger, level, density, width, reach, fade; places x y run 0 to 1 from the top left: root x y (drags the tree by
//      its root), cut x y (the nearest segment and all beyond it fall), cut (somewhere on the trunk), replant x y; restart; timing 0|1
// Out: 0 jit_matrix, vertices of the branches; 1 jit_matrix, their colors, sent first (both: see f_lines.js).  A piece runs from the root
//      outward.  Of its two brightnesses the first is the branch's own and the second is 1 when it grows, falling to 1/e in Fade seconds
//      2 and 3 the same for the tips: a piece of no length at each, both brightnesses alike, 1 when new, falling to TIP_HELD
//      4 set <text>: a note when the segment limit is reached, empty otherwise
//      5 timing: ms <growth> <drawing> <slowest call>, averages per frame, every 5 s while timing is on
//      6 to the stage that shrinks the picture: its size, 90 high and as wide as the frame's shape asks, on every new shape
//
// Growth is space colonization (Runions, Lane and Prusinkiewicz 2007), from ideas/light_branches_speed.js; dragging, cutting and falling are
// from ideas/light_branches_play.py.  Lengths are shares of the frame height, so x runs 0 to the frame's shape, A.  Per-frame work is in
// small functions, one segment or point a call, with what they use kept in the closure: Max runs these fast more dependably
// (docs/max-reference/v8_script_speed.md).
autowatch = 1;
inlets = 1;
outlets = 7;

const lines = require("f_lines");
const H = 720, CAP = 4000;                          // CAP: segments, falling ones included
const D = 0.0085, KD = 0.0125;                      // a segment's length; a point this near a segment's end is reached
const ROWS = 72, CELL = 0.025;                      // rows of points at Density 1; cell of the grid that finds the nearest segment
const LAG = 0.1, STICKY = 0.06;                     // seconds the picture is smoothed over; how far a lit point may dim before it goes out
const PULL = 90, SEARCHES = 600;                    // segments a second a branch pulls back; new searches a frame
const AGE = 1.5, FALL = 1.2, TIP_AGE = 0.5, TIP_HELD = 0.4, TIP_R = 9, DT_MAX = 0.05;

// ---- math: no Max calls below this line until "Max side" ----

function randomizer(seed) { let s = seed >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }

// Points over the frame, one at a random place in each cell, sorted so that the first part of the list, however long, is spread evenly.
// u: 0 to 1, how bright the picture must be for the point to be lit, between Level and .95
function makePoints(A, rnd) {
    const cols = Math.round(ROWS * A), M = ROWS * cols, L = [];
    const rank = (i, j) => { let r = 0; for (let b = 4, k = 1; b; b >>= 1, k *= 4) r += k * (2 * (((i ^ j) & b) ? 1 : 0) + ((j & b) ? 1 : 0)); return r; };
    for (let j = 0; j < ROWS; j++) for (let i = 0; i < cols; i++) L.push([rank(i & 7, j & 7) + rnd(), (i + rnd()) / cols * A, (j + rnd()) / ROWS, rnd()]);
    L.sort((a, b) => a[0] - b[0]);
    return { M, x: Float64Array.from(L, q => q[1]), y: Float64Array.from(L, q => q[2]), u: Float64Array.from(L, q => q[3]) };
}

// One tree.  step(o, pic, dt): o holds speed, linger, level, density, searches; pic is { a, w, h }, brightness by row, or null.
function makeTree(A, points, roots, cap) {
    const Math = globalThis.Math, sqrt = Math.sqrt, floor = Math.floor, { M, x: tx, y: ty, u: tu } = points, d2 = D, cell = CELL, near2 = KD * KD, sticky = STICKY;
    const NONE = roots.length, N = cap + NONE, GW = Math.ceil(A / CELL), GH = Math.ceil(1 / CELL), F = () => new Float64Array(N), I = v => new Int32Array(N).fill(v), P = v => new Int32Array(M).fill(v);
    const px = F(), py = F(), age = F(), idle = F(), par = I(-1), kids = I(0), depth = I(0), live = new Uint8Array(N), pull = new Uint8Array(N), hold = new Uint8Array(N), first = I(-1), sib = I(-1);
    const head = new Int32Array(GW * GH).fill(-1), next = I(-1), prev = I(-1), at = I(0), gx = F(), gy = F(), nd = F(), nt = I(-1), tips = I(0), rad = F(), free = I(0), order = I(0), bucket = new Int32Array(N + 2), fresh = I(0), gone = new Uint8Array(N);
    const lit = new Uint8Array(M), cover = P(-1), near = P(-1), dist = new Float64Array(M), wait = P(0), seen = P(0), T0 = P(0), TU = new Float64Array(M), TV = new Float64Array(M);
    let n = NONE, top = NONE, nf = 0, active = 0, waiting = 0, nfresh = 0, made = 0, sorted = 0, left = 0, moved = 0, cursor = 0, grow = 0, back = 0, refused = false;
    let soft = null, pw = 0, ph = 0, falling = [], fallen = 0;
    // of the frame being worked on
    let level = 0, linger = 0, blend = 0, src = null, tick = 0, dt = 0, bx = 0, by = 0, best = 0, bi = -1;

    // -- the grid of segment ends --
    function cellOf(i) { let a = floor(px[i] / cell), b = floor(py[i] / cell); a = a < 0 ? 0 : a >= GW ? GW - 1 : a; b = b < 0 ? 0 : b >= GH ? GH - 1 : b; return b * GW + a; }
    function put(i) { const c = cellOf(i), h = head[c]; at[i] = c; next[i] = h; prev[i] = -1; if (h >= 0) prev[h] = i; head[c] = i; }
    function take(i) { const a = prev[i], b = next[i]; if (a >= 0) next[a] = b; else head[at[i]] = b; if (b >= 0) prev[b] = a; }
    function regrid() { head.fill(-1); for (let i = 0; i < top; i++) if (live[i]) put(i); }

    function closer(c) {                                                     // the segments of one cell against the best so far
        for (let i = head[c]; i >= 0; i = next[i]) { const dx = px[i] - bx, dy = py[i] - by, d = dx * dx + dy * dy; if (d < best || (d === best && i < bi)) { best = d; bi = i; } }
    }
    function ring(cx, cy, r) {
        for (let j = Math.max(cy - r, 0), e = Math.min(cy + r, GH - 1); j <= e; j++) {
            const st = j === cy - r || j === cy + r || r === 0 ? 1 : 2 * r;
            for (let i = cx - r; i <= cx + r; i += st) if (i >= 0 && i < GW) closer(j * GW + i);
        }
    }
    function search(t) {                                                     // rings of cells outward until nothing closer can exist
        bx = tx[t]; by = ty[t]; best = 1e9; bi = -1;
        const cx = Math.min(floor(bx / cell), GW - 1), cy = Math.min(floor(by / cell), GH - 1), inn = Math.min(bx - cx * cell, (cx + 1) * cell - bx, by - cy * cell, (cy + 1) * cell - by);
        for (let r = 0; r < GW + GH; r++) {
            const safe = inn + (r - 1) * cell;
            if (bi >= 0 && r > 0 && safe * safe > best) break;
            ring(cx, cy, r);
        }
        near[t] = bi; dist[t] = best; seen[t] = moved;
    }

    // -- the picture --
    function place(t) {                                                      // where a point looks in the picture
        const x = Math.min(Math.max(tx[t] * pw / A - 0.5, 0), pw - 1), y = Math.min(Math.max(ty[t] * ph - 0.5, 0), ph - 1), i = Math.min(x | 0, pw - 2), j = Math.min(y | 0, ph - 2);
        T0[t] = j * pw + i; TU[t] = x - i; TV[t] = y - j;
    }
    function smooth(i) { soft[i] += blend * (src[i] - soft[i]); }
    function look(pic) {
        if (pic === null || pic.w < 2 || pic.h < 2) return;
        if (pic.w !== pw || pic.h !== ph) { pw = pic.w; ph = pic.h; soft = Float32Array.from(pic.a); for (let t = 0; t < M; t++) place(t); return; }
        src = pic.a; blend = 1 - Math.exp(-dt / LAG);
        for (let i = 0, e = pw * ph; i < e; i++) smooth(i);
    }
    function light(t) {
        const q = T0[t], u = TU[t], v = TV[t], b = (soft[q] * (1 - u) + soft[q + 1] * u) * (1 - v) + (soft[q + pw] * (1 - u) + soft[q + pw + 1] * u) * v;
        let need = level + (0.95 - level) * tu[t] - sticky * lit[t];
        if (need < 0.01) need = 0.01;                                        // black never counts as light
        lit[t] = b > need ? 1 : 0;
    }
    function drop(t) { lit[t] = 0; cover[t] = near[t] = -1; }
    function join(t) {                                                       // a lit point nobody has reached waits, once it knows its nearest segment
        if (!lit[t] || cover[t] >= 0) { near[t] = -1; return; }
        if (near[t] >= 0 && !live[near[t]]) near[t] = -1;
        if (near[t] < 0) { if (left <= 0) return; left--; search(t); }
        wait[waiting++] = t;
    }
    function measure(t) { const i = near[t], dx = px[i] - tx[t], dy = py[i] - ty[t]; dist[t] = dx * dx + dy * dy; }
    function renew() {                                                       // after a drag the nearest segment may be another: looked up again as searches allow
        for (let i = 0; i < waiting && left > 0; i++) { cursor = cursor + 1 < waiting ? cursor + 1 : 0; const t = wait[cursor]; if (seen[t] !== moved) { left--; search(t); } }
    }

    // -- growth --
    function clear(i) { gx[i] = gy[i] = 0; nd[i] = 1e9; nt[i] = -1; pull[i] = 0; }
    function tug(t) {                                                        // reached: true.  Otherwise the point pulls on its nearest segment
        const i = near[t], d = dist[t];
        if (d < near2) { cover[t] = i; near[t] = -1; return true; }
        const r = sqrt(d);
        gx[i] += (tx[t] - px[i]) / r; gy[i] += (ty[t] - py[i]) / r; pull[i] = 1;
        if (d < nd[i]) { nd[i] = d; nt[i] = t; }
        return false;
    }
    function open(i, x, y) { for (let c = first[i]; c >= 0; c = sib[c]) { const dx = px[c] - x, dy = py[c] - y; if (dx * dx + dy * dy < 0.25 * d2 * d2) return false; } return true; }
    function room() {
        while (n - NONE + fallen >= cap && falling.length) fallen -= falling.shift().m;
        if (n - NONE + fallen < cap) return true;
        refused = true;
        return false;
    }
    function add(i, x, y) {
        const c = free[--nf];
        px[c] = x; py[c] = y; par[c] = i; kids[c] = 0; age[c] = 0; idle[c] = 0; depth[c] = depth[i] + 1; live[c] = 1; pull[c] = 0; first[c] = -1;
        kids[i]++; sib[c] = first[i]; first[i] = c; put(c); fresh[nfresh++] = c; n++;
        if (c >= top) top = c + 1;
    }
    function toward(i, a, b) {
        const m = Math.hypot(a, b);
        if (m < 1e-9) return false;
        const x = px[i] + d2 * a / m, y = py[i] + d2 * b / m;
        if (!open(i, x, y)) return false;
        if (room()) add(i, x, y);
        return true;
    }
    function sprout(i) { const t = nt[i]; if (t >= 0 && !toward(i, gx[i], gy[i])) toward(i, tx[t] - px[i], ty[t] - py[i]); }      // the average pull, else straight at the nearest point
    function news(t) {                                                       // only the new segments can be nearer than the one it knows
        const x = tx[t], y = ty[t];
        let b = dist[t], k = near[t];
        for (let i = 0; i < nfresh; i++) { const c = fresh[i], dx = px[c] - x, dy = py[c] - y, d = dx * dx + dy * dy; if (d < b || (d === b && c < k)) { b = d; k = c; } }
        dist[t] = b; near[t] = k;
    }
    function growOnce() {
        const was = top;
        nfresh = 0;
        for (let i = 0; i < was; i++) clear(i);
        let k = 0;
        for (let i = 0; i < waiting; i++) { const t = wait[i]; if (!tug(t)) wait[k++] = t; }
        waiting = k;
        for (let i = 0; i < was; i++) sprout(i);
        if (nfresh) for (let i = 0; i < waiting; i++) news(wait[i]);
    }

    // -- pulling back --
    function leave(i) {                                                      // takes one segment out of the tree
        const p = par[i];
        let c = first[p];
        kids[p]--;
        if (c === i) first[p] = sib[i]; else { while (sib[c] !== i) c = sib[c]; sib[c] = sib[i]; }
        erase(i);
    }
    function erase(i) { take(i); live[i] = 0; idle[i] = 0; pull[i] = 0; free[nf++] = i; n--; }
    function retreat(i) {                                                    // a tip that holds no lit point and is pulled by none
        if (!live[i] || kids[i] || par[i] < 0) return;
        if (hold[i] || pull[i]) { idle[i] = 0; return; }
        idle[i] += tick;
        if (idle[i] > linger) { idle[par[i]] = linger; leave(i); }           // the one behind goes next, with no new wait
    }
    function release(t) { if (cover[t] >= 0 && !live[cover[t]]) cover[t] = -1; }
    function pullBack(runs) {
        hold.fill(0);
        for (let t = 0; t < active; t++) if (cover[t] >= 0 && lit[t]) hold[cover[t]] = 1;
        for (let q = 0; q < runs; q++) for (let i = 0; i < top; i++) retreat(i);
        for (let t = 0; t < active; t++) release(t);
        while (top > NONE && !live[top - 1]) top--;
    }

    // -- handling --
    function count(i) { if (live[i]) bucket[depth[i] + 1]++; }
    function sort() {                                                        // order: parents before their children
        let deep = 0;
        bucket.fill(0);
        for (let i = 0; i < top; i++) { count(i); if (live[i] && depth[i] > deep) deep = depth[i]; }
        for (let i = 1; i <= deep + 1; i++) bucket[i] += bucket[i - 1];
        for (let i = 0; i < top; i++) if (live[i]) order[bucket[depth[i]]++] = i;
        sorted = n;
    }
    function carry() {                                                       // how many tips each segment carries
        for (let k = 0; k < sorted; k++) { const i = order[k]; tips[i] = kids[i] ? 0 : 1; }
        for (let k = sorted - 1; k >= 0; k--) { const i = order[k]; if (par[i] >= 0) tips[par[i]] += tips[i]; }
    }
    function follow(i) {                                                     // like a rope: too far from its parent, a segment is pulled in behind it
        const p = par[i];
        if (p < 0) return;
        const dx = px[i] - px[p], dy = py[i] - py[p], d = sqrt(dx * dx + dy * dy);
        if (d > d2) { px[i] = px[p] + dx * d2 / d; py[i] = py[p] + dy * d2 / d; }
    }
    function slip(t) {                                                       // a point whose segment has been dragged away is free again
        if (near[t] >= 0) measure(t);
        const i = cover[t];
        if (i < 0) return;
        const dx = px[i] - tx[t], dy = py[i] - ty[t];
        if (dx * dx + dy * dy > 2.56 * near2) cover[t] = -1;
    }
    function loosen(t) { if (cover[t] >= 0 && gone[cover[t]]) cover[t] = -1; if (near[t] >= 0 && gone[near[t]]) near[t] = -1; }
    function thick(i) { return Math.min(0.45 + 0.16 * sqrt(tips[i]), 3.5) * H / 540; }       // radius at Width 1, pixels of a frame 720 high
    function cut(i0) {                                                       // the segment and all beyond it become a falling piece
        const g = [];
        sort(); carry(); gone.fill(0); gone[i0] = 1;
        for (let k = 0; k < sorted; k++) { const i = order[k]; if (par[i] >= 0 && gone[par[i]]) gone[i] = 1; if (gone[i]) g.push(i); }
        const m = g.length, piece = { m, t: 0, x: new Float64Array(m), y: new Float64Array(m), x0: new Float64Array(m), y0: new Float64Array(m), r: new Float64Array(m) };
        g.forEach((i, k) => { piece.x[k] = px[i]; piece.y[k] = py[i]; piece.x0[k] = px[par[i]]; piece.y0[k] = py[par[i]]; piece.r[k] = thick(i); });
        leave(i0);
        for (let k = 1; k < m; k++) erase(g[k]);
        falling.push(piece); fallen += m;
        for (let t = 0; t < M; t++) loosen(t);
        while (top > NONE && !live[top - 1]) top--;
    }
    function fall(q) { q.t += dt; if (q.t >= FALL) fallen -= q.m; }

    // -- the lists for f_lines --
    function write(S, x0, y0, x1, y1, r0, r1, b0, b1) { const k = 8 * made++; S[k] = x0 * H; S[k + 1] = y0 * H; S[k + 2] = x1 * H; S[k + 3] = y1 * H; S[k + 4] = r0; S[k + 5] = r1; S[k + 6] = b0; S[k + 7] = b1; }
    function branch(S, i, width, fade) {
        const p = par[i], r = rad[i] = thick(i) * width, b = 0.45 + 0.55 * Math.exp(-age[i] / AGE), f = p < 0 ? 0 : Math.exp(-age[i] / fade);
        if (p < 0) write(S, px[i], py[i], px[i], py[i], r, r, b, f);         // the root is a dot, all there is to see when it waits in the dark
        else write(S, px[p], py[p], px[i], py[i], Math.min(rad[p], 1.25 * r), r, b, f);
    }
    function shard(S, q, width) {                                            // drops, turns a little, fades
        const c = Math.cos(0.5 * q.t), s = Math.sin(0.5 * q.t), ox = q.x0[0], oy = q.y0[0], down = 0.9 * q.t * q.t, b = 0.8 * Math.max(0, 1 - q.t / FALL);
        for (let k = 0; k < q.m; k++) {
            const u0 = q.x0[k] - ox, v0 = q.y0[k] - oy, u = q.x[k] - ox, v = q.y[k] - oy, r = q.r[k] * width;
            write(S, ox + u0 * c - v0 * s, oy + u0 * s + v0 * c + down, ox + u * c - v * s, oy + u * s + v * c + down, r, r, b, 0);
        }
    }

    for (let i = 0; i < N; i++) free[i] = N - 1 - i;
    nf = N - NONE;
    roots.forEach(([x, y], i) => { px[i] = x; py[i] = y; live[i] = 1; put(i); });

    return {
        A, M, px, py, par, kids, age, live, lit, cover, tx, ty,
        get n() { return n - NONE; }, get top() { return top; }, get active() { return active; }, get fallen() { return fallen; }, get refused() { return refused; }, get waiting() { return waiting; },
        get picture() { return { a: soft, w: pw, h: ph }; },                 // as smoothed
        step(o, pic, seconds) {
            dt = seconds; level = o.level; linger = o.linger; left = o.searches; refused = false;
            if (falling.length) { falling.forEach(fall); falling = falling.filter(q => q.t < FALL); }
            look(pic);
            const m = Math.max(1, Math.min(M, Math.round(M * o.density)));
            for (let t = m; t < active; t++) drop(t);
            active = m;
            if (soft) for (let t = 0; t < active; t++) light(t);
            for (let i = 0; i < top; i++) age[i] += dt;
            if (!(o.speed > 0)) { grow = back = 0; return; }                 // Speed 0 holds everything still
            waiting = 0;
            for (let t = 0; t < active; t++) join(t);
            if (moved) renew();
            grow += dt * o.speed / d2 + 1e-9;
            for (; grow >= 1; grow--) growOnce();
            const rate = PULL * Math.min(1, 2 * o.speed), runs = floor(back += dt * rate + 1e-9);
            back -= runs; tick = 1 / rate;
            if (runs) pullBack(runs);
        },
        drag(x, y) {
            if (x === px[0] && y === py[0]) return;
            px[0] = x; py[0] = y; sort(); moved++;
            for (let k = 0; k < sorted; k++) follow(order[k]);
            regrid();
            for (let t = 0; t < active; t++) slip(t);
        },
        cutAt(x, y) {
            let b = 1e9, k = -1;
            for (let i = 0; i < top; i++) if (live[i] && par[i] >= 0) { const dx = px[i] - x, dy = py[i] - y, d = dx * dx + dy * dy; if (d < b) { b = d; k = i; } }
            if (k >= 0) cut(k);
        },
        cutTrunk(f) {                                                        // f: 0 to 1 along the segments that carry at least half as many tips as the thickest
            sort(); carry();
            let most = 0; const trunk = [];
            for (let k = 0; k < sorted; k++) if (par[order[k]] >= 0) most = Math.max(most, tips[order[k]]);
            for (let k = 0; k < sorted; k++) if (par[order[k]] >= 0 && tips[order[k]] >= most / 2) trunk.push(order[k]);
            if (trunk.length) cut(trunk[Math.min(trunk.length - 1, floor(f * trunk.length))]);
        },
        replant(x, y) { while (first[0] >= 0) cut(first[0]); take(0); px[0] = x; py[0] = y; age[0] = 0; put(0); moved++; },
        branches(S, width, fade) { made = 0; sort(); carry(); for (let k = 0; k < sorted; k++) branch(S, order[k], width, fade); for (const q of falling) shard(S, q, width); return made; },
        ends(S) {
            made = 0;
            for (let i = 0; i < top; i++) if (live[i] && !kids[i]) { const b = TIP_HELD + (1 - TIP_HELD) * Math.exp(-age[i] / TIP_AGE); write(S, px[i], py[i], px[i], py[i], TIP_R, TIP_R, b, b); }
            return made;
        }
    };
}

// Two soft lights going round in 40 s, for when nothing is patched.  a: brightness by row, w x h
function lights(t, A, a, w, h) {
    const q = 2 * Math.PI * t / 40, s = Math.min(1, Math.sqrt(A)), one = ramp(A / 2 + 0.29 * A * Math.cos(q), 0.40 + 0.17 * Math.sin(q), 0.13 * s, A, w, h), two = ramp(A / 2 - 0.29 * A * Math.cos(q), 0.42 - 0.17 * Math.sin(q), 0.09 * s, A, w, h);
    for (let j = 0; j < h; j++) lightRow(a, j * w, w, one, two, j);
}
function ramp(x, y, r, A, w, h) {
    const f = (n, size, c) => Float64Array.from({ length: n }, (_, i) => { const d = ((i + 0.5) / n * size - c) / r; return Math.exp(-d * d / 2); });
    return { x: f(w, A, x), y: f(h, 1, y) };
}
function lightRow(a, k, w, one, two, j) { const p = one.y[j], q = two.y[j], u = one.x, v = two.x; for (let i = 0; i < w; i++) { const b = p * u[i], c = q * v[i]; a[k + i] = b > c ? b : c; } }

// ---- Max side ----

const p = { speed: 1, linger: 0.15, level: 0.3, density: 0.5, width: 1, reach: 20, fade: 0.5 };
const S = new Float64Array((CAP + 1) * 8), E = new Float64Array((CAP + 1) * 8), mesh = lines.maker(), dots = lines.maker();
mesh.tuck(0.01);                                 // a branch has the outside of the joint at its end to itself: no whiskers in the flow
const branchSheet = makeSheet(0, 1, 500 * lines.VERTS), tipSheet = makeSheet(2, 3, 100 * lines.VERTS);
const o = { speed: 0, linger: 0, level: 0, density: 0, searches: SEARCHES };
const place = { x: 0.5, y: 0.99 };                   // the root, 0 to 1 both ways
let A = 0, tree = null, dragged = false, segs = 0, tipCount = 0, clock = 0, fullFor = 0, wasFull = null;
let raw = null, pic = null, own = null, isPatched = false, last = 0, frame = 1 / 60;
let clocked = 0, since = 0, frames = 0, growMs = 0, drawMs = 0, slowest = 0;

function limit(name, v, lo, hi) { v = Number(v); if (isFinite(v)) p[name] = Math.max(lo, Math.min(hi, v)); }
function speed(v) { limit("speed", v, 0, 3); }
function linger(v) { limit("linger", v, 0, 5); }
function level(v) { limit("level", v, 0, 0.9); }
function density(v) { limit("density", v, 0.05, 1); }
function width(v) { limit("width", v, 0.3, 5); }
function reach(v) { limit("reach", v, 2, 60); }
function fade(v) { limit("fade", v, 0.05, 5); }

function dim(w, h) {                                 // a new shape starts over, a new size does not
    const a = Math.round(H * Math.max(0.25, Math.min(4, w / h))) / H;
    if (!(a > 0) || a === A) return;
    A = a;
    mesh.size(A * H, H); dots.size(A * H, H); dots.pad(1);
    const pw = Math.round(90 * A);
    own = { a: new Float32Array(pw * 90), w: pw, h: 90 };
    pic = null;
    outlet(6, "param", "gw", pw);
    outlet(6, "dim", pw, 90);
    restart();
}
function restart() { if (A) { tree = makeTree(A, makePoints(A, randomizer(Math.floor(Math.random() * 1e9) + 1)), [[place.x * A, place.y]], CAP); dragged = false; } }
function patched(v) { isPatched = !!Number(v); if (!isPatched) pic = null; }
function timing(v) { clocked = v ? 1 : 0; frames = growMs = drawMs = slowest = 0; since = Date.now(); }

function held(v) { return Math.max(0, Math.min(1, v)); }
function moveTo(x, y) { x = Number(x); y = Number(y); if (!isFinite(x) || !isFinite(y)) return false; place.x = held(x); place.y = held(y); return true; }
function root(x, y) { if (moveTo(x, y)) dragged = true; }                    // only the last one before a frame counts
function replant(x, y) { if (moveTo(x, y) && tree) { dragged = false; tree.replant(place.x * A, place.y); } }
function cut(x, y) {
    if (!tree) return;
    if (x === undefined || x === "bang") { tree.cutTrunk(0.05 + 0.75 * Math.random()); return; }
    x = Number(x); y = Number(y);
    if (isFinite(x) && isFinite(y)) tree.cutAt(x * A, y);
}

function jit_matrix(name) {
    if (!isPatched) return;
    const m = new JitterMatrix(name);
    if (m.planecount !== 4 || m.type !== "float32" || typeof m.dim === "number") return;
    const w = m.dim[0], h = m.dim[1];
    if (!raw || raw.length !== w * h * 4) raw = new Float32Array(w * h * 4);
    if (!pic || pic.w !== w || pic.h !== h) pic = { a: new Float32Array(w * h), w, h };
    m.copymatrixtoarray(raw);
    readRed(raw, pic.a);
}
function readRed(from, a) { for (let i = 0; i < a.length; i++) { const v = from[i * 4 + 1]; a[i] = v > 0 ? (v < 1 ? v : 1) : 0; } }      // anything not a number counts as black

// The matrices of one mesh.  Its size changes in steps, not every frame; unused triangles collapse to nothing.
function makeSheet(positions, colors, step) {
    const q = { V: null, C: null, room: 0 };
    let shown = 0, MV = null, MC = null;
    q.fit = function (n) {
        const need = Math.max(step, Math.ceil(n / step) * step);
        if (need <= q.room && need >= q.room - step) return;
        q.room = need; shown = 0;
        q.V = new Float32Array(need * 3); q.C = new Float32Array(need * 4);
        if (MV) { MV.freepeer(); MC.freepeer(); }
        MV = new JitterMatrix(3, "float32", need); MC = new JitterMatrix(4, "float32", need);
    };
    q.send = function (n) {
        if (shown > n) q.V.fill(0, n * 3, shown * 3);
        shown = n;
        MC.copyarraytomatrix(q.C); MV.copyarraytomatrix(q.V);
        outlet(colors, "jit_matrix", MC.name);
        outlet(positions, "jit_matrix", MV.name);
    };
    return q;
}
function show(maker, sheet, list, n) { sheet.fit(n * lines.VERTS); maker.build(list, n, sheet.V, sheet.C); sheet.send(n * lines.VERTS); }

function draw(dt) {
    segs = tree.branches(S, p.width, p.fade);
    mesh.pad(p.reach);
    show(mesh, branchSheet, S, segs);
    tipCount = tree.ends(E);
    show(dots, tipSheet, E, tipCount);
    fullFor = tree.refused ? 0.5 : Math.max(0, fullFor - dt);                // half a second, so the note does not flicker
    const full = fullFor > 0;
    if (full !== wasFull) { wasFull = full; outlet(4, "set", full ? "segment limit: lower Density" : ""); }
}

function bang() {
    const now = Date.now(), gap = (now - last) / 1000;
    last = now;
    if (!tree) return;                               // wait for the first dim, so the tree is built in the right shape
    if (gap > 0 && gap < 0.25) frame += (gap - frame) * 0.1;                 // smoothed: the clock counts whole milliseconds
    const dt = Math.min(DT_MAX, frame);
    clock += dt;
    if (!isPatched) lights(clock, A, own.a, own.w, own.h);
    if (dragged) { dragged = false; tree.drag(place.x * A, place.y); }
    o.speed = p.speed; o.linger = p.linger; o.level = p.level; o.density = p.density;
    tree.step(o, isPatched ? pic : own, dt);
    const mid = Date.now();
    draw(dt);
    if (clocked) note(now, mid, Date.now());
}
function note(a, b, c) {
    frames++; growMs += b - a; drawMs += c - b; slowest = Math.max(slowest, c - a);
    if (c - since < 5000) return;
    outlet(5, "ms", growMs / frames, drawMs / frames, slowest);
    frames = growMs = drawMs = slowest = 0; since = c;
}
