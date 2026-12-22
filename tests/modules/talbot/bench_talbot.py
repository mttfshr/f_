"""
bench_talbot.py -- f_talbot tier 2 (tasks.md T010, T011): the real codebox file src/f_talbot/codebox_talbot.gen run on the
GPU through the codebox bench and diffed against the NumPy mirror (talbot_mirror.render), plus the invariants a mirror that
shares the code's conventions could not catch, and the cost at 1080p (Constraint 7: 2 ms).

The codebox is a stateless generator, one pass, three outlets: look, flow vecfield, brightness. Every job pins every Param
(the bench keeps a Param's last value between jobs: bench-test-authoring #2).

The aspect and the Orders cap come from the `width` / `height` Params (render_dim in the module); every job pins them to the
bench render (256 x 144) unless it is the cost run. The first input is the optional depth map (spec FR-013), read only
while src_mode is 1.

The loop bound is a computed variable (plan D-1, tasks T008): test_orders_bound_is_honoured is the first thing to look at if
the compile fails or the parity is off by order 1 for every case: the fallback is a Param.

Tolerances below were set BEFORE the first bench run, from the mirror's own float32-versus-float64 error (test_talbot.py,
T003: 2.5e-5 at Soften 0.1, 1e-3 with hard edges at 128 orders); the first run calibrates them and the record in tasks.md
says which were changed.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh tests/modules/talbot/bench_talbot.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 68             # integers only; 67 is bench_poincare_module's neighbor, 70 is bench_modules

import paths as _paths
import sys

import numpy as np

import benchclient as bc
from harness import check, note, run

import talbot_mirror as m

CODE = (_paths.REPO / "src" / "f_talbot" / "codebox_talbot.gen").read_text()
H, W = 144, 256
BLANK = np.zeros((H, W, 4), np.float32)        # a first input as large as the render (depth 0)
STAND_IN = np.zeros((4, 4, 4), np.float32)     # the bench's usual bang stand-in (4x4)
GRATING = ("slit", "phase", "cosine")
VIEW = ("carpet", "image")
LOOK = ("intensity", "phase", "amplitude")
PINNED = dict(grating=0.0, view_mode=0.0, look_mode=0.0, duty=0.5, soften=0.1, center_z=0.5, z_span=1.0, angle=0.0,
              gain=1.0, cycles=8.0, orders=64.0, center_clk=0.0, depth_amt=0.25, tilt=0.0, src_mode=0.0, bypass_gate=0.0,
              width=float(W), height=float(H))
CASES = {
    "defaults (Carpet, Slit, Soften 0.1)": {},
    "hard edges, zoomed, 128 orders": dict(soften=0.0, orders=128.0, cycles=4.0, z_span=0.1, center_z=0.3),
    "Phase step carpet": dict(grating=1.0, duty=0.4),
    "Cosine carpet": dict(grating=2.0),
    "Image, Slit, turned": dict(view_mode=1.0, angle=33.0, center_z=0.137),
    "Image, Phase step, Phase hue": dict(view_mode=1.0, grating=1.0, look_mode=1.0, angle=12.0, center_z=0.31),
    "Carpet, Amplitude, gained": dict(look_mode=2.0, gain=2.5, center_z=0.2),
    "Carpet, Phase hue": dict(look_mode=1.0, center_z=0.6, cycles=6.0),
    "Image, Cosine": dict(view_mode=1.0, grating=2.0, angle=75.0, cycles=5.0),
    "small Orders (3)": dict(orders=3.0),
    "non-integer Cycles": dict(cycles=5.5),
    "clock phase added to Center": dict(center_z=0.9, center_clk=0.3),
    "zoomed on 1/6": dict(z_span=0.05, center_z=1.0 / 6.0, cycles=4.0, orders=128.0),
}
# Tolerances, per mechanism (bench-test-authoring #7), guesses to be calibrated by the first run:
TOL_LOOK = 5e-4       # brightness is the mirror's float32 value to about 3e-5 at Soften 0.1; the GPU's trig adds a little
TOL_HARD = 3e-3       # hard edges at up to 128 orders: the float32 error against float64 is 1e-3 (T003)
TOL_HUE_MEAN = 5e-4   # Phase hue: hue wraps, so a few pixels may flip by a whole channel; the mean must not move
TOL_FLOW_MEAN = 2e-3  # the flow divides by brightness + |flux| + 1e-3: it amplifies float error where the pattern is dark
TOL_FLOW_MAX = 5e-2


def gpu(params, inputs=None, dim=(W, H)):
    p = {**PINNED, **params}
    outs, r = bc.run_pass(CODE, inputs or [BLANK], dim=dim, params=p, timeout_ms=30000, all_outputs=True)
    if r["status"] != "ok" or outs[0] is None:
        raise AssertionError(f"bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs


def mirror(params, w=W, h=H, depth=None):
    p = {**PINNED, **params}
    return m.render(w, h, grating=GRATING[int(p["grating"])], view=VIEW[int(p["view_mode"])], look=LOOK[int(p["look_mode"])],
                    duty=p["duty"], soften=p["soften"], center=p["center_z"], span=p["z_span"], angle=p["angle"],
                    gain=p["gain"], cycles=p["cycles"], orders=int(p["orders"]), center_clk=p["center_clk"],
                    depth=depth, depth_amt=p["depth_amt"], tilt=p["tilt"])


def worst(a, b):
    a = np.asarray(a, np.float64)
    if not np.isfinite(a).all():
        return float("inf")
    return float(np.abs(a - np.asarray(b, np.float64)).max())


def mean_abs(a, b):
    a = np.asarray(a, np.float64)
    if not np.isfinite(a).all():
        return float("inf")
    return float(np.abs(a - np.asarray(b, np.float64)).mean())


# ---------------------------------------------------------------- tests

def test_compiles_and_runs_all_three_outlets():
    outs = gpu({})
    for i, name in enumerate(("look", "flow", "brightness")):
        assert outs[i] is not None, f"outlet {i + 1} ({name}) is silent"
        check(f"{name} outlet finite", 0 if np.isfinite(outs[i]).all() else 1, 0)
        assert float(outs[i][..., :2].std()) > 1e-3, f"{name} outlet is flat"
        print(f"    ok   outlet {i + 1} ({name}): finite, std {float(outs[i][..., :2].std()):.3f}")


def test_outlets_match_mirror():
    for label, params in CASES.items():
        outs = gpu(params)
        r = mirror(params)
        hard = (params.get("soften", PINNED["soften"]) == 0.0) or params.get("orders", 64) > 64
        tol = TOL_HARD if hard else TOL_LOOK
        note(f"[{label}] cap", r["cap"])
        if params.get("look_mode", 0.0) == 1.0:
            check(f"[{label}] look RGB vs mirror (mean abs)", mean_abs(outs[0][..., :3], r["look"][..., :3]), TOL_HUE_MEAN)
            note(f"[{label}] look RGB, largest single-pixel difference", round(worst(outs[0][..., :3], r["look"][..., :3]), 4))
        else:
            check(f"[{label}] look RGB vs mirror", worst(outs[0][..., :3], r["look"][..., :3]), tol)
        check(f"[{label}] look alpha is 1", worst(outs[0][..., 3], 1.0), 0.0)
        check(f"[{label}] flow R, G vs mirror (mean abs)", mean_abs(outs[1][..., :2], r["flow"][..., :2]), TOL_FLOW_MEAN * (3 if hard else 1))
        check(f"[{label}] flow R, G vs mirror (max)", worst(outs[1][..., :2], r["flow"][..., :2]), TOL_FLOW_MAX)
        check(f"[{label}] flow B is 0.5, A is 1", max(worst(outs[1][..., 2], 0.5), worst(outs[1][..., 3], 1.0)), 1e-6)
        check(f"[{label}] brightness RGB vs mirror", worst(outs[2][..., :3], r["inten"][..., :3]), tol)
        check(f"[{label}] brightness alpha is 1", worst(outs[2][..., 3], 1.0), 0.0)


def test_orders_bound_is_honoured():
    """Plan D-1: the loop bound is a computed variable (the cap). Orders far above the cap change nothing; below it they do;
    Cosine uses one order whatever Orders says."""
    a, b = gpu(dict(orders=64.0)), gpu(dict(orders=8.0))     # Carpet, 256 x 144, Span 1: the cap is 8
    check("Orders 64 and Orders 8 are the same picture when the cap is 8 (all outlets)", max(worst(a[i], b[i]) for i in range(3)), 1e-6)
    c = gpu(dict(orders=3.0))
    check("Orders 3 differs from Orders 8 (the bound moves: look)", 0 if worst(c[0], b[0]) > 1e-2 else 1, 0)
    d, e = gpu(dict(grating=2.0, orders=64.0)), gpu(dict(grating=2.0, orders=1.0))
    check("Cosine: Orders 64 equals Orders 1", max(worst(d[i], e[i]) for i in range(3)), 1e-6)


def test_cosine_ignores_duty_and_soften():
    a, b = gpu(dict(grating=2.0, duty=0.2, soften=0.0)), gpu(dict(grating=2.0, duty=0.8, soften=0.07))
    check("Cosine: Duty and Soften change nothing (all outlets)", max(worst(a[i], b[i]) for i in range(3)), 1e-6)


def test_bypass_states_are_exact():
    """bypass_gate = 1 (never the native @bypass): look and brightness black with alpha 1, flow neutral."""
    outs = gpu(dict(bypass_gate=1.0))
    check("bypass: look is black, A = 1", worst(outs[0], np.array([0, 0, 0, 1.0])), 1e-6)
    check("bypass: flow is 0.5 / 0.5 / 0.5 / 1", worst(outs[1], np.array([0.5, 0.5, 0.5, 1.0])), 1e-6)
    check("bypass: brightness is black, A = 1", worst(outs[2], np.array([0, 0, 0, 1.0])), 1e-6)


def test_gain_zero_is_black_and_neutral():
    outs = gpu(dict(gain=0.0))
    check("gain 0: flow R, G exactly 0.5", worst(outs[1][..., :2], 0.5), 1e-6)
    check("gain 0: brightness black", worst(outs[2][..., :3], 0.0), 1e-6)


def test_center_wraps_and_the_clock_adds():
    """Binary fractions, so the sums are exact in float32 and the frames must agree to rounding. A black depth map moves
    nothing, so src_mode 1 with one must equal src_mode 0."""
    for label, a, b in (("Image: Center 1 vs Center 0", dict(view_mode=1.0, center_z=1.0), dict(view_mode=1.0, center_z=0.0)),
                        ("Image: Center 1.25 vs Center 0.25", dict(view_mode=1.0, center_z=1.25), dict(view_mode=1.0, center_z=0.25)),
                        ("Carpet: Center 0.25 + clock 0.5 vs Center 0.75", dict(center_z=0.25, center_clk=0.5), dict(center_z=0.75)),
                        ("Carpet: Center 0.75 + clock 0.5 vs Center 0.25 (the sum wraps)", dict(center_z=0.75, center_clk=0.5), dict(center_z=0.25)),
                        ("black depth map connected vs nothing connected", dict(src_mode=1.0, tilt=1.5), dict())):
        oa, ob = gpu(a), gpu(b)
        check(f"{label}: all three outlets identical", max(worst(oa[i], ob[i]) for i in range(3)), 1e-5)


def test_half_length_shift_and_tiling_on_the_gpu():
    """Image view, angle 0: Center 1/2 is Center 0 shifted half a period (256 / 8 / 2 = 16 px); the picture repeats every
    32 px across, Carpet and Image."""
    a = gpu(dict(view_mode=1.0, center_z=0.0))[2]
    h = gpu(dict(view_mode=1.0, center_z=0.5))[2]
    check("Image: Center 1/2 equals Center 0 shifted half a period", worst(h[:, 16:], np.roll(a, 16, axis=1)[:, 16:]), 1e-4)
    c = gpu({})[2]
    check("Carpet repeats every W / Cycles = 32 px across", worst(c[:, 32:], c[:, :-32]), 1e-4)


def depth_fixture():
    """A colored map at the render size (so sample() reads texel centres): a ramp in R, a block in G, a flat B."""
    d = np.zeros((H, W, 4), np.float32)
    d[..., 0] = np.linspace(0, 1, W, dtype=np.float32)[None, :]
    d[H // 4:H // 2, W // 4:W // 2, 1] = 1.0
    d[..., 2] = 0.5
    d[..., 3] = 1.0
    lum = np.float32(0.299) * d[..., 0] + np.float32(0.587) * d[..., 1] + np.float32(0.114) * d[..., 2]
    return d, lum


def test_depth_map_matches_mirror():
    d, lum = depth_fixture()
    for label, params in (("Image, depth and tilt", dict(view_mode=1.0, tilt=0.75, center_z=0.125)),
                          ("Carpet, depth and tilt", dict(tilt=-1.25, depth_amt=0.5))):
        p = dict(params, src_mode=1.0)
        outs, r = gpu(p, inputs=[d]), mirror(p, depth=lum)
        check(f"[{label}] look RGB vs mirror", worst(outs[0][..., :3], r["look"][..., :3]), TOL_HARD)
        check(f"[{label}] flow R, G vs mirror (mean abs)", mean_abs(outs[1][..., :2], r["flow"][..., :2]), TOL_FLOW_MEAN)
        check(f"[{label}] brightness RGB vs mirror", worst(outs[2][..., :3], r["inten"][..., :3]), TOL_HARD)


def test_first_input_is_not_read_while_unconnected():
    d, _ = depth_fixture()
    a, b = gpu(dict(tilt=1.0), inputs=[d]), gpu(dict(tilt=1.0), inputs=[STAND_IN])
    check("src_mode 0: a picture on the first input changes nothing", max(worst(a[i], b[i]) for i in range(3)), 1e-6)


def test_cost():
    """Constraint 7: 2 ms at 1080p, default settings, whole chain. Three rows: the defaults (the number that is checked),
    the zoomed carpet at the highest cap (103) and the Image view at 128 orders (the worst case). Upper bounds when the
    pass is hidden by the bench's own per-frame work (bench-test-authoring 9)."""
    rows = {
        "defaults, Carpet (cap 23)": ({}, True),
        "zoomed Carpet, Span 0.05, 4 cycles, 128 orders (cap 103)": (dict(z_span=0.05, cycles=4.0, orders=128.0), False),
        "Image, default Orders 64 (cap 64)": (dict(view_mode=1.0), False),
        "Image, 4 cycles, 128 orders (cap 128)": (dict(view_mode=1.0, cycles=4.0, orders=128.0), False),
        "defaults, Phase hue look": (dict(look_mode=1.0), False),
        "defaults, depth map connected": (dict(src_mode=1.0, tilt=0.5), True),
    }
    for label, (delta, gate) in rows.items():
        p = {**PINNED, "width": 1920.0, "height": 1080.0, **delta}
        r = bc.measure(CODE, [np.zeros((1080, 1920, 4), np.float32)], chain=8, params=p)
        check(f"{label}: status ok", 0 if r["status"] == "ok" else 1, 0)
        if r["status"] != "ok":
            continue
        ms = r["ms_per_pass"] if r["gpu_bound"] else r["ms_per_pass_upper_bound"]
        kind = "ms per pass" if r["gpu_bound"] else "ms per pass (upper bound)"
        note(f"{label}: 1080p {kind}", round(float(ms), 3))
        if gate:
            check("default settings at 1080p are at or under 2 ms (Constraint 7)", max(0.0, float(ms) - 2.0), 0.0)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
