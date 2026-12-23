// Can branches seeking light run in a script each frame? 2026-12-22, Claude, offline, Node (not Max). Same rules as light_branches_spike.py; ours.
// The slow part is finding each waiting point's nearest segment. Here a point searches a grid once, remembers the answer, and after that only checks new segments.
// LIMITS, written before the first run: S1 same branches as the NumPy mirror: segment count within 2% on every clip (median over frames).
//   S2 time per frame, growth plus line list: median at most 4 ms, 99th percentile at most 8 ms (a 60 fps frame is 16.7 ms and Max does other work in it).
// Inputs and the mirror's counts come from: ideas/light_branches_spike.py export. Run: node ideas/light_branches_speed.js
// Everything sits inside one function: Max's v8 treats top-level names as globals, which made growing_line.md's first patch about 10 times slower.
(function (Math, Float32Array, Float64Array, Int32Array, Uint8Array) {
const fs = require("fs"), DIR = "scratch/experiments/look/speed/", A = 16 / 9, CAP = 16000, D = .0085, KD = .0125, W = 160, H = 90, WAIT = .15, RUNS = 3, LAG = .1, CELL = .025, GW = Math.ceil(A / CELL), GH = Math.ceil(1 / CELL);
const raw = n => { const b = fs.readFileSync(DIR + n); return b.buffer.slice(b.byteOffset, b.byteOffset + b.length); };
const T = new Float64Array(raw("points.bin")), M = T.length / 3, tx = T.subarray(0, M), ty = T.subarray(M, 2 * M), lev = T.subarray(2 * M);
class Tree {
  constructor(roots, speed) {
    const F = () => new Float64Array(CAP), I = v => new Int32Array(CAP).fill(v);
    Object.assign(this, { speed, px: F(), py: F(), age: F(), idle: F(), par: I(-1), kids: I(0), depth: I(0), live: new Uint8Array(CAP), pull: new Uint8Array(CAP), hold: new Uint8Array(CAP), first: I(-1), sib: I(-1), head: new Int32Array(GW * GH).fill(-1), next: I(-1), prev: I(-1),
      gx: F(), gy: F(), nd: F(), nt: I(-1), cnt: F(), lit: new Uint8Array(M), cover: new Int32Array(M).fill(-1), near: new Int32Array(M).fill(-1), dist: new Float64Array(M), wait: new Int32Array(M), p: null, free: I(0), top: roots.length, n: roots.length, out: new Float32Array(CAP * 6), order: I(0), bucket: new Int32Array(CAP + 2), fresh: I(0) });
    for (let i = 0; i < CAP; i++) this.free[i] = CAP - 1 - i; this.nf = CAP - roots.length; roots.forEach(([x, y], n) => { this.px[n] = x; this.py[n] = y; this.live[n] = 1; this.put(n); });
  }
  cell(n) { return Math.min(Math.max(Math.floor(this.py[n] / CELL), 0), GH - 1) * GW + Math.min(Math.max(Math.floor(this.px[n] / CELL), 0), GW - 1); }
  put(n) { const c = this.cell(n), h = this.head[c]; this.next[n] = h; this.prev[n] = -1; if (h >= 0) this.prev[h] = n; this.head[c] = n; }
  cut(n) { const a = this.prev[n], b = this.next[n]; if (a >= 0) this.next[a] = b; else this.head[this.cell(n)] = b; if (b >= 0) this.prev[b] = a; }
  search(t) {                                                                       // rings of cells outward until nothing closer can exist
    const { px, py, head, next } = this, x = tx[t], y = ty[t], cx = Math.min(Math.floor(x / CELL), GW - 1), cy = Math.min(Math.floor(y / CELL), GH - 1), inn = Math.min(x - cx * CELL, (cx + 1) * CELL - x, y - cy * CELL, (cy + 1) * CELL - y); let b = 1e9, bi = -1;
    for (let r = 0; r < GW + GH; r++) {
      if (bi >= 0 && r > 0 && (inn + (r - 1) * CELL) ** 2 > b) break;
      for (let j = Math.max(cy - r, 0); j <= Math.min(cy + r, GH - 1); j++) { const edge = j === cy - r || j === cy + r, st = edge || r === 0 ? 1 : 2 * r; for (let i = cx - r; i <= cx + r; i += st) { if (i < 0 || i >= GW) continue; for (let n = head[j * GW + i]; n >= 0; n = next[n]) { const d = (px[n] - x) ** 2 + (py[n] - y) ** 2; if (d < b || (d === b && n < bi)) { b = d; bi = n; } } } }
    }
    this.near[t] = bi; this.dist[t] = b;
  }
  step(img, off) {
    const s = this, { px, py, par, kids, age, live, pull, idle, lit, cover, near, dist, wait, gx, gy, nd, nt, first, sib, hold, fresh } = s;
    if (!s.p) { s.p = new Float32Array(W * H); for (let i = 0; i < W * H; i++) s.p[i] = img[off + i]; } else { const k = 1 - Math.exp(-1 / 30 / LAG); for (let i = 0; i < W * H; i++) s.p[i] += k * (img[off + i] - s.p[i]); }
    let nw = 0;
    for (let t = 0; t < M; t++) {
      const x = Math.min(Math.max(tx[t] * 90 - .5, 0), W - 1), y = Math.min(Math.max(ty[t] * 90 - .5, 0), H - 1), i = Math.min(x | 0, W - 2), j = Math.min(y | 0, H - 2), u = x - i, v = y - j, o = j * W + i;
      const b = (s.p[o] * (1 - u) + s.p[o + 1] * u) * (1 - v) + (s.p[o + W] * (1 - u) + s.p[o + W + 1] * u) * v; lit[t] = b > lev[t] - .06 * lit[t] ? 1 : 0;
      if (lit[t] && cover[t] < 0) { if (near[t] < 0 || !live[near[t]]) s.search(t); wait[nw++] = t; } else near[t] = -1;
    }
    for (let n = 0; n < s.top; n++) if (live[n]) age[n] += 1 / 30;
    for (let q = 0; q < s.speed; q++) {
      const top = s.top; gx.fill(0, 0, top); gy.fill(0, 0, top); nd.fill(1e9, 0, top); nt.fill(-1, 0, top); pull.fill(0); let k = 0, nfresh = 0;
      for (let a = 0; a < nw; a++) {
        const t = wait[a], n = near[t]; if (dist[t] < KD * KD) { cover[t] = n; near[t] = -1; continue; } wait[k++] = t;
        const r = Math.sqrt(dist[t]); gx[n] += (tx[t] - px[n]) / r; gy[n] += (ty[t] - py[n]) / r; pull[n] = 1; if (dist[t] < nd[n]) { nd[n] = dist[t]; nt[n] = t; }
      }
      nw = k;
      for (let n = 0; n < top; n++) {
        if (nt[n] < 0) continue;
        for (let z = 0; z < 2; z++) {
          const a = z ? tx[nt[n]] - px[n] : gx[n], b = z ? ty[nt[n]] - py[n] : gy[n], m = Math.hypot(a, b); if (m < 1e-9) continue;
          const x = px[n] + D * a / m, y = py[n] + D * b / m; let ok = true; for (let c = first[n]; c >= 0; c = sib[c]) if ((px[c] - x) ** 2 + (py[c] - y) ** 2 < (.5 * D) ** 2) { ok = false; break; }
          if (ok && s.nf > 0) { const c = s.free[--s.nf]; px[c] = x; py[c] = y; par[c] = n; kids[c] = 0; age[c] = 0; s.depth[c] = s.depth[n] + 1; live[c] = 1; kids[n]++; sib[c] = first[n]; first[n] = c; first[c] = -1; s.put(c); fresh[nfresh++] = c; if (c >= s.top) s.top = c + 1; s.n++; break; }
        }
      }
      for (let a = 0; a < nw; a++) { const t = wait[a], x = tx[t], y = ty[t]; let b = dist[t], bi = near[t]; for (let i = 0; i < nfresh; i++) { const c = fresh[i], d = (px[c] - x) ** 2 + (py[c] - y) ** 2; if (d < b || (d === b && c < bi)) { b = d; bi = c; } } dist[t] = b; near[t] = bi; }
    }
    hold.fill(0); for (let t = 0; t < M; t++) if (cover[t] >= 0 && lit[t]) hold[cover[t]] = 1;
    for (let q = 0; q < RUNS; q++) for (let n = 0; n < s.top; n++) {
      if (!live[n] || kids[n] || par[n] < 0) continue; if (hold[n] || pull[n]) { idle[n] = 0; continue; } idle[n] += 1 / 30 / RUNS;
      if (idle[n] > WAIT) { live[n] = 0; idle[n] = 0; const p = par[n]; kids[p]--; idle[p] = WAIT; let c = first[p]; if (c === n) first[p] = sib[n]; else { while (sib[c] !== n) c = sib[c]; sib[c] = sib[n]; } s.cut(n); s.free[s.nf++] = n; s.n--; }
    }
    for (let t = 0; t < M; t++) if (cover[t] >= 0 && !live[cover[t]]) cover[t] = -1;
    while (s.top > 1 && !live[s.top - 1]) s.top--;
  }
  lines() {                                                                         // two ends, width and brightness for every segment; width needs the tips each one carries
    const { px, py, par, kids, age, live, depth, cnt, order, bucket, out, top } = this; let mx = 0; bucket.fill(0); for (let n = 0; n < top; n++) if (live[n]) { bucket[depth[n] + 1]++; if (depth[n] > mx) mx = depth[n]; } for (let i = 1; i <= mx + 1; i++) bucket[i] += bucket[i - 1];
    let m = 0; for (let n = 0; n < top; n++) if (live[n]) { order[bucket[depth[n]]++] = n; cnt[n] = kids[n] ? 0 : 1; m++; } for (let i = m - 1; i >= 0; i--) { const n = order[i]; if (par[n] >= 0) cnt[par[n]] += cnt[n]; }
    let o = 0; for (let i = 0; i < m; i++) { const n = order[i], p = par[n]; if (p < 0) continue; out[o++] = px[p]; out[o++] = py[p]; out[o++] = px[n]; out[o++] = py[n]; out[o++] = Math.min(.45 + .16 * Math.sqrt(cnt[n]), 3.5); out[o++] = .45 + .55 * Math.exp(-age[n] / 1.5); } return o / 6;
  }
}
const FIVE = [[.2, .99], [.6, .99], [.89, .99], [1.2, .99], [1.6, .99]];
for (const name of ["light", "camera", "handheld", "flashes"]) {
  const img = new Float32Array(raw(name + ".bin")), ref = new Int32Array(raw(name + "_n.bin")), N = img.length / W / H; let S, time;
  for (let rep = 0; rep < 2; rep++) { S = new Tree(FIVE, 4); time = []; var off = []; for (let i = 0; i < N; i++) { const a = performance.now(); S.step(img, i * W * H); S.lines(); time.push(performance.now() - a); off.push(Math.abs(S.n - ref[i]) / ref[i]); } if (!rep) var cold = Math.max(...time); }
  const q = (a, f) => [...a].sort((x, y) => x - y)[Math.min(Math.floor(f * a.length), a.length - 1)], md = q(time, .5), p99 = q(time, .99), d = q(off, .5);
  console.log(`${name.padEnd(9)} segments up to ${Math.max(...ref)} | S1 differs from the mirror by ${(100 * d).toFixed(2)}% (worst frame ${(100 * Math.max(...off)).toFixed(1)}%) ${d <= .02 ? "ok" : "FAIL"} | S2 median ${md.toFixed(2)} ms, 99th ${p99.toFixed(2)} ms, worst ${Math.max(...time).toFixed(2)} ms, worst from a cold start ${cold.toFixed(2)} ms ${md <= 4 && p99 <= 8 ? "ok" : "FAIL"}`);
}
})(Math, Float32Array, Float64Array, Int32Array, Uint8Array);
