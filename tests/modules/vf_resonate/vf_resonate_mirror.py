"""
vf_resonate_mirror.py -- stage-decomposed NumPy mirror for the future f_vf_resonate codebox
(no codebox exists yet; stage boundaries follow .specify/stable/f_vf_resonate/spec.md constrained by
the Decisions table and Formulas block in the module tasks (copied as codebox_tasks.md.txt),
which are binding design inputs for the layout).

Stage map (each function = one future codebox pass or in-pass block; a codebox would read
the textures/Params named in the docstring and write what the function returns):

  decode_field / decode_at -- read in2 (vecfield); the step(0.02, raw_x+raw_y) value test and
                     the angle fallback (G16). Straight walk: one read at norm.
  apply_mods      -- read in2 (radius mod) and in3 (frequency mod) at norm;
                     radius_eff = clamp(radius*(1+rmod), 0, 0.3), freq_eff = min(freq*(1+fmod),
                     taps/2) (G9, G21). Unconnected inlets read vs_black = 0: a no-op.
  resonant_weights -- per-tap envelope e_i = exp(-decay*i/N) (decay in e-folds per reach) and
                     signed weight h_i = e_i*cos(2*pi*freq_eff*i/N + phase); envelope-sum
                     denominator (G10). freq_eff enters per pixel, so each h_i is a (H, W) map.
  comb_weights    -- echo weight g^m, m = 0..M-1, g = echo_decay; denominator sum |g|^m (G11).
  walk_taps       -- the shared tap loop: accumulate weight * sample(in0, pos_i) over the tap
                     positions, direction 0 keeping the center (i = 0) once and doubling every
                     other tap on both sides (G10, G14), 1 forward (+field), 2 backward; taps
                     clamped (boundmode="clamp" modelled as gpu_sim oob='clamp', G15).
  compute_response-- divide by the denominator, before the composite (FR-004).
  tap_positions_straight -- uv + sign*i*step, step = field * radius_eff / N (Straight walk).
  tap_positions_streamline -- pos_{k+1} = pos_k + sign*field(pos_k)*radius_eff/N, the field
                     re-read with gpu_sim.nearest at each step (FR-005); echoes every
                     `spacing` steps.
  compose         -- layer = mix(y_replicated, luma709(y), color_mix) signed, unclamped (G6;
                     full color at color_mix 0, as FR-010 and f_vf_prism);
                     driven = clamp(src + layer*gain, 0, 1); comp = mix(src, driven,
                     mix_pct/100); bypass passes the source on both outlets (G20);
                     out0 alpha = source alpha, out1 alpha = 1 (Edge Cases).

float32 throughout; every texture read goes through gpu_sim.sample / gpu_sim.nearest at the
positions the codebox would use (sample for bilinear source taps, nearest for the Streamline
field re-read, both with oob='clamp' boundmode="clamp" modelled). jitter is modeled only at 0
(a no-op), per the brief.

`bug` values (mutations the tests must catch, quoted literals inside `if bug ==` branches):
  sign_flip        -- the tap weights keep their sign, -h_i (a sign flip).
  missing_norm     -- normalize by the signed weight sum instead of the envelope sum.
  wrong_envelope   -- e_i = exp(-decay*i), the /N forgotten (a wrong constant).
  swap_sides       -- direction 1 and 2 swapped (swapped wiring).
  comb_norm_signed -- the comb normalized by the signed sum g^m instead of sum |g|^m.
  luma_wrong       -- Rec. 709 luma weights replaced by 0.3/0.59/0.11.
"""
import math

import numpy as np

import gpu_sim as g  # noqa: E402

F32 = np.float32
TWOPI = F32(2.0 * np.pi)
TAP_LO, TAP_HI = 4, 64        # G12 loop bounds
ECHO_LO, ECHO_HI = 1, 16      # G12: `echoes` shares the loop with its own bound
LUMA = (F32(0.2126), F32(0.7152), F32(0.0722))   # Rec. 709, as f_vf_glow


def _mix(a, b, t):
    """GLSL mix: a * (1 - t) + b * t."""
    t = F32(t) if np.isscalar(t) else t
    return (a * (F32(1) - t) + b * t).astype(F32)


