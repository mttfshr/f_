"""
tf_hatch_mirror.py -- NumPy mirror of the f_tf_hatch renderer (Strokes drawn as shapes since 2026-12-27; the
streamline / LIC march before that is in git). Spec: .specify/stable/f_tf_hatch/spec.md (2026-10-28); plan Phases 0 and 2.

Phase 2 (2026-10-28) folded v1's mirror into this file: `decode` (the canonical
tensor decode idiom) and `presence` (the structure-floor ramp) are the parts the
spec says carry over unchanged. v1's lattice-of-marks mirror and tests are gone
(git 5c08c93 has them).

All coordinates inside the march are PIXEL units (x in [0, W], y in [0, H]),
texel centres at +0.5. The codebox does the same via `dim`; steps are uniform
in pixels so a non-square frame gets round streaks.

Stages (one function each, as the codebox passes will be):
  stage_e1  decode + presence  -> aux (axis pair, coherence, presence)
  stage_e2  strokes as shapes  -> aux2 (ink, presence, coverage)
  stage_e3  normalize + style + presence + encode -> out0 (styled), out1 (raw field)

"""
import numpy as np
import gpu_sim as g  # noqa: E402

F32 = np.float32

# --- named constants (the codebox carries the same names) ---
EPS_TRACE = 1e-4        # zero-tensor guard on the ENCODED trace (R + B). Was 1e-6 in J units
                        # (tensormap ADR-6/T019) = 1e-4 encoded at the default strength 100.
PRES_EPS = 1e-6         # presence knee width at floor 0 (a hair above the iso guard)
PRES_LO = 0.5           # presence ramp: lo = PRES_LO * thr  (thr = floor^2)
PRES_HI = 1.5           # presence ramp: hi = PRES_HI * thr + PRES_EPS
STEPS_MIN, STEPS_MAX = 8, 48   # march steps per direction (codebox_stage_e2.gen)
WIDTH_MIN, WIDTH_OCT = 0.002, 4.6   # stroke width = WIDTH_MIN * 2^(WIDTH_OCT * grain) frame heights
SHARE_MIN, SHARE_SPAN = 0.05, 0.75  # density -> share of the frame the strokes cover
SHADE_MIN = 0.1                # a stroke's own shade is SHADE_MIN..1
COH_RAMP = 0.2                 # width of the coherence-termination ramp below coh_floor
LUMA = (0.2126, 0.7152, 0.0722)


def _fract(x):
    x = np.asarray(x, F32)
    return (x - np.floor(x)).astype(F32)


def hash12(a, b):
    """Hoskins' hash-without-sine, 2 in -> 1 out (the codebox's hash12, same op order). The old
    sin(ix*127.1 + iy*311.7)*43758 form loses its precision on the GPU at 1080p lattice indices."""
    x = _fract(np.asarray(a, F32) * F32(0.1031))
    y = _fract(np.asarray(b, F32) * F32(0.1031))
    z = x
    d = x * (y + F32(33.33)) + y * (z + F32(33.33)) + z * (x + F32(33.33))
    x, y, z = x + d, y + d, z + d
    return _fract((x + y) * z)


def seed_hash(a, b):
    """Three values in [0, 1) for a seed cell (the codebox's seed_hash, float32)."""
    a, b = np.asarray(a, F32), np.asarray(b, F32)
    qa, qb, qc = _fract(a * F32(0.1031)), _fract(b * F32(0.1030)), _fract(a * F32(0.0973))
    qd = (qa * (qb + F32(33.33)) + qb * (qa + F32(33.33)) + qc * (qc + F32(33.33))).astype(F32)
    qa, qb, qc = (qa + qd).astype(F32), (qb + qd).astype(F32), (qc + qd).astype(F32)
    return _fract((qa + qb) * qc), _fract((qa + qc) * qb), _fract((qb + qc) * qa)


