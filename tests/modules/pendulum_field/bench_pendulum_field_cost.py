"""
bench_pendulum_field_cost.py -- cost of f_pendulum_field (tasks.md T012; sets TEXELS and the stage count N).

Report only. One step stage (chain of 8) at the candidate 16:9 grids, coupling 0 and 20 with sync 4, active (n_steps 1)
and idle (n_steps 0, to see whether the stage's `if` and `switch` skip work); the seed, wrap and flip stages; the encode
from the grid to 1920 x 1080, per view; then the frame sum 16 steps + pass + wrap + flip + encode. A figure marked <= is an
upper bound (the bench could not get the GPU to be the limit), and a sum of bounds is itself a bound. Large grids can
be GPU-bound, so their cost per texel scales to an estimate. Target: 5 ms (constitution Constraint 7).

Needs Max with tests/bench/bench.maxpat open. Matt's go, one named test, -q.
Run:  tests/bench.sh -q tests/modules/pendulum_field/bench_pendulum_field_cost.py
"""
GROUP = "record"
ORDER = 187

import paths as _paths
import sys

import numpy as np

import benchclient as bc
import pf_mirror as pf
from harness import note, run

SRC = _paths.REPO / "src" / "f_pendulum_field"
SIZES = ((341, 192), (640, 360), (960, 540))
BANG = np.zeros((4, 4, 4), np.float32)


def tex(y):
    return np.stack(list(y), -1).astype(np.float32)


def state(w, h):
    y, _, _ = pf.run_frames(pf.seed(w, h, 1.0), 4, 16)
    return tex(y)


def cost(stage, inputs, params, chain=1, dim=None):
    r = bc.measure((SRC / f"codebox_{stage}.gen").read_text(), inputs, dim=dim, chain=chain, params=params)
    assert r.get("status", "ok") == "ok", f"{stage}: {r.get('errors')}"
    bound = bool(r.get("gpu_bound"))
    return (r["ms_per_pass"] if bound else r["ms_per_pass_upper_bound"]), "" if bound else "<="


def step_params(w, h, k, sync, n):
    return {"idx": 0.0, "n_steps": n, "coupling": k, "sync": sync, "damp": 0.0, "grid_w": float(w), "grid_h": float(h)}


def test_cost_by_grid():
    for w, h in SIZES:
        st = state(w, h)
        grid = {"grid_w": float(w), "grid_h": float(h)}
        rows = {}
        for name, k, sy, n in (("k0", 0.0, 0.0, 1.0), ("k20+sync4", 20.0, 4.0, 1.0), ("idle", 0.0, 0.0, 0.0), ("idle k20", 20.0, 4.0, 0.0)):
            rows[name] = cost("step", [st], step_params(w, h, k, sy, n), chain=8)
        seed, b = cost("pass", [BANG, st, np.full((4, 4, 4), 0.5, np.float32)], {"reseed": 0.0, "spread": 1.0, "n_steps": 0.0, "push": 0.0, "src_torque": 0.0, "kick_gate": 0.0, "kick_amt": 6.0, "kick_salt": 0.0, **grid}, chain=8)
        wrap, c = cost("wrap", [st], {}, chain=8)
        flip, d = cost("flip", [st, st], {"reseed": 0.0, "t_now": 1.0}, chain=8)
        encs = {}
        for view in (0, 1, 2):
            encs[view] = cost("enc", [BANG, st, st], {"look": float(view), "gain": 1.0, "bypass_gate": 0.0, **grid}, dim=(1920, 1080))
        text = ", ".join(f"step {n}{a} {v:.3f}" for n, (v, a) in rows.items())
        note(f"{w}x{h}: {text}; seed{b} {seed:.3f}, wrap{c} {wrap:.3f}, flip{d} {flip:.3f}; encode views 0/1/2 to 1080p",
             "/".join(f"{encs[v][1]}{encs[v][0]:.3f}" for v in encs))
        for label, key in (("coupling 0", "k0"), ("coupling 20, sync 4", "k20+sync4")):
            total = 16 * rows[key][0] + seed + wrap + flip + max(e[0] for e in encs.values())
            note(f"{w}x{h}: frame, 16 steps, {label} (ms, sum of bounds where marked)", f"{total:.2f}")


def test_step_cost_per_texel():
    """Large grids can be GPU-bound; the per-texel figure scaled to the module's grid is an estimate, not a bound."""
    for w, h in ((1920, 1080), (2560, 1440)):
        st = state(w, h)
        for name, k, sy in (("k0", 0.0, 0.0), ("k20+sync4", 20.0, 4.0)):
            v, a = cost("step", [st], step_params(w, h, k, sy, 1.0), chain=8)
            note(f"{w}x{h} {name}: step{a} {v:.3f} ms; per Mtexel; at 230,400 texels (estimate)",
                 f"{v / (w * h / 1e6):.3f}; {v / (w * h / 1e6) * 0.2304:.3f}")


if __name__ == "__main__":
    sys.exit(run(globals()))
