"""spike_gs_longrun.py -- which Gray-Scott feed/kill pairs keep moving? (f_gs; NumPy only, no Max.)

    uv run --no-project --with numpy --with pillow python3 tests/records/spike_gs_longrun.py screen
    uv run --no-project --with numpy --with pillow python3 tests/records/spike_gs_longrun.py long a,b [a,b ...]

screen: a grid of pairs at 128 x 128, h 3, T 20,000. long: 256 x 256, h 3, T 500,000 (about 19 minutes of
performance at 30 fps, rate 1: 16 substeps x 0.9 = 14.4 time units per frame), two seeds per pair.
"motion" is mean |u(t) - u(t - 14.4)|, the change in one rendered frame; "cover" is the share of u > 0.15.
Pictures and JSON go to scratch/experiments/gs_longrun/ (gitignored).

The candidate pairs are from model memory of Gray-Scott parameter maps (Pearson 1993), not checked against a source.
"""
import json
import os
import sys
from multiprocessing import Pool
from pathlib import Path

os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")
ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "tests" / "lib"), str(ROOT / "tests" / "modules" / "gs")]

import numpy as np
from PIL import Image

import gs_mirror as gs

OUT = ROOT / "scratch" / "experiments" / "gs_longrun"
H, DT, FRAME = 3.0, np.float32(0.9), 16       # FRAME = substeps per rendered frame


def run_one(cfg):
    a, b, n, T, seed, h = cfg
    dt = np.float32(gs.dt_max(h))
    s = gs.seed_field(n, n, gs.positions(max(1, round(20 * n * n / 65536)), n, seed), seed)
    u, v = s[..., 0], s[..., 1]
    steps = int(T / float(dt))
    every = steps // 20
    trace, prev = [], None
    for i in range(1, steps + 1):
        u, v = gs.step_uv(u, v, a, b, h, dt)
        if i % every == every - FRAME:
            prev = u.copy()
        elif i % every == 0:
            trace.append((round(i * float(dt)), float(np.abs(u - prev).mean()), float((u > 0.15).mean())))
            if u.max() < 0.15:
                break
    tag = f"a{a}_b{b}_n{n}_h{h:g}_s{seed}"
    Image.fromarray(np.clip(u * gs.GAIN * 255, 0, 255).astype(np.uint8)).resize((256, 256)).save(OUT / f"{tag}.png")
    tail = trace[-5:]
    return dict(a=a, b=b, n=n, h=h, seed=seed, reached=trace[-1][0], cover=round(trace[-1][2], 3),
                motion=float(np.mean([m for _, m, _ in tail])), trace=trace, png=f"{tag}.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    mode = sys.argv[1]
    if mode == "screen":
        cfgs = [(a, b, 128, 20000, 1, H) for a in (0.010, 0.014, 0.018, 0.022, 0.026, 0.030)
                for b in (0.045, 0.047, 0.049, 0.051, 0.053, 0.055, 0.057)]
    else:
        hs = [float(x[2:]) for x in sys.argv[2:] if x.startswith("h=")] or [H]
        pairs = [tuple(map(float, p.split(","))) for p in sys.argv[2:] if not p.startswith("h=")]
        cfgs = [(a, b, 256, 500000, seed, h) for a, b in pairs for seed in (1, 2) for h in hs]
    with Pool(8) as p:
        res = p.map(run_one, cfgs, chunksize=1)
    (OUT / f"{mode}.json").write_text(json.dumps(res))
    for r in sorted(res, key=lambda r: -r["motion"]):
        print(f"a {r['a']:<6} b {r['b']:<6} h {r['h']:g} seed {r['seed']}  reached {r['reached']:>7}  "
              f"cover {r['cover']:.3f}  motion/frame {r['motion']:.5f}")
