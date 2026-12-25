"""Phase 0 stills for spec_tensor.md: grain that follows a tensor beside today's Stipple, f_tf_hatch, and Hatch cut by the picture's tone.
Offline NumPy, 2026-12-24, Claude. Output: scratch/experiments/stipple_follow/ (gitignored). Run:
  PYTHONPATH=tests/lib uv run --no-project --with numpy --with pillow python .specify/stable/f_stipple/spike/follow_stills.py
Pictures: a NASA portrait and a gravel photo already in scratch/, and soft rings made here. Look at the files at full size: scaling them down
averages the dots away."""
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageOps
import follow as f
import tf_hatch_mirror as th
import tf_tensormap_mirror as tm
OUT = f.R / "scratch/experiments/stipple_follow"
OUT.mkdir(parents=True, exist_ok=True)
H = W = 640
IN = f.R / "scratch/cross_synthesis_s1/inputs"


def photo(p):
    a = np.asarray(ImageOps.fit(Image.open(p).convert("L"), (W, H), centering=(.5, .3)), np.float32) / 255
    return np.dstack([a, a, a, np.ones_like(a)]).astype(np.float32)


def rings():
    y, x = (np.mgrid[0:H, 0:W] + .5) / H
    a = (.5 + .35 * np.cos(np.hypot(x - .5, y - .5) * 2 * np.pi * 4)).astype(np.float32)
    return np.dstack([a, a, a, np.ones_like(a)]).astype(np.float32)


def tensor(pic, strength=100.):
    t = tm.stage_a(pic)
    for ax in (0, 1):
        t = tm.stage_b(t, 3, ax, r_max=16)
    return tm.stage_c(t, strength=np.float32(strength))[0]


def sheet(name, cells, cols=3):
    rows = -(-len(cells) // cols)
    S = Image.new("RGB", (cols * (W + 8), rows * (H + 34)), (40, 40, 40))
    d, font = ImageDraw.Draw(S), ImageFont.load_default(22)
    for i, (label, im) in enumerate(cells):
        x, y = (i % cols) * (W + 8), (i // cols) * (H + 34)
        d.text((x + 6, y + 3), label, fill="white", font=font)
        S.paste(Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)).convert("RGB"), (x, y + 32))
    S.save(OUT / f"{name}.png")
    print(OUT / f"{name}.png")


for name, pic in (("portrait", photo(IN / "nasa/collins.jpg")), ("gravel", photo(IN / "gravel/gravel.jpg")), ("rings", rings())):
    raw = tensor(pic)
    ax, coh = f.decode(raw)
    go = lambda **k: f.dots(pic, f.field(H, W, ax, coh, **k))
    kw = dict(floor=.1, length=.5, grain=.5, contrast=.5, line=0.)
    hatch = th.chain(raw, fill=th.fill_from_density(.7), **kw)[0][..., 0]
    rank = np.empty(H * W, np.float32); rank[np.argsort(hatch, axis=None, kind="stable")] = np.linspace(0, 1, H * W)
    cut = f.dots(pic, rank.reshape(H, W))
    sheet(f"{name}_compare", [("picture", pic[..., 0]), ("Hatch", hatch), ("Hatch evened out, cut by the picture's tone", cut),
                              ("today, Aniso. 0.5", go(follow=0.)), ("Follow, Aniso. 0.5", go()), ("Follow, Aniso. 1", go(anisotropy=1.))])
    sheet(f"{name}_choices", [(f"{n} directions, Aniso. 1", go(anisotropy=1., n=n)) for n in (8, 16, 48)] +
          [("16, today's spacing at Angle 0", go(spacing="fold", anisotropy=1.)), ("16, finer lines", go(cap=1.6, anisotropy=1.)),
           ("16, nearest direction only", go(anisotropy=1., sharp=1.))])