def presence(enc_trace, floor=0.0):
    """Presence: is there structure here AT ALL, independent of its direction.
    enc_trace = R + B of the tensormap outlet-0 texel (= trace * the tensormap's
    `strength`, ~1 on strong structure). thr = floor^2; smooth ramp 0.5*thr ->
    1.5*thr (+ a hair): floor 0 is a step at the iso guard. Not strength-invariant
    for floor > 0: the one absolute quantity in the module."""
    thr = F32(floor) * F32(floor)
    return _smoothstep(F32(PRES_LO) * thr, F32(PRES_HI) * thr + F32(PRES_EPS), np.asarray(enc_trace, F32))


def decode(t):
    """Canonical decode idiom (.specify/stable/f_tf_glyph/plan.md ADR-2; f_tensor_type.md
    outlet 0), WITHOUT the tensormap's gain divided back out (2026-10-29, the Strength dial
    was removed: axis and coherence are ratios, presence reads the encoded trace, so the
    divide changed nothing but the zero guard). t = RGBA planes (4, ...). Returns
    (Jxx, Jxy, Jyy, trace, diff, root, lambda1, lambda2, theta_grad, axis_along, coherence),
    all in ENCODED units (J * the producing tensormap's strength)."""
    Jxx = t[0]
    Jxy = (t[1] - 0.5) * 2.0
    Jyy = t[2]
    trace = Jxx + Jyy
    diff = Jxx - Jyy
    root = np.sqrt(diff * diff + F32(4.0) * Jxy * Jxy)
    lambda1 = F32(0.5) * (trace + root)
    lambda2 = F32(0.5) * (trace - root)
    theta = F32(0.5) * np.arctan2(F32(2.0) * Jxy, diff)   # GRADIENT axis
    axis = theta + F32(np.pi / 2)                          # ALONG-STRUCTURE axis
    coherence = np.where(trace > EPS_TRACE,
                         (lambda1 - lambda2) / np.maximum(trace, EPS_TRACE), F32(0.0))
    return (Jxx, Jxy, Jyy, trace, diff, root, lambda1, lambda2, theta, axis, coherence.astype(F32))


def _smoothstep(lo, hi, x):
    t = np.clip((np.asarray(x, F32) - F32(lo)) / np.maximum(F32(hi) - F32(lo), F32(1e-9)), 0, 1)
    return (t * t * (3 - 2 * t)).astype(F32)


# ------------------------------------------------------------------ E1 ---

def stage_e1(tex, angle_offset=0.0, floor=0.0, aux_mode="doubled"):
    """Decode + presence. tex: (H, W, 4) outlet-0-format tensor texture.

    aux (intermediate, NEVER an outlet), float32:
      ch0, ch1  axis pair: doubled (cos 2a, sin 2a) or unsigned (cos a, sin a);
                a = ALONG-structure axis + angle_offset*pi/2
      ch2       coherence (lambda1-lambda2)/(lambda1+lambda2), 0 below eps_trace
      ch3       presence (structure floor ramp), 0 below eps_trace
    Below eps_trace the axis pair is (0, 0), coherence 0, presence 0 -- never a
    decoded-angle artifact (v1 ADR-5, carried over).
    """
    t = np.moveaxis(np.asarray(tex, F32), -1, 0)
    (_jxx, _jxy, _jyy, trace, _d, _r, _l1, _l2, _th, axis, coh) = decode(t)
    a = (axis + F32(angle_offset * np.pi / 2.0)).astype(F32)
    live = trace > F32(EPS_TRACE)
    if aux_mode == "doubled":
        c, s = np.cos(2 * a), np.sin(2 * a)
    else:
        c, s = np.cos(a), np.sin(a)
    pres = presence(F32(1) * tex[..., 0] + tex[..., 2], floor)
    coh = np.clip(coh, 0, 1)   # the codebox clamps (a non-PSD fixture can give root > trace)
    aux = np.stack([np.where(live, c, 0), np.where(live, s, 0),
                    np.where(live, coh, 0), np.where(live, pres, 0)], -1)
    return g.store_float32(aux)


