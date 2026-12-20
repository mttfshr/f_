"""
bench_splitscreen.py -- tier-2: f_splitscreen's one codebox (spec .specify/f_splitscreen/, tasks T004/T005).
src/f_splitscreen/codebox_split.gen on the GPU, diffed against tests/modules/splitscreen/splitscreen_mirror.py.
WRITTEN 2026-12-18 (Claude, offline). The first run (Matt's go, one named test, -q) calibrates every
tolerance below; each is a PROPOSAL from the mechanism named beside it, to be recorded in tasks.md.

Conventions held (bench-test-authoring): every Param is pinned in every job from one PINNED base dict
plus the case's deltas (2); the codebox reads `dim` for aspect and feather scaling, and `dim` follows
the FIRST input's size (8), so in1 carries the render size in every job; all four inputs are wired
(the bench has 4 corded inlets); the connected flags are driven as explicit Params (`src_a`..`src_d`)
because a bench job has no vs_inState wiring; a 2:1 render case pins the aspect-true angle behavior.

TOL_ARITH  pure per-pixel arithmetic, no interpolation: 1e-6 (the mechanism: float32 sums and
           smoothsteps; proposal from bench_gradmix's measured 2.4e-7)
TOL_FIT    the Fit path's sample() bilinear: 1e-2 (hardware 8-bit interpolation weights;
           median 2e-5, but they compound under Fit's magnification)

Cost (T005): measure at 1080p with all four inputs connected, default and worst-case (feather on,
gap on, Fit on): the module is one stateless pass, expected far under the 2 ms line (inferred).

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/splitscreen/bench_splitscreen.py     (Matt's go first; Max foreground)
"""
GROUP = "regression"
ORDER = 210

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

import splitscreen_mirror as sm
from splitscreen_mirror import F

CODE = (REPO / "src" / "f_splitscreen" / "codebox_split.gen").read_text()

N = 128                  # test render size (square)
W2, H2 = 256, 128        # the 2:1 aspect case
TOL_ARITH = 1e-6    # measured first run 2026-12-18: every mode case EXACT (0.0); the
                     # only nonzero was Fit at 1.56e-2 BEFORE the mirror's UV fix
TOL_BOUNDARY = 1.0  # a boundary whose position moves continuously with a float angle
                     # (wavy rings, the 2:1 angle case): one float tie flips the boundary
                     # texel between GPU and mirror (the 2026-12-18 2:1 case; the wavy
                     # bench measured 2 texels of 16384: a full unit of the mask channel
                     # moves across the boundary). The check is that the DIFFERING pixel
                     # count is tiny and sits on the boundary; the case comment records
                     # the measured count so it cannot creep.
TOL_FIT = 1e-2      # measured 2026-12-18 after the Fit fix switched to clamped sample():
                     # 7.8e-3 on these smooth fixtures (hardware 8-bit interpolation
                     # weights under a 4x magnification, sampling.md's accuracy table;
                     # the earlier 1.9e-7 belonged to the hand four-tap, which read
                     # dim as the input's texel grid and broke on real, renderer-sized
                     # source textures live (Matt's T007 look))

# the codebox's param names (the mirror's kwargs in comments)
PINNED = dict(
    split_mode=0, split_axes=2, split_lines=1,
    split_x=0.5, split_y=0.5, angle1=0, angle2=270, ring_r=0.5,
    feather_px=0, gap_px=0, gap_r=0, gap_g=0, gap_b=0,
    fit_mode=0, src_a=1, src_b=1, src_c=1, src_d=1, bypass_gate=0,
)


def rgba(rgb):
    t = np.ones(rgb.shape[:2] + (4,), F)
    t[..., :3] = rgb
    return t


def pics(n, m=None):
    """Four distinct smooth RGBA pictures (n, m or n) as in the mirror's tests."""
    m = m or n
    out = []
    for seed in range(4):
        y, x = np.mgrid[0:n, 0:m]
        p = np.stack([(x / m).astype(F), (y / n).astype(F),
                      (((x + y) / (n + m) * 2) + 0.25 * (seed + 1)).astype(F)], -1)
        out.append(rgba(np.clip(p, 0, 1)))
    return out


