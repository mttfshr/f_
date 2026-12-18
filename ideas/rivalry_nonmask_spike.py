#!/usr/bin/env python3
"""NumPy spike for ideas/rivalry_beyond_the_mask.md: rivalry that never selects a pixel.

Run (from the repo root):
    uv run --no-project --with numpy --with scipy --with pillow python3 ideas/rivalry_nonmask_spike.py
Outputs go to scratch/experiments/rivalry_nonmask/ (gitignored): sheet_freq.png, sheet_grad.png, sheet_palette.png, results.json.

Written 2026-12-18 (Claude offline; no Max, no GPU). Two ideas, both steered by tests/modules/rivalry/rivalry_mirror.py's
step, unmodified, used on a different grid:
  FREQ  the competing cells are the Fourier bins of the two pictures (a 192 x 192 grid in frequency); the output is the
        inverse transform of the bins, so no output pixel is chosen from one picture.
  PAL   one picture; each pixel's cell holds K competing palette colors (k-means of the picture); K-way mutual inhibition with
        adaptation (the mirror's constants and hash, generalized from two to K), drive by how close the pixel is to each color.
        The output is the palette color that is winning: a posterized picture whose region edges flip.
  GRAD  the competing cells are pixels (a 128-cell grid, as the module) but dominance weights the two pictures' GRADIENTS,
        and the output is rebuilt from the mixed gradient by a periodic Poisson solve (one FFT divide).
Measure as in rivalry_hybrid_spike.py: distance of each output color from the straight line between the two source colors at
that point (0 for a mask or plain blend), plus the share of the image where it exceeds 0.05, and the change between frames.
"""
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rivalry_hybrid_spike as h  # noqa: E402  (sets the path for the mirror and sources)

m, N, F = h.m, h.N, h.F


def smooth(d, soft):
    w = 0.02 + soft * 0.5
    t = np.clip(d / (2 * w) + 0.5, 0, 1)
    return (t * t * (3 - 2 * t)).astype(F)


def frames_of(s_iter, at):
    """Run the generator and collect states at the steps in `at`."""
    out = {}
    for k, s in s_iter:
        if k in at:
            out[k] = s.copy()
    return out


def step_iter(grid, ia, ib, steps, num=1, **dials):
    s = m.new_state(grid, grid, num)
    for k in range(1, steps + 1):
        s = m.step(s, k, num, ia, ib, **dials)
        yield k, s


# ---------------------------------------------------------------- FREQ
def freq_outputs(a, b, at=(150, 300, 450), soft=0.3, **dials):
    fa = np.fft.fftshift(np.fft.fft2(a, axes=(0, 1)), axes=(0, 1))
    fb = np.fft.fftshift(np.fft.fft2(b, axes=(0, 1)), axes=(0, 1))
    ma = np.abs(fa).mean(-1)
    mb = np.abs(fb).mean(-1)
    top = max(np.log1p(ma).max(), np.log1p(mb).max())
    ia, ib = (np.log1p(ma) / top).astype(F), (np.log1p(mb) / top).astype(F)   # strength per bin, 0..1
    res = {}
    for k, s in frames_of(step_iter(N, ia, ib, max(at), **dials), set(at)).items():
        w = smooth(s[..., 0] - s[..., 1], soft)
        wu = np.fft.ifftshift(w)
        wneg = np.roll(wu[::-1, ::-1], 1, (0, 1))
        wu = 0.5 * (wu + wneg)                                  # Hermitian: real output
        w = np.fft.fftshift(wu)[..., None]
        plain = w * fa + (1 - w) * fb                           # a mask, in frequency
        # crossed: magnitude follows dominance, phase follows the other picture
        mag = w * np.abs(fa) + (1 - w) * np.abs(fb)
        ph = (1 - w) * np.exp(1j * np.angle(fa)) + w * np.exp(1j * np.angle(fb))
        ph = ph / np.maximum(np.abs(ph), 1e-6)
        crossed = mag * ph
        res[k] = {"mask in frequency": inv(plain), "magnitude/phase crossed": inv(crossed), "w": w[..., 0]}
    return res


def inv(x):
    return np.fft.ifft2(np.fft.ifftshift(x, axes=(0, 1)), axes=(0, 1)).real.astype(F)


