"""
rt_mirror.py -- NumPy mirror of the f_rt model (.specify/stable/f_rt/spec.md, plan.md), written BEFORE the codeboxes exist.
One function per stage of the plan's chain, in float32; the codeboxes are written against these.

Chain (one frame):   seed -> dye (carried by LAST frame's velocity) -> adv (reads the NEW density) -> fx -> fy ->
                     spec -> iy -> ix -> velocity state ;  enc (render size) reads the velocity and the density.

Textures (float32 RGBA, row 0 at the top of the frame, +y is down):
  density (dye)    R = d in [0, 1], G B A = carried color    DYE x DYE texels
                   (Down, Ring: G = B = A = d at the drop; Image: the picture's r g b)
  velocity state   R = u, G = 0, B = v, A = 0 (f_vf_fluid)  SOL x SOL texels
                   (Finger: u and v are only the divergence-free part u'; G = the relaxed vorticity w)

Finger mode (spec amendment A1): Darcy flow with viscosity exp(R (1 - c)) and static roughness k, c = the injected thin
fluid: w = -grad(ln mu - ln k) x (U + u'), u' = the flow with curl w, U = the radial source, computed where it is used.

Domain (plan D-2): periodic, `aspect` wide and 1 high (aspect = W / H of the render size). Velocities and distances are
in domain units (frame heights), so a displacement of u * dt moves u * dt / aspect in normalized x.

The solver stages share f_vf_fluid's math: its projection, decay, DFT and ix cleanup are imported from
tests/modules/fluid/fluid_mirror.py; only the wavenumbers differ (kx = 2 pi mx / aspect).

## Sources
- scratch/rt/rt_movie.py and build_rt_patch3.py (Claude's own test code, 2026-12-20). Took: structure, constants.
- tests/modules/fluid/fluid_mirror.py (this library). Took: solver math.
- A spectral solver on a rectangular periodic domain (scaled wavenumbers): from model memory, checked by test_rt.py
  (divergence-free in domain units, round ring), not against a reference.
- Saffman and Taylor 1958, Proc. R. Soc. A 245; Tan and Homsy 1988, Phys. Fluids 31. From model memory, not reread.
  Took: the instability, and the vorticity form with log viscosity (Finger mode).
- scratch/st/ (Claude's spike, 2026-12-21). Took: the model, one relaxed solve per frame.

Run the tests:  tests/run.sh tests/modules/rt/test_rt.py
"""
import os
import sys
from dataclasses import dataclass, replace

import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "fluid"))

import fluid_mirror as fm  # noqa: E402
from gpu_sim import F32, TWOPI, grid, store_float32  # noqa: E402

# ------------------------------------------------------------------ constants (T008; see .specify/stable/f_rt/tasks.md)

SOL = 256                   # velocity grid
DYE = 512                   # density grid of the offline tests (the module runs it at the render size)
DT = 0.01
DRAG = 0.5
LOAD_HOLD = 3               # draw bangs `load` stays 1 after a drop (the f_ks reset)
SALT_WRAP = 1000            # the drop counter wraps here

VISC_LO, VISC_HI = 0.03, 0.20       # dial 0..1 -> f_vf_fluid viscosity, linear
BUOY_MAX = 0.0048                   # dial 0..1 -> velocity per frame at density 1, linear
RIPPLES_MIN, RIPPLES_MAX = 5, 24
FLOW_MAX = 8.0                      # number box `Flow`, default 1

EDGE = 0.006                # half-width of every soft boundary, domain units
SLAB_Y = 0.40               # starting boundary (Down)
SLAB_TOP = (0.03, 0.09)     # the slab fades in here, so it does not meet the bottom across the wrap
RING_IN, RING_OUT = 0.27, 0.37      # starting ring radii (times min(aspect, 1))
ROUGH = 0.004               # ripple amplitude (slab); the ring uses 0.75 of it
WEIGHTS = (0.5, 0.7, 1.0, 0.6)
SLAB_OFFSETS = (-4, -1, 2, 4)       # waves per frame height = Ripples + these (times aspect, rounded)
RING_OFFSETS = (-2, 2, 7, 10)       # waves around the ring = Ripples + these
PHASES = (0.13, 0.61, 0.37, 0.82)           # turns, at salt 0
PHASE_STEPS = (0.6180340, 0.7548777, 0.5698403, 0.4301597)     # turns added per salt
BEND = 0.12                 # picture: boundary shift per unit of luminance above the line's mean
BEND_TAPS = 16

