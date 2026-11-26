"""
wavetable_mirror.py -- NumPy mirror of the future f_wavetable codebox, float32, in the
codebox's own order of operations. The module has no shader yet; these stages are the
Phase 1 codebox author's translation targets, one function = one codebox pass (or the
inlined body of a single-pass codebox).

Design inputs (binding, confirmed by Matt 2026-11-25 -- the Decisions table and Formulas
block of .specify/stable/f_wavetable/tasks.md): the formulas fix the phase, PWM warp, wrapped
table read, frame scan, blend, polarity and Additive normalization. They are the mirror's
design, NOT ground truth for expected values (spec closed forms and identities are).

Stage map (what one codebox would read / write):

  aspect_coords   -- in: nothing (dims). out: aspect-corrected u, v in [0, aspect]. Pinned
                     convention (vs_wfg_3 applies `gen @file vs_fixAspect`; the file was
                     not read): the LONGER axis is scaled UP by width/height, which makes
                     `freq` count square stripes. Needs Matt's confirmation.
  phase_field     -- in: dims, freq, rotation, phase, time, fm texture (read at norm),
                     fm depth, pm texture, pm depth. out: p = fract(xr*freq*(1 + fm*v_fm)
                     + pm*v_pm - phase + time). Rotation positive rotates so that
                     xr = u*cos(r) + v*sin(r) (pinned; only the AXIS at 90 is doc-grounded).
  pwm_warp        -- in: p, pwm texture (read at norm), pwm depth. out: p' = the two-piece
                     warp with knee w = clamp(0.5 + pwm*v_pwm, 0.02, 0.98). At pwm 0 this
                     is the identity (w = 0.5 both branches reduce to p in float32).
  frame_rows      -- in: table shape, pos_eff. out: the two row v-coords and the row mix t.
                     pos_eff = clamp(position + in_position, 0, 1); r = pos_eff*(H-1);
                     rows floor(r), min(floor+1, H-1) (frames clamp, not cyclic).
  read_wave       -- in: table texture, p', pos_eff. out: the wrapped linear table read.
                     u = p'*W - 0.5, texel centres; i0 = floor(u) mod W (never clamped),
                     i1 = (i0+1) mod W, t = u - floor(u); two nearest() taps per row, then
                     the row mix. Reads only at stated texel centres, in tile order.
  read_additive   -- in: table texture, p', pos_eff, harmonics. out: the harmonic sum.
                     a_k = max(mix of texel k-1 over the two rows, 0), texel read at its
                     centre by nearest(); k-1 past the width contributes 0 (no wrap, G9);
                     s = sum a_k*sin(2*pi*k*p') / max(sum a_k, 1e-6); v = 0.5 + 0.5*s.
  builtin_table   -- in: width, height. out: the built-in procedural table (G12 design
                     input): four frames sine, triangle, saw, pulse (duty 0.5), scanned by
                     `position` with the ordinary frame scan. Property tests only.
  wavetable       -- main: coords -> phase -> warp -> (mode branch) read(s) -> blend ->
                     polarity menu -> non-finite containment -> clamp -> two outlets.
                     out0 = clamp(v, 0, 1) with non-finite -> 0; out1 = 1 - out0.

Modulation textures are (H, W) float32 fields, read at exactly norm (the codebox reads
in2..in5 at norm), channel 0. Unconnected mod inlets are all-zero arrays (the black
fallback). tableB None models an unconnected second table inlet. `time` is a plain scalar;
frame-counted time (vs_newTime/vs_sync) lives outside this mirror.

`bug` values are the mutations the tests must catch:
  "fm_sign"     -- 1 - fm*v (frequency scaled the wrong way),
  "no_wrap"     -- table x indices clamp at the ends instead of wrapping (mod dropped),
  "pwm_sign"    -- knee w = 0.5 - pwm*v_pwm (warp skews the other way),
  "bipolar_off" -- the bipolar 0.5 + 0.5*v menu mapping is missing,
  "out1_copy"   -- outlet 1 copies outlet 0 instead of 1 - out0.
"""
import numpy as np

