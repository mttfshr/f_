"""
talbot_mirror.py -- NumPy mirror of the f_talbot model (.specify/f_talbot/spec.md, plan.md), written BEFORE the
codebox exists. The mirror is the spec in executable form; the codebox is written against `render` (float32,
stage-decomposed) and the bench diffs the GPU against it.

The module is a stateless generator: every outlet is a function of the texel-centre coordinates and the Params.

Model (spec FR-003, FR-004). x in periods, z the distance in Talbot lengths:

    u(x, z)  = sum over n = -N..N of  c_|n| T_|n| exp(2 pi i (n x - n^2 z))
             = c_0 + 2 sum_{n=1..N} c_n T_n cos(2 pi n x) exp(-2 pi i n^2 z)            (symmetric aperture)
    du/dx    = 2 sum_{n=1..N} c_n T_n (-2 pi n) sin(2 pi n x) exp(-2 pi i n^2 z)
    I = |u|^2,   j = (1/pi) Im(conj(u) du/dx)        (d I / d z + d j / d x = 0)

    Slit(a):        c_0 = a,      c_n = sin(pi n a) / (pi n)
    Phase step(a):  c_0 = 1 - 2a, c_n = -2 sin(pi n a) / (pi n)
    Cosine:         c_0 = 1/2,    c_1 = 1/4, all others 0      (Duty and Soften are ignored)
    T_n = exp(-(n soften / 2)^2), soften 0 .. 1: 0 is hard edges (Slit and Phase step only)

Conventions fixed here (open in the spec and plan, decided at T002; the numbers are in tasks.md):
  - Duty is clamped to [0.05, 0.95]. The aperture is centered at x = 0.
  - Carpet: x = cycles * (nx - 0.5), so a slit is centered on the frame's middle column; z = fract(center + center_clk
    + (ny - 0.5) * span), so the top row is the distance center - span/2 and rows run DOWN.
  - Image: z = fract(center + center_clk); x = cycles * ((nx - 0.5) * W cos(angle) + (ny - 0.5) * H sin(angle)) / W,
    the grating's normal turns by `angle` (degrees) about the frame center; angle 0 is the carpet's x.
  - float32 rule (plan D-3): z reduced by fract before use, x reduced by fract (valid because n is a whole number),
    and each term's phase n x and n^2 z reduced by fract before the 2 pi multiply.
  - Orders cap (spec FR-007): N = max(1, floor(min(orders, d_px / 2, sqrt(H / (2 span)) [carpet only]))), d_px = W / cycles.
  - Gain scales brightness (Intensity and Amplitude gray, Phase hue's value, outlet 2) and the flow vector.
  - Look: Intensity gray = clamp(I gain); Amplitude gray = clamp(|u| gain); Phase hue = HSV(fract(arg u / 2 pi), 1,
    clamp(I gain)). Outlet 2 = clamp(I gain) whatever the Look. All A = 1.
  - Flow, carpet: (j A, I) / (I + |j A| + E_FLOW) in (x, z), A = (W / cycles) / (H / span) turns the periods-and-
    Talbot-lengths slope into a screen slope; X = across, Y = down. Image: tanh(j / J0) along the normal. Encoded
    v * gain * 0.5 + 0.5 clamped to [0, 1], B = 0.5, A = 1 (the f_vecfield contract).

`bug` values are the mutations the tests must catch:
  "no_taper_cosine"    the taper is applied to Cosine too (Soften would then change it),
  "no_zwrap", "no_xwrap"  z, x not reduced by fract: NOT mutations the tests can catch in range (T003: near-neutral;
                       the per-term fract carries the accuracy); kept as switches for the stress notes,
  "cap_no_span"        the Orders cap ignores the vertical limit,
  "no_double"          the symmetric sum omits the factor 2 on the n >= 1 terms.
"""
import numpy as np

import gpu_sim as g  # noqa: E402

F32 = np.float32
TWOPI64 = 2.0 * np.pi
GRATINGS = ("slit", "phase", "cosine")
VIEWS = ("carpet", "image")
LOOKS = ("intensity", "phase", "amplitude")
E_FLOW = 1e-3          # keeps the carpet flow finite where brightness and flux both vanish
J0 = 2.0               # the Image flow's tanh scale, fixed at T002 from the distribution of j (see tasks.md)
DUTY_MIN, DUTY_MAX = 0.05, 0.95
BUGS = ("no_taper_cosine", "no_zwrap", "no_xwrap", "cap_no_span", "no_double")

