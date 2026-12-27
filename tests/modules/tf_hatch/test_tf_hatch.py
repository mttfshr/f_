"""
test_tf_hatch.py -- Tier-1 for f_tf_hatch v2 (streamline renderer), Phase 0.
Spec .specify/stable/f_tf_hatch/spec.md; Strokes are drawn as shapes since 2026-12-27.

Synthetic encoded-tensor fields with KNOWN coherence and axis: strokes must follow the axis, shorten where it is
unclear, keep Length, Width and Density separate, and stay black where there is no structure.

Run:  tests/run.sh tests/modules/tf_hatch/test_tf_hatch.py -q
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
from harness import note as _note  # noqa: E402
from tf_hatch_mirror import F32, PRE_F, chain, prefilter_size, stage_e1, stage_e2, stage_prefilter  # noqa: E402
from tf_hatch_mirror import stroke_geometry  # noqa: E402


def note(msg):
    """One-string note: the harness's note() takes (label, value)."""
    _note("measured", msg)


H = W = 128
STRENGTH = 100.0
TR = 0.01                       # tensor trace in J units -> encoded trace = 1.0 at strength 100


# ------------------------------------------------------------- fixtures ---

def _tex_from_J(Jxx, Jxy, Jyy, strength=STRENGTH):
    tex = np.zeros(Jxx.shape + (4,), F32)
    tex[..., 0] = (Jxx * strength).astype(F32)
    tex[..., 1] = (Jxy * strength * F32(0.5) + F32(0.5)).astype(F32)
    tex[..., 2] = (Jyy * strength).astype(F32)
    tex[..., 3] = F32(1.0)
    return tex


def field(along_deg, coh, tr=TR):
    """Tensor texture whose ALONG axis is `along_deg` (degrees, scalar or (H, W))
    and whose coherence is `coh` (scalar or (H, W)): J = tr [ (1-c)/2 I + c g g^T ],
    g = the gradient direction = along + 90 deg."""
    a = np.deg2rad(np.broadcast_to(np.asarray(along_deg, np.float64), (H, W)))
    c = np.broadcast_to(np.asarray(coh, np.float64), (H, W))
    t = np.broadcast_to(np.asarray(tr, np.float64), (H, W))
    gx, gy = np.cos(a + np.pi / 2), np.sin(a + np.pi / 2)
    Jxx = t * ((1 - c) / 2 + c * gx * gx)
    Jxy = t * (c * gx * gy)
    Jyy = t * ((1 - c) / 2 + c * gy * gy)
    return _tex_from_J(Jxx.astype(F32), Jxy.astype(F32), Jyy.astype(F32))


def _xy():
    cy, cx = np.meshgrid(np.arange(H, dtype=np.float64), np.arange(W, dtype=np.float64), indexing="ij")
    return cx + 0.5, cy + 0.5


def lum(out):
    return np.asarray(out[0][..., 0], np.float64)


# ------------------------------------------------------------------ strokes ---
# 128 x 128 renders. Width 0.02 (grain ~0.72) so a stroke is a few pixels wide at this size.
W_ = 0.72


def e2(tex, **kw):
    kw.setdefault("grain", W_)
    return stage_e2(stage_e1(tex, aux_mode="unsigned_nearest"), **kw)


def lit(a2):
    return float((a2[..., 2] > 0.5).mean())


def run_lengths(img):
    """Mean unbroken lit run along x and along y, pixels."""
    out = []
    for a in (img > 0.5, (img > 0.5).T):
        starts = a[:, 1:] & ~a[:, :-1]
        out.append(float(a.sum()) / max(int(starts.sum() + a[:, 0].sum()), 1))
    return out


def test_strokes_follow_the_axis():
    for deg in (0.0, 90.0):
        rx, ry = run_lengths(e2(field(deg, 1.0))[..., 2])
        along, across = (rx, ry) if deg == 0.0 else (ry, rx)
        note(f"axis {deg}: lit run along {along:.1f} px, across {across:.1f} px")
        check(f"axis {deg}: strokes are >= 3x longer along than across", 0.0 if along >= 3 * across else 1.0, 0.0)


def test_strokes_shorten_where_direction_is_unclear():
    a = run_lengths(e2(field(0.0, 1.0), length=0.8)[..., 2])[0]
    b = run_lengths(e2(field(0.0, 0.05), length=0.8)[..., 2])[0]
    note(f"lit run along x: coherence 1 = {a:.1f} px, coherence 0.05 = {b:.1f} px")
    check("an unclear direction gives much shorter marks", 0.0 if b < 0.6 * a else 1.0, 0.0)


