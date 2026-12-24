// Runs package/javascript/f_rain.js in Node with a stand-in for JitterMatrix, outlet() and the clock.  Called by test_rain.py:
//   node run_script.js '<json job>'      (or a path to a file holding the job)
// job.do:
//   same   the pane's step() and finger() alone, given the glass, grip, landings, wind and finger of shower.py: the drops at the frames in keep
//   play   the whole script.  aspect, fps, secs, seed, set {control: value}, at {seconds: [[message, ...args], ...]}, picture (halves: right side
//          bright; scene; black; nan), frames: a path to gray bytes, W x H a frame, 30 a second from the time in twin, used instead; wipe [from, to, y, wave]: a finger across the pane between these seconds; strip [y0, y1]: also the cover there;
//          twin: seconds from which a second script without `at` and `wipe` is compared, picture against picture; save: a path for the last frame
// The pictures here (Water) are drawn from the list of drops with the formulas of ideas/rain_glass_spike.py, not from the meshes: they are what the
// meshes and rain_mirror.py are held to.
const fs = require("fs"), vm = require("vm"), path = require("path");
const JS = path.join(__dirname, "../../../package/javascript/f_rain.js"), RC = .024;

function load(clock, seed) {
    const reg = {}, out = [];
    let id = 0;
    class JitterMatrix {
        constructor(planes, type, ...d) {
            if (typeof planes === "string") return reg[planes];
            this.planecount = planes; this.type = type; this.dim = d.length > 1 ? d : d[0]; this.name = "m" + id++;
            this.data = new Float32Array(planes * d.reduce((a, b) => a * b)); reg[this.name] = this;
        }
        copymatrixtoarray(a) { if (a.length !== this.data.length) throw Error("size"); a.set(this.data); }
        copyarraytomatrix(a) { if (a.length !== this.data.length) throw Error("size"); this.data.set(a); }
        freepeer() { delete reg[this.name]; }
    }
    const box = { JitterMatrix, Date: { now: () => Math.floor(clock.t) }, outlet: (o, ...a) => out.push([o, ...a]) };
    vm.createContext(box);
    vm.runInContext(fs.readFileSync(JS, "utf8") + "\nthis.K = { makePane, state: () => ({ pane, steering, o, sheets: [drops, comets], p, gusts }) };", box, { filename: "f_rain.js" });
    vm.runInContext("Math", box).random = seeded(seed);
    return { box, reg, out, JitterMatrix };
}
const seeded = s => { s = s >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; };

function same(q) {
    const { K } = load({ t: 0 }, 1).box, pane = K.makePane(16 / 9, 96, Float64Array.from(q.glass)), out = [];
    pane.slick.set(q.grip);
    let at = null;
    for (let f = 0; f < q.land.length; f++) {
        for (const [x, y, r, s] of q.land[f]) pane.land(x, y, r, s);
        pane.step({ mist: .003, dry: 1.2e-6, gx: q.gust[f], gy: 1, grip: 1, size: 1 }, 1 / 60);
        const p = q.finger[f];
        if (p) pane.finger(...(at || p), ...p, .09); else if (at) pane.lift(...at, .09);
        at = p;
        if (q.keep.includes(f)) out.push({ drops: Array.from(pane.D.subarray(0, pane.count * 12)), water: [...pane.water, pane.hold[0]] });
    }
    return out;
}

// ---- pictures ----