POUR_RATE, DRAIN_RATE = 0.15, 0.08
PICTURE_RATE = 0.005        # Image pour: share of the picture fed in per frame
THRESH_SOFT = 0.02          # Image pour: brightness range over which Thresh opens
PHASE_RATE = 0.0007         # source ripple phase (turns) per frame
PHASE_FRAMES = 100000       # counter wrap: 70 turns, so the 1.7x and 2.3x terms wrap without a jump
SLAB_SRC = dict(rise=(0.02, 0.04), edge=0.10, amp=0.012, waves=(5, 8, 13))
SLAB_DRAIN = (0.86, 0.94)
RING_SRC = dict(rise=0.34, edge=0.39, amp=0.008, waves=(7, 11, 17))
RING_DRAIN = (0.08, 0.16)
GRAVITY_FADE = (0.02, 0.12)         # ring: gravity fades to zero toward the center

LUMA = (0.299, 0.587, 0.114)
RAMP_AT = (0.0, 0.2, 0.5, 0.8, 1.0)
RAMP = np.array([[6, 8, 20], [30, 40, 110], [190, 60, 40], [250, 160, 50], [255, 236, 190]], F32) / F32(255.0)

# Finger mode (T028; see .specify/stable/f_rt/tasks.md)
RATIO_LO, RATIO_HI = 2.0, 4.0       # Viscosity 0..1 -> R = ln(thick / thin), linear
RATE_MAX = 1.33e-3                  # Buoyancy 0..1 -> injected area per frame, frame heights^2, linear
INJECT_R = 0.05             # starting disk radius (times min(aspect, 1))
INJECT_HOLD = 0.8           # c is held at 1 inside this share of it
INJECT_ROUGH = 0.03         # lumps on the starting edge, share of the radius
ROUGHNESS = 0.25            # standard deviation of ln k
ROUGH_WAVES = 12            # plane waves summed for ln k, about 2 x Ripples waves per frame height
SRC_MAX = 0.032             # Image sources: Drive 0..1 -> divergence per frame inside a source
SRC_SOFT = 0.05             # brightness width of the source edge
SINK_CAP = 10.0             # largest ratio of source mean to sink-weight mean
RELAX = 0.5                 # share of the new vorticity taken each frame
DIFFUSION = 0.02            # 4-neighbor diffusion of c per frame, in texels of a 512 high density grid


@dataclass(frozen=True)
class Params:
    buoyancy: float = 0.5       # dial 0..1
    viscosity: float = 0.3      # dial 0..1
    ripples: int = 9            # whole number
    pour: bool = False          # Mode
    ring: bool = False          # Shape Ring
    image: bool = False         # Shape Image (falls like Down)
    gray: bool = False          # Look
    thresh: float = 0.0         # Image pour: feed only what is at least this bright
    flow: float = 1.0           # outlet 1 gain
    aspect: float = 1.0         # render W / H
    salt: int = 0
    frame: int = 0              # draw-bang counter (pour ripple drift)
    bypass_gate: float = 0.0
    finger: bool = False        # Physics: Finger
    cut: float = 0.35           # Finger in Image: darker than this is a source
    from_light: bool = False    # Invert: lighter areas are the sources
    bend: float = 0.0           # Down and Ring: how far the picture pushes the starting edge

    def with_(self, **kw):
        return replace(self, **kw)


def visc_solver(dial):
    return VISC_LO + (VISC_HI - VISC_LO) * float(dial)


def buoy_solver(dial):
    return BUOY_MAX * float(dial)


# ------------------------------------------------------------------ helpers

def smooth(a, b, x):
    t = np.clip((x - F32(a)) / F32(b - a), F32(0), F32(1))
    return (t * t * (F32(3) - F32(2) * t)).astype(F32)


def periodic(tex, u, v):
    """Manual 4-tap bilinear with wrapped integer indices (codebox_adv's read). tex is (h, w) or (h, w, c)."""
    h, w = tex.shape[:2]
    fx = np.asarray(u, F32) * F32(w) - F32(0.5)
    fy = np.asarray(v, F32) * F32(h) - F32(0.5)
    x0, y0 = np.floor(fx), np.floor(fy)
    tx, ty = (fx - x0).astype(F32), (fy - y0).astype(F32)
    xa = x0.astype(np.int64) % w
    ya = y0.astype(np.int64) % h
    xb, yb = (xa + 1) % w, (ya + 1) % h
    if tex.ndim == 3:
        tx, ty = tx[..., None], ty[..., None]
    one = F32(1)
    top = tex[ya, xa] * (one - tx) + tex[ya, xb] * tx
    bot = tex[yb, xa] * (one - tx) + tex[yb, xb] * tx
    return (top * (one - ty) + bot * ty).astype(F32)


