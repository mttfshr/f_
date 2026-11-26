"""
dynamics_mirror.py -- stage-decomposed NumPy mirror of the planned f_dynamics shader
(sources: .specify/stable/f_dynamics/spec.md for the behaviour; the Decisions table and Formulas
block of this module's tasks.md, confirmed by Matt 2026-11-25, for the stage layout).

Stages (each would be one future codebox or pass; every texture read is at the pixel's
own texel centre `norm`, so the texture arrays are read directly -- no sampling off-grid,
hence no gpu_sim.sample call is needed anywhere in this mirror):

  frame(src, side, state, dt_ms, ...) -- one draw. Internally:

  1. stage_detector(tex, detector) -- the followed image. in0 source, or in1 sidechain
     when connected. "linked" = Rec.709 luma replicated to RGB (weights 0.2126 0.7152
     0.0722); "perchannel" = the texture unchanged (what Slew / Peak hold always use).
  2. stage_luma(tex) -- the scalar Rec.709 luma used by Gate and Compressor (linked only
     in v1).
  3. stage_slew / stage_peak / stage_gate / stage_comp -- the mode state update, with
     state as an explicit float32 (H, W, 4) array in and out. dt is a float32 scalar in
     ms, clamped to 250 ms (and to >= 0). One-pole k = 1 - exp(-dt/tau); tau 0 means
     k = 1. State layout per the Decisions table: Slew / Peak hold R,G,B = follower
     per channel, A = hold counter in ms; Gate / Compressor R = smoothed gain/openness,
     G = gate flag, B = level, A = hold counter in ms.
  4. outlet stage -- out0 processed, out1 level, out2 gate. out1 = the Rec.709 luma of
     the follower replicated to RGB with A = 1; out2 = 0/1 replicated with A = 1, 0 in
     Slew and Peak hold. Bypass puts the source on all three outlets.

Conventions that only this mirror states (pinned, not independently grounded):
  - Slew and Peak hold always follow the image per channel (colour is kept); the `detector`
    menu applies to Gate and Compressor only, linked luma in v1 (Matt, 2026-11-25).
  - Gate / Compressor state B (the "level follower") is the raw per-frame level, not
    time-smoothed; out1 replicates it.
  - First frame / reset / post-bypass seeding: follower = this frame's detector input;
    gate flag g = the rule's result for this frame; compressor G = the static gain for
    this frame's level. Peak hold seeds A = hold (a fresh peak).
  - Non-finite containment: a non-finite input texel is treated as 0 in the detector
    and in the out0 multiply; a non-finite state re-seeds that texel from the input
    (spec FR-010 allows zeroed or re-seeded; needs_decision).

float32 throughout; no quantization is modelled (a char pixel type would be a not_checked
item). `bug` values are the mutations the tests must catch, quoted literals in branches:
  "swap_times"    -- attack and release coefficients swapped in Slew (rise uses release).
  "clamp_state"   -- the follower state is clamped to 0..1 (spec FR-009 forbids it).
  "hold_up"       -- the hold counter counts up instead of down (gate and peak never close).
  "no_hysteresis" -- the gate's close threshold ignores hysteresis.
  "knee_hard"     -- the soft knee is skipped (hard threshold curve in the compressor).
"""
import numpy as np

F32 = np.float32

LUMA = (F32(0.2126), F32(0.7152), F32(0.0722))


def luma709(tex):
    """Stage 2: Rec.709 luma of a texture read at texel-centre norm (direct array read)."""
    w = np.stack([LUMA[0], LUMA[1], LUMA[2]]).reshape(1, 1, 3)
    return ((tex[..., :3] * w).sum(axis=-1)).astype(F32)


def stage_detector(tex, detector="linked"):
    """Stage 1: the followed image. Returns (H, W, 4) float32."""
    if detector == "perchannel":
        return tex.astype(F32).copy()
    l = luma709(tex)
    return np.stack([l, l, l, np.ones_like(l)], axis=-1).astype(F32)


def _coeffs(dt, tau):
    """One-pole coefficient k = 1 - exp(-dt/tau) in float32; tau <= 0 means k = 1."""
    if tau <= 0:
        return F32(1.0)
    return (F32(1.0) - np.exp(-dt / F32(tau))).astype(F32)


def _ones(h, w):
    return np.ones((h, w), F32)


def _channels3(r, g_, b, h, w):
    return np.stack([r, g_, b, _ones(h, w)], axis=-1).astype(F32)


def _san(x):
    """Non-finite containment: a bad texel is treated as 0 (see module docstring)."""
    return np.where(np.isfinite(x), x, F32(0)).astype(F32)


