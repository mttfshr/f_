#!/usr/bin/env python3
"""NumPy spike 3 for ideas/rivalry_beyond_the_mask.md: taming per-frequency rivalry (ringing, range, balance).

Run (from the repo root):
    uv run --no-project --with numpy --with scipy --with pillow python3 ideas/rivalry_freq_tame_spike.py
Outputs go to scratch/experiments/rivalry_freq_tame/ (gitignored): sheet_plain.png, sheet_crossed.png, results.json.

Written 2026-12-18 (Claude offline; no Max, no GPU). Spike 2 (`rivalry_nonmask_spike.py`) found that competing Fourier bins
gives pictures that are not on the line between A and B and that change over time, but they ring (seam crosses from the
picture edges, ghosts from sharp spectral edges), leave 0 to 1 (the crossed variant by a wide margin) and one picture
wins most bins. Each step here changes one thing, in order, so the effect of each shows:
  V0 baseline            as spike 2 (log-magnitude drive, no padding, weights as the module's view)
  V1 + mirror padding    the picture is mirrored to 2N x 2N so the transform sees a periodic picture (no edge crosses);
                         the competing grid is 2N x 2N and the middle N x N is kept
  V2 + balanced drive    the drive per bin is each picture's share of the two log magnitudes, so neither wins the spectrum
                         just by being louder
  V2e equal drive        (instead of V2) every bin gets the same drive, so which picture wins a bin is the competition's own,
                         not the louder picture's; V3e and V4e are V3 and V4 on top of it
  V3 + smoother weights  the dominance weight over frequency is widened (Soft 0.8) and Gaussian-smoothed (3 bins), so the
                         spectrum changes gradually and long ringing from sharp spectral edges goes
  V4 + normalize         the spread of each color channel is set to the mean spread of the two pictures (the mean follows the
                         dominance weights), then clipped to 0 to 1
Measures: range before normalizing/clipping; share of pixels outside 0 to 1; mean distance from the A to B line (0 for a mask);
share of bins where A leads; mean absolute change between the last two snapshots; seam energy (mean absolute value of the
picture's second difference in the 6 outer pixels, against the same measure of the middle; high = edge crosses).
"""
import json
import os
import sys

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rivalry_nonmask_spike as ns  # noqa: E402

h, m, N, F = ns.h, ns.m, ns.N, ns.F
AT = (300, 450)


def mirror(p):
    top = np.concatenate([p, p[:, ::-1]], 1)
    return np.concatenate([top, top[::-1]], 0)


def herm(w):
    """Symmetrize a weight over frequency (shifted grid) so the output is real."""
    wu = np.fft.ifftshift(w)
    wneg = np.roll(wu[::-1, ::-1], 1, (0, 1))
    return np.fft.fftshift(0.5 * (wu + wneg))


def run_variant(a, b, v, crossed):
    pad, balanced, smoothw, norm = v
    A, B = (mirror(a), mirror(b)) if pad else (a, b)
    M = A.shape[0]
    fa = np.fft.fftshift(np.fft.fft2(A, axes=(0, 1)), axes=(0, 1))
    fb = np.fft.fftshift(np.fft.fft2(B, axes=(0, 1)), axes=(0, 1))
    la, lb = np.log1p(np.abs(fa).mean(-1)), np.log1p(np.abs(fb).mean(-1))
    if balanced == 2:
        ia = ib = np.ones((M, M), F)
    elif balanced:
        ia = (la / np.maximum(la + lb, 1e-6) * 2).clip(0, 1).astype(F)
        ib = (lb / np.maximum(la + lb, 1e-6) * 2).clip(0, 1).astype(F)
    else:
        top = max(la.max(), lb.max())
        ia, ib = (la / top).astype(F), (lb / top).astype(F)
    soft = 0.8 if smoothw else 0.3
    snaps = ns.frames_of(ns.step_iter(M, ia, ib, max(AT)), set(AT))
    res = {}
    for k, s in snaps.items():
        w = ns.smooth(s[..., 0] - s[..., 1], soft)
        if smoothw:
            w = gaussian_filter(w, 3.0, mode="wrap")
        w = herm(w)[..., None]
        if crossed:
            mag = w * np.abs(fa) + (1 - w) * np.abs(fb)
            ph = (1 - w) * np.exp(1j * np.angle(fa)) + w * np.exp(1j * np.angle(fb))
            x = mag * ph / np.maximum(np.abs(ph), 1e-6)
        else:
            x = w * fa + (1 - w) * fb
        out = ns.inv(x)
        if pad:
            out = out[:N, :N]
        res[k] = (out, float((w[..., 0] > 0.5).mean()))
    outs = {}
    for k, (out, lead) in res.items():
        raw = out
        if norm:
            sa, sb = a.std((0, 1)), b.std((0, 1))
            mean = out.mean((0, 1))
            out = mean + (out - mean) * ((sa + sb) / 2 / np.maximum(out.std((0, 1)), 1e-6))
        outs[k] = (raw, np.clip(out, 0, 1) if norm else out, lead)
    return outs


