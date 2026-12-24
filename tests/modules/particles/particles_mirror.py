"""
particles_mirror.py -- float32 NumPy mirror of src/f_particles/codebox_update.gen (f_particles UPDATE stage), in the codebox's own order of
operations. Hand translation, nothing parses the codebox. Written 2026-11-29 (Claude, offline). Extends tests/records/particles_mirror.py (the
Field-only scratch mirror, bench-verified in T2.1) with Descend, respawn, reset and the unconnected-field guard.

step(state, field, seed, *, fw, fh, nstate, push_mode, speed_pct, respawn_pct, rphase, roff, reset_gate)
  state (n, n, 4) float32 (R, G = position); field (fh, fw, 4) float32 (Field: vecfield R, G; Descend: scalar in R); seed (n, n, 4) float32.
Returns the new state: R, G the position, B, A the velocity (field texels per frame). ease: 0 is off; otherwise Descend and Ascend slow down within `ease` (scalar units) of the dark (Descend) or bright (Ascend) attractor level.
bug (mutations the tests must catch): "descend_sign" (Descend climbs instead of descends), "swap_xy" (the gradient's x and y swapped), "inertia_ignored" (the old velocity is dropped).
"""
import numpy as np

F32 = np.float32
GFLOOR = F32(0.00001)


def _wrap(x, hi):
    return (x - np.floor(x / F32(hi)) * F32(hi)).astype(F32)


def _sample_bilinear(tex, u, v):
    """GenExpr sample() of a (h, w, 4) float32 texture at normalized (u, v), clamp, bilinear (the guard's four fixed points)."""
    h, w = tex.shape[:2]
    fx, fy = u * w - 0.5, v * h - 0.5
    x0, y0 = int(np.floor(fx)), int(np.floor(fy))
    tx, ty = fx - x0, fy - y0

    def at(x, y):
        return tex[min(max(y, 0), h - 1), min(max(x, 0), w - 1)]
    return (at(x0, y0) * (1 - tx) + at(x0 + 1, y0) * tx) * (1 - ty) + (at(x0, y0 + 1) * (1 - tx) + at(x0 + 1, y0 + 1) * tx) * ty


def field_present(field):
    s = 0.0
    for u, v in ((0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)):
        p = _sample_bilinear(field, u, v)
        s += float(p[0]) + float(p[1])
    return 1.0 if s > 0.0 else 0.0


