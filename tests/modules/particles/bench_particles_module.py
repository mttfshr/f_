"""
bench_particles_module.py -- tier 2 module bench for the BUILT f_particles (.specify/stable/f_particles/tasks.md T032): does the shipped patcher's state loop, seed load and
scatter put sand on the nodal lines of a Chladni field, and is the density aligned with the field or mirrored against it (T018)? Written 2026-11-29 (Claude,
offline); the first run is the one recorded in tasks.md. Uses the MODULE bench: Max with tests/bench/bench_module.maxpat open, every Vsynth performance patch closed.

Jobs (each ~330 frames, so the sand has time to move; `settings` are sent 200 ms after load, then the module's own reset at 400 ms seeds the particles):
  descend0    Push = Descend, respawn 0, the Chladni out3 field at gain 0.5 (note 60, built at the 640 x 640 render size: the field must be at the render size)
  descend5    the same with respawn 5 percent per frame (tier 1: the sand is far less sharp)
  silent      a black (unconnected-like) field: the layer must be exactly zero (spec D8)
Inputs and outputs: a matrix row j IS the pix's norm.y row (the T2.1 bench matched its mirror with no flips on matrix inputs, and the codebox bench reads a pix out with norm.y
smallest at row 0), so the field is uploaded as is and the layer read as is. The first run (tests/logs/20261129-200122-bench.log) wrongly flipped both, and found the
density vertically mirrored against the field (T018): the composite now reads the capture at 1 - v. The bench scores the layer against the nodal band under all four flip
combinations and reports which aligns; it must be the unflipped one.
The nodal band: texels where |T| / |grad T| <= 1.5 (a first-order distance to the zero set, the same units as tier 1; at the 640 grid this is 1.5 texels of 640).

Rows: layer non-black and not white; ratio of the mean layer inside the band to outside, for descend0 (large) and descend5 (smaller); the alignment table; silent is zero.
Run:  tests/bench.sh -q tests/modules/particles/bench_particles_module.py        (notes are in the log; -q hides them)
"""
GROUP = "regression"
ORDER = 186

import sys

import paths as _paths
import numpy as np

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "chladni"))
import caustic_runner as cr   # noqa: E402
import chladni_mirror as cm   # noqa: E402
from harness import check, note, run  # noqa: E402

F32 = np.float32
MODULE = "f_particles.maxpat"
N = 640                               # the module bench's render size (INPUT_SIZE in tests/contracts/bench_modules.py)
WARMUP = 330
SETTINGS = "push_mode 1, speed_pct 0.15, inertia 0.7, ease 0.1, gain 1, expo 0.7, mix_pct 100, size 0, hardness 1, thresh 0"


PHASE = 0.7        # ph0 of f_chladni: with 0 the figure is symmetric under a vertical flip and a mirrored density would be invisible


def chladni_total(note_=60.0, n=N, phase=PHASE):
    nx, ny, _, _ = cm.g.grid(n, n)
    z = np.minimum(cm.Z0 + (F32(note_) / F32(127.0)) * (cm.Z7 - cm.Z0), cm.Z7).astype(F32)
    return cm.modal_A(nx, ny, z, 1.0, 0.0, F32(phase)).astype(np.float64)


def field_texture(T, gain=0.5):
    """What the module should see: R = out3 (|T| * gain, clamped), A = 1 (row j = norm.y row j)."""
    tex = np.zeros((N, N, 4), F32)
    tex[..., 0], tex[..., 3] = np.clip(np.abs(T) * gain, 0.0, 1.0).astype(F32), 1
    return tex


def nodal_band(T, texels=1.5):
    gy, gx = np.gradient(T)
    mag = np.maximum(np.hypot(gx, gy), 1e-9)
    return (np.abs(T) / mag) <= texels


def annulus(n=N, lo=0.06, hi=0.38):
    y, x = np.mgrid[0:n, 0:n]
    r = np.hypot((x + 0.5) / n - 0.5, (y + 0.5) / n - 0.5)
    return (r > lo) & (r < hi)


def ratio(layer, band, region):
    inside, outside = layer[band & region], layer[~band & region]
    return float(inside.mean() / max(outside.mean(), 1e-6)), float(inside.mean()), float(outside.mean())


def alignment(layer_tex, band, region):
    """The in-band to out-of-band ratio of the layer (given in texture orientation) under none / flipud / fliplr / both flips."""
    out = {}
    for name, f in (("none", layer_tex), ("flipud", layer_tex[::-1]), ("fliplr", layer_tex[:, ::-1]), ("both", layer_tex[::-1, ::-1])):
        out[name] = ratio(f, band, region)[0]
    return out


