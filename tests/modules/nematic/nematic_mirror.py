"""nematic_mirror.py -- tier-1 NumPy mirror for the not-yet-built f_nematic module
(spec: .specify/stable/f_nematic/spec.md; plan ADR-1 to ADR-5; tasks T020).

Cut from ideas/f_nematic_spike.py (the spike's integrators, same equations and units:
core size 1, relaxation time 1, K = A = 1, gamma 0.1, eta 1). The spike is prior art, not
ground truth: tests compare against closed forms and against the spike's recorded numbers.

What is here
  Nematic          state q = (q1, q2) on an n x n periodic grid, spacing dx:
                     step_C   level C, overdamped Stokes active nematic, one step. Two gradient
                              schemes for the flow's vorticity and strain (plan ADR-3):
                              grad="spectral" (the spike's) or grad="fd" (central differences of u)
                     step_B   level B, relaxational. TEST-ONLY: B ships as nothing (spec N3)
                     flow_field, energy
  seed_noise       the quench: gaussian (the spike's) or uniform with the same std (spec N7)
  contain          non-finite zapped to 0, components clamped (plan ADR-5)
  dt_eff           the cap rule of spec N8
  winding / defect_counts   plaquette winding of arg(q1 + i q2) = 2 phi (spike)
  emit_raw / emit_packed / decode_raw / decode_packed / schlieren   plan ADR-1
  kinematic_q      level A, analytic defect field (spec US4, plan ADR-2)

Evidence labels: float64 numpy FFT throughout (numpy may upcast float32 FFT inputs; results
are cast back to the state dtype, so "float32" here means float32 state and float32 stored
fields with FFT arithmetic of at least that precision, NOT a GPU float32 pipeline).
"""
import numpy as np

TWO_PI = 2.0 * np.pi
F32 = np.float32


class Nematic:
    def __init__(self, n, dx=0.5, dtype=np.float64, K=1.0, A=1.0, gam=0.1, eta=1.0):
        self.n, self.dx, self.dtype = n, dx, dtype
        self.K, self.A, self.gam, self.eta = K, A, gam, eta
        ky = TWO_PI * np.fft.fftfreq(n, d=dx)
        kx = TWO_PI * np.fft.rfftfreq(n, d=dx)
        self.kx = kx[None, :].astype(dtype)
        self.ky = ky[:, None].astype(dtype)
        self.k2 = (self.kx ** 2 + self.ky ** 2).astype(dtype)
        k2s = self.k2.copy()
        k2s[0, 0] = 1.0
        self.ik2 = (1.0 / k2s).astype(dtype)
        self.ik2[0, 0] = 0.0
        self.invd = (1.0 / (gam + eta * self.k2)).astype(dtype)
        self.invd[0, 0] = 0.0

    def rf(self, a):
        return np.fft.rfft2(a, axes=(-2, -1))

    def irf(self, a):
        return np.fft.irfft2(a, s=(self.n, self.n), axes=(-2, -1))

    def grad_x(self, a):
        return (np.roll(a, -1, -1) - np.roll(a, 1, -1)) / (2 * self.dx)

    def grad_y(self, a):
        return (np.roll(a, -1, -2) - np.roll(a, 1, -2)) / (2 * self.dx)

    def step_B(self, q, dt):
        r = self.A * q * (1.0 - (q * q).sum(0))
        return self.irf((self.rf(q) + dt * self.rf(r)) / (1.0 + dt * self.K * self.k2)).astype(self.dtype)

    def flow(self, qh, zeta):
        """Stokes flow hats (ux, uy) from the active force zeta * div Q, divergence free."""
        kx, ky = self.kx, self.ky
        fx = zeta * 1j * (kx * qh[0] + ky * qh[1])
        fy = zeta * 1j * (kx * qh[1] - ky * qh[0])
        kf = (kx * fx + ky * fy) * self.ik2
        return (fx - kx * kf) * self.invd, (fy - ky * kf) * self.invd

    def step_C(self, q, dt, zeta, lam, grad="spectral"):
        """One level C step. Returns (q_new, u_rms)."""
        kx, ky = self.kx, self.ky
        qh = self.rf(q)
        uxh, uyh = self.flow(qh, zeta)
        if grad == "spectral":
            g = self.irf(np.stack([uxh, uyh, 1j * kx * uyh, 1j * ky * uxh, 1j * kx * uxh]))
            ux, uy = g[0], g[1]
            om = 0.5 * (g[2] - g[3])
            exx, exy = g[4], 0.5 * (g[2] + g[3])
        else:
            g = self.irf(np.stack([uxh, uyh]))
            ux, uy = g[0], g[1]
            dxuy, dyux, dxux = self.grad_x(uy), self.grad_y(ux), self.grad_x(ux)
            om = 0.5 * (dxuy - dyux)
            exx, exy = dxux, 0.5 * (dxuy + dyux)
        dqx, dqy = self.grad_x(q), self.grad_y(q)
        rhs = -(ux * dqx + uy * dqy) + self.A * q * (1.0 - (q * q).sum(0))
        rhs[0] += -2.0 * om * q[1] + lam * exx
        rhs[1] += 2.0 * om * q[0] + lam * exy
        qn = self.irf((qh + dt * self.rf(rhs)) / (1.0 + dt * self.K * self.k2))
        return qn.astype(self.dtype), float(np.sqrt((ux * ux + uy * uy).mean()))

    def flow_field(self, q, zeta):
        uxh, uyh = self.flow(self.rf(q), zeta)
        g = self.irf(np.stack([uxh, uyh]))
        return g[0], g[1]

    def energy(self, q):
        dqx, dqy = self.grad_x(q), self.grad_y(q)
        s2 = (q * q).sum(0)
        return float((0.5 * self.K * ((dqx ** 2).sum(0) + (dqy ** 2).sum(0))
                      + 0.25 * self.A * (1.0 - s2) ** 2).mean())