def gray_tex(d):
    t = np.empty(d.shape + (4,), F32)
    t[..., 0] = t[..., 1] = t[..., 2] = d
    t[..., 3] = 1.0
    return t


def size(n):
    """(w, h) of a density grid given as one number (square) or as (w, h)."""
    return (n, n) if np.isscalar(n) else tuple(n)


def diffusion(h):
    """The diffusion weight on a grid h texels high: the same width in the frame at any render size."""
    return min(DIFFUSION * (h / 512.0) ** 2, 0.2)


def block(c, n):
    """The density `c` on the n x n velocity grid: the mean of 4 nearest reads, 1/4 of a velocity texel off center."""
    h, w = c.shape
    nx, ny, _, _ = grid(n, n)
    o = F32(0.25 / n)
    ix = [np.floor((nx + s * o) * F32(w)).astype(np.int64) for s in (-1, 1)]
    iy = [np.floor((ny + s * o) * F32(h)).astype(np.int64) for s in (-1, 1)]
    return (sum(c[y, x] for y in iy for x in ix) * F32(0.25)).astype(F32)


def dye_tex(d, rgb=None):
    """The dye layout: density in R, the carried color in G B A (the density again when there is no color)."""
    t = np.empty(d.shape + (4,), F32)
    t[..., 0] = d
    t[..., 1:] = d[..., None] if rgb is None else rgb
    return t


def luma(tex):
    return (tex[..., 0] * F32(LUMA[0]) + tex[..., 1] * F32(LUMA[1]) + tex[..., 2] * F32(LUMA[2])).astype(F32)


def centered(nx, ny, aspect):
    """Offset from the frame center and its length, domain units."""
    rx = (nx - F32(0.5)) * F32(aspect)
    ry = ny - F32(0.5)
    return rx, ry, np.sqrt(rx * rx + ry * ry).astype(F32)


def ripple(coord, waves, phases, weights=WEIGHTS):
    s = np.zeros_like(coord)
    for m, p, a in zip(waves, phases, weights):
        s += F32(a) * np.sin(TWOPI * (F32(m) * coord + F32(p)))
    return s


def salted_phases(salt):
    return tuple(float(np.mod(F32(p) + F32(salt) * F32(g), F32(1))) for p, g in zip(PHASES, PHASE_STEPS))


def slab_waves(ripples, aspect):
    return tuple(max(1, int(np.floor((ripples + o) * aspect + 0.5))) for o in SLAB_OFFSETS)


def ring_waves(ripples):
    return tuple(max(1, ripples + o) for o in RING_OFFSETS)


def turns(rx, ry):
    return (np.arctan2(ry, rx + F32(1e-7)) / TWOPI).astype(F32)


def ratio(dial):
    return RATIO_LO + (RATIO_HI - RATIO_LO) * float(dial)


def source(nx, ny, p, dt=DT):
    """The radial source U at normalized (nx, ny), velocity units: it adds Buoyancy x RATE_MAX of area per frame."""
    rx, ry, r = centered(nx, ny, p.aspect)
    r0 = F32(INJECT_R * min(float(p.aspect), 1.0))
    q = F32(RATE_MAX * float(p.buoyancy) / dt)
    k = q / (TWOPI * np.maximum(r * r, r0 * r0))
    return (k * rx).astype(F32), (k * ry).astype(F32)


def roughness(n, p):
    """ln k on the velocity grid: ROUGH_WAVES periodic plane waves, redrawn on every drop."""
    nx, ny, _, _ = grid(n, n)
    s = np.zeros_like(nx)
    for i in range(ROUGH_WAVES):
        turn = (i * 0.6180340 + 0.11) % 1.0
        size = p.ripples * (1.3 + 1.4 * ((i * 0.7548777 + 0.29) % 1.0))
        mx = np.floor(size * np.cos(2 * np.pi * turn) * p.aspect + 0.5)
        my = np.floor(size * np.sin(2 * np.pi * turn) + 0.5)
        phase = (i * 0.5698403 + p.salt * (0.4301597 + 0.0731 * i)) % 1.0
        s += np.sin(TWOPI * (F32(mx) * nx + F32(my) * ny + F32(phase)))
    return (s * F32(ROUGHNESS * np.sqrt(2.0 / ROUGH_WAVES))).astype(F32)