function scene(w, h) {                               // gray, h x w: soft patches at several sizes, hard-edged blocks and fine stripes
    const rnd = seeded(77), a = new Float32Array(w * h).fill(.45);
    for (const [size, amount] of [[.4, .3], [.12, .22], [.03, .16]]) {
        const n = Math.ceil(4 / size) + 2, g = Array.from({ length: n * n }, () => rnd() - .5);
        for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const u = x / h / size, v = y / h / size, i = u | 0, j = v | 0, s = z => z * z * (3 - 2 * z), p = s(u - i), r = s(v - j), k = j * n + i; a[y * w + x] += 2 * amount * ((g[k] * (1 - p) + g[k + 1] * p) * (1 - r) + (g[k + n] * (1 - p) + g[k + n + 1] * p) * r); }
    }
    for (let k = 0; k < 14; k++) { const x0 = rnd() * w | 0, y0 = rnd() * h | 0, x1 = x0 + (.05 + .2 * rnd()) * h, y1 = y0 + (.05 + .3 * rnd()) * h, v = rnd(); for (let y = y0; y < Math.min(h, y1); y++) for (let x = x0; x < Math.min(w, x1); x++) a[y * w + x] = k % 3 ? v : ((x / h * 60 | 0) & 1) * .8 + .1; }
    return a.map(v => Math.max(0, Math.min(1, v)));
}
const PICTURES = { scene, halves: (w, h) => new Float32Array(w * h).map((_, i) => i % w >= w / 2 ? .9 : .1), black: (w, h) => new Float32Array(w * h), nan: (w, h) => new Float32Array(w * h).fill(NaN) };
function shrink(a, w, h, W, H) { const o = new Float32Array(W * H); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { let s = 0, n = 0; for (let j = Math.floor(y * h / H); j < Math.max(Math.floor(y * h / H) + 1, Math.floor((y + 1) * h / H)); j++) for (let i = Math.floor(x * w / W); i < Math.max(Math.floor(x * w / W) + 1, Math.floor((x + 1) * w / W)); i++) { s += a[j * w + i]; n++; } o[y * W + x] = s / n; } return o; }
const halved = (a, w, h) => { const W = w >> 1, H = h >> 1, o = new Float32Array(W * H); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const k = 2 * y * w + 2 * x; o[y * W + x] = (a[k] + a[k + 1] + a[k + w] + a[k + w + 1]) / 4; } return o; };
function wrapped(t, x, y) { x *= 256; y *= 256; x -= .5; y -= .5; const i = Math.floor(x), j = Math.floor(y), u = x - i, v = y - j, at = (a, b) => t[((b % 256) + 256) % 256 * 256 + ((a % 256) + 256) % 256]; return (at(i, j) * (1 - u) + at(i + 1, j) * u) * (1 - v) + (at(i, j + 1) * (1 - u) + at(i + 1, j + 1) * u) * v; }