def seed_noise(n, seed, amp=0.1, shape="gauss", dtype=np.float64):
    """The quench. 'uniform' has the same standard deviation as 'gauss' (half-width amp*sqrt(3))."""
    rng = np.random.default_rng(seed)
    if shape == "gauss":
        q = rng.normal(0.0, amp, (2, n, n))
    else:
        h = amp * np.sqrt(3.0)
        q = rng.uniform(-h, h, (2, n, n))
    return q.astype(dtype)


QLIM = 1.5   # provisional containment limit per component (plan ADR-5)


def contain(q):
    q = np.where(np.abs(q) < 1e30, q, 0.0)
    return np.clip(q, -QLIM, QLIM).astype(q.dtype)


def reseed_zero(q, noise):
    """pass stage self-heal: a texel with q = (0, 0) exactly takes the noise."""
    zero = (q[0] == 0) & (q[1] == 0)
    return np.where(zero[None], noise, q)


# Spec N8 (provisional constants): effective step per frame.
DT_CAP = 0.2
C_CAP = 0.4


def dt_eff(rate, zeta, lam, c=C_CAP, cap=DT_CAP):
    lim = c / max(zeta * (1.0 + abs(lam)), 1e-9)
    return min(rate, cap, lim)


# ---------------------------------------------------------------- defects
def wrap(x):
    return x - TWO_PI * np.rint(x / TWO_PI)


def winding(q):
    """Plaquette winding of arg(q1 + i q2) = 2 phi, in units of 2 pi: +1 is a +1/2 defect."""
    a = np.arctan2(q[1], q[0]).astype(np.float64)
    a01 = np.roll(a, -1, 1)
    a11 = np.roll(a01, -1, 0)
    a10 = np.roll(a, -1, 0)
    return np.rint((wrap(a01 - a) + wrap(a11 - a01) + wrap(a10 - a11) + wrap(a - a10)) / TWO_PI)


def defect_counts(q):
    w = winding(q)
    return int((w > 0.5).sum()), int((w < -0.5).sum())


def run_C(sim, q, dt, T, zeta, lam, grad="spectral", rec=10.0, clamp=False):
    """Advance T time units; return (q, series dict). Stops early on blow-up (|q| > 5 or NaN)."""
    steps = int(round(T / dt))
    every = max(1, int(round(rec / dt)))
    ser = {"t": [], "np": [], "nm": [], "S": [], "qmax": []}
    blew = False
    for i in range(steps + 1):
        if i % every == 0:
            npl, nmi = defect_counts(q)
            ser["t"].append(i * dt)
            ser["np"].append(npl)
            ser["nm"].append(nmi)
            ser["S"].append(float(np.sqrt((q * q).sum(0)).mean()))
            ser["qmax"].append(float(np.abs(q).max()))
        if i == steps:
            break
        q, _ = sim.step_C(q, dt, zeta, lam, grad)
        if clamp:
            q = contain(q)
        if (not np.isfinite(q).all()) or float(np.abs(q).max()) > 5.0:
            blew = True
            break
    ser["blew"] = blew
    return q, ser


