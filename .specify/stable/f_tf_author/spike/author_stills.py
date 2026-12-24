"""Stills for f_tf_author. Offline, 2026-12-24, Claude. The mirror's tensor drawn with the shipped f_tf_hatch and f_tf_glyph
mirrors. Output: scratch/experiments/tf_author/ (gitignored). Not a test.
  PYTHONPATH=tests/lib uv run --no-project --with numpy --with pillow python .specify/stable/f_tf_author/spike/author_stills.py
Sources: this library's mirrors only."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
R = Path(__file__).resolve().parents[4]
for d in ("tf_hatch", "tf_glyph", "tf_author"):
    sys.path.insert(0, str(R / "tests/modules" / d))
import tf_author_mirror as m   # noqa: E402
import tf_glyph_mirror as tg   # noqa: E402
import tf_hatch_mirror as th   # noqa: E402
OUT = R / "scratch/experiments/tf_author"
H, W = 540, 960
O = (m.OFF, .5, .5)
hatch = lambda t: th.chain(t, floor=.1, length=.5, grain=.5, contrast=.5, line=0., fill=th.fill_from_density(.7))[0][..., :3]
glyphs = lambda t: tg.glyph(t, grid=36, tex_w=W, tex_h=H)[..., :3]
P = [("Opening look: Loop above Delta, Angle 0", hatch, dict()),
     ("The same, Angle 90", hatch, dict(angle=90.)),
     ("The same, glyphs", glyphs, dict()),
     ("One Whorl, Angle 60: spiral", hatch, dict(points=((m.WHORL, .5, .5), O, O, O), angle=60.)),
     ("Two Loops, two Deltas, Angle 90", hatch, dict(points=((1, .4, .4), (1, .6, .55), (2, .2, .8), (2, .8, .85)), angle=90.)),
     ("Cross, Angle 0", hatch, dict(points=((m.CROSS, .5, .5), O, O, O)))]
OUT.mkdir(parents=True, exist_ok=True)
S = Image.new("RGB", (3 * W + 20, 2 * (H + 44)), (40, 40, 40))
d, font = ImageDraw.Draw(S), ImageFont.load_default(24)
for i, (label, draw, kw) in enumerate(P):
    x, y = (i % 3) * (W + 10), (i // 3) * (H + 44)
    S.paste(Image.fromarray((np.clip(draw(m.author(H, W, **kw)[0]), 0, 1) * 255).astype(np.uint8)), (x, y + 38))
    d.text((x + 8, y + 5), label, fill="white", font=font)
S.resize((S.width // 2, S.height // 2)).save(OUT / "sheet.png")
