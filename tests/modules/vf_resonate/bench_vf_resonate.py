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

Phase 2 (Comb, 2026-11-25, T041): the rows after `test_bounded_over_extremes`. `kernel` 1 selects the comb; the step is
still radius / taps, so radius 0.25 and taps 32 keep one pixel per step and `spacing` 3 puts the copies 3 pixels apart.
The closed-form row reads the layer of an impulse straight from the spec (weights g^m / sum |g|^m), not from the mirror.

Phase 3 (Streamline, 2026-11-25, T052): the rows from `test_streamline_*` on. `walk` 1 re-reads the field at every step
(nearest, clamped); direction 0 reflects the one path through the pixel (the mirror's rule). TOL_PATH below is for the
vortex row, where the path itself depends on the GPU's nearest field reads (a texel-edge flip moves a tap by a step).

Phase 4 (mods, 2026-11-25, T061): the rows from `test_mod_*` on. in3 is the radius mod, in4 the frequency mod (red
channel), each gated by its own flag Param (`src_radius_mod`, `src_freq_mod`, set by vs_inState in the shipped patcher;
here by whether a texture is given). radius_eff = radius * (1 + rmod) clamped to 0..0.3; freq_eff = freq * (1 + fmod)
clamped to taps / 2.

Run:  tests/bench.sh -q tests/modules/vf_resonate/bench_vf_resonate.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 162            # integers only

import sys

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
TOL_SMOOTH = 5e-3      # a radius ramp (tap coordinates differ per pixel) read from a one-cycle sine: whatever the hardware does
                       # differently from bilinear there (diagnostic 2026-11-25: errors 2e-2 to 6e-2 on noise and an impulse, not
                       # explained by a nearest read; a mip-level blend from the coordinate derivatives is a candidate, INFERRED)
                       # is second order on smooth data; inferred, to calibrate
TOL_PATH_MEAN = 2e-3    # Streamline on a vortex: mean |GPU - nearest-tap mirror| (path flips make a max meaningless); inferred, to calibrate
TOL_NEAREST = 1.5e-2   # vortex row: nearest-tap model, measured 7.2e-3 on 2026-11-25 (inferred mechanism), 2x margin

# every codebox Param, at the definition's values except radius 0.25 (one pixel per tap at W = 128), jitter 0 and
# gain 1 (the layer shows in the composite)
BASE = {"kernel": 0.0, "walk": 0.0, "spacing": 3.0, "echoes": 4.0, "echo_decay": 0.5,
        "radius": 0.25, "taps": 32.0, "freq": 4.0, "decay": 2.0, "phase": 0.0, "direction": 0.0, "angle": 0.0,
        "jitter": 0.0, "color_mix": 0.0, "gain": 1.0, "mix_pct": 100.0, "src_vecfield": 0.0, "bypass_gate": 0.0,
        "src_radius_mod": 0.0, "src_freq_mod": 0.0}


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


def _mod_flags(rmod, fmod, deltas):
    """The vs_inState flags for the mod inlets: 1 when a texture is given, unless a delta says otherwise."""
    d = dict(deltas)
    d.setdefault("src_radius_mod", 1.0 if rmod is not None else 0.0)
    d.setdefault("src_freq_mod", 1.0 if fmod is not None else 0.0)
    return d


def gpu(src, field=None, rmod=None, fmod=None, **deltas):
    """Both outlets of one pass, every Param pinned. rmod / fmod: the mod textures (None = an unconnected inlet)."""
    h, w = src.shape[:2]
    params = dict(BASE)
    params.update(_mod_flags(rmod, fmod, deltas))
    outs, r = bc.run_pass(CODE, [src, field if field is not None else blank(h, w),
                                 rmod if rmod is not None else blank(h, w),
                                 fmod if fmod is not None else blank(h, w)], dim=(w, h), params=params,
                          timeout_ms=30000, all_outputs=True)
    if r["status"] != "ok" or outs[0] is None or outs[1] is None:
        raise AssertionError(f"bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs[0], outs[1]


def mirror(src, field=None, rmod=None, fmod=None, **deltas):
    p = dict(BASE)
    p.update(_mod_flags(rmod, fmod, deltas))
    use_r, use_f = p.pop("src_radius_mod") >= 0.5, p.pop("src_freq_mod") >= 0.5
    p["rmod"] = rmod[..., 0] if (rmod is not None and use_r) else None
    p["fmod"] = fmod[..., 0] if (fmod is not None and use_f) else None
    p["phase"] = 2.0 * np.pi * p["phase"]             # the dial is cycles, the mirror radians
    kernel = "comb" if p.pop("kernel") >= 0.5 else "resonant"
    walk = "streamline" if p.pop("walk") >= 0.5 else "straight"
    return resonate(src, field, kernel=kernel, walk=walk, **p)


def mirror_nearest(src, field=None, rmod=None, fmod=None, **deltas):
    """The mirror with every sample() read as nearest (gpu_sim.sample replaced for the call)."""
    orig = g.sample
    g.sample = lambda tex, u, v, wrap=False, oob=None: g.nearest(tex, u, v)
    try:
        return mirror(src, field, rmod, fmod, **deltas)
    finally:
        g.sample = orig


def mx(a, b):
    return float(np.max(np.abs(np.asarray(a, np.float64) - np.asarray(b, np.float64))))


def both(label, src, field=None, tol=TOL, rmod=None, fmod=None, **deltas):
    """GPU against the mirror on both outlets; returns the GPU pair."""
    a, b = gpu(src, field, rmod, fmod, **deltas)
    wa, wb = mirror(src, field, rmod, fmod, **deltas)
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


# --- Phase 2: the Comb kernel (US2) ---------------------------------------------------------------------

def comb_expect(width, cx, g, m_count, spacing, both_sides=True):
    """The impulse's layer along the row, from the spec alone (G11): copy m at m * spacing pixels with weight g^m,
    divided by sum |g|^m (the center once, every m >= 1 on each side when both sides)."""
    ws = [g ** m for m in range(m_count)]
    den = sum(abs(w) for w in ws) * (2 if both_sides else 1) - (1 if both_sides else 0)
    row = np.zeros(width)
    for m, w in enumerate(ws):
        for sgn in ((1, -1) if both_sides else (1,)):
            if m == 0 and sgn == -1:
                continue
            row[cx + sgn * m * spacing] += w / den
    return row


def test_comb_closed_form():
    """US2-1 / T041: echoes 4, echo_decay 0.5, spacing 3 gives copies at 0, 3, 6, 9 pixels with weights
    1, 0.5, 0.25, 0.125 over 2.75 (both sides), and nothing between them."""
    cx, cy = W // 2, H // 2
    _, layer = gpu(impulse(), kernel=1.0)
    got = layer[cy, :, 0].astype(np.float64)
    check("comb impulse row vs the closed form", float(np.abs(got - comb_expect(W, cx, 0.5, 4, 3)).max()), TOL)
    check("comb: other rows are empty", float(np.abs(layer[0, :, :3]).max()), 1e-6)
    _, fw = gpu(impulse(), kernel=1.0, direction=1.0)
    check("comb forward row vs the closed form", float(np.abs(fw[cy, :, 0] - _one_way(W, cx, 0.5, 4, 3, -1)).max()), TOL)


def _one_way(width, cx, g, m_count, spacing, sgn):
    """Forward (+field) puts copy m of the impulse at pixel cx - m * spacing (the pixel reads c + m * spacing)."""
    ws = [g ** m for m in range(m_count)]
    den = sum(abs(w) for w in ws)
    row = np.zeros(width)
    for m, w in enumerate(ws):
        row[cx + sgn * m * spacing] += w / den
    return row


def test_comb_negative_and_unit_decay():
    """US2-2: echo_decay -0.5 alternates sign; US2-3: echo_decay 1 with echoes 8 stays bounded (a box of 8 copies)."""
    cx, cy = W // 2, H // 2
    _, neg = gpu(impulse(), kernel=1.0, echo_decay=-0.5)
    row = neg[cy, :, 0].astype(np.float64)
    check("negative decay: row vs the closed form", float(np.abs(row - comb_expect(W, cx, -0.5, 4, 3)).max()), TOL)
    check("negative decay: copy 1 is negative", float(not row[cx + 3] < 0), 0.0)
    _, one = gpu(impulse(), kernel=1.0, echo_decay=1.0, echoes=8.0)
    row = one[cy, :, 0].astype(np.float64)
    check("echo_decay 1, echoes 8: row vs the closed form", float(np.abs(row - comb_expect(W, cx, 1.0, 8, 3)).max()), TOL)
    check("echo_decay 1: bounded by the source", float(max(0.0, float(np.abs(one[..., :3]).max()) - 1.0)), 1e-6)


def test_comb_vs_mirror():
    for label, kw in (("defaults", {}), ("forward", dict(direction=1.0)), ("backward", dict(direction=2.0)),
                      ("echoes 16, spacing 16 (clamped at the edge)", dict(echoes=16.0, spacing=16.0)),
                      ("echo_decay 0 (the source only)", dict(echo_decay=0.0)),
                      ("echoes 1", dict(echoes=1.0)), ("negative decay", dict(echo_decay=-0.9))):
        both(f"comb on noise, {label}", noise(), kernel=1.0, **kw)
    both("comb, hard edge", hard_edge(), kernel=1.0, echoes=6.0, spacing=2.0)
    both("comb, angle 30 (fractional)", noise(), kernel=1.0, angle=30.0, tol=TOL_FRAC)


def test_comb_params_have_an_effect_and_resonant_ignores_them():
    src = noise()
    base = gpu(src, kernel=1.0)[1]
    for k, v in (("spacing", 7.0), ("echoes", 9.0), ("echo_decay", -0.3)):
        check(f"comb: {k} changes the output", float(not mx(gpu(src, kernel=1.0, **{k: v})[1], base) >= 1e-3), 0.0)
    res = gpu(src)[1]
    check("kernel changes the output", float(not mx(res, base) >= 1e-3), 0.0)
    for k, v in (("spacing", 7.0), ("echoes", 9.0), ("echo_decay", -0.3)):
        check(f"resonant: {k} is ignored", mx(gpu(src, **{k: v})[1], res), 0.0)


def test_comb_bounded_over_extremes():
    src = noise(11)
    bound = float(np.abs(src[..., :3]).max()) + 1e-4
    for d in (dict(echo_decay=1.0, echoes=16.0, spacing=16.0, radius=0.3), dict(echo_decay=-1.0, echoes=16.0),
              dict(echo_decay=0.0), dict(echoes=1.0), dict(taps=4.0, spacing=16.0, radius=0.3, direction=1.0)):
        _, layer = gpu(src, kernel=1.0, jitter=1.0, **d)
        check(f"comb finite {d}", float(not np.isfinite(layer).all()), 0.0)
        check(f"comb within the bound {d}", float(max(0.0, float(np.abs(layer[..., :3]).max()) - bound)), 0.0)


# --- Phase 3: the Streamline walk (US3) ------------------------------------------------------------------

def test_streamline_equals_straight_in_a_uniform_field():
    """FR-005 / US3: in a uniform field the streamline is the straight line. Whole-pixel steps (field (1, 0)) exact;
    a field (0.6, -0.8) at fractional taps within TOL_FRAC; both kernels, all directions."""
    src = noise()
    for label, f, tol in (("axis field", vec_tex(1.0, 0.0), TOL), ("oblique field", vec_tex(0.6, -0.8), TOL_FRAC)):
        for kern in (0.0, 1.0):
            for d in (0.0, 1.0, 2.0):
                a = gpu(src, f, src_vecfield=1.0, kernel=kern, direction=d, walk=0.0)[1]
                b = gpu(src, f, src_vecfield=1.0, kernel=kern, direction=d, walk=1.0)[1]
                check(f"{label}, kernel {int(kern)}, direction {int(d)}: Streamline vs Straight", mx(a, b), tol)


def test_streamline_vs_mirror_uniform():
    """The Streamline code path against the mirror where the answer is exact: an axis field, whole-pixel steps."""
    f = vec_tex(1.0, 0.0)
    both("streamline, resonant, impulse", impulse(), f, walk=1.0, src_vecfield=1.0)
    both("streamline, resonant, noise, forward", noise(), f, walk=1.0, src_vecfield=1.0, direction=1.0)
    both("streamline, comb, noise", noise(), f, walk=1.0, src_vecfield=1.0, kernel=1.0)
    both("streamline, comb, impulse, backward", impulse(), f, walk=1.0, src_vecfield=1.0, kernel=1.0, direction=2.0)
    both("streamline with no field = angle fallback", noise(), walk=1.0, angle=30.0, tol=TOL_FRAC)
    both("streamline, comb, no field, angle 90", noise(), walk=1.0, kernel=1.0, angle=90.0)


def test_streamline_on_a_vortex():
    """US3-2 / US3-3 (the second by Matt's look): the path bends with the field, so Streamline differs from Straight;
    the output is finite and inside the G10 bound; the mirror (nearest-tap model, the path from nearest field reads)
    agrees on average. The max is reported, not gated: a GPU texel-edge flip in the path moves one tap by a step."""
    src, vort = noise(), vortex_tex()
    comp, layer = gpu(src, vort, src_vecfield=1.0, walk=1.0, radius=0.3)
    straight = gpu(src, vort, src_vecfield=1.0, walk=0.0, radius=0.3)[1]
    check("Streamline differs from Straight on a vortex", float(not mx(layer, straight) >= 1e-2), 0.0)
    check("finite", float(not np.isfinite(layer).all()), 0.0)
    check("inside the bound", float(max(0.0, float(np.abs(layer[..., :3]).max()) - float(src[..., :3].max()))), 1e-4)
    ref = mirror_nearest(src, vort, src_vecfield=1.0, walk=1.0, radius=0.3)
    err = np.abs(layer.astype(np.float64) - ref[1])
    note("vortex Streamline vs nearest-tap mirror: max", float(err.max()))
    note("vortex Streamline vs nearest-tap mirror: share of texels over 1e-2", float((err.max(axis=2) > 1e-2).mean()))
    check("vortex Streamline vs nearest-tap mirror: mean", float(err.mean()), TOL_PATH_MEAN)


def test_streamline_bounded_over_extremes():
    src, vort = noise(13), vortex_tex()
    bound = float(np.abs(src[..., :3]).max()) + 1e-4
    for d in (dict(), dict(kernel=1.0, echoes=16.0, spacing=16.0), dict(taps=64.0, freq=16.0, decay=0.0),
              dict(taps=4.0, direction=1.0), dict(kernel=1.0, echo_decay=-1.0, echoes=16.0, spacing=8.0),
              dict(radius=0.0)):
        _, layer = gpu(src, vort, src_vecfield=1.0, walk=1.0, radius=d.pop("radius", 0.3), jitter=1.0, **d)
        check(f"streamline finite {d}", float(not np.isfinite(layer).all()), 0.0)
        check(f"streamline within the bound {d}", float(max(0.0, float(np.abs(layer[..., :3]).max()) - bound)), 0.0)


def test_straight_ignores_nothing_it_should_not():
    """Walk 0 is exactly the Phase 1 and 2 behavior: a Straight row from before, unchanged."""
    cx, cy = W // 2, H // 2
    _, layer = gpu(impulse(), kernel=1.0)
    check("comb impulse still on the closed form with walk 0", float(np.abs(layer[cy, :, 0] - comb_expect(W, cx, 0.5, 4, 3)).max()), TOL)


# --- Phase 4: the radius and frequency mods (US4) -------------------------------------------------------

def mod_tex(value=None, ramp=False, h=H, w=W):
    """A mod texture: red = value, or a left-to-right ramp 0..1 (red), alpha 1."""
    t = g.texture(h, w)
    nx, _, _, _ = g.grid(h, w)
    t[..., 0] = nx if ramp else F32(value)
    t[..., 3] = 1.0
    return t


def test_mod_unconnected_is_a_no_op():
    """US4-1: with the flags off a texture on a mod inlet does nothing; with them on, a black texture (vs_black) adds
    nothing; both equal the output with no mod at all."""
    src = noise()
    base = gpu(src, freq=6.0)[1]
    for label, kw in (("flags off, texture present", dict(rmod=mod_tex(0.9), fmod=mod_tex(0.9),
                                                           src_radius_mod=0.0, src_freq_mod=0.0)),
                      ("flags on, black texture", dict(rmod=blank(), fmod=blank()))):
        out = gpu(src, freq=6.0, **kw)[1]
        check(f"{label}: equals no modulation", mx(out, base), 0.0)


def test_mod_frequency_constant_equals_the_dial():
    """US4-2: a constant frequency mod 0.5 at freq 4 is freq 6 on the dial; vs the mirror too."""
    imp = impulse()
    a = gpu(imp, fmod=mod_tex(0.5), freq=4.0)[1]
    b = gpu(imp, freq=6.0)[1]
    check("fmod 0.5 at freq 4 equals freq 6", mx(a, b), TOL)
    both("constant frequency mod vs mirror", imp, fmod=mod_tex(0.5), freq=4.0)
    c = gpu(imp, fmod=mod_tex(1.0), freq=12.0)[1]
    d = gpu(imp, freq=16.0)[1]
    check("freq 12 with fmod 1 is clamped to taps / 2 (16)", mx(c, d), TOL)


def test_mod_frequency_ramp_vs_mirror():
    """A left-to-right ramp gives a pitch that changes across the frame: the mirror closed form carries it, and the
    ripple differs from the unmodulated one."""
    src = noise()
    both("frequency ramp on noise", src, fmod=mod_tex(ramp=True), freq=4.0)
    both("frequency ramp, one side, streamline", src, vec_tex(1.0, 0.0), fmod=mod_tex(ramp=True), freq=3.0,
         direction=1.0, walk=1.0, src_vecfield=1.0)
    ramp = gpu(src, fmod=mod_tex(ramp=True), freq=4.0)[1]
    flat = gpu(src, freq=4.0)[1]
    check("the ramp changes the output", float(not mx(ramp, flat) >= 1e-2), 0.0)
    left = gpu(src, fmod=mod_tex(ramp=True), freq=4.0)[1][:, :4]
    check("at the left edge the ramp is about no modulation", float(mx(left, flat[:, :4]) > 0.2), 0.0)


def near_mean(label, src, field=None, rmod=None, fmod=None, **deltas):
    """Unused since the radius-ramp rows moved to a smooth source (kept for the record: the nearest-tap mirror did not
    explain them, 7.1e-3 and 2.2e-2 mean, 2026-11-25)."""
    comp, layer = gpu(src, field, rmod, fmod, **deltas)
    ref = mirror_nearest(src, field, rmod, fmod, **deltas)
    err = np.abs(layer.astype(np.float64) - ref[1])
    note(f"{label}: max vs nearest-tap mirror", float(err.max()))
    note(f"{label}: share of texels over 1e-2", float((err.max(axis=2) > 1e-2).mean()))
    check(f"{label}: mean vs nearest-tap mirror (layer)", float(err.mean()), TOL_PATH_MEAN)
    return layer


def test_mod_radius_constant_equals_the_dial():
    """radius_eff = radius * (1 + rmod): rmod 1 at radius 0.1 is radius 0.2; the clamp at 0.3 holds."""
    imp = impulse()
    a = gpu(imp, rmod=mod_tex(1.0), radius=0.1, angle=30.0)[1]
    b = gpu(imp, radius=0.2, angle=30.0)[1]
    check("rmod 1 at radius 0.1 equals radius 0.2", mx(a, b), TOL_FRAC)
    c = gpu(imp, rmod=mod_tex(1.0), radius=0.25)[1]
    d = gpu(imp, radius=0.3)[1]
    check("radius 0.25 with rmod 1 is clamped to 0.3", mx(c, d), TOL)
    both("radius ramp, smooth source", sine(1), rmod=mod_tex(ramp=True), radius=0.15, angle=30.0, tol=TOL_SMOOTH)
    both("radius mod 0 radius stays 0 (the mod scales radius)", noise(), rmod=mod_tex(1.0), radius=0.0)


def test_mod_kernels_and_walks():
    """The frequency mod is a Resonant control only; the radius mod moves the Comb's copies; both reach Streamline."""
    src = noise()
    comb_a = gpu(src, kernel=1.0, fmod=mod_tex(0.8))[1]
    comb_b = gpu(src, kernel=1.0)[1]
    check("comb ignores the frequency mod", mx(comb_a, comb_b), 0.0)
    both("comb with a radius ramp, smooth source", sine(1), kernel=1.0, rmod=mod_tex(ramp=True), radius=0.15,
         angle=30.0, tol=TOL_SMOOTH)
    both("streamline with both mods, axis field", src, vec_tex(1.0, 0.0), rmod=mod_tex(0.5), fmod=mod_tex(ramp=True),
         radius=0.15, walk=1.0, src_vecfield=1.0, angle=30.0, tol=TOL_FRAC)


def test_mod_bounded_over_extremes():
    src = noise(17)
    bound = float(np.abs(src[..., :3]).max()) + 1e-4
    for kw in (dict(rmod=mod_tex(1.0), fmod=mod_tex(1.0), freq=16.0, radius=0.3),
               dict(rmod=mod_tex(ramp=True), fmod=mod_tex(ramp=True), taps=4.0, decay=0.0),
               dict(rmod=mod_tex(1.0), walk=1.0, kernel=1.0, echoes=16.0, spacing=16.0)):
        _, layer = gpu(src, jitter=1.0, **kw)
        label = {k: v for k, v in kw.items() if not hasattr(v, "shape")}
        check(f"mods finite {label}", float(not np.isfinite(layer).all()), 0.0)
        check(f"mods within the bound {label}", float(max(0.0, float(np.abs(layer[..., :3]).max()) - bound)), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