DEFAULTS = dict(grating="slit", view="carpet", look="intensity", duty=0.5, soften=0.1, depth_amt=0.25, tilt=0.0, center=0.5, span=1.0,
                angle=0.0, gain=1.0, cycles=8.0, orders=64, center_clk=0.0)


# ------------------------------------------------------------------ coefficients and the cap

def coeffs(grating, duty, n_max, dtype=np.float64, soften=0.0, bug=None):
    """(c, T): arrays of length n_max + 1; c[0] is the zero order, c[n] the n-th, T the taper (T[0] = 1)."""
    d = dtype
    a = np.clip(d(duty), d(DUTY_MIN), d(DUTY_MAX))
    n = np.arange(n_max + 1, dtype=d)
    nn = np.where(n == 0, d(1), n)
    if grating == "slit":
        c = np.sin(d(np.pi) * n * a) / (d(np.pi) * nn)
        c[0] = a
    elif grating == "phase":
        c = d(-2) * np.sin(d(np.pi) * n * a) / (d(np.pi) * nn)
        c[0] = d(1) - d(2) * a
    elif grating == "cosine":
        c = np.zeros(n_max + 1, dtype=d)
        c[0] = d(0.5)
        if n_max >= 1:
            c[1] = d(0.25)
    else:
        raise ValueError(grating)
    if soften > 0 and (grating != "cosine" or bug == "no_taper_cosine"):
        t = np.exp(-((n * (d(soften) * d(0.5))) ** 2))
    else:
        t = np.ones(n_max + 1, dtype=d)
    return c, t


def orders_cap(orders, cycles, span, w, h, view="carpet", bug=None):
    """The number of orders the sum uses (spec FR-007): never below 1."""
    d_px = w / cycles
    lim = min(float(orders), d_px / 2.0)
    if view == "carpet" and bug != "cap_no_span":
        lim = min(lim, float(np.sqrt(h / (2.0 * span))))
    return max(1, int(np.floor(lim)))


# ------------------------------------------------------------------ float64 reference (independent code path)

def field_ref(x, z, grating="slit", duty=0.5, soften=0.0, n_max=200):
    """The plain two-sided sum in float64: u and du/dx at arrays x (periods) and z (Talbot lengths), shape-broadcast.
    No symmetry, no wrapping: the reference the symmetric float32 code is checked against."""
    x = np.asarray(x, np.float64)
    z = np.asarray(z, np.float64)
    c, t = coeffs(grating, duty, n_max, np.float64, soften)
    u = np.zeros(np.broadcast(x, z).shape, np.complex128)
    ux = np.zeros_like(u)
    for n in range(-n_max, n_max + 1):
        k = abs(n)
        term = c[k] * t[k] * np.exp(2j * np.pi * (n * x - n * n * z))
        u = u + term
        ux = ux + term * (2j * np.pi * n)
    return u, ux


# ------------------------------------------------------------------ float32 stage-decomposed core

def _fract(a):
    return a - np.floor(a)


def core_f32(x, z, grating, duty, soften, n_cap, bug=None):
    """u and du/dx in float32 at coordinates x (periods) and z (distance), the symmetric sum to n_cap orders.
    Returns (ur, ui, uxr, uxi). Mirrors the codebox's loop: one pass over n, no early exit."""
    x = np.asarray(x, F32)
    z = np.asarray(z, F32)
    zw = z if bug == "no_zwrap" else _fract(z)
    xw = x if bug == "no_xwrap" else _fract(x)
    c, t = coeffs(grating, duty, n_cap, F32, soften, bug)
    two = F32(1) if bug == "no_double" else F32(2)
    ur = np.full(np.broadcast(x, z).shape, c[0], F32)
    ui = np.zeros_like(ur)
    uxr = np.zeros_like(ur)
    uxi = np.zeros_like(ur)
    twopi = F32(TWOPI64)
    for n in range(1, n_cap + 1):
        nf = F32(n)
        tx = _fract(nf * xw)
        tz = _fract((nf * nf) * zw)
        cx, sx = np.cos(twopi * tx), np.sin(twopi * tx)
        cz, sz = np.cos(twopi * tz), np.sin(twopi * tz)
        a = two * c[n] * t[n]
        ur = ur + a * cx * cz
        ui = ui - a * cx * sz
        b = a * (F32(-1) * twopi * nf)
        uxr = uxr + b * sx * cz
        uxi = uxi - b * sx * sz
    return ur, ui, uxr, uxi


