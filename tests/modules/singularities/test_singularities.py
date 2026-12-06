"""test_singularities.py -- tier-1 tests for the not-yet-built f_singularities module (tasks T009, T010; spec Success Criteria).

Ground truth is independent of the mirror: closed forms (a vortex pair on half-integer centers, conjugation, global
phase rotation, periodic roll, net charge zero, uniform and neutral fields), a float64 wrapped-phase sum (the spike's
reference) on a short f_cgl run, f_nematic's own winding() on a short nematic run (this pins the sign: plus is a +1/2
defect), a brute-force Euclidean distance, and the lattice-point count of a disc. A mutation check follows.

Run:  tests/run.sh -q tests/modules/singularities/test_singularities.py
"""
import importlib.util
import sys

import numpy as np

import paths as _paths
from harness import check, note, run  # noqa: E402
from singularities_mirror import F32, R_MAX, chain, coverage, detect, distance, encode_xy, hdist, winding_xy  # noqa: E402

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "nematic"))
import nematic_mirror as nm  # noqa: E402

BUGS = ("swap_loop", "swap_sign", "no_wrap", "open_both", "taxicab")


def noise_field(n, seed, amp=0.5):
    r = np.random.default_rng(seed)
    return encode_xy(amp * r.standard_normal((n, n)), amp * r.standard_normal((n, n)))


def pair_field(n=256, c1=63.5, c2=191.5):
    y, x = np.mgrid[0:n, 0:n].astype(float)
    a = ((x - c1) + 1j * (y - c1)) * np.conj((x - c2) + 1j * (y - c2))
    a = a / np.abs(a).max()
    return encode_xy(a.real, a.imag)


def test_vortex_pair_locations_and_signs():
    """A counterclockwise vortex z1 gives a plus mark on its plaquette, the conjugate vortex a minus one (derived by
    hand from the loop order: right, up, left, down is counterclockwise with the row index up)."""
    plus, minus = detect(pair_field())
    check("plus marks", abs(int(plus.sum()) - 1), 0)
    check("minus marks", abs(int(minus.sum()) - 1), 0)
    check("plus at plaquette (63, 63)", float(not plus[63, 63]), 0)
    check("minus at plaquette (191, 191)", float(not minus[191, 191]), 0)


def test_conjugation_flips_signs():
    for seed in (1, 2, 3):
        t = noise_field(128, seed)
        re, im = (t[..., 0] - F32(0.5)) * F32(2), (t[..., 1] - F32(0.5)) * F32(2)
        w = winding_xy(re, im)
        wc = winding_xy(re, -im)
        check(f"seed {seed}: w(conj A) + w(A) is zero everywhere, mismatching texels", int((w + wc != 0).sum()), 0)
        note(f"seed {seed} marks", f"+{int((w > 0).sum())} -{int((w < 0).sum())}")


def test_global_phase_rotation_changes_no_mark():
    base = noise_field(128, 5)
    re, im = (base[..., 0] - F32(0.5)) * F32(2), (base[..., 1] - F32(0.5)) * F32(2)
    ref = winding_xy(re, im)
    for phi in (0.3, 1.1, 2.0, 3.0, 4.4, 5.9):
        c, s = np.cos(phi), np.sin(phi)
        t = encode_xy(c * re.astype(float) - s * im.astype(float), s * re.astype(float) + c * im.astype(float))
        r2, i2 = (t[..., 0] - F32(0.5)) * F32(2), (t[..., 1] - F32(0.5)) * F32(2)
        check(f"phase rotation {phi}: mismatching plaquettes", int((winding_xy(r2, i2) != ref).sum()), 0)


def test_periodic_roll_rolls_the_marks():
    t = noise_field(96, 7)
    p, m = detect(t)
    for dy, dx in ((1, 0), (0, 5), (13, 40), (95, 95)):
        pr, mr = detect(np.roll(t, (dy, dx), (0, 1)))
        check(f"roll ({dy}, {dx}) plus", int((pr != np.roll(p, (dy, dx), (0, 1))).sum()), 0)
        check(f"roll ({dy}, {dx}) minus", int((mr != np.roll(m, (dy, dx), (0, 1))).sum()), 0)


def test_net_charge_zero_on_a_periodic_grid():
    for seed in (11, 12, 13, 14):
        p, m = detect(noise_field(128, seed))
        check(f"seed {seed}: plus minus minus count", abs(int(p.sum()) - int(m.sum())), 0)
        check(f"seed {seed}: marks exist (test is not vacuous)", float(p.sum() == 0), 0)