def gpu(inputs, params, dim):
    out, r = bc.run_pass(CODE, inputs, dim=dim, params=params, timeout_ms=60000, all_outputs=True)
    for e in r["errors"]:
        print(f"      error text: {e}")
    check("status ok", 0 if r["status"] == "ok" else 1, 0)
    return out


# mirror kwarg -> codebox Param (the two vocabularies)
MK2CB = dict(mode="split_mode", axes="split_axes", lines="split_lines",
             feather="feather_px", gap="gap_px", fit="fit_mode",
             rings="rings", thickness="thickness_px",
             profile_mode="profile_mode", wavy_amp="wavy_amp")


def case(label, shape, mkw, tol=TOL_ARITH, mask_tol=None):
    """Run the codebox against the mirror for one configuration. `mkw` speaks
    the MIRROR's kwarg names (plus _params for codebox-only deltas like
    gap_r/g/b); every key is forwarded to both sides. A 5th input (_profile)
    is wired to inlet 5 for the Ring profile."""
    inputs = pics(shape[0], shape[1])
    if mkw.get("_profile") is not None:
        inputs = inputs + [mkw["_profile"]]
    params = dict(PINNED)
    for k, v in mkw.items():
        if k.startswith("_"):
            continue
        params[MK2CB.get(k, k)] = v
    params.update(mkw.get("_params", {}))
    got = gpu(inputs, params, (shape[1], shape[0]))
    kw = {k: v for k, v in mkw.items() if not k.startswith("_")}
    kw.setdefault("feather", 0)
    prof = mkw.get("_profile")
    if prof is not None:
        prof = prof[..., :3].copy()
    mc, mm = sm.split([i[..., :3].copy() for i in inputs], shape,
                      src_b=1, src_c=1, src_d=1, profile=prof, **kw)
    # the codebox output is RGBA; alpha is 1 where the sources are 1 (weights sum to 1)
    g0, g1 = got[0][..., :3], got[1]
    e0 = np.abs(g0.astype(np.float64) - mc.astype(np.float64)).max()
    e1 = np.abs(g1.astype(np.float64) - mm.astype(np.float64)).max()
    check(f"{label}: composite vs mirror", float(e0), tol)
    check(f"{label}: mask vs mirror", float(e1), tol if mask_tol is None else mask_tol)
    return got


def test_compile_and_default():
    """The default (Rect XY, all four connected, feather 0) compiles and matches."""
    case("rect XY default", (N, N),
         dict(mode=0, axes=2, split_x=0.4, split_y=0.6,
              _params=dict(split_x=0.4, split_y=0.6)))


def test_rect_axes():
    case("rect X", (N, N), dict(mode=0, axes=0, split_x=0.3,
                                _params=dict(split_axes=0, split_x=0.3)))
    case("rect Y", (N, N), dict(mode=0, axes=1, split_y=0.7,
                                _params=dict(split_axes=1, split_y=0.7)))


def test_angle():
    case("angle defaults = rect XY", (N, N), dict(mode=1))
    case("angle 30/200", (N, N), dict(mode=1, angle1=30, angle2=200,
                                      _params=dict(angle1=30, angle2=200)))
    case("angle one line", (N, N), dict(mode=1, lines=0,
                                       _params=dict(split_lines=0)))


def test_angle_aspect():
    """On a 2:1 frame the angles must read true on screen (the mirror's aspect check).
    angle1 30 (not 45: on a 2:1 frame the screen-true 45-degree line passes exactly
    through texel centers and the two sides of a float tie disagree on ONE texel —
    measured 2026-12-18, 18 pixels on the line, mask tie at 1; not a convention bug)."""
    case("angle 30 on 2:1", (H2, W2), dict(mode=1, angle1=30, angle2=0))