def decode_at(vec, px, py, connected, angle_deg, bug=None):
    """Stage: field decode at arbitrary positions (the Streamline walk re-reads here).

    raw_x, raw_y are the RG channels; field_suppress = step(0.02, raw_x + raw_y) (G16), so a
    texel with raw_x + raw_y below 0.02 decodes to the angle fallback, as does an unconnected
    field (G4, FR-002). No special case for a zero vector (G16).
    """
    raw = g.nearest(vec, px, py)
    raw_x = raw[..., 0]
    raw_y = raw[..., 1]
    a = F32(math.radians(angle_deg)) if bug != "angle_degrees" else F32(angle_deg)
    use = np.logical_or(raw_x + raw_y < F32(0.02), F32(connected) < F32(0.5))
    fx = np.where(use, np.cos(a), (raw_x - F32(0.5)) * F32(2.0)).astype(F32)
    fy = np.where(use, np.sin(a), (raw_y - F32(0.5)) * F32(2.0)).astype(F32)
    return fx, fy


def decode_field(vec, connected, angle_deg, bug=None):
    """Stage: the Straight walk's single field read at norm (in2 at the pixel)."""
    h, w = vec.shape[:2]
    u, v, _, _ = g.grid(h, w)
    return decode_at(vec, u, v, connected, angle_deg, bug)


def apply_mods(rmod, fmod, radius, freq, taps, bug=None):
    """Stage: read in2 (radius mod) and in3 (frequency mod) at norm. rmod/fmod arrive as the
    red channel of what the (possibly unconnected) inlet reads at the pixel; an unconnected
    inlet reads the vs_black constant 0, so both mods are no-ops (FR-007, US4-1).
    radius_eff = clamp(radius*(1 + rmod), 0, 0.3) -- additive, scaled by radius, glow's range;
    freq_eff = min(freq*(1 + fmod), taps/2) -- multiplicative, the Nyquist clamp of G9."""
    radius_eff = np.clip(F32(radius) * (F32(1) + rmod), F32(0), F32(0.3)).astype(F32)
    if bug == "freq_additive":
        freq_eff = np.minimum(F32(freq) + fmod, F32(taps / 2.0)).astype(F32)
    else:
        freq_eff = np.minimum(F32(freq) * (F32(1) + fmod), F32(taps / 2.0)).astype(F32)
    return radius_eff, freq_eff


def resonant_weights(taps, freq_eff, decay, phase, bug=None):
    """Stage: per-tap envelope e_i = exp(-decay*i/N) and signed weight
    h_i = e_i * cos(2*pi*freq_eff*i/N + phase), i = 0..N-1, freq in cycles per reach (G9).
    freq_eff is per pixel, so every h_i is an (H, W) map. Returns (hs, den_one_way):
    hs[i] the weights; den_one_way the envelope sum the caller extends for direction 0."""
    n = int(taps)
    hs = []
    den = F32(0.0)
    for i in range(n):
        if bug == "wrong_envelope":
            e = F32(np.exp(F32(-decay) * F32(i)))
        else:
            e = F32(np.exp(-F32(decay * i) / F32(n)))
        c = np.cos(TWOPI * freq_eff * F32(i) / F32(n) + F32(phase))
        h = (e * c).astype(F32)
        if bug == "sign_flip":
            h = (-h).astype(F32)
        hs.append(h)
        den = F32(den + e)
    if bug == "missing_norm":
        # a per-pixel signed weight sum, as a codebox would accumulate it
        signed_map = np.zeros_like(np.atleast_1d(hs[0]), dtype=F32)
        for h in hs:
            signed_map = (np.asarray(signed_map, dtype=F32) + h).astype(F32)
        return hs, signed_map
    return hs, den


def comb_weights(echoes, echo_decay, bug=None):
    """Stage: echo weights w_m = g^m, m = 0..M-1, g = echo_decay in [-1, 1] (G11); a negative g
    alternates the echo signs. Returns (ws, den_one_way) with den = sum over m of the weight
    the one-way direction uses; the caller doubles m >= 1 terms for direction 0."""
    mo = int(echoes)
    gg = F32(echo_decay)
    ws = []
    den = F32(0.0)
    for k in range(mo):
        w = F32(float(gg) ** k)
        ws.append(w)
        if bug == "comb_norm_signed":
            den = F32(den + w)
        else:
            den = F32(den + abs(w))
    return ws, den