def sources(picture, nx, ny, p):
    """(s, w): source strength and sink weight of the picture at normalized (nx, ny). No picture reads as black."""
    tex = (np.zeros(nx.shape + (4,), F32) if picture is None
           else fm.sample(picture, nx, ny, wrap=False, oob="clamp"))
    lum = np.clip(luma(tex), F32(0), F32(1))
    if p.from_light:
        lum = F32(1) - lum
    s = np.clip((F32(p.cut) - lum) / F32(SRC_SOFT), F32(0), F32(1))      # Cut 0: nothing
    far = np.clip((lum - F32(p.cut)) / F32(max(1.0 - p.cut, 1e-3)), F32(0), F32(1))
    return s.astype(F32), ((F32(1) - s) * far * far * far * far).astype(F32)


# ------------------------------------------------------------------ stages

def seed(p, picture=None, n=DYE):
    """Starting density. `picture` is a render-size RGBA texture or None (unconnected: same as all black)."""
    w, h = size(n)
    nx, ny, _, _ = grid(h, w)
    phases = salted_phases(p.salt)
    bend = np.zeros_like(nx)
    s = min(float(p.aspect), 1.0)
    if p.finger:
        # a small disk with a lumpy edge; Image: the picture is the thick fluid and only gives the colors
        rx, ry, r = centered(nx, ny, p.aspect)
        lump = ripple(turns(rx, ry), ring_waves(p.ripples), phases) / F32(sum(WEIGHTS))
        d = smooth(-EDGE, EDGE, F32(INJECT_R * s) * (F32(1) + F32(INJECT_ROUGH) * lump) - r).astype(F32)
        if not p.image:
            return dye_tex(d)
        rgb = (np.zeros(nx.shape + (3,), F32) if picture is None
               else fm.sample(picture, nx, ny, wrap=False, oob="clamp")[..., :3])
        return dye_tex(sources(picture, nx, ny, p)[0], rgb)
    if p.image:
        # the picture itself: brightness is the density, its colors ride along. The ripples wobble where it is read
        if picture is None:
            return dye_tex(np.zeros_like(nx), np.zeros(nx.shape + (3,), F32))
        yy = ny - F32(ROUGH) * ripple(nx, slab_waves(p.ripples, p.aspect), phases)
        tex = fm.sample(picture, nx, yy, wrap=False, oob="clamp")
        return dye_tex(np.clip(luma(tex), F32(0), F32(1)).astype(F32), tex[..., :3])
    if picture is not None:
        # luminance minus its mean along the undisturbed boundary: an all-one-value picture bends nothing
        lum = luma(fm.sample(picture, nx, ny, wrap=False, oob="clamp"))
        a = (np.arange(BEND_TAPS, dtype=F32) + F32(0.5)) / F32(BEND_TAPS)
        if p.ring:
            px = F32(0.5) + F32(RING_IN * s / p.aspect) * np.cos(TWOPI * a)
            py = F32(0.5) + F32(RING_IN * s) * np.sin(TWOPI * a)
        else:
            px, py = a, np.full_like(a, SLAB_Y)
        mean = F32(luma(fm.sample(picture, px, py, wrap=False, oob="clamp")).mean())
        bend = F32(BEND) * F32(p.bend) * (lum - mean)
    if p.ring:
        rx, ry, r = centered(nx, ny, p.aspect)
        wob = ripple(turns(rx, ry), ring_waves(p.ripples), phases)
        inner = (F32(RING_IN) + F32(0.75 * ROUGH) * wob - bend) * F32(s)          # bright = more heavy fluid
        d = smooth(-EDGE, EDGE, r - inner) * smooth(-EDGE, EDGE, F32(RING_OUT * s) - r)
    else:
        wob = ripple(nx, slab_waves(p.ripples, p.aspect), phases)
        edge = F32(SLAB_Y) + F32(ROUGH) * wob + bend
        d = smooth(-EDGE, EDGE, edge - ny) * smooth(*SLAB_TOP, ny)
    return dye_tex(d.astype(F32))


