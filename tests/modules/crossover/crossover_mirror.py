"""
crossover_mirror.py -- stage-decomposed NumPy mirror for the future f_crossover
module (.specify/stable/f_crossover/spec.md; no codebox exists yet, so every stage is a
design: one function = one future codebox or pass, its docstring says what the
codebox reads and writes).

Design inputs (Decisions table of the module's tasks.md, confirmed by Matt
2026-11-25, and the spec's gates):
  - G2: a blur ladder, then differences; the coarsest level IS the low band.
  - G3b: two crossover dials default -> three bands (high, mid, low = residual);
    the mirror takes a LIST of n crossovers, so four bands is a list change.
  - G10: the cascade blurs the previous level by the extra sigma
    sqrt(s_k^2 - s_{k-1}^2). With the exact-Gaussian interface blur below this
    ends equal to blurring the input directly, so no test depends on it.
  - G11: s = sqrt(ln 2 / 2) / (pi * f) px, f = cycles / width_px, sigma clamped
    to at least 1 px, dials ordered if crossed.
  - G5/G8: dials in cycles per frame width; EQ gains are linear 0..2.

Conventions chosen where the spec is silent (each flagged in the test file or
the report's needs_decision):
  - crossovers may arrive in any dial order; map_sigmas sorts small->large
    sigma (the high band first). Equal dials therefore give a zero-width mid.
  - the blur is an interface blur(img, sigma): an exact separable Gaussian,
    float32, kernel radius ceil(4 sigma), weights normalized, both directions;
    edge = mirror boundary (np.pad "symmetric": reflect about the edge texel's
    centre, the Jitter G7 mirror) so no test depends on the later blur scheme.
  - Split-mode out0 = high + mid + low accumulated in that order; EQ out0 =
    gain_low*low + gain_mid*mid + gain_high*high clamped to 0..1 (FR-006).
  - Alpha is 1 on every outlet (FR-009); only R,G,B are filtered (G12).

bug values (mutations the tests must catch):
  "mapping_constant" (0.25 instead of sqrt(ln 2 / 2) / pi),
  "no_clamp_sigma"   (the 1 px sigma floor dropped),
  "no_order"         (the given dial order kept, dials not ordered),
  "band_sign"        (each band difference reversed),
  "band_clamp"       (band outlets clamped to 0..1),
  "eq_no_clamp"      (the out0 clamp missing),
  "blur_axis"        (the vertical blur pass missing).
"""
import math

import numpy as np

import gpu_sim as g  # noqa: E402

F32 = np.float32

# G11 mapping constant: sqrt(ln 2 / 2) / pi = 0.187417... px per reciprocal
# cycle per pixel, evaluated offline and pinned as a float32 literal (a codebox
# would fold the same constant).
K_HALF = F32(math.sqrt(math.log(2.0) / 2.0) / math.pi)


def map_sigmas(crossovers, width_px, bug=None):
    """Stage: the param-block conversion, once per frame, not per pixel.

    Reads the render width and the crossover dials (cycles per frame width),
    writes one blur sigma in px per ladder level. Returns the sigmas ordered
    small -> large (high band first). The higher crossover must map to the
    smaller sigma, so crossed dials are ordered here (G11).
    """
    f = [F32(c) / F32(width_px) for c in crossovers]   # cycles per pixel
    s = []
    for fi in f:
        num = F32(0.25) if bug == "mapping_constant" else K_HALF
        si = num / fi
        if bug != "no_clamp_sigma":
            si = F32(max(float(si), 1.0))              # G11: floor 1 px
        s.append(si)
    if bug != "no_order":
        s = sorted(s)
    return s


