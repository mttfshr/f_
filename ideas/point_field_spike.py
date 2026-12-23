"""point_field_spike.py -- can marks from f_singularities become a smooth force field? (2026-12-22, Claude, offline NumPy)

Plan: ideas/point_readers_downstream.md section 3, T1.1 to T1.5, plus a closed loop and field-mediated flocking (section 4).
Chain under test: marks (R plus, G minus) -> 0.5 + 0.5 * k * (P - M), blurred -> f_vf_fieldmap (rotate 90) -> vecfield.

LIMITS, written before the first run:
  T1.1 speed profile within 2% of the closed form (a Gaussian potential) at its peak, peak radius within 1 texel of sigma, square AND 16:9.
  T1.2 opposite charges turn opposite ways; two marks = sum of each alone, within 1%.
  T1.3 on real states, a core "reads" if the curl there has the sign of its charge and is a local extremum within sigma / 2.
       At least 75% must read (stop rule 1) at some sigma of at least 1.5% of the frame height (the mark radius cap it must beat).
  T1.4 quarter-size blur within 5% of the full-size one, including odd render sizes (stop rule 2), for one-texel marks and for discs.
  T1.5 per-charge dials: weights (+1, +1) give the same spin on both charges.
  LOOP 10,000 steps, reader driving the field it reads: bounded, and the defect count neither locks at 0 nor exceeds 3x the undriven count.
  FLOCK 10,000 steps, 6,000 agents through three blurred fields: bounded, does not collapse (densest 1% of cells hold < 25% of agents).
Run: uv run --no-project --with numpy --with scipy --with pillow python3 ideas/point_field_spike.py [t1 t3 t4 loop flock]
"""
import os, sys, time
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
for p in ("tests/lib", "tests/modules/singularities", "tests/modules/nematic", "tests/modules/cgl", "tests/modules/vf_fieldmap"):
    sys.path.insert(0, os.path.join(ROOT, p))
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, maximum_filter, zoom
import singularities_mirror as sm, nematic_mirror as nm, cgl_mirror as cm
from vf_fieldmap_mirror import vf_fieldmap
OUT = os.path.join(ROOT, "scratch/experiments/point_field")
blur = lambda a, s: gaussian_filter(a.astype(np.float64), s, mode="wrap")


def chain(P, M, sigma, wp=1.0, wm=-1.0, rotate=90.0, scale_px=1.0, gain=None):
    """Marks to vecfield through the real f_vf_fieldmap mirror. k normalizes the potential of one mark to 1."""
    h, w = P.shape
    pot = blur(wp * P + wm * M, sigma) * 2 * np.pi * sigma ** 2
    tex = np.ones((h, w, 4), np.float32)
    tex[..., :3] = (0.5 + 0.125 * pot)[..., None]
    f = vf_fieldmap(tex, gain=gain or sigma * 2.0, scale=scale_px / h, rotate=rotate, thresh=-2.0)
    return (f[..., 0] - .5) * 2, (f[..., 1] - .5) * 2, pot


def curl(vx, vy):
    return (np.roll(vy, -1, 1) - np.roll(vy, 1, 1) - np.roll(vx, -1, 0) + np.roll(vx, 1, 0)) / 2