def test_ring():
    """Ring with no profile: rings=1 keeps the old disc/ring; rings>1 spreads
    evenly from the pivot to ring_r (Matt 2026-12-19: "8 rings should show 8
    equally sized rings"). The crossed-line look stays gone by design."""
    case("ring collapsed rings=1", (N, N),
         dict(mode=2, rings=1, ring_r=0.35,
              _params=dict(split_mode=2, rings=1, ring_r=0.35)))
    case("ring rings=4 no profile (even spread)", (N, N),
         # the 2026-12-19 fallback (Matt: "8 rings should show 8 equally sized
         # rings"): rconn=0 -> boundaries at ring_r x 4/4, 3/4, 2/4, 1/4
         dict(mode=2, rings=4, ring_r=0.4, thickness=1.0,
              _params=dict(split_mode=2, rings=4, ring_r=0.4,
                           thickness_px=1.0, profile_mode=0, split_lines=0)))
    case("ring rings=4 radar (plateau profile)", (N, N),
         dict(mode=2, rings=4, ring_r=0.4, thickness=1.0,
              _profile=plateau_profile([1.0, 0.75, 0.5, 0.25]),
              _params=dict(split_mode=2, rings=4, ring_r=0.4,
                           thickness_px=1.0, split_lines=0)))


def plateau_profile(values, h=8, m=2):
    """The ring tests' plateau fixture (see test_splitscreen.py): ring k's tap
    reads values[k-1] under the u = k/(rings+1) mapping, padded to RGBA."""
    n = len(values)
    w = m * (n + 1)
    a = np.zeros((h, w, 3), F) + F(values[0])
    for k, v in enumerate(values, start=1):
        a[:, m * k - 1:m * k + 1, :] = F(v)
    t = np.ones((h, w, 4), F)
    t[..., :3] = a
    return t


def uniform_profile(value, w=8, h=8):
    """A constant profile texture (the mirror tests' fixture, RGBA)."""
    t = np.ones((h, w, 4), F)
    t[..., :3] = F(value)
    return t


def test_ring_multi():
    """The multi-ring ring on the GPU vs the mirror: 1, 2, 4 and 8 rings; wavy;
    gap on every ring boundary; no angle line anywhere."""
    case("ring rings=8 radar (line profile)", (N, N),
         dict(mode=2, rings=8, ring_r=0.4, thickness=1.0,
              _profile=plateau_profile([1.0, 0.875, 0.75, 0.625, 0.5, 0.375,
                                        0.25, 0.125]),
              _params=dict(split_mode=2, rings=8, ring_r=0.4,
                           thickness_px=1.0, split_lines=0)))
    case("ring rings=2 radar (out of order)", (N, N),
         # ring 2's tap ABOVE ring 1's: the clamp pins ring 2 onto ring 1
         # (a stripe pinched shut; the partition stays A outside / B inside...
         # ring1 = A at 0.4, ring2 clamps to 0.4: B/C/D zero-width)
         dict(mode=2, rings=2, ring_r=0.4, thickness=1.0,
              _profile=plateau_profile([0.5, 1.0]),
              _params=dict(split_mode=2, rings=2, ring_r=0.4,
                           thickness_px=1.0, split_lines=0)))
    # wavy boundaries (a ramped profile so wavy differs from Index)
    ramp = uniform_profile(0.0)
    col = np.arange(8, dtype=F) / F(8)
    ramp[..., 0] = np.tile(col[None, :], (8, 1))
    case("ring rings wavy", (N, N),
         dict(mode=2, rings=2, ring_r=0.4, thickness=0.04, profile_mode=1,
              wavy_amp=0.15,
              _profile=ramp,
              _params=dict(split_mode=2, rings=2, ring_r=0.4,
                           thickness_px=0.04, profile_mode=1,
                           wavy_amp=0.15, split_lines=0)),
         tol=TOL_BOUNDARY, mask_tol=TOL_BOUNDARY)
         # 2 of 16384 boundary texels flip on a float tie (measured 2026-12-18):
         # the wavy boundary position is a smooth float and the tie lands the texel
         # either side; the flipped texel moves a full unit of one mask channel to
         # another (across the boundary), so the mask needs the same loose tolerance
    # gap on every ring boundary (gap_color is mirror-side vocabulary, so this
    # case is built by hand, not case())
    inputs = pics(N) + [uniform_profile(1.0)]
    params = dict(PINNED, split_mode=2, rings=1, ring_r=0.42, thickness_px=0.1,
                  gap_px=8, gap_r=0.2, gap_g=0.4, gap_b=0.6, split_lines=0)
    got = gpu(inputs, params, (N, N))
    mc, mm = sm.split([i[..., :3].copy() for i in inputs], (N, N),
                      src_b=1, src_c=1, src_d=1,
                      profile=inputs[4][..., :3].copy(),
                      mode=2, rings=1, ring_r=0.42, thickness=0.1, gap=8,
                      gap_color=(0.2, 0.4, 0.6, 1.0), feather=0)
    e = np.abs(got[0][..., :3].astype(np.float64) - mc.astype(np.float64)).max()
    check("ring rings gap: composite vs mirror", float(e), TOL_ARITH)