def _axis_from_aux(s, aux_mode):
    """Recover a unit axis (ca, sa) from an aux sample (sign arbitrary: the
    march's sign_align fixes it). Unset / averaged-to-zero -> (1, 0)."""
    c, sn = s[..., 0], s[..., 1]
    m = np.sqrt(c * c + sn * sn)
    ok = m > F32(1e-6)
    cn = np.where(ok, c / np.maximum(m, F32(1e-6)), F32(1))
    sn_ = np.where(ok, sn / np.maximum(m, F32(1e-6)), F32(0))
    if aux_mode == "doubled":
        # half-angle, closed form, branch cos(a) >= 0:  no atan
        ca = np.sqrt(np.maximum((1 + cn) * F32(0.5), F32(0)))
        sa = np.where(sn_ >= 0, F32(1), F32(-1)) * np.sqrt(np.maximum((1 - cn) * F32(0.5), F32(0)))
        return np.where(ok, ca, F32(1)).astype(F32), np.where(ok, sa, F32(0)).astype(F32)
    return cn.astype(F32), sn_.astype(F32)


def _read(aux, px, py, aux_mode):
    H, W = aux.shape[:2]
    u, v = px / F32(W), py / F32(H)
    if aux_mode == "unsigned_nearest":
        return g.nearest(aux, u, v)
    return g.sample(aux, u, v, oob="clamp")


# ------------------------------------------------------------------ E2 ---

def stroke_geometry(H, length, grain, density):
    """(total stroke length, width, cell size, steps per direction), in pixels: scalars the codebox computes."""
    sw = max(F32(WIDTH_MIN) * F32(2.0) ** (F32(WIDTH_OCT) * F32(grain)) * F32(H), F32(1.0))
    len_px = max(F32(length) * F32(0.5) * F32(H), sw)     # never shorter than wide: Length 0 draws dots
    share = F32(SHARE_MIN) + F32(SHARE_SPAN) * F32(density)
    csz = max(np.sqrt(len_px * sw * F32(0.67) / share), sw + F32(2.0))
    nst = int(np.clip(np.ceil(F32(0.5) * len_px / max(csz - sw, F32(1.0))), STEPS_MIN, STEPS_MAX))
    return F32(len_px), F32(sw), F32(csz), nst


# --- stroke-texture PRE-STAGE (2026-10-30): a separable box downsample ahead of E2 ----------------
# Why: E2's texture cost is the texture's footprint x the tiling stride (spike/bench_cost_probe*.py: a 1080p
# float32 texture reads 13 ms, a 256^2 one 5 ms), and the streaking averages the texture's fine detail away
# anyway. Two stages (H then V), each averaging PRE_F taps, render the texture at 1/PRE_F of the render size
# on EACH axis, so the aspect follows the render (16:9, 1:1 ...). Spike result: matches a NumPy block mean to
# 1e-7, cost under the bench floor. Taps are positions inside the output texel in NORMALIZED coordinates,
#   u = norm.x + ((a + 0.5) / F - 0.5) / ow,
# so the stage never needs the source texture's size (a codebox cannot read it, and live `dim` reads 1) and a
# render size that PRE_F does not divide still works (an even spread of point taps instead of an exact box).
# `ow` / `oh` (the output size) are Params fed from the render size: floor(render / PRE_F), at least 1.
PRE_F = 4


