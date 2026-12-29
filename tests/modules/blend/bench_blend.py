"""
bench_blend.py -- f_blend Phase 1 (T032): the shipped codebox (src/f_blend/codebox_blend.gen) on the GPU through the codebox
bench, diffed against the Phase 0 mirror (blend_mirror.py). WRITTEN 2026-12-10 (Claude, offline); NOT RUN. T033 (Matt's go,
one named test, -q) is the first run, so every tolerance below is a proposal to be calibrated from that run's measured
errors and recorded in tasks.md.

One pix, inlets in1 = base, in2 = blend layer (driving_inlet: no bang inlet). All 18 modes x {Clamp, Unbounded} on a
gradient pair and a noise pair, plus the In 1 / In 2 level dials, opacity, empty inlet (src_blend 0), bypass, and Dissolve's statistical checks. REVISED 2026-12-10
(Matt: modes vs_blendmode_mixer has were removed, level dials added): the earlier 4/4 run (log 20261210-154242-bench.log) was of the
27-mode codebox and does not cover this one; this version is UNRUN. The first
thing the run settles is whether the 27-mode body compiles within the statement budget (jit-gen-codebox references,
numerics-and-limits; spec G13); a "stack overflow (too many captures)" there means the two-pix fallback.

Conventions held (bench-test-authoring): every Param is pinned in every job from one PINNED dict plus the case's deltas;
inputs have the render size (64 x 64, dim 64 x 64); no per-step swap is needed (stateless).

  TOL_MODE   GPU vs mirror per mode, in 0..1 after Clamp (3e-4: hardware sample weights, sqrt, the 1e-6 eps floors)
  TOL_REL    Unbounded: relative to max(1, |value|) (1e-4; Divide and Vivid Light reach ~1e6)
  TOL_EXACT  copies and exact identities (bypass, Master 0, empty inlet): 1e-6
  DISSOLVE   share from the blend layer within 0.06 of dissolve_share (a sin hash of a big argument differs GPU vs NumPy, so the
             pattern is not compared pixel by pixel)

Run:  tests/bench.sh -q tests/modules/blend/bench_blend.py          (Matt's go first; Max foreground, bench.maxpat open)
"""
GROUP = "regression"
ORDER = 192

import paths as _paths  # noqa: F401  (puts the tests/lib folders on sys.path)

import numpy as np

import benchclient as bc
from harness import check, note, run
import blend_mirror as m
from blend_mirror import F32

CODE = (_paths.REPO / "src" / "f_blend" / "codebox_blend.gen").read_text()
N = 64
TOL_MODE = 3e-4
TOL_REL = 1e-4
TOL_EXACT = 1e-6

PINNED = {"mode": 11.0, "lvl_a": 1.0, "lvl_b": 1.0, "master": 1.0, "dissolve_share": 50.0, "range_mode": 0.0, "dissolve_seed": 0.0, "src_blend": 1.0, "bypass_gate": 0.0}


def rgba(rgb):
    t = np.ones(rgb.shape[:2] + (4,), F32)
    t[..., :3] = rgb
    return t


def gradient_pair():
    x = np.linspace(0.02, 0.98, N, dtype=np.float32)[None, :]
    y = np.linspace(0.02, 0.98, N, dtype=np.float32)[:, None]
    a = np.stack([x + 0 * y, y + 0 * x, 0.3 + 0.4 * (x + y) / 2], axis=2)
    b = np.stack([y + 0 * x, 1 - x + 0 * y, 0.9 - 0.8 * (x * y)], axis=2)
    return rgba(a.astype(F32)), rgba(b.astype(F32))


def noise_pair(seed=7):
    r = np.random.default_rng(seed)
    return rgba(r.random((N, N, 3), dtype=np.float32)), rgba(r.random((N, N, 3), dtype=np.float32))


def gpu(a, b, **delta):
    params = dict(PINNED, **{k: float(v) for k, v in delta.items()})
    out, r = bc.run_pass(CODE, [a, b], dim=(N, N), params=params)
    check(f"status ok ({delta})", 0 if r["status"] == "ok" else 1, 0)
    return out.reshape(N, N, 4)


def err(g, ref, rng):
    g = g[..., :3].astype(np.float64)
    ref = ref[..., :3].astype(np.float64)
    if rng == "Clamp":
        return float(np.abs(g - ref).max())
    return float((np.abs(g - ref) / np.maximum(1.0, np.abs(ref))).max())