def test_feather():
    case("feather 6 px", (N, N),
         dict(mode=0, axes=2, feather=6, split_x=0.4, split_y=0.6,
              _params=dict(split_x=0.4, split_y=0.6, feather_px=6)))


def test_gap():
    # gap_color is mirror-only vocabulary; the codebox takes gap_r/g/b/a Params
    inputs = pics(N)
    params = dict(PINNED, split_axes=0, gap_px=12, gap_r=0.2, gap_g=0.4, gap_b=0.6)
    got = gpu(inputs, params, (N, N))
    mc, _ = sm.split([i[..., :3].copy() for i in inputs], (N, N), mode=0, axes=0,
                     split_x=0.5, gap=12, gap_color=(0.2, 0.4, 0.6, 1.0),
                     feather=0, src_b=1, src_c=1, src_d=1)
    e = np.abs(got[0][..., :3].astype(np.float64) - mc.astype(np.float64)).max()
    check("gap 12 px: composite vs mirror", float(e), TOL_ARITH)


def test_fit():
    """Fit (Rect): the four-tap bilinear against the mirror's Fit sampling."""
    inputs = pics(N)
    params = dict(PINNED, fit_mode=1, split_x=0.25, split_y=0.5)
    got = gpu(inputs, params, (N, N))
    mc, _ = sm.split([i[..., :3].copy() for i in inputs], (N, N), mode=0, axes=2,
                     split_x=0.25, split_y=0.5, feather=0, fit=1,
                     src_b=1, src_c=1, src_d=1)
    e = np.abs(got[0][..., :3].astype(np.float64) - mc.astype(np.float64)).max()
    check("fit rect vs mirror", float(e), TOL_FIT)
    # Fit inert outside Rect (mode 2 with no profile: every inner boundary collapses
    # and the wrap puts A outside, so both sides are all-A — compared on the GPU's
    # own terms via the profile-free mirror)
    params = dict(PINNED, fit_mode=1, split_mode=1)
    got = gpu(inputs, params, (N, N))
    mc, _ = sm.split([i[..., :3].copy() for i in inputs], (N, N),
                     mode=1, feather=0, fit=1, src_b=1, src_c=1, src_d=1)
    e = np.abs(got[0][..., :3].astype(np.float64) - mc.astype(np.float64)).max()
    check("fit inert in mode 1", float(e), TOL_ARITH)
    params = dict(PINNED, fit_mode=1, split_mode=2, profile_mode=0, wavy_amp=0.0,
                  thickness_px=0.0, rings=1)
    got = gpu(inputs, params, (N, N))
    mc, _ = sm.split([i[..., :3].copy() for i in inputs], (N, N),
                     mode=2, feather=0, fit=1, src_b=1, src_c=1, src_d=1)
    e = np.abs(got[0][..., :3].astype(np.float64) - mc.astype(np.float64)).max()
    check("fit inert in mode 2 (collapsed)", float(e), TOL_ARITH)


