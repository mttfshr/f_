"""Stills for D6 and for the enlargement, f_frost, 2026-12-22, Claude, offline. Nothing patched, Fill 0. Writes PNGs to scratch (STILLS).
Run: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 stills.py"""
import os
from frost_core import *
from PIL import Image, ImageDraw
STILLS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../scratch/experiments/picture_materials/frost_plan")  # local, gitignored
def cover(v, high, H): return np.clip((v - .5) * H / high * .9 + .5, 0, 1)      # smoothed flag -> an edge about one pixel soft
def save(name, tiles, labels):
    im = Image.fromarray((255 * np.vstack([np.hstack(r) for r in tiles]).clip(0, 1)).astype(np.uint8)); d = ImageDraw.Draw(im); h, w = tiles[0][0].shape
    for r, row in enumerate(labels):
        for c, s in enumerate(row): d.rectangle((c * w, r * h, c * w + 7 * len(s) + 8, r * h + 16), fill=0); d.text((c * w + 4, r * h + 2), s, fill=255)
    im.save(f"{STILLS}/{name}.png")
def state(high, secs=75):
    for t, m, w in sim(lambda t: spots(t, 16 / 9), secs, high): pass
    return m
def shades(m, high, win, H):
    gh, gw = m.s.shape; ice = (m.s >= 1).astype(np.float32); L = lambda f, k="soft": look(f, gw, gh, H, H * 16 // 9, k, *win, H=H); v = L(ice); c = cover(v, high, H); a = L(m.age * ice) / np.maximum(v, 1e-3)
    return dict(even=.6 * c, age=c * (.3 + .7 * np.exp(-a / 15) * np.clip(a / .8, 0, 1)), edge=c * (.3 + .7 * np.clip((v - .5) * 2, 0, 1) ** 1.2), hexes=.6 * L(ice, "hex"), blur=.6 * v)
def bent(m, high, amt, H=720):
    """the finished picture resampled along a slow smooth bend, amt in frame heights: how curved ferns would look"""
    from scipy.ndimage import map_coordinates
    big = shades(m, high, (0, 0, H, H * 16 // 9), H)["age"]; y, x = np.mgrid[0:H, 0:H * 16 // 9] / H
    return map_coordinates(big, [H * (y + amt * np.sin(5.1 * x + 2.2 * np.sin(3.3 * y + 1))), H * (x + amt * np.sin(4.3 * y + 1.7 * np.sin(3.9 * x + 2)))], order=1, mode="nearest")
S = {h: state(h) for h in (180, 270, 360)}
W = (400, 700, 360, 640); K = {h: shades(m, h, W, 1080) for h, m in S.items()}
save("enlarge", [[K[h][k] for k in ("hexes", "blur", "even")] for h in S], [[f"{h} cells high, {n}" for n in ("nearest cell", "smoothed", "smoothed + hard edge")] for h in S])
save("shade_crop", [[K[h][k] for k in ("even", "age", "edge")] for h in S], [[f"{h} cells high, {k}" for k in ("even", "age", "edge")] for h in S])
F = {h: shades(S[h], h, (0, 0, 720, 1280), 720) for h in (180, 360)}
for k in ("even", "age", "edge"): save(f"shade_{k}", [[F[180][k]], [F[360][k]]], [[f"180 cells high, {k}"], [f"360 cells high, {k}"]])
save("bent", [[bent(S[270], 270, 0)], [bent(S[270], 270, .06)]], [["270 cells high, straight"], ["270 cells high, bent when drawn"]])