# ------------------------------------------------------------------ the render

def _hsv_to_rgb(h, s, v):
    """Hue in turns. The codebox form: three clamped triangle waves (K = fract(h + 1, 2/3, 1/3) * 6)."""
    def ch(off):
        k = _fract(h + F32(off)) * F32(6)
        return v * (F32(1) + s * (np.clip(np.abs(k - F32(3)) - F32(1), 0, 1) - F32(1)))
    return ch(0.0), ch(2.0 / 3.0), ch(1.0 / 3.0)


def coords(w, h, p):
    """(x, z, A, nx_dir, ny_dir): the periods coordinate and the distance at every texel, the flow's aspect factor
    and the grating's normal."""
    nx, ny, _, _ = g.grid(h, w)
    cyc = F32(p["cycles"])
    zc = F32(p["center"]) + F32(p["center_clk"])
    if p["view"] == "carpet":
        x = cyc * (nx - F32(0.5))
        z = zc + (ny - F32(0.5)) * F32(p["span"])
        aspect_a = (F32(w) / cyc) / (F32(h) / F32(p["span"]))
        return x, z, aspect_a, F32(1), F32(0)
    ang = F32(p["angle"]) * F32(np.pi / 180.0)
    ca, sa = np.cos(ang), np.sin(ang)
    x = cyc * ((nx - F32(0.5)) * F32(w) * ca + (ny - F32(0.5)) * F32(h) * sa) / F32(w)
    z = np.full(x.shape, zc, F32)
    return x, z, F32(1), ca, sa


def render(w, h, bug=None, depth=None, **params):
    """Float32 render at w x h: dict with look, flow, inten (each h x w x 4), cap, I (brightness), ur, ui, j."""
    p = dict(DEFAULTS)
    p.update(params)
    x, z, aspect_a, nxd, nyd = coords(w, h, p)
    if depth is not None:                       # FR-013: a connected texture's luminance, h x w in [0, 1]
        d = np.clip(np.asarray(depth, F32), 0, 1)
        x = x + F32(p["tilt"]) * d
        z = z + F32(p["depth_amt"]) * d
    cap = orders_cap(p["orders"], p["cycles"], p["span"], w, h, p["view"], bug)
    ur, ui, uxr, uxi = core_f32(x, z, p["grating"], p["duty"], p["soften"], cap, bug)
    inten = ur * ur + ui * ui
    j = (ur * uxi - ui * uxr) / F32(np.pi)
    gain = F32(p["gain"])
    ones = np.ones_like(ur)
    vis = np.clip(inten * gain, 0, 1)
    if p["look"] == "intensity":
        look = np.stack([vis, vis, vis, ones], -1)
    elif p["look"] == "amplitude":
        a = np.clip(np.sqrt(inten) * gain, 0, 1)
        look = np.stack([a, a, a, ones], -1)
    else:
        hue = _fract(np.arctan2(ui, ur + F32(1e-7)) / F32(TWOPI64))   # the codebox biases atan2 against (0, 0)
        r, gg, b = _hsv_to_rgb(hue, F32(1), vis)
        look = np.stack([r, gg, b, ones], -1)
    if p["view"] == "carpet":
        vx = j * aspect_a
        den = inten + np.abs(vx) + F32(E_FLOW)
        vxn, vyn = vx / den, inten / den
    else:
        m = np.tanh(j / F32(J0))
        vxn, vyn = m * nxd, m * nyd
    flow = np.stack([np.clip(vxn * gain * F32(0.5) + F32(0.5), 0, 1), np.clip(vyn * gain * F32(0.5) + F32(0.5), 0, 1),
                     np.full_like(ur, F32(0.5)), ones], -1)
    scal = np.stack([vis, vis, vis, ones], -1)
    return dict(look=look.astype(F32), flow=flow.astype(F32), inten=scal.astype(F32), cap=cap, I=inten, ur=ur, ui=ui,
                j=j, vx=vxn, vy=vyn)


def bypass_outputs(w, h):
    """bypass_gate = 1: look black A = 1, flow neutral, intensity black A = 1 (spec story 7)."""
    black = np.zeros((h, w, 4), F32)
    black[..., 3] = 1
    neutral = np.full((h, w, 4), 0.5, F32)
    neutral[..., 3] = 1
    return dict(look=black.copy(), flow=neutral, inten=black.copy())