def t1():
    for h, w in ((256, 256), (360, 640)):
        for s in (6.0, 12.0):
            P, M = np.zeros((h, w)), np.zeros((h, w)); cy, cx = h // 2, w // 2; P[cy, cx] = 1
            vx, vy, _ = chain(P, M, s)
            r = np.arange(1, int(4 * s)); gain = 2 * s
            want = 0.125 * gain * 2 * r / s ** 2 * np.exp(-r ** 2 / (2 * s ** 2))     # difference over 2 texels
            horiz, vert = np.abs(vy[cy, cx + r]), np.abs(vx[cy + r, cx])
            e = [float(np.abs(g - want).max() / want.max()) for g in (horiz, vert)]
            print(f"T1.1 {w}x{h} sigma {s}: error along x {e[0]:.3f}, along y {e[1]:.3f}; peak at r = {r[horiz.argmax()]}, {r[vert.argmax()]}")
        a, b = np.zeros((h, w)), np.zeros((h, w)); a[h // 2, w // 2 - 15] = 1; b[h // 2, w // 2 + 15] = 1; z = a * 0
        both, one, two = chain(a, b, 8.), chain(a, z, 8.), chain(z, b, 8.)
        e = np.abs(both[1] - one[1] - two[1]).max() / np.abs(both[1]).max()
        c, same = curl(both[0], both[1]), curl(*chain(a, b, 8., 1, 1)[:2])
        pa, pb = (h // 2, w // 2 - 15), (h // 2, w // 2 + 15)
        print(f"T1.2 {w}x{h}: superposition error {e:.4f}; curl at plus {c[pa]:+.3f}, minus {c[pb]:+.3f}; T1.5 same-spin weights {same[pa]:+.3f}, {same[pb]:+.3f}")


def states():
    sim = nm.Nematic(128); out = {}
    for name, z in (("nematic active 2", 2.0), ("nematic active 4", 4.0)):
        q = nm.seed_noise(128, 0); L = []
        for i in range(6000):
            q, _ = sim.step_C(q, 0.05, z, 0.0)
            if i >= 3000 and i % 500 == 0: L.append(q.copy())
        out[name] = [sm.winding_xy(q[0], q[1]) for q in L]
    n, L = 256, 200.0; k2 = cm.kgrid2(n, L)
    for name, c1, eps in (("cgl turbulence", 2.0, -1.0),):
        c3 = cm.derive_c3(c1, eps); rng = np.random.default_rng(0)
        A = .5 * (rng.normal(size=(n, n)) + 1j * rng.normal(size=(n, n))); W = []
        for i in range(4000):
            A = cm.ref_strang_step(A, k2, c1, c3, 0.1)
            if i >= 2000 and i % 400 == 0: W.append(sm.winding_xy(A.real, A.imag))
        out[name] = W
    return out


def t3():
    for name, Ws in states().items():
        n = Ws[0].shape[0]; cores = np.mean([(w != 0).sum() for w in Ws])
        print(f"T1.3 {name}: {n} grid, {cores:.0f} cores, mean spacing {100 / np.sqrt(cores):.1f}% of height")
        for pct in (0.8, 1.5, 2.5, 4.0, 6.0, 9.0):
            s = pct / 100 * n; ok = sign = tot = 0
            for w in Ws:
                P, M = (w > 0) * 1.0, (w < 0) * 1.0
                pot = blur(P - M, s); gy = (np.roll(pot, -1, 0) - np.roll(pot, 1, 0)) / 2; gx = (np.roll(pot, -1, 1) - np.roll(pot, 1, 1)) / 2
                c = -curl(-gy, gx)                     # hill turns one way: positive here at a plus
                rad = max(1, int(round(s / 2))); hi = maximum_filter(c, 3, mode="wrap") == c; lo = maximum_filter(-c, 3, mode="wrap") == -c
                nh = maximum_filter((hi & (c > 0)).astype(np.uint8), 2 * rad + 1, mode="wrap"); nl = maximum_filter((lo & (c < 0)).astype(np.uint8), 2 * rad + 1, mode="wrap")
                p, m = w > 0, w < 0
                sign += (c[p] > 0).sum() + (c[m] < 0).sum(); ok += ((c[p] > 0) & (nh[p] > 0)).sum() + ((c[m] < 0) & (nl[m] > 0)).sum(); tot += p.sum() + m.sum()
            print(f"   sigma {pct:>4}% of height: right spin {100 * sign / tot:5.1f}%   reads {100 * ok / tot:5.1f}%")


def t4():
    rng = np.random.default_rng(1)
    for h, w in ((720, 1280), (1080, 1920), (719, 1277), (1081, 1917)):
        P = np.zeros((h, w)); P[rng.integers(0, h, 60), rng.integers(0, w, 60)] = 1
        disc = sm.coverage(sm.distance(sm.hdist(P > 0, 8), 8), 8., .5)
        s = .03 * h; lh, lw = h // 4, w // 4
        yy, xx = (np.arange(lh) + .5) / lh * h - .5, (np.arange(lw) + .5) / lw * w - .5
        def bil(a):                                      # one bilinear read per small texel: what a plain resize does
            y0, x0 = np.floor(yy).astype(int), np.floor(xx).astype(int); ty, tx = (yy - y0)[:, None], (xx - x0)[None]
            g = lambda j, i: a[np.ix_((y0 + j) % h, (x0 + i) % w)]
            return (g(0, 0) * (1 - tx) + g(0, 1) * tx) * (1 - ty) + (g(1, 0) * (1 - tx) + g(1, 1) * tx) * ty
        def area(a):                                     # exact area sum: every full texel lands somewhere
            ey, ex = np.linspace(0, h, lh + 1), np.linspace(0, w, lw + 1)
            C = np.pad(a.cumsum(0).cumsum(1), ((1, 0), (1, 0)))
            f = lambda C, e, ax: np.take(C, np.floor(e).astype(int), ax) + (np.take(C, np.minimum(np.floor(e).astype(int) + 1, C.shape[ax] - 1), ax) - np.take(C, np.floor(e).astype(int), ax)) * ((e % 1)[:, None] if ax == 0 else (e % 1)[None])
            D = f(f(C, ey, 0), ex, 1); return np.diff(np.diff(D, axis=0), axis=1) / ((h / lh) * (w / lw))
        row = []
        for nm_, m in (("texel", P), ("disc", disc)):
            full = blur(m, s); ref = full[np.ix_(np.round(yy).astype(int) % h, np.round(xx).astype(int) % w)]
            for rd, fn in (("one read", bil), ("area", area)):
                lo = gaussian_filter(fn(m), (s * lh / h, s * lw / w), mode="wrap"); row.append(f"{nm_}/{rd} {np.abs(lo - ref).max() / ref.max():.3f}")
        print(f"T1.4 {w}x{h}: " + "; ".join(row))


def loop():
    n = 128
    for zeta, tag in ((2.0, "active"), (0.0, "passive (dies out on its own)")):
        for g in (0.0, 0.5, 2.0, 6.0, -2.0, -6.0):
            sim = nm.Nematic(n); q = nm.seed_noise(n, 0); s = .04 * n; cnt = []; vmax = 0; t = time.time()
            ky, kx = sim.ky, sim.kx; G = np.exp(-.5 * (s * sim.dx) ** 2 * sim.k2)
            for i in range(10000):
                q, _ = sim.step_C(q, 0.05, zeta, 0.0, grad="fd")
                if g:
                    w = sm.winding_xy(q[0], q[1]); ph = np.fft.rfft2(w * 1.0) * G * 2 * np.pi * s ** 2
                    ux, uy = g * np.fft.irfft2(-1j * ky * ph, s=(n, n)), g * np.fft.irfft2(1j * kx * ph, s=(n, n))
                    om = .5 * (sim.grad_x(uy) - sim.grad_y(ux)); vmax = max(vmax, float(np.hypot(ux, uy).max()))
                    dq = -(ux * sim.grad_x(q) + uy * sim.grad_y(q)); dq[0] += -2 * om * q[1]; dq[1] += 2 * om * q[0]
                    q = nm.contain(q + 0.05 * dq)
                if i % 100 == 99: cnt.append(sum(nm.defect_counts(q)))
            c = np.array(cnt); print(f"LOOP {tag}, gain {g:+.1f}: cores at 10/25/50/100%: {c[9]}, {c[24]}, {c[49]}, {c[-1]}; late mean {c[50:].mean():.1f} (sd {c[50:].std():.1f}); top speed {vmax:.2f}; |q| max {np.abs(q).max():.2f}; finite {np.isfinite(q).all()}  [{time.time() - t:.0f} s]", flush=True)
            if g in (0, 6.0, -6.0):
                Image.fromarray((255 * np.clip(q[0] * .5 + .5, 0, 1)).astype(np.uint8)).resize((384, 384)).save(f"{OUT}/loop_{'act' if zeta else 'pas'}_{g:+.0f}.png")


def flock(only=None):
    N, n = 6000, 128
    for name, coh, ali, sep in (("align only", 0, 1, 0), ("cohesion only", 1, 0, 0), ("cohere + separate", 1, 0, 1), ("all three", 1, 1, 1), ("all, cohesion x4", 4, 1, 1), ("all, separation x4", 1, 1, 4), ("all, separation x1.5", 1, 1, 1.5), ("all, separation x2", 1, 1, 2), ("all, separation x3", 1, 1, 3)):
        if only and name not in only: continue
        rng = np.random.default_rng(0); x = rng.random((N, 2)) * n; a = rng.random(N) * 2 * np.pi; v = .3 * np.stack([np.cos(a), np.sin(a)], 1); rec = []; prev = None
        for i in range(10000):
            ix = x.astype(int) % n; f = ix[:, 1] * n + ix[:, 0]
            D = np.bincount(f, minlength=n * n).reshape(n, n) * 1.; V = [np.bincount(f, v[:, k], n * n).reshape(n, n) for k in (0, 1)]
            Dw, Dn = blur(D, 6), blur(D, 1.5); grd = lambda F, ax: (np.roll(F, -1, ax) - np.roll(F, 1, ax)) / 2
            at = lambda F: F[ix[:, 1], ix[:, 0]]; m = N / n ** 2; acc = np.zeros_like(v)
            for k, ax in ((0, 1), (1, 0)):
                if coh: acc[:, k] += coh * .02 * 6 * at(grd(Dw, ax)) / m
                if sep: acc[:, k] -= sep * .02 * 1.5 * at(grd(Dn, ax)) / m
                if ali: acc[:, k] += ali * .1 * (at(blur(V[k], 3)) / np.maximum(at(blur(D, 3)), 1e-6) - v[:, k])
            v = v + np.clip(acc, -.2, .2) + rng.normal(0, .02, v.shape); sp = np.hypot(*v.T)[:, None]; v = v / np.maximum(sp, 1e-6) * (.3 + .9 * (np.minimum(sp, 1.0) - .3)); x = (x + v) % n
            if i % 1000 == 999:
                top = np.sort(D.ravel())[::-1][:n * n // 100].sum() / N; e = v / np.hypot(*v.T)[:, None]; rec.append((top, np.hypot(*e.mean(0))))
        r = np.array(rec); print(f"FLOCK {name}: densest 1% holds {100 * r[-5:, 0].mean():.0f}% (range {100 * r[:, 0].min():.0f} to {100 * r[:, 0].max():.0f}); common heading {r[-5:, 1].mean():.2f}", flush=True)
        Image.fromarray((255 * np.clip(blur(D, .7) / 3, 0, 1)).astype(np.uint8)).resize((384, 384)).save(f"{OUT}/flock_{name.replace(' ', '_').replace(',', '').replace('+', 'and')}.png")


if __name__ == "__main__":
    for k in sys.argv[1:] or ["t1", "t3", "t4", "loop", "flock"]: globals()[k]()
