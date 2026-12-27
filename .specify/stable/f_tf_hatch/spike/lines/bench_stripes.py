"""Scratch check: compile the stripe codeboxes and run the feedback loop on the GPU. Needs bench.maxpat open."""
GROUP = "spike"
ORDER = 999
import paths as _paths  # noqa: F401
import sys
from pathlib import Path
import numpy as np
import benchclient as bc
from harness import check, note, run

HERE = Path(__file__).resolve().parent
F32 = np.float32
W, H = 480, 270


def code(n):
    return (HERE / f"{n}.gen").read_text()


def go(n, inputs, **params):
    out, r = bc.run_pass(code(n), inputs, params=params)
    if out is None:
        raise RuntimeError(f"{n}: {r}")
    return out


def test_loop():
    yy, xx = np.mgrid[0:H, 0:W].astype(F32) + 0.5

    def ang(cx, cy, s):
        return s * 0.5 * np.arctan2(yy - cy * H, xx - cx * W)
    g = ang(.28, .45, 1) + ang(.72, .45, 1) + ang(.5, .8, -1) + 0.3
    tex = np.stack([np.cos(g) ** 2, np.cos(g) * np.sin(g) * .5 + .5, np.sin(g) ** 2, np.ones_like(g)], -1).astype(F32)
    t = go("blur_h", [tex], soften=4.0, wide=W)
    t = go("blur_v", [t], soften=4.0, tall=H)
    ax = go("axis", [t], turn=0.0)
    state = np.zeros((H, W, 4), F32)
    frames = {}
    for i in range(1, 31):
        sm = go("along", [ax, state], spacing=10.0, inject=0.02, restart=0.0, wide=W, tall=H)
        state = go("across", [sm, ax], spacing=10.0, bite=4.0, wide=W, tall=H)
        if i in (4, 12, 30):
            frames[i] = state.copy()
    pic = np.ones((H, W, 4), F32) * 0.5
    shown = go("show", [state, pic, ax], tone=0.0, cutoff=0.05)
    np.savez(HERE.parents[4] / "scratch" / "stripes_loop.npz", shown=shown, **{f"f{k}": v for k, v in frames.items()})
    v = frames[30][..., 0]
    note("state std after 30 frames", float(v.std()))
    check("stripes grew (std above 0.25)", 0 if v.std() > 0.25 else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