def test_uniform_and_neutral_fields_have_no_marks():
    """Spec D8: a constant field, vs_black (all zeros, decodes to (-1, -1)) and the neutral vecfield have no crossings."""
    for label, (r, g) in {"neutral 0.5": (0.5, 0.5), "vs_black 0": (0.0, 0.0), "all ones": (1.0, 1.0),
                          "off-axis": (0.75, 0.3), "negative": (0.2, 0.9)}.items():
        t = np.zeros((64, 64, 4), F32)
        t[..., 0], t[..., 1], t[..., 3] = r, g, 1
        p, m = detect(t)
        check(f"{label}: marks", int(p.sum() + m.sum()), 0)


def test_non_finite_input_makes_no_mark_and_no_error():
    t = np.zeros((32, 32, 4), F32)
    t[..., 0], t[..., 1], t[..., 3] = 0.8, 0.7, 1
    t[10, 10, 0] = np.nan
    t[20, 5, 1] = np.inf
    p, m = detect(t)
    check("marks around non-finite texels in a uniform field", int(p.sum() + m.sum()), 0)


def test_sign_convention_matches_nematic_mirror():
    """Plus is a +1/2 defect: the packed outlet of a short active-nematic run, against f_nematic's own winding()."""
    sim = nm.Nematic(64, dx=0.5)
    q = nm.seed_noise(64, 3, shape="uniform")
    for _ in range(200):
        q, _u = sim.step_C(q, 0.2, 2.0, 0.0, "fd")
        q = nm.contain(q)
    packed = nm.encode_outlets(q)[1].astype(F32)
    p, m = detect(packed)
    w = nm.winding(q)
    note("nematic marks", f"+{int(p.sum())} -{int(m.sum())}")
    check("nematic run has defects", float(int(p.sum()) == 0), 0)
    check("plus equals winding > 0, mismatching plaquettes", int((p != (w > 0.5)).sum()), 0)
    check("minus equals winding < 0, mismatching plaquettes", int((m != (w < -0.5)).sum()), 0)


def test_cgl_run_against_the_wrapped_phase_sum():
    """The f_cgl spike integrator (float64) for 300 steps, D10-encoded; reference = wrapped phase steps around the loop."""
    spec = importlib.util.spec_from_file_location("cglspike", _paths.REPO / "ideas" / "f_cgl_spike.py")
    sp = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(sp)
    n = 64
    rng = np.random.default_rng(1)
    A = 0.5 * (rng.standard_normal((n, n)) + 1j * rng.standard_normal((n, n)))
    step = sp.make_stepper(2.0, -1.0, 0.1, n, 50.0)
    for _ in range(300):
        A = step(A)
    gain = np.exp(0.05)                                    # the module's D15a scaling at dt 0.1
    t = encode_xy(np.clip(A.real * gain, -1, 1), np.clip(A.imag * gain, -1, 1))
    th = np.angle((t[..., 0].astype(float) - 0.5) + 1j * (t[..., 1].astype(float) - 0.5))

    def wrap(d):
        return (d + np.pi) % (2 * np.pi) - np.pi
    t0, t1 = th, np.roll(th, -1, 1)
    t2, t3 = np.roll(t1, -1, 0), np.roll(th, -1, 0)
    ref = np.rint((wrap(t1 - t0) + wrap(t2 - t1) + wrap(t3 - t2) + wrap(t0 - t3)) / (2 * np.pi)).astype(int)
    p, m = detect(t)
    note("cgl marks", f"+{int(p.sum())} -{int(m.sum())}")
    check("run has defects", float(int(p.sum()) == 0), 0)
    check("plus mismatches", int((p != (ref > 0)).sum()), 0)
    check("minus mismatches", int((m != (ref < 0)).sum()), 0)


def _brute(marks, radius):
    """Nearest periodic Euclidean distance to any mark, brute force; inf with no marks."""
    h, w = marks.shape
    ys, xs = np.nonzero(marks)
    y, x = np.mgrid[0:h, 0:w]
    best = np.full((h, w), np.inf)
    for my, mx in zip(ys, xs):
        dy = np.minimum(np.abs(y - my), h - np.abs(y - my))
        dx = np.minimum(np.abs(x - mx), w - np.abs(x - mx))
        best = np.minimum(best, np.sqrt(dx * dx + dy * dy))
    return best