def pour_fields(p, n=DYE):
    """(source, drain) weights in [0, 1] on the density grid."""
    w, h = size(n)
    nx, ny, _, _ = grid(h, w)
    ph = F32(np.mod(p.frame, PHASE_FRAMES)) * F32(PHASE_RATE)
    drift = (ph, F32(-1.7) * ph, F32(2.3) * ph)
    weights = (0.5, 0.7, 1.0)
    if p.ring:
        s = min(float(p.aspect), 1.0)
        rx, ry, r = centered(nx, ny, p.aspect)
        r = r / F32(s)
        wob = ripple(turns(rx, ry), RING_SRC["waves"], drift, weights)
        src = (smooth(-EDGE, EDGE, r - (F32(RING_SRC["rise"]) + F32(RING_SRC["amp"]) * wob))
               * smooth(-EDGE, EDGE, F32(RING_SRC["edge"]) - r))
        drn = F32(1) - smooth(*RING_DRAIN, r)
    else:
        waves = tuple(max(1, int(np.floor(m * p.aspect + 0.5))) for m in SLAB_SRC["waves"])
        wob = ripple(nx, waves, drift, weights)
        src = (smooth(*SLAB_SRC["rise"], ny)
               * smooth(-EDGE, EDGE, F32(SLAB_SRC["edge"]) + F32(SLAB_SRC["amp"]) * wob - ny))
        drn = smooth(*SLAB_DRAIN, ny)
    return src.astype(F32), drn.astype(F32)


def dye_step(dye, vel, start, p, load=False, dt=DT, picture=None):
    """Carry the density with last frame's velocity, pour and drain, or take the seed on a drop. In Image, Pour feeds
    the whole picture as it is now (brightness and color) where it is at least `thresh` bright; no drain."""
    if load:
        return start.copy()
    h, w = dye.shape[:2]
    nx, ny, _, _ = grid(h, w)
    u = periodic(vel[..., 0], nx, ny)
    v = periodic(vel[..., 2], nx, ny)
    if p.finger:
        su, sv = (F32(0), F32(0)) if p.image else source(nx, ny, p, dt)     # Image: the state holds the whole flow
        # no re-entry: the departure point stops at the outermost texel centers
        hx, hy = F32(0.5 / w), F32(0.5 / h)
        px = np.clip(nx - (u + su) * F32(dt) / F32(p.aspect), hx, F32(1) - hx)
        py = np.clip(ny - (v + sv) * F32(dt), hy, F32(1) - hy)
        carried = periodic(dye, px, py)
        d = carried[..., 0]
        c0 = dye[..., 0]
        pad = np.pad(c0, 1, mode="edge")
        lap = pad[:-2, 1:-1] + pad[2:, 1:-1] + pad[1:-1, :-2] + pad[1:-1, 2:] - F32(4) * c0
        d = np.clip(d + F32(diffusion(h)) * lap, F32(0), F32(1))
        if p.image:
            d = np.maximum(d, sources(picture, nx, ny, p)[0]).astype(F32)
        else:
            r = centered(nx, ny, p.aspect)[2]
            d = np.where(r < F32(INJECT_HOLD * INJECT_R * min(float(p.aspect), 1.0)), F32(1), d).astype(F32)
        return dye_tex(d, carried[..., 1:].astype(F32) if p.image else None)
    carried = periodic(dye, nx - u * F32(dt) / F32(p.aspect), ny - v * F32(dt))
    d, rgb = carried[..., 0], carried[..., 1:]
    if p.pour:
        src, drn = pour_fields(p, (w, h))
        if p.image:
            tex = (np.zeros(nx.shape + (4,), F32) if picture is None
                   else fm.sample(picture, nx, ny, wrap=False, oob="clamp"))
            lum = np.clip(luma(tex), F32(0), F32(1))
            # Invert: Thresh keeps the darkest parts (what is fed is still the brightness; adv turns gravity round)
            w = F32(PICTURE_RATE) * smooth(p.thresh - THRESH_SOFT, p.thresh, F32(1) - lum if p.from_light else lum)
            d = d + (lum - d) * w
            rgb = rgb + (tex[..., :3] - rgb) * w[..., None]
        else:
            d = d + (F32(1) - d) * F32(POUR_RATE) * src
            d = d * (F32(1) - F32(DRAIN_RATE) * drn)
    return dye_tex(d.astype(F32), rgb.astype(F32))


