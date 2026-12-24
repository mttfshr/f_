"""Phase 0 stills for f_tf_strain (spec, success criterion 1). Offline, 2026-12-24, Claude.
Runs the f_vf_fluid and f_rt mirrors, takes strain from their encoded vecfields, draws it with the shipped f_tf_hatch and
f_tf_glyph mirrors, and draws two controls the same way: hatching along the picture's edges (f_tf_tensormap) and hatching
along the flow itself. Not a mirror of any codebox. Output: scratch/experiments/tf_strain/ (gitignored).

  PYTHONPATH=tests/lib uv run --no-project --with numpy --with pillow python .specify/stable/f_tf_strain/spike/strain_stills.py

Sources: this library's mirrors only. The strain encoding is spec.md, "Outlet format".
"""
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

R = Path(__file__).resolve().parents[4]
for d in ("fluid", "rt", "tf_hatch", "tf_glyph", "tf_tensormap"):
    sys.path.insert(0, str(R / "tests/modules" / d))
import fluid_mirror as fm          # noqa: E402
import rt_mirror as rt             # noqa: E402
import tf_glyph_mirror as tg       # noqa: E402
import tf_hatch_mirror as th       # noqa: E402
import tf_tensormap_mirror as tm   # noqa: E402
import gpu_sim as g                # noqa: E402

OUT = R / "scratch/experiments/tf_strain"
F = np.float32


def field(u, v):
    t = np.zeros(u.shape + (4,), F)
    t[..., 0], t[..., 1], t[..., 2], t[..., 3] = .5 + .5 * u, .5 + .5 * v, .5, 1
    return t


def pack(xx, xy, yy):
    t = np.zeros(xx.shape + (4,), F)
    t[..., 0], t[..., 1], t[..., 2], t[..., 3] = xx, xy * .5 + .5, yy, 1
    return t


def level(xx, xy, yy):
    """The Gain dial, set the same way for every source: 90th percentile of strength at 1."""
    k = 1 / max(float(np.percentile(xx + yy, 90)), 1e-9)
    return pack(xx * k, xy * k, yy * k)


def box(a, r):
    if r < 1:
        return a
    p = np.pad(a, r, mode="edge")
    for ax in (0, 1):
        c = np.cumsum(np.insert(p, 0, 0, axis=ax).astype(np.float64), axis=ax)
        n = 2 * r + 1
        p = (np.take(c, range(n, c.shape[ax]), axis=ax) - np.take(c, range(0, c.shape[ax] - n), axis=ax)) / n
    return p


def strain(vec, size=.008, average=0.0, squeeze=False):
    """vec: encoded vecfield, square pixels. size and average are fractions of the frame height."""
    h, w = vec.shape[:2]
    s = max(1, round(size * h))
    u, v = ((np.pad(vec[..., i], s, mode="edge").astype(np.float64) - .5) * 2 for i in (0, 1))
    c = slice(s, -s)
    dx = lambda a: (a[c, 2 * s:] - a[c, :-2 * s]) / (2 * s / h)
    dy = lambda a: (a[2 * s:, c] - a[:-2 * s, c]) / (2 * s / h)
    sxx, syy, sxy = dx(u), dy(v), (dy(u) + dx(v)) / 2
    p, d = np.abs(sxx + syy) / 2, np.hypot((sxx - syy) / 2, sxy)
    e, sg = p + d, (-1 if squeeze else 1)
    J = [e / 2 - sg * (sxx - syy) / 4, -sg * sxy / 2, e / 2 + sg * (sxx - syy) / 4]
    return level(*(box(j, round(average * h)) for j in J))


def along_flow(vec):
    u, v = (vec[..., 0] - .5) * 2, (vec[..., 1] - .5) * 2
    return level(v * v, -u * v, u * u)          # strongest across the flow, so marks lie along it


def edges(pic):
    a = tm.stage_b(tm.stage_b(tm.stage_a(pic), 3, 0), 3, 1)
    return level(a[..., 0], a[..., 1], a[..., 2])


def hatch(t):
    """f_tf_hatch at its shipped defaults."""
    return th.chain(t, floor=.1, length=.5, grain=.5, contrast=.5, line=0., fill=th.fill_from_density(.7))[0][..., :3]


def glyphs(t):
    h, w = t.shape[:2]
    return tg.glyph(t, grid=36, tex_w=w, tex_h=h)[..., :3]


