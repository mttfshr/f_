"""
bench_quasi.py -- f_quasi tier 2 (tasks.md T006a): the real codebox file src/f_quasi/codebox_quasi.gen run on the GPU
through the codebox bench and diffed against the NumPy mirror (quasi_mirror.render), plus the invariants a mirror
that shares the code's conventions could not catch.

The codebox is a stateless generator, one pass, three outlets: banded look, bounded gradient vecfield, potential.
Every job pins every Param (the bench keeps a Param's last value between jobs: bench-test-authoring #2).

The aspect comes from the `width` / `height` Params (2026-10-30: `dim` reads 1 in a live jit.gl.pix, so the module
takes the render size through the builder's render_dim; the first input's texture is never read). Every job pins them
to the bench render (256 x 144); test_aspect_follows_width_height checks the aspect follows the Params and not the
first input's size (a render-sized blank and the bench's 4x4 stand-in must give the same frame).

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh tests/modules/quasi/bench_quasi.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 61             # integers only; 60 is bench_caustic_codebox, 70 is bench_modules

import paths as _paths
import math
import sys

import numpy as np

import benchclient as bc
import gpu_sim as g
from harness import check, note, run

import quasi_mirror as q

CODE = (_paths.REPO / "src" / "f_quasi" / "codebox_quasi.gen").read_text()
H, W = 144, 256
BLANK = np.zeros((H, W, 4), np.float32)        # a first input as large as the render (never read)
STAND_IN = np.zeros((4, 4, 4), np.float32)     # the bench's usual bang stand-in (4x4)
PINNED = dict(zoom=0.0, drift=0.0, density=2.0, envelope=0.6, bands=3.0, angle=0.0, gain=1.0, waves=5.0,
              zoom_clk=0.0, drift_clk=0.0, src_mode=0.0, bypass_gate=0.0,
              width=float(W), height=float(H))     # the render size, as render_dim drives them in the module
CASES = {
    "defaults": {},
    "dense, zoomed, capped envelope": dict(zoom=0.5, density=12.0, envelope=0.7),
    "rotated, drifted, banded, gained": dict(angle=33.0, drift=0.37, bands=8.0, gain=2.5),
    "just below the zoom wrap": dict(zoom=0.999, density=8.0),
    "one wave": dict(waves=1.0),
    "between counts, turned": dict(waves=3.5, angle=33.0, drift=0.37),
    "seven waves, dense": dict(waves=7.0, density=12.0, zoom=0.5),
}
# Tolerances, per mechanism (bench-test-authoring #7). The GPU potential matched the float64 mirror to 3.7e-5 over 12
# cases (T006), the NumPy float32 mirror to 2.6e-5; each outlet sees that error through its own gain:
TOL_SCALAR = 1e-4     # P / 2 + 0.5: half the potential error
TOL_VEC = 5e-4        # the gradient numerators carry the same relative trig error; encoded 0.5 * gain (<= 2.5)
TOL_LOOK = 1e-3       # the banded fold's slope is at most 2 * bands (<= 16) times the potential error: <= 6e-4


def gpu(params, inputs=None):
    p = {**PINNED, **params}
    outs, r = bc.run_pass(CODE, inputs or [BLANK], dim=(W, H), params=p, timeout_ms=30000, all_outputs=True)
    if r["status"] != "ok" or outs[0] is None:
        raise AssertionError(f"bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs


def mirror(params):
    p = {**PINNED, **params}
    return q.render(H, W, zoom=p["zoom"], drift=p["drift"], density=p["density"], envelope=p["envelope"],
                    angle=math.radians(p["angle"]), bands=p["bands"], gain=p["gain"],
                    waves=p["waves"])


def worst(a, b):
    a = np.asarray(a, np.float64)
    if not np.isfinite(a).all():
        return float("inf")
    return float(np.abs(a - np.asarray(b, np.float64)).max())


# ---------------------------------------------------------------- tests

def test_compiles_and_runs_all_three_outlets():
    outs = gpu({})
    for i, name in enumerate(("look", "vecfield", "scalar")):
        assert outs[i] is not None, f"outlet {i + 1} ({name}) is silent"
        check(f"{name} outlet finite", 0 if np.isfinite(outs[i]).all() else 1, 0)
        assert float(outs[i][..., :2].std()) > 1e-3, f"{name} outlet is flat"
        print(f"    ok   outlet {i + 1} ({name}): finite, std {float(outs[i][..., :2].std()):.3f}")


def test_outlets_match_mirror():
    for label, params in CASES.items():
        outs = gpu(params)
        tex, vec, sca = mirror(params)
        check(f"[{label}] look RGB vs mirror", worst(outs[0][..., :3], tex[..., :3]), TOL_LOOK)
        check(f"[{label}] look alpha is 1", worst(outs[0][..., 3], 1.0), 0.0)
        check(f"[{label}] vecfield R, G vs mirror", worst(outs[1][..., :2], vec[..., :2]), TOL_VEC)
        check(f"[{label}] vecfield B is 0.5, A is 1", max(worst(outs[1][..., 2], 0.5), worst(outs[1][..., 3], 1.0)), 1e-6)
        check(f"[{label}] scalar RGB vs mirror", worst(outs[2][..., :3], sca[..., :3]), TOL_SCALAR)
        check(f"[{label}] scalar alpha is 1", worst(outs[2][..., 3], 1.0), 0.0)


def test_bypass_states_are_exact():
    """bypass_gate = 1 (never the native @bypass): look and scalar black with alpha 1, vecfield neutral (FR-012;
    the scalar's neutral is black, as f_chladni's magnitude outlet)."""
    outs = gpu(dict(bypass_gate=1.0))
    check("bypass: look is black, A = 1", worst(outs[0], np.array([0, 0, 0, 1.0])), 1e-6)
    check("bypass: vecfield is 0.5 / 0.5 / 0.5 / 1", worst(outs[1], np.array([0.5, 0.5, 0.5, 1.0])), 1e-6)
    check("bypass: scalar is black, A = 1", worst(outs[2], np.array([0, 0, 0, 1.0])), 1e-6)


def test_gain_zero_is_the_neutral_field():
    outs = gpu(dict(gain=0.0))
    check("gain 0: vecfield R, G exactly 0.5", worst(outs[1][..., :2], 0.5), 1e-6)


def test_zoom_and_drift_wrap_on_the_gpu():
    """FR-004 and the wrapped drift phase: a whole cycle of either is the identical frame. Binary fractions, so the
    wrapped parameter is exact in float32 and the frames must agree to rounding."""
    for label, a, b in (("zoom 0.25 vs 1.25", dict(zoom=0.25), dict(zoom=1.25)),
                        ("zoom 0.25 vs -0.75", dict(zoom=0.25), dict(zoom=-0.75)),
                        ("drift 0.5 vs 1.5", dict(drift=0.5), dict(drift=1.5)),
                        ("drift 0.5 vs -0.5", dict(drift=0.5), dict(drift=-0.5))):
        oa, ob = gpu(a), gpu(b)
        check(f"{label}: all three outlets identical", max(worst(oa[i], ob[i]) for i in range(3)), 1e-6)


def test_zoom_wrap_is_seamless_with_drift_running():
    """2026-10-30: the drift phase used to be scaled by 2^i (the octave's slot in the loop), which jumped the pattern at
    every zoom wrap while drift was non-zero (the mirror: |dP| up to 1.5). Now one phase is shared by every octave.
    zoom = 1 - 2^-20 (exact in float32) against zoom = 0 at a non-zero drift: only the one-step zoom slope remains."""
    near = 1.0 - 2.0 ** -20
    for drift in (0.05, 0.37, 0.8):
        a, b = gpu(dict(zoom=near, drift=drift)), gpu(dict(zoom=0.0, drift=drift))
        check(f"drift {drift}: scalar outlet across the zoom wrap", worst(a[2], b[2]), 1e-3)
        check(f"drift {drift}: vecfield R, G across the zoom wrap", worst(a[1][..., :2], b[1][..., :2]), 2e-3)


def test_clock_phases_add_to_zoom_and_drift():
    """zoom_clk and drift_clk are the patcher clock's wrapped phases (T021); they ADD to the dials and the sum wraps.
    Binary fractions, so the sums are exact in float32 and the frames must agree to rounding. src_mode (the dual
    archetype's vs_inState flag) is not read, so it must change nothing."""
    for label, a, b in (("zoom 0.25 + zoom_clk 0.5 vs zoom 0.75", dict(zoom=0.25, zoom_clk=0.5), dict(zoom=0.75)),
                        ("zoom 0.75 + zoom_clk 0.5 vs zoom 0.25 (the sum wraps)", dict(zoom=0.75, zoom_clk=0.5), dict(zoom=0.25)),
                        ("drift 0.25 + drift_clk 0.5 vs drift 0.75", dict(drift=0.25, drift_clk=0.5), dict(drift=0.75)),
                        ("drift 0.75 + drift_clk 0.5 vs drift 0.25 (the sum wraps)", dict(drift=0.75, drift_clk=0.5), dict(drift=0.25)),
                        ("src_mode 1 vs src_mode 0", dict(src_mode=1.0), dict())):
        oa, ob = gpu(a), gpu(b)
        check(f"{label}: all three outlets identical", max(worst(oa[i], ob[i]) for i in range(3)), 1e-6)


def test_aspect_follows_width_height():
    """The aspect is width / height (render_dim, 2026-10-30), not the first input's size. The scalar outlet is compared
    with the mirror at the 16:9 aspect (width 256, height 144, the pinned default) and at aspect 1 (width = height =
    144); the first input is a render-sized blank or the 4x4 stand-in, which must change nothing."""
    nx, ny, _, _ = g.grid(H, W)
    sq = q.field(nx - np.float32(0.5), ny - np.float32(0.5), dtype=np.float32, zoom=0.0, drift=0.0, density=2.0,
                 envelope=0.6)["P"] * np.float32(0.5) + np.float32(0.5)
    wide = mirror({})[2][..., 0]
    check("the two aspects differ (the test can tell them apart)", 0 if worst(wide, sq) > 1e-2 else 1, 0)
    for label, inp in (("render-sized first input", BLANK), ("4x4 stand-in first input", STAND_IN)):
        out_w = gpu({}, inputs=[inp])[2][..., 0]
        check(f"width 256 / height 144, {label}: matches the 16:9 mirror", worst(out_w, wide), TOL_SCALAR)
        out_s = gpu(dict(width=144.0, height=144.0), inputs=[inp])[2][..., 0]
        check(f"width = height = 144, {label}: matches the aspect-1 mirror", worst(out_s, sq), TOL_SCALAR)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