def stage_slew(x, state, dt, attack, release, seeded, bug=None):
    """Mode Slew. x = followed image channels (H, W, 3); state (H, W, 4) or None.
    Returns (out0_rgb, new_state). Rise uses attack, fall uses release (FR-004)."""
    ka = _coeffs(dt, attack)
    kr = _coeffs(dt, release)
    if bug == "swap_times":
        ka, kr = kr, ka
    if seeded:
        v = _san(x).copy()
        if bug == "clamp_state":
            v = np.clip(v, F32(0), F32(1)).astype(F32)
    else:
        v = state[..., :3].copy()
        step = np.where(x > v, ka * (x - v), kr * (x - v))
        v = (v + step).astype(F32)
        if bug == "clamp_state":
            v = np.clip(v, F32(0), F32(1)).astype(F32)
    h, w = x.shape[:2]
    new_state = np.stack([v[..., 0], v[..., 1], v[..., 2], np.zeros((h, w), F32)],
                         axis=-1).astype(F32)
    return v, new_state


def stage_peak(x, state, dt, attack, release, hold, seeded, bug=None):
    """Mode Peak hold (FR-007), per channel, shared hold counter in state A (ms).
    Returns (out0_rgb, new_state)."""
    ka = _coeffs(dt, attack)
    kr = _coeffs(dt, release)
    hd = F32(hold) if bug != "hold_up" else F32(hold)
    if seeded:
        v = _san(x).copy()
        A = np.full(x.shape[:2], F32(hold), F32)
    else:
        v = state[..., :3].copy()
        A = state[..., 3].copy()
    h, w = x.shape[:2]
    v2 = v.copy()
    rose = np.zeros((h, w), bool)
    for c in range(3):
        r = x[..., c] >= v2[..., c]
        v2[..., c] = np.where(r, (v2[..., c] + ka * (x[..., c] - v2[..., c])).astype(F32),
                              v2[..., c]).astype(F32)
        rose |= r
    if bug == "hold_up":
        A = np.where(rose, hd, A + dt).astype(F32)
    else:
        A = np.where(rose, hd, np.where(A > F32(0), A - dt, A)).astype(F32)
    A = np.maximum(A, F32(0))
    falls = (~rose) & (A <= F32(0))
    for c in range(3):
        v2[..., c] = np.where(falls, (v2[..., c] + kr * (x[..., c] - v2[..., c])).astype(F32),
                              v2[..., c]).astype(F32)
    new_state = np.stack([v2[..., 0], v2[..., 1], v2[..., 2], A], axis=-1).astype(F32)
    return v2, new_state


def stage_gate(L, state, dt, attack, release, hold, threshold, hysteresis, ratio, floor,
               seeded, bug=None):
    """Mode Gate / Expander (FR-005). L = linked luma of the detector texture.
    Returns (out0_rgb_multiplier_inputs, flag, new_state) as (closed_gain, g, flag2, st)."""
    ka = _coeffs(dt, attack)
    kr = _coeffs(dt, release)
    T = F32(threshold)
    hy = F32(hysteresis)
    # hysteresis is the total band width, centered on threshold (spec US2-1; Matt 2026-11-25)
    open_thr = T + hy / F32(2.0)
    if bug == "no_hysteresis":
        close_thr = open_thr
    else:
        close_thr = np.maximum(T - hy / F32(2.0), F32(0))
    if seeded:
        Ls = _san(L)
        flag = (Ls >= open_thr).astype(F32)
        g = flag.copy()
        A = np.where(flag > F32(0), F32(hold), F32(0)).astype(F32)
    else:
        g = state[..., 0].copy()
        flag = state[..., 1].copy()
        A = state[..., 3].copy()
        open_now = L >= open_thr
        in_band = (flag > F32(0)) & (L >= close_thr)
        ticking = (flag > F32(0)) & (A > F32(0))
        A = np.where(open_now | in_band, F32(hold),
                     np.where(ticking, A - dt, A)).astype(F32)
        A = np.maximum(A, F32(0))
        flag = (open_now | in_band | ticking).astype(F32)
        step = np.where(flag > g, ka * (flag - g), kr * (flag - g))
        g = (g + step).astype(F32)
    denom = np.maximum(T, F32(1e-6))
    with np.errstate(divide="ignore", invalid="ignore", over="ignore"):
        cg = np.power(np.maximum(_san(L), F32(1e-6)) / denom,
                      F32(ratio - 1.0)).astype(F32)
    cg = np.clip(cg, F32(0), F32(1)).astype(F32)
    cg = np.maximum(cg, F32(floor))
    cg = np.where(_san(L) <= F32(0), F32(floor), cg).astype(F32)   # exactly floor at L <= 0
    new_state = np.stack([g, flag, _san(L), A], axis=-1).astype(F32)
    return cg, g, flag, new_state


