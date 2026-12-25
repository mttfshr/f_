"""plate_check.py -- stills of f_engrave's Plate mode (offline mirror, nothing from the GPU).

Splits a color picture with the f_separate mirror (default inks), engraves each plate and adds them up.
Run from the repo root:
  PYTHONPATH=tests/lib:tests/modules/engrave:tests/modules/separate uv run --no-project --with numpy --with pillow \
      python3 tests/modules/engrave/spike/plate_check.py PICTURE OUT_DIR [OLDER_MIRROR.py]
With an older mirror (git show REV:tests/modules/engrave/engrave_mirror.py > file) it writes a before-and-after sheet only.
"""
import importlib.util
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

import engrave_mirror as m
import separate_mirror as s

H, W = 720, 960
INKS = np.array([[1.0, 0.25, 0.0], [0.0, 0.6, 0.6], [0.45, 0.0, 1.0]], np.float32)


def load(path):
    im = Image.open(path).convert("RGB")
    k = max(W / im.width, H / im.height)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    x, y = (im.width - W) // 2, (im.height - H) // 2
    a = np.asarray(im.crop((x, y, x + W, y + H)), np.float32) / 255
    return np.dstack([a, np.ones((H, W), np.float32)])


def img(a, label=None):
    im = Image.fromarray((np.clip(a[..., :3], 0, 1) * 255 + 0.5).astype(np.uint8))
    if label:
        d = ImageDraw.Draw(im)
        d.rectangle((0, 0, 12 + 11 * len(label), 30), fill=(0, 0, 0))
        d.text((8, 6), label, fill=(255, 255, 255), font_size=18)
    return im


def sheet(rows):
    out = Image.new("RGB", (W * len(rows[0]), H * len(rows)))
    for r, row in enumerate(rows):
        for c, im in enumerate(row):
            out.paste(im, (c * W, r * H))
    return out


def main(path, out):
    name, out = Path(path).stem, Path(out)
    pic = load(path)
    plates = s.separate_stage(pic, INKS)
    comp = plates[3]

    def total(angles, **kw):
        parts = [m.render(p, plate=1.0, angle=a, **kw)[0] for p, a in zip(plates[:3], angles)]
        return parts, np.clip(sum(p[..., :3] for p in parts), 0, 1)

    parts, turned = total((0.0, 30.0, 60.0))
    _, same = total((0.0, 0.0, 0.0))
    _, clean = total((0.0, 30.0, 60.0), outline=0.0)
    _, coarse = total((0.0, 30.0, 60.0), pitch=0.016)
    picture = m.render(pic)[0]
    wrong = m.render(plates[0])[0]
    sheet([[img(pic, "source"), img(comp, "f_separate composite"), img(picture, "Picture mode, as today")],
           [img(p, f"plate {i}") for i, p in enumerate(plates[:3])],
           [img(p, f"plate {i}, engraved") for i, p in enumerate(parts)]]).resize((W * 2, H * 2), Image.LANCZOS).save(out / f"{name}_1_steps.png")
    img(turned).save(out / f"{name}_2_print_angles_0_30_60.png")
    sheet([[img(turned, "A angles 0 / 30 / 60"), img(same, "B same angles")],
           [img(clean, "C as A, no outline"), img(coarse, "D as A, coarser pitch")]]).save(out / f"{name}_3_variants.png")
    img(wrong, "plate 0 in Picture mode").save(out / f"{name}_4_plate_in_picture_mode.png")
    cov = [p[..., :3].max(-1) for p in plates[:3]]
    print(name, "coverage", [round(float(c.mean()), 3) for c in cov],
          "engraved", [round(float(p[..., :3].max(-1).mean()), 3) for p in parts],
          "mean composite", comp[..., :3].mean((0, 1)).round(3), "mean print", turned.mean((0, 1)).round(3))


def compare(path, out, older):
    """Rows: before, after. Columns: f_separate plates 0, 1, 2 engraved, then the print (angles 0 / 30 / 60)."""
    spec = importlib.util.spec_from_file_location("older_mirror", older)
    old = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(old)
    name, out = Path(path).stem, Path(out)
    plates = s.separate_stage(load(path), INKS)
    target = plates[3][..., :3].mean()
    rows = []
    for label, mod in (("before", old), ("after", m)):
        parts = [mod.render(p, plate=1.0, angle=a)[0] for p, a in zip(plates[:3], (0.0, 30.0, 60.0))]
        total = np.clip(sum(p[..., :3] for p in parts), 0, 1)
        rows.append([img(p, f"{label}: plate {i}") for i, p in enumerate(parts)] + [img(total, f"{label}: print")])
        print(name, label, "ink", [round(float(p[..., :3].max(-1).mean()), 3) for p in parts],
              "brightness / composite", round(float(total.mean() / target), 2))
    sheet([[rows[0][3], rows[1][3]]]).save(out / f"{name}_5_faint_print.png")
    sheet([r[:3] for r in rows]).resize((W * 2, H * 4 // 3), Image.LANCZOS).save(out / f"{name}_6_faint_plates.png")


if __name__ == "__main__":
    compare(*sys.argv[1:4]) if len(sys.argv) > 3 else main(*sys.argv[1:3])
