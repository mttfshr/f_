"""engrave_mirror.py -- NumPy mirror of the planned f_engrave shaders (task T040), float32, written BEFORE the codebox.

Method: aligned phasor kernels (spike candidate E, `spike/cand_e_gabor.py`). Two stages:

  align  one texel per kernel; grid (ceil(aspect / pitch), ceil(1 / pitch)); fed back, one sweep per frame.
         State texel (float32): R, G, B = phase of plates R, G, B (radians); A = line axis (radians) at the kernel.
         Reads: own tensor + 9 state texels = 10.
  draw   per pixel: 9 state texels + own tensor + 3 tone taps (one per line center) + alpha = 14.

A kernel's wave is exp(i (k . (x - c) + phi)), k = (2 pi / pitch) * normal, normal = axis + 90 deg + plate offset.
Phases are float32 scalars read with nearest() at texel centers, so they are never interpolated or quantized (T041).
Lengths are in frame heights; x = norm.x * aspect.

The jitter comes from a permutation-polynomial hash, exact in float32 on both sides (a sin() hash is not).
A zero state is a valid start. Not yet here: softness, min_width, the Single plate mode (T033a).
"""
import numpy as np
import gpu_sim as g

F32 = np.float32
PI = F32(np.pi)
TWOPI = F32(2 * np.pi)
EPS_TRACE = F32(1e-4)
OFFSETS = (0.0, 90.0, 45.0)
STATE_ROWS, STATE_COLS = 180, 320  # the state texture is fixed; the grid uses its top-left corner
JITTER = 0.3  # kernel position spread, in cells
ALIGN_SIGMA = 0.7  # neighbor weight in align: Gaussian width in pitches (equal weights jittered under motion)


def _perm(x):
    v = (F32(34.0) * x + F32(1.0)) * x
    return v - np.floor((v + F32(0.5)) / F32(289.0)) * F32(289.0)


def hash01(ix, iy, k):
    h = _perm(_perm(_perm(np.mod(ix, F32(289.0))) + np.mod(iy, F32(289.0))) + F32(k))
    return (h + F32(0.5)) / F32(289.0)


def centers(ix, iy, pitch):
    """Kernel centers of cells (ix, iy), frame heights."""
    p = F32(pitch)
    lo, j = F32(0.5 - 0.5 * JITTER), F32(JITTER)
    return ((ix + lo + j * hash01(ix, iy, 0)) * p, (iy + lo + j * hash01(ix, iy, 1)) * p)


def pitch_used(width, height, pitch):
    """The grid must fit the state texture."""
    return max(pitch, 1.0 / STATE_ROWS, width / height / STATE_COLS)


def grid_dim(width, height, pitch):
    return int(np.ceil(1.0 / pitch - 1e-4)), int(np.ceil(width / height / pitch - 1e-4))  # (rows, cols)


def _finite(a):
    return np.where(np.isfinite(a), a, F32(0.0)).astype(F32)  # the GPU form of this zap is a T042 question


def line_axis(t, fallback_angle=45.0, coh_floor=0.1):
    """Line axis (radians) from raw tensor texels (..., 4); weak structure blends to fallback_angle (degrees)."""
    t = _finite(t)
    jxx, jxy, jyy = t[..., 0], (t[..., 1] - F32(0.5)) * F32(2.0), t[..., 2]
    trace, diff = jxx + jyy, jxx - jyy
    root = np.sqrt(np.maximum(diff * diff + F32(4.0) * jxy * jxy, 0.0))
    coh = np.clip(root / np.maximum(trace, EPS_TRACE), 0.0, 1.0)
    w = np.clip((coh - F32(coh_floor)) / F32(0.2) + F32(1.0), 0.0, 1.0) if coh_floor > 0 else np.ones_like(coh)
    w = np.where((trace > EPS_TRACE) & (coh > 1e-4), w, F32(0.0))
    # doubled angles: the line axis is the gradient axis + 90 deg, which negates the doubled vector
    inv = F32(1.0) / np.maximum(root, F32(1e-9))
    fb = F32(np.radians(2.0 * fallback_angle))
    x = w * (-diff * inv) + (F32(1.0) - w) * np.cos(fb)
    y = w * (-F32(2.0) * jxy * inv) + (F32(1.0) - w) * np.sin(fb)
    return (F32(0.5) * np.arctan2(y, x + F32(1e-7))).astype(F32)


def _normal(axis, offset):
    a = axis + PI * F32(0.5) + F32(np.radians(offset))
    return np.cos(a), np.sin(a)


def _tensor_at(tensor, x, y, aspect):
    h, w = tensor.shape[:2]
    u = np.clip(x / F32(aspect), 0.5 / w, 1 - 0.5 / w)  # clamp: out of range would wrap
    v = np.clip(y, 0.5 / h, 1 - 0.5 / h)
    return g.nearest(tensor, u, v)


def _state_at(state, ix, iy):
    return g.nearest(state, (ix + F32(0.5)) / F32(STATE_COLS), (iy + F32(0.5)) / F32(STATE_ROWS))


