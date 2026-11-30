"""
test_particles.py -- tier 1 for the f_particles UPDATE stage (tests/modules/particles/particles_mirror.py, the mirror of src/f_particles/codebox_update.gen).
Written 2026-11-29 (Claude, offline). The mirror is checked against INDEPENDENT ground truth, not against the codebox: a constant vecfield moves every particle
by the analytic step; a ramp scalar pushes down the ramp; a V-shaped scalar collects particles on its node line; a flat scalar and an unconnected (black) field give no
push; respawn changes exactly the share the seed's rank-uniform u says and lands on the seed position at the offset index; reset returns the seed; positions wrap; and
the Descend velocity agrees with the NumPy tier 1 model of tests/records/spike_particles.py (the Chladni field). Two mutations (descend sign, swapped gradient axes) are caught.
The GPU side is the bench's job (T021); this file never touches Max.
"""
import sys

import numpy as np

import paths as _paths
from harness import check, run
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "particles"))
sys.path.insert(0, str(_paths.REPO / "build"))
import particles_mirror as pm  # noqa: E402
import generate_particle_seed as gs  # noqa: E402

F32 = np.float32
FW = FH = 64
NST = 64


def state(n=NST, seed=3, lo=0.15, hi=0.85):
    r = np.random.default_rng(seed)
    s = np.zeros((n, n, 4), F32)
    s[..., 0] = r.uniform(lo, hi, (n, n)).astype(F32)
    s[..., 1] = r.uniform(lo, hi, (n, n)).astype(F32)
    return s                                                        # B, A = 0: the particles start at rest


def seed_tex(n=NST):
    return gs.make_seed(n)


def field(fn):
    gy, gx = np.mgrid[0:FH, 0:FW].astype(F32)
    f = np.zeros((FH, FW, 4), F32)
    f[..., 0], f[..., 1] = fn(gx, gy)
    f[..., 3] = 1
    return f


def kw(**k):
    d = dict(fw=FW, fh=FH, nstate=NST, push_mode=0, speed_pct=0.625)         # 0.625 percent of 64 texels = 0.4 texel per frame
    d.update(k)
    return d


def circ(a, b):
    d = np.abs(np.asarray(a, np.float64) - np.asarray(b, np.float64))
    return float(np.minimum(d, 1 - d).max())


def test_field_mode_constant_vecfield_is_analytic():
    s = state()
    f = field(lambda x, y: (x * 0 + F32(0.5 + 0.5 * 0.6), x * 0 + F32(0.5 - 0.5 * 0.4)))
    out = pm.step(s, f, seed_tex(), **kw(push_mode=0, speed_pct=1.0))
    spd = 1.0 / 100 * FH
    check("Field: x moves by 0.6 * spd / fw (circular error, float32)", circ(out[..., 0], (s[..., 0].astype(np.float64) + 0.6 * spd / FW) % 1.0), 2e-6)
    check("Field: y moves by -0.4 * spd / fh", circ(out[..., 1], (s[..., 1].astype(np.float64) - 0.4 * spd / FH) % 1.0), 2e-6)


def test_unconnected_field_gives_no_push():
    s = state()
    f = np.zeros((FH, FW, 4), F32)
    f[..., 3] = 1
    out = pm.step(s, f, seed_tex(), **kw(push_mode=0, speed_pct=2.0))
    check("black (unconnected) field: max change in R, G", float(np.abs(out[..., :2] - s[..., :2]).max()), 0.0)


def test_descend_ramp_pushes_down_the_ramp():
    s = state(lo=0.3, hi=0.7)
    f = field(lambda x, y: (F32(0.004) * x + F32(0.1), x * 0))
    out = pm.step(s, f, seed_tex(), **kw(push_mode=1))
    step = 0.4 / FW
    check("Descend on a ramp rising in x: x moves by -0.4 texel", circ(out[..., 0], s[..., 0].astype(np.float64) - step), 2e-6)
    check("Descend on a ramp: y unchanged", circ(out[..., 1], s[..., 1]), 1e-6)


