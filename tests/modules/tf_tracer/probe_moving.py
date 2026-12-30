"""T002: moving and picture fields. How many singularities, how many survive from one read to the next, and how far the dots
jump when the paths are traced again. A record, not a test.
Run: uv run --no-project --with numpy --with pillow python3 tests/modules/tf_tracer/probe_moving.py"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path[:0] = [str(HERE), str(HERE.parent / "nematic"), str(HERE.parent / "tf_tensormap"), str(HERE.parents[1] / "lib")]
import nematic_mirror as nm  # noqa: E402
import tf_tensormap_mirror as tt  # noqa: E402
import tracer_mirror as tm  # noqa: E402

MATCH = 0.05          # frame heights: the same singularity on the next read


def match(a, b):
    """{index in a: index in b}, nearest of the same sign within MATCH, one to one."""
    pairs = sorted((np.hypot(p[0] - q[0], p[1] - q[1]), i, j) for i, p in enumerate(a) for j, q in enumerate(b) if p[2] == q[2])
    out, used = {}, set()
    for d, i, j in pairs:
        if d < MATCH and i not in out and j not in used:
            out[i] = j
            used.add(j)
    return out


def paths_of(g, sing):
    out = []
    for i, s in enumerate(sing):
        for phi in g.exits(s):
            out.append((i, phi, tm.from_exit(g, sing, i, phi)[0]))
    return out


def compare(g0, g1, seeds):
    """Dot movement between two reads, frame heights, for singularity lines and for lines through fixed seeds."""
    s0, s1 = g0.singularities(), g1.singularities()
    m = match(s0, s1)
    p0, p1 = paths_of(g0, s0), paths_of(g1, s1)
    jumps, lost = [], 0
    for i, phi, a in p0:
        near = [(abs(np.angle(np.exp(1j * (phi - psi)))), k) for k, (j, psi, _) in enumerate(p1) if m.get(i) == j]
        if not near or min(near)[0] > np.radians(45):
            lost += 1
            continue
        b = p1[min(near)[1]][2]
        jumps += list(np.hypot(*(tm.dots(a, 0.13) - tm.dots(b, 0.13)).T))
    extra = []
    for x, y in seeds:
        a, b = tm.through(g0, s0, x, y), tm.through(g1, s1, x, y)
        # the direction a line comes out in is arbitrary: take the nearer of the two ways round
        extra += list(min((np.hypot(*(tm.dots(a, 0.13) - tm.dots(c, 0.13)).T) for c in (b, b[::-1])), key=np.sum))
    return len(s0), len(m), len(p0), lost, jumps, extra


def stats(v):
    return f"median {np.median(v) * 100:.2f}, p95 {np.percentile(v, 95) * 100:.2f}, max {max(v) * 100:.1f}" if v else "none"


def report(name, pairs, seeds):
    n = found = lines = lost = 0
    jumps, extra = [], []
    for g0, g1 in pairs:
        a, b, c, d, j, e = compare(g0, g1, seeds)
        n, found, lines, lost = n + a, found + b, lines + c, lost + d
        jumps += j
        extra += e
    print(f"  {name}: {n / len(pairs):.1f} singularities, {100 * found / max(n, 1):.0f}% carried over, "
          f"{100 * lost / max(lines, 1):.0f}% of lines lost\n      dot jump, % of height: singularity lines {stats(jumps)}; "
          f"seeded lines {stats(extra)}")


def nematic(longs=(64, 96)):
    print("f_nematic mirror, solver 128, scale 64, Active 2, rate 0.2 a frame")
    seeds = [(x, y) for x in (0.2, 0.5, 0.8) for y in (0.25, 0.75)]
    for scale in (64, 128):
        sim = nm.Nematic(128, scale / 128)
        q = nm.seed_noise(128, 1)
        q, _ = nm.run_C(sim, q, 0.2, 100.0, 2.0, 0.0, clamp=True)
        frames = {}
        for f in range(0, 8 * 30 + 16):
            if f % 30 in (0, 1, 4, 15):
                frames[f] = nm.emit_raw(q)
            q = nm.contain(sim.step_C(q, 0.2, 2.0, 0.0)[0])
        true = sum(nm.defect_counts(q))
        print(f" scale {scale}: {true} defects on the solver grid at the end")
        for long in longs:
            for gap in (1, 4, 15):
                pairs = [(tm.Grid(frames[t], long), tm.Grid(frames[t + gap], long)) for t in range(0, 240, 30)]
                report(f"grid {long}, read every {gap} frames", pairs, seeds)


def picture(longs=(64, 96)):
    print("f_tf_tensormap mirror on stills at 640x360, strength 12, radius 4; second read: 1 px pan and noise of 1/255")
    seeds = [(x, y) for x in (0.3, 0.9, 1.5) for y in (0.25, 0.75)]
    rng = np.random.default_rng(3)

    def raw(img, radius):
        t = np.ones((*img.shape[:2], 4), np.float32)
        t[..., :3] = img
        a = tt.stage_a(t)
        return tt.stage_c(tt.stage_b(tt.stage_b(a, radius, 0, r_max=16), radius, 1, r_max=16))[0]

    stills = [ROOT / "package/media/stills" / f"f_still_{n}.png" for n in ("leaves", "fruit", "city")]
    for radius in (4, 12):
        for long in longs:
            pairs = []
            for p in stills:
                img = np.asarray(Image.open(p).convert("RGB").resize((640, 360)), np.float32) / 255
                moved = np.clip(np.roll(img, 1, 1) + rng.normal(0, 1 / 255, img.shape), 0, 1).astype(np.float32)
                pairs.append((tm.Grid(raw(img, radius), long), tm.Grid(raw(moved, radius), long)))
            report(f"radius {radius}, grid {long}", pairs, seeds)


if __name__ == "__main__":
    nematic()
    picture()


def short_lines(caps=(4.0, 0.6, 0.3)):
    """The one fix tried: cut lines off at a maximum length (frame heights). Read every frame, grid 96."""
    print("shorter lines, grid 96, read every frame")
    seeds = [(x, y) for x in (0.2, 0.5, 0.8) for y in (0.25, 0.75)]
    sim = nm.Nematic(128, 0.5)
    q = nm.seed_noise(128, 1)
    q, _ = nm.run_C(sim, q, 0.2, 100.0, 2.0, 0.0, clamp=True)
    frames = {}
    for f in range(0, 8 * 30 + 2):
        if f % 30 in (0, 1):
            frames[f] = nm.emit_raw(q)
        q = nm.contain(sim.step_C(q, 0.2, 2.0, 0.0)[0])
    pairs = [(tm.Grid(frames[t], 96), tm.Grid(frames[t + 1], 96)) for t in range(0, 240, 30)]
    full = tm.MAXLEN
    for cap in caps:
        tm.MAXLEN = cap
        report(f"f_nematic scale 64, maximum length {cap}", pairs, seeds)
    tm.MAXLEN = full


if __name__ == "__main__":
    short_lines()