def build_den(den_one_way, direction):
    """Stage: the denominator for the direction (G10, G14): direction 0 keeps the center tap
    once and doubles every i >= 1 term; the one-way directions keep the sum as it is."""
    if direction == 0:
        # 2 * sum(e) - e_0: the center tap counted once, every i >= 1 term doubled (G10)
        return (F32(2.0) * np.asarray(den_one_way, dtype=F32) - F32(1.0)).astype(F32)
    return den_one_way


def tap_positions_straight(u, v, fx, fy, radius_eff, taps, spacing, echo_count, kernel, sign):
    """Stage: Straight walk positions (one field read per pixel, G3). step = field * radius_eff/N.
    Resonant taps sit at every i = 0..N-1; comb echoes at every `spacing`-th step."""
    n = int(taps)
    sx = (fx * (radius_eff / F32(n))).astype(F32)
    sy = (fy * (radius_eff / F32(n))).astype(F32)
    count = n if kernel == "resonant" else int(echo_count)
    stride = 1 if kernel == "resonant" else int(spacing)
    pos = []
    for k in range(count):
        i = k * stride
        pos.append(((u + F32(sign) * F32(i) * sx).astype(F32),
                    (v + F32(sign) * F32(i) * sy).astype(F32)))
    return pos, (sx, sy)


def tap_positions_streamline(vec, u, v, fx0, fy0, radius_eff, taps, spacing, echo_count,
                             kernel, sign, connected, angle_deg, bug=None, mod_px=None, mod_py=None):
    """Stage: Streamline walk (FR-005): pos_0 = uv; pos_{k+1} = pos_k
    + sign*field(pos_k)*radius_eff/N, the field re-read (nearest, clamped, G15) at every step.
    Resonant taps sit at every step; comb echoes at every `spacing`-th walked step, whose
    direction is the field read at the step before it (a tap is where the walk is)."""
    n = int(taps)
    steps = n if kernel == "resonant" else int(echo_count) * int(spacing)
    px, py = u, v
    fx, fy = fx0, fy0
    pos = []
    for k in range(steps):
        pos.append((px, py))
        step_x = (fx * (radius_eff / F32(n))).astype(F32)
        step_y = (fy * (radius_eff / F32(n))).astype(F32)
        px = (px + F32(sign) * step_x).astype(F32)
        py = (py + F32(sign) * step_y).astype(F32)
        fx, fy = decode_at(vec, px, py, connected, angle_deg, bug)
    stride = 1 if kernel == "resonant" else int(spacing)
    return pos[::stride]


def walk_taps(src, pos, weights_or_hs, direction, u, v, bug=None):
    """Stage: the shared tap loop (FR-003, FR-004): accumulate weight * sample(in0, site)
    with boundmode="clamp" (gpu_sim oob='clamp' on both axes, G15); direction 0 counts the
    center (i = 0) once and every other tap on both sides (G10, G14), sampled at pos (the
    +field side) and mirrored about the pixel, 2*norm - pos (the -field side); direction 1 =
    forward only (+field), 2 = backward only (G14; forward = +field, G14). weights_or_hs is
    either a list of per-pixel (H, W) weight maps (Resonant) or a list of scalars (Comb).
    Returns the (un-normalized) accumulated map."""
    acc = None
    if bug == "swap_sides":
        direction = 2 if direction == 1 else (1 if direction == 2 else direction)
    for idx in range(len(pos)):
        w = weights_or_hs[idx]
        if direction == 0:
            sites = [idx] if idx == 0 else [idx, "mirror%d" % idx]
        elif direction == 1:
            sites = [idx]
        else:
            sites = ["mirror%d" % idx]
        for wi in sites:
            if isinstance(wi, str):
                px, py = pos[int(wi[len("mirror"):])]
                s = g.sample(src, (F32(2.0) * u - px).astype(F32),
                             (F32(2.0) * v - py).astype(F32), oob=("clamp", "clamp"))
            else:
                px, py = pos[wi]
                s = g.sample(src, px, py, oob=("clamp", "clamp"))
            wse = w if np.ndim(w) else F32(w)
            term = (wse[..., None] if np.ndim(w) else wse) * s
            acc = term.astype(F32) if acc is None else (acc + term).astype(F32)
    return acc