def prefilter_size(W, H, f=PRE_F):
    """Output size (ow, oh) of the pre-stage for a render of W x H."""
    return max(1, int(W) // int(f)), max(1, int(H) // int(f))


def prefilter_h(tex, ow, f=PRE_F):
    """The H pass (codebox_stage_pre_h): width -> ow, height kept. tex (sh, sw, 4) -> (sh, ow, 4)."""
    tex = np.asarray(tex, F32)
    sh = tex.shape[0]
    f = int(f)
    nx = (np.arange(ow, dtype=F32)[None, :] + F32(0.5)) / F32(ow)
    ny = (np.arange(sh, dtype=F32)[:, None] + F32(0.5)) / F32(sh)
    acc = None
    for a in range(f):
        t = g.nearest(tex, nx + F32(((a + 0.5) / f - 0.5) / ow), ny)
        acc = t if acc is None else (acc + t).astype(F32)
    return (acc * F32(1.0 / f)).astype(F32)


def prefilter_v(mid, oh, f=PRE_F):
    """The V pass (codebox_stage_pre_v): height -> oh, width kept. mid (sh, ow, 4) -> (oh, ow, 4)."""
    mid = np.asarray(mid, F32)
    ow = mid.shape[1]
    f = int(f)
    nx = (np.arange(ow, dtype=F32)[None, :] + F32(0.5)) / F32(ow)
    ny = (np.arange(oh, dtype=F32)[:, None] + F32(0.5)) / F32(oh)
    acc = None
    for b in range(f):
        t = g.nearest(mid, nx, ny + F32(((b + 0.5) / f - 0.5) / oh))
        acc = t if acc is None else (acc + t).astype(F32)
    return (acc * F32(1.0 / f)).astype(F32)


def stage_prefilter(tex, ow, oh, f=PRE_F):
    """H pass then V pass: tex (sh, sw, 4) -> (oh, ow, 4)."""
    return prefilter_v(prefilter_h(tex, ow, f), oh, f)


def stage_e2(aux, length=0.5, grain=0.5, density=0.7, texture=None, coh_floor=0.0):
    """Strokes as shapes (codebox_stage_e2.gen): aux = stage_e1(..., aux_mode="unsigned_nearest"). Returns
    (ink, presence, coverage, 1). `texture` = the brush (already pre-filtered)."""
    H, W = aux.shape[:2]
    cy, cx = np.meshgrid(np.arange(H, dtype=F32), np.arange(W, dtype=F32), indexing="ij")
    x0, y0 = cx + F32(0.5), cy + F32(0.5)
    len_px, sw, csz, nst = stroke_geometry(H, length, grain, density)
    half_l = F32(0.5) * len_px
    hs = half_l / F32(nst)

    def read(px, py):
        u = (np.clip(px, 0.5, W - 0.5).astype(F32) / F32(W)).astype(F32)
        v = (np.clip(py, 0.5, H - 0.5).astype(F32) / F32(H)).astype(F32)
        return g.nearest(aux, u, v)

    def unit(ax, ay):
        m = np.sqrt(ax * ax + ay * ay)
        ok = m >= F32(1e-6)
        return (np.where(ok, ax / np.maximum(m, F32(1e-6)), F32(1)).astype(F32),
                np.where(ok, ay / np.maximum(m, F32(1e-6)), F32(0)).astype(F32), ok)

    def sign(v):
        return np.where(v >= 0, F32(1), F32(-1))

    def seed_cov(ci, cj, px, py, dx, dy, t0, hl, sgn):
        r1, r2, r3 = seed_hash(ci + F32(900), cj + F32(900))
        sx, sy = (ci + r1) * csz, (cj + r2) * csz
        rx, ry = sx - px, sy - py
        t = np.clip(rx * dx + ry * dy, 0, hs)
        dist = np.sqrt((rx - t * dx) ** 2 + (ry - t * dy) ** 2)
        q = (t0 + t) / hl
        hw = F32(0.5) * sw * np.clip(F32(1) - q * q, 0, 1)
        cov = np.clip(hw - dist + F32(0.5), 0, 1) * np.clip(hw * F32(2), 0, 1)
        if texture is not None:
            # the brush needs the TRUE offsets: only seeds abreast of this step, never the clamped end
            t = rx * dx + ry * dy
            abreast = (t >= F32(-0.5)) & (t <= hs + F32(0.5))
            cov = np.clip(F32(0.5) * sw - np.abs(dy * rx - dx * ry) + F32(0.5), 0, 1) * (hl >= t0 + t) * abreast
            at = read(sx, sy)
            face = sign(at[..., 0] * dx + at[..., 1] * dy)
            bu = (F32(0.5) - face * (t0 + t) / (F32(2) * hl)).astype(F32)
            bv = (F32(0.5) + face * (dy * rx - dx * ry) / sw).astype(F32)
            rgb = g.nearest(texture, np.clip(bu, 0.0001, 0.9999).astype(F32), np.clip(bv, 0.0001, 0.9999).astype(F32))
            cov = cov * (F32(LUMA[0]) * rgb[..., 0] + F32(LUMA[1]) * rgb[..., 1] + F32(LUMA[2]) * rgb[..., 2])
        cov = cov.astype(F32)
        return (cov * (F32(SHADE_MIN) + F32(1.0 - SHADE_MIN) * r3)).astype(F32), cov

    own = g.nearest(aux, (x0 / F32(W)).astype(F32), (y0 / F32(H)).astype(F32))
    ca0, sa0, _ = unit(own[..., 0], own[..., 1])
    ink, cover = np.zeros_like(x0), np.zeros_like(x0)
    for sgn in (F32(1), F32(-1)):
        px, py = x0.copy(), y0.copy()
        dx, dy = sgn * ca0, sgn * sa0
        alive = np.ones_like(x0)
        for k in range(nst):
            here = read(px, py)
            coh = here[..., 2]
            fl = sign(here[..., 0] * dx + here[..., 1] * dy)
            ax, ay = here[..., 0] * fl, here[..., 1] * fl
            mid = read(px + F32(0.5) * hs * ax, py + F32(0.5) * hs * ay)
            bx, by, ok = unit(mid[..., 0], mid[..., 1])
            f2 = sign(bx * ax + by * ay)
            dx, dy = np.where(ok, bx * f2, ax).astype(F32), np.where(ok, by * f2, ay).astype(F32)
            alive = alive * _smoothstep(F32(coh_floor) - F32(COH_RAMP), F32(coh_floor), coh).astype(F32)
            hl = np.maximum(half_l * (F32(0.2) + F32(0.8) * np.sqrt(np.clip(coh, 0, 1))), F32(0.5) * sw).astype(F32)
            ci = np.floor((px + F32(0.5) * hs * dx) / csz - F32(0.5)).astype(F32)
            cj = np.floor((py + F32(0.5) * hs * dy) / csz - F32(0.5)).astype(F32)
            t0 = F32(k) * hs
            for oi, oj in ((0, 0), (1, 0), (0, 1), (1, 1)):
                i_, c_ = seed_cov(ci + F32(oi), cj + F32(oj), px, py, dx, dy, t0, hl, sgn)
                ink = np.maximum(ink, alive * i_)
                cover = np.maximum(cover, alive * c_)
            px, py = (px + hs * dx).astype(F32), (py + hs * dy).astype(F32)
    pres = own[..., 3] * _smoothstep(F32(coh_floor) - F32(COH_RAMP), F32(coh_floor), own[..., 2])
    return g.store_float32(np.stack([ink, pres, cover, np.ones_like(x0)], -1).astype(F32))


# ------------------------------------------------------------------ E3 ---

def stage_e3(aux2, contrast=0.5, line=0.0, bypass=0.0):
    """Style + presence + encode. Contrast mixes coverage (every stroke white) with ink (each its own gray);
    `line` blends the soft edge into a hard threshold at 0.5. out0 = styled, out1 = unstyled; bypass -> black."""
    ink, pres, cov = aux2[..., 0], aux2[..., 1], aux2[..., 2]
    v = np.clip(cov + (ink - cov) * F32(contrast), 0, 1).astype(F32)
    w = F32(0.5 + (0.03 - 0.5) * line)
    hard = _smoothstep(F32(0.5) - w, F32(0.5) + w, v)
    styled = (v + (hard - v) * F32(line)).astype(F32)
    keep = F32(1.0 - bypass)
    o0 = (styled * pres * keep).astype(F32)
    o1 = (v * pres * keep).astype(F32)
    one = np.ones_like(o0)
    return (np.stack([o0, o0, o0, one], -1).astype(F32),
            np.stack([o1, o1, o1, one], -1).astype(F32))


def chain(tex, angle_offset=0.0, floor=0.0, length=0.5, grain=0.5, density=0.7, contrast=0.5, line=0.0,
          bypass=0.0, texture=None, coh_floor=0.0, prefilter=PRE_F):
    """`prefilter` = the texture pre-stage's reduction factor (the module's is PRE_F; 1 = off)."""
    if texture is not None and prefilter != 1:
        ow, oh = prefilter_size(tex.shape[1], tex.shape[0], prefilter)
        texture = stage_prefilter(texture, ow, oh, prefilter)
    aux = stage_e1(tex, angle_offset, floor, "unsigned_nearest")
    return stage_e3(stage_e2(aux, length, grain, density, texture, coh_floor), contrast, line, bypass)