# ---------------------------------------------------------------- emission (plan ADR-1)
def clamp_unit(q):
    s = np.maximum(1.0, np.sqrt((q * q).sum(0)))
    return q / s


def emit_raw(q):
    """Raw tensor, f_tensor_type.md outlet 0 at strength 1: trace 1, J = 1/2 [[1-c1, -c2],[-c2, 1+c1]]."""
    c1, c2 = clamp_unit(q)
    return np.stack([0.5 * (1.0 - c1), (-0.5 * c2) * 0.5 + 0.5, 0.5 * (1.0 + c1),
                     np.ones_like(c1)], axis=-1)


def emit_packed(q):
    """Packed outlet 1 at strength 1: (cos 2t, sin 2t) of the dominant (gradient) axis t = director + 90
    degrees, which is -q/S (no atan2); B = trace 1; A = coherence = S (clamped)."""
    c = clamp_unit(q)
    s = np.sqrt((c * c).sum(0))
    d = s + 1e-7
    return np.stack([-c[0] / d * 0.5 + 0.5, -c[1] / d * 0.5 + 0.5, np.ones_like(s),
                     np.minimum(s, 1.0)], axis=-1)


def decode_raw(t, strength=1.0):
    """The consumers' decode of outlet 0. Returns (Jxx, Jxy, Jyy)."""
    return t[..., 0] / strength, (t[..., 1] - 0.5) * 2.0 / strength, t[..., 2] / strength


def eigen_axis(jxx, jxy, jyy):
    """Closed-form 2x2 symmetric eigen: (trace, coherence, theta of the dominant axis)."""
    trace = jxx + jyy
    root = np.sqrt((0.5 * (jxx - jyy)) ** 2 + jxy ** 2)
    coh = root / np.maximum(0.5 * trace, 1e-12)
    th = 0.5 * np.arctan2(2.0 * jxy, jxx - jyy)
    return trace, coh, th


def decode_packed(p):
    """Rule 4 of f_tensor_type.md with the +1e-7 bias: theta of the gradient axis."""
    return 0.5 * np.arctan2((p[..., 1] - 0.5) * 2.0 + 1e-7, (p[..., 0] - 0.5) * 2.0)


def director(q):
    return 0.5 * np.arctan2(q[1], q[0])


def axis_error(theta_grad, phi):
    """Angle between the structure axis (theta_grad + 90 deg) and the director phi, mod 180 deg."""
    return np.abs(wrap(2.0 * (theta_grad + 0.5 * np.pi - phi))) / 2.0


def schlieren(q, pol):
    """Crossed-polarizer intensity weighted by S^2: (q2 cos 2p - q1 sin 2p)^2 (spike fig3)."""
    c1, c2 = clamp_unit(q)
    return (c2 * np.cos(2.0 * pol) - c1 * np.sin(2.0 * pol)) ** 2


# ---------------------------------------------------------------- level A (plan ADR-2)
def kinematic_q(n, defects, theta0=0.0, r_core=0.08):
    """Analytic field on [0,1]^2: phi = theta0 + sum s_i atan2(y - y_i, x - x_i), s_i = +/- 1/2;
    S = prod tanh(r_i / r_core) so S -> 0 at every core. defects = [(x, y, s), ...]. Returns q (2,n,n)."""
    ys, xs = np.mgrid[0:n, 0:n]
    x = (xs + 0.5) / n
    y = (ys + 0.5) / n
    phi = np.full((n, n), theta0, np.float64)
    S = np.ones((n, n), np.float64)
    for (xi, yi, s) in defects:
        phi += s * np.arctan2(y - yi, x - xi + 1e-12)
        S *= np.tanh(np.hypot(x - xi, y - yi) / r_core)
    return np.stack([S * np.cos(2.0 * phi), S * np.sin(2.0 * phi)])


# ---------------------------------------------------------------- render stage, Phase 1 (src/f_nematic/codebox_enc.gen)
THETA2_0 = 0.8       # 2 * theta0 in the codebox (ang2 starts at 0.8)
R_CORE = 0.05        # core radius in frame-height units
PAIR_R = 0.10        # half separation of a +/- 1/2 pair


def pair_positions(k, nd, ph, asp):
    """Centre and the two defect positions of pair k, as in the codebox (frame-height units)."""
    ringw = 1.0 if nd >= 2 else 0.0
    ak = TWO_PI * k / nd + 0.6
    wob = TWO_PI * 2 * ph + k * 1.7
    cx = ringw * 0.34 * asp * np.cos(ak) + 0.04 * np.cos(wob)
    cy = ringw * 0.30 * np.sin(ak) + 0.04 * np.sin(wob)
    th = TWO_PI * ph * (k + 1) + 1.1 * k
    dx, dy = PAIR_R * np.cos(th), PAIR_R * np.sin(th)
    return (cx + dx, cy + dy), (cx - dx, cy - dy)


