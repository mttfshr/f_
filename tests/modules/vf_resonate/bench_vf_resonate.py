"""
bench_vf_resonate.py -- f_vf_resonate Phase 1 (T034): src/f_vf_resonate/codebox_resonate.gen on the GPU through the
codebox bench, diffed against vf_resonate_mirror.resonate. One pass per job, two inputs: in1 the source, in2 the
vecfield (black and src_vecfield 0 where nothing is connected). Both outlets are read back (float32).

Written offline 2026-11-25 (Claude); NOT RUN. Needs Max with tests/bench/bench.maxpat open and Matt's go.

Every Param is pinned in every job (the bench keeps a Param's last value between jobs and files): BASE below.
`phase` is in cycles on the Param and radians in the mirror, so the helper converts (mirror phase = 2*pi*dial).
jitter is 0 in every closed-form row (the mirror models jitter only at 0); the jitter rows check what is true of
any jitter: finite, inside the G10 bound, and different from jitter 0.

Tolerances (all INFERRED, to be calibrated at the first run; each names its mechanism):
  TOL       steps of exactly one pixel (taps 32, radius 0.25 on a 128-wide frame): every tap lands on a texel
            centre, so what is left is float32 rounding and the GPU's cos() / exp() (1e-4 allowed).
  TOL_FRAC  taps at fractional texel positions (angle 30, a field): the hardware's 8-bit interpolation weights,
            about 1.2e-4 per read worst case (jit-gen-codebox, sampling.md) summed over the taps with weights
            h_i / sum(e), whose absolute sum can reach about 2x; 3e-3 allowed.

Run:  tests/bench.sh -q tests/modules/vf_resonate/bench_vf_resonate.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 162            # integers only

import paths as _paths  # noqa: F401  (puts the tests/lib folders on sys.path)

import numpy as np

import benchclient as bc
import gpu_sim as g
from harness import check, note, run
from vf_resonate_mirror import F32, resonate

CODE = (_paths.REPO / "src" / "f_vf_resonate" / "codebox_resonate.gen").read_text()
H, W = 32, 128
TOL = 1e-4
TOL_FRAC = 3e-3
TOL_NEAREST = 1.5e-2   # vortex row: nearest-tap model, measured 7.2e-3 on 2026-11-25 (inferred mechanism), 2x margin

# every codebox Param, at the definition's values except radius 0.25 (one pixel per tap at W = 128), jitter 0 and
# gain 1 (the layer shows in the composite)
BASE = {"radius": 0.25, "taps": 32.0, "freq": 4.0, "decay": 2.0, "phase": 0.0, "direction": 0.0, "angle": 0.0,
        "jitter": 0.0, "color_mix": 0.0, "gain": 1.0, "mix_pct": 100.0, "src_vecfield": 0.0, "bypass_gate": 0.0}


def blank(h=H, w=W):
    """An unconnected inlet: vs_black, all zeros."""
    return np.zeros((h, w, 4), np.float32)


def impulse(x=None, y=None, h=H, w=W):
    t = g.texture(h, w)
    t[h // 2 if y is None else y, w // 2 if x is None else x, :3] = 1.0
    t[..., 3] = 1.0
    return t


def hard_edge(h=H, w=W):
    t = g.texture(h, w)
    t[:, w // 2:, :3] = 1.0
    t[..., 3] = 1.0
    return t


def noise(seed=3, h=H, w=W):
    t = np.random.default_rng(seed).random((h, w, 4)).astype(np.float32)
    t[..., 3] = 1.0
    return t


def sine(cycles=5, h=H, w=W):
    nx, _, _, _ = g.grid(h, w)
    t = g.texture(h, w)
    s = (0.5 + 0.4 * np.sin(2 * np.pi * cycles * nx)).astype(F32)
    t[..., 0], t[..., 1], t[..., 2], t[..., 3] = s, s * F32(0.5), 1 - s, 1
    return t


def vec_tex(fx, fy, h=H, w=W):
    t = g.texture(h, w)
    t[..., 0], t[..., 1], t[..., 2], t[..., 3] = 0.5 + fx / 2, 0.5 + fy / 2, 0.5, 1
    return t.astype(F32)


def vortex_tex(h=H, w=W):
    u, v, _, _ = g.grid(h, w)
    dx, dy = u - 0.5, v - 0.5
    r = np.sqrt(dx * dx + dy * dy) + 1e-3
    t = g.texture(h, w)
    t[..., 0], t[..., 1], t[..., 2], t[..., 3] = 0.5 - dy / r * 0.45, 0.5 + dx / r * 0.45, 0.5, 1
    return t.astype(F32)


def gpu(src, field=None, **deltas):
    """Both outlets of one pass, every Param pinned."""
    h, w = src.shape[:2]
    params = dict(BASE)
    params.update(deltas)
    outs, r = bc.run_pass(CODE, [src, field if field is not None else blank(h, w)], dim=(w, h), params=params,
                          timeout_ms=30000, all_outputs=True)
    if r["status"] != "ok" or outs[0] is None or outs[1] is None:
        raise AssertionError(f"bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs[0], outs[1]


def mirror(src, field=None, **deltas):
    p = dict(BASE)
    p.update(deltas)
    p["phase"] = 2.0 * np.pi * p["phase"]             # the dial is cycles, the mirror radians
    return resonate(src, field, kernel="resonant", walk="straight", **p)


def mirror_nearest(src, field=None, **deltas):
    """The mirror with every sample() read as nearest (gpu_sim.sample replaced for the call)."""
    orig = g.sample
    g.sample = lambda tex, u, v, wrap=False, oob=None: g.nearest(tex, u, v)
    try:
        return mirror(src, field, **deltas)
    finally:
        g.sample = orig


def mx(a, b):
    return float(np.max(np.abs(np.asarray(a, np.float64) - np.asarray(b, np.float64))))


def both(label, src, field=None, tol=TOL, **deltas):
    """GPU against the mirror on both outlets; returns the GPU pair."""
    a, b = gpu(src, field, **deltas)
    wa, wb = mirror(src, field, **deltas)
    check(f"{label}: composite vs mirror", mx(a, wa), tol)
    check(f"{label}: layer vs mirror", mx(b, wb), tol)
    return a, b


# --- US1: impulse at whole-pixel steps ----------------------------------------------------------------

def test_impulse_directions_vs_mirror():
    """US1-1, US1-3: the damped cosine on a one-pixel impulse, both sides, forward and backward."""
    imp = impulse()
    for d in (0, 1, 2):
        both(f"impulse, direction {d}", imp, direction=float(d))
    both("impulse, taps 16", imp, taps=16.0, radius=0.125)
    both("impulse, freq 2.5, decay 0.5", imp, freq=2.5, decay=0.5)
    both("impulse, phase 0.25 cycle (dial in cycles)", imp, phase=0.25, direction=1.0)
    both("impulse, freq above Nyquist is clamped to taps / 2", imp, freq=16.0, taps=8.0, radius=0.0625)


def test_direction_sign():
    """US1-3 from the words alone: forward is +field, so the pixel at column c reads the source at c + i and the
    response of an impulse lands on the -x side of it; backward lands on the +x side."""
    imp = impulse()
    cx = W // 2
    _, f = gpu(imp, direction=1.0)
    _, b = gpu(imp, direction=2.0)
    check("forward: nothing right of the impulse", float(np.max(np.abs(f[:, cx + 1:, :3]))), 1e-6)
    check("backward: nothing left of the impulse", float(np.max(np.abs(b[:, :cx, :3]))), 1e-6)
    check("forward puts weight left of the impulse", float(np.max(np.abs(f[:, :cx, 0])) < 0.01), 0.0)


def test_box_average():
    """US1-2: freq 0 and decay 0 is a box average with DC gain 1: a flat source passes through unchanged."""
    flat = g.texture(H, W)
    flat[..., :3], flat[..., 3] = 0.6, 1.0
    _, layer = gpu(flat, freq=0.0, decay=0.0)
    check("box average of a flat source is the source", mx(layer[..., :3], 0.6), TOL)
    both("box average of an impulse", impulse(), freq=0.0, decay=0.0)


def test_sinusoid_vs_mirror():
    """US1 frequency response: a sinusoid along the line, whole-pixel steps; the mirror carries H(theta) (its test
    checks that against the closed form)."""
    both("sinusoid, 5 cycles", sine(5))
    both("sinusoid, 11 cycles, one side", sine(11), direction=1.0)


def test_edge_and_noise_vs_mirror():
    both("hard edge", hard_edge())
    both("noise", noise())
    both("noise, luma only", noise(), color_mix=1.0)
    both("noise, half color", noise(), color_mix=0.5, gain=0.7, mix_pct=60.0)


def test_clamp_at_the_border():
    """G15: out-of-frame taps clamp to the edge texel on all four borders (boundmode="clamp"): impulses a few texels
    from the left, right, top and bottom edge, walked along the axis that runs into that edge."""
    for label, x, y, ang in (("left", 2, H // 2, 0.0), ("right", W - 3, H // 2, 0.0),
                             ("top", W // 2, 2, 90.0), ("bottom", W // 2, H - 3, 90.0)):
        both(f"border {label}", impulse(x, y), angle=ang, radius=0.25, tol=TOL_FRAC)


# --- US1 fractional steps, the field, the fallback -----------------------------------------------------

def test_angle_fallback_vs_mirror():
    """G4: no field, `angle` supplies the direction. 30 degrees puts taps between texels (TOL_FRAC)."""
    both("angle 30", noise(), angle=30.0, tol=TOL_FRAC)
    both("angle -120, direction 2", noise(), angle=-120.0, direction=2.0, tol=TOL_FRAC)
    a0 = gpu(noise(), angle=0.0)[1]
    a1 = gpu(noise(), angle=90.0)[1]
    check("angle changes the output", float(mx(a0, a1) < 0.01), 0.0)


def test_field_decode_vs_mirror():
    """G16, FR-002: a connected uniform field equals the fallback of the same direction; a vortex field matches the
    mirror; a connected but black texel takes the fallback; an unconnected inlet is the fallback whatever it holds."""
    src = noise()
    uni = vec_tex(0.6, -0.8)
    ang = float(np.degrees(np.arctan2(-0.8, 0.6)))
    fld = gpu(src, uni, src_vecfield=1.0)[1]
    both("uniform field vs mirror", src, uni, tol=TOL_FRAC, src_vecfield=1.0)
    # |v| = 1 here, so the same reach as the angle fallback
    fb = gpu(src, angle=ang)[1]
    check("uniform field equals the angle fallback", mx(fld, fb), TOL_FRAC)
    # A field that varies per pixel makes every tap coordinate data dependent, and sample() then reads nearest-like
    # (jit-gen-codebox rule 9; first run 2026-11-25: 7.0e-2 against the bilinear mirror, 7.2e-3 against a nearest
    # model, INFERRED cause). So the vortex row is checked against the mirror with its source taps read as nearest,
    # at TOL_NEAREST (what the model leaves: a mix of nearest and bilinear reads, calibrated from that run), and the
    # bilinear mirror must be clearly further away, so a codebox that stops reading nearest does not slip through.
    vort = vortex_tex()
    comp, layer = gpu(src, vort, src_vecfield=1.0)
    ref_n = mirror_nearest(src, vort, src_vecfield=1.0)
    ref_b = mirror(src, vort, src_vecfield=1.0)
    check("vortex field vs nearest-tap mirror: composite", mx(comp, ref_n[0]), TOL_NEAREST)
    check("vortex field vs nearest-tap mirror: layer", mx(layer, ref_n[1]), TOL_NEAREST)
    note("vortex field vs bilinear mirror (for the record)", mx(comp, ref_b[0]))
    check("the nearest model is closer than the bilinear one", float(not mx(comp, ref_n[0]) < mx(comp, ref_b[0]) / 3), 0.0)
    blk = gpu(src, blank(), src_vecfield=1.0, angle=30.0)[1]
    fb30 = gpu(src, angle=30.0)[1]
    check("a black texel takes the angle fallback", mx(blk, fb30), TOL_FRAC)
    off = gpu(src, uni, src_vecfield=0.0, angle=30.0)[1]
    check("src_vecfield 0 ignores a field that is there", mx(off, fb30), TOL_FRAC)


# --- US5: composite, layer, mix, bypass, float32 ------------------------------------------------------

def test_composite_layer_and_negative_lobes():
    """US5-3: a hard edge gives negative layer texels (float32 readback) while the composite stays in 0..1."""
    comp, layer = gpu(hard_edge())
    check("the layer carries negative texels", float(not layer[..., :3].min() < -0.01), 0.0)
    note("layer min / max", (float(layer[..., :3].min()), float(layer[..., :3].max())))
    check("composite clamped below at 0", float(max(0.0, -float(comp[..., :3].min()))), 0.0)
    check("composite clamped above at 1", float(max(0.0, float(comp[..., :3].max()) - 1.0)), 1e-6)
    check("layer alpha is 1", mx(layer[..., 3], 1.0), 0.0)


def test_mix_zero_is_the_source():
    """US5-1: mix_pct 0 returns the source on out0."""
    src = noise()
    comp, _ = gpu(src, mix_pct=0.0)
    check("mix_pct 0: composite equals the source", mx(comp, src), TOL)


def test_bypass_is_exact_on_both_outlets():
    """US5-2, G20: bypass_gate 1 gives the source on both outlets."""
    src = noise()
    comp, layer = gpu(src, bypass_gate=1.0)
    check("bypass: composite equals the source", mx(comp, src), 0.0)
    check("bypass: layer equals the source", mx(layer, src), 0.0)


# --- every Param takes its message; jitter; boundedness ---------------------------------------------

def test_every_param_has_an_effect():
    """Params without precedent as codebox names (`phase`, `taps`, `freq`, `decay`, `jitter`, `radius`) get a row
    showing that a message changes the output (the skill's generic-name warning)."""
    src, base = noise(), gpu(noise(), jitter=0.0)[1]
    for k, v in (("phase", 0.3), ("taps", 12.0), ("freq", 7.0), ("decay", 6.0), ("radius", 0.1), ("jitter", 1.0),
                 ("direction", 1.0), ("gain", 0.2)):
        out = gpu(src, **{k: v})
        got = out[1] if k != "gain" else out[0]
        ref = base if k != "gain" else gpu(src)[0]
        check(f"{k} changes the output", float(mx(got, ref) < 1e-3), 0.0)


def test_jitter_is_bounded():
    """Jitter dithers the tap positions: the output is finite, inside the G10 bound |y| <= max|src|, and not the
    jitter 0 output."""
    src = noise()
    _, j = gpu(src, jitter=1.0, radius=0.3, freq=3.0)
    _, z = gpu(src, jitter=0.0, radius=0.3, freq=3.0)
    check("finite", float(not np.isfinite(j).all()), 0.0)
    check("inside the bound", float(max(0.0, float(np.abs(j[..., :3]).max()) - float(src[..., :3].max()))), 1e-4)
    check("differs from jitter 0", float(mx(j, z) < 1e-3), 0.0)


def test_bounded_over_extremes():
    """FR-012 / success criterion 2: no non-finite texel and none above the G10 bound, over extreme dials."""
    src = noise(7)
    bound = float(np.abs(src[..., :3]).max()) + 1e-4
    for d in (dict(freq=16.0, decay=0.0, taps=64.0, radius=0.3), dict(freq=0.0, decay=0.0, taps=4.0),
              dict(freq=16.0, taps=4.0, radius=0.3, direction=1.0), dict(decay=10.0, freq=16.0),
              dict(radius=0.0), dict(taps=4.0, freq=1.0, decay=0.0, phase=0.5)):
        _, layer = gpu(src, jitter=1.0, **d)
        check(f"finite {d}", float(not np.isfinite(layer).all()), 0.0)
        check(f"within the bound {d}", float(max(0.0, float(np.abs(layer[..., :3]).max()) - bound)), 0.0)


if __name__ == "__main__":
    run(globals())