def _sep_pass(tex, sigma, axis):
    """One blur direction of the interface blur.

    A future codebox (codebox_blur_h / codebox_blur_v): for each output texel,
    a fixed symmetric window of 2r+1 taps (r = ceil(4 sigma)) along one axis,
    Gaussian weights normalized to 1, every tap a read at a stated texel-centre
    coordinate through gpu_sim.sample. The window reach past the frame reads
    the mirror boundary: np.pad "symmetric", which reflects about the edge
    texel's centre and does repeat the edge texel (the Jitter mirror
    convention; G7). Kernel weights are computed in float64, normalized, then
    cast to float32, as a GenExpr constant table would be.
    """
    n, m = tex.shape[:2]
    r = int(np.ceil(6.0 * float(sigma)))               # 'at least 4 sigma' (the
                                                       # brief); 6 sigma keeps the
                                                       # sampled kernel's DFT
                                                       # response within ~1e-6 of
                                                       # the continuous Gaussian
    d = np.arange(-r, r + 1)
    w64 = np.exp(-0.5 * (d / float(sigma)) ** 2)
    w64 /= w64.sum()
    w = w64.astype(F32)
    if axis == 1:
        ptex = np.pad(tex, ((0, 0), (r, r), (0, 0)), mode="symmetric")
        npad = m + 2 * r
    else:
        ptex = np.pad(tex, ((r, r), (0, 0), (0, 0)), mode="symmetric")
        npad = n + 2 * r
    _, _, cxi, cyi = g.grid(n, m)                      # integer texel indices
    nx, ny = g.grid(n, m)[:2]
    if axis == 1:
        u_base = (cxi + F32(r + 0.5)) / F32(npad)
        v = ny
    else:
        v_base = (cyi + F32(r + 0.5)) / F32(npad)
        u = nx
    acc = None
    for i, tap in enumerate(range(-r, r + 1)):
        if axis == 1:
            uu = u_base + F32(tap) / F32(npad)
            vv = v
        else:
            uu = u
            vv = v_base + F32(tap) / F32(npad)
        s = g.sample(ptex, uu, vv)
        acc = w[i] * s if acc is None else (g.store_float32(acc) + w[i] * s)
        # signed float32 accumulation each tap (a codebox's running sum); the
        # tests pin a tap-by-tap accumulation against a whole-window sum in
        # float64, so the accumulation ORDER inside _sep_pass cannot flip.
    return g.store_float32(acc)


def blur_rgb(img, sigma, bug=None):
    """Stage: the ladder's interface blur(img, sigma).

    Exact separable Gaussian on R,G,B (A is untouched), horizontal pass then
    vertical pass. A sigma of 0 (equal dials, or a clamped pair) is the
    identity: the ladder's band difference is then exactly zero.
    """
    out = img.astype(F32)
    if float(sigma) < 1e-6:
        return out
    out = _sep_pass(out, sigma, 1)
    if bug != "blur_axis":
        out = _sep_pass(out, sigma, 0)
    return out


def ladder(src, crossovers, bug=None):
    """Stage: the blur ladder and the signed bands (codebox_split).

    Returns (bands, low): bands = [high, mid, ...] for the n crossovers (small
    sigma first), low = the coarsest blur (the residual band). Each level
    cascades from the previous at the quadrature extra sigma (G10); the band is
    the previous level minus the new one, signed and unclamped (FR-005, G6).
    """
    sig = map_sigmas(crossovers, src.shape[1], bug)
    rgb = src[..., :3].astype(F32)
    bands = []
    prev = rgb
    prev_s = F32(0.0)
    for s in sig:
        se = np.sqrt(np.maximum(s * s - prev_s * prev_s, F32(0.0)))
        lvl = blur_rgb(prev, se, bug)
        if bug == "band_sign":
            band = lvl - prev
        else:
            band = prev - lvl
        if bug == "band_clamp":
            band = np.clip(band, F32(0.0), F32(1.0)).astype(F32)
        bands.append(band)
        prev, prev_s = lvl, s
    return bands, prev


def eq_combine(bands, low, gains, bug=None):
    """Stage: the EQ recombine (codebox_eq).

    read the gain Params (one per band outlet); write out0, clamped to 0..1
    (FR-006, G8). gains is a tuple of n+1 linear multipliers, low band first,
    in the band order the ladder returns (..., low) reversed to the outlet
    order: gains[0] weights the LOW band, gains[-1] the HIGH band. With the
    default two crossovers the tuple is (gain_low, gain_mid, gain_high),
    matching FR-006.
    """
    bands_low_high = list(bands) + [low]        # high ... low
    rgb = None
    for band, gain in zip(bands_low_high, reversed(list(gains))):
        term = F32(gain) * band
        rgb = term.astype(F32) if rgb is None else (rgb + term)
    raw = rgb
    if bug == "eq_no_clamp":
        return raw.astype(F32)
    return np.clip(raw, F32(0.0), F32(1.0)).astype(F32)


