"""
bench_tf_hatch.py -- Tier 2 verification for f_tf_hatch v2 (streamline renderer): the real stage
codeboxes (src/f_tf_hatch/codebox_*.gen) run on the GPU through the Max test bench and are diffed
against the NumPy mirror (tests/modules/tf_hatch/tf_hatch_mirror.py), one stage per job. Plan Block 2.

  E1  decode + presence   exact (arithmetic + one atan2)
  E2  strokes as shapes   seed hashes can round differently at cell edges, so the check is the FRACTION of pixels
                          that differ, not a max error
  E3  style + encode      exact, both outlets, bypass
  cost  per stage at 1080p; gate = whole module <= 5 ms (spec "Cost gate")

Param names that differ from the spec's table because GenExpr reserves them: `reach` (spec: length),
`line_hard` (spec: line).

Needs Max with tests/bench/bench.maxpat open (bench.sh asks the owner before any run).
Run:  tests/bench.sh -q tests/modules/tf_hatch/bench_tf_hatch.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 160

import paths as _paths  # noqa: F401
import sys
from pathlib import Path

import numpy as np

import benchclient as bc
from harness import check, note, run
import tf_hatch_mirror as m

REPO = _paths.REPO
SRC = REPO / "src" / "f_tf_hatch"
F32 = np.float32
CHAIN = 8   # the bench has 8 slots (benchclient.measure clamps to it)


def code(name):
    return (SRC / f"codebox_stage_{name}.gen").read_text()


def rand_tensor_tex(h, w, seed=0, strength=100.0):
    """A random OUTLET-0-FORMAT tensor texture (B channel unclamped float32)."""
    rng = np.random.default_rng(seed)
    tex = np.zeros((h, w, 4), F32)
    jxx = np.abs(rng.normal(0, 0.003, (h, w)))
    jyy = np.abs(rng.normal(0, 0.003, (h, w)))
    jxy = rng.normal(0, 0.002, (h, w))
    tex[..., 0] = (jxx * strength).astype(F32)
    tex[..., 1] = (jxy * strength * F32(0.5) + F32(0.5)).astype(F32)
    tex[..., 2] = (jyy * strength).astype(F32)
    tex[..., 3] = F32(1.0)
    return tex


def field_tex(h, w, along_deg, coh, tr=0.01, strength=100.0):
    """Outlet-0-format tensor texture: constant ALONG axis, coherence `coh`."""
    a = np.deg2rad(along_deg)
    gx, gy = np.cos(a + np.pi / 2), np.sin(a + np.pi / 2)
    tex = np.zeros((h, w, 4), F32)
    tex[..., 0] = tr * ((1 - coh) / 2 + coh * gx * gx) * strength
    tex[..., 1] = tr * (coh * gx * gy) * strength * 0.5 + 0.5
    tex[..., 2] = tr * ((1 - coh) / 2 + coh * gy * gy) * strength
    tex[..., 3] = 1.0
    return tex


def ok(r):
    check("status ok", 0 if r["status"] == "ok" else 1, 0)


# The shipped E2 param map, on both sides. PINNED in every job (the bench keeps a Param's last value).
E2_BASE = {"reach": 0.5, "grain": 0.72, "density": 0.7}


def e2p(aux, **kw):
    """E2 params for this aux: Width / Height must equal the render size (live `dim` is unusable)."""
    p = dict(E2_BASE, width=float(aux.shape[1]), height=float(aux.shape[0]), src_stroke=0.0, coh_floor=0.0, lines_on=0.0)
    p.update(kw)
    return p


# E2's second inlet is the brush. Unconnected, the live module sees a black texture and src_stroke 0.
NOTEX = np.zeros((4, 4, 4), F32)


def noise_tex(h, w, seed):
    """RGBA brush, R=G=B=luma, uniform white noise."""
    t = np.zeros((h, w, 4), F32)
    t[..., 0] = t[..., 1] = t[..., 2] = np.random.default_rng(seed).random((h, w)).astype(F32)
    t[..., 3] = 1.0
    return t


E3_BASE = {"contrast": 0.5, "line_hard": 0.0, "bypass_gate": 0.0}
E1_BASE = {"angle_offset": 0.0, "structure_floor": 0.0}


# ------------------------------------------------------------- stage E1

def test_stage_e1_matches():
    tex = rand_tensor_tex(64, 64, seed=1)
    out, r = bc.run_pass(code("e1"), [tex], params=dict(E1_BASE))
    ok(r)
    ref = m.stage_e1(tex, 0.0, 0.0, "unsigned_nearest")
    check("E1 axis pair", float(np.abs(out[..., :2] - ref[..., :2]).max()), 1e-4)
    check("E1 coherence", float(np.abs(out[..., 2] - ref[..., 2]).max()), 1e-4)
    check("E1 presence", float(np.abs(out[..., 3] - ref[..., 3]).max()), 1e-5)
    # an exactly-zero tensor: axis unset, coherence 0, presence 0 (no atan2(0,0) artifact)
    zero = np.zeros((8, 8, 4), F32)
    outz, r = bc.run_pass(code("e1"), [zero], params=dict(E1_BASE))
    ok(r)
    check("E1 zero tensor: all four channels 0", float(np.abs(outz).max()), 1e-6)


def test_stage_e1_floor_and_offset():
    tex = rand_tensor_tex(64, 64, seed=7)
    for fl in (0.1, 0.5, 0.9):
        params = dict(E1_BASE, structure_floor=fl)
        out, r = bc.run_pass(code("e1"), [tex], params=params)
        ok(r)
        ref = m.stage_e1(tex, 0.0, fl, "unsigned_nearest")
        note(f"floor {fl}: mean presence (GPU)", float(out[..., 3].mean()))
        check(f"E1 floor {fl} presence", float(np.abs(out[..., 3] - ref[..., 3]).max()), 1e-4)
        check(f"E1 floor {fl} axis unaffected", float(np.abs(out[..., :2] - ref[..., :2]).max()), 1e-4)
    for off in (1.0, -1.0):
        params = dict(E1_BASE, angle_offset=off)
        out, r = bc.run_pass(code("e1"), [tex], params=params)
        ok(r)
        ref = m.stage_e1(tex, off, 0.0, "unsigned_nearest")
        check(f"E1 offset {off} axis pair", float(np.abs(out[..., :2] - ref[..., :2]).max()), 1e-4)


# ------------------------------------------------------------- stage E2

def check_e2(label, aux, brush=None, **kw):
    params = e2p(aux, **kw)
    if brush is not None:
        params["src_stroke"] = 1.0
    out, r = bc.run_pass(code("e2"), [aux, brush if brush is not None else NOTEX], params=params)
    ok(r)
    ref = m.stage_e2(aux, params["reach"], params["grain"], params["density"], brush, params["coh_floor"])
    for ch, name in ((0, "ink"), (2, "coverage")):
        frac = float((np.abs(out[..., ch] - ref[..., ch]) > 0.05).mean())
        note(f"{label} {name}: fraction differing > 0.05 / mean GPU, mirror",
             (frac, float(out[..., ch].mean()), float(ref[..., ch].mean())))
        check(f"E2 {label} {name}: <= 3% of pixels differ", 0.0 if frac <= 0.03 else frac, 0.0)
    check(f"E2 {label}: presence channel", float(np.abs(out[..., 1] - ref[..., 1]).max()), 1e-4)


def test_stage_e2_matches_along_several_axes():
    for along in (20.0, 100.0, 170.0):
        check_e2(f"along {along}", m.stage_e1(field_tex(64, 64, along, 1.0), aux_mode="unsigned_nearest"))


def test_stage_e2_matches_at_partial_coherence_and_floor():
    check_e2("coherence 0.3", m.stage_e1(field_tex(64, 64, 30.0, 0.3), aux_mode="unsigned_nearest"))
    check_e2("coh floor in the ramp", m.stage_e1(field_tex(64, 64, 20.0, 0.4), aux_mode="unsigned_nearest"),
             coh_floor=0.5)


def test_stage_e2_long_thin_dense():
    check_e2("long thin dense", m.stage_e1(field_tex(128, 128, 60.0, 1.0), aux_mode="unsigned_nearest"),
             reach=1.0, grain=0.5, density=1.0)


def test_stage_e2_brush_matches():
    check_e2("brush", m.stage_e1(field_tex(64, 64, 25.0, 1.0), aux_mode="unsigned_nearest"), brush=noise_tex(16, 24, 3),
             grain=0.9)


def test_stage_e2_unset_and_lines():
    zero_aux = np.zeros((16, 16, 4), F32)
    outz, r = bc.run_pass(code("e2"), [zero_aux, NOTEX], params=e2p(zero_aux))
    ok(r)
    check("E2 unset axis: finite", 0.0 if bool(np.isfinite(outz).all()) else 1.0, 0.0)
    check("E2 unset axis: presence 0", float(np.abs(outz[..., 1]).max()), 1e-6)
    aux = m.stage_e1(field_tex(32, 32, 0.0, 1.0), aux_mode="unsigned_nearest")
    out, r = bc.run_pass(code("e2"), [aux, NOTEX], params=e2p(aux, lines_on=1.0))
    ok(r)
    check("E2 in Lines style: nothing", float(np.abs(out[..., :3]).max()), 1e-6)


# ------------------------------------------------------------- stage E3

def test_stage_e3_matches_both_outlets():
    tex = rand_tensor_tex(64, 64, seed=4)
    aux = m.stage_e1(tex, 0.0, 0.1, "unsigned_nearest")
    aux2 = m.stage_e2(aux, 0.5, 0.72, 0.7)
    for contrast, line in ((0.5, 0.0), (1.0, 1.0), (0.2, 0.5)):
        params = dict(E3_BASE, contrast=contrast, line_hard=line)
        outs, r = bc.run_pass(code("e3"), [aux2], params=params, all_outputs=True)
        ok(r)
        ref0, ref1 = m.stage_e3(aux2, contrast, line)
        check(f"E3 contrast {contrast} line {line}: outlet 0", float(np.abs(outs[0][..., :3] - ref0[..., :3]).max()), 1e-4)
        check(f"E3 contrast {contrast} line {line}: outlet 1", float(np.abs(outs[1][..., :3] - ref1[..., :3]).max()), 1e-4)
        check(f"E3 contrast {contrast} line {line}: alpha 1", float(np.abs(outs[0][..., 3] - 1.0).max()), 1e-6)
    # presence gates: zero-presence aux2 renders nothing
    auxz = aux2.copy()
    auxz[..., 1] = 0.0
    outz, r = bc.run_pass(code("e3"), [auxz], params=dict(E3_BASE), all_outputs=True)
    ok(r)
    check("E3 presence 0 renders black", float(np.abs(outz[0][..., :3]).max()), 1e-6)
    # bypass: both outlets black, A = 1
    outb, r = bc.run_pass(code("e3"), [aux2], params=dict(E3_BASE, bypass_gate=1.0), all_outputs=True)
    ok(r)
    check("E3 bypass outlet 0 black", float(np.abs(outb[0][..., :3]).max()), 1e-6)
    check("E3 bypass outlet 1 black", float(np.abs(outb[1][..., :3]).max()), 1e-6)
    check("E3 bypass alpha 1", float(np.abs(outb[0][..., 3] - 1.0).max()), 1e-6)


# ------------------------------------------------------------- cost

def _rgba_noise(h, w, seed):
    t = np.random.default_rng(seed).random((h, w, 4)).astype(F32)
    t[..., 3] = 1.0
    return t


def test_stage_prefilter_matches_the_mirror():
    """The texture pre-stage (codebox_stage_pre_h / _pre_v) vs the mirror's prefilter_h / prefilter_v, each pass on its
    own and the pair: 16:9 and 1:1 sizes the factor divides (taps sit at texel centres: exact), and a size it does not
    divide (taps land anywhere in a texel: a rare nearest() tie may flip, so a pixel-fraction criterion)."""
    for h, w, exact in ((144, 256, True), (128, 128, True), (150, 250, False)):
        src = _rgba_noise(h, w, 5)
        ow, oh = m.prefilter_size(w, h)
        out_h, r = bc.run_pass(code("pre_h"), [src], dim=(ow, h), params={"ow": float(ow)})
        ok(r)
        ref_h = m.prefilter_h(src, ow)
        out_v, r = bc.run_pass(code("pre_v"), [out_h], dim=(ow, oh), params={"oh": float(oh)})
        ok(r)
        ref = m.prefilter_v(ref_h, oh)
        both = m.stage_prefilter(src, ow, oh)
        check(f"{w}x{h}: the mirror's two passes compose to stage_prefilter", float(np.abs(ref - both).max()), 0.0)
        err_h, err_v = float(np.abs(out_h - ref_h).max()), float(np.abs(out_v - ref).max())
        note(f"prefilter {w}x{h} -> {ow}x{oh}: max err (H pass, H then V)", (err_h, err_v))
        if exact:
            check(f"{w}x{h}: H pass matches the mirror", err_h, 1e-5)
            check(f"{w}x{h}: H then V matches the mirror", err_v, 1e-5)
        else:
            frac = float((np.abs(out_v - ref) > 0.02).mean())
            check(f"{w}x{h} (not divisible): <= 1% of pixels differ", 0.0 if frac <= 0.01 else frac, 0.0)
            check(f"{w}x{h} (not divisible): mean within 1e-3", abs(float(out_v.mean()) - float(ref.mean())), 1e-3)


def test_cost_per_stage_1080p():
    """Per-stage ms/pass at 1080p (M3 Max); the module gate is the SUM <= 5 ms, with and without a brush (the brush
    is read after the pre-stage, render / 4). The bench floor is ~0.8 ms/pass, so E1 and E3 read as upper bounds."""
    tex = rand_tensor_tex(1080, 1920, seed=6)
    aux = m.stage_e1(tex, 0.0, 0.1, "unsigned_nearest")
    aux2 = np.zeros_like(aux)
    aux2[..., 0] = aux2[..., 2] = np.random.default_rng(1).random(aux.shape[:2]).astype(F32)
    aux2[..., 1] = aux2[..., 3] = 1.0
    ms = lambda r: r.get("ms_per_pass", r.get("ms_per_pass_upper_bound"))
    got = {}
    for label, c, args, params in (("E1", code("e1"), [tex], dict(E1_BASE, structure_floor=0.1)),
                                   ("E2", code("e2"), [aux, NOTEX], e2p(aux, grain=0.5)),
                                   ("E2 long thin dense", code("e2"), [aux, NOTEX], e2p(aux, reach=1.0, grain=0.2, density=1.0)),
                                   ("E2 brush", code("e2"), [aux, noise_tex(270, 480, 9)], e2p(aux, grain=0.7, src_stroke=1.0)),
                                   ("E3", code("e3"), [aux2], dict(E3_BASE))):
        r = bc.measure(c, args, chain=CHAIN, params=params)
        got[label] = ms(r)
        note(f"{label} 1080p ms/pass ({'gpu_bound' if 'ms_per_pass' in r else 'upper bound'})", got[label])
    total = got["E1"] + got["E2"] + got["E3"]
    brush = got["E1"] + got["E2 brush"] + got["E3"] + 0.7    # pre_h + pre_v, each under the floor (~0.35)
    note("module total, ms (default / brush)", (total, brush))
    check("module cost <= 5 ms at 1080p", 0.0 if total <= 5.0 else total, 0.0)
    check("with a brush <= 8 ms at 1080p", 0.0 if brush <= 8.0 else brush, 0.0)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
