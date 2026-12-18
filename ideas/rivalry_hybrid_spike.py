#!/usr/bin/env python3
"""NumPy spike for ideas/rivalry_beyond_the_mask.md: view-stage options that go beyond a masked composite.

Run (from the repo root):
    uv run --no-project --with numpy --with scipy --with pillow python3 ideas/rivalry_hybrid_spike.py
Outputs go to scratch/experiments/rivalry_hybrid/ (gitignored): sheet.png and results.json.

Written 2026-12-18 (Claude offline; no Max, no GPU). Steps tests/modules/rivalry/rivalry_mirror.py unmodified, then
treats the view stage as the thing being changed: the state is [A, B, hA, hB], the baseline view mixes the pictures by one
weight per point (a mask). Options change only what is drawn from that state.

Measure of "mask-likeness": the distance of each output color from the straight line between the two source colors at
that point (a pure mask or blend lies on it, distance 0). Larger and more widespread = further from a composite.
"""
import json
import os
import sys

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path[:0] = [os.path.join(ROOT, "tests/modules/rivalry"), os.path.join(ROOT, "tests/modules/ca"), os.path.join(ROOT, "tests/lib"),
                os.path.join(ROOT, "build/notebook/runtime")]
import rivalry_mirror as m  # noqa: E402
import sources  # noqa: E402

F = np.float32
N, CELLS, STEPS = 192, 128, 400
LUMA = np.array([0.2126, 0.7152, 0.0722], F)


def lum(t):
    return (t[..., :3] @ LUMA).astype(F)


def up(a):
    """A (CELLS, CELLS) field to the render size, bilinear, wrapped (as the module's view does)."""
    g = (np.arange(N) + 0.5) / N * CELLS - 0.5
    i0 = np.floor(g).astype(int)
    f = (g - i0).astype(F)
    rows = a[i0 % CELLS] * (1 - f)[:, None] + a[(i0 + 1) % CELLS] * f[:, None]
    return (rows[:, i0 % CELLS] * (1 - f)[None] + rows[:, (i0 + 1) % CELLS] * f[None]).astype(F)


def run(pic_a, pic_b, steps=STEPS, num=1, **dials):
    s = m.new_state(CELLS, CELLS, num)
    ix = np.arange(CELLS) * N // CELLS
    ia, ib = lum(pic_a)[np.ix_(ix, ix)], lum(pic_b)[np.ix_(ix, ix)]
    for k in range(steps):
        s = m.step(s, k, num, ia, ib, **dials)
    return s


def weights(s, soft=0.3):
    d = up(s[..., 0] - s[..., 1])
    w = 0.02 + soft * 0.5
    t = np.clip(d / (2 * w) + 0.5, 0, 1)
    return (t * t * (3 - 2 * t)).astype(F)[..., None]


# ---- the options (each: state, picture A, picture B -> rgb float image) ----------------------------------------
def base(s, a, b, wt, **_):
    return b + (a - b) * wt


def fade(s, a, b, wt, k=0.7, **_):
    """1. The tired winner loses saturation and contrast in proportion to its adaptation: it shows its fatigue."""
    ha, hb = up(s[..., 2])[..., None], up(s[..., 3])[..., None]
    sc = max(float(np.percentile(np.concatenate([ha.ravel(), hb.ravel()]), 99)), 1e-3)
    fa, fb = np.clip(1 - k * ha / sc, 0.2, 1), np.clip(1 - k * hb / sc, 0.2, 1)

    def tire(p, f):
        y = lum(p)[..., None]
        m_ = y.mean()
        return (m_ + (y - m_) * f) + (p[..., :3] - y) * f
    return base(s, tire(a, fa), tire(b, fb), wt)


def hyb_chroma(s, a, b, wt, **_):
    """2a. In the mixed zone, luminance follows the leader and chroma follows the other picture."""
    mz = 4 * wt * (1 - wt)
    ya, yb = lum(a)[..., None], lum(b)[..., None]
    ca, cb = a[..., :3] - ya, b[..., :3] - yb
    y = yb + (ya - yb) * wt
    c = ca + (cb - ca) * wt          # chroma from the opposite pick: A's where B leads
    hyb = y + c
    return base(s, a[..., :3], b[..., :3], wt) * (1 - mz) + hyb * mz