def test_distance_is_exact_euclidean_within_the_radius():
    rng = np.random.default_rng(2)
    for radius in (1, 3, 8, R_MAX):
        marks = rng.random((64, 64)) < 0.01
        got = distance(hdist(marks, radius), radius)
        want = _brute(marks, radius)
        inside = want <= radius
        check(f"radius {radius}: worst error where the truth is within the radius", float(np.abs(got - want)[inside].max()), 1e-9)
        check(f"radius {radius}: texels beyond the radius read beyond it", float((got[~inside] <= radius).sum()), 0)


def test_disc_area_is_the_lattice_point_count():
    """One mark, a hard edge: the covered texels are the integer points with dx^2 + dy^2 <= size^2 (Gauss circle)."""
    n = 129
    t = np.zeros((n, n, 4), F32)
    t[..., 0], t[..., 1], t[..., 3] = 0.5, 0.5, 1                      # neutral: no marks, add one by hand below
    for pct in (2.0, 4.0, 7.0):                                        # size = pct / 100 * 129 texels
        size = pct / 100.0 * n
        radius = int(np.ceil(size))
        plus = np.zeros((n, n), bool)
        plus[64, 64] = True
        d = distance(hdist(plus, radius), radius)
        covered = int((coverage(d, size, 0.0) > 0.5).sum())
        want = sum(1 for dy in range(-radius, radius + 1) for dx in range(-radius, radius + 1) if dx * dx + dy * dy <= size * size)
        check(f"size {pct}% ({size:.2f} texels): covered minus lattice count", abs(covered - want), 0)
        note(f"size {pct}%: area", f"{covered} texels (pi r^2 = {np.pi * size * size:.1f})")


def test_soft_edge_regions():
    for soft in (0.2, 0.5, 1.0):
        size = 8.0
        d = np.array([0.0, size * (1 - soft) * 0.99, size, size * 1.5])
        c = coverage(d, size, soft)
        check(f"soft {soft}: inside is 1", abs(float(c[0]) - 1.0), 1e-12)
        check(f"soft {soft}: at the edge is 0", abs(float(c[2])), 1e-12)
        check(f"soft {soft}: beyond is 0", abs(float(c[3])), 1e-12)
        mid = coverage(np.array([size * (1 - soft / 2)]), size, soft)[0]
        check(f"soft {soft}: midpoint of the band is 1/2", abs(float(mid) - 0.5), 1e-9)


def test_outlets_charge_filter_and_bypass():
    t = pair_field()                                                   # one plus, one minus
    for charge, want_p, want_m in ((0, 1, 1), (1, 1, 0), (2, 0, 1)):
        o0, o1 = chain(t, size_pct=1.5, soft=0.0, charge=charge)
        check(f"charge {charge}: out1 R has marks", float((o1[..., 0].max() > 0.5) != bool(want_p)), 0)
        check(f"charge {charge}: out1 G has marks", float((o1[..., 1].max() > 0.5) != bool(want_m)), 0)
        check(f"charge {charge}: out0 is the max of the two, rgb equal", float(np.abs(o0[..., 0] - np.maximum(o1[..., 0], o1[..., 1])).max()), 1e-6)
        check(f"charge {charge}: out1 B is 0 and A is 1", float(np.abs(o1[..., 2]).max() + np.abs(o1[..., 3] - 1).max()), 0)
    o0, o1 = chain(t, bypass=1.0)
    check("bypass: out0 is (0,0,0,1)", float(np.abs(o0 - np.array([0, 0, 0, 1], F32)).max()), 0)
    check("bypass: out1 is (0,0,0,1)", float(np.abs(o1 - np.array([0, 0, 0, 1], F32)).max()), 0)


def test_size_cap_truncates_at_r_max():
    """D4: past R_MAX texels the dial saturates; the disc stops growing at 16 texels (a documented limit)."""
    n = 129
    t = np.zeros((n, n, 4), F32)
    t[..., 0], t[..., 1], t[..., 3] = 0.5, 0.5, 1
    o_a, _ = chain(pair_field(256), size_pct=10.0, soft=0.0)           # 25.6 texels requested at 256 high
    o_b, _ = chain(pair_field(256), size_pct=100.0, soft=0.0)          # far past the cap
    check("size 10% and 100% give the same marks once both are past the cap", float(np.abs(o_a - o_b).max()), 0)
    ys, xs = np.nonzero(o_a[:128, :128, 0] > 0.5)                     # the plus disc only (the minus one is at 191)
    extent = max(ys.max() - ys.min(), xs.max() - xs.min()) // 2
    check("capped disc half-extent is R_MAX texels", abs(int(extent) - R_MAX), 0)