def test_length_and_width():
    f = field(0.0, 1.0)
    short, long = (run_lengths(e2(f, length=v)[..., 2])[0] for v in (0.1, 0.8))
    check("Length lengthens the marks", 0.0 if long > 2 * short else 1.0, 0.0)
    thin, fat = (run_lengths(e2(f, grain=v)[..., 2])[1] for v in (0.6, 1.0))
    check("Width thickens them", 0.0 if fat > 1.5 * thin else 1.0, 0.0)
    dots = e2(f, length=0.0, grain=1.0)[..., 2]
    rx, ry = run_lengths(dots)
    check("Length 0 still draws", 0.0 if (dots > 0.5).mean() > 0.1 else 1.0, 0.0)
    check("Length 0 marks are about as long as wide", 0.0 if rx < 2 * ry else rx / ry, 0.0)


def test_density_sets_coverage_and_length_does_not():
    f = field(30.0, 1.0)
    cov = [lit(e2(f, density=d)) for d in (0.1, 0.5, 0.9)]
    by_len = [lit(e2(f, length=v)) for v in (0.2, 0.5, 1.0)]
    note(f"lit share by Density {[round(c, 2) for c in cov]}; by Length {[round(c, 2) for c in by_len]}")
    check("Density raises coverage", 0.0 if cov[0] < cov[1] < cov[2] else 1.0, 0.0)
    check("Length leaves coverage about the same", 0.0 if max(by_len) - min(by_len) < 0.15 else 1.0, 0.0)


def test_strokes_are_shapes_not_sums():
    a2 = e2(field(0.0, 1.0), density=1.0, length=1.0)
    check("ink never passes 1 however many strokes overlap", float(max(a2[..., 0].max() - 1.0, 0.0)), 0.0)
    check("ink never passes coverage", float((a2[..., 0] - a2[..., 2]).max()), 1e-6)


def test_enough_steps():
    """Only 2 x 2 cells are checked per step: the step count the shader derives must lose almost nothing."""
    import tf_hatch_mirror as m
    f, a = field(30.0, 1.0), None
    a = e2(f, length=1.0, density=0.9, grain=0.5)
    keep = m.STEPS_MIN
    m.STEPS_MIN = 40
    try:
        fine = e2(f, length=1.0, density=0.9, grain=0.5)
    finally:
        m.STEPS_MIN = keep
    frac = float((np.abs(a[..., 2] - fine[..., 2]) > 0.2).mean())
    note(f"pixels that change with 40 steps: {frac:.4f}; geometry {stroke_geometry(H, 1.0, 0.5, 0.9)}")
    check("<= 1% of pixels change", 0.0 if frac <= 0.01 else frac, 0.0)


def test_contrast_and_line():
    f = field(0.0, 1.0)
    flat, varied = lum(chain(f, grain=W_, contrast=0.0)), lum(chain(f, grain=W_, contrast=1.0))
    inside = flat > 0.99
    check("Contrast 0: every stroke is white", 0.0 if inside.mean() > 0.2 else 1.0, 0.0)
    check("Contrast 1: each stroke its own gray", 0.0 if varied[inside].std() > 0.15 else 1.0, 0.0)
    soft, hard = lum(chain(f, grain=W_, contrast=1.0)), lum(chain(f, grain=W_, contrast=1.0, line=1.0))
    mid = [float(((v > 0.15) & (v < 0.85)).mean()) for v in (soft, hard)]
    check("Line 1 is mostly black and white", 0.0 if mid[1] < 0.5 * mid[0] else 1.0, 0.0)


def test_coherence_floor():
    f = field(0.0, 0.3)
    check("Coh Floor above the coherence: black", float(lum(chain(f, coh_floor=0.6)).max()), 1e-7)
    check("Coh Floor below it: unchanged",
          float(np.abs(lum(chain(f, coh_floor=0.1)) - lum(chain(f))).max()), 1e-6)


def test_brush_texture():
    """A brush that is black in its right half draws shorter marks than a white one; a black brush draws nothing."""
    f = field(0.0, 1.0)
    white = np.ones((32, 32, 4), F32)
    half = white.copy()
    half[:, 16:, :3] = 0.0
    a, b = e2(f, texture=white, length=0.8), e2(f, texture=half, length=0.8)
    check("half brush covers about half as much", 0.0 if 0.3 < lit(b) / lit(a) < 0.75 else lit(b) / lit(a), 0.0)
    v, u = (np.mgrid[0:64, 0:64].astype(F32) + 0.5) / 32 - 1
    ring = np.ones((64, 64, 4), F32)
    ring[..., :3] = ((np.hypot(u, v) < 0.95) & (np.hypot(u, v) > 0.55)).astype(F32)[..., None]
    disc = ring.copy()
    disc[..., :3] = (np.hypot(u, v) < 0.95).astype(F32)[..., None]
    kw = dict(length=0.0, grain=1.0, density=0.2)
    ratio = lit(e2(f, texture=ring, **kw)) / lit(e2(f, texture=disc, **kw))
    check("a ring brush keeps its hole at Length 0", 0.0 if ratio < 0.85 else ratio, 0.0)
    black = white.copy()
    black[..., :3] = 0.0
    check("black brush draws nothing", float(e2(f, texture=black)[..., 2].max()), 0.0)