def kinematic_render(h, w, defects=1.0, ph=0.0, dtype=np.float64):
    """Level A at (h, w) exactly as codebox_enc.gen computes it: q (2, h, w). Texel-centre norm."""
    ys, xs = np.mgrid[0:h, 0:w]
    nx = (xs + 0.5) / w
    ny = (ys + 0.5) / h
    asp = w / h
    x = (nx - 0.5) * asp
    y = ny - 0.5
    nd = int(np.clip(np.floor(defects + 0.5), 1, 4))
    ang2 = np.full((h, w), THETA2_0, np.float64)
    smul = np.ones((h, w), np.float64)
    for k in range(nd):
        (xp, yp), (xm, ym) = pair_positions(k, nd, ph, asp)
        ang2 += np.arctan2(y - yp, x - xp + 1e-7) - np.arctan2(y - ym, x - xm + 1e-7)
        smul *= np.tanh(np.hypot(x - xp, y - yp) / R_CORE) * np.tanh(np.hypot(x - xm, y - ym) / R_CORE)
    return np.stack([smul * np.cos(ang2), smul * np.sin(ang2)]).astype(dtype)


def encode_outlets(q, look=0.0, bypass=0.0):
    """The codebox's three outlets from q (2, h, w): (raw, packed, schlieren), each (h, w, 4)."""
    c1, c2 = clamp_unit(q)
    raw = np.stack([0.5 * (1 - c1), 0.5 - 0.25 * c2, 0.5 * (1 + c1), np.ones_like(c1)], axis=-1)
    cm = np.sqrt(c1 * c1 + c2 * c2)
    cd = cm + 1e-7
    packed = np.stack([0.5 - 0.5 * c1 / cd, 0.5 - 0.5 * c2 / cd, np.ones_like(c1), np.minimum(cm, 1.0)], axis=-1)
    pol = look * np.pi / 180.0
    sch = (c2 * np.cos(2 * pol) - c1 * np.sin(2 * pol)) ** 2
    schl = np.stack([sch, sch, sch, np.ones_like(sch)], axis=-1)
    if bypass >= 0.5:
        raw = np.broadcast_to(np.array([0.0, 0.5, 0.0, 1.0]), raw.shape).copy()
        packed = np.broadcast_to(np.array([0.5, 0.5, 0.0, 0.0]), packed.shape).copy()
        schl = np.broadcast_to(np.array([0.0, 0.0, 0.0, 1.0]), schl.shape).copy()
    return raw, packed, schl


# ---------------------------------------------------------------- the solver chain, Phase 3 (stage by stage)
# Texture packing (float32 RGBA), the DFT template's: state / real fields (field1, 0, field2, 0); spectral
# R,G = Re,Im of field1 and B,A = Re,Im of field2. State = (q1, 0, q2, 0); u = (ux, 0, uy, 0).
# Gradient scheme (b) of plan ADR-3 (central differences of u in real space), chosen 2026-11-27 after T026 and the
# long-run comparison (measure_phase0.py scheme): defect statistics agree with the spike's spectral gradients to a few percent.
NSOL = 128           # solver size (spec N9)
ETA = 1.0            # fixed (spike units)
KELAS = 1.0          # elastic constant K (spike units)
LAND = 1.0           # Landau coefficient A (spike units)