def gravity(n, p):
    """Unit pull per velocity texel: down, or toward the center, fading out at the middle."""
    nx, ny, _, _ = grid(n, n)
    if not p.ring:
        return np.zeros_like(nx), np.ones_like(nx)
    s = min(float(p.aspect), 1.0)
    rx, ry, r = centered(nx, ny, p.aspect)
    w = smooth(GRAVITY_FADE[0] * s, GRAVITY_FADE[1] * s, r)
    r = r + F32(1e-6)
    return (-rx / r * w).astype(F32), (-ry / r * w).astype(F32)


def adv(vel, dye, p, load=False, dt=DT, picture=None):
    """Self-advect the velocity and add buoyancy from the density (2 x 2 average); zero on a drop."""
    n = vel.shape[0]
    out = np.zeros_like(vel)
    if load:
        return out
    nx, ny, _, _ = grid(n, n)
    if p.finger:
        # the vorticity of Darcy flow from the NEW density and LAST frame's flow, taken half way (RELAX)
        c = block(dye[..., 0], n)
        lnm = (F32(-ratio(p.viscosity)) * c - roughness(n, p)).astype(F32)
        lx = (np.roll(lnm, -1, 1) - np.roll(lnm, 1, 1)) * F32(n / (2.0 * p.aspect))
        ly = (np.roll(lnm, -1, 0) - np.roll(lnm, 1, 0)) * F32(n / 2.0)
        su, sv = (F32(0), F32(0)) if p.image else source(nx, ny, p, dt)
        w = -(lx * (vel[..., 2] + sv) - ly * (vel[..., 0] + su))
        out[..., 0] = vel[..., 1] + F32(RELAX) * (w - vel[..., 1])
        if p.image:
            # the mean of 4 reads per velocity texel (at the density grid's texel centers): a single read of a larger
            # picture is nearest-like on the GPU and aliases
            fx, fy, _, _ = grid(2 * n, 2 * n)
            s, sink = (a.reshape(n, 2, n, 2).mean((1, 3), dtype=F32) for a in sources(picture, fx, fy, p))
            q = F32(SRC_MAX * float(p.buoyancy) / dt)
            out[..., 2], out[..., 3] = q * s, q * sink
        return store_float32(out)
    u, v = vel[..., 0], vel[..., 2]
    a = periodic(vel, nx - u * F32(dt) / F32(p.aspect), ny - v * F32(dt))
    rho = block(dye[..., 0], n)
    gx, gy = gravity(n, p)
    force = F32(buoy_solver(p.buoyancy)) * rho
    if p.image and p.from_light:
        force = -force      # Invert: dark is heavy. The same as density 1 - rho, since the uniform part is projected out
    out[..., 0] = a[..., 0] + force * gx
    out[..., 2] = a[..., 2] + force * gy
    return store_float32(out)


def wavenumbers(n, aspect):
    """(k2, kxo, kyo) on the domain: kx = 2 pi mx / aspect, ky = 2 pi my; the Nyquist bin is zero in kxo, kyo."""
    _, _, cx, cy = grid(n, n)
    mx = np.where(cx < n / 2, cx, cx - F32(n)).astype(F32)
    my = np.where(cy < n / 2, cy, cy - F32(n)).astype(F32)
    kx, ky = (TWOPI * mx / F32(aspect)).astype(F32), (TWOPI * my).astype(F32)
    kxo = np.where(np.abs(mx) == n / 2, F32(0), kx).astype(F32)
    kyo = np.where(np.abs(my) == n / 2, F32(0), ky).astype(F32)
    return kx * kx + ky * ky, kxo, kyo


