"""
test_rt.py -- f_rt's math, offline (tasks T001 to T007, and T029 Finger mode): the shared solver against f_vf_fluid's mirror, growth and
rest, the drop, the long pour, both shapes, the rectangular domain, the picture inlet and the outlet encodings.
NumPy mirror only; nothing is measured in Max.

The behavior tests run on a 128 velocity grid and 256 density grid to stay short (the module uses 256 and 512).

Run:  tests/run.sh -q tests/modules/rt/test_rt.py
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

import rt_mirror as m
from fluid_mirror import adv as fluid_adv, enc as fluid_enc, spec as fluid_spec, zero_state
from gpu_sim import F32, TWOPI, grid
from rt_mirror import Params, Sim

SOL, DYE = 128, 256


def bad(cond):
    """check() passes when value <= tol: a condition that must hold becomes 0 when it does."""
    return 0.0 if cond else 1.0


def sim(p=Params(), picture=None):
    return Sim(p, picture, SOL, DYE)


def speed(s):
    return float(np.abs(s.vel[..., [0, 2]]).max())


def rand_state(n, seed=0, amp=0.5):
    rng = np.random.default_rng(seed)
    s = np.zeros((n, n, 4), F32)
    s[..., 0] = rng.uniform(-amp, amp, (n, n))
    s[..., 2] = rng.uniform(-amp, amp, (n, n))
    return s


def depth(d):
    """Lowest point (0 top .. 1 bottom) the heavy fluid has reached, above the drain."""
    rows = np.where((d[: int(0.9 * len(d))] > 0.5).any(1))[0]
    return float((rows.max() + 0.5) / len(d))


def finger_count(d):
    """Peaks along x of the heavy fluid below the starting boundary."""
    col = d[int(m.SLAB_Y * len(d)): int(0.85 * len(d))].mean(0)
    peak = (col > np.roll(col, 1)) & (col >= np.roll(col, -1)) & (col > col.mean() + 0.3 * col.std())
    return int(peak.sum())


def ring_radius(d, aspect, rays=360, inner=True):
    """Distance (domain units) along each ray to the first (inner) or last texel with d > 0.5."""
    a = (np.arange(rays) + 0.5) / rays * 2 * np.pi
    r = np.linspace(0.02, 0.49 * min(aspect, 1.0), 940)    # stay inside the periodic domain
    px = 0.5 + np.outer(a * 0 + 1, r) * np.cos(a)[:, None] / aspect
    py = 0.5 + r[None, :] * np.sin(a)[:, None]
    inside = m.periodic(d.astype(F32), px, py) > 0.5
    idx = inside.argmax(1) if inner else len(r) - 1 - inside[:, ::-1].argmax(1)
    return r[idx]


def fine_spread(radius):
    """Spread of the radius keeping only features with 8 or more around the circle."""
    f = np.fft.rfft(radius)
    f[:8] = 0
    return float(np.fft.irfft(f, len(radius)).std())


# ------------------------------------------------------------------ T001: shared math

def test_square_domain_matches_the_fluid_mirror():
    p = Params(buoyancy=0.0, aspect=1.0)
    s = rand_state(64, 1)
    dye = m.gray_tex(np.zeros((128, 128), F32))
    a = m.adv(s, dye, p)
    b = fluid_adv(s, None, m.DT, 0.0, 0.0)
    check("adv at aspect 1, buoyancy 0 = f_vf_fluid adv without a force", np.abs(a - b).max(), 1e-6)
    spectral = m.fm.fft2_np(a)
    a = m.spec(spectral, p)
    b = fluid_spec(spectral, m.visc_solver(p.viscosity), 1.0, m.DRAG, m.DT, drift=0.0)
    check("spec at aspect 1 = f_vf_fluid spec, drift 0 (relative)", np.abs(a - b).max() / np.abs(b).max(), 1e-6)
    check("zero velocity and zero density stay zero", np.abs(m.solve(zero_state(64), dye, p)).max(), 0.0)


def test_dial_mappings():
    check("Viscosity 0 -> 0.03, 1 -> 0.20", abs(m.visc_solver(0) - 0.03) + abs(m.visc_solver(1) - 0.20), 1e-12)
    check("Viscosity default 0.3 is about the 0.08 of the test patch", abs(m.visc_solver(Params().viscosity) - 0.08), 2e-3)
    check("Buoyancy default 0.5 -> 0.0024 per frame", abs(m.buoy_solver(Params().buoyancy) - 0.0024), 1e-12)


# ------------------------------------------------------------------ T003: growth, rest, divergence, drop

def test_rippled_boundary_grows_and_the_flow_is_clean():
    s = sim().step(m.LOAD_HOLD)
    d0 = depth(s.d)
    s.step(400)
    note("depth at frame 0 and 400, max speed", (round(d0, 3), round(depth(s.d), 3), round(speed(s), 3)))
    check("fingers reach at least 0.08 below the start in 400 frames", bad(depth(s.d) - d0 > 0.08), 0)
    check("speed stays far inside the vecfield range", speed(s), 0.5)
    check("density stays in [0, 1]", bad(s.d.min() >= 0 and s.d.max() <= 1), 0)


def test_divergence_free_and_no_mean_on_a_wide_frame():
    p = Params(aspect=16 / 9)
    s = sim(p).step(300)
    spec = m.fm.fft2_np(s.vel)
    _, kx, ky = m.wavenumbers(SOL, p.aspect)
    u, v = spec[..., 0] + 1j * spec[..., 1], spec[..., 2] + 1j * spec[..., 3]
    scale = np.abs(kx * u).max() + np.abs(ky * v).max()
    check("divergence in domain units, relative (all bins away from Nyquist)",
          np.abs((kx * u + ky * v)[(kx != 0) & (ky != 0)]).max() / scale, 1e-4)
    check("mean velocity", np.abs(s.vel[..., [0, 2]].mean((0, 1))).max(), 1e-6)


def test_flat_boundary_and_zero_buoyancy_stay_at_rest():
    rough = m.ROUGH
    m.ROUGH = 0.0
    try:
        s = sim().step(300)
        # the flat state is unstable, so float32 round-off grows very slowly; ripples reach about 0.1
        check("flat boundary: speed after 300 frames", speed(s), 1e-4)
    finally:
        m.ROUGH = rough
    for ring in (False, True):
        s = sim(Params(buoyancy=0.0, ring=ring)).step(m.LOAD_HOLD)
        start = s.d.copy()
        s.step(100)
        check(f"buoyancy 0 ring={ring}: speed", speed(s), 0.0)
        check(f"buoyancy 0 ring={ring}: density unchanged", np.abs(s.d - start).max(), 1e-6)


def test_drop_clears_the_flow_and_restores_the_start():
    s = sim().step(200)
    check("moving before the drop", bad(speed(s) > 0.02), 0)
    s.drop()
    check("the drop advances salt", bad(s.p.salt == 1), 0)
    s.step(1)
    check("first frame after a drop: velocity zero", speed(s), 0.0)
    check("first frame after a drop: density is the new start", np.abs(s.dye - m.seed(s.p, None, DYE)).max(), 0.0)
    s.step(m.LOAD_HOLD - 1)
    check("still held on the last load bang", speed(s), 0.0)
    s.step(20)
    check("moving again after the release", bad(speed(s) > 0), 0)
    a, b = m.seed(Params(salt=0), None, DYE), m.seed(Params(salt=1), None, DYE)
    check("two drops differ", bad(np.abs(a - b).max() > 0.5), 0)


# ------------------------------------------------------------------ T004: the pour

def test_pour_runs_3000_frames():
    for ring in (False, True):
        s = sim(Params(pour=True, ring=ring))
        lo, hi = 1.0, 0.0
        for _ in range(30):
            s.step(100)
            lo, hi = min(lo, float(s.d.mean())), max(hi, float(s.d.mean()))
        last = s.d.copy()
        s.step(100)
        note(f"ring={ring}: mean density range, change over the last 100 frames, speed",
             (round(lo, 3), round(hi, 3), round(float(np.abs(s.d - last).mean()), 3), round(speed(s), 3)))
        check(f"ring={ring}: no NaN", bad(np.isfinite(s.d).all() and np.isfinite(s.vel).all()), 0)
        check(f"ring={ring}: mean density within 0.1 to 0.9", bad(lo > 0.1 and hi < 0.9), 0)
        check(f"ring={ring}: still changing at the end", bad(np.abs(s.d - last).mean() > 0.02), 0)


def test_switching_pour_to_drop_stops_the_feed():
    s = sim(Params(pour=True)).step(500)
    s.p = s.p.with_(pour=False)
    before = float(s.d.mean())
    s.step(500)
    check("no feed, no drain: mean density nearly constant (advection only)", abs(float(s.d.mean()) - before), 0.03)


# ------------------------------------------------------------------ T005: shapes, aspect, viscosity

def test_ring_fingers_go_inward():
    s = sim(Params(ring=True)).step(m.LOAD_HOLD)
    in0, out0 = ring_radius(s.d, 1.0), ring_radius(s.d, 1.0, inner=False)
    s.step(300)                                              # later the fingers reach the outer edge
    in1, out1 = ring_radius(s.d, 1.0), ring_radius(s.d, 1.0, inner=False)
    note("innermost radius at 0 and 300, median outer radius change",
         (round(float(in0.min()), 3), round(float(in1.min()), 3), round(float(np.median(out1 - out0)), 3)))
    check("innermost point moves toward the center", bad(in0.min() - in1.min() > 0.05), 0)
    # the outer edge is the stable side: it may shrink as heavy fluid moves in, but grows no fingers
    check("small ripples (8 or more around) on the outer edge, next to the inner edge",
          fine_spread(out1) / fine_spread(in1), 0.3)


def test_ring_is_round_on_wide_and_tall_frames():
    for aspect in (16 / 9, 9 / 16):
        d = m.seed(Params(ring=True, aspect=aspect), None, 512)[..., 0]
        outer = ring_radius(d, aspect, inner=False)
        want = m.RING_OUT * min(aspect, 1.0)
        check(f"aspect {aspect:.3f}: outer radius in domain units, all angles", np.abs(outer - want).max(), 4e-3)


def test_waves_per_frame_height_on_a_wide_frame():
    check("Down: a 16:9 frame holds 16/9 times the waves",
          bad(m.slab_waves(9, 16 / 9) == tuple(round(k * 16 / 9) for k in (5, 8, 11, 13))), 0)
    check("Ripples 5 keeps every wave number at least 1", bad(min(m.slab_waves(m.RIPPLES_MIN, 9 / 16)) >= 1), 0)


def test_more_viscosity_fewer_fingers_and_the_top_still_grows():
    counts = {}
    for visc in (0.0, 0.3, 1.0):
        total = 0
        for salt in (0, 1, 2):
            s = sim(Params(viscosity=visc, salt=salt)).step(600)
            total += finger_count(s.d)
        counts[visc] = total
    note("fingers at frame 600, three salts summed, Viscosity 0 / 0.3 / 1", tuple(counts.values()))
    check("Viscosity 1 gives fewer fingers than the default", bad(counts[1.0] < counts[0.3]), 0)
    check("and than Viscosity 0", bad(counts[1.0] < counts[0.0]), 0)
    s = sim(Params(viscosity=1.0)).step(m.LOAD_HOLD)
    d0 = depth(s.d)
    s.step(600)
    check("Viscosity 1: still grows (depth gain over 600 frames > 0.05)", bad(depth(s.d) - d0 > 0.05), 0)


def test_buoyancy_sets_the_speed():
    slow, fast = (sim(Params(buoyancy=b)).step(300) for b in (0.2, 1.0))
    check("more buoyancy, deeper fingers", bad(depth(fast.d) > depth(slow.d) + 0.03), 0)


# ------------------------------------------------------------------ T006: the picture inlet

def picture_of(value_of_x, h=90, w=160):
    nx, _, _, _ = grid(h, w)
    return m.gray_tex(value_of_x(nx).astype(F32))


def test_flat_picture_and_no_picture_leave_the_built_in_ripples():
    for ring in (False, True):
        p = Params(ring=ring, aspect=16 / 9)
        none = m.seed(p, None, DYE)
        for level in (0.0, 0.5, 1.0):
            flat = picture_of(lambda x: np.full_like(x, level))
            check(f"ring={ring}: flat picture {level} = no picture", np.abs(m.seed(p, flat, DYE) - none).max(), 1e-5)


def test_a_picture_bends_the_boundary():
    pic = picture_of(lambda x: 0.5 + 0.5 * np.sin(TWOPI * 2 * x))
    d0 = m.seed(Params(), None, DYE)[..., 0]
    d1 = m.seed(Params(bend=1.0), pic, DYE)[..., 0]
    shift = (d1.sum(0) - d0.sum(0)) / DYE                  # boundary shift per column, frame heights
    x = (np.arange(DYE) + 0.5) / DYE
    want = m.BEND * 0.5 * np.sin(2 * np.pi * 2 * x)
    check("Down: boundary shift follows BEND x (luma - line mean)", np.abs(shift - want).max(), 4e-3)
    r0 = ring_radius(m.seed(Params(ring=True), None, 512)[..., 0], 1.0)
    pic = picture_of(lambda x: (x > 0.5).astype(F32), 256, 256)
    r1 = ring_radius(m.seed(Params(ring=True, bend=1.0), pic, 512)[..., 0], 1.0)
    check("Bend 0: the picture is ignored", np.abs(m.seed(Params(), pic, DYE) - m.seed(Params(), None, DYE)).max(), 0.0)
    right, left = np.median((r1 - r0)[:90]), np.median((r1 - r0)[90:270])     # ray 0 points to +x, clockwise
    note("Ring: inner radius shift, bright side and dark side", (round(float(right), 3), round(float(left), 3)))
    check("Ring: bright side reaches inward, dark side pulls back", bad(right < -0.02 and left > 0.02), 0)


# ------------------------------------------------------------------ T019a: Shape Image

def color_picture(h=90, w=160):
    nx, ny, _, _ = grid(h, w)
    t = m.gray_tex(np.zeros((h, w), F32))
    t[..., 0] = np.where(nx < 0.5, 0.9, 0.1)
    t[..., 1] = np.where(ny < 0.5, 0.7, 0.2)
    t[..., 2] = 0.3
    return t


def test_image_shape_reads_the_picture():
    p = Params(image=True)
    check("no picture: an empty frame", np.abs(m.seed(p, None, DYE)).max(), 0.0)
    flat = m.gray_tex(np.zeros((32, 32), F32))
    flat[..., :3] = (0.8, 0.4, 0.2)
    d = m.seed(p, flat, DYE)
    want = np.array([0.299 * 0.8 + 0.587 * 0.4 + 0.114 * 0.2, 0.8, 0.4, 0.2], F32)
    check("flat picture: density is its brightness, G B A its color", np.abs(d - want).max(), 1e-6)
    a, b = m.seed(p, color_picture(), DYE), m.seed(p.with_(salt=1), color_picture(), DYE)
    check("the ripples wobble the picture's edges (two drops differ)", bad(np.abs(a - b).max() > 0.1), 0)


def test_image_invert_in_weight():
    p = Params(image=True)
    q = p.with_(from_light=True)
    s = sim(p, color_picture()).step(m.LOAD_HOLD)
    zero = zero_state(SOL)
    flipped = m.dye_tex((1 - s.d).astype(F32), s.dye[..., 1:])
    a, b = m.spec(m.fm.fft2_np(m.adv(zero, s.dye, q)), q), m.spec(m.fm.fft2_np(m.adv(zero, flipped, p)), p)
    check("Invert is density 1 - brightness, after projection", np.abs(a - b).max() / np.abs(b).max(), 1e-4)
    s.step(100)
    before = float(s.vel[..., 2].std())
    d0 = s.dye.copy()
    on = m.adv(s.vel, d0, q)[..., 2] - m.adv(s.vel, d0, p)[..., 2]
    check("toggling turns the pull round with no drop", bad(np.abs(on).max() > 0 and before > 0), 0)
    pic = m.gray_tex(np.zeros((90, 160), F32))
    pic[:, :80, :3], pic[:, 80:, :3] = 0.9, 0.3
    empty = m.dye_tex(np.zeros((DYE, DYE), F32), np.zeros((DYE, DYE, 3), F32))
    fed = m.dye_step(empty, zero, None, q.with_(pour=True, thresh=0.5), picture=pic)
    check("Invert: Pour with Thresh feeds only the dark side", bad(fed[:, DYE // 2 + 4 : -4, 0].min() > 0.001
                                                             and fed[:, 4 : DYE // 2 - 4, 0].max() == 0.0), 0)
    down = Params(from_light=True)
    d = m.seed(down, None, DYE)
    check("Down ignores Invert", np.abs(m.adv(zero, d, down) - m.adv(zero, d, Params())).max(), 0.0)


def test_image_colors_ride_with_the_flow():
    s = sim(Params(image=True), color_picture()).step(m.LOAD_HOLD)
    start = s.dye.copy()
    s.step(200)
    note("color change, speed", (round(float(np.abs(s.dye[..., 1:] - start[..., 1:]).mean()), 3), round(speed(s), 3)))
    check("colors move", bad(np.abs(s.dye[..., 1:] - start[..., 1:]).mean() > 0.01), 0)
    check("colors stay in the picture's range", bad(s.dye[..., 1:].min() >= 0.1 - 1e-4
                                                    and s.dye[..., 1:].max() <= 0.9 + 1e-4), 0)
    look, _, dens = m.enc(s.vel, s.dye, s.p, (DYE, DYE))
    check("Color: outlet 0 shows the carried colors", np.abs(look[..., :3] - s.dye[..., 1:]).max(), 1e-6)
    gray = m.enc(s.vel, s.dye, s.p.with_(gray=True), (DYE, DYE))[0]
    check("Gray: outlet 0 equals the density outlet", np.abs(gray - dens).max(), 0.0)


def test_image_pour_feeds_the_picture():
    s = sim(Params(image=True, pour=True), color_picture()).step(m.LOAD_HOLD + 50)
    last = s.d.copy()
    s.step(100)
    note("density change over 100 frames while feeding", round(float(np.abs(s.d - last).mean()), 4))
    check("still moving while the picture is fed in", bad(np.abs(s.d - last).mean() > 0.005), 0)
    new = m.gray_tex(np.zeros((90, 160), F32))
    new[..., :3] = (0.2, 0.9, 0.8)                      # the video has moved on
    s.picture = new
    s.step(800)
    check("the whole frame has taken the new picture's color",
          np.abs(s.dye[..., 1:] - np.array((0.2, 0.9, 0.8), F32)).mean(), 0.05)


def test_image_pour_threshold():
    p = Params(image=True, pour=True)
    s = sim(p, color_picture()).step(m.LOAD_HOLD + 30)
    above = m.dye_step(s.dye, s.vel, None, s.p.with_(thresh=1.0), picture=s.picture)
    off = m.dye_step(s.dye, s.vel, None, s.p.with_(pour=False), picture=s.picture)
    check("Thresh above the picture's brightness feeds nothing", np.abs(above - off).max(), 0.0)
    pic = m.gray_tex(np.zeros((90, 160), F32))
    pic[:, :80, :3], pic[:, 80:, :3] = 0.9, 0.3
    empty = m.dye_tex(np.zeros((DYE, DYE), F32), np.zeros((DYE, DYE, 3), F32))
    fed = m.dye_step(empty, zero_state(SOL), None, p.with_(thresh=0.5), picture=pic)
    check("only the parts above Thresh are fed", bad(fed[:, : DYE // 2 - 4, 0].min() > 0.004
                                                     and fed[:, DYE // 2 + 4 : -4, 0].max() == 0.0), 0)


# ------------------------------------------------------------------ T007: outlets

def test_velocity_outlet_encoding():
    s = sim().step(200)
    look, flow, dens = m.enc(s.vel, s.dye, s.p, (90, 160))
    check("finite", bad(np.isfinite(flow).all()), 0)
    check("B = 0.5 and A = 1", np.abs(flow[..., 2] - 0.5).max() + np.abs(flow[..., 3] - 1).max(), 0.0)
    check("all three outlets are float32 with A = 1",
          bad(all(t.dtype == F32 and (t[..., 3] == 1).all() for t in (look, flow, dens))), 0)
    big = rand_state(32, 3, amp=1.0)
    e = m.enc(big, s.dye, s.p.with_(flow=8.0), (32, 32))[1]
    u, v = (e[..., 0] - 0.5) * 2, (e[..., 1] - 0.5) * 2
    check("clipped values stay inside [0, 1]", bad(e[..., :2].min() >= 0 and e[..., :2].max() <= 1), 0)
    check("direction kept when Flow clips (cross product / length^2)",
          np.max(np.abs(u * big[..., 2] - v * big[..., 0]) / (u * u + v * v)), 1e-5)
    wide = m.enc(vel_small := big * F32(0.1), s.dye, s.p.with_(aspect=2.0), (32, 32))[1]
    square = m.enc(vel_small, s.dye, s.p.with_(aspect=1.0), (32, 32))[1]
    check("aspect 2: x is halved, a fraction of the frame width", np.abs((wide - square / 2)[..., 0] - 0.25).max(), 1e-6)
    check("aspect 2: y is unchanged", np.abs((wide - square)[..., 1]).max(), 0.0)
    same = fluid_enc(None, big, 8.0, 0.0, 0.0, size=(32, 32))
    check("same encoding as f_vf_fluid's enc", np.abs(e - same).max(), 1e-6)


def test_looks_and_bypass():
    s = sim().step(200)
    look, _, dens = m.enc(s.vel, s.dye, s.p.with_(gray=True), (90, 160))
    check("Gray: outlet 0 equals outlet 2", np.abs(look - dens).max(), 0.0)
    check("color ramp stops", np.abs(m.ramp(np.array(m.RAMP_AT, F32)) - m.RAMP).max(), 1e-7)
    check("ramp midway between the first two stops",
          np.abs(m.ramp(np.array([0.1], F32))[0] - (m.RAMP[0] + m.RAMP[1]) / 2).max(), 1e-6)
    look, flow, dens = m.enc(s.vel, s.dye, s.p.with_(bypass_gate=1.0), (90, 160))
    black = np.array([0, 0, 0, 1], F32)
    check("bypass: outlet 0 black", np.abs(look - black).max(), 0.0)
    check("bypass: outlet 1 neutral", np.abs(flow - np.array([0.5, 0.5, 0.5, 1], F32)).max(), 0.0)
    check("bypass: outlet 2 black", np.abs(dens - black).max(), 0.0)


# ------------------------------------------------------------------ T029: Finger mode

def interface(d):
    """Boundary length over that of a disk of the same area (grid staircase length for both)."""
    b = d > 0.5
    per = (b != np.roll(b, 1, 0)).sum() + (b != np.roll(b, 1, 1)).sum()
    return float(per / (8 * np.sqrt(b.sum() / np.pi)))


def test_fingers_grow_from_the_disk():
    s = sim(Params(finger=True, viscosity=0.5)).step(m.LOAD_HOLD)
    start, area0 = interface(s.d), int((s.d > 0.5).sum())
    s.step(600)
    note("boundary / disk at the start and after 600 frames", (round(start, 2), round(interface(s.d), 2)))
    check("starts as a disk", bad(start < 1.3), 0)
    check("fingers: the boundary is over twice a disk's", bad(interface(s.d) > 2.0), 0)
    check("injection adds area", bad((s.d > 0.5).sum() > 10 * area0), 0)
    check("density stays in [0, 1]", bad(s.d.min() >= 0 and s.d.max() <= 1), 0)


def test_equal_viscosities_stay_round():
    lo, hi, rough = m.RATIO_LO, m.RATIO_HI, m.ROUGHNESS
    m.RATIO_LO = m.RATIO_HI = m.ROUGHNESS = 0.0
    try:
        s = sim(Params(finger=True)).step(600)
    finally:
        m.RATIO_LO, m.RATIO_HI, m.ROUGHNESS = lo, hi, rough
    check("R = 0, smooth plate: still a disk", interface(s.d), 1.15)
    check("R = 0, smooth plate: no u'", speed(s), 1e-6)


def test_finger_rate_zero_and_drop():
    s = sim(Params(finger=True, buoyancy=0.0)).step(100)
    check("rate 0: u' stays zero", speed(s), 0.0)
    check("rate 0: the disk does not grow", float(s.d.mean()), 0.012)
    s = sim(Params(finger=True)).step(200)
    s.drop()
    s.step(1)
    check("first frame after a drop: flow and w zero", np.abs(s.vel).max(), 0.0)
    check("first frame after a drop: the new start", np.abs(s.dye - m.seed(s.p, None, DYE)).max(), 0.0)
    a, b = m.roughness(SOL, Params(salt=0)), m.roughness(SOL, Params(salt=1))
    check("two drops get different plates", bad(np.abs(a - b).max() > 0.2), 0)
    check("roughness has the stated spread", abs(float(a.std()) - m.ROUGHNESS), 0.05)


def test_finger_flow_has_the_darcy_curl():
    p = Params(finger=True, aspect=16 / 9)
    s = sim(p).step(300)
    u, w, v = (s.vel[..., i].astype(np.float64) for i in range(3))
    _, kx, ky = m.wavenumbers(SOL, p.aspect)
    U, W, V = (np.fft.fft2(a) for a in (u, w, v))
    away = (kx != 0) & (ky != 0)
    scale = np.abs(kx * V).max() + np.abs(ky * U).max()
    check("u' is divergence-free (relative)", np.abs((kx * U + ky * V)[away]).max() / scale, 1e-4)
    check("curl of u' is the carried w (relative)", np.abs((1j * (kx * V - ky * U) - W)[away]).max() / scale, 1e-4)


def test_finger_holds_at_the_dial_ends():
    for aspect in (1.0, 16 / 9):
        s = Sim(Params(finger=True, buoyancy=1.0, viscosity=1.0, ripples=24, aspect=aspect))    # the module's grids
        peak = 0.0
        for _ in range(12):
            s.step(100)
            peak = max(peak, speed(s))
        note(f"aspect {aspect:.2f}: peak u' over 1200 frames", round(peak, 3))
        check(f"aspect {aspect:.2f}: finite", bad(np.isfinite(s.dye).all() and np.isfinite(s.vel).all()), 0)
        check(f"aspect {aspect:.2f}: no blow-up (u' under 1; a blow-up passes 100)", peak, 1.0)


def test_finger_outlets_and_the_picture():
    p = Params(finger=True, image=True)
    s = sim(p, color_picture()).step(m.LOAD_HOLD)
    start = s.dye.copy()
    s.step(300)
    check("the picture's colors move", bad(np.abs(s.dye[..., 1:] - start[..., 1:]).mean() > 0.01), 0)
    look, flow, dens = m.enc(s.vel, s.dye, s.p, (DYE, DYE))
    check("Image: outlet 0 is the carried colors, the injected fluid in its own",
          np.abs(look[..., :3] - s.dye[..., 1:]).max(), 1e-6)
    check("outlet 2 is the injected fluid", np.abs(dens[..., 0] - s.d).max(), 1e-6)
    still = m.enc(zero_state(SOL), s.dye, s.p.with_(image=False), (DYE, DYE))[1]
    r = 30.5 / DYE                                                  # texel center right of the frame center
    out = m.RATE_MAX * p.buoyancy / (2 * np.pi * r * m.DT)          # outward speed of the source there
    check("outlet 1 is the source alone when u' is zero", abs(float(still[DYE // 2, DYE // 2 + 30, 0]) - (0.5 + 0.5 * out)),
          1e-4)
    pour = m.dye_step(s.dye, s.vel, None, s.p.with_(pour=True), picture=s.picture)
    drop = m.dye_step(s.dye, s.vel, None, s.p, picture=s.picture)
    check("Mode does nothing in Finger", np.abs(pour - drop).max(), 0.0)


# ------------------------------------------------------------------ T040: the picture's dark areas are the sources

def dot_picture(dot=0.02, band=(0.6, 0.75), h=256, w=256):
    """A dark dot left of center on mid gray, with a bright upright band (inside the frame: the flow wraps)."""
    nx, ny, _, _ = grid(h, w)
    g = np.where((nx > band[0]) & (nx < band[1]), 0.95, 0.5).astype(F32)
    g[np.hypot(nx - 0.35, ny - 0.5) < 0.08] = dot
    return m.gray_tex(g)


def spread(d):
    """Extent of the fluid left and right of the dot's center, frame widths."""
    cols = np.where((d[int(0.35 * len(d)): int(0.65 * len(d))] > 0.5).any(0))[0]
    x = (cols + 0.5) / len(d)
    return 0.35 - float(x[x < 0.6].min()), float(x[x < 0.7].max()) - 0.35