def crossover(src, crossovers, gains=(1.0, 1.0, 1.0), mode="split",
              bypass_gate=0.0, bug=None):
    """One frame. src: (H, W, 4) float32. crossovers: the dial values in
    cycles per frame width, any order. gains = (gain_low, gain_mid, gain_high).

    Returns (out0, [high, mid, ..., low]); every outlet has alpha 1 (FR-009).
    Split mode: out0 = high + mid + low accumulated in band order (FR-006),
    which telescopes to the input (FR-002) whatever the blur.
    EQ mode: out0 from eq_combine, clamped (FR-006).
    Bypass: the source on out0 and on every band outlet (G14).
    """
    h, w = src.shape[:2]
    if F32(bypass_gate) >= F32(0.5):
        out0 = src.astype(F32)
        return out0, [src[..., :3].astype(F32)] * len(crossovers)
    bands, low = ladder(src, crossovers, bug)
    if str(mode) == "eq":
        rgb = eq_combine(bands, low, gains, bug)
    else:
        rgb = None
        for band in list(bands) + [low]:
            rgb = band.astype(F32) if rgb is None else (rgb + band)
    out0 = np.zeros((h, w, 4), F32)
    out0[..., :3] = rgb
    out0[..., 3] = F32(1.0)
    bands_out = []
    for band in list(bands) + [low]:
        full = np.zeros((h, w, 4), F32)
        full[..., :3] = band
        full[..., 3] = F32(1.0)
        bands_out.append(full)
    return out0, bands_out


# ---------------------------------------------------------------------------------------------------------------
# Scheme A2 (T007, the shipped blur): a doubling Gaussian cascade, pass for pass as src/f_crossover/codebox_blur.gen
# (rendered per stage by src/f_crossover/stages.py). The exact-Gaussian mirror above stays the ground-truth
# interface; these functions model what the GPU stages do, including linear interpolation at the fractional taps.
# ---------------------------------------------------------------------------------------------------------------
N_STAGES = 3                                    # blur pix per level per axis (stages.N_STAGES); two cascade passes each
N_PASSES = 2 * N_STAGES


def stage_variances(total_var, j):
    """Stage j covers cascade passes 2j and 2j + 1: (pv_a, pv_b) = clamp(V - cum, 0, 4^(2j+1)) and the next
    clamp(V - cum - pv_a, 0, 4^(2j+2)), cum = 4 (4^(2j) - 1) / 3."""
    k = 2 * j
    cum = 4.0 * (4.0 ** k - 1.0) / 3.0
    pva = float(min(max(float(total_var) - cum, 0.0), 4.0 ** (k + 1)))
    pvb = float(min(max(float(total_var) - cum - pva, 0.0), 4.0 ** (k + 2)))
    return pva, pvb


def _refl(c):
    """The codebox's hand reflection r = 1 - abs(1 - mod(abs(c), 2)) (probe 2026-11-25: exact on both axes)."""
    c = np.asarray(c, F32)
    return (F32(1.0) - np.abs(F32(1.0) - np.mod(np.abs(c), F32(2.0)))).astype(F32)


def a2_pass(tex, pva, pvb, axis):
    """One blur pix: two cascade passes of variances pva, pvb along `axis` (1 = x / horizontal, 0 = y / vertical) as ONE
    sampled Gaussian of variance pva + pvb on the first pass's lattice (spacing sigma_a / 2, or 1 px when sigma_a <= 2),
    radius ceil(4 sigma_c / spacing). No variance (<= 1e-6) copies the input. Taps are read by bilinear interpolation
    (gpu_sim.sample), the edge by hand reflection."""
    pv = pva + pvb
    if pv <= 1e-6:
        return tex.astype(F32)
    h, w = tex.shape[:2]
    ps = F32(math.sqrt(pv))
    psa = F32(math.sqrt(max(pva, 0.0)))
    stp = F32(1.0) if float(psa) <= 2.0 else psa * F32(0.5)
    nrad = math.ceil(4.0 * float(ps) / float(stp))
    nx, ny = g.grid(h, w)[:2]
    acc = np.zeros(tex.shape, F32)
    wsum = F32(0.0)
    for i in range(-18, 19):
        if abs(i) > nrad:
            continue
        d = F32(i) * stp
        wt = F32(math.exp(-0.5 * float(d / ps) * float(d / ps)))
        if axis == 1:
            s = g.sample(tex, _refl(nx + d / F32(w)), ny, oob="clamp")
        else:
            s = g.sample(tex, nx, _refl(ny + d / F32(h)), oob="clamp")
        acc = (acc + wt * s).astype(F32)
        wsum = F32(wsum + wt)
    return (acc * (F32(1.0) / wsum)).astype(F32)


