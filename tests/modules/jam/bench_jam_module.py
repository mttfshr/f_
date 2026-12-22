"""
bench_jam_module.py -- the built f_jam in the live module bench (tasks.md T012): the script, the physics, the capture and the
stages together, which neither the codebox bench nor the offline tests can see.  640 x 640 render.

Jobs, each with Turn 0 and Shade 0 so the answer is known:
    pile    nothing patched, gravity down
    pushed  gravity 0, a field pointing right and down, Push 10 (at 30 it squashes the pack and buries about 3 percent)
    still   gravity 0, nothing patched: a leftover push would show here
Every pixel's center map is checked against its own position: a capture that is mirrored, has its planes in another order, or
is a frame apart from the flood cannot pass.

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/jam/bench_jam_module.py
"""
GROUP = "regression"
ORDER = 187

import functools
import sys

import numpy as np

import paths as _paths

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402
from gpu_sim import F32, grid               # noqa: E402
from harness import check, note, run        # noqa: E402

N = 640
COUNT = 1000
BASE = f"count {COUNT}, fill 0.4, sizemix 1.4, friction 0.5, push 10, drag 0.6, angle 0, turn 0, shade 0, spread 0.05"
JOBS = {"pile": "gravity 9.8", "pushed": "gravity 0", "still": "gravity 0"}
# Settings changed after load, one size of disc: do the discs collide at the size they are drawn?
SIZES = {"100 discs": (100, 0.4), "300 discs": (300, 0.4), "3000 discs": (3000, 0.4), "1000 thin": (1000, 0.2)}


@functools.lru_cache(None)
def job(name):
    """Outlets 0 to 2 about four seconds after load."""
    cr.ensure_bench()                 # the codebox bench may have been the last one open
    cr.refresh_file_db(1.0)
    inputs = [np.zeros((4, 4, 4), F32)]
    extra = JOBS.get(name) or "count %d, fill %s, sizemix 1, gravity 9.8" % SIZES[name]
    if name == "pushed":
        field = np.ones((N, N, 4), F32)
        field[..., :3] = 0.9, 0.7, 0.5
        inputs.append(field)
    res, out = cr.run(inputs, [], "f_jam.maxpat", n_out=3, settings=f"{BASE}, {extra}, restart", warmup=260, settle=6)
    errs = [e for e in (res.get("errors") or []) if "getattr" not in e]
    assert not errs, f"max errors: {errs[:4]}"
    a = out.get("base") or {}
    assert {1, 2, 3} <= set(a), f"outlets captured: {sorted(a)}"
    return a[1].astype(np.float64), a[2].astype(np.float64), a[3].astype(np.float64)


def discs(cmap):
    return np.unique(cmap[..., :3].reshape(-1, 3), axis=0)


def test_center_map_and_discs_agree_with_position():
    for name in JOBS:
        pic, cmap, _ = job(name)
        nx, ny, _, _ = grid(N, N)
        edge = np.hypot(nx - cmap[..., 0], ny - cmap[..., 1]) - cmap[..., 2]        # frame heights
        check(f"{name}: every pixel has a disc", (cmap[..., 2] <= 0).mean(), 0)
        # a pixel is white well inside its disc and black well outside
        check(f"{name}: picture against the map", np.abs(pic[..., 0] - np.clip(0.5 - edge * N, 0, 1)).max(), 1e-3)
        d = discs(cmap)
        note(f"{name}: discs in the map", len(d))
        check(f"{name}: discs missing from the map", abs(COUNT - len(d)), COUNT * 0.02)      # one may be hidden under an overlap
        want = np.pi * (d[:, 2] ** 2).sum()
        note(f"{name}: white share / discs' own area", f"{pic[..., 0].mean():.4f} / {want:.4f}")
        check(f"{name}: white share against the discs' own area, relative", abs(pic[..., 0].mean() / want - 1), 0.03)   # overlap under load: 0.014 in the pile


def test_gravity_piles_the_discs_at_the_bottom():
    d = discs(job("pile")[1])
    note("pile: mean y", round(d[:, 1].mean(), 3))
    check("pile: lowest edge past the frame, in frame heights", (d[:, 1] + d[:, 2]).max() - 1, 0.02)
    check("pile: mean y above 0.65 (1 is the bottom)", 0.0 if d[:, 1].mean() > 0.65 else 1.0, 0)
    check("pile: mean x stays central", abs(d[:, 0].mean() - 0.5), 0.05)


def test_discs_collide_at_their_drawn_size():
    for name, (count, _) in SIZES.items():
        d = discs(job(name)[1])
        gap = np.hypot(*(d[:, None, i] - d[None, :, i] for i in (0, 1)))
        np.fill_diagonal(gap, 9)
        check(f"{name}: missing from the map", count - len(d), count * 0.02)
        # 1 is touching; 0.54 at 300 discs and 1.31 at 1000 thin while the physics kept the sizes of the first layout
        check(f"{name}: nearest neighbor / drawn diameter, off 1", abs(np.median(gap.min(1) / (2 * d[:, 2])) - 1), 0.06)


def test_field_pushes_along_its_direction():
    d = discs(job("pushed")[1])
    note("pushed right and down: mean x, y", (round(d[:, 0].mean(), 3), round(d[:, 1].mean(), 3)))
    check("moved right", 0.0 if d[:, 0].mean() > 0.6 else 1.0, 0)
    check("moved down", 0.0 if d[:, 1].mean() > 0.53 else 1.0, 0)


def test_nothing_patched_means_no_push():
    d = discs(job("still")[1])
    note("still: mean x, y", (round(d[:, 0].mean(), 3), round(d[:, 1].mean(), 3)))
    check("still: mean center off the middle", np.abs(d[:, :2].mean(0) - 0.5).max(), 0.02)


def test_density_follows_the_pack():
    pic, _, dens = job("pile")
    check("average against the picture's", abs(dens[..., 0].mean() - pic[..., 0].mean()), 0.01)
    note("pile: density at the bottom / at the top", f"{dens[-40:, :, 0].mean():.3f} / {dens[:40, :, 0].mean():.3f}")
    check("the packed bottom reads 0.7 to 0.907, the densest packing without overlap", 0.0 if 0.7 < dens[-40:, :, 0].mean() < 0.907 else 1.0, 0)
    check("the empty top", dens[:40, :, 0].mean(), 0.02)


if __name__ == "__main__":
    sys.exit(run(globals()))
