"""
bench_singularities.py -- f_singularities Phase 1 (tasks.md T023): every stage codebox under src/f_singularities/ run on the GPU through
the codebox bench and diffed against the NumPy mirror in singularities_mirror.py, then the three stages host-sequenced end
to end, then the Params checked at non-default values.

WRITTEN OFFLINE 2026-11-28 (Claude); NOT YET RUN. Tolerances are STARTING VALUES with their mechanism named; calibrate at
the first run and record the measured numbers here and in tasks.md.

Stage jobs (one pass per job, outputs chained from Python):
    detect  in1 = the field (R, G = 0.5 + 0.5 * (x, y)); Params width, height (the frame size: a live pix cannot read dim)
    hdist   in1 = the detector's marks; Params size, width, height
    shade   in1 = the hdist texture; Params size, soft, charge, bypass_gate, width, height; two outlets

Exactness: the detector and hdist produce 0/1 marks and small integers held in float32 from exact reads, so GPU and
mirror must agree on every texel (0 mismatches; the spike's scratch detector did on 16 inputs). The shade stage
takes a square root and a smoothstep: 1e-5 (arithmetic on float32 against float64; bench-test-authoring 7).

Sign convention: plus is a +1/2 defect on f_nematic (loop order first = 1). The spike's scratch codebox walked the opposite
order; the flip is confirmed here by GPU == mirror on a field whose marks are all of one sign at known places.

Needs Max with tests/bench/bench.maxpat open. Matt's go, one named test, -q; announce first (bench steals focus).
Run:  tests/bench.sh -q tests/modules/singularities/bench_singularities.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 58

import importlib.util
import sys

import paths as _paths
import numpy as np

import benchclient as bc
import singularities_mirror as dm
from singularities_mirror import F32
from harness import check, note, run

SRC = _paths.REPO / "src" / "f_singularities"
FILES = {"detect": "codebox_detect.gen", "hdist": "codebox_hdist.gen", "shade": "codebox_shade.gen"}
TOL_SHADE = 1e-5          # sqrt and smoothstep, float32 on the GPU against a float64 mirror


def code(stage):
    return (SRC / FILES[stage]).read_text()


def pinned(stage, w, h, **deltas):
    """Every Param the stage declares, from one base dict plus the case's deltas (bench-test-authoring rule 2)."""
    base = {"detect": {"width": w, "height": h},
            "hdist": {"size": 1.0, "width": w, "height": h},
            "shade": {"size": 1.0, "soft": 0.5, "charge": 0.0, "bypass_gate": 0.0, "width": w, "height": h}}[stage]
    base = dict(base)
    base.update(deltas)
    return base


