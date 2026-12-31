"""T008: grid size for outlines. Runs the Drift scratch script (scratch/tracer/drift_motion.js, local) under node on
T005's made frames at four grid sizes and measures where the dots are against the true edges. A record, not a test.
Run: uv run --no-project --with numpy --with scipy python3 tests/modules/tf_tracer/probe_drift_grid.py"""
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from scipy import ndimage

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(HERE))
import probe_motion as p  # noqa: E402

SIZES = (96, 128, 192, 256)
FIRST, LAST = 90, 390          # frames: walking 3 to 9 s, then standing to 13 s
NEAR = 8                       # pixels at 720p

# drift_motion.js as a plain function (fast globals), one field read per two drawn frames: 30 reads, 60 frames a second.
NODE = r"""
const fs = require('fs');
const [script, dir, gw, gh, motion] = process.argv.slice(2);
const cap = new Float32Array(fs.readFileSync(`${dir}/cap${gw}.bin`).buffer), N = gw * gh * 4;
let at = 0, now = 1000;
class M { constructor() { this.name = 'm'; this.planecount = 4; this.type = 'float32'; this.dim = [+gw, +gh]; }
  copymatrixtoarray(a) { a.set(cap.subarray(at * N, (at + 1) * N)); } copyarraytomatrix() {} }
const s = new Function('JitterMatrix', 'outlet', 'Date', 'var autowatch, outlets;' + fs.readFileSync(script, 'utf8')
  + ';return {cap, bang, dim, motion, setLong: v => { LONG = v; }, dots: () => [X, Y, AGE, END, N, total]};')
  (M, () => {}, { now: () => now });
let seed = 1; Math.random = () => (seed = seed * 16807 % 2147483647) / 2147483647;
s.setLong(Math.max(+gw, +gh)); s.dim(1280, 720); s.motion(+motion);
const frames = cap.length / N, out = []; let tBang = 0, tCap = 0, n = 0;
for (at = 0; at < frames; at++) {
  let t = performance.now(); s.cap('jit_matrix', 'x'); const c = performance.now() - t;
  for (let k = 0; k < 2; k++) {
    now += 1000 / 60; t = performance.now(); s.bang(); const b = performance.now() - t;
    if (at >= 60) { tBang += b; n++; }
  }
  if (at >= 60) tCap += c;
  if (at >= 60 && at % 10 === 0) {
    const [X, Y, AGE, END, count] = s.dots(), alive = [];
    for (let i = 0; i < count; i++) if (AGE[i] < END[i]) alive.push(X[i] * 720, Y[i] * 720);
    out.push({ at, alive });
  }
}
console.log(JSON.stringify({ out, bang: tBang / n, cap: tCap / (n / 2) }));
"""


def flat_background(rng):
    """probe_motion's room without its soft texture, so that every edge in it is a known one."""
    rng.random((p.H // 16 + 1, p.W // 16 + 1))                     # same noise sequence afterwards
    b = np.full((p.H, p.W), 0.45, np.float32)
    b[80:330, 120:380], b[200:720, 900:960], b[420:440, 0:600] = 0.75, 0.15, 0.7
    for x in range(1020, 1260, 24):
        b[60:380, x:x + 10] = 0.65
    return b


def true_edges(mask_x):
    """Strong edges of the frame without noise, at the render size."""
    back = p.background(np.random.default_rng(0))
    if mask_x is not None:
        mask, look = p.person(mask_x)
        back[mask] = look[mask]
    return np.hypot(ndimage.sobel(back, 1), ndimage.sobel(back, 0)) > 0.2


def main():
    import json
    if "--textured" not in sys.argv:
        p.background = flat_background
    full = []
    frames = [f for k, f in enumerate(p.made_frames(2, full)) if FIRST <= k < LAST]
    tmp = Path(tempfile.mkdtemp())
    (tmp / "run.js").write_text(NODE)
    edges = {}
    print(f"{len(frames)} made frames (noise 2/255), 3,000 dots asked. Distances in pixels at 1280 x 720.")
    print("grid      motion  dots  median  90%   within 8 px of a dot: all edges / person   read ms  frame ms (node)")
    for size in SIZES:
        p.GW, p.GH = size, round(size * 9 / 16)
        field, lum = p.grids(frames)
        planes = np.stack([lum, field[:, 0], field[:, 2] * 0.5 + 0.5, field[:, 1]], -1)
        planes.astype(np.float32).tofile(tmp / f"cap{p.GW}.bin")
        for motion in (0, 1):
            r = json.loads(subprocess.check_output(["node", str(tmp / "run.js"), str(ROOT / "scratch/tracer/drift_motion.js"),
                                                    str(tmp), str(p.GW), str(p.GH), str(motion)]))
            dist, cover, person, count = [], [], [], []
            for shot in r["out"]:
                k = FIRST + shot["at"]
                x = p.made_x(k / p.FPS)
                if k not in edges:
                    e = true_edges(x)
                    edges[k] = e, ndimage.distance_transform_edt(~e)
                e, d = edges[k]
                xy = np.array(shot["alive"]).reshape(-1, 2)
                count.append(len(xy))
                if not len(xy):
                    continue
                ix, iy = np.clip(xy[:, 0].astype(int), 0, p.W - 1), np.clip(xy[:, 1].astype(int), 0, p.H - 1)
                dist.append(d[iy, ix])
                dots = np.ones((p.H, p.W), bool)
                dots[iy, ix] = False
                near = ndimage.distance_transform_edt(dots) <= NEAR
                cover.append(near[e].mean())
                if x is not None:
                    rim = e & ndimage.binary_dilation(p.person(x)[0], iterations=3)
                    person.append(near[rim].mean())
            dist = np.concatenate(dist)
            print(f"{p.GW}x{p.GH:<5} {motion:>5}  {np.mean(count):5.0f}  {np.median(dist):5.1f}  {np.percentile(dist, 90):5.1f}"
                  f"   {np.mean(cover):.2f} / {np.mean(person):.2f}{'':22}{r['cap']:.2f}     {r['bang']:.2f}")


if __name__ == "__main__":
    main()