def step(state, field, seed, *, fw, fh, nstate, push_mode, speed_pct, respawn_pct=0.0, rphase=0.0, roff=0.0, reset_gate=0.0, inertia=0.0, ease=0.0, bug=None):
    fw, fh, nstate = F32(fw), F32(fh), F32(nstate)
    px, py = state[..., 0].astype(F32), state[..., 1].astype(F32)
    fx, fy = (px * fw - F32(0.5)).astype(F32), (py * fh - F32(0.5)).astype(F32)
    x0, y0 = np.floor(fx).astype(F32), np.floor(fy).astype(F32)
    tx, ty = (fx - x0).astype(F32), (fy - y0).astype(F32)
    xa, xb = _wrap(x0, fw), _wrap(x0 + F32(1), fw)
    ya, yb = _wrap(y0, fh), _wrap(y0 + F32(1), fh)
    ia, ib, ja, jb = xa.astype(int), xb.astype(int), ya.astype(int), yb.astype(int)
    spd = F32(speed_pct) / F32(100.0) * fh
    present = F32(field_present(field))
    R = field[..., 0].astype(F32)
    G = field[..., 1].astype(F32)

    def blend(a, b, c, d):
        return ((a * (F32(1) - tx) + b * tx) * (F32(1) - ty) + (c * (F32(1) - tx) + d * tx) * ty).astype(F32)

    if push_mode > 0.5:                      # 1 Descend, 2 Ascend
        H, W = R.shape

        def gradx(xi, yi):                       # central difference at texel (xi, yi), periodic wrap
            return ((R[yi % H, (xi + 1) % W] - R[yi % H, (xi - 1) % W]) * F32(0.5)).astype(F32)

        def grady(xi, yi):
            return ((R[(yi + 1) % H, xi % W] - R[(yi - 1) % H, xi % W]) * F32(0.5)).astype(F32)
        corners = ((ia, ja), (ib, ja), (ia, jb), (ib, jb))
        gx = [gradx(xi, yi) for xi, yi in corners]
        gy = [grady(xi, yi) for xi, yi in corners]
        mg = [np.maximum(np.sqrt(gx[k] * gx[k] + gy[k] * gy[k]), GFLOOR).astype(F32) for k in range(4)]
        dx = blend(gx[0] / mg[0], gx[1] / mg[1], gx[2] / mg[2], gx[3] / mg[3])
        dy = blend(gy[0] / mg[0], gy[1] / mg[1], gy[2] / mg[2], gy[3] / mg[3])
        if bug == "swap_xy":
            dx, dy = dy, dx
        sgn = F32(1) if (push_mode > 1.5) != (bug == "descend_sign") else F32(-1)        # Ascend (push_mode 2) climbs, Descend descends
        # Ease: slow down near the attractor. The attractor's level is 0 (Descend: dark) or 1 (Ascend: bright); within `ease` of it (in scalar units) the speed shrinks linearly to 0.
        sc = blend(R[ja, ia], R[ja, ib], R[jb, ia], R[jb, ib])
        lvl = (F32(1) - sc) if push_mode > 1.5 else sc
        tp = np.clip(lvl / F32(ease), F32(0), F32(1)).astype(F32) if ease > 0.0 else F32(1)
        vx, vy = (sgn * dx * spd * tp).astype(F32), (sgn * dy * spd * tp).astype(F32)
    else:
        fr = blend(R[ja, ia], R[ja, ib], R[jb, ia], R[jb, ib])
        fg = blend(G[ja, ia], G[ja, ib], G[jb, ia], G[jb, ib])
        vx, vy = ((fr - F32(0.5)) * F32(2.0) * spd * (fw / fh)).astype(F32), ((fg - F32(0.5)) * F32(2.0) * spd).astype(F32)
    vx, vy = (vx * present).astype(F32), (vy * present).astype(F32)

    # inertia: the push is the target velocity; the particle's velocity (state B, A, field texels per frame) relaxes toward it
    ine = F32(inertia)
    ovx, ovy = state[..., 2].astype(F32), state[..., 3].astype(F32)
    if bug == "inertia_ignored":
        ovx, ovy = np.zeros_like(ovx), np.zeros_like(ovy)
    svx = (ine * ovx + (F32(1) - ine) * vx).astype(F32)
    svy = (ine * ovy + (F32(1) - ine) * vy).astype(F32)

    npx = (px + svx / fw).astype(F32)
    npy = (py + svy / fh).astype(F32)
    npx, npy = (npx - np.floor(npx)).astype(F32), (npy - np.floor(npy)).astype(F32)

    n = state.shape[0]
    iy, ix = np.mgrid[0:n, 0:n].astype(F32)
    total = nstate * nstate
    sidx = (iy * nstate + ix + F32(roff))
    sidx = (sidx - np.floor(sidx / total) * total).astype(F32)
    sx = (sidx - np.floor(sidx / nstate) * nstate).astype(F32)
    sy = np.floor(sidx / nstate).astype(F32)
    rx, ry = seed[sy.astype(int), sx.astype(int), 0], seed[sy.astype(int), sx.astype(int), 1]
    u = seed[..., 2].astype(F32)
    t = (u + F32(rphase)).astype(F32)
    rsp = ((t - np.floor(t)) < F32(respawn_pct) / F32(100.0))
    npx, npy = np.where(rsp, rx, npx).astype(F32), np.where(rsp, ry, npy).astype(F32)
    svx, svy = np.where(rsp, F32(0), svx).astype(F32), np.where(rsp, F32(0), svy).astype(F32)
    if reset_gate > 0.5:
        npx, npy = seed[..., 0].astype(F32), seed[..., 1].astype(F32)
        svx, svy = np.zeros_like(svx), np.zeros_like(svy)
    out = np.zeros(state.shape, F32)
    out[..., 0], out[..., 1], out[..., 2], out[..., 3] = npx, npy, svx, svy
    return out