def spec(tex, p, drag=DRAG, dt=DT):
    """Projection, viscosity and drag decay, mean flow zeroed."""
    k2, kxo, kyo = wavenumbers(tex.shape[0], p.aspect)
    if p.finger:
        # u'-hat = (i ky, -i kx) w-hat / k^2, plus i w-hat on u so w comes back in the imaginary part. No decay.
        wr, wi = tex[..., 0], tex[..., 1]
        k2o = kxo * kxo + kyo * kyo
        ik2 = np.where(k2o > 0, F32(1) / np.where(k2o > 0, k2o, F32(1)), F32(0)).astype(F32)
        # B, A: two real fields in one transform. Separate them, balance the sink by bin 0, and add -i k Q / k^2
        n = tex.shape[0]
        back = (-np.arange(n)) % n
        zr, zi = tex[..., 2], tex[..., 3]
        mr, mi = zr[back][:, back], zi[back][:, back]
        half = F32(0.5)
        sr, si = half * (zr + mr), half * (zi - mi)
        kr, ki = half * (zi + mi), -half * (zr - mr)
        r = F32(min(float(zr[0, 0]) / float(zi[0, 0]), SINK_CAP)) if zi[0, 0] > 1e-9 else F32(0)
        qr, qi = sr - r * kr, si - r * ki
        return store_float32(np.stack([-kyo * wi * ik2 - wi + kxo * qi * ik2, kyo * wr * ik2 + wr - kxo * qr * ik2,
                                       kxo * wi * ik2 + kyo * qi * ik2, -kxo * wr * ik2 - kyo * qr * ik2], -1))
    ur, ui, vr, vi = fm.project_vec(tex[..., 0], tex[..., 1], tex[..., 2], tex[..., 3], kxo, kyo)
    g = fm.decay(k2, fm.visc_to_nudt(visc_solver(p.viscosity)), drag, dt).copy()
    g[0, 0] = 0.0
    return store_float32(np.stack([ur * g, ui * g, vr * g, vi * g], -1))


def solve(vel, dye, p, load=False, picture=None):
    """adv -> fx -> fy -> spec -> iy -> ix."""
    t = fm.ifft2_np(spec(fm.fft2_np(adv(vel, dye, p, load, picture=picture)), p))
    out = fm.ix_cleanup(t)
    if p.finger:
        out[..., 1] = np.where(np.abs(t[..., 1]) < 1e30, t[..., 1], F32(0))      # ix keeps w beside u
    return out


def ramp(d):
    return np.stack([np.interp(d, RAMP_AT, RAMP[:, c]) for c in range(3)], -1).astype(F32)


def encode_velocity(vel, flow):
    """f_vecfield with the direction kept when the gain clips it (plan D-7)."""
    gu, gv = F32(flow) * vel[..., 0], F32(flow) * vel[..., 1]
    k = F32(1) / np.maximum(np.maximum(np.abs(gu), np.abs(gv)), F32(1))
    e = np.empty(gu.shape + (4,), F32)
    e[..., 0] = F32(0.5) + F32(0.5) * gu * k
    e[..., 1] = F32(0.5) + F32(0.5) * gv * k
    e[..., 2], e[..., 3] = 0.5, 1.0
    return e


def enc(vel, dye, p, size):
    """(look, velocity vecfield, density gray) at render size (h, w)."""
    h, w = size
    nx, ny, _, _ = grid(h, w)
    d = periodic(dye[..., 0], nx, ny)
    uv = periodic(np.stack([vel[..., 0], vel[..., 2]], -1), nx, ny)
    dens = gray_tex(d)
    look = dens.copy()
    if not p.gray:
        look[..., :3] = periodic(dye[..., 1:], nx, ny) if p.image else ramp(d)
    if p.finger and not p.image:
        su, sv = source(nx, ny, p)
        uv = (uv + np.stack([su, sv], -1)).astype(F32)
    uv[..., 0] /= F32(p.aspect)          # frame heights to fractions of the frame width
    flow = encode_velocity(uv, p.flow)
    if p.bypass_gate >= 0.5:
        black = gray_tex(np.zeros_like(d))
        return black, fm.neutral(h, w), black.copy()
    return look, flow, dens


# ------------------------------------------------------------------ the module

class Sim:
    """The two feedback loops and the drop logic. `p` may be replaced between frames."""

    def __init__(self, p=Params(), picture=None, sol=SOL, dye=DYE):
        self.p, self.picture, self.sol, self.n = p, picture, sol, dye
        self.vel = fm.zero_state(sol)
        self.dye = dye_tex(np.zeros(size(dye)[::-1], F32))
        self.held = 0
        self.drop(advance=False)

    def drop(self, advance=True):
        if advance:
            self.p = self.p.with_(salt=(self.p.salt + 1) % SALT_WRAP)
        self.held = LOAD_HOLD

    def step(self, frames=1):
        for _ in range(frames):
            load = self.held > 0
            start = seed(self.p, self.picture, self.n) if load else None
            self.dye = dye_step(self.dye, self.vel, start, self.p, load, picture=self.picture)
            self.vel = solve(self.vel, self.dye, self.p, load, picture=self.picture)
            self.held = max(0, self.held - 1)
            self.p = self.p.with_(frame=(self.p.frame + 1) % PHASE_FRAMES)
        return self

    @property
    def d(self):
        return self.dye[..., 0]
