"""
test_talbot.py -- f_talbot's math, offline (tasks T001 to T007): the closed-form sum against an independent
float64 reference and against the grating's own Fourier series, the self-image and the half-length shift, the
three gratings and their edges, the Orders cap, the looks and the flow, and the float32 accuracy rule. NumPy
mirror only; nothing is measured in Max.

Run:  tests/run.sh -q tests/modules/talbot/test_talbot.py
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

import talbot_mirror as m
from talbot_mirror import F32, core_f32, coords, field_ref, orders_cap, render


def bad(cond):
    """check() passes when value <= tol: a condition that must hold becomes 0 when it does."""
    return 0.0 if cond else 1.0


# ------------------------------------------------------------------ T001: the sum and its coefficients

def test_symmetric_sum_matches_plain_two_sided_sum():
    x = np.linspace(0, 1, 512, endpoint=False)
    worst = 0.0
    for gr in m.GRATINGS:
        for z in (0.0, 0.137, 0.5):
            zz = np.full_like(x, z)
            u, ux = field_ref(x, zz, gr, 0.4, 0.0, 60)
            ur, ui, uxr, uxi = core_f32(x, zz, gr, 0.4, 0.0, 60)
            worst = max(worst, float(np.abs(u - (ur + 1j * ui)).max()),
                        float(np.abs(ux - (uxr + 1j * uxi)).max() / max(1.0, np.abs(ux).max())))
    check("float32 symmetric sum vs plain float64 sum (u, relative du/dx), 3 gratings, 3 distances", worst, 2e-4)


def test_coefficients_are_the_fourier_series_of_the_aperture():
    """Independent of the formulas: sample the actual aperture and take its DFT."""
    M = 8192
    x = (np.arange(M) + 0.5) / M - 0.5                       # one period, centered on 0
    for a in (0.25, 0.5):
        slit = (np.abs(x) < a / 2).astype(float)
        step = 1.0 - 2.0 * slit                              # a half-wave step: -1 inside the open fraction
        for gr, t in (("slit", slit), ("phase", step)):
            c, _ = m.coeffs(gr, a, 12, np.float64)
            F = np.fft.fft(t) / M
            err = max(abs((F[n] * np.exp(1j * np.pi * n)).real - c[n]) for n in range(13))
            check(f"{gr} a={a}: c_n equals the aperture's own Fourier coefficient (n 0 to 12)", float(err), 1e-3)
    c, _ = m.coeffs("cosine", 0.5, 4, np.float64)
    xs = np.linspace(-0.5, 0.5, 4096, endpoint=False)
    t = 0.5 + 0.5 * np.cos(2 * np.pi * xs)
    F = np.fft.fft(t) / len(xs)                              # the samples start at x = -1/2: undo that shift
    F = np.array([F[n] * np.exp(1j * np.pi * n) for n in range(5)]).real
    check("cosine: c_0 = 1/2, c_1 = 1/4 are the series of (1 + cos) / 2, higher orders 0",
          float(max(abs(F[0] - c[0]), abs(F[1] - c[1]), abs(F[2]), abs(F[3]), abs(c[2]), abs(c[3]), abs(c[4]))), 1e-9)


# ------------------------------------------------------------------ T004: self-image, half shift, loop, carpet, tiling

def test_self_image_and_half_length_shift():
    x = np.linspace(0, 1, 512, endpoint=False)
    for gr, duty in (("slit", 0.5), ("slit", 0.25), ("phase", 0.4), ("cosine", 0.5)):
        I0 = np.abs(field_ref(x, np.zeros_like(x), gr, duty, 0.0, 200)[0]) ** 2
        I1 = np.abs(field_ref(x, np.ones_like(x), gr, duty, 0.0, 200)[0]) ** 2
        Ih = np.abs(field_ref(x, np.full_like(x, 0.5), gr, duty, 0.0, 200)[0]) ** 2
        check(f"{gr} a={duty}: z = 1 equals z = 0", float(np.abs(I1 - I0).max()), 1e-9)
        check(f"{gr} a={duty}: z = 1/2 equals z = 0 shifted half a period", float(np.abs(Ih - np.roll(I0, 256)).max()), 1e-9)


def test_image_sweep_loops_and_half_shift():
    kw = dict(view="image", cycles=8, orders=64, soften=0.1)
    a0 = render(256, 64, center=0.0, **kw)["look"]
    a1 = render(256, 64, center=1.0, **kw)["look"]
    check("Image: Center 1 gives the frame of Center 0", float(np.abs(a1 - a0).max()), 1e-6)
    b0 = render(256, 64, center=0.25, **kw)["look"]
    b1 = render(256, 64, center=1.25, **kw)["look"]
    check("Image: Center 1.25 gives the frame of Center 0.25", float(np.abs(b1 - b0).max()), 1e-6)
    ah = render(256, 64, center=0.5, **kw)["look"]
    sh = np.roll(a0, 16, axis=1)                              # period = 256 / 8 = 32 px: half = 16 px
    check("Image: Center 1/2 is Center 0 shifted half a period", float(np.abs(ah - sh).max()), 1e-5)


def test_carpet_rows_and_tiling():
    r = render(256, 256, view="carpet", cycles=8, span=1.0, center=0.5, soften=0.1, orders=64)
    I = r["I"]
    top, mid, bot = I[0], I[127], I[255]
    z0 = core_f32(coords(256, 256, dict(m.DEFAULTS))[0][0], np.zeros(256, F32), "slit", 0.5, 0.1, r["cap"])
    g0 = z0[0] ** 2 + z0[1] ** 2
    note("cap at 256 rows, Span 1", r["cap"])
    check("Carpet: top row is the grating (mean abs difference, Soften 0.1)", float(np.abs(top - g0).mean()), 0.06)
    check("Carpet: middle row is the grating shifted half a period", float(np.abs(mid - np.roll(g0, 16)).mean()), 0.06)
    check("Carpet: bottom row is the grating again", float(np.abs(bot - g0).mean()), 0.06)
    check("Carpet: the whole picture repeats every W / Cycles = 32 px across", float(np.abs(I - np.roll(I, 32, axis=1)).max()), 1e-4)


# ------------------------------------------------------------------ T005: gratings and edges

def test_mean_brightness_is_the_open_fraction():
    M = 4096
    x = np.arange(M) / M
    for a in (0.25, 0.5):
        c, t = m.coeffs("slit", a, 1000, np.float64)
        zz = 0.137
        u = np.full(M, c[0], complex)
        for n in range(1, 1001):
            u = u + 2 * c[n] * np.cos(2 * np.pi * n * x) * np.exp(-2j * np.pi * n * n * zz)
        check(f"slit a={a}: mean brightness at z = 0.137 equals the open fraction", abs(float((np.abs(u) ** 2).mean()) - a), 3e-4)
    x = (np.arange(M) / M)
    for n_ord in (8, 16, 32, 64, 128):
        pk = float((np.abs(field_ref(x, np.zeros(M), "slit", 0.5, 0.0, n_ord)[0]) ** 2).max())
        check(f"hard Slit, {n_ord} orders: peak at z = 0 is 1.187 +/- 0.01 (Gibbs; more orders do not lower it)", abs(pk - 1.187), 0.01)
    for sg in (0.2, 0.1, 0.05):
        pk = float((np.abs(field_ref(x, np.zeros(M), "slit", 0.5, sg, 128)[0]) ** 2).max())
        check(f"Soften {sg:g}, 128 orders: peak at z = 0 at most 1.001 (no overshoot)", max(0.0, pk - 1.001), 0.0)


def test_phase_step_is_uniform_then_structured():
    M = 4096
    x = np.arange(M) / M - 0.5
    u0 = field_ref(x, np.zeros(M), "phase", 0.5, 0.2, 128)[0]
    I0 = np.abs(u0) ** 2
    mask = (np.abs(x) < 0.15) | ((np.abs(x) > 0.35) & (np.abs(x) < 0.5))
    check("Phase step: brightness uniform at z = 0 away from the edges (|I - 1|)", float(np.abs(I0[mask] - 1).max()), 5e-3)
    zs = np.linspace(0.1, 0.9, 200)
    sd = float(np.std([np.abs(field_ref(x[::16], np.full(M // 16, z), "phase", 0.5, 0.2, 128)[0]) ** 2 for z in zs]))
    check("Phase step: structure appears with distance (standard deviation of I over z in 0.1..0.9 above 0.5)", max(0.0, 0.5 - sd), 0.0)


def test_cosine_ignores_duty_and_soften_and_duty_is_clamped():
    a = render(64, 32, grating="cosine", duty=0.2, soften=0.0)["look"]
    b = render(64, 32, grating="cosine", duty=0.8, soften=0.07)["look"]
    check("Cosine: Duty and Soften change nothing", float(np.abs(a - b).max()), 0.0)
    c, _ = m.coeffs("slit", 0.0, 4, np.float64)
    d, _ = m.coeffs("slit", 0.05, 4, np.float64)
    e, _ = m.coeffs("slit", 1.0, 4, np.float64)
    f, _ = m.coeffs("slit", 0.95, 4, np.float64)
    check("Duty 0 clamps to 0.05 and 1 to 0.95", float(max(np.abs(c - d).max(), np.abs(e - f).max())), 0.0)


# ------------------------------------------------------------------ T006: the Orders cap

def test_orders_cap():
    check("cap: 1080p, 16 cycles (120 px period), Span 1 is 23 (vertical limit)", abs(orders_cap(64, 16, 1.0, 1920, 1080) - 23), 0)
    check("cap: 1080p, 4 cycles, Span 0.05, Orders 128 is 103 (vertical limit)", abs(orders_cap(128, 4, 0.05, 1920, 1080) - 103), 0)
    check("cap: 1080p, 16 cycles, Span 0.05 is 60 (across limit, d_px / 2)", abs(orders_cap(128, 16, 0.05, 1920, 1080) - 60), 0)
    check("cap: Orders 12 holds when it is the smallest", abs(orders_cap(12, 4, 1.0, 1920, 1080) - 12), 0)
    check("cap: never below 1 (a period under 2 pixels)", abs(orders_cap(64, 2000, 1.0, 1920, 1080) - 1), 0)
    check("cap: Image view has no vertical limit", abs(orders_cap(64, 4, 0.01, 1920, 1080, view="image") - 64), 0)
    check("mutation cap_no_span is caught (23 vs 60)", bad(orders_cap(64, 16, 1.0, 1920, 1080, bug="cap_no_span") != orders_cap(64, 16, 1.0, 1920, 1080)), 0)


def test_capped_sum_matches_a_high_order_sum_after_area_filtering():
    W, H, S = 192, 108, 4
    p = dict(m.DEFAULTS, view="carpet", cycles=4.0, span=0.05, center=0.5, soften=0.1, orders=64)
    r = render(W, H, **p)
    # the same picture at 4x the resolution with 128 orders, then a 4 x 4 box average (what a pixel would see)
    x, z, _, _, _ = coords(W * S, H * S, p)
    ur, ui, _, _ = core_f32(x, z, "slit", 0.5, 0.1, 128)
    ref = (ur * ur + ui * ui).reshape(H, S, W, S).mean(axis=(1, 3))
    d = np.abs(r["I"] - ref)
    note("cap at 192 x 108, 4 cycles, Span 0.05", r["cap"])
    check("capped sum vs high-order sum, area filtered: mean abs difference", float(d.mean()), 1e-2)
    note("same, maximum difference (a pixel's own fringe detail)", round(float(d.max()), 3))


# ------------------------------------------------------------------ T007: looks, flow, float32

def test_looks_and_outlet_two():
    kw = dict(grating="slit", center=0.137, gain=1.0)
    a = render(96, 64, look="intensity", **kw)
    b = render(96, 64, look="amplitude", **kw)
    c = render(96, 64, look="phase", **kw)
    check("Intensity look is gray = clamp(I x Gain)", float(np.abs(a["look"][..., 0] - np.clip(a["I"], 0, 1)).max()), 1e-6)
    check("Amplitude look is gray = clamp(|u| x Gain)", float(np.abs(b["look"][..., 0] - np.clip(np.sqrt(b["I"]), 0, 1)).max()), 1e-6)
    check("Phase look brightness is clamp(I x Gain): the largest channel equals it", float(np.abs(c["look"][..., :3].max(-1) - np.clip(c["I"], 0, 1)).max()), 1e-5)
    check("Outlet 2 is intensity whatever the Look (3 looks)", float(max(np.abs(a["inten"] - b["inten"]).max(), np.abs(a["inten"] - c["inten"]).max())), 0.0)
    g2 = render(96, 64, look="intensity", **dict(kw, gain=2.0))
    check("Gain scales brightness: Gain 2 equals clamp(2 I)", float(np.abs(g2["look"][..., 0] - np.clip(2 * g2["I"], 0, 1)).max()), 1e-6)
    ones = render(96, 64, look="phase", **kw)["look"][..., 3]
    check("alpha is 1 on every look", float(np.abs(ones - 1).max()), 0.0)
    # a real positive field is hue 0 (red): the largest channel is R and G = B
    h = m._hsv_to_rgb(np.zeros((4, 4), F32), F32(1), np.ones((4, 4), F32))
    check("hue 0 is red (1, 0, 0); hue 1/3 green; hue 2/3 blue",
          float(max(abs(h[0][0, 0] - 1), abs(h[1][0, 0]), abs(h[2][0, 0]),
                    *(abs(v - e) for v, e in zip([c_[0, 0] for c_ in m._hsv_to_rgb(np.full((4, 4), 1 / 3, F32), F32(1), np.ones((4, 4), F32))], (0, 1, 0))),
                    *(abs(v - e) for v, e in zip([c_[0, 0] for c_ in m._hsv_to_rgb(np.full((4, 4), 2 / 3, F32), F32(1), np.ones((4, 4), F32))], (0, 0, 1))))), 1e-5)


def test_flux_continuity():
    """dI/dz + dj/dx = 0 on a fine grid with few orders (finite differences at high orders are too coarse to test)."""
    x = np.linspace(0, 1, 2048, endpoint=False)
    z = np.linspace(0, 0.5, 4097)
    c, t = m.coeffs("slit", 0.5, 8, np.float64)
    ph = np.exp(-2j * np.pi * np.outer(z, np.arange(-8, 9) ** 2)) * np.array([c[abs(n)] for n in range(-8, 9)])[None, :]
    E = np.exp(2j * np.pi * np.outer(np.arange(-8, 9), x))
    u = ph @ E
    ux = (ph * (2j * np.pi * np.arange(-8, 9))[None, :]) @ E
    I = np.abs(u) ** 2
    j = np.imag(np.conj(u) * ux) / np.pi
    dz, dx = z[1] - z[0], x[1] - x[0]
    dI = (I[2:, :] - I[:-2, :]) / (2 * dz)
    dj = (np.roll(j, -1, axis=1) - np.roll(j, 1, axis=1)) / (2 * dx)
    res = np.sqrt(((dI + dj[1:-1]) ** 2).mean()) / np.sqrt((dI ** 2).mean())
    check("flux continuity: rms(dI/dz + dj/dx) / rms(dI/dz)", float(res), 5e-3)
    # the mirror's own j agrees with this independent j
    r = render(64, 32, view="image", cycles=3.0, center=0.2, soften=0.0, orders=8, grating="slit", duty=0.5)
    xx, zz, _, _, _ = coords(64, 32, dict(m.DEFAULTS, view="image", cycles=3.0, center=0.2))
    u2, ux2 = field_ref(xx.astype(float), zz.astype(float), "slit", 0.5, 0.0, 8)
    j2 = np.imag(np.conj(u2) * ux2) / np.pi
    check("mirror j (float32, symmetric) vs j from the plain float64 sum", float(np.abs(r["j"] - j2).max()), 1e-4)


def test_flow_is_bounded_finite_and_neutral_where_dark():
    worst_len, finite = 0.0, True
    for kw in (dict(view="carpet"), dict(view="carpet", grating="phase", span=0.05, cycles=4.0),
               dict(view="image", angle=33.0), dict(view="image", grating="cosine"), dict(view="carpet", soften=0.0, orders=128)):
        r = render(160, 90, **kw)
        v = np.sqrt(((r["flow"][..., 0] - 0.5) * 2) ** 2 + ((r["flow"][..., 1] - 0.5) * 2) ** 2)
        finite &= bool(np.isfinite(r["flow"]).all())
        worst_len = max(worst_len, float(v.max()))
        finite &= bool(np.allclose(r["flow"][..., 2], 0.5) and np.allclose(r["flow"][..., 3], 1))
    check("flow: finite everywhere, B = 0.5, A = 1 (5 settings)", bad(finite), 0)
    check("flow: |v| at most 1 before Gain (5 settings; observed maximum is the number)", max(0.0, worst_len - 1.0), 0.0)
    note("flow: largest |v| seen", round(worst_len, 4))
    # a dark sample: a slit's closed region at z = 0 (brightness about 0, flux about 0) gives the neutral vector
    r = render(256, 8, view="image", center=0.0, soften=0.1, cycles=8.0, orders=64)
    dark = r["I"] < 1e-4
    vv = np.hypot((r["flow"][..., 0] - 0.5) * 2, (r["flow"][..., 1] - 0.5) * 2)
    check("flow: neutral (|v| < 1e-2) in the dark region at z = 0", bad(dark.any() and vv[dark].max() < 1e-2), 0)


def test_float32_accuracy_rule():
    """Center is in [0, 1], the clock phase in [0, 1) and Span at most 2: z stays under 3. The error there:"""
    x = np.linspace(0, 1, 512, endpoint=False)
    worst = 0.0
    for n_ord in (16, 64, 128):
        for z in (0.3, 1.3, 2.9):
            u, _ = field_ref(x, np.full_like(x, z), "slit", 0.5, 0.1, n_ord)
            ur, ui, _, _ = core_f32(x, np.full_like(x, z), "slit", 0.5, 0.1, n_ord)
            worst = max(worst, float(np.abs((ur.astype(np.float64) ** 2 + ui.astype(np.float64) ** 2) - np.abs(u) ** 2).max()))
    check("float32 brightness error vs float64, Orders 16, 64, 128, z up to 2.9, Soften 0.1", worst, 5e-5)
    hard = 0.0
    for z in (0.3, 2.9):
        u, _ = field_ref(x, np.full_like(x, z), "slit", 0.5, 0.0, 128)
        ur, ui, _, _ = core_f32(x, np.full_like(x, z), "slit", 0.5, 0.0, 128)
        hard = max(hard, float(np.abs((ur.astype(np.float64) ** 2 + ui.astype(np.float64) ** 2) - np.abs(u) ** 2).max()))
    check("float32 brightness error, hard edges (Soften 0), 128 orders, z up to 2.9", hard, 2e-3)
    # The two reductions (z and x by fract, plan D-3) are near-neutral: the per-term fract(n^2 z) and fract(n x) already
    # carry the accuracy, and the rest is the float32 rounding of the coordinate itself. Observed, not assumed:
    def stress(xs, z, **bug):
        u, _ = field_ref(xs, z, "slit", 0.5, 0.1, 64)
        c = core_f32(xs, z, "slit", 0.5, 0.1, 64, **bug)
        return float(np.abs((c[0].astype(np.float64) ** 2 + c[1].astype(np.float64) ** 2) - np.abs(u) ** 2).max())
    xs = np.linspace(-16, 16, 512)
    z = np.full_like(xs, 200.3)
    g, nz = stress(xs, z), stress(xs, z, bug="no_zwrap")
    note("float32 error at z 200.3: with the z reduction, without it", (round(g, 7), round(nz, 7)))
    check("the z reduction never hurts (z 200.3)", max(0.0, g - nz), 0.0)
    xs = np.linspace(-2000, 2000, 512)
    z = np.full_like(xs, 0.3)
    g, nx = stress(xs, z), stress(xs, z, bug="no_xwrap")
    note("float32 error at x +/- 2000 (far past Cycles 64): with the x reduction, without it", (round(g, 7), round(nx, 7)))
    check("the x reduction never hurts (x +/- 2000)", max(0.0, g - nx), 0.0)


def test_mutations_are_caught():
    # no_double: the symmetric sum without the factor 2 breaks the mean brightness
    x = np.linspace(0, 1, 1024, endpoint=False)
    ur, ui, _, _ = core_f32(x, np.full_like(x, 0.137), "slit", 0.5, 0.0, 300, bug="no_double")
    mean_bad = abs(float((ur.astype(np.float64) ** 2 + ui.astype(np.float64) ** 2).mean()) - 0.5)
    check("mutation no_double is caught (mean brightness off by more than 0.05)", bad(mean_bad > 0.05), 0)
    a = render(64, 32, grating="cosine", soften=0.0)["look"]
    b = render(64, 32, grating="cosine", soften=0.7, bug="no_taper_cosine")["look"]
    check("mutation no_taper_cosine is caught (Soften then changes Cosine)", bad(np.abs(a - b).max() > 1e-3), 0)


def test_bypass_outputs():
    b = m.bypass_outputs(8, 4)
    check("bypass: look black A = 1, flow neutral (0.5, 0.5, 0.5, 1), intensity black A = 1",
          float(max(np.abs(b["look"][..., :3]).max(), np.abs(b["inten"][..., :3]).max(), np.abs(b["flow"][..., :3] - 0.5).max(),
                    np.abs(b["look"][..., 3] - 1).max(), np.abs(b["flow"][..., 3] - 1).max(), np.abs(b["inten"][..., 3] - 1).max())), 0.0)


def test_depth_map_sets_distance_and_tilt_shift():
    """FR-013: a flat depth d is the same picture as Center + Depth d, shifted by Tilt d periods; no map or d = 0 changes nothing."""
    base = render(256, 16, view="image", center=0.125, cycles=8.0)["look"]
    zero = render(256, 16, view="image", center=0.125, cycles=8.0, depth=np.zeros((16, 256), F32), tilt=1.5)["look"]
    check("depth: an all-black map changes nothing, whatever Tilt", float(np.abs(base - zero).max()), 0.0)
    flat = np.full((16, 256), 0.5, F32)
    a = render(256, 16, view="image", center=0.125, cycles=8.0, depth=flat, depth_amt=0.25)["look"]
    b = render(256, 16, view="image", center=0.25, cycles=8.0)["look"]
    check("depth: flat 0.5 with Depth 0.25 equals Center + 0.125", float(np.abs(a - b).max()), 1e-6)
    t = render(256, 16, view="image", center=0.125, cycles=8.0, depth=flat, depth_amt=0.0, tilt=1.0)["look"]
    check("depth: Tilt 1 at d = 0.5 shifts half a period (16 px)", float(np.abs(t[:, :-16] - base[:, 16:]).max()), 1e-5)


if __name__ == "__main__":
    sys.exit(run(globals()))