def a2_blur(tex, total_var, n_stages=N_STAGES):
    """A level: all horizontal stages, then all vertical stages (the passes commute)."""
    out = tex.astype(F32)
    for axis in (1, 0):
        for j in range(n_stages):
            pva, pvb = stage_variances(total_var, j)
            out = a2_pass(out, pva, pvb, axis)
    return out


def a2_sigmas(crossovers, width_px):
    """(sigma_hm, sigma_ml) as the codebox computes them (float32, min 0.5 cycles guard, 1 px floor)."""
    lo, hi = min(crossovers), max(crossovers)
    lo, hi = F32(max(lo, 0.5)), F32(max(hi, 0.5))
    s1 = F32(max(float(K_HALF * F32(width_px) / hi), 1.0))
    s2 = F32(max(float(K_HALF * F32(width_px) / lo), float(s1)))
    return s1, s2


def a2_ladder(src, crossovers, n_passes=N_STAGES):
    """The shipped chain up to the split stage: returns (level1, level2) as float32 RGBA arrays."""
    s1, s2 = a2_sigmas(crossovers, src.shape[1])
    lv1 = a2_blur(src, float(s1) * float(s1), n_passes)
    lv2 = a2_blur(lv1, float(s2) * float(s2) - float(s1) * float(s1), n_passes)
    return lv1, lv2


def split_stage(src, lv1, lv2, mode="split", gains=(1.0, 1.0, 1.0), bypass_gate=0.0, norm=0.0):
    """codebox_split.gen: returns the four outlets (out0 processed, low, mid, high: the dial order, 2026-11-26), RGBA float32.
    gains = (gain_low, gain_mid, gain_high). norm >= 0.5 adds 0.5 to the mid and high outlets."""
    if float(bypass_gate) >= 0.5:
        return [src.astype(F32)] * 4
    gl, gm, gh = (F32(x) for x in gains)
    hi = (src[..., :3] - lv1[..., :3]).astype(F32)
    mid = (lv1[..., :3] - lv2[..., :3]).astype(F32)
    low = lv2[..., :3].astype(F32)
    if str(mode) == "eq":
        o0 = np.clip(gh * hi + gm * mid + gl * low, F32(0.0), F32(1.0)).astype(F32)
    else:
        o0 = ((hi + mid) + low).astype(F32)
    # The gains scale the band outlets in both modes (2026-11-26); mode only picks out0 (computed above from the raw bands)
    hi, mid, low = (gh * hi).astype(F32), (gm * mid).astype(F32), (gl * low).astype(F32)
    if float(norm) >= 0.5:
        hi, mid = (hi + F32(0.5)).astype(F32), (mid + F32(0.5)).astype(F32)
    outs = []
    for rgb in (o0, low, mid, hi):
        t = np.ones(src.shape[:2] + (4,), F32)
        t[..., :3] = rgb
        outs.append(t)
    return outs


def crossover_a2(src, crossovers, mode="split", gains=(1.0, 1.0, 1.0), bypass_gate=0.0, n_passes=N_STAGES, norm=0.0):
    """One frame of the shipped module: [out0, low, mid, high]."""
    if float(bypass_gate) >= 0.5:
        return [src.astype(F32)] * 4
    lv1, lv2 = a2_ladder(src, crossovers, n_passes)
    return split_stage(src, lv1, lv2, mode, gains, bypass_gate, norm)