import gpu_sim as g  # noqa: E402

F32 = np.float32


def _mix(a, b, t):
    """GenExpr mix: a * (1 - t) + b * t."""
    return (a * (F32(1) - t) + b * t).astype(F32)


def _fract(a):
    return (a - np.floor(a)).astype(F32)


def aspect_coords(h, w):
    """Aspect-correct u, v (pinned convention, see module docstring)."""
    u, v, _, _ = g.grid(h, w)
    if w > h:
        u = (u * F32(w / h)).astype(F32)
    elif h > w:
        v = (v * F32(h / w)).astype(F32)
    return u, v


def phase_field(out_h, out_w, freq, rotation, phase, time, in_fm, fm, in_pm, pm, bug=None):
    """Stage: the phase p before the PWM warp. Only the rotated x is used (vs_wfg_3)."""
    u, v = aspect_coords(out_h, out_w)
    r = F32(rotation) * F32(np.pi / 180.0)
    xr = (u * F32(np.cos(r)) + v * F32(np.sin(r))).astype(F32)
    if bug == "fm_sign":
        fmul = F32(1.0) - F32(fm) * in_fm
    else:
        fmul = F32(1.0) + F32(fm) * in_fm
    p = _fract((xr * F32(freq) * fmul + F32(pm) * in_pm - F32(phase) + F32(time)).astype(F32))
    return p


def pwm_warp(p, in_pwm, pwm, bug=None):
    """Stage: the PWM phase warp. Neutral pwm = 0 must be the identity."""
    if bug == "pwm_sign":
        kneew = np.clip(F32(0.5) - F32(pwm) * in_pwm, F32(0.02), F32(0.98)).astype(F32)
    else:
        kneew = np.clip(F32(0.5) + F32(pwm) * in_pwm, F32(0.02), F32(0.98)).astype(F32)
    low = (F32(0.5) * p / kneew).astype(F32)
    high = (F32(0.5) + F32(0.5) * (p - kneew) / (F32(1) - kneew)).astype(F32)
    return np.where(p < kneew, low, high).astype(F32)


def frame_rows(table, pos_eff):
    """Stage: which frames (rows) the scan mixes, clamped at the ends."""
    h = table.shape[0]
    r = (np.clip(pos_eff, F32(0), F32(1)) * F32(h - 1)).astype(F32)
    i0 = np.floor(r).astype(np.int64)
    t = (r - i0).astype(F32)
    i1 = np.minimum(i0 + 1, h - 1)
    return (i0.astype(F32) + F32(0.5)) / F32(h), (i1.astype(F32) + F32(0.5)) / F32(h), t


def read_wave(table, p2, pos_eff, bug=None):
    """Stage: wrapped linear read of one table (x = wave, y = frames)."""
    w = table.shape[1]
    u = (p2 * F32(w) - F32(0.5)).astype(F32)
    fl = np.floor(u).astype(np.int64)
    t = (u - fl.astype(F32)).astype(F32)
    if bug == "no_wrap":
        i0 = np.clip(fl, 0, w - 1)
        i1 = np.clip(fl + 1, 0, w - 1)
    else:
        i0 = np.mod(fl, w)
        i1 = np.mod(fl + 1, w)
    v0, v1, tt = frame_rows(table, pos_eff)
    a0 = _mix(g.nearest(table, (i0.astype(F32) + F32(0.5)) / F32(w), v0)[..., 0],
              g.nearest(table, (i1.astype(F32) + F32(0.5)) / F32(w), v0)[..., 0], t)
    a1 = _mix(g.nearest(table, (i0.astype(F32) + F32(0.5)) / F32(w), v1)[..., 0],
              g.nearest(table, (i1.astype(F32) + F32(0.5)) / F32(w), v1)[..., 0], t)
    return _mix(a0, a1, tt)


