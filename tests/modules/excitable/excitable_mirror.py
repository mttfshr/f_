"""excitable_mirror.py -- tier-1 NumPy mirror of f_excitable (spec FR-002 to FR-006, tasks T001, T002).

FitzHugh-Nagumo on a periodic grid, forward Euler, float32, the f_gs stepper layout (one step = one substep):
    du/dt = u - u^3/3 - v + lap(u)/h^2        dv/dt = eps (u + a - b v)
Constants are the ones the spike settled (ideas/f_excitable_spike.md, ideas/f_excitable_spike.py): h 1, eps 0.08,
a 0.5, b 0.8, dtmax 0.2 (0.8 of the diffusion limit h^2/4), 8 substeps per frame. The kinetics are from model memory,
not checked against a source. The stimulus is added once per frame, before the substeps.

State: (rows, cols, 2) float32, u and v. Row 0 is the first row of the array; nothing here depends on GL's flip.
"""
import numpy as np

from ca_mirror import rand

F = np.float32

H = 1.0
EPS, A, B = 0.08, 0.5, 0.8
DTMAX = 0.2
SUBSTEPS = 8
UE = 1.8                       # excited level: kicks and the clamp's ceiling
U_LO, V_LO, V_HI = -2.5, -1.5, 1.5
BLOCK = 4                      # Noise kicks hit BLOCK x BLOCK blocks (a single texel does not nucleate)


def rest():
    """Real root of -u^3/3 + u (1 - 1/b) - a/b = 0, and v = (u + a) / b."""
    r = np.roots([-1 / 3, 0, 1 - 1 / B, -A / B])
    u = float(r[np.abs(r.imag) < 1e-9].real[0])
    return u, (u + A) / B


def new_state(rows, cols):
    u, v = rest()
    s = np.empty((rows, cols, 2), F)
    s[..., 0], s[..., 1] = u, v
    return s


def lap(f):
    return (np.roll(f, 1, 0) + np.roll(f, -1, 0) + np.roll(f, 1, 1) + np.roll(f, -1, 1)) - F(4) * f


def step(s, rate=1.0, eps=EPS, a=A):
    """One substep. dt = rate x DTMAX."""
    u, v = s[..., 0], s[..., 1]
    dt = F(rate * DTMAX)
    du = u - u * u * u / F(3) - v + lap(u) / F(H * H)
    dv = F(eps) * (u + F(a) - F(B) * v)
    out = np.empty_like(s)
    out[..., 0] = np.clip(u + dt * du, U_LO, UE)
    out[..., 1] = np.clip(v + dt * dv, V_LO, V_HI)
    return out


def stim(prev, cur, mode=0, gain=3.0, floor=0.02):
    """The kick per cell: mode 0 Difference (|luma now - luma before|), mode 1 Level (luma). Below floor: none.
    prev None (the first frame) gives no kick in Difference mode."""
    if mode == 1:
        s = cur.astype(F)
    elif prev is None:
        return np.zeros_like(cur, F)
    else:
        s = np.abs(cur.astype(F) - prev.astype(F))
    return np.where(s > F(floor), s, F(0)) * F(gain)


def kick(s, k):
    out = s.copy()
    out[..., 0] = np.minimum(s[..., 0] + k, UE)
    return out


def noise_kicks(rows, cols, frame, reset, rate):
    """Boolean mask of kicked cells: each BLOCK x BLOCK block draws once per frame; `rate` is the chance per
    block per frame (stream 7)."""
    by, bx = (rows + BLOCK - 1) // BLOCK, (cols + BLOCK - 1) // BLOCK
    ys, xs = np.mgrid[0:rows, 0:cols]
    return rand(xs // BLOCK, ys // BLOCK, frame, reset, 7) < F(rate)


def seed_spiral(rows, cols):
    """A wave segment moving right over the top half with a refractory tail behind it (the spike's seed); its two
    free ends curl into a counter-rotating spiral pair."""
    s = new_state(rows, cols)
    band, mid = 8, cols // 2
    s[: rows // 2, mid - band: mid, 0] = UE
    s[: rows // 2, : mid - band, 1] = 1.0
    return s


def frame(s, prev, cur, p, n):
    """One rendered frame: stimulus kick, noise kicks, then SUBSTEPS substeps. p: dict of rate, eps, a, gain, floor,
    mode, noise, reset. Returns the new state."""
    rows, cols = s.shape[:2]
    if cur is not None:
        s = kick(s, stim(prev, cur, p.get("mode", 0), p.get("gain", 3.0), p.get("floor", 0.02)))
    if p.get("noise", 0.0) > 0:
        m = noise_kicks(rows, cols, n, p.get("reset", 0), p["noise"])
        s = s.copy()
        s[..., 0] = np.where(m, F(UE), s[..., 0])
    for _ in range(SUBSTEPS):
        s = step(s, p.get("rate", 1.0), p.get("eps", EPS), p.get("a", A))
    return s


def disc_frames(rows, cols, speed, n, radius=8):
    ys, xs = np.mgrid[0:rows, 0:cols]
    out = []
    for t in range(n):
        cx = (12 + speed * t) % (cols - 24) + 12
        out.append((((xs - cx) ** 2 + (ys - rows / 2) ** 2) <= radius ** 2).astype(F))
    return out