def test_presence_blanks_weak_trace_only():
    tr = np.where(np.arange(W)[None, :] < W // 2, 0.0004, TR) * np.ones((H, 1))
    tex = field(20.0, 0.9, tr=tr)
    o_floor, o_free = lum(chain(tex, floor=0.5)), lum(chain(tex, floor=0.0))
    check("floor: weak half black", float(np.abs(o_floor[:, : W // 2 - 2]).max()), 1e-7)
    check("floor: strong half unchanged", float(np.abs(o_floor[:, W // 2 + 2:] - o_free[:, W // 2 + 2:]).max()), 1e-6)
    check("floor 0: weak half is drawn", 0.0 if o_free[:, : W // 2 - 2].max() > 0.2 else 1.0, 0.0)


def test_neutral_and_bypass():
    neutral = np.zeros((H, W, 4), F32)
    neutral[..., 1] = 0.5
    neutral[..., 3] = 1.0
    o = chain(neutral)
    check("neutral tensor -> black", float(np.abs(o[0][..., :3]).max()), 1e-7)
    check("outlet alpha is 1", float(np.abs(o[0][..., 3] - 1.0).max()), 0.0)
    ob = chain(field(0.0, 1.0), bypass=1.0)
    check("bypass -> black (both outlets)", float(max(np.abs(ob[0][..., :3]).max(), np.abs(ob[1][..., :3]).max())), 1e-7)


# ------------------------------------------------------------------ the texture pre-stage (2026-10-30)

def _rand_rgba(h, w, seed):
    t = np.random.default_rng(seed).random((h, w, 4)).astype(F32)
    t[..., 3] = 1.0
    return t


def _block_mean(img, f):
    h, w = img.shape[:2]
    return img.astype(np.float64).reshape(h // f, f, w // f, f, 4).mean(axis=(1, 3))


def test_19_prefilter_is_the_block_mean_for_16_9_and_1_1():
    for h, w in ((144, 256), (128, 128), (36, 64)):
        src = _rand_rgba(h, w, 1)
        ow, oh = prefilter_size(w, h)
        out = stage_prefilter(src, ow, oh)
        check(f"{w}x{h}: output is {w // PRE_F}x{h // PRE_F} (the aspect follows the render)",
              abs(out.shape[1] - w // PRE_F) + abs(out.shape[0] - h // PRE_F), 0)
        check(f"{w}x{h}: max error vs the NumPy block mean", float(np.abs(out - _block_mean(src, PRE_F)).max()), 1e-6)
    # discriminating: one point sample per output texel (a plain downscale) is nowhere near the block mean
    src = _rand_rgba(144, 256, 2)
    err = float(np.abs(src[1::PRE_F, 1::PRE_F] - _block_mean(src, PRE_F)).max())
    note(f"a single point sample per texel is {err:.2f} from the block mean on white noise")
    check("the 1e-6 tolerance would catch a point sample", 0.0 if err > 0.1 else 1.0, 0.0)


def test_20_prefilter_handles_sizes_the_factor_does_not_divide():
    for h, w in ((150, 250), (768, 1366)):
        ow, oh = prefilter_size(w, h)
        out = stage_prefilter(np.full((h, w, 4), 0.37, F32), ow, oh)
        check(f"{w}x{h} -> {ow}x{oh}: a constant stays constant", float(np.abs(out - 0.37).max()), 1e-6)
        src = _rand_rgba(h, w, 3)
        out = stage_prefilter(src, ow, oh)
        check(f"{w}x{h}: the mean is preserved", abs(float(out.mean()) - float(src.mean())), 5e-3)
    check("1366x768 -> 341x192", abs(prefilter_size(1366, 768)[0] - 341) + abs(prefilter_size(1366, 768)[1] - 192), 0)
    check("a render smaller than the factor still gets a 1x1 pre-stage", abs(prefilter_size(3, 2)[0] - 1) + abs(prefilter_size(3, 2)[1] - 1), 0)


def test_21_prefilter_with_factor_1_is_the_identity():
    src = _rand_rgba(36, 64, 4)
    out = stage_prefilter(src, 64, 36, f=1)
    check("factor 1: output equals the input exactly", float(np.abs(out - src).max()), 0.0)


def test_22_chain_applies_the_prefilter():
    tex, T = field(0.0, 1.0), _rand_rgba(H, W, 0)
    ow, oh = prefilter_size(W, H)
    default = chain(tex, texture=T)
    explicit = chain(tex, texture=stage_prefilter(T, ow, oh), prefilter=1)
    off = chain(tex, texture=T, prefilter=1)
    check("chain's default = an explicit pre-stage then E2", float(np.abs(default[1] - explicit[1]).max()), 0.0)
    check("the pre-stage changes the result for fine noise", 0.0 if float(np.abs(default[1] - off[1]).max()) > 1e-3 else 1.0, 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