def coherence(t):
    a, b, c = t[..., 0], (t[..., 1] - .5) * 2, t[..., 2]
    tr = a + c
    m = tr > .1
    return (np.hypot(a - c, 2 * b) / np.maximum(tr, 1e-9))[m]


def fluid_flow(n=720, frames=360):
    """Three soft pushes that wander for 300 frames, then 60 frames left alone. Dye stripes are carried along."""
    p = fm.Params(force=.02, viscosity=.25, drag=.1)
    st = fm.zero_state(256)
    yy, xx = (np.mgrid[0:256, 0:256] + .5) / 256
    ny, nx = (np.mgrid[0:n, 0:n] + .5) / n
    X, Y = nx.copy(), ny.copy()
    for f in range(frames):
        a = b = np.zeros((256, 256))
        if f < frames - 60:
            for i in range(3):
                t = f * .02 * (1 + .3 * i) + 2.1 * i
                cx, cy = .5 + .3 * np.cos(t), .5 + .3 * np.sin(1.3 * t + i)
                w = np.exp(-((xx - cx) ** 2 + (yy - cy) ** 2) / .007)
                a, b = a - w * np.sin(t), b + w * np.cos(1.3 * t + i)
        st = fm.step(st, field(np.clip(a, -1, 1), np.clip(b, -1, 1)), p)
        # carry coordinates back through the flow, for the dye picture only
        if f >= frames - 160:
            uv = fm.interp(st, nx, ny)
            qx, qy = nx - uv[..., 0] * p.dt, ny - uv[..., 2] * p.dt
            maps = np.zeros((n, n, 4), F)
            maps[..., 0], maps[..., 1] = X - nx, Y - ny
            off = fm.interp(maps, qx.astype(F), qy.astype(F))
            X, Y = qx + off[..., 0], qy + off[..., 1]
    s = float(np.percentile(np.abs(st[..., (0, 2)]), 99.5))
    vec = fm.enc(None, st, .9 / s, 0, 0, size=(n, n))
    dye = np.zeros((n, n, 4), F)
    dye[..., :3] = (.5 + .5 * np.cos(2 * np.pi * 5 * X))[..., None]
    dye[..., 3] = 1
    return dye, vec


def rt_flow(h=540, w=960, frames=420):
    sim = rt.Sim(rt.Params(aspect=w / h, buoyancy=.5)).step(frames)
    s = float(np.percentile(np.abs(sim.vel[..., (0, 2)]), 99.5))
    look, vec, _ = rt.enc(sim.vel, sim.dye, sim.p.with_(flow=.9 / s), (h, w))
    return look, vec


def sheet(name, pic, vec):
    a, b = strain(vec), strain(vec, average=.02)
    for tag, t in (("strain as specced", a), ("strain averaged", b), ("picture edges", edges(pic)), ("along flow", along_flow(vec))):
        c = coherence(t)
        print(f"{name:6s} {tag:18s} coherence 5/50/95%: " + " ".join(f"{x:.2f}" for x in np.percentile(c, (5, 50, 95)))
              + f"   drawn area {np.mean(t[..., 0] + t[..., 2] > .1):.2f}")
    panels = [("The flow (dye)", pic[..., :3]), ("CONTROL 1: hatch along the picture's edges", hatch(edges(pic))),
              ("CONTROL 2: hatch along the flow itself", hatch(along_flow(vec))),
              ("STRAIN: hatch, as specced", hatch(a)), ("STRAIN: hatch, averaged", hatch(b)), ("STRAIN: glyphs, averaged", glyphs(b))]
    h, w = pic.shape[:2]
    font = ImageFont.load_default(20)
    S = Image.new("RGB", (3 * w + 20, 2 * (h + 34) + 10), (40, 40, 40))
    d = ImageDraw.Draw(S)
    for i, (label, im) in enumerate(panels):
        x, y = (i % 3) * (w + 10), (i // 3) * (h + 44)
        im8 = Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8))
        S.paste(im8, (x, y + 34))
        d.text((x + 8, y + 5), label, fill="white", font=font)
        im8.save(OUT / f"{name}_{i + 1}.png")
    S.save(OUT / f"{name}_sheet.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in (("fluid", fluid_flow), ("rt", rt_flow)):
        t0 = time.time()
        pic, vec = fn()
        print(name, "flow made in", round(time.time() - t0, 1), "s")
        np.savez_compressed(OUT / f"{name}.npz", pic=pic, vec=vec)
        sheet(name, pic, vec)