def compute_response(acc, den, bug=None):
    """Stage: divide the accumulated sum by the envelope-sum denominator (FR-004): the signed
    layer y before the composite, unclamped, RGB plus alpha 1. den is at least 1 (the center
    tap has e_0 = 1), so there is no divide by zero, and |y| <= max|s| (G10)."""
    return (np.asarray(acc, dtype=F32) / np.asarray(den, dtype=F32)).astype(F32)


def resonate(src, vec=None, kernel="resonant", walk="straight", direction=0,
             radius=0.1, taps=32, freq=4.0, decay=2.0, phase=0.0, spacing=3, echoes=4,
             echo_decay=0.5, angle=0.0, jitter=0.0, color_mix=0.0, gain=0.8, mix_pct=100.0,
             src_vecfield=1.0, rmod=None, fmod=None, bypass_gate=0.0, bug=None):
    """One frame of the whole module. src, vec: (H, W, 4) float32; rmod/fmod the red-channel
    arrays the mod inlets read at the pixel (None models an unconnected inlet: the vs_black
    constant 0). Returns (out1 composite, out2 layer). jitter must be 0 (the mirror models the
    jitter hash only as a no-op at 0)."""
    assert F32(jitter) == F32(0), "the mirror models jitter only at 0"
    h, w = src.shape[:2]
    u, v, _, _ = g.grid(h, w)
    zero_mod = F32(0.0)
    rmod_px = F32(0.0) if rmod is None else rmod
    fmod_px = zero_mod if fmod is None else fmod

    # stage: field decode (G4, G16); a missing vec (nothing patched) is the angle fallback too
    fx0, fy0 = decode_field(vec if vec is not None else g.texture(h, w), F32(src_vecfield),
                            angle, bug)

    # stages: mods, weights, positions, shared loop, denominator (FR-003 to FR-006)
    radius_eff, freq_eff = apply_mods(rmod_px, fmod_px, radius, freq, taps, bug)
    sign = 1.0  # forward means +field (G14)
    if kernel == "resonant":
        hs, den_one = resonant_weights(taps, freq_eff, decay, phase, bug)
        den = build_den(den_one, direction)
        w_or_h = hs
    else:
        ws, den_one = comb_weights(echoes, echo_decay, bug)
        den = build_den(den_one, direction)
        w_or_h = ws
    if walk == "straight":
        pos, _ = tap_positions_straight(u, v, fx0, fy0, radius_eff, taps, spacing, echoes,
                                        kernel, sign)
    else:
        if vec is None:
            pos = tap_positions_streamline(g.texture(h, w), u, v, fx0, fy0, radius_eff, taps,
                                           spacing, echoes, kernel, sign, F32(src_vecfield),
                                           angle, bug)
        else:
            pos = tap_positions_streamline(vec, u, v, fx0, fy0, radius_eff, taps, spacing,
                                           echoes, kernel, sign, F32(src_vecfield), angle, bug)
    acc = walk_taps(src, pos, w_or_h, direction, u, v, bug)
    y = compute_response(acc, den, bug)

    # stage: color_mix -- full color to Rec. 709 luma (FR-010, as the glow codebox)
    luma = (y[..., 0] * LUMA[0] + y[..., 1] * LUMA[1] + y[..., 2] * LUMA[2]).astype(F32)
    if bug == "luma_wrong":
        luma = (y[..., 0] * F32(0.3) + y[..., 1] * F32(0.59) + y[..., 2] * F32(0.11)).astype(F32)
    layer_rgb = [_mix(y[..., c], luma, F32(color_mix)).astype(F32) for c in range(3)]

    # stage: composite (FR-009, G6) and bypass (FR-011, G20)
    s = g.sample(src, u, v)
    comp = []
    for c in range(3):
        driven = np.clip(s[..., c] + layer_rgb[c] * F32(gain), F32(0), F32(1)).astype(F32)
        comp.append(_mix(s[..., c], driven, F32(mix_pct) / F32(100.0)))
    src_a = s[..., 3]
    composite = np.stack(comp + [src_a], axis=-1).astype(F32)
    layer = np.stack(layer_rgb + [np.ones_like(src_a)], axis=-1).astype(F32)
    src_px = np.stack([s[..., 0], s[..., 1], s[..., 2], src_a], axis=-1).astype(F32)
    out1 = _mix(composite, src_px, F32(bypass_gate))
    out2 = _mix(layer, src_px, F32(bypass_gate))
    return out1, out2
