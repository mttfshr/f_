"""
test_sirds.py -- tier-1 NumPy mirror of the f_sirds 13-stage strip stereogram chain
(src/f_sirds/codebox_stage0.gen + codebox_stage_n.gen, stages 1..12, strip_width = 1/13).

Ground truth. The main check builds the stereogram itself, column by column from the left (each pixel copies the
finished picture one repeat to its left), which is not how the codebox works; the chain must give the same picture.
It uses the codebox's luma weights (0.299, 0.587, 0.114), which the doc does not state. The others are independent:

  - Stage 0 tiles the pattern with period strip_width = 1/13 (doc, Architecture); at texture width 52 (4 texels per
    strip) the tile is the columns {6, 19, 32, 45}, derived by index arithmetic.
  - Depth zero or unconnected: the flat tiled pattern, so the whole chain equals stage 0.
  - Bypass (the stages' Param): every stage passes through, so the output is stage 0.
  - Strip 0 is never displaced.

Scope and limits: float32 mirror of the float32 outlet; char quantization is not modelled;
the GPU's 8-bit interpolation weights on fractional reads are a tier-2 concern; texture
width is a multiple of 13 throughout, which keeps the step gates off ties.

Run:  tests/run.sh tests/modules/sirds/test_sirds.py
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
import gpu_sim as g  # noqa: E402
from sirds_mirror import F32, NUM_STRIPS, STRIP_WIDTH, sirds_chain, stage0, stage_n  # noqa: E402

W = 52            # 4 texels per strip
H = 13
SW = float(STRIP_WIDTH)
TILE_COLS = (6, 19, 32, 45)   # out[i mod 4] from the doc's tiling formula, W = 52


def rand_tex(seed, gray=False, n_w=W, n_h=H):
    t = np.random.default_rng(seed).random((n_h, n_w, 4)).astype(F32)
    if gray:
        t[..., 1] = t[..., 0]
        t[..., 2] = t[..., 0]
    t[..., 3] = 1.0
    return t


def x_ramp_tex(a0, b0):
    """Grayscale ramp in x (bilinear reads exactly linear); value = a0 + b0 * norm.x."""
    nx, _, _, _ = g.grid(H, W)
    v = (F32(a0) + F32(b0) * nx).astype(F32)
    t = np.zeros((H, W, 4), F32)
    t[..., 0] = v
    t[..., 1] = v
    t[..., 2] = v
    t[..., 3] = 1
    return t


def pattern_ramp():
    """Pattern: R,G,B are x-ramps (bilinear exactly linear on them)."""
    nx, _, _, _ = g.grid(H, W)
    t = g.texture(H, W)
    t[..., 0] = F32(0.1) + F32(0.7) * nx
    t[..., 1] = F32(0.2) + F32(0.5) * nx
    t[..., 2] = F32(0.3) + F32(0.4) * nx
    t[..., 3] = 1
    return t


# --- independent scalar reference ---------------------------------------------------------

def ref_bilinear(tex, u, v):
    """Scalar float64 bilinear readback, texel-centre, clamp-to-edge (the gpu_sim model)."""
    h, w = tex.shape[:2]
    x = u * w - 0.5
    y = v * h - 0.5
    x0 = int(np.floor(x))
    y0 = int(np.floor(y))
    fx = x - x0
    fy = y - y0
    ic = lambda i, n: min(max(i, 0), n - 1)
    out = []
    for c in range(4):
        top = (tex[ic(y0, h), ic(x0, w)][c] * (1 - fx)
               + tex[ic(y0, h), ic(x0 + 1, w)][c] * fx)
        bot = (tex[ic(y0 + 1, h), ic(x0, w)][c] * (1 - fx)
               + tex[ic(y0 + 1, h), ic(x0 + 1, w)][c] * fx)
        out.append(top * (1 - fy) + bot * fy)
    return out


def ref_tile(pattern):
    """The stage-0 tiled image in float64, from the doc's tiling formula by index arithmetic: output texel i reads
    pattern texel TILE_COLS[i mod 4] (width 52 = 4 texels per strip). Not the mirror's stage0."""
    t = np.zeros((H, W, 4))
    for i in range(4):
        t[:, i::4] = pattern[:, TILE_COLS[i]:TILE_COLS[i] + 1].astype(np.float64)
    return t