def tie_ring():
    """One plaquette whose corners are (1,0), (0,1), (-1,0), (0,-1): a +1 winding with two exact zeros of Im and Re."""
    n = 64
    t = np.zeros((n, n, 4), F32)
    t[..., 0], t[..., 1], t[..., 3] = 0.5, 0.5, 1
    for (y, x), (r, g) in {(31, 31): (1.0, 0.5), (31, 32): (0.5, 1.0), (32, 32): (0.0, 0.5), (32, 31): (0.5, 0.0)}.items():
        t[y, x, 0], t[y, x, 1] = r, g
    return t


def test_exact_ties_and_the_two_consistent_rules():
    """A crossing landing exactly on the axis is still counted (open-ended ties would lose it), and the two consistent
    tie rules (this module's half-open one and the arriving-edge one) give the same marks."""
    t = tie_ring()
    p, m = detect(t)
    check("tie ring: plaquette (31, 31) is a plus mark", float(not p[31, 31]), 0)
    check("tie ring: plaquette (31, 31) is not a minus mark", float(m[31, 31]), 0)
    # The neighbors that share a ring edge sit next to EXACT ZERO vectors, whose phase is undefined: they can show a
    # lone crossing (here minus marks). A plaquette that contains an exact zero vector has no defined winding.
    note("tie ring: marks elsewhere (zero-vector neighbors, undefined)", f"+{int(p.sum()) - int(p[31, 31])} -{int(m.sum())}")
    re, im = (t[..., 0] - F32(0.5)) * F32(2), (t[..., 1] - F32(0.5)) * F32(2)
    a = winding_xy(re, im)
    b = winding_xy(re, im, bug="closed_tie")
    check("tie ring: both rules mark plaquette (31, 31) the same way", float(a[31, 31] != b[31, 31]), 0)
    # Away from exact zero vectors, and from edges that pass through the origin (two ADJACENT Im = 0 texels of opposite
    # Re sign: undefined winding, found at 10% tie density, 150 plaquettes), any consistent tie rule gives the same
    # total: the pair field, and noise with an ISOLATED texel in every 3 x 3 forced to Im = 0 exactly.
    nz = noise_field(96, 9)
    yy, xx = np.mgrid[0:96, 0:96]
    nz[..., 1] = np.where((yy % 3 == 0) & (xx % 3 == 0), F32(0.5), nz[..., 1])
    for label, tex in (("pair field", pair_field()), ("noise with forced ties", nz)):
        rr, ii = (tex[..., 0] - F32(0.5)) * F32(2), (tex[..., 1] - F32(0.5)) * F32(2)
        check(f"{label}: closed_tie rule gives the same windings, mismatching plaquettes",
              int((winding_xy(rr, ii) != winding_xy(rr, ii, bug="closed_tie")).sum()), 0)
        note(f"{label}: exact Im = 0 texels", int((ii == 0).sum()))


def test_mutation_check():
    """Each named mistake must change an output on an input chosen to expose it (the mutation check, once)."""
    n = 64
    y, x = np.mgrid[0:n, 0:n].astype(float)
    a = ((x - 63.5) + 1j * (y - 31.5)) * np.conj((x - 31.5) + 1j * (y - 31.5))       # a pair straddling the seam
    a = a / np.abs(a).max()
    cases = {"swap_loop": pair_field(), "swap_sign": pair_field(), "taxicab": pair_field(),
             "no_wrap": encode_xy(a.real, a.imag), "open_both": tie_ring()}
    for bug in BUGS:
        t = cases[bug]
        kw = dict(size_pct=2.0, soft=0.5)
        a0, a1 = chain(t, **kw)
        b0, b1 = chain(t, bug=bug, **kw)
        err = max(float(np.abs(a0 - b0).max()), float(np.abs(a1 - b1).max()))
        note(f"mutation '{bug}' worst error", err)
        check(f"mutation caught: {bug}", float(err <= 1e-3), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