def test_descend_collects_on_the_node_line():
    s = state()
    f = field(lambda x, y: (F32(0.01) * np.abs(x - F32(31.5)), x * 0))
    for _ in range(120):
        s = pm.step(s, f, seed_tex(), **kw(push_mode=1))
    d = np.abs(s[..., 0].astype(np.float64) - 0.5) * FW
    check("share of particles farther than 1.5 texels from the node after 120 steps of 0.4 texel (at most 1%)", float((d > 1.5).mean()), 0.01)


def test_flat_scalar_gives_no_push():
    s = state()
    f = field(lambda x, y: (x * 0 + F32(0.3), x * 0))
    out = pm.step(s, f, seed_tex(), **kw(push_mode=1, speed_pct=2.0))
    check("flat scalar: max change in R, G (the gradient floor)", float(np.abs(out[..., :2] - s[..., :2]).max()), 0.0)


def test_respawn_changes_exactly_the_u_share_and_lands_on_the_seed():
    s, sd = state(), seed_tex()
    f = np.zeros((FH, FW, 4), F32)
    f[..., 3] = 1                                                           # black field: no push, so only respawn can move particles
    out = pm.step(s, f, sd, **kw(push_mode=0, respawn_pct=10.0, rphase=0.3, roff=777))
    t = (sd[..., 2].astype(np.float64) + 0.3) % 1.0
    expect = t < 0.10
    moved = (np.abs(out[..., :2] - s[..., :2]).max(-1) > 0)
    check("respawned share equals the u rule (count difference)", float(abs(int(moved.sum()) - int(expect.sum()))), 0.0)
    check("expected share is about 10% to within one particle per 1,000", abs(float(expect.mean()) - 0.10), 1e-3)
    n = NST
    iy, ix = np.mgrid[0:n, 0:n]
    sidx = (iy * n + ix + 777) % (n * n)
    want = sd[sidx // n, sidx % n, :2]
    check("respawned particles sit on the seed position at index + roff", float(np.abs(out[expect][:, :2] - want[expect]).max()), 0.0)
    check("others are unchanged", float(np.abs(out[~expect][:, :2] - s[~expect][:, :2]).max()), 0.0)


def test_reset_returns_the_seed():
    s, sd = state(), seed_tex()
    f = field(lambda x, y: (x * 0 + F32(0.9), x * 0 + F32(0.9)))
    out = pm.step(s, f, sd, **kw(push_mode=0, reset_gate=1.0, speed_pct=2.0))
    check("reset: positions equal the seed exactly", float(np.abs(out[..., :2] - sd[..., :2]).max()), 0.0)


def test_positions_wrap():
    s = state(8)
    s[..., 0], s[..., 1] = F32(0.001), F32(0.5)
    f = field(lambda x, y: (x * 0 + F32(0.5 + 0.5 * -1.0), x * 0 + F32(0.5)))      # R = 0: decoded vx = -1
    out = pm.step(s, f, gs.make_seed(8), **dict(fw=FW, fh=FH, nstate=8, push_mode=0, speed_pct=4.6875))   # spd = 3 texels
    want = (0.001 - 3.0 / FW) % 1.0
    check("wrap: x leaves the left border and re-enters on the right", circ(out[..., 0], np.full(out[..., 0].shape, want)), 1e-6)
    check("wrapped x is near 1", float(out[..., 0].min() > 0.9), 1.0)


def test_descend_agrees_with_the_tier1_numpy_model():
    sys.path.insert(0, str(_paths.REPO / "tests" / "records"))
    import spike_particles as sp
    T = sp.field(60.0)
    out3 = np.clip(np.abs(T) * 0.5, 0.0, 1.0)                              # f_chladni out3 at gain 0.5 (nothing clamped)
    H = W = 256
    fld = np.zeros((H, W, 4), F32)
    fld[..., 0], fld[..., 3] = out3.astype(F32), 1
    rng = np.random.default_rng(11)
    n = 64
    s = np.zeros((n, n, 4), F32)
    s[..., 0], s[..., 1], s[..., 3] = rng.uniform(0.2, 0.8, (n, n)), rng.uniform(0.2, 0.8, (n, n)), 1
    out = pm.step(s, fld, gs.make_seed(n), fw=W, fh=H, nstate=n, push_mode=1, speed_pct=0.4 / H * 100)
    # displacement in texels of the mirror
    dx = ((out[..., 0].astype(np.float64) - s[..., 0] + 0.5) % 1.0 - 0.5) * W
    dy = ((out[..., 1].astype(np.float64) - s[..., 1] + 0.5) % 1.0 - 0.5) * H
    # tier 1: velocity field of -STEP * unit gradient of out3 at the grid, read by bilinear at texel-index coordinates (texel i at coordinate i)
    gx, gy = sp.central_grad(out3)
    m = np.maximum(np.hypot(gx, gy), 1e-9)
    vx, vy = -sp.STEP * gx / m, -sp.STEP * gy / m
    px, py = s[..., 0].astype(np.float64) * W - 0.5, s[..., 1].astype(np.float64) * H - 0.5
    tx, ty = sp.bilerp(vx, px.ravel(), py.ravel()).reshape(n, n), sp.bilerp(vy, px.ravel(), py.ravel()).reshape(n, n)
    ok = sp.bilerp(m, px.ravel(), py.ravel()).reshape(n, n) > 1e-4           # skip near-flat places where the floors differ
    err = np.hypot(dx - tx, dy - ty)[ok]
    check("Descend: share of particles within 1e-3 texel of the NumPy tier 1 velocity", float((err > 1e-3).mean()), 0.01)
    check("some particles were compared", float(ok.mean() > 0.5), 1.0)


def test_mutations_are_caught():
    s = state(lo=0.3, hi=0.7)
    f = field(lambda x, y: (F32(0.004) * x + F32(0.1), F32(0.002) * y + F32(0.1)))
    good = pm.step(s, f, seed_tex(), **kw(push_mode=1))
    flipped = pm.step(s, f, seed_tex(), **kw(push_mode=1), bug="descend_sign")
    swapped = pm.step(s, f, seed_tex(), **kw(push_mode=1), bug="swap_xy")
    check("mutation descend_sign differs from the mirror", float(np.abs(good - flipped).max() > 1e-3), 1.0)
    check("mutation swap_xy differs from the mirror", float(np.abs(good - swapped).max() > 1e-3), 1.0)



# ---- inertia (2026-11-29, Matt: "settle more naturally") -------------------------------------------------------------------------
def test_inertia_zero_is_the_plain_push_and_stores_the_velocity():
    s = state()
    f = field(lambda x, y: (x * 0 + F32(0.5 + 0.5 * 0.6), x * 0 + F32(0.5 - 0.5 * 0.4)))
    a = pm.step(s, f, seed_tex(), **kw(push_mode=0, speed_pct=1.0))
    spd = 1.0 / 100 * FH
    check("inertia 0: B holds the target velocity vx in field texels (0.6 * spd)", float(np.abs(a[..., 2] - 0.6 * spd).max()), 1e-5)
    check("inertia 0: A holds vy (-0.4 * spd)", float(np.abs(a[..., 3] + 0.4 * spd).max()), 1e-5)
    check("inertia 0: positions equal the earlier plain step", circ(a[..., 0], (s[..., 0].astype(np.float64) + 0.6 * spd / FW) % 1.0), 2e-6)


def test_inertia_relaxes_geometrically_toward_the_target():
    s = state()
    f = field(lambda x, y: (x * 0 + F32(0.5 + 0.5 * 0.6), x * 0 + F32(0.5)))
    spd = 1.0 / 100 * FH
    v = None
    for k in range(1, 6):
        s = pm.step(s, f, seed_tex(), **kw(push_mode=0, speed_pct=1.0, inertia=0.7))
        want = 0.6 * spd * (1.0 - 0.7 ** k)
        check(f"after {k} steps from rest, velocity = target * (1 - inertia^{k}) (analytic)", float(np.abs(s[..., 2] - want).max()), 1e-5)


def test_inertia_eases_particles_to_rest_on_the_node_line():
    plain = state()
    soft = state()
    f = field(lambda x, y: (F32(0.01) * np.abs(x - F32(31.5)), x * 0))
    for _ in range(200):
        plain = pm.step(plain, f, seed_tex(), **kw(push_mode=1))
        soft = pm.step(soft, f, seed_tex(), **kw(push_mode=1, inertia=0.8))
    d = np.abs(soft[..., 0].astype(np.float64) - 0.5) * FW
    check("inertia 0.8: share of particles farther than 1.5 texels from the node after 200 steps (at most 1%)", float((d > 1.5).mean()), 0.01)
    speed_soft = float(np.hypot(soft[..., 2], soft[..., 3]).mean())
    check("inertia 0.8: mean particle speed at rest, field texels per frame (under 0.02)", speed_soft, 0.02)


def test_respawn_and_reset_zero_the_velocity():
    s, sd = state(), seed_tex()
    s[..., 2], s[..., 3] = F32(0.3), F32(-0.2)
    f = np.zeros((FH, FW, 4), F32)
    f[..., 3] = 1
    out = pm.step(s, f, sd, **kw(push_mode=0, respawn_pct=10.0, rphase=0.3, roff=777, inertia=0.5))
    rsp = ((sd[..., 2].astype(np.float64) + 0.3) % 1.0) < 0.10                 # the u rule picks the respawned set (with inertia the others still drift)
    check("respawned particles have zero velocity", float(np.abs(out[rsp][:, 2:]).max()), 0.0)
    check("the others keep half the old velocity (no push, inertia 0.5)", float(np.abs(out[~rsp][:, 2] - 0.15).max()), 1e-6)
    out = pm.step(s, f, sd, **kw(push_mode=0, reset_gate=1.0, inertia=0.5))
    check("reset: velocity is zero", float(np.abs(out[..., 2:]).max()), 0.0)


def test_inertia_mutation_is_caught():
    s = state()
    s[..., 2] = F32(0.5)
    f = field(lambda x, y: (x * 0 + F32(0.5), x * 0 + F32(0.5)))
    good = pm.step(s, f, seed_tex(), **kw(push_mode=0, speed_pct=1.0, inertia=0.7))
    bad = pm.step(s, f, seed_tex(), **kw(push_mode=0, speed_pct=1.0, inertia=0.7), bug="inertia_ignored")
    check("mutation inertia_ignored differs from the mirror", float(np.abs(good - bad).max() > 1e-3), 1.0)



# ---- Ascend (2026-11-29, Matt: "flowing toward the brighter areas") ---------------------------------------------------------------
def test_ascend_pushes_up_the_ramp():
    s = state(lo=0.3, hi=0.7)
    f = field(lambda x, y: (F32(0.004) * x + F32(0.1), x * 0))
    out = pm.step(s, f, seed_tex(), **kw(push_mode=2))
    check("Ascend on a ramp rising in x: x moves by +0.4 texel (analytic)", circ(out[..., 0], s[..., 0].astype(np.float64) + 0.4 / FW), 2e-6)
    check("Ascend on a ramp: y unchanged", circ(out[..., 1], s[..., 1]), 1e-6)


def test_ascend_collects_on_the_bright_line():
    s = state()
    f = field(lambda x, y: (F32(0.5) - F32(0.01) * np.abs(x - F32(31.5)), x * 0))         # an inverted V: brightest at the line between texels 31 and 32 (u = 0.5)
    for _ in range(120):
        s = pm.step(s, f, seed_tex(), **kw(push_mode=2))
    d = np.abs(s[..., 0].astype(np.float64) - 0.5) * FW
    check("Ascend: share of particles farther than 1.5 texels from the bright line after 120 steps (at most 1%)", float((d > 1.5).mean()), 0.01)


def test_ascend_is_the_mirror_of_descend():
    s = state(lo=0.3, hi=0.7)
    f = field(lambda x, y: (F32(0.004) * x + F32(0.002) * y + F32(0.1), x * 0))
    a = pm.step(s, f, seed_tex(), **kw(push_mode=1))
    b = pm.step(s, f, seed_tex(), **kw(push_mode=2))
    dx_a = (a[..., 0].astype(np.float64) - s[..., 0] + 0.5) % 1.0 - 0.5
    dx_b = (b[..., 0].astype(np.float64) - s[..., 0] + 0.5) % 1.0 - 0.5
    check("Ascend moves exactly opposite to Descend (x displacement sum)", float(np.abs(dx_a + dx_b).max()), 2e-6)


if __name__ == "__main__":
    sys.exit(run(globals()))