def ref_left_to_right(pattern, depth, depth_factor, luma=(0.299, 0.587, 0.114)):
    """The stereogram itself, not the codebox's passes: one column at a time from the left, each pixel past strip 0
    copies the FINISHED picture one repeat to its left, the repeat being strip_width * (1 - depth * depth_factor).
    A column not reached yet still holds the tile (only reads wrapped round from the left edge see one)."""
    out = ref_tile(pattern)
    for r in range(H):
        v = (r + 0.5) / H
        for c in range(W // 13, W):
            u = (c + 0.5) / W
            d = ref_bilinear(depth, (u - SW) / (1.0 - SW), v)
            dv = d[0] * luma[0] + d[1] * luma[1] + d[2] * luma[2]
            src = np.mod(u - SW * (1.0 - dv * depth_factor), 1.0)
            out[r, c] = out[r, int(src * W)]
    return out


def _err_scalar(depth, depth_factor, bypass=0.0, luma=(0.299, 0.587, 0.114), bug=None):
    pattern = rand_tex(11)
    out = sirds_chain(pattern, depth, depth_factor=depth_factor, bypass=bypass, bug=bug)
    ref = ref_left_to_right(pattern, depth.astype(np.float64), depth_factor, luma)
    if not np.isfinite(out).all():
        return float("inf")
    return float(np.abs(out[..., :3] - ref[..., :3].astype(F32)).max())


# --- error helpers -------------------------------------------------------------------------

def _err_zero_depth(bug=None):
    """Zero depth (a black depth texture and an unconnected texture both read (0,0,0,1))
    returns stage 0's tiled output. The chain is exactly 4-texel-periodic under those
    reads, so the only error is the mirror's float32 pipeline noise, about 3e-5 here."""
    pattern = rand_tex(1)
    depth = g.texture(H, W)   # what an unconnected inlet reads: constant (0, 0, 0, 1)
    out = sirds_chain(pattern, depth, depth_factor=0.24, bypass=0.0, bug=bug)
    return float(np.abs(out[..., :3] - stage0(pattern)[..., :3]).max())


def _err_bypass(bug=None):
    pattern = rand_tex(3)
    out = sirds_chain(pattern, rand_tex(4), depth_factor=-0.21, bypass=1.0, bug=bug)
    return float(np.abs(out - stage0(pattern)).max())


def _err_strip0(bug=None):
    pattern = rand_tex(5)
    out = sirds_chain(pattern, x_ramp_tex(0.2, 0.6), depth_factor=0.3, bug=bug)
    return float(np.abs(out[:, :4, :3] - stage0(pattern)[:, :4, :3]).max())


# --- individual tests ---------------------------------------------------------------------

def test_stage0_tiles_the_pattern_by_index_arithmetic():
    """The doc's tiling formula at width 52 sends texel i of the output to pattern texel
    {6, 19, 32, 45}[i mod 4]; the reads are exact texel-centre reads of an x-ramp."""
    pattern = pattern_ramp()
    out = stage0(pattern).astype(np.float64)
    exp = np.zeros((H, W, 3))
    for c in range(W):
        exp[:, c] = pattern[:, TILE_COLS[c % 4], :3]
    e = float(np.abs(out[..., :3] - exp).max())
    check("stage 0 vs index-arithmetic tile lookup", e, 1e-5)


def test_zero_or_unconnected_depth_leaves_the_flat_tiled_pattern():
    """doc: an unconnected depth reads (0,0,0,1) and the module 'degrades gracefully to
    the flat tiled pattern'; the whole-strip shifts are then exact 4-texel reads of the
    periodic chain, so the chain returns stage 0's output up to float32 pipeline noise
    (about 3e-5 over 12 stages, hence the tolerance)."""
    check("zero depth returns stage 0's tiled output", _err_zero_depth(), 8e-5)


def test_bypass_returns_stage0s_tiled_output_exactly():
    """doc: with bypass on the chain 'self-neutralizes back to stage 0's clean tiled
    output'; every stage is exact passthrough at bypass = 1, so stage 12 stores a 12-times
    resampled stage 0, which matches it to about 2e-5 (float32 resampling noise; the
    doc's claim is structural, not bitwise)."""
    check("bypass = 1 returns stage 0's tiled output", _err_bypass(), 8e-5)


def test_strip0_is_never_displaced():
    """No depth stage owns strip 0 and each stage passes through everywhere else (doc), so
    the final output's strip 0 is stage 0's output resampled at its own texel centres over
    12 stages - structural fact, float32 resampling noise about 2e-4 after 12 stages."""
    check("final output's strip 0 equals stage 0's strip 0", _err_strip0(), 2e-4)


def test_chain_builds_the_stereogram():
    """The whole 13-stage chain against the left-to-right construction, both directions, ramp and noise depth.
    Whole texels are copied, so it is exact apart from float32 noise in stage 0."""
    for name, depth, f in [("ramp, 0.21", x_ramp_tex(0.15, 0.55), 0.21), ("noise, 0.3", rand_tex(21, gray=True), 0.3),
                           ("colored noise, 0.18", rand_tex(22), 0.18), ("noise, -0.3", rand_tex(21, gray=True), -0.3)]:
        check(f"chain vs left-to-right, {name}", _err_scalar(depth, f), 2e-5)


def test_negative_shift_reads_wrap_like_the_gpu():
    """On the GPU a bare sample() wraps its coordinate modulo 1 (probes P2 and P6 and the pix-to-pix scratch patch,
    2026-10-20: 1.3 reads 0.3, -0.2 reads 0.8, exactly 1.0 reads the first texel; edge-clamped taps). With a white
    depth map and depth_factor -0.3 the shift is negative at the first texels of strip 1, so those reads must come
    from the right-hand side of the previous stage; a clamp would read the left edge. The scalar reference wraps
    with mod(., 1) as the GPU does. (Until 2026-10-20 the mirror clamped here and no test noticed.)"""
    white = np.ones((H, W, 4), np.float32)
    e = _err_scalar(white, -0.3)
    note("white depth, depth_factor -0.3: worst error vs the wrapping walk", e)
    check("negative shifts in strip 1 read wrapped coordinates (chain vs wrapping walk)", e, 2e-4)


def test_depth_factor_sign_flips_displacement():
    """math: the shift is depth_val * depth_factor * strip_width, so +df and -df displace
    to positions symmetric about x - strip_width inside the strip; their tile contents
    differ unless the depth is flat."""
    pattern = pattern_ramp()
    depth = np.ones((H, W, 4), F32)   # white: 1.2 texels of shift each way, more than rounding can swallow
    op = sirds_chain(pattern, depth, depth_factor=0.3)
    om = sirds_chain(pattern, depth, depth_factor=-0.3)
    strip1 = slice(4, 8)
    d = float(np.abs(op[:, strip1, :3] - om[:, strip1, :3]).max())
    if not d > 0.05:
        raise AssertionError("sign flip changed nothing in strip 1")
    check("sign flip changes strip 1 (reported as magnitude)", d, 1.0)


def test_outputs_stay_in_range_with_alpha_one():
    """math: out is a convex combination of sampled pattern/chain values, so it stays in
    the pattern's value range; alpha is sampled from the pattern, which carries alpha 1."""
    pattern = rand_tex(31)
    depth = rand_tex(32)
    worst_hi = worst_lo = 0.0
    for df, b in [(0.3, 0.0), (-0.3, 0.2), (0.11, 1.0)]:
        out = sirds_chain(pattern, depth, depth_factor=df, bypass=b)
        worst_hi = max(worst_hi, float(out.max()) - float(pattern.max()))
        worst_lo = max(worst_lo, float(pattern.min()) - float(out.min()))
        assert float(np.abs(out[..., 3] - 1.0).max()) == 0.0, "alpha must be 1"
    check("outputs at or below the pattern's max", max(worst_hi, 0.0), 0.0)
    check("outputs at or above the pattern's min", max(worst_lo, 0.0), 0.0)


# --- mutations -----------------------------------------------------------------------------

def test_mutations_are_caught():
    """Every declared bug must fail an independent check by a clear margin, and the real mirror must pass them."""
    near = rand_tex(21, gray=True)
    real = [_err_zero_depth(), _err_bypass(), _err_strip0(), _err_scalar(near, 0.3), _err_scalar(rand_tex(22), 0.18)]
    found = {"no_shift": _err_scalar(x_ramp_tex(0.15, 0.55), 0.21, bug="no_shift"),
             "no_remap": _err_scalar(rand_tex(22), 0.18, bug="no_remap"),
             "gate_out": _err_strip0("gate_out"),
             "wrong_luma": _err_scalar(rand_tex(22), 0.18, bug="wrong_luma"),
             "no_second_hop": _err_scalar(near, 0.3, bug="no_second_hop")}
    for k, v in found.items():
        note(f"mutation '{k}' worst error", v)
        if not v > 1e-3:
            raise AssertionError(f"mutation not detected: {k} (error {v:.3e})")
    if max(real) >= 2e-4:
        raise AssertionError(f"the real mirror fails its own checks: {max(real):.3e}")
    print("    ok   " + ", ".join(found) + " are each caught")


if __name__ == "__main__":
    sys.exit(run(globals()))