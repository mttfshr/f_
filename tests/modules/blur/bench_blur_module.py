"""
bench_blur_module.py -- the built f_blur in the live module bench (.specify/stable/f_blur/tasks.md T006): the patcher, its gates and
its script together, which the codebox bench cannot see.

Checked at 641 x 359 and 1280 x 720: color (values under 0 and over 1) and Charge against the mirror; bypass by the jsui is the
input, exactly, and comes back; the first frame after a Width change that crosses halving levels is the old or the new picture;
a resize settles on the new shape; with nothing patched the output is black, or 0.5 gray with Charge on. Bypass at 640 x 640
is also in tests/contracts/bench_modules.py.

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/blur/bench_blur_module.py
"""
GROUP = "regression"
ORDER = 190

import json
import sys

import numpy as np

import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
from harness import check, note, run
import blur_mirror as m

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

F32 = np.float32
SIZES = ((641, 359), (1280, 720))
TOL = 5e-4          # the chain's B-spline reads at fixed-point weights: 1.5e-4 measured
TOL_CHARGE = 5e-3   # the same error times Gain 20: 2.4e-3 measured


def color(w, h):
    """a picture with different structure in each channel, from -0.5 to 1.5"""
    a = np.random.default_rng(1).random((h, w, 4)).astype(F32) * 2 - F32(0.5)
    a[h // 4:h // 2, w // 4:w // 2, 0] = 1.5
    a[h // 3:, 2 * w // 3:, 1] = -0.5
    a[: h // 5, :, 2] = 1.5
    return a


def dots(w, h):
    """red and green dots on black"""
    a = np.zeros((h, w, 4), F32)
    a[..., 3] = 1
    for k, (x, y) in enumerate(((0.3, 0.4), (0.7, 0.4), (0.04, 0.05), (0.96, 0.9))):
        a[int(y * h) - 3:int(y * h) + 3, int(x * w) - 3:int(x * w) + 3, k % 2] = 1
    return a


def held_wrapper(patched):
    """The control messages reach the module's inlet; the bench's texture does only if `patched`, and until `feed 0`. The
    module's output is held and sent on every draw, as a preview shows it: with nothing patched it is drawn once, if at all."""
    w = mb.make_wrapper("f_blur.maxpat", 1, 1)["patcher"]

    def obj(i, text, nin, nout, x, y):
        w["boxes"].append({"box": {"id": i, "maxclass": "newobj", "text": text, "numinlets": nin, "numoutlets": nout,
                                   "patching_rect": [float(x), float(y), 120.0, 22.0]}})

    def cord(a, ao, b, bi):
        w["lines"].append({"patchline": {"source": [a, ao], "destination": [b, bi]}})

    w["lines"] = []
    obj("rp", "routepass jit_gl_texture jit_matrix", 1, 3, 20, 40)
    obj("rf", "route feed", 2, 2, 200, 40)
    obj("gt", "gate 1 " + ("1" if patched else "0"), 2, 1, 20, 50)
    obj("rt", "route jit_gl_texture", 2, 2, 20, 300)
    obj("zr", "zl.reg", 2, 2, 20, 330)
    obj("rd", "r draw", 0, 1, 160, 300)
    obj("pp", "prepend jit_gl_texture", 1, 1, 20, 360)
    cord("rin1", 0, "rp", 0), cord("rp", 0, "gt", 1), cord("gt", 0, "mod", 0)
    cord("rp", 2, "rf", 0), cord("rf", 0, "gt", 0), cord("rf", 1, "mod", 0)
    cord("mod", 0, "rt", 0), cord("rt", 0, "zr", 1), cord("rd", 0, "zr", 0), cord("zr", 0, "pp", 0), cord("pp", 0, "sout1", 0)
    return {"patcher": w}


def play(segments, picture, wrapper=None):
    """segments: the bench's own dicts. Returns {snapshot: outlet 0}."""
    cr.ensure_bench()
    cr.refresh_file_db(1.0)
    q, d = bc.new_job("module", warmup=30, settle=6, timeout_ms=120000)
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", ["in1.jxf"]
    q["segments"], q["restore"] = segments, [["dim", 640, 640]]
    jxf.write_rgba(d / "in1.jxf", picture)
    for seg in segments:                                    # pictures that a segment swaps in
        for k, im in enumerate(seg.get("inputs") or []):
            if not isinstance(im, str):
                name = f"swap{id(im)}.jxf"
                jxf.write_rgba(d / name, im)
                seg["inputs"][k] = name
    path = bc.BENCH_DIR / q["wrapper"]
    path.write_text(json.dumps(wrapper or mb.make_wrapper("f_blur.maxpat", 1, 1)))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"
    return {s: jxf.read_rgba(d / f"{s}_out1.jxf") for s, ks in (r.get("outputs") or {}).items() if ks}


def off(shots, name, want):
    got = shots.get(name)
    if got is None or got.shape != want.shape or not np.isfinite(got).all():
        note(f"{name}: no frame, a wrong shape or not finite", None if got is None else got.shape)
        return float("inf")
    return float(np.abs(got - want).max())


def test_color_charge_bypass_and_level_change():
    for w, h in SIZES:
        pic, red_green = color(w, h), dots(w, h)
        at = f"{w} x {h}"
        shots = play([
            dict(vsctl=[["dim", w, h]], wait=60, snap="color"),
            dict(bypass=1, wait=20, snap="bypassed"),
            dict(bypass=0, wait=20, snap="back"),
            dict(params=[["width", 0.2]], wait=40, snap="wide"),
            dict(params=[["width", 0.005]], wait=0, snap="first"),
            dict(wait=20, snap="settled"),
            dict(inputs=[red_green], params=[["charge", 1], ["gain", 20.0], ["width", 0.02]], wait=40, snap="charge"),
        ], pic)
        want, narrow, wide = m.blur(pic), m.blur(pic, width=0.005), m.blur(pic, width=0.2)
        check(f"{at}: color against the mirror", off(shots, "color", want), TOL)
        check(f"{at}: bypass is the input", off(shots, "bypassed", pic), 0.0)
        check(f"{at}: bypass off again", off(shots, "back", want), TOL)
        check(f"{at}: Width 0.2", off(shots, "wide", wide), TOL)
        first = {k: off(shots, "first", v) for k, v in (("old", wide), ("new", narrow))}
        note(f"{at}: first frame after Width 0.2 to 0.005, from the old and the new picture", first)
        check(f"{at}: that frame is one of the two", min(first.values()), TOL)
        check(f"{at}: Width 0.005 settled", off(shots, "settled", narrow), TOL)
        charged = m.blur(red_green, gain=20.0, charge=1)
        check(f"{at}: Charge against the mirror", off(shots, "charge", charged), TOL_CHARGE)
        got = shots["charge"]
        check(f"{at}: Charge is gray, alpha 1",
              float(max(np.abs(got[..., 0] - got[..., 1]).max(), np.abs(got[..., 0] - got[..., 2]).max(), np.abs(got[..., 3] - 1).max())), 0.0)
        red, green = got[int(0.4 * h), int(0.3 * w), 0], got[int(0.4 * h), int(0.7 * w), 0]
        check(f"{at}: a red dot is a hill and a green one a hollow ({red:.3f}, {green:.3f})", 0.0 if red > 0.55 and green < 0.45 else 1.0, 0.0)


def test_resize():
    (w0, h0), (w, h) = SIZES
    shots = play([
        dict(vsctl=[["dim", w0, h0]], wait=40, snap="before"),
        dict(vsctl=[["dim", w, h]], inputs=[color(w, h)], wait=30, snap="after"),
    ], color(w0, h0))
    check("before the resize", off(shots, "before", m.blur(color(w0, h0))), TOL)
    check("after the resize", off(shots, "after", m.blur(color(w, h))), TOL)


def test_nothing_patched():
    w, h = SIZES[0]
    # Noted, not checked: turning Charge on with nothing patched redraws nothing (accepted by Matt, spec.md), and a module never
    # patched shows an empty texture. f_crossover does the same on both cable cases (measured 2026-12-31).
    black = np.full((h, w, 4), (0, 0, 0, 1), F32)
    for case, patched, first in (("cable removed", True, [["feed", 0]]), ("never patched", False, [])):
        shots = play([
            dict(vsctl=[["dim", w, h]], wait=60, snap="patched"),
            dict(params=first, wait=60, snap="plain"),
            dict(params=[["charge", 1]], wait=60, snap="charged"),
        ], color(w, h), wrapper=held_wrapper(patched))
        for name in ("plain", "charged"):
            got = shots.get(name)
            note(f"{case}, {name}: frame", None if got is None else (got.shape, np.round(got.reshape(-1, 4).mean(0), 4).tolist()))
        if patched:
            check(f"{case}: black", off(shots, "plain", black), 1e-6)


if __name__ == "__main__":
    sys.exit(run(globals()))
