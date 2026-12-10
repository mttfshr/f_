"""T031: output level of the module's swap on the real pair (NASA portrait, gravel), to set the `gain` default.
Offline, no Max. Run: uv run --no-project --with numpy --with pillow python3 tests/modules/phasemag/spike/gain_default.py
Inputs are the gitignored S1 files in scratch/cross_synthesis_s1/inputs/ (same crops as the S1 script)."""
import os, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
from phasemag_mirror import module  # noqa: E402

N = 256
IN = os.path.join(HERE, "..", "..", "..", "..", "scratch", "cross_synthesis_s1", "inputs")


def load(path, top):
    im = Image.open(path).convert("L")
    w, h = im.size
    s = min(w, h)
    x0, y0 = (w - s) // 2, int((h - s) * top)
    im = im.crop((x0, y0, x0 + s, y0 + s)).resize((N, N), Image.LANCZOS)
    return (np.asarray(im, np.float64) / 255.0).astype(np.float32)


nasa = load(os.path.join(IN, "nasa", "collins.jpg"), 0.04)
gravel = load(os.path.join(IN, "gravel", "gravel.jpg"), 0.5)
print("A gravel (magnitude), B portrait (phase); signed result x before gain and range")
for win in (False, True):
    for rng in ("midgray", "keepmean"):
        x = module(gravel, nasa, window=win, out_range=rng, raw=True)
        print(f"window={'Hann' if win else 'Off '} {rng:8s} mean {x.mean():+.4f} std {x.std():.4f} min {x.min():+.3f} max {x.max():+.3f}")
        base = 0.5 if rng == "midgray" else 0.0
        for g in (1, 2, 3, 4, 6, 8):
            y = base + g * x
            print(f"    gain {g}: inside 0..1 {100*((y>=0)&(y<=1)).mean():5.1f}%")
os.makedirs(os.path.join(IN, "..", "phasemag_t031"), exist_ok=True)
for win in (False, True):
    for g in (1, 2, 4):
        y = module(gravel, nasa, window=win, out_range="midgray", gain=g)
        Image.fromarray((y * 255).astype(np.uint8)).save(os.path.join(IN, "..", "phasemag_t031", f"midgray_{'hann' if win else 'off'}_g{g}.png"))