def go(field_tex, settings=SETTINGS):
    cr.refresh_file_db()
    src = np.zeros((N, N, 4), F32)
    src[..., 3] = 1
    res, out = cr.run([src, field_tex], [], MODULE, n_out=2, settings=settings, warmup=WARMUP, settle=24)
    errs = [e for e in (res.get("errors") or []) if "getattr" not in e]
    assert not errs, f"max errors: {errs[:3]}"
    arrs = out.get("base")
    assert arrs and 2 in arrs, f"layer missing: {sorted(arrs) if arrs else None}"
    return arrs[1][..., 0].astype(np.float64), arrs[2][..., 0].astype(np.float64)       # composite R, layer R, as read (row j = norm.y row j)


_cache = {}


def descend(respawn):
    if respawn not in _cache:
        T = chladni_total()
        comp, layer = go(field_texture(T), SETTINGS + (f", respawn_pct {respawn}" if respawn else ""))
        _cache[respawn] = (T, comp, layer)
    return _cache[respawn]


def test_layer_is_drawn():
    T, comp, layer = descend(0)
    note("layer: min / mean / max", f"{layer.min():.3f} / {layer.mean():.4f} / {layer.max():.3f}")
    check("the layer is not black (max above 0.5)", float(layer.max() > 0.5), 1.0)
    check("the layer is not white (mean below 0.5)", float(layer.mean() < 0.5), 1.0)


def test_sand_is_on_the_nodal_lines():
    T, comp, layer = descend(0)
    band, region = nodal_band(T), annulus()
    r, inside, outside = ratio(layer, band, region)
    note("descend, respawn 0: mean layer in the nodal band / outside / ratio", f"{inside:.3f} / {outside:.4f} / {r:.1f}")
    check("in-band mean at least 5 times the out-of-band mean (at most 0.2 of the reciprocal)", 0.0 if r >= 5.0 else 1.0, 0.0)


def test_orientation_against_the_field():
    T, comp, layer = descend(0)
    al = alignment(layer, nodal_band(T), annulus())
    note("in-band / out-of-band ratio under none / flipud / fliplr / both", ", ".join(f"{k}: {v:.1f}" for k, v in al.items()))
    best = max(al, key=al.get)
    note("best alignment", best)
    check("the layer is aligned with the field as delivered (no extra flip): the unflipped ratio is the largest", 0.0 if best == "none" else 1.0, 0.0)


def test_respawn_blurs_the_sand():
    T0, _, l0 = descend(0)
    T5, _, l5 = descend(5)
    band, region = nodal_band(T0), annulus()
    r0, r5 = ratio(l0, band, region)[0], ratio(l5, band, region)[0]
    note("in-band / out-of-band ratio at respawn 0 and 5 percent", f"{r0:.1f} and {r5:.1f}")
    check("respawn 5 percent is less sharp than respawn 0 (ratio smaller)", 0.0 if r5 < r0 else 1.0, 0.0)


def test_black_field_is_silent():
    T = chladni_total()
    black = np.zeros((N, N, 4), F32)
    black[..., 3] = 1
    comp, layer = go(black)
    check("an unconnected-like (black) field leaves the density layer at zero (max)", float(layer.max()), 0.0)


def test_ascend_gathers_on_the_bright_lines():
    """Ascend (Push 2) with a SMOOTH brightness field that is brightest on the nodal lines (1 - clamp(|T| * 0.5), the inverse of f_chladni's third outlet): the sand climbs to the
    bright lines, the same place Descend puts it from the third outlet (Matt, 2026-11-29: "flowing toward the brighter areas"). The first run of this row (tests/logs/20261129-214405-bench.log)
    used f_chladni's FIRST outlet (1 - clamp(sqrt(|T|) * 10)): that field is black almost everywhere (clamped), so it has no gradient there and the particles did not move (ratio 0.7);
    a flat field cannot attract."""
    T = chladni_total()
    luma = np.zeros((N, N, 4), F32)
    luma[..., 0], luma[..., 3] = (1.0 - np.clip(np.abs(T) * 0.5, 0.0, 1.0)).astype(F32), 1
    comp, layer = go(luma, SETTINGS.replace("push_mode 1", "push_mode 2"))
    band, region = nodal_band(T), annulus()
    r, inside, outside = ratio(layer, band, region)
    note("ascend on the bright-line luma: mean layer in the nodal band / outside / ratio", f"{inside:.3f} / {outside:.4f} / {r:.1f}")
    check("in-band mean at least 5 times the out-of-band mean (at most 0.2 of the reciprocal)", 0.0 if r >= 5.0 else 1.0, 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
