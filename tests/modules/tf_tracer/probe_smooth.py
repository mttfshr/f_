"""T003a: can story 3 pass with a slower f_nematic or with the grid smoothed over time? A record, not a test.
Limit, set before the first run (2026-12-30): between one frame and the next, at most 1% of dots move more than 2% of the
frame height. (A dot's own travel at the default speed is about 0.4% a frame.) Every frame is read and retraced.
Run: uv run --no-project --with numpy --with pillow python3 tests/modules/tf_tracer/probe_smooth.py"""
import copy

import numpy as np
from PIL import Image

import probe_moving as pm
from probe_moving import nm, tm, tt

TAUS = (1, 5, 20, 60)             # frames; 1 is no smoothing
FRAMES, AT = 300, range(180, 300, 15)
SEEDS = [(x, y) for x in (0.2, 0.5, 0.8) for y in (0.25, 0.75)]


def with_m(grid, m, tr):
    g = copy.copy(grid)
    g.m, g.valid = m, tr > 1e-6
    g.mr, g.mi, g.t = m.real.tolist(), m.imag.tolist(), tr.tolist()
    return g


def smoothed(raws):
    """For each tau, [(grid at t, grid at t + 1)] for t in AT, from a one-pole average of m and trace on the grid."""
    state, keep, pairs = {}, {}, {k: [] for k in TAUS}
    for f, raw in enumerate(raws):
        g = tm.Grid(raw, 96)
        for k in TAUS:
            m, tr = state.get(k, (g.m, g.tr))
            state[k] = (m + (g.m - m) / k, tr + (g.tr - tr) / k)
            if f in AT:
                keep[k] = with_m(g, *state[k])
            elif f - 1 in AT:
                pairs[k].append((keep[k], with_m(g, *state[k])))
    return pairs


def report(name, pairs):
    n = 0
    jumps = []
    for g0, g1 in pairs:
        a, _, _, _, j, e = pm.compare(g0, g1, SEEDS)
        n += a
        jumps += j + e
    jumps = np.array(jumps)
    over = 100 * np.mean(jumps > 0.02) if len(jumps) else 0.0
    print(f"  {name}: {n / len(pairs):5.1f} singularities, {over:5.1f}% of dots over 2% (median {np.median(jumps) * 100:.2f}, "
          f"p95 {np.percentile(jumps, 95) * 100:.2f}, max {jumps.max() * 100:.1f}) -> {'PASS' if over <= 1 else 'fail'}", flush=True)


def nematic_raws(rate, scale):
    sim = nm.Nematic(128, scale / 128)
    q = nm.seed_noise(128, 1)
    q, _ = nm.run_C(sim, q, 0.2, 100.0, 2.0, 0.0, clamp=True)
    for f in range(FRAMES):
        if f <= AT[-1] + 1:
            yield nm.emit_raw(q)
        q = nm.contain(sim.step_C(q, nm.dt_eff(rate, 2.0, 0.0), 2.0, 0.0)[0])


def picture_raws(path, pan):
    """A live picture: fresh noise of 1/255 every frame, panning `pan` pixels a frame."""
    rng = np.random.default_rng(3)
    img = np.asarray(Image.open(path).convert("RGB").resize((640, 360)), np.float32) / 255
    for f in range(AT[-1] + 2):
        t = np.ones((360, 640, 4), np.float32)
        x = f * pan
        moved = img if not pan else (1 - x % 1) * np.roll(img, int(x), 1) + (x % 1) * np.roll(img, int(x) + 1, 1)
        t[..., :3] = np.clip(moved + rng.normal(0, 1 / 255, img.shape), 0, 1)
        a = tt.stage_a(t)
        yield tt.stage_c(tt.stage_b(tt.stage_b(a, 12, 0, r_max=16), 12, 1, r_max=16))[0]


if __name__ == "__main__":
    for scale in (64,):
        for rate in (0.2, 0.05, 0.02, 0.005):
            print(f"f_nematic mirror, scale {scale}, rate {rate}")
            for k, p in smoothed(nematic_raws(rate, scale)).items():
                report(f"smoothing {k:2d} frames", p)
    for pan in (0.0, 0.25):
        print(f"f_tf_tensormap mirror, still 'leaves', radius 12, noise every frame, pan {pan} px a frame")
        for k, p in smoothed(picture_raws(pm.ROOT / "package/media/stills/f_still_leaves.png", pan)).items():
            report(f"smoothing {k:2d} frames", p)
