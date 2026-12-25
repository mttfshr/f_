"""RUNS AT COMMIT a2a9997c ONLY: it imports the first mirror, tf_mix_mirror, since replaced by tf_blend_mirror. Kept as the record.
Stills of six tensor blend modes beside a plain crossfade and two layers of strokes. Offline, 2026-12-24, Claude; Matt asked for them.
A: a picture's edges (f_tf_tensormap mirror at the module's defaults). B: f_tf_author. Drawn with the f_tf_hatch mirror. Turn, Direction,
Agree and Differ are sketches that exist only here; Fill and Add are the f_tf_mix mirror. Output: scratch/experiments/tf_mix/ (gitignored).
Not a test.
  PYTHONPATH=tests/lib uv run --no-project --with numpy --with pillow python .specify/f_tf_mix/spike/blend_stills.py
A tensor is kept as strength t and one complex number q = (Jxx - Jyy) + 2i Jxy: its angle is twice the line's angle (measured across the
line), its size is t times the directionality. A flat line is q = -t.
  Turn       A's strength; A's angle plus B's (a flat B changes nothing)
  Direction  A's strength; B's angle and directionality
  Agree      A times max(0, c), c = directionality A * directionality B * cos(2 * angle between): 1 parallel, 0 from 45 degrees on
  Differ     A times max(0, -c): 1 at a right angle, 0 up to 45 degrees
Every mode levels both sides first, strength E becoming E / (1 + E).
Sources: this library's mirrors; angle doubling as in docs/f-reference/f_tensor_type.md; the four sketches were worked out here, no source
consulted. Pictures: a NASA portrait and a gravel photo already in scratch/."""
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
OUT.mkdir(parents=True, exist_ok=True)
H = W = 640
OFF = (0, .5, .5)
POINTS = {"loop and delta": ((1, .5, .3), (2, .5, .75), OFF, OFF), "whorl": ((3, .5, .42), OFF, OFF, OFF), "flat": (OFF,) * 4}


def tensormap(path, strength=100):
    pic = np.ones((H, W, 4), np.float32)
    pic[..., :3] = np.asarray(ImageOps.fit(Image.open(path).convert("RGB"), (W, H), centering=(.5, .3)), np.float32) / 255
    t = tm.stage_a(pic)
    for ax in (0, 1):
        t = tm.stage_b(t, 3, ax, r_max=16)
    return pic[..., :3], tm.stage_c(t, strength=np.float32(strength))[0]


def split(raw):
    t = raw[..., 0] + raw[..., 2]
    return t / (1 + t), ((raw[..., 0] - raw[..., 2]) + 4j * (raw[..., 1] - .5)) / (1 + t)


def join(t, q):
    return np.stack([(t + q.real) / 2, q.imag / 4 + .5, (t - q.real) / 2, np.ones_like(t)], -1).astype(np.float32)


def sketch(mode, a, b):
    (ta, qa), (tb, qb) = split(a), split(b)
    sa, sb = qa / np.maximum(ta, 1e-6), qb / np.maximum(tb, 1e-6)
    c = (sa * np.conj(sb)).real
    if mode == "Turn":
        return join(ta, -qa * sb)
    if mode == "Direction":
        return join(ta, ta * sb)
    w = np.maximum(0, c if mode == "Agree" else -c)
    return join(ta * w, qa * w)


def hatch(x, seed=0, floor=.1):
    return th.chain(x, floor=floor, length=.5, grain=.5, contrast=.5, line=0., fill=th.fill_from_density(.7), seed=seed)[0][..., :3]


def sheet(name, cells, cols=4):
    rows = -(-len(cells) // cols)
    S = Image.new("RGB", (cols * (W + 8), rows * (H + 34)), (40, 40, 40))
    d, font = ImageDraw.Draw(S), ImageFont.load_default(24)
    for i, (label, im) in enumerate(cells):
        x, y = (i % cols) * (W + 8), (i // cols) * (H + 34)
        d.text((x + 6, y + 2), label, fill="white", font=font)
        S.paste(Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)), (x, y + 32))
    S.save(OUT / f"{name}.png")
    print(OUT / f"{name}.png")


def six(A, B):
    return [("Fill", hatch(m.mix(A, B, H, W, mode=m.FILL)[0])), ("Add", hatch(m.mix(A, B, H, W, mode=m.ADD)[0]))] + \
           [(n, hatch(sketch(n, A, B))) for n in ("Turn", "Direction", "Agree", "Differ")]


if __name__ == "__main__":
    flat = au.author(H, W, POINTS["flat"])[0]
    pics = {"portrait": R / "scratch/cross_synthesis_s1/inputs/nasa/collins.jpg", "gravel": R / "scratch/cross_synthesis_s1/inputs/gravel/gravel.jpg"}
    for pname, bname in (("portrait", "loop and delta"), ("portrait", "whorl"), ("gravel", "loop and delta")):
        pic, A = tensormap(pics[pname])
        B = au.author(H, W, POINTS[bname])[0]
        ta, qa = split(A)
        assert np.abs(sketch("Turn", A, flat) - join(ta, qa)).max() < 1e-5       # a flat B leaves A alone
        for n in ("Turn", "Direction", "Agree", "Differ"):
            t, q = split(sketch(n, A, B))
            assert (np.abs(q) <= t + 1e-5).all(), n                              # still a real tensor: directionality at most 1
        ha, hb = hatch(A), hatch(B, seed=7)
        sheet(f"blend_{pname}_{bname.replace(' ', '_')}",
              [("picture", pic), ("A: the picture's edges", ha), (f"B: Author, {bname}", hatch(B)), ("plain crossfade, halfway", hatch((A + B) / 2)),
               ("strokes layered after Hatch (lighten)", np.maximum(ha, hb))] + six(A, B))

    # Two follow-ups on the portrait: is Add only Level, or a crossfade with Strength turned down? Does Direction show A with a higher Floor?
    B = au.author(H, W, POINTS["loop and delta"])[0]
    At = {k: tensormap(pics["portrait"], k)[1] for k in (3, 10, 30, 100)}
    A = At[100]
    add = m.mix(A, B, H, W, mode=m.ADD)[0]
    ang = lambda x: np.arctan2(4 * (x[..., 1] - .5), x[..., 0] - x[..., 2]) / 2
    off = lambda x, y: np.degrees(np.abs((ang(x) - ang(y) + np.pi / 2) % np.pi - np.pi / 2))
    leveled = m.mix(A, B, H, W, mode=m.BLEND, amount=.5)[0]
    print("degrees off Add, mean over the frame: leveled fade halfway %.3f" % off(leveled, add).mean(),
          " plain crossfade halfway at Strength", {k: round(float(off((a + B) / 2, add).mean()), 1) for k, a in At.items()})
    D = sketch("Direction", A, B)
    sheet("blend_followups", [("Add, Strength 100", hatch(add))] + [(f"plain crossfade, Strength {k}", hatch((At[k] + B) / 2)) for k in (30, 10, 3)] +
          [(f"Direction, Hatch Floor {f}", hatch(D, floor=f)) for f in (.1, .5, .8)] + [("Direction, Strength 10, Floor 0.5", hatch(sketch("Direction", At[10], B), floor=.5))])