def gpu(stage, tex, all_outputs=False, **deltas):
    h, w = tex.shape[:2]
    out, r = bc.run_pass(code(stage), [tex], dim=(w, h), params=pinned(stage, w, h, **deltas),
                         all_outputs=all_outputs, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def noise(h, w, seed, amp=0.5):
    r = np.random.default_rng(seed)
    return dm.encode_xy(amp * r.standard_normal((h, w)), amp * r.standard_normal((h, w)))


def pair(n=256, c1=63.5, c2=191.5):
    y, x = np.mgrid[0:n, 0:n].astype(float)
    a = ((x - c1) + 1j * (y - c1)) * np.conj((x - c2) + 1j * (y - c2))
    a = a / np.abs(a).max()
    return dm.encode_xy(a.real, a.imag)


def cgl_field(n=128, steps=300):
    spec = importlib.util.spec_from_file_location("cglspike", _paths.REPO / "ideas" / "f_cgl_spike.py")
    sp = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(sp)
    r = np.random.default_rng(1)
    A = 0.5 * (r.standard_normal((n, n)) + 1j * r.standard_normal((n, n)))
    step = sp.make_stepper(2.0, -1.0, 0.1, n, 50.0)
    for _ in range(steps):
        A = step(A)
    g = np.exp(0.05)
    return dm.encode_xy(np.clip(A.real * g, -1, 1), np.clip(A.imag * g, -1, 1))


def fields():
    return {"noise 256": noise(256, 256, 1), "vortex pair": pair(), "f_cgl run": cgl_field(),
            "uniform": dm.encode_xy(np.full((64, 64), 0.7), np.full((64, 64), -0.4)),
            "neutral": np.dstack([np.full((64, 64), 0.5, F32)] * 2 + [np.full((64, 64), 0.5, F32), np.ones((64, 64), F32)])}


def test_detect_matches_mirror_texel_for_texel():
    for label, tex in fields().items():
        out = gpu("detect", tex)
        p, m = dm.detect(tex)
        bad = int(((out[..., 0] > 0.5) != p).sum() + ((out[..., 1] > 0.5) != m).sum())
        note(f"{label}: GPU +{int((out[..., 0] > 0.5).sum())} -{int((out[..., 1] > 0.5).sum())}, mirror +{int(p.sum())} -{int(m.sum())}", "")
        check(f"detect {label}: mismatching texels", bad, 0)
        check(f"detect {label}: B is 0 and A is 1", float(np.abs(out[..., 2]).max() + np.abs(out[..., 3] - 1).max()), 0)


def test_detect_sign_convention_and_non_square_frame():
    """The vortex pair puts its plus mark at (63, 63): the flipped loop order, on the GPU. And a 144 x 256 frame, so
    width and height are not swapped anywhere."""
    out = gpu("detect", pair())
    check("pair: plus mark at plaquette (63, 63)", float(out[63, 63, 0] < 0.5), 0)
    check("pair: minus mark at plaquette (191, 191)", float(out[191, 191, 1] < 0.5), 0)
    tex = noise(144, 256, 4)
    out = gpu("detect", tex)
    p, m = dm.detect(tex)
    check("144 x 256 frame: mismatching texels", int(((out[..., 0] > 0.5) != p).sum() + ((out[..., 1] > 0.5) != m).sum()), 0)


def test_hdist_matches_mirror():
    for size in (0.0, 1.0, 2.0, 3.0):
        for label, tex in (("noise 128", noise(128, 128, 2)), ("f_cgl run", cgl_field())):
            h = tex.shape[0]
            p, m = dm.detect(tex)
            marks = np.dstack([p, m, np.zeros_like(p), np.ones_like(p)]).astype(F32)
            radius = int(np.ceil(dm.size_texels(h, size)))
            out = gpu("hdist", marks, size=size)
            ep, em = dm.hdist(p, radius), dm.hdist(m, radius)
            err = max(float(np.abs(out[..., 0] - ep).max()), float(np.abs(out[..., 1] - em).max()))
            check(f"hdist {label} size {size}% (radius {radius}): worst error", err, 0)


def test_shade_matches_mirror_and_outlets():
    tex = cgl_field()
    h = tex.shape[0]
    p, m = dm.detect(tex)
    for size, soft, charge in ((1.0, 0.5, 0), (2.0, 0.0, 0), (1.5, 1.0, 1), (1.5, 0.3, 2)):
        radius = int(np.ceil(dm.size_texels(h, size)))
        hd = np.dstack([dm.hdist(p, radius), dm.hdist(m, radius), np.zeros(p.shape), np.ones(p.shape)]).astype(F32)
        outs = gpu("shade", hd, all_outputs=True, size=size, soft=soft, charge=float(charge))
        e0, e1 = dm.chain(tex, size_pct=size, soft=soft, charge=charge)
        check(f"shade size {size} soft {soft} charge {charge}: marks outlet", float(np.abs(outs[0] - e0).max()), TOL_SHADE)
        check(f"shade size {size} soft {soft} charge {charge}: signed outlet", float(np.abs(outs[1] - e1).max()), TOL_SHADE)


def test_whole_chain_end_to_end_and_bypass():
    tex = cgl_field()
    h, w = tex.shape[:2]
    size, soft = 1.5, 0.5
    marks = gpu("detect", tex)
    hd = gpu("hdist", marks, size=size)
    outs = gpu("shade", hd, all_outputs=True, size=size, soft=soft)
    e0, e1 = dm.chain(tex, size_pct=size, soft=soft)
    check("end to end: marks outlet", float(np.abs(outs[0] - e0).max()), TOL_SHADE)
    check("end to end: signed outlet", float(np.abs(outs[1] - e1).max()), TOL_SHADE)
    byp = gpu("shade", hd, all_outputs=True, size=size, soft=soft, bypass_gate=1.0)
    neutral = np.broadcast_to(np.array([0, 0, 0, 1], F32), e0.shape)
    check("bypass_gate = 1: marks outlet is (0, 0, 0, 1)", float(np.abs(byp[0] - neutral).max()), 0)
    check("bypass_gate = 1: signed outlet is (0, 0, 0, 1)", float(np.abs(byp[1] - neutral).max()), 0)


def test_params_reach_the_stages():
    """A Param that ignores its messages leaves the default in place (a generic name can do this silently): each of
    size, soft and charge, set to a non-default value, must change the output the way the mirror says."""
    tex = cgl_field()
    p, m = dm.detect(tex)
    h = tex.shape[0]

    def shade(size, soft, charge):
        radius = int(np.ceil(dm.size_texels(h, size)))
        hd = np.dstack([dm.hdist(p, radius), dm.hdist(m, radius), np.zeros(p.shape), np.ones(p.shape)]).astype(F32)
        return gpu("shade", hd, all_outputs=True, size=size, soft=soft, charge=float(charge))
    base = shade(1.5, 0.5, 0)
    for label, other, args in (("size", shade(2.5, 0.5, 0), (2.5, 0.5, 0)), ("soft", shade(1.5, 0.0, 0), (1.5, 0.0, 0)),
                               ("charge Plus", shade(1.5, 0.5, 1), (1.5, 0.5, 1)), ("charge Minus", shade(1.5, 0.5, 2), (1.5, 0.5, 2))):
        moved = float(np.abs(other[1] - base[1]).max())
        e0, e1 = dm.chain(tex, size_pct=args[0], soft=args[1], charge=args[2])
        note(f"{label}: output moved by", f"{moved:.3f}")
        check(f"{label}: the output changed (not stuck at the default)", float(moved < 0.05), 0)
        check(f"{label}: and matches the mirror", float(np.abs(other[1] - e1).max()), TOL_SHADE)


def test_spread_at_the_cap():
    """The Param-bounded loops at their longest: a 512-high frame at size 3% needs radius 16 (the cap), and size 10% asks for
    more than the cap; both must equal the mirror (which truncates at R_MAX), hdist and the whole chain."""
    tex = noise(512, 512, 6)
    h = tex.shape[0]
    p, m = dm.detect(tex)
    marks = np.dstack([p, m, np.zeros_like(p), np.ones_like(p)]).astype(F32)
    for size in (3.0, 10.0):
        radius = int(np.ceil(dm.size_texels(h, size)))
        note(f"size {size}% on {h} rows: radius", radius)
        hd = gpu("hdist", marks, size=size)
        check(f"hdist size {size}% (radius {radius}): worst error",
              max(float(np.abs(hd[..., 0] - dm.hdist(p, radius)).max()), float(np.abs(hd[..., 1] - dm.hdist(m, radius)).max())), 0)
        outs = gpu("shade", hd, all_outputs=True, size=size, soft=0.5)
        e0, e1 = dm.chain(tex, size_pct=size, soft=0.5)
        check(f"shade size {size}%: marks outlet", float(np.abs(outs[0] - e0).max()), TOL_SHADE)
        check(f"shade size {size}%: signed outlet", float(np.abs(outs[1] - e1).max()), TOL_SHADE)


if __name__ == "__main__":
    sys.exit(run(globals()))
