"""vf_lk cell adapter: steps tests/modules/vf_lk/vf_lk_mirror.py unmodified.

The mirror covers only Stage C (the closed-form 2x2 Lucas-Kanade solve). Stage A
(central-difference gradients + temporal difference against the previous frame) and
Stage B (5-tap separable windowed sums) are written here in the adapter, following
docs/f-reference/f_vf_lk.md's Signal Flow table: the mirror cannot be extended. Stage E
(confidence-gated directional fill) and Stage D (temporal accumulation with decay and
injection) are also adapter-side, driven by the module's documented parameters. Display
math (views) is adapter-only.

Uncertainty is documented in notes.md: the stage A/B codebox sources were not in the
snapshot, so the gradient, window-sum and accumulator code here follows the reference
doc's description, not tested mirror math.
"""
import numpy as np

import vf_lk_mirror as m

F32 = np.float32


def _gradients(cur, prev, scale):
    """Stage A: central-difference Ix, Iy (scale in normalized UV) and It = cur - prev.
    luma in, (n, n, 1) out."""
    c = cur.astype(F32)
    p = prev.astype(F32)
    ix = (np.roll(c, -1, axis=1) - np.roll(c, 1, axis=1)) * (0.5 / max(scale, 1e-6))
    iy = (np.roll(c, -1, axis=0) - np.roll(c, 1, axis=0)) * (0.5 / max(scale, 1e-6))
    it = c - p
    return ix.astype(F32), iy.astype(F32), it.astype(F32)


def _luma(t):
    return (0.299 * t[..., 0] + 0.587 * t[..., 1] + 0.114 * t[..., 2]).astype(F32)[..., None]


def _fill(field, det, axis_angle, reach):
    """Stage E: fill zero-confidence (aperture-problem) pixels from higher-confidence
    neighbors along the locally ambiguous axis (the perpendicular of the dominant
    gradient direction). axis_angle is the ambiguous axis angle in radians (adapter-side
    geometry, not mirrored math)."""
    if reach <= 0.0:
        return field
    lo = det <= 1e-5
    if not lo.any():
        return field
    out = field.copy()
    for o in range(1, min(int(np.ceil(reach / 0.002)), 8) + 1):
        ox = int(np.rint(o * np.cos(axis_angle)))
        oy = int(np.rint(o * np.sin(axis_angle)))
        if ox == 0 and oy == 0:
            continue
        src = np.roll(field, (oy, ox), axis=(0, 1))
        odet = np.roll(det, (oy, ox), axis=(0, 1))
        use = lo & (odet > 0.02)
        if use.any():
            out[use] = src[use]
    return out


def init(ctx):
    n = ctx.n
    return {
        "prev": np.zeros((n, n, 4), F32),
        "acc": np.full((n, n, 4), 0.5, F32),
        "conf": np.zeros((n, n, 4), F32),
    }


def step(state, ctx):
    n = ctx.n
    src = ctx.src if ctx.src is not None else np.zeros((n, n, 4), F32)
    gain = F32(ctx.params["gain"])
    mask_lo = F32(ctx.fixed.get("mask_lo", 0.0))
    mask_hi = F32(ctx.params["mask_hi"])
    decay = F32(ctx.params["decay"])
    injection = F32(ctx.params["injection"])
    reach = F32(ctx.params["reach"])

    gxa, gya, it = _gradients(_luma(src), _luma(state["prev"]), float(ctx.params["scale"]))
    sxx = np.zeros_like(gxa); syy = np.zeros_like(gya)
    sxy = np.zeros_like(gxa); sxt = np.zeros_like(gxa); syt = np.zeros_like(gxa)
    for a in (-2, -1, 0, 1, 2):
        for b in (-2, -1, 0, 1, 2):
            gx = np.roll(gxa, a, axis=1)
            gy = np.roll(gya, a, axis=1)
            tx = np.roll(it, a, axis=1)
            gx = np.roll(gx, b, axis=0)
            gy = np.roll(gy, b, axis=0)
            tx = np.roll(tx, b, axis=0)
            sxx += gx * gx
            syy += gy * gy
            sxy += gx * gy
            sxt += gx * tx
            syt += gy * tx
    h, w = sxx.shape[:2]
    sx1 = sxx.reshape(h, w, 1)
    sy1 = syy.reshape(h, w, 1)
    sxy1 = sxy.reshape(h, w, 1)
    sxt1 = sxt.reshape(h, w, 1)
    syt1 = syt.reshape(h, w, 1)
    ones = np.ones((h, w, 1), F32)
    in1 = np.concatenate([sx1, sy1, sxy1, ones], -1).astype(F32)
    in2 = np.concatenate([sxt1, syt1, ones, ones], -1).astype(F32)
    out1, out2 = m.stage_c(in1, in2, gain=gain, mask_lo=mask_lo, mask_hi=mask_hi)

    # Stage E: directional fill along the ambiguous axis where confidence is low.
    det = out2[..., 0]
    c2 = out2[..., 1] * 2.0 - 1.0
    s2 = out2[..., 2] * 2.0 - 1.0
    with np.errstate(divide="ignore", invalid="ignore"):
        slope = np.where(np.abs(c2) > 1e-6, -s2 / c2, np.where(s2 != 0, np.sign(s2) * 1e6, 1.0))
    slope = np.where(np.abs(slope) > 3.0, np.sign(slope) * 3.0, slope)
    slope = np.where(np.isnan(slope), F32(1.0), slope)
    ang = np.arctan(slope)
    mean_ang = float(np.mean(ang)) if ang.size else 0.0
    filled = _fill(out1, det, mean_ang, reach)

    # Stage D: temporal accumulation of the field, decay then inject the fresh frame.
    conf = out2
    if ctx.event == "clear":
        acc = np.full((n, n, 4), 0.5, F32)
        acc[..., 3] = 1.0
    else:
        acc = state["acc"]
    acc = (filled.astype(F32) * F32(injection) + acc * F32(decay)).astype(F32)
    acc = np.clip(acc, F32(-4.0), F32(4.0))
    acc[..., 3] = np.maximum(acc[..., 3], F32(0.5))
    acc = np.nan_to_num(acc, nan=0.5, posinf=2.0, neginf=-2.0).astype(F32)
    state["acc"] = acc
    state["conf"] = conf
    state["prev"] = src.astype(F32)
    return state


def render(state, ctx):
    n = ctx.n
    view = ctx.params["view"]
    if view == "fresh confidence":
        det = state["conf"][..., 0]
        vmax = max(float(np.percentile(det, 99)), 1e-6)
        return ctx.viz.scalar_to_rgb(det, 0.0, vmax)
    if view == "luma":
        return ctx.viz.tex_to_rgb(state["prev"])
    return ctx.viz.vec_to_rgb(state["acc"], float(ctx.params["view_gain"]))