def align(state, tensor, width, height, pitch, offsets=OFFSETS, fallback_angle=45.0, coh_floor=0.1):
    """One sweep over the grid's texels (the shader also computes the unused ones, which nothing reads)."""
    aspect = width / height
    pitch = pitch_used(width, height, pitch)
    rows, cols = grid_dim(width, height, pitch)
    _, _, ix, iy = g.grid(rows, cols)
    cx, cy = centers(ix, iy, pitch)
    axis = line_axis(_tensor_at(tensor, cx, cy, aspect), fallback_angle, coh_floor)
    own = _state_at(state, ix, iy)
    k = TWOPI / F32(pitch)
    full = np.zeros((STATE_ROWS, STATE_COLS, 4), F32)
    out = full[:rows, :cols]
    out[..., 3] = axis
    # the axis is modulo pi: if the stored normal now points the other way, its phase is the conjugate
    flip = np.where(np.cos(axis - own[..., 3]) < 0, F32(-1.0), F32(1.0))
    near = []
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx or dy:
                jx, jy = ix + F32(dx), iy + F32(dy)
                inside = ((jx >= 0) & (jx < cols) & (jy >= 0) & (jy < rows)).astype(F32)
                ox, oy = centers(jx, jy, pitch)
                inside = inside * np.exp(0 - ((cx - ox) ** 2 + (cy - oy) ** 2) / F32((ALIGN_SIGMA * pitch) ** 2))
                near.append((inside, (ox, oy), _state_at(state, jx, jy)))
    for p, offset in enumerate(offsets):
        nx, ny = _normal(axis, offset)
        phi = flip * own[..., p]
        re, im = np.cos(phi), np.sin(phi)
        for inside, (ox, oy), st in near:
            mx, my = _normal(st[..., 3], offset)
            s = np.where(nx * mx + ny * my < 0, F32(-1.0), F32(1.0))
            there = st[..., p] + k * (mx * (cx - ox) + my * (cy - oy))  # the neighbor's wave at this center
            re = re + inside * np.cos(there)
            im = im + inside * s * np.sin(there)
        out[..., p] = np.arctan2(im, re + F32(1e-7))
    return full


def draw(state, tensor, tone, pitch, offsets=OFFSETS, fallback_angle=45.0, coh_floor=0.1, bypass=0.0, parts=False):
    """tone (H, W, 4): one ink per channel; alpha passes through. Returns the line plates (H, W, 4)."""
    h, w = tone.shape[:2]
    if bypass >= 0.5:
        return tone.copy()
    aspect = w / h
    pitch = pitch_used(w, h, pitch)
    rows, cols = grid_dim(w, h, pitch)
    nxn, nyn, _, _ = g.grid(h, w)
    x, y = nxn * F32(aspect), nyn
    axis = line_axis(g.nearest(tensor, nxn, nyn), fallback_angle, coh_floor)
    col, row = np.floor(x / F32(pitch)), np.floor(y / F32(pitch))
    k = TWOPI / F32(pitch)
    cells = []
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            jx, jy = col + F32(dx), row + F32(dy)
            inside = ((jx >= 0) & (jx < cols) & (jy >= 0) & (jy < rows)).astype(F32)
            cx, cy = centers(jx, jy, pitch)
            ex, ey = x - cx, y - cy
            weight = inside * np.exp(0 - (ex * ex + ey * ey) / F32(pitch * pitch))
            cells.append((weight, ex, ey, _state_at(state, jx, jy)))
    out = np.zeros((h, w, 4), F32)
    phases = np.zeros((h, w, 3), F32)
    aa = F32(1.0 / (pitch * h))  # one texel, in pitches
    for p, offset in enumerate(offsets):
        nx, ny = _normal(axis, offset)
        re, im = np.zeros((h, w), F32), np.zeros((h, w), F32)
        for weight, ex, ey, st in cells:
            mx, my = _normal(st[..., 3], offset)
            s = np.where(nx * mx + ny * my < 0, F32(-1.0), F32(1.0))
            ph = k * (mx * ex + my * ey) + st[..., p]
            re = re + weight * np.cos(ph)
            im = im + weight * s * np.sin(ph)
        frac = np.arctan2(im, re + F32(1e-7)) / TWOPI  # signed distance from the line center, in pitches
        # tone at the line's center, so a line's width is set at the line (spec P9)
        u = np.clip(nxn - frac * F32(pitch) * nx / F32(aspect), 0.5 / w, 1 - 0.5 / w)
        v = np.clip(nyn - frac * F32(pitch) * ny, 0.5 / h, 1 - 0.5 / h)
        t = _finite(g.nearest(tone, u, v)[..., p])
        cover = np.clip((t * F32(0.5) - np.abs(frac)) / aa + F32(0.5), 0.0, 1.0)
        out[..., p] = np.where(t >= 1, F32(1.0), np.where(t <= 0, F32(0.0), cover))
        phases[..., p] = frac
    out[..., 3] = _finite(tone[..., 3])
    return (out, phases) if parts else out


def settle(tensor, width, height, pitch, sweeps, state=None, **kw):
    if state is None:
        state = np.zeros((STATE_ROWS, STATE_COLS, 4), F32)
    for _ in range(sweeps):
        state = align(state, tensor, width, height, pitch, **kw)
    return state