class Water {                                        // splat(), strokes(), height() and light() of the spike
    constructor(w, h, tile, pic) {
        this.w = w; this.h = h; const F = () => new Float32Array(w * h); this.S = F(); this.G = F(); this.B = F(); this.film = F(); this.z = F(); this.out = F(); this.ox = F(); this.oy = F();
        this.rough = F(); for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) this.rough[y * w + x] = wrapped(tile, (x + .5) / h, (y + .5) / h);
        this.show(pic);
    }
    show(pic) { this.P = [pic]; let a = pic, W = this.w, H = this.h; for (let k = 0; k < 3; k++) { a = halved(a, W, H); W >>= 1; H >>= 1; this.P.push(a); } }
    each(x0, y0, x1, y1, f) { const { w, h } = this; for (let y = Math.max(0, Math.floor(y0 * h - 1)); y < Math.min(h, y1 * h + 1); y++) for (let x = Math.max(0, Math.floor(x0 * h - 1)); x < Math.min(w, x1 * h + 1); x++) f(y * w + x, (x + .5) / h, (y + .5) / h); }
    step(D, n, o, dt, wipe, clear) {
        const { S, G, B, film, rough, z } = this, ga = Math.hypot(o.gx, o.gy), rc = RC * o.size, path = Math.max(.05, 1.5 * dt), q0 = Math.sqrt(.3);
        S.fill(0); G.fill(0); B.fill(0); if (clear) film.fill(0);
        for (let i = 0; i < n; i++) {
            const d = i * 12, X = D[d], Y = D[d + 1], vx = D[d + 2], vy = D[d + 3], r = Math.cbrt(D[d + 4]), l = Math.hypot(D[d + 6], D[d + 7]), e = Math.exp(l), an = .5 * Math.atan2(D[d + 7], D[d + 6]), c = Math.cos(an), s = Math.sin(an), sp = Math.hypot(vx, vy), sag = Math.min(.5, .28 * (r / rc) ** 2 + .35 * sp) * (c * o.gx + s * o.gy) / ga, q = 1.49 * r, b = q * e * 1.8;
            this.each(X - b, Y - b, X + b, Y + b, (k, x, y) => { const u = (c * (x - X) + s * (y - Y)) / q / e, v = (-s * (x - X) + c * (y - Y)) / q * e / Math.max(1 + 1.5 * sag * u, .3), g = 1 - u * u - v * v; if (g > 0) { S[k] += g * g; G[k] += g * g * r; } });
            if (sp < .03) continue;
            const w = .8 * r / e, ex = -path * vx, ey = -path * vy, L = ex * ex + ey * ey;
            this.each(Math.min(X, X + ex) - w, Math.min(Y, Y + ey) - w, Math.max(X, X + ex) + w, Math.max(Y, Y + ey) + w, (k, x, y) => { const t = Math.max(0, Math.min(1, ((x - X) * ex + (y - Y) * ey) / L)), g = 1 - ((x - X - t * ex) ** 2 + (y - Y - t * ey) ** 2) / (w * w); if (g > 0) B[k] += .35 * r * g; });
        }
        if (wipe && wipe.r) { const { x0, y0, x1, y1, r } = wipe, ex = x1 - x0, ey = y1 - y0; this.each(0, 0, this.w / this.h, 1, (k, x, y) => { const t = Math.max(0, Math.min(1, ((x - x0) * ex + (y - y0) * ey) / (ex * ex + ey * ey + 1e-12))); film[k] = Math.min(film[k], .02 * Math.max(0, Math.min(1, (Math.hypot(x - x0 - t * ex, y - y0 - t * ey) - r) / .045))); }); }
        for (let k = 0; k < S.length; k++) {
            const f = Math.max(Math.max(film[k], B[k]) * (1 - 1.2 * dt) - dt * .004 * o.size * (1 + .45 * rough[k]), 0), q = q0 + .05 * rough[k], g = S[k] > .05 ? Math.max(0, Math.min(1.3, (Math.sqrt(S[k]) - q) / (1 - q))) * G[k] / S[k] : 0;
            film[k] = f; z[k] = Math.max(f, g);
        }
    }
    view(lens = 1, edge = .5) {
        const { w, h, z, ox, oy, out, P } = this, X = x => Math.max(0, Math.min(w - 1, x)), Y = y => Math.max(0, Math.min(h - 1, y)), F = .13 * lens * h;
        const tap = (n, x, y) => { const s = 2 ** n, W = w >> n, H = h >> n, a = P[n]; const fold = (v, m) => Math.max(0, Math.min(m - 1, v < 0 ? -v : v > m - 1 ? 2 * (m - 1) - v : v)); x = fold(x / s - .5, W); y = fold(y / s - .5, H); const i = x | 0, j = y | 0, u = x - i, v = y - j, i1 = Math.min(W - 1, i + 1), j1 = Math.min(H - 1, j + 1); return (a[j * W + i] * (1 - u) + a[j * W + i1] * u) * (1 - v) + (a[j1 * W + i] * (1 - u) + a[j1 * W + i1] * u) * v; };
        for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const k = y * w + x; ox[k] = oy[k] = 0; if (z[k] > 0) { const a = (z[y * w + X(x + 1)] - z[y * w + X(x - 1)]) * h / 2, b = (z[Y(y + 1) * w + x] - z[Y(y - 1) * w + x]) * h / 2, q = 1.3 / (1 + .3 * Math.hypot(a, b)); ox[k] = a * q; oy[k] = b * q; } }
        for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
            const k = y * w + x; if (z[k] <= 0) { out[k] = P[0][k]; continue; }
            const l = y * w + X(x - 1), r = y * w + X(x + 1), u = Y(y - 1) * w + x, d = Y(y + 1) * w + x, j = 1 + F * .5 * Math.max(Math.hypot(ox[r] - ox[l], oy[r] - oy[l]), Math.hypot(ox[d] - ox[u], oy[d] - oy[u]));
            const lv = Math.max(0, Math.min(2.999, Math.log2(j) - .7)), n = Math.floor(lv), f = lv - n, a = Math.min(1, z[k] * h / 1.5), e = Math.hypot(ox[k], oy[k]), q = Math.max(0, Math.min(1, (e - .5) / 1.5)), dim = (1 - .3 * Math.max(0, Math.min(1, (e - 1.2) / .8))) * (1 - edge * .83 * q * q * (3 - 2 * q)), sx = x + .5 + F * ox[k], sy = y + .5 + F * oy[k];
            out[k] = P[0][k] * (1 - a) + a * dim * (tap(n, sx, sy) * (1 - f) + tap(n + 1, sx, sy) * f);
        }
        return out;
    }
}