def test_modes_vs_mirror():
    for pname, (a, b) in (("gradient", gradient_pair()), ("noise", noise_pair())):
        for rng_i, rng in enumerate(("Clamp", "Unbounded")):
            for k, mode in enumerate(m.MODES):
                if mode == "Dissolve":
                    continue
                g = gpu(a, b, mode=k, range_mode=rng_i)
                ref = m.blend(mode, a, b, 1.0, rng)
                check(f"{mode} {rng} ({pname})", err(g, ref, rng), TOL_MODE if rng == "Clamp" else TOL_REL)


def test_levels():
    a, b = noise_pair(13)
    for mode in ("Overlay", "Linear Light", "Hue", "Divide"):
        k = m.MODES.index(mode)
        for la, lb in ((0.5, 1.0), (1.0, -1.0), (-0.4, 0.7), (0.0, 0.0)):
            for rng_i, rng in enumerate(("Clamp", "Unbounded")):
                g = gpu(a, b, mode=k, range_mode=rng_i, lvl_a=la, lvl_b=lb)
                ref = m.blend(mode, a, b, 1.0, rng, lvl_a=la, lvl_b=lb)
                check(f"{mode} {rng} levels ({la}, {lb})", err(g, ref, rng), TOL_MODE if rng == "Clamp" else TOL_REL)


def test_opacity_empty_bypass():
    a, b = noise_pair(11)
    for k, mode in enumerate(m.MODES):
        z = gpu(a, b, mode=k, master=0.0)
        check(f"{mode}: master 0 = black", float(np.abs(z[..., :3]).max()), TOL_EXACT * 10)
        e = gpu(a, b, mode=k, src_blend=0.0)
        check(f"{mode}: empty inlet 1 = base", err(e, a, "Clamp"), TOL_EXACT * 10)
    e = gpu(a, b, mode=m.MODES.index("Overlay"), src_blend=0.0, lvl_a=-1.0)
    check("empty inlet 1, In 1 = -1, Clamp = 0", float(np.abs(e[..., :3]).max()), TOL_EXACT * 10)
    g = gpu(a, b, mode=m.MODES.index("Overlay"), bypass_gate=1.0, lvl_a=0.3)
    check("bypass = unscaled base, alpha too", float(np.abs(g - a).max()), TOL_EXACT * 10)
    h = gpu(a, b, mode=m.MODES.index("Overlay"), master=0.4)
    check("Overlay at Master 0.4", err(h, m.blend("Overlay", a, b, 0.4), "Clamp"), TOL_MODE)


def test_headroom():
    a = rgba(np.full((N, N, 3), 0.9, F32))
    b = rgba(np.full((N, N, 3), 0.9, F32))
    ll = m.MODES.index("Linear Light")
    check("Linear Light Unbounded 1.7", abs(float(gpu(a, b, mode=ll, range_mode=1)[5, 5, 0]) - 1.7), TOL_MODE)
    check("Linear Light Clamp 1.0", abs(float(gpu(a, b, mode=ll, range_mode=0)[5, 5, 0]) - 1.0), TOL_EXACT)
    lb = m.MODES.index("Linear Burn")
    a2 = rgba(np.full((N, N, 3), 0.2, F32))
    b2 = rgba(np.full((N, N, 3), 0.3, F32))
    check("Linear Burn Unbounded -0.5", abs(float(gpu(a2, b2, mode=lb, range_mode=1)[5, 5, 0]) + 0.5), TOL_MODE)


def test_dissolve():
    a = rgba(np.zeros((N, N, 3), F32))
    b = rgba(np.ones((N, N, 3), F32))
    k = m.MODES.index("Dissolve")
    check("Dissolve 0 is all base", float(gpu(a, b, mode=k, dissolve_share=0.0)[..., :3].max()), TOL_EXACT)
    check("Dissolve 100 is all blend layer", abs(float(gpu(a, b, mode=k, dissolve_share=100.0)[..., :3].min()) - 1.0), TOL_EXACT)
    for pct in (25.0, 50.0, 75.0):
        o = gpu(a, b, mode=k, dissolve_share=pct)
        frac = float(o[..., 0].mean())
        note(f"Dissolve {pct}%: share from b", f"{frac:.3f}")
        check(f"Dissolve {pct}% share", abs(frac - pct / 100), 0.06)
        check(f"Dissolve {pct}% whole pixels", float(np.abs(o[..., 0] - o[..., 1]).max()), TOL_EXACT)
    s0 = gpu(a, b, mode=k, dissolve_share=50.0, dissolve_seed=0.0)[..., 0]
    s1 = gpu(a, b, mode=k, dissolve_share=50.0, dissolve_seed=1.0)[..., 0]
    if not float(np.abs(s0 - s1).max()) > 0:
        raise AssertionError("seed does not change the Dissolve pattern")


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