def read_additive(table, p2, pos_eff, harmonics):
    """Stage: Additive mode. Texel k-1 of the selected row is harmonic k's amplitude."""
    w = table.shape[1]
    v0, v1, tt = frame_rows(table, pos_eff)
    two_pi = F32(2.0 * np.pi)
    acc = np.zeros(p2.shape, F32)
    asum = np.zeros(p2.shape, F32)
    for k in range(1, harmonics + 1):
        j = k - 1
        if j < w:
            a0k = g.nearest(table, (F32(j) + F32(0.5)) / F32(w), v0)[..., 0]
            a1k = g.nearest(table, (F32(j) + F32(0.5)) / F32(w), v1)[..., 0]
            a = np.maximum(_mix(a0k, a1k, tt), F32(0)).astype(F32)
        else:
            a = np.zeros(p2.shape, F32)          # past the width reads 0 (G9)
        acc = (acc + a * np.sin(two_pi * F32(k) * p2)).astype(F32)
        asum = (asum + a).astype(F32)
    s = (acc / np.maximum(asum, F32(1e-6))).astype(F32)
    return (F32(0.5) + F32(0.5) * s).astype(F32)


def builtin_table(width, height=4):
    """The built-in procedural table (G12 design input): sine, triangle, saw, pulse."""
    xs = (np.arange(width, dtype=np.float64) + 0.5) / width
    x = xs[None, :]
    rows = np.zeros((height, width, 4), np.float32)
    frames = [0.5 + 0.5 * np.sin(2 * np.pi * x),
              1 - 2 * np.abs(x - 0.5),
              x,
              (x < 0.5).astype(np.float64) * np.ones_like(x)]
    for j in range(height):
        rows[j, :, 0] = frames[j % len(frames)].astype(np.float32)
        rows[j, :, 3] = F32(1)
    return rows


def wavetable(out_h, out_w, tableA, tableB, in_pos, in_fm, in_pm, in_pwm,
              freq=6.0, rotation=0.0, position=0.0, blend=0.0, harmonics=16,
              fm=0.0, pm=0.0, pwm=0.0, phase=0.0, time=0.0,
              mode="wavetable", table_pol="unipolar", bug=None):
    """One draw. Returns (out0, out1), each (out_h, out_w, 4) float32.

    out_h, out_w: the render size (independent of the table dims). tableA: (H, W, 4)
    float32; tableB: same or None (unconnected second table inlet). in_pos, in_fm,
    in_pm, in_pwm: (out_h, out_w) float32, all-zero when unconnected.
    """
    p = phase_field(out_h, out_w, freq, rotation, phase, time, in_fm, fm, in_pm, pm, bug)
    p2 = pwm_warp(p, in_pwm, pwm, bug)
    pos_eff = np.clip(F32(position) + in_pos, F32(0), F32(1)).astype(F32)
    if mode == "additive":
        vA = read_additive(tableA, p2, pos_eff, int(harmonics))
        vB = None if tableB is None else read_additive(tableB, p2, pos_eff, int(harmonics))
    else:
        vA = read_wave(tableA, p2, pos_eff, bug)
        vB = None if tableB is None else read_wave(tableB, p2, pos_eff, bug)
    if vB is None:
        v = vA                                     # FR-004: no table B, blend has no effect
    else:
        v = _mix(vA, vB, F32(blend))
    if table_pol == "bipolar" and bug != "bipolar_off":
        v = (F32(0.5) + F32(0.5) * v).astype(F32)  # FR-008: -1..1 mapped to 0..1
    v = np.where(np.isfinite(v), v, F32(0.0)).astype(F32)   # FR-010 containment
    out0 = np.clip(v, F32(0), F32(1)).astype(F32)
    out1 = out0.copy() if bug == "out1_copy" else (F32(1) - out0).astype(F32)
    alpha = np.ones_like(out0)
    return (np.stack([out0, out0, out0, alpha], axis=-1).astype(F32),
            np.stack([out1, out1, out1, alpha], axis=-1).astype(F32))