// ---- the whole script ----

function cover(D, n, x0, x1, y0, y1) { let s = 0; for (let i = 0; i < n; i++) { const d = i * 12; if (D[d] >= x0 && D[d] < x1 && D[d + 1] >= y0 && D[d + 1] < y1) s += Math.cbrt(D[d + 4]) ** 2; } return Math.PI * s / (x1 - x0) / (y1 - y0); }
function look(P, A, strip) {                         // [drops, cover, running, water error, cover left half, right half, cover of the strip]
    const D = P.D, n = P.count; let run = 0, w = P.hold[0];
    for (let i = 0; i < n; i++) { run += D[i * 12 + 9]; w += D[i * 12 + 4] + D[i * 12 + 5]; }
    return [n, cover(D, n, 0, A, 0, 1), run, Math.abs(P.water[0] - P.water[1] - P.water[2] - w) / Math.max(P.water[0], 1e-9), cover(D, n, 0, A / 2, 0, 1), cover(D, n, A / 2, A, 0, 1), strip ? cover(D, n, .17 * A, .84 * A, ...strip) : 0];
}
function play(q) {
    const A = Math.round(720 * q.aspect) / 720, clock = { t: 5000 }, frames = Math.round(q.secs * q.fps), at = {}, H = q.h || 360, W = Math.round(H * A), gw = Math.round(54 * A);
    for (const s in q.at || {}) at[Math.round(s * q.fps)] = q.at[s];
    const film = q.frames ? new Uint8Array(fs.readFileSync(q.frames)) : null, still = k => Float32Array.from(film.subarray(k * W * H, (k + 1) * W * H), v => v / 255), pic = film ? still(0) : PICTURES[q.picture || "scene"](W, H), small = shrink(pic, W, H, gw, 54), draws = q.twin !== undefined || q.save;
    const make = () => { const m = load(clock, q.seed || 7), b = m.box; for (const k in q.set || {}) if (typeof b[k] === "function") b[k](q.set[k]); b.dim(Math.round(1080 * A), 1080); m.pic = new m.JitterMatrix(4, "float32", gw, 54); for (let i = 0; i < small.length; i++) m.pic.data[i * 4 + 1] = small[i]; if (draws) m.water = new Water(W, H, m.reg[m.out.find(z => z[0] === 4)[2]].data.filter((_, i) => i % 4 === 1), pic); return m; };
    const me = make(), twin = q.twin !== undefined ? make() : null, res = { rows: [], diff: [], bad: 0, most: 0, ms: 0, corners: 0 }, times = [], from = q.save ? frames - 6 * q.fps : q.twin * q.fps - 2.5 * q.fps;
    const look1 = { lens: 1, edge: .5, ...q.look };
    for (let f = 1; f <= frames; f++) {
        clock.t += 1000 / q.fps;
        for (const [name, ...z] of at[f] || []) me.box[name](...z);
        if (q.wipe) { const t = (f / q.fps - q.wipe[0]) / (q.wipe[1] - q.wipe[0]); if (t >= 0 && t <= 1) me.box.finger(.11 + .79 * t, q.wipe[2] + q.wipe[3] * Math.sin(7 * t)); else if (t > 1) me.box.lift(); }
        for (const m of twin ? [me, twin] : [me]) {
            m.box.jit_matrix(m.pic.name); m.out.length = 0;
            const t0 = process.hrtime.bigint(); m.box.bang(); if (m === me) times.push(Number(process.hrtime.bigint() - t0) / 1e6);
            if (draws && f > from) { const say = n => { const z = m.out.find(y => y[0] === 5 && y[2] === n); return z && z[3]; }, S = m.box.K.state(); m.water.step(S.pane.D, S.pane.count, S.o, say("frame_dt"), say("wipe_r") && { x0: say("wipe_ax"), y0: say("wipe_ay"), x1: say("wipe_bx"), y1: say("wipe_by"), r: say("wipe_r") }, say("film_clear")); m.last = { dt: say("frame_dt") }; }
        }
        const S = me.box.K.state(), P = S.pane;
        res.most = Math.max(res.most, P.count); res.corners = Math.max(res.corners, S.sheets[0].corners);
        for (const [o, m, n, a, b] of me.out) if (o === 6) res.timing = [n, a, b];
        for (let i = 0; i < P.count * 12; i++) if (!Number.isFinite(P.D[i])) { res.bad++; break; }
        if (f % Math.round(q.fps / 2) === 0) {
            for (const z of S.sheets) {
                if (z.V.length !== z.room * 3) res.bad++;
                for (let i = 0; i < z.V.length; i++) if (!Number.isFinite(z.V[i]) || (i >= z.corners * 3 && z.V[i])) { res.bad++; break; }
                for (let i = 0; i < z.corners * 4; i++) if (!Number.isFinite(z.C[i]) || !(Math.abs(z.T[i >> 1] - .5) <= .5)) { res.bad++; break; }
            }
        }
        if (f % Math.round(q.fps / 10) === 0) res.rows.push(look(P, A, q.strip));
        if (twin && f > q.twin * q.fps && f % Math.round(q.fps / 30) === 0) {
            if (film) { const a = still(Math.min(film.length / W / H - 1, res.diff.length)); me.water.show(a); twin.water.show(a); }
            const a = me.water.view(look1.lens, look1.edge), b = twin.water.view(look1.lens, look1.edge); let d = 0, m = 0, s = 0; for (let i = 0; i < a.length; i++) { d += (a[i] - b[i]) ** 2; m += b[i]; s += b[i] * b[i]; }
            m /= a.length; res.diff.push(Math.sqrt(d / a.length / (s / a.length - m * m)));
        }
        if (q.save && f === frames - 1) me.before = me.water.film.slice();
    }
    times.sort((a, b) => a - b); res.ms = times[times.length >> 1]; res.worst = times[Math.floor(.99 * times.length)];
    if (q.save) {
        const S = me.box.K.state(), g = me.water, Z = S.sheets, F = a => Buffer.from(Float32Array.from(a).buffer);
        const sent = o => { me.out.length = 0; me.box.sendPictures(); return me.reg[me.out.find(z => z[0] === o)[2]].data; };
        g.view(look1.lens, look1.edge);
        fs.writeFileSync(q.save, Buffer.concat([...Z.flatMap(z => [F(z.V.subarray(0, z.corners * 3)), F(z.T.subarray(0, z.corners * 2)), F(z.C.subarray(0, z.corners * 4))]), F(sent(3)), F(sent(11)), F(sent(4).filter((_, i) => i % 4 === 1)), F(pic), F(me.before), F(g.S), F(g.G), F(g.B), F(g.film), F(g.z), F(g.out)]));
        res.sizes = [Z[0].corners, W, H, Z[1].corners]; res.dt = me.last.dt; res.size = S.o.size; res.drops = Array.from(S.pane.D.subarray(0, S.pane.count * 12));
    }
    return res;
}
const arg = process.argv[2], q = JSON.parse(arg[0] === "{" ? arg : fs.readFileSync(arg, "utf8"));
process.stdout.write(JSON.stringify({ same, play }[q.do](q)));