def hyb_freq(s, a, b, wt, sigma=6.0, **_):
    """2b. In the mixed zone, low spatial frequencies follow the leader and high frequencies follow the other picture."""
    mz = 4 * wt * (1 - wt)
    la = gaussian_filter(a[..., :3], (sigma, sigma, 0))
    lb = gaussian_filter(b[..., :3], (sigma, sigma, 0))
    ha, hb = a[..., :3] - la, b[..., :3] - lb
    low = lb + (la - lb) * wt
    high = ha + (hb - ha) * wt       # B's detail where A leads, A's where B leads
    return base(s, a[..., :3], b[..., :3], wt) * (1 - mz) + (low + high) * mz


def both(s, a, b, wt, **_):
    """1 + 2b: both pictures tired by their adaptation, then the frequency hybrid in the mixed zone."""
    return hyb_freq(s, fade_pic(s, a, 0), fade_pic(s, b, 1), wt)


def fade_pic(s, p, which, k=0.7):
    h = up(s[..., 2 + which])[..., None]
    sc = max(float(np.percentile(h, 99)), 1e-3)
    f = np.clip(1 - k * h / sc, 0.2, 1)
    y = lum(p)[..., None]
    m_ = y.mean()
    return np.concatenate([(m_ + (y - m_) * f) + (p[..., :3] - y) * f], -1)


def off_line(out, a, b):
    """Per-pixel distance from the segment a-b (the colors a pure mix or mask can make)."""
    ab = b - a
    t = np.clip(((out - a) * ab).sum(-1) / np.maximum((ab * ab).sum(-1), 1e-6), 0, 1)[..., None]
    return np.sqrt(((out - (a + ab * t)) ** 2).sum(-1))


OPTIONS = [("baseline mask", base), ("1 tired winner fades", fade), ("2a luma/chroma hybrid", hyb_chroma),
           ("2b low/high-frequency hybrid", hyb_freq), ("1 + 2b", both)]


def pictures(name):
    if name == "noise/rings":
        return sources.get("image", "noise", N), sources.get("image", "rings", N)
    return sources.get("image", "gradient", N), sources.get("image", "bars", N)


def main():
    out = os.path.join(ROOT, "scratch/experiments/rivalry_hybrid")
    os.makedirs(out, exist_ok=True)
    res, tiles = {}, []
    for pname in ("noise/rings", "gradient/bars"):
        a, b = pictures(pname)
        a, b = a[..., :3], b[..., :3]
        s = run(a, b)
        wt = weights(s)
        res[pname] = {"hA mean": float(s[..., 2].mean()), "hA p99": float(np.percentile(s[..., 2], 99)),
                      "share A wins": float((wt > 0.5).mean()),
                      "share mixed zone (0.1 < w < 0.9)": float(((wt > 0.1) & (wt < 0.9)).mean())}
        row = []
        for oname, fn in OPTIONS:
            img = fn(s, a, b, wt)
            d = off_line(img, a, b)
            res[pname][oname] = {"mean off-line distance": float(d.mean()), "share > 0.05": float((d > 0.05).mean()),
                                 "share > 0.15": float((d > 0.15).mean()), "range": [float(img.min()), float(img.max())]}
            row.append((np.clip(img, 0, 1) * 255).astype(np.uint8))
        tiles.append(np.concatenate(row, 1))
    Image.fromarray(np.concatenate(tiles, 0)).save(os.path.join(out, "sheet.png"))
    json.dump(res, open(os.path.join(out, "results.json"), "w"), indent=1)
    for pname, r in res.items():
        print(pname, {k: round(v, 3) for k, v in r.items() if not isinstance(v, dict)})
        for oname, _ in OPTIONS:
            o = r[oname]
            print("   %-30s mean %.3f  >0.05 %.2f  >0.15 %.2f  range %s" % (oname, o["mean off-line distance"], o["share > 0.05"],
                                                                      o["share > 0.15"], [round(x, 2) for x in o["range"]]))


if __name__ == "__main__":
    main()