def stage_comp(L, state, dt, attack, release, threshold, knee, ratio, seeded, bug=None):
    """Mode Compressor / Limiter (FR-006): soft-knee static curve, gain smoothing.
    Returns (G, new_state)."""
    ka = _coeffs(dt, attack)
    kr = _coeffs(dt, release)
    T = F32(threshold)
    W = F32(knee)
    R = F32(ratio)
    Ls = _san(L)
    above = Ls > (T + W / F32(2.0))
    below = Ls <= (T - W / F32(2.0))
    if bug == "knee_hard":
        y = np.where(Ls <= T, Ls, (T + (Ls - T) / R)).astype(F32)
    else:
        with np.errstate(divide="ignore", invalid="ignore", over="ignore", under="ignore"):
            knee_term = ((Ls - T + W / F32(2.0)) ** F32(2) / (W * F32(2.0))).astype(F32)
        y = np.where(above, T + (Ls - T) / R,
                     np.where(below, Ls,
                              (Ls + (F32(1.0) / R - F32(1.0)) * knee_term))).astype(F32)
    with np.errstate(divide="ignore", invalid="ignore"):
        Gt = np.where(Ls > F32(1e-6), (y / np.where(Ls == F32(0), F32(1), Ls)).astype(F32),
                      F32(1.0))
    Gt = _san(Gt)
    if seeded:
        G = Gt.copy()
    else:
        G = state[..., 0].copy()
        step = np.where(Gt < G, ka * (Gt - G), kr * (Gt - G))
        G = (G + step).astype(F32)
    new_state = np.stack([G, np.zeros(L.shape, F32), Ls, np.zeros(L.shape, F32)],
                         axis=-1).astype(F32)
    return G, new_state


def frame(src, side, state, dt_ms, mode="slew", detector="linked", connected=0.0,
          threshold=0.5, hysteresis=0.1, ratio=4.0, knee=0.1, makeup=1.0, floor=0.0,
          attack=10.0, hold=100.0, release=250.0, reset=False, bypass=False, bug=None):
    """One draw. src / side: (H, W, 4) float32 textures; state: (H, W, 4) float32 or None
    (None = first frame). dt_ms: float, ms before the 250 ms clamp. reset=True re-seeds
    from this frame's input (FR-011). bypass=True returns the source on all three outlets
    and clears the state so the next draw re-seeds (FR-013, G4).
    Returns (out0, out1, out2, new_state)."""
    h, w = src.shape[:2]
    dt = F32(min(max(dt_ms, 0.0), 250.0))
    src_safe = _san(src)
    if bypass:
        return src.copy(), src.copy(), src.copy(), None
    seeded = (state is None) or (not np.isfinite(state).all()) or reset
    det_tex = _san(side) if connected >= F32(0.5) else src_safe
    level2 = None
    gate2 = None
    if mode == "slew":
        x = stage_detector(det_tex, "perchannel")[..., :3]   # Slew always follows the image per channel
        v, st = stage_slew(x, state, dt, attack, release, seeded, bug=bug)
        out0 = _channels3(v[..., 0], v[..., 1], v[..., 2], h, w)
        lv = luma709(out0)
        level2 = np.stack([lv, lv, lv, _ones(h, w)], axis=-1).astype(F32)
        gate2 = _channels3(np.zeros((h, w), F32), np.zeros((h, w), F32),
                           np.zeros((h, w), F32), h, w)
    elif mode == "peak":
        x = stage_detector(det_tex, "perchannel")[..., :3]   # Peak hold likewise
        v, st = stage_peak(x, state, dt, attack, release, hold, seeded, bug=bug)
        out0 = _channels3(v[..., 0], v[..., 1], v[..., 2], h, w)
        lv = luma709(out0)
        level2 = np.stack([lv, lv, lv, _ones(h, w)], axis=-1).astype(F32)
        gate2 = _channels3(np.zeros((h, w), F32), np.zeros((h, w), F32),
                           np.zeros((h, w), F32), h, w)
    elif mode == "gate":
        L = luma709(det_tex)
        cg, g, flag, st = stage_gate(L, state, dt, attack, release, hold, threshold,
                                     hysteresis, ratio, floor, seeded, bug=bug)
        gate_amt = g
        mult = cg + gate_amt * (F32(1.0) - cg)
        out0_rgb = (src_safe[..., :3] * mult[..., None]).astype(F32)
        out0 = _channels3(out0_rgb[..., 0], out0_rgb[..., 1], out0_rgb[..., 2], h, w)
        lb = st[..., 2]
        level2 = np.stack([lb, lb, lb, _ones(h, w)], axis=-1).astype(F32)
        gate2 = np.stack([flag, flag, flag, _ones(h, w)], axis=-1).astype(F32)
    elif mode == "comp":
        L = luma709(det_tex)
        G, st = stage_comp(L, state, dt, attack, release, threshold, knee, ratio,
                           seeded, bug=bug)
        out0_rgb = np.clip(src_safe[..., :3] * (G * F32(makeup))[..., None],
                           F32(0), F32(1)).astype(F32)
        out0 = _channels3(out0_rgb[..., 0], out0_rgb[..., 1], out0_rgb[..., 2], h, w)
        lb = st[..., 2]
        level2 = np.stack([lb, lb, lb, _ones(h, w)], axis=-1).astype(F32)
        gate2 = _channels3(np.zeros((h, w), F32), np.zeros((h, w), F32),
                           np.zeros((h, w), F32), h, w)
    else:
        raise ValueError(f"unknown mode {mode!r}")
    return out0, level2, gate2, st
