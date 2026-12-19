"""
test_gradmix.py -- tier-1 NumPy mirror tests for the future f_gradmix module (.specify/stable/f_gradmix/spec.md, tasks.md T002).
No codebox exists yet; the mirror (gradmix_mirror.py) is the arithmetic a codebox author translates.

Ground truth is independent of the mirror's solve: a known solution pushed through the discrete Laplacian, the defining
equation checked with plain np.roll differences, closed forms for constant weights.

  - FR-004 / story 1: weight 1 gives A, weight 0 gives B, a constant weight gives the plain mix (the correction is zero).
  - The Poisson solve: a known zero-mean periodic field c, rhs = laplacian(c), solve(rhs) returns c.
  - FR-003: at full size (grid = picture size) the output O satisfies laplacian(O) = div(w grad A + (1 - w) grad B) at every
    point (forward-difference gradient, backward-difference divergence), and mean(O) = mean(plain mix).
  - Story 1 step case: a half-frame weight step; the brightness jump across the weight edge is a fraction of the plain mix's,
    and away from the edge the output keeps each picture's structure (its gradient matches the picture's).
  - Story 3: Mix 0 is the plain mix, 100 the full result, 50 the midpoint.
  - Story 4: Color luma keeps the plain mix's chroma exactly and equals Color channel on gray pictures; Edge wrap is
    translation-equivariant (roll the inputs, the output rolls), Edge mirror is not and differs from wrap on non-periodic
    pictures; a constant weight gives the plain mix in both.
  - Soft 256 route (spec D2): at render 512 the 256-grid result is closer to the full-size rebuild than the plain mix is.
  - FR-007: the output is within 0..1, alpha 1; finite on flat, zero and impulse inputs.
  - Mutation: the continuous product rule (no one-cell shift) must break the FR-003 identity.

Tolerances: IDENT_TOL for identities in float32 (set at the first run); the step-case ratios are EMPIRICAL (recorded in
tasks.md), not closed forms.

Run through tests/run.sh only (the system python3 has no numpy).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

from gradmix_mirror import (F32, correction, stage_mind, stage_minw, stage_rhs, stage_solve_chain, stage_out, stage_seam, div_bwd, gradmix, grad_fwd, laplacian, luma, magnify, minify, poisson,
                            rhs_of)

IDENT_TOL = 2e-5


def smooth_field(n, seed, k=(3, 6), channels=3):
    """A smooth periodic float32 picture in 0..1: a few low Fourier modes with random phases, per channel."""
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:n, 0:n] / n
    out = np.zeros((n, n, channels), np.float64)
    for ch in range(channels):
        for _ in range(6):
            kx, ky = rng.integers(0, k[1] + 1, 2)
            out[..., ch] += rng.normal() * np.cos(2 * np.pi * (kx * x + ky * y) + rng.uniform(0, 2 * np.pi))
        lo, hi = out[..., ch].min(), out[..., ch].max()
        out[..., ch] = (out[..., ch] - lo) / max(hi - lo, 1e-9)
    return out.astype(F32)


def detailed(n, seed):
    """Smooth modes plus bars and a checker: not periodic, with sharp edges (the spike's gradient/bars flavor)."""
    base = smooth_field(n, seed)
    x = (np.arange(n)[None, :] * 7 // n) % 2
    bars = np.repeat(np.repeat(x[..., None], n, 0), 3, -1).astype(F32)                      # (n, n, 3)
    bars[n // 2:] = (((np.arange(n)[None, :] // 8) + (np.arange(n)[n // 2:, None] // 8)) % 2)[..., None]
    return np.clip(0.5 * base + 0.5 * bars, 0, 1).astype(F32)


def ramp(n, axis):
    r = np.linspace(0, 1, n, dtype=F32)
    img = np.tile(r[None, :], (n, 1)) if axis == 1 else np.tile(r[:, None], (1, n))
    return np.stack([img, 1 - img, 0.5 * img], -1).astype(F32)


def weight(n, seed):
    return smooth_field(n, seed, channels=1)[..., 0]


def test_constant_weights():
    n = 64
    A, B = smooth_field(n, 1), smooth_field(n, 2)
    one = gradmix(A, B, np.ones((n, n), F32), n=n, raw=True)[..., :3]
    zero = gradmix(A, B, np.zeros((n, n), F32), n=n, raw=True)[..., :3]
    half = gradmix(A, B, np.full((n, n), 0.37, F32), n=n, raw=True)[..., :3]
    check("weight 1 is picture A", float(np.abs(one - A).max()), IDENT_TOL)
    check("weight 0 is picture B", float(np.abs(zero - B).max()), IDENT_TOL)
    check("constant weight 0.37 is the plain mix", float(np.abs(half - (B + (A - B) * F32(0.37))).max()), IDENT_TOL)
    none = gradmix(A, B, None, n=n, raw=True)[..., :3]
    check("no weight map is the 0.5 mix", float(np.abs(none - (A + B) / 2).max()), IDENT_TOL)


def test_poisson_known_solution():
    n = 64
    c = smooth_field(n, 3, channels=1)[..., 0]
    c = c - c.mean()
    got = poisson(laplacian(c))
    check("solve(laplacian(c)) returns the zero-mean c", float(np.abs(got - c).max()), 1e-4)
    check("the solution has mean 0", abs(float(got.mean())), 1e-6)
    d = smooth_field(n, 4)
    d = d - d.mean((0, 1))
    got3 = poisson(np.stack([laplacian(d[..., k]) for k in range(3)], -1))
    check("three channels at once", float(np.abs(got3 - d).max()), 1e-4)


def full_size_identity(A, B, w, shifted=True):
    """The residual of laplacian(O) = div(w grad A + (1 - w) grad B) for the output at grid = size."""
    n = A.shape[0]
    O = gradmix(A, B, w, n=n, raw=True, shifted=shifted)[..., :3]
    gax, gay = grad_fwd(A)
    gbx, gby = grad_fwd(B)
    wk = w[..., None]
    target = div_bwd(wk * gax + (1 - wk) * gbx, wk * gay + (1 - wk) * gby)
    lap = np.stack([laplacian(O[..., k]) for k in range(3)], -1)
    mixed = B + (A - B) * wk
    return float(np.abs(lap - target).max()), float(np.abs(O.mean((0, 1)) - mixed.mean((0, 1))).max())


def test_rebuild_identity():
    n = 64
    A, B, w = smooth_field(n, 5), detailed(n, 6), weight(n, 7)
    res, dmean = full_size_identity(A, B, w)
    check("laplacian(output) equals div of the mixed gradient (FR-003)", res, 5e-4)
    check("output keeps the plain mix's mean (FR-003)", dmean, 1e-5)
    mut, _ = full_size_identity(A, B, w, shifted=False)
    note("the identity residual, exact form against the mutation (no one-cell shift)", (res, mut))
    if not mut > 20 * max(res, 1e-6):
        raise AssertionError(f"mutation survived: residual {mut:.2e} against {res:.2e}")


def test_step_edge():
    n = 64
    A, B = smooth_field(n, 8), smooth_field(n, 9)
    w = np.zeros((n, n), F32)
    w[:, 16:48] = 1.0                       # A in the middle band, B outside: edges at columns 16 and 48 (periodic)
    O = gradmix(A, B, w, n=n, raw=True)[..., :3]
    M = B + (A - B) * w[..., None]
    jump = lambda img, x: float(np.abs(img[:, x] - img[:, x - 1]).mean())
    jo, jm = np.mean([jump(O, 16), jump(O, 48)]), np.mean([jump(M, 16), jump(M, 48)])
    note("mean jump across the weight edges: output, plain mix", (round(jo, 4), round(jm, 4)))
    check("the output's jump across the weight edge is a fraction of the plain mix's", jo / jm, 0.5)
    # away from the edges the output has each picture's structure: its gradient matches the picture's
    gx = lambda img: np.roll(img, -1, 1) - img
    inner = (slice(None), slice(24, 40))
    outer = (slice(None), np.r_[2:10, 54:62])
    ga = float(np.abs(gx(A)[inner]).mean())
    gb = float(np.abs(gx(B)[outer]).mean())
    ea = float(np.abs(gx(O)[inner] - gx(A)[inner]).mean())
    eb = float(np.abs(gx(O)[outer] - gx(B)[outer]).mean())
    note("gradient error relative to the picture's own gradient, A band and B region", (round(ea / ga, 3), round(eb / gb, 3)))
    check("A band keeps A's structure", ea / ga, 0.35)
    check("B region keeps B's structure", eb / gb, 0.35)


def test_mix_control():
    n = 64
    A, B, w = smooth_field(n, 10), smooth_field(n, 11), weight(n, 12)
    full = gradmix(A, B, w, n=n, raw=True)[..., :3]
    m0 = gradmix(A, B, w, mix_pct=0, n=n, raw=True)[..., :3]
    m50 = gradmix(A, B, w, mix_pct=50, n=n, raw=True)[..., :3]
    plain = B + (A - B) * w[..., None]
    check("Mix 0 is the plain mix", float(np.abs(m0 - plain).max()), IDENT_TOL)
    check("Mix 50 is the midpoint", float(np.abs(m50 - (plain + full) / 2).max()), IDENT_TOL)
    check("the full result differs from the plain mix where the weight varies", 0.0 if float(np.abs(full - plain).max()) > 1e-3 else 1.0, 0.0)


def test_color_and_edge():
    n = 64
    A, B, w = detailed(n, 13), smooth_field(n, 14), weight(n, 15)
    plain = B + (A - B) * w[..., None]
    L = gradmix(A, B, w, color="luma", n=n, raw=True)[..., :3]
    chroma = lambda img: img - luma(img)[..., None]
    check("Color luma keeps the plain mix's chroma", float(np.abs(chroma(L) - chroma(plain)).max()), 1e-5)
    g = smooth_field(n, 16, channels=1)
    Ag, Bg = np.repeat(g, 3, -1), np.repeat(smooth_field(n, 17, channels=1), 3, -1)
    ch = gradmix(Ag, Bg, w, color="channel", n=n, raw=True)[..., :3]
    lu = gradmix(Ag, Bg, w, color="luma", n=n, raw=True)[..., :3]
    check("on gray pictures Color luma equals Color channel", float(np.abs(ch - lu).max()), 1e-5)
    # Edge wrap is translation-equivariant; mirror is not
    A2, B2, w2 = ramp(n, 1), ramp(n, 0), weight(n, 18)
    k = 11
    sh = lambda x: np.roll(x, k, 1)
    wrap = gradmix(A2, B2, w2, edge="wrap", n=n, raw=True)
    wrap_sh = gradmix(sh(A2), sh(B2), sh(w2), edge="wrap", n=n, raw=True)
    check("Edge wrap is translation-equivariant", float(np.abs(sh(wrap) - wrap_sh).max()), 1e-4)
    mir = gradmix(A2, B2, w2, edge="mirror", n=n, raw=True)
    mir_sh = gradmix(sh(A2), sh(B2), sh(w2), edge="mirror", n=n, raw=True)
    d_equiv = float(np.abs(sh(mir) - mir_sh).max())
    d_modes = float(np.abs(mir - wrap).max())
    note("mirror: translation difference, mirror against wrap on ramps", (round(d_equiv, 4), round(d_modes, 4)))
    check("Edge mirror is not translation-equivariant (it has a frame edge)", 0.0 if d_equiv > 1e-3 else 1.0, 0.0)
    check("Edge mirror differs from wrap on non-periodic pictures", 0.0 if d_modes > 1e-3 else 1.0, 0.0)
    for edge in ("wrap", "mirror"):
        c = gradmix(A2, B2, np.full((n, n), 0.6, F32), edge=edge, n=n, raw=True)[..., :3]
        check(f"constant weight is the plain mix in {edge}", float(np.abs(c - (B2 + (A2 - B2) * F32(0.6))).max()), IDENT_TOL)


def test_soft_route():
    """Pictures with real 512-level detail (bars and a checker 8 texels wide) and a weight with a hard step plus smooth modes,
    so the 256 route has something to lose; an earlier version used 2 x 2 blocks of a 256 picture and measured nothing."""
    n_r, n_g = 512, 256
    A, B = detailed(n_r, 19), smooth_field(n_r, 20)
    step_w = np.clip(0.5 * weight(n_r, 21) + 0.5 * (np.arange(n_r)[None, :] > n_r // 2), 0, 1).astype(F32) * np.ones((n_r, 1), F32)
    pf = smooth_field(n_r, 25, k=(8, 24), channels=1)[..., 0]                         # patches like a rivalry dominance map
    t = np.clip((pf - 0.4) / 0.2, 0, 1)
    patchy_w = (t * t * (3 - 2 * t)).astype(F32)
    for name, w in (("step and smooth modes", step_w), ("patches", patchy_w)):
        soft = gradmix(A, B, w, n=n_g, raw=True)[..., :3]
        full = gradmix(A, B, w, n=n_r, raw=True)[..., :3]
        plain = B + (A - B) * w[..., None]
        es, ep = float(np.abs(soft - full).mean()), float(np.abs(plain - full).mean())
        note(f"render 512, weight {name}: mean abs distance to the full-size rebuild, soft 256 route and plain mix",
             (round(es, 4), round(ep, 4)))
        note(f"share of the full correction the soft route recovers ({name})", round(1 - es / ep, 3))
        check(f"the soft 256 route is closer to the full rebuild than the plain mix ({name})", es / ep, 1.0)


def test_soft_route_larger_ratio():
    """The same patches at render 1024 (grid 256: 4 x reduction; 1080p is about 4 x vertically and 7.5 x across, which this
    does not cover). A record, with one loose check that the route still helps."""
    n_r, n_g = 1024, 256
    A, B = detailed(n_r, 26), smooth_field(n_r, 27)
    pf = smooth_field(n_r, 28, k=(8, 24), channels=1)[..., 0]
    t = np.clip((pf - 0.4) / 0.2, 0, 1)
    w = (t * t * (3 - 2 * t)).astype(F32)
    soft = gradmix(A, B, w, n=n_g, raw=True)[..., :3]
    full = gradmix(A, B, w, n=n_r, raw=True)[..., :3]
    plain = B + (A - B) * w[..., None]
    es, ep = float(np.abs(soft - full).mean()), float(np.abs(plain - full).mean())
    note("render 1024, patches: mean abs distance to the full-size rebuild, soft 256 route and plain mix", (round(es, 4), round(ep, 4)))
    note("share of the full correction the soft route recovers at 4 x reduction", round(1 - es / ep, 3))
    check("at 4 x reduction the soft route is still closer to the full rebuild than the plain mix", es / ep, 1.0)


def test_stage_pipeline_equals_module():
    """The codebox stages written out (mind, minw, rhs, packed solve chain, out) reproduce gradmix() for Wrap, so the bench
    can compare each GPU stage with one of these functions. Color luma and Mix included."""
    for n_r, n_g in ((64, 64), (128, 64)):
        A, B, w = detailed(n_r, 30), smooth_field(n_r, 31), weight(n_r, 32)
        cgrid = stage_solve_chain(stage_rhs(stage_mind(A, B, n_g), stage_minw(w, n_g)))
        for color in ("channel", "luma"):
            for mixp in (100.0, 40.0):
                want = gradmix(A, B, w, mix_pct=mixp, color=color, edge="wrap", n=n_g)
                got = stage_out(A, B, w, cgrid, color, mixp)
                check(f"stages equal the module (render {n_r}, grid {n_g}, {color}, mix {mixp:g})", float(np.abs(got - want).max()), 2e-5)


def test_seam_stage_and_rivalry_weight_grid():
    """f_rivalry's Seamless mode (D4): the weight on the grid is rivalry's weight at the grid centers, the view's picture is the
    plain mix, and the seam stage adds the correction. With wgrid given, the module's picture equals stage_seam(view, c)."""
    n_r, n_g = 128, 64
    A, B = detailed(n_r, 33), smooth_field(n_r, 34)
    w = weight(n_r, 35)
    wgrid = weight(n_g, 36)                                  # stands for rivalry's weight at the grid centers: any (n, n) map
    cgrid = stage_solve_chain(stage_rhs(stage_mind(A, B, n_g), wgrid))
    view = B + (A - B) * w[..., None]
    for color in ("channel", "luma"):
        want = gradmix(A, B, w, color=color, edge="wrap", n=n_g, wgrid=wgrid)
        got = stage_seam(view, cgrid, color)
        check(f"the seam stage on the view's picture equals the solve with a given grid weight ({color})", float(np.abs(got - want).max()), 2e-5)
    off = stage_seam(view, cgrid, seamless=False)
    check("seamless off is the view's picture", float(np.abs(off[..., :3] - np.clip(view, 0, 1)).max()), IDENT_TOL)
    byp = stage_seam(view, cgrid, bypass=True)
    check("bypass blacks the picture, alpha 1", float(np.abs(byp[..., :3]).max() + np.abs(byp[..., 3] - 1).max()), 0.0)
    # the identities still hold when the grid weight is a constant (any wgrid equal to the box average of a constant w)
    for const in (0.0, 1.0, 0.37):
        wc = np.full((n_r, n_r), const, F32)
        o = gradmix(A, B, wc, n=n_g, raw=True, wgrid=np.full((n_g, n_g), const, F32))[..., :3]
        check(f"constant grid weight {const} gives the plain mix", float(np.abs(o - (B + (A - B) * F32(const))).max()), IDENT_TOL)


def test_range_and_finite():
    n = 64
    A, B, w = detailed(n, 22), detailed(n, 23), weight(n, 24)
    o = gradmix(A, B, w, n=n)
    check("output within 0..1", float(max(-o.min(), o.max() - 1, 0)), 0.0)
    check("alpha 1", float(np.abs(o[..., 3] - 1).max()), 0.0)
    flat = np.full((n, n, 3), 0.5, F32)
    imp = np.zeros((n, n, 3), F32)
    imp[n // 2, n // 2] = 1
    for name, (a, b, ww) in {"flat": (flat, flat, w), "zero": (np.zeros_like(flat),) * 2 + (w,), "impulse": (imp, flat, w)}.items():
        r = gradmix(a, b, ww, n=n, raw=True)
        check(f"finite on {name}", 0.0 if np.isfinite(r).all() else 1.0, 0.0)
    # sizes: a render that is not a multiple of the grid is refused, not silently resampled
    try:
        minify(np.zeros((100, 100), F32), 64)
        raise AssertionError("a non-multiple size was accepted")
    except ValueError:
        pass


if __name__ == "__main__":
    sys.exit(run(globals()))