# ---------------------------------------------------------------- GRAD
def grad(p):
    return np.roll(p, -1, 1) - p, np.roll(p, -1, 0) - p


def poisson(gx, gy, mean):
    div = gx - np.roll(gx, 1, 1) + gy - np.roll(gy, 1, 0)
    ky = np.fft.fftfreq(N)[:, None]
    kx = np.fft.fftfreq(N)[None, :]
    lam = (2 * np.cos(2 * np.pi * kx) - 2) + (2 * np.cos(2 * np.pi * ky) - 2)
    lam[0, 0] = 1.0
    f = np.fft.fft2(div, axes=(0, 1)) if div.ndim == 2 else np.fft.fft2(div, axes=(0, 1))
    f = f / (lam if div.ndim == 2 else lam[..., None])
    if div.ndim == 2:
        f[0, 0] = 0
    else:
        f[0, 0, :] = 0
    return (np.fft.ifft2(f, axes=(0, 1)).real + mean).astype(F)


def grad_outputs(a, b, soft_list=(0.3, 0.0), at=(300,), **dials):
    ix = np.arange(h.CELLS) * N // h.CELLS
    ia, ib = h.lum(a)[np.ix_(ix, ix)], h.lum(b)[np.ix_(ix, ix)]
    s = frames_of(step_iter(h.CELLS, ia, ib, max(at), **dials), set(at))[max(at)]
    res = {}
    for soft in soft_list:
        w = h.up(smooth(s[..., 0] - s[..., 1], soft))[..., None]
        wsm = w                                                 # the weight is already smooth at the cell scale
        gax, gay = grad(a)
        gbx, gby = grad(b)
        gx, gy = wsm * gax + (1 - wsm) * gbx, wsm * gay + (1 - wsm) * gby
        mean = (wsm * a + (1 - wsm) * b).mean((0, 1))
        res[soft] = (poisson(gx, gy, mean), (b + (a - b) * wsm).astype(F), wsm[..., 0])
    return res


# ---------------------------------------------------------------- PAL
def kmeans(img, k, iters=20, seed=3):
    x = img.reshape(-1, 3)
    rng = np.random.default_rng(seed)
    c = x[rng.choice(len(x), k, replace=False)].copy()
    for _ in range(iters):
        lab = np.argmin(((x[:, None] - c[None]) ** 2).sum(-1), 1)
        for j in range(k):
            if (lab == j).any():
                c[j] = x[lab == j].mean(0)
    return c.astype(F)


def pal_step(a_, h_, sim, tick, num, d, sens=0.6):
    """K-way generalization of rivalry_mirror.step: inhibition by the mean of the other activities (K = 2 gives the mirror's)."""
    K, rows, n = a_.shape
    y, x = np.mgrid[0:rows, 0:n]
    riv, ad, co = F(d["rivalry"] * m.SCALE["rivalry"]), F(d["adapt"] * m.SCALE["adapt"]), F(d["coupling"] * m.SCALE["coupling"])
    amp = F(d["noise"] * m.SCALE["noise"]) + m.NOISE_FLOOR
    tot = a_.sum(0)
    out_a, out_h = np.empty_like(a_), np.empty_like(h_)
    for k in range(K):
        others = (tot - a_[k]) / F(K - 1)
        drive = F(1) + F(sens) * (sim[k] - F(1))
        noise = amp * (m.rand(x, y, tick, num, 30 + k) - F(0.5))
        f = m.sig(drive - riv * others - ad * h_[k] + co * m.nmean(a_[k]) + noise - F(0.5))
        out_a[k] = a_[k] + m.DT * (f - a_[k])
        out_h[k] = h_[k] + m.DT * (out_a[k] - h_[k]) / m.TAU_H
    return out_a, out_h


def palette_outputs(img, K=5, at=(150, 300, 450), num=1, **dials):
    d = dict(m.DEFAULT, **dials)
    c = kmeans(img, K)
    dist2 = ((img[None] - c[:, None, None, :]) ** 2).sum(-1)               # (K, N, N)
    sim = np.exp(-dist2 / (2 * 0.12 ** 2)).astype(F)
    rng = np.random.default_rng(num)
    a_ = (0.2 * rng.random((K, N, N))).astype(F)
    h_ = np.zeros_like(a_)
    outs, flips, prev = {}, {}, None
    for k in range(1, max(at) + 1):
        a_, h_ = pal_step(a_, h_, sim, k, num, d)
        if k in at or k == at[0] - 20:
            win = a_.argmax(0)
            if k == at[0] - 20:
                prev = win
                continue
            if prev is not None and k == at[0]:
                flips[k] = float((win != prev).mean())
            outs[k] = (c[win], win)
    return c, outs, flips