def test_dark_areas_are_the_sources_and_the_flow_runs_to_the_light():
    p = Params(finger=True, image=True)
    mirrored = sim(p, dot_picture(band=(0.02, 0.15))).step(m.LOAD_HOLD + 300)
    l2, r2 = spread(mirrored.d)
    check("light on the left: further left", bad(l2 > r2 + 0.02), 0)
    s = sim(p, dot_picture()).step(m.LOAD_HOLD)
    start = s.d.copy()
    check("the start is the dark dot, not a central disk", abs(float(start.mean()) - np.pi * 0.08 ** 2), 2e-3)
    s.step(300)
    left, right = spread(s.d)
    note("reach left and right of the dot, share of frame", (round(left, 3), round(right, 3), round(float(s.d.mean()), 3)))
    check("the fluid grows", bad(s.d.mean() > 3 * start.mean()), 0)
    check("further toward the light than away from it", bad(right > left + 0.02), 0)
    check("finite", bad(np.isfinite(s.vel).all() and np.isfinite(s.dye).all()), 0)


def test_invert_and_cut():
    p = Params(finger=True, image=True, from_light=True)
    light_dot = dot_picture(0.02)
    light_dot[..., :3] = 1 - light_dot[..., :3]
    a = m.seed(p, light_dot, DYE)[..., 0]
    b = m.seed(p.with_(from_light=False), dot_picture(0.02), DYE)[..., 0]
    check("inverted on the negative = plain on the picture", np.abs(a - b).max(), 1e-5)
    check("Cut 0: no sources", float(m.seed(p.with_(from_light=False, cut=0.0), dot_picture(), DYE)[..., 0].max()), 0.0)
    s = sim(p, light_dot).step(m.LOAD_HOLD)
    look = m.enc(s.vel, s.dye, s.p, (DYE, DYE))[0]
    inside = (s.d > 0.999) & (np.hypot(*(c - o for c, o in zip(grid(DYE, DYE)[:2], (0.35, 0.5)))) < 0.06)
    check("inverted: the injected fluid has the light source's color", float(np.abs(look[inside][:, :3] - 0.98).max()), 2e-3)