def _bins(n, L):
    m = np.fft.fftfreq(n, 1.0 / n)                    # signed bin index
    k = TWO_PI * m / L
    kx = k[None, :] * np.ones((n, 1))
    ky = k[:, None] * np.ones((1, n))
    nyq_x = (np.abs(m)[None, :] == n // 2) * np.ones((n, 1))
    nyq_y = (np.abs(m)[:, None] == n // 2) * np.ones((1, n))
    return kx, ky, kx * (1 - nyq_x), ky * (1 - nyq_y)  # full kx, ky, operator kxo, kyo (Nyquist zeroed)


def pack(a, b):
    z = np.zeros_like(a)
    return np.stack([a, z, b, z], axis=-1)


def stage_fwd(tex):
    """fx then fy: the 2-D forward DFT of the two fields."""
    f1 = np.fft.fft2(tex[..., 0] + 1j * tex[..., 1])
    f2 = np.fft.fft2(tex[..., 2] + 1j * tex[..., 3])
    return np.stack([f1.real, f1.imag, f2.real, f2.imag], axis=-1)


def stage_inv_real(tex):
    """iy then ix: the 2-D inverse DFT, real parts, non-finite zapped: (field1, 0, field2, 0)."""
    f1 = np.fft.ifft2(tex[..., 0] + 1j * tex[..., 1]).real
    f2 = np.fft.ifft2(tex[..., 2] + 1j * tex[..., 3]).real
    f1 = np.where(np.abs(f1) < 1e30, f1, 0.0)
    f2 = np.where(np.abs(f2) < 1e30, f2, 0.0)
    return pack(f1, f2)


def stage_flow(qh, zeta, gam, L):
    """Per bin: active force zeta div Q, divergence-free projection, divide by (gam + eta k^2). Output hats of u."""
    n = qh.shape[0]
    kx, ky, kxo, kyo = _bins(n, L)
    k2 = kx * kx + ky * ky
    k2o = kxo * kxo + kyo * kyo
    ik2 = np.where(k2o > 0, 1.0 / np.maximum(k2o, 1e-30), 0.0)
    q1 = qh[..., 0] + 1j * qh[..., 1]
    q2 = qh[..., 2] + 1j * qh[..., 3]
    fx = zeta * 1j * (kxo * q1 + kyo * q2)
    fy = zeta * 1j * (kxo * q2 - kyo * q1)
    kf = (kxo * fx + kyo * fy) * ik2
    fx = fx - kxo * kf
    fy = fy - kyo * kf
    dc = (np.abs(kx) + np.abs(ky)) == 0
    inv = np.where(dc, 0.0, 1.0 / (gam + ETA * k2))
    ux, uy = fx * inv, fy * inv
    return np.stack([ux.real, ux.imag, uy.real, uy.imag], axis=-1)


def _roll_grad(a, dx):
    gx = (np.roll(a, -1, 1) - np.roll(a, 1, 1)) / (2 * dx)
    gy = (np.roll(a, -1, 0) - np.roll(a, 1, 0)) / (2 * dx)
    return gx, gy


def stage_rhs(u_tex, q_tex, dt, lam, L):
    """Real space, periodic central differences: q + dt * rhs, packed (q1', 0, q2', 0)."""
    n = q_tex.shape[0]
    dx = L / n
    q1, q2 = q_tex[..., 0], q_tex[..., 2]
    ux, uy = u_tex[..., 0], u_tex[..., 2]
    dq1x, dq1y = _roll_grad(q1, dx)
    dq2x, dq2y = _roll_grad(q2, dx)
    dxux, dyux = _roll_grad(ux, dx)
    dxuy, dyuy = _roll_grad(uy, dx)
    om = 0.5 * (dxuy - dyux)
    exx, exy = dxux, 0.5 * (dxuy + dyux)
    s2 = q1 * q1 + q2 * q2
    r1 = -(ux * dq1x + uy * dq1y) + LAND * q1 * (1 - s2) - 2.0 * om * q2 + lam * exx
    r2 = -(ux * dq2x + uy * dq2y) + LAND * q2 * (1 - s2) + 2.0 * om * q1 + lam * exy
    return pack(q1 + dt * r1, q2 + dt * r2)


def stage_upd(tex, dt, L):
    """Per bin: divide by (1 + dt K k^2) (the implicit elastic term; every bin, the k = 0 bin included)."""
    n = tex.shape[0]
    kx, ky, _, _ = _bins(n, L)
    g = 1.0 / (1.0 + dt * KELAS * (kx * kx + ky * ky))
    return tex * g[..., None]


def stage_nl(tex, lim=QLIM):
    out = tex.copy()
    for c in (0, 2):
        v = np.where(np.abs(out[..., c]) < 1e30, out[..., c], 0.0)
        out[..., c] = np.clip(v, -lim, lim)
    return out


def step_chain(state, dt, zeta, lam, gam, L):
    """One solver frame through the stages: state texture (q1, 0, q2, 0) to the next state texture."""
    qh = stage_fwd(state)
    uh = stage_flow(qh, zeta, gam, L)
    u = stage_inv_real(uh)
    r = stage_rhs(u, state, dt, lam, L)
    rh = stage_fwd(r)
    return stage_nl(stage_inv_real(stage_upd(rh, dt, L)))


def dt_frame(rate, zeta, lam):
    """The step the stages compute from the Params (spec N8, ceiling 0.2 per Matt 2026-11-27)."""
    return min(rate, C_CAP / max(zeta * (1.0 + abs(lam)), 1e-9))