def stats(out, a, b):
    d = h.off_line(out, a, b)
    return {"mean off-line distance": float(d.mean()), "share > 0.05": float((d > 0.05).mean()),
            "range": [float(out.min()), float(out.max())]}


def tile(img):
    return (np.clip(img, 0, 1) * 255).astype(np.uint8)


def main():
    out_dir = os.path.join(h.ROOT, "scratch/experiments/rivalry_nonmask")
    os.makedirs(out_dir, exist_ok=True)
    results = {}
    rows_f, rows_g = [], []
    for pname in ("noise/rings", "gradient/bars"):
        a, b = (x[..., :3] for x in h.pictures(pname))
        r = {}
        fr = freq_outputs(a, b)
        keys = sorted(fr)
        for v in ("mask in frequency", "magnitude/phase crossed"):
            r["freq: " + v] = {"at step %d" % k: stats(fr[k][v], a, b) for k in keys}
            r["freq: " + v]["change between snapshots (mean abs)"] = float(np.abs(fr[keys[-1]][v] - fr[keys[0]][v]).mean())
            rows_f.append(np.concatenate([tile(fr[k][v]) for k in keys], 1))
        r["freq: share of bins where A leads (last)"] = float((fr[keys[-1]]["w"] > 0.5).mean())
        gr = grad_outputs(a, b)
        tiles = [tile(b + (a - b) * gr[0.3][2][..., None])]
        for soft, (img, plain, w) in gr.items():
            r["grad: soft %.1f" % soft] = stats(img, a, b)
            r["grad: soft %.1f plain mask (reference)" % soft] = stats(plain, a, b)
            tiles += [tile(img)]
        tiles += [tile(gr[0.0][1])]
        rows_g.append(np.concatenate(tiles, 1))
        results[pname] = r
    rows_p = []
    for pname in ("noise", "rings"):
        img = h.sources.get("image", pname, N)[..., :3]
        c, outs, flips = palette_outputs(img)
        ks = sorted(outs)
        r = {"palette": [[round(float(v), 2) for v in col] for col in c], "share of pixels that changed winner in 20 steps": flips,
             "mean abs difference to the picture": {str(k): float(np.abs(outs[k][0] - img).mean()) for k in ks},
             "winner changes between snapshots": float((outs[ks[-1]][1] != outs[ks[0]][1]).mean()),
             "distinct winners shown (last)": int(len(np.unique(outs[ks[-1]][1])))}
        results["palette: " + pname] = r
        rows_p.append(np.concatenate([tile(img)] + [tile(outs[k][0]) for k in ks], 1))
    Image.fromarray(np.concatenate(rows_p, 0)).save(os.path.join(out_dir, "sheet_palette.png"))
    Image.fromarray(np.concatenate(rows_f, 0)).save(os.path.join(out_dir, "sheet_freq.png"))
    Image.fromarray(np.concatenate(rows_g, 0)).save(os.path.join(out_dir, "sheet_grad.png"))
    json.dump(results, open(os.path.join(out_dir, "results.json"), "w"), indent=1)
    for pname, r in results.items():
        print(pname)
        if pname.startswith("palette"):
            print("  ", {k: v for k, v in r.items()})
            continue
        for k, v in r.items():
            if isinstance(v, dict) and "mean off-line distance" in v:
                print("   %-42s mean %.3f  >0.05 %.2f  range %s" % (k, v["mean off-line distance"], v["share > 0.05"], [round(x, 2) for x in v["range"]]))
            elif isinstance(v, dict):
                for kk, vv in v.items():
                    if isinstance(vv, dict):
                        print("   %-42s %-12s mean %.3f  >0.05 %.2f  range %s" % (k, kk, vv["mean off-line distance"], vv["share > 0.05"], [round(x, 2) for x in vv["range"]]))
                    else:
                        print("   %-42s %s %.4f" % (k, kk, vv))
            else:
                print("   %-42s %.3f" % (k, v))


if __name__ == "__main__":
    main()
