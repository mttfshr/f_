"""RUNS AT COMMIT a2a9997c ONLY: it imports the first mirror, tf_mix_mirror, since replaced by tf_blend_mirror. Kept as the record.
Stills for f_tf_mix on a real portrait. Offline, 2026-12-24, Claude. A: the picture's edges (f_tf_tensormap mirror at the module's
defaults). B: f_tf_author, two points. Drawn with the shipped f_tf_hatch mirror. Rows: controls (A alone, B alone, plain fade as a stock
crossfade gives), then Fill at several switch settings. Output: scratch/experiments/tf_mix/ (gitignored). Not a test.
  PYTHONPATH=tests/lib uv run --no-project --with numpy --with pillow python .specify/f_tf_mix/spike/mix_stills.py [picture]
Sources: this library's mirrors only. Picture: a NASA portrait already in scratch/."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageOps
R = Path(__file__).resolve().parents[3]
for d in ("tf_hatch", "tf_tensormap", "tf_author", "tf_mix"):
    sys.path.insert(0, str(R / "tests/modules" / d))
import tf_author_mirror as au      # noqa: E402
import tf_hatch_mirror as th       # noqa: E402
import tf_mix_mirror as m          # noqa: E402
import tf_tensormap_mirror as tm   # noqa: E402
OUT = R / "scratch/experiments/tf_mix"
src = Path(sys.argv[1]) if len(sys.argv) > 1 else R / "scratch/cross_synthesis_s1/inputs/nasa/collins.jpg"
H, W = 640, 640
pic = np.ones((H, W, 4), np.float32)
pic[..., :3] = np.asarray(ImageOps.fit(Image.open(src).convert("RGB"), (W, H), centering=(.5, .3)), np.float32) / 255
t = tm.stage_a(pic)
for ax in (0, 1):
    t = tm.stage_b(t, 3, ax, r_max=16)
A = tm.stage_c(t, strength=np.float32(100))[0]
B = au.author(H, W, ((1, .3, .3), (2, .7, .75), (0, .5, .5), (0, .5, .5)), angle=30.)[0]
hatch = lambda x: th.chain(x, floor=.1, length=.5, grain=.5, contrast=.5, line=0., fill=th.fill_from_density(.7))[0][..., :3]
tr = A[..., 0] + A[..., 2]
sure = m.gap(m.side(A)[0]) / (1 + tr)
print("A strength percentiles 10 50 90 99:", np.percentile(tr, [10, 50, 90, 99]).round(3), " sureness:", np.percentile(sure, [10, 50, 90, 99]).round(3))
fill = lambda **k: hatch(m.mix(A, B, H, W, **k)[0])
P = [("picture", pic[..., :3]), ("A alone: picture edges", hatch(A)), ("B alone: Author", hatch(B)),
     ("stock crossfade, halfway", hatch(A * .5 + B * .5)),
     ("Blend, Level on, halfway", fill(mode=0, amount=.5)), ("Add, Level on", fill(mode=1)),
     ("Fill, switch 0.1 to 0.5", fill()), ("Fill, switch 0 to 1", fill(lo=0., hi=1.)), ("Fill, switch 0.02 to 0.2", fill(lo=.02, hi=.2)),
     ("Fill 0.1 to 0.5, Mix 0.5", fill(amount=.5)), ("Fill 0.2 to 0.4", fill(lo=.2, hi=.4)), ("Fill 0.1 to 0.5, Level off", fill(level=0))]
OUT.mkdir(parents=True, exist_ok=True)
S = Image.new("RGB", (3 * (W + 8), 4 * (H + 34)), (40, 40, 40))
d, font = ImageDraw.Draw(S), ImageFont.load_default(22)
for i, (label, im) in enumerate(P):
    x, y = (i % 3) * (W + 8), (i // 3) * (H + 34)
    d.text((x + 6, y + 4), label, fill="white", font=font)
    S.paste(Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)), (x, y + 32))
S.save(OUT / "sheet.png")
print(OUT / "sheet.png")

# Stock crossfade against Fill, in degrees between the marks and the side each area should follow, at three tensormap Strengths.
import math  # noqa: E402
ang = lambda x: np.arctan2(4 * (x[..., 1] - .5), x[..., 0] - x[..., 2]) / 2
gap_deg = lambda x, y: np.degrees(np.abs((ang(x) - ang(y) + math.pi / 2) % math.pi - math.pi / 2))
cells = []
for s in (10, 100, 1000):
    a = tm.stage_c(t, strength=np.float32(s))[0]
    trace, coh = a[..., 0] + a[..., 2], m.gap(m.side(a)[0]) / np.maximum(a[..., 0] + a[..., 2], 1e-6)
    base = tm.stage_c(t, strength=np.float32(100))[0]
    edge = (base[..., 0] + base[..., 2] > 5) & (coh > .7)
    flat = base[..., 0] + base[..., 2] < .1
    print(f"Strength {s}: edges {edge.mean():.0%}, flat {flat.mean():.0%} of the frame")
    for name, o in [(f"crossfade {k}", a * (1 - k) + B * k) for k in (.25, .5, .75, .9)] + [("Fill", m.mix(a, B, H, W)[0]), ("Fill, Mix .5", m.mix(a, B, H, W, amount=.5)[0])]:
        print(f"  {name:15s} edges turned away from A: mean {gap_deg(o, a)[edge].mean():5.1f}   flat areas off B: mean {gap_deg(o, B)[flat].mean():5.1f}")
    cells += [(f"Strength {s}: crossfade, halfway", hatch(a * .5 + B * .5)), (f"Strength {s}: Fill", hatch(m.mix(a, B, H, W)[0]))]
S = Image.new("RGB", (2 * (W + 8), 3 * (H + 34)), (40, 40, 40))
d = ImageDraw.Draw(S)
for i, (label, im) in enumerate(cells):
    x, y = (i % 2) * (W + 8), (i // 2) * (H + 34)
    d.text((x + 6, y + 4), label, fill="white", font=font)
    S.paste(Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)), (x, y + 32))
S.save(OUT / "crossfade_or_fill.png")
