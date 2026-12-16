"""
bench_pendulum_field_module.py -- f_pendulum_field as a shipped patcher in the live module bench (tasks.md T023): the real
chain, the real load reseed, accumulator and feedback, not codebox-by-codebox. Modeled on tests/modules/gs/bench_gs_module.py.
WRITTEN 2026-12-15 (Claude); NOT YET RUN; thresholds are starting values.

The bench sets each control to 37% of its range (view 0.74 so Angle, speed 355 steps/s, spread 0.37, coupling 7.4, sync 1.5,
gain 3.7); that is a coupled, partly synchronizing lattice, so "not flat" is a weak check and the frame values are only noted.
It does not send `reset`: reseed and its reproducibility are checked at codebox level (bench_pendulum_field.py) and by Matt's look (T024).

Needs Max with tests/bench/bench_module.maxpat open (Vsynth performance patches closed).
Run:  tests/bench.sh -q tests/modules/pendulum_field/bench_pendulum_field_module.py
"""
GROUP = "regression"
ORDER = 188

import paths as _paths
import sys

import numpy as np

import modulebench as mb
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr
from harness import check, note, run


def frame(warmup, n=64, outlet=1, picture=None, settings=None):
    """One run of the shipped patcher. `modulebench.run_module` feeds a neutral gray into every inlet it is not given, so
    inlets 1 and 2 would read as connected (the angles picture then seeds every texel at rest, found 2026-12-16). This uses
    caustic_runner.run, which leaves an inlet without an array UNCONNECTED, so the default run is the real nothing-connected
    module; with `picture` inlet 1 (torque) gets gray and inlet 2 the picture."""
    cr.ensure_bench()                       # caustic_runner.run does not open the module bench itself
    inputs = [mb.test_input(n)] + ([] if picture is None else [mb.neutral(n), picture])
    r, out = cr.run(inputs, [], "f_pendulum_field.maxpat", n_out=2, n_in=len(inputs), warmup=warmup, settle=6, settings=settings)
    assert r["status"] != "stalled", r["errors"][-3:]
    arrs = out.get("base", {})
    assert outlet in arrs, f"no frame on outlet {outlet - 1} (status {r['status']}, errors {r['errors'][-3:]})"
    return arrs[outlet].astype(np.float64)


def test_pattern_after_load_and_changing():
    frames = {w: frame(w) for w in (30, 240)}
    for w, a in frames.items():
        note(f"frame {w}: shape, mean rgb, std rgb", f"{a.shape}, {a[..., :3].mean():.4f}, {a[..., :3].std():.4f}")
        check(f"frame {w}: finite", float(not np.isfinite(a).all()), 0.0)
        check(f"frame {w}: opaque", float(abs(a[..., 3] - 1).max()), 1e-6)
        check(f"frame {w}: square 640 x 640 (the module bench renders at 640 whatever n says; render-size following is not tested here)", float(not (a.shape[0] == a.shape[1] == 640)), 0.0)
        check(f"frame {w}: something drawn (not black)", float(a[..., :3].max() < 0.05), 0.0)
    d = float(np.abs(frames[30] - frames[240])[..., :3].mean())
    note("mean |difference| between frame 30 and frame 240", d)
    check("the pattern changes (mean difference > 0.005)", float(d < 0.005), 0.0)


def test_non_square_render():
    a = frame(60, n=96)
    check("second run: same 640 x 640 frame", float(not (a.shape[0] == a.shape[1] == 640)), 0.0)
    check("finite", float(not np.isfinite(a).all()), 0.0)


def test_state_outlet():
    """Phase 6 (US5): outlet 1 carries the state texture: finite, inside [0, 1], varying across the frame and over time."""
    f1 = {w: frame(w, outlet=2) for w in (30, 240)}
    for w, a in f1.items():
        note(f"outlet 1 frame {w}: shape, mean rgba, std rgba", f"{a.shape}, {a.mean(axis=(0, 1)).round(3)}, {a.std(axis=(0, 1)).round(3)}")
        check(f"outlet 1 frame {w}: finite", float(not np.isfinite(a).all()), 0.0)
        check(f"outlet 1 frame {w}: inside [0, 1]", float(a.min() < -1e-6 or a.max() > 1 + 1e-6), 0.0)
        check(f"outlet 1 frame {w}: varies across the frame (angle channels std > 0.02)", float(a[..., :2].std() < 0.02), 0.0)
    d = float(np.abs(f1[30] - f1[240]).mean())
    note("outlet 1: mean |difference| between frame 30 and frame 240", d)
    check("outlet 1 changes over time (mean difference > 0.005)", float(d < 0.005), 0.0)


def test_angles_picture_inlet():
    """Phase 6 sibling, US4: a picture on inlet 2 changes the opening; zeros (nothing connected) keep the gradient."""
    rng = np.random.default_rng(4)
    pic = rng.uniform(0, 1, (64, 64, 4)).astype(np.float32)
    a = frame(8)
    b = frame(8, picture=pic)
    d = float(np.abs(a - b)[..., :3].mean())
    note("mean |difference| at frame 8, nothing connected against a noise picture", d)
    check("a connected picture changes the opening (mean difference > 0.02)", float(d < 0.02), 0.0)
    check("nothing connected: the frame varies across the picture (std > 0.05)", float(a[..., :3].std() < 0.05), 0.0)


def test_flip_time_view_shows_flips():
    """Reported 2026-12-16 (Matt): the Flip time view looked black. With nothing connected, view 2 at speed 960 must show
    flipped texels (the mirror has 62% flipped by 60 time units at spread 1) and Angle must not be uniform."""
    a = frame(240, settings=["view 2", "speed 960"])
    lit = float((a[..., :3].max(-1) > 0.05).mean())
    note("flip time view: fraction of pixels not black after about 3 s at speed 960", lit)
    check("flip time view shows flipped texels (> 5% not black)", float(lit < 0.05), 0.0)
    ang = frame(30)
    check("angle view, nothing connected, varies across the frame (std > 0.05)", float(ang[..., :3].std() < 0.05), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