def test_the_sources_balance_the_sinks():
    p = Params(finger=True, image=True)
    s = sim(p, dot_picture()).step(100)
    u, v = s.vel[..., 0].astype(np.float64), s.vel[..., 2].astype(np.float64)
    _, kx, ky = m.wavenumbers(SOL, 1.0)
    div = np.fft.ifft2(1j * (kx * np.fft.fft2(u) + ky * np.fft.fft2(v))).real
    at, sink = m.sources(dot_picture(), *grid(SOL, SOL)[:2], p)
    q = m.SRC_MAX * p.buoyancy / m.DT
    check("divergence inside the source is the rate (relative)", abs(float(div[at > 0.999].mean()) / q - 1), 0.1)
    check("divergence is negative in the bright part", bad(div[sink > 0.5].mean() < 0), 0)


def test_dark_sources_hold_at_the_dial_ends():
    nx, ny, _, _ = grid(256, 256)
    half = m.gray_tex(np.where(nx < 0.5, 0.05, 0.9).astype(F32))
    for label, pic in (("half dark", half), ("dot", dot_picture())):
        s = Sim(Params(finger=True, image=True, buoyancy=1.0, viscosity=1.0), pic)
        peak = 0.0
        for _ in range(6):
            s.step(100)
            peak = max(peak, speed(s))
        note(f"{label}: peak speed over 600 frames", round(peak, 3))
        check(f"{label}: finite", bad(np.isfinite(s.dye).all() and np.isfinite(s.vel).all()), 0)
        check(f"{label}: no blow-up (speed under 3)", peak, 3.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