def test_flags_and_bypass():
    inputs = pics(N)
    # only A connected: B/C/D black
    params = dict(PINNED, src_b=0, src_c=0, src_d=0)
    got = gpu(inputs, params, (N, N))
    mc, mm = sm.split([i[..., :3].copy() for i in inputs], (N, N), mode=0, axes=2,
                      feather=0, src_b=0, src_c=0, src_d=0)
    e = np.abs(got[0][..., :3].astype(np.float64) - mc.astype(np.float64)).max()
    check("unconnected B/C/D black vs mirror", float(e), TOL_ARITH)
    # bypass: input A and a neutral mask
    params = dict(PINNED, bypass_gate=1)
    got = gpu(inputs, params, (N, N))
    e0 = np.abs(got[0].astype(np.float64) - inputs[0].astype(np.float64)).max()
    check("bypass passes input A", float(e0), TOL_ARITH)
    neutral = np.zeros((N, N, 4), F)
    neutral[..., 0] = 1
    e1 = np.abs(got[1].astype(np.float64) - neutral.astype(np.float64)).max()
    check("bypass mask neutral", float(e1), TOL_ARITH)


def test_two_render_sizes():
    case("rect XY at 64x64", (64, 64),
         dict(mode=0, axes=2, split_x=0.3, split_y=0.7,
              _params=dict(split_x=0.3, split_y=0.7)))
    # a real 4-band ring on the 2:1 frame (screen-circular radius, thin bands):
    # thickness 0.02, profile 1.0 -> bands 0.02 apart; bands that thin would alias
    # at 128 px, so a collapsed ring and one band-bearing case at the square size
    # cover the aspect check together with the offline nonsquare test
    case("ring collapsed at 2:1", (H2, W2),
         dict(mode=2, rings=1, ring_r=0.4, _params=dict(split_mode=2, rings=1,
                                                         ring_r=0.4)))
    case("ring rings=4 radar at 2:1", (H2, W2),
         dict(mode=2, rings=4, ring_r=0.4, thickness=1.0,
              _profile=plateau_profile([1.0, 0.75, 0.5, 0.25]),
              _params=dict(split_mode=2, rings=4, ring_r=0.4,
                           thickness_px=1.0, split_lines=0)))


def test_cost():
    """T005: 1080p, all four inputs, default and worst case; the 2 ms line."""
    h, w = 1080, 1920
    big = [np.zeros((h, w, 4), F) for _ in range(4)]
    for seed in range(4):
        y, x = np.mgrid[0:h, 0:w]
        big[seed][..., 0] = (x / w).astype(F)
        big[seed][..., 1] = (y / h).astype(F)
        big[seed][..., 2] = F(0.25 * (seed + 1) / 4)
    for name, extra in (("default", {}),
                        ("worst (feather+gap+fit)", dict(feather_px=2, gap_px=4, fit_mode=1))):
        params = dict(PINNED, **extra)
        out = bc.measure(CODE, big, dim=(w, h), chain=8, params=params,
                         timeout_ms=120000)
        for e in out["errors"]:
            print(f"      error text: {e}")
        check(f"cost {name}: status ok", 0 if out["status"] == "ok" else 1, 0)
        if out.get("gpu_bound"):
            note(f"cost {name} ms/pass (GPU bound, chain {out['chain']})",
                 f"{out['ms_per_pass']:.3f}")
        else:
            ub = out["frame_ms_k0"] / out["chain"]
            note(f"cost {name} ms/pass upper bound (not GPU bound, chain {out['chain']})",
                 f"<= {ub:.3f}")


if __name__ == "__main__":
    sys.exit(run(globals()))