def seam(img):
    d = np.abs(np.diff(img, 2, axis=0)).mean(-1)
    e = np.abs(np.diff(img, 2, axis=1)).mean(-1)
    edge = np.concatenate([d[:6].ravel(), d[-6:].ravel(), e[:, :6].ravel(), e[:, -6:].ravel()]).mean()
    mid = np.concatenate([d[N // 2 - 40:N // 2 + 40].ravel(), e[:, N // 2 - 40:N // 2 + 40].ravel()]).mean()
    return float(edge / max(mid, 1e-9))


VARIANTS = [("V0 baseline", (0, 0, 0, 0)), ("V1 + mirror padding", (1, 0, 0, 0)), ("V2 + balanced drive", (1, 1, 0, 0)),
            ("V3 + smoother weights", (1, 1, 1, 0)), ("V4 + normalize", (1, 1, 1, 1)),
            ("V2e equal drive (content ignored)", (1, 2, 0, 0)), ("V3e + smoother weights", (1, 2, 1, 0)),
            ("V4e + normalize", (1, 2, 1, 1))]


def main():
    out_dir = os.path.join(h.ROOT, "scratch/experiments/rivalry_freq_tame")
    os.makedirs(out_dir, exist_ok=True)
    results, sheets = {}, {False: [], True: []}
    for crossed in (False, True):
        kind = "crossed" if crossed else "plain"
        for vname, v in VARIANTS:
            row = []
            for pname in ("noise/rings", "gradient/bars"):
                a, b = (x[..., :3] for x in h.pictures(pname))
                outs = run_variant(a, b, v, crossed)
                ks = sorted(outs)
                raw, fin, lead = outs[ks[-1]]
                clipped = np.clip(fin, 0, 1)
                d = h.off_line(clipped, a, b)
                results["%s | %s | %s" % (kind, vname, pname)] = {
                    "range before clip": [round(float(raw.min()), 2), round(float(raw.max()), 2)],
                    "range of what is shown": [round(float(fin.min()), 2), round(float(fin.max()), 2)],
                    "share of pixels outside 0 to 1": round(float(((fin < 0) | (fin > 1)).mean()), 3),
                    "mean off-line distance": round(float(d.mean()), 3), "share > 0.05": round(float((d > 0.05).mean()), 2),
                    "A leads (share of bins)": round(lead, 2),
                    "change between snapshots": round(float(np.abs(outs[ks[-1]][1] - outs[ks[0]][1]).mean()), 3),
                    "seam energy ratio (edge/middle)": round(seam(clipped), 2)}
                row += [ns.tile(outs[k][1]) for k in ks]
            sheets[crossed].append(np.concatenate(row, 1))
    Image.fromarray(np.concatenate(sheets[False], 0)).save(os.path.join(out_dir, "sheet_plain.png"))
    Image.fromarray(np.concatenate(sheets[True], 0)).save(os.path.join(out_dir, "sheet_crossed.png"))
    json.dump(results, open(os.path.join(out_dir, "results.json"), "w"), indent=1)
    for k, r in results.items():
        print("%-58s range %-16s outside %.3f  dist %.3f  lead %.2f  change %.3f  seam %.2f" % (
            k, r["range before clip"], r["share of pixels outside 0 to 1"], r["mean off-line distance"], r["A leads (share of bins)"],
            r["change between snapshots"], r["seam energy ratio (edge/middle)"]))


if __name__ == "__main__":
    main()
