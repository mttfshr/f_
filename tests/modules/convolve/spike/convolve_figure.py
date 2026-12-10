"""
convolve_figure.py -- offline look for f_convolve (T013 pictures; Matt: "look first",
2026-12-09; Claude, offline NumPy, nothing run in Max). Asks one question: does a
star IR on a sparse bright-on-dark source read well through the module's design
(minify to a 256 grid, FFT convolve, magnify), in Wrap and Pad edge modes, next to
a crisp full-resolution reference?

Pipeline mirrored (spec G2, G3, G5, G7): render 1024 -> box-minify source and IR to
256 -> normalize IR to sum 1 -> circular convolution by FFT (IR centered, so its
middle sits on the origin) -> magnify bilinear. Pad: both minified to 128, placed in
the middle of a 256 grid (zeros around), convolved, central 128 cropped, magnified.
Reference: the same convolution at 1024 with the IR at 1024 (the crisp "render size"
result the module does not attempt).

Run: uv run --no-project --with numpy --with pillow python3 -I \
         tests/modules/convolve/spike/convolve_figure.py
Output: scratch/cross_synthesis_s1/../convolve_phase0/*.png (gitignored scratch/).
"""
import os

import numpy as np
from PIL import Image

R = 1024                      # render size
G = 256                       # DFT grid (spec G3)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", "scratch", "convolve_phase0")
os.makedirs(OUT, exist_ok=True)


def disc(cx, cy, r):
    yy, xx = np.mgrid[0:R, 0:R]
    return (((xx - cx) ** 2 + (yy - cy) ** 2) <= r * r).astype(np.float64)


def make_source():
    s = np.zeros((R, R))
    for cx, cy, r in ((200, 210, 12), (620, 300, 8), (830, 720, 14), (310, 800, 6), (1010, 512, 9)):
        s = np.maximum(s, disc(cx, cy, r))
    yy, xx = np.mgrid[0:R, 0:R]
    s = np.maximum(s, ((abs(yy - 600) < 3) & (xx > 480) & (xx < 560)).astype(np.float64))
    return s


def make_star(kind):
    """IR on the render grid, centered at (R/2, R/2), size in fractions of the frame."""
    yy, xx = np.mgrid[0:R, 0:R]
    x, y = (xx + 0.5 - R / 2) / R, (yy + 0.5 - R / 2) / R
    ir = np.zeros((R, R))
    if kind == "star":
        for k in range(3):                         # 3 lines = 6 rays
            th = k * np.pi / 3 + 0.2
            perp = np.abs(x * np.sin(th) - y * np.cos(th))
            along = np.abs(x * np.cos(th) + y * np.sin(th))
            ir = np.maximum(ir, ((perp < 0.0035) & (along < 0.20)).astype(np.float64))
        ir = np.maximum(ir, (np.hypot(x, y) < 0.012).astype(np.float64))
    elif kind == "ring":
        r = np.hypot(x, y)
        ir = ((r > 0.085) & (r < 0.10)).astype(np.float64)
    elif kind == "disc":
        ir = (np.hypot(x, y) < 0.06).astype(np.float64)
    return ir


def box_minify(a, g):
    f = a.shape[0] // g
    return a.reshape(g, f, g, f).mean(axis=(1, 3))


def magnify(a, n):
    return np.asarray(Image.fromarray(a.astype(np.float32), mode="F").resize((n, n), Image.BILINEAR), dtype=np.float64)


def circ_conv(src, ir_centered):
    """Circular convolution, IR centered on the grid (middle texel at the origin)."""
    h = np.fft.ifftshift(ir_centered)
    return np.real(np.fft.ifft2(np.fft.fft2(src) * np.fft.fft2(h)))


def module_wrap(src, ir):
    s, h = box_minify(src, G), box_minify(ir, G)
    return magnify(circ_conv(s, h / h.sum()), R)


def module_pad(src, ir):
    c = G // 2
    s, h = box_minify(src, c), box_minify(ir, c)
    S = np.zeros((G, G))
    H = np.zeros((G, G))
    o = G // 4
    S[o:o + c, o:o + c] = s
    H[o:o + c, o:o + c] = h / h.sum()
    out = circ_conv(S, H)[o:o + c, o:o + c]
    return magnify(out, R)


def crisp(src, ir):
    return circ_conv(src, ir / ir.sum())


def tile(img, scale):
    v = np.clip(img * scale, 0, 1) ** (1 / 2.2)
    return Image.fromarray((v * 255).astype(np.uint8)).resize((512, 512), Image.LANCZOS)


def main():
    src = make_source()
    sheets = []
    for kind in ("star", "ring", "disc"):
        ir = make_star(kind)
        w, p, c = module_wrap(src, ir), module_pad(src, ir), crisp(src, ir)
        scale = 1.0 / c.max()                         # one scale per row, so brightness is comparable
        print(f"[{kind}] IR texels at {R}: {int(ir.sum())}; source sum {src.sum():.0f}")
        print(f"   peak of output (source peak 1.0): crisp {c.max():.4f}, module wrap {w.max():.4f} "
              f"({w.max() / c.max():.2f} of crisp), pad {p.max():.4f}")
        a = (w / w.max()).ravel() - (w / w.max()).mean()
        b = (c / c.max()).ravel() - (c / c.max()).mean()
        print(f"   correlation module-wrap vs crisp: {float(a @ b / np.sqrt((a @ a) * (b @ b))):.3f}")
        left = slice(0, 70)
        print(f"   energy in the leftmost 70 columns (dot sits at x=1010): wrap {w[:, left].sum() / w.sum():.3f}, "
              f"pad {p[:, left].sum() / max(p.sum(), 1e-12):.3f}, crisp {c[:, left].sum() / c.sum():.3f}")
        row = [tile(src, 1.0), tile(ir, 1.0), tile(w, scale), tile(p, scale), tile(c, scale)]
        sheets.append(row)
        if kind == "star":                            # a 1:1 crop to judge the softness
            x0, y0 = 830 - 220, 720 - 220
            crops = [Image.fromarray((np.clip(a_[y0:y0 + 440, x0:x0 + 440] * scale, 0, 1) ** (1 / 2.2) * 255).astype(np.uint8))
                     for a_ in (w, c)]
            im = Image.new("L", (900, 440))
            im.paste(crops[0], (0, 0))
            im.paste(crops[1], (460, 0))
            im.save(os.path.join(OUT, "star_crop_module_vs_crisp.png"))
    width, height = 5 * 512, 3 * 512
    sheet = Image.new("L", (width, height))
    for j, row in enumerate(sheets):
        for i, t in enumerate(row):
            sheet.paste(t, (i * 512, j * 512))
    sheet.save(os.path.join(OUT, "convolve_sheet.png"))
    print("saved scratch/convolve_phase0/convolve_sheet.png (columns: source, IR, module Wrap, module Pad, crisp reference;"
          " rows: star, ring, disc) and star_crop_module_vs_crisp.png (module left, crisp right)")


if __name__ == "__main__":
    main()
