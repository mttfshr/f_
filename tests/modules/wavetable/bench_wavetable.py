"""
bench_wavetable.py -- f_wavetable tier 2 (tasks.md T034, T042, T062, T070): the real codebox file
src/f_wavetable/codebox_wavetable.gen on the GPU through the codebox bench, diffed against the NumPy mirror
(wavetable_mirror.wavetable) plus the invariants a mirror sharing the code's conventions could not catch.

The codebox has six inlets (table A, table B, position mod, FM, PM, PWM) and the bench feeds at most four
(benchclient._prepare, bench.js MAX_INPUTS = 4). `variant()` therefore rewrites the codebox text per test: each optional
slot is aliased to a bench input or, for a modulation slot, replaced by the constant 0.0 (what an unconnected inlet reads).
Table A is always the first bench input. Everything else in the file is the shipped text.

Every job pins every Param (the bench keeps a Param's last value between jobs: bench-test-authoring #2).
Render 256 x 144 (width / height Params, as render_dim drives them in the module).

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh tests/modules/wavetable/bench_wavetable.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 66             # integers only; 60 is bench_caustic_codebox, 70 is bench_modules

import paths as _paths
import re
import sys

import numpy as np

import benchclient as bc
import gpu_sim as g
from harness import check, run

import wavetable_mirror as wm

F32 = np.float32
CODE = (_paths.REPO / "src" / "f_wavetable" / "codebox_wavetable.gen").read_text()
H, W = 144, 256
PINNED = dict(wt_mode=0.0, freq=6.0, fm=0.0, pm=0.0, pwm=0.0, phase=0.0, rotation=0.0, frame_pos=0.0, tbl_blend=0.0,
              harmonics=16.0, tbl_pol=0.0, table_w=128.0, table_h=4.0, time_clk=0.0, src_mode=1.0, b_on=0.0,
              bypass_gate=0.0, width=float(W), height=float(H))
# Tolerances, per mechanism (bench-test-authoring #7): the read is two linear mixes of float32 texels at exact texel
# centers (1e-5 expected); FM / PM scale the phase before fract, so a ramp's slope times the float32 phase error adds up
# to ~1e-4; the additive sum goes through GPU sin of arguments up to 2 pi * 64 (about 2e-4 at 64 harmonics).
TOL_READ = 2e-4
TOL_MOD = 1e-3
TOL_ADD = 1e-3


def table(rows, width=128, seed=1):
    """A float32 table (rows, width, 4): channel 0 is the value, A = 1; deterministic and non-periodic."""
    rng = np.random.default_rng(seed)
    t = np.zeros((rows, width, 4), F32)
    x = np.linspace(0, 1, width, endpoint=False)
    for r in range(rows):
        t[r, :, 0] = (0.5 + 0.3 * np.sin(2 * np.pi * (r + 1) * x) + 0.2 * rng.random(width)).astype(F32)
    t[..., 3] = 1.0
    return t


def field(kind):
    """A modulation texture at the render size, channel 0 (what the codebox reads with sample(..., norm).x)."""
    nx, ny, _, _ = g.grid(H, W)
    f = {"ramp": nx, "half": np.full((H, W), 0.5, F32), "ramp_y": ny}[kind].astype(F32)
    a = np.zeros((H, W, 4), F32)
    a[..., 0] = f
    a[..., 3] = 1.0
    return a, f


def variant(table_b=None, pos=None, fm=None, pm=None, pwm=None):
    """The shipped codebox with each optional slot bound to a bench input (given as the bench input number) or, for a
    modulation slot, to 0.0. Returns (code, inputs-order is the caller's: table A is input 1)."""
    slots = {"in3": pos, "in4": fm, "in5": pm, "in6": pwm}
    code = re.sub(r"\bin2\b", f"in{table_b}" if table_b else "in1", CODE)   # unused table B reads table A
    for slot, k in slots.items():
        code = code.replace(f"sample({slot}, norm).x", "0.0" if k is None else f"sample(in{k}, norm).x")
    return code


def gpu(params, inputs, **slots):
    p = {**PINNED, **params}
    outs, r = bc.run_pass(variant(**slots), inputs, dim=(W, H), params=p, timeout_ms=30000, all_outputs=True)
    if r["status"] != "ok" or outs[0] is None:
        raise AssertionError(f"bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs


def mirror(tab_a, params, tab_b=None, pos=None, fm=None, pm=None, pwm=None):
    p = {**PINNED, **params}
    z = np.zeros((H, W), F32)
    return wm.wavetable(H, W, tab_a, tab_b, z if pos is None else pos, z if fm is None else fm,
                        z if pm is None else pm, z if pwm is None else pwm,
                        freq=p["freq"], rotation=p["rotation"], position=p["frame_pos"], blend=p["tbl_blend"],
                        harmonics=int(p["harmonics"]), fm=p["fm"], pm=p["pm"], pwm=p["pwm"], phase=p["phase"],
                        time=p["time_clk"], mode="additive" if p["wt_mode"] > 0.5 else "wavetable",
                        table_pol="bipolar" if p["tbl_pol"] > 0.5 else "unipolar")


def worst(a, b):
    a = np.asarray(a, np.float64)
    if not np.isfinite(a).all():
        return float("inf")
    return float(np.abs(a - np.asarray(b, np.float64)).max())


# ---------------------------------------------------------------- tests

def test_compiles_and_both_outlets_are_complementary():
    """US7-1: outlet 2 is 1 - outlet 1 at every pixel; both finite, non-flat, alpha 1."""
    outs = gpu({}, [table(4)])
    for i in (0, 1):
        assert outs[i] is not None, f"outlet {i + 1} is silent"
        check(f"outlet {i + 1} finite", 0 if np.isfinite(outs[i]).all() else 1, 0)
        assert float(outs[i][..., 0].std()) > 1e-2, f"outlet {i + 1} is flat"
        check(f"outlet {i + 1} alpha is 1", worst(outs[i][..., 3], 1.0), 0.0)
    check("outlet 2 = 1 - outlet 1", worst(outs[0][..., :3] + outs[1][..., :3], 1.0), 1e-6)


def test_table_read_matches_mirror():
    """US1, US2: wrapped linear read, rotation, position scan, phase, time."""
    tab = table(4)
    for label, params in {
        "defaults": {},
        "freq 11, phase 0.3": dict(freq=11.0, phase=0.3),
        "rotation 37": dict(rotation=37.0),
        "rotation 90": dict(rotation=90.0, freq=5.0),
        "position 0.5": dict(frame_pos=0.5),
        "position 1": dict(frame_pos=1.0),
        "position 0.37, time 0.21": dict(frame_pos=0.37, time_clk=0.21),
        "position out of range clamps (1.7)": dict(frame_pos=1.7),
        "position out of range clamps (-0.4)": dict(frame_pos=-0.4),
    }.items():
        o = gpu(params, [tab])
        m = mirror(tab, params)
        check(f"[{label}] outlet 1 vs mirror", worst(o[0][..., :3], m[0][..., :3]), TOL_READ)
        check(f"[{label}] outlet 2 vs mirror", worst(o[1][..., :3], m[1][..., :3]), TOL_READ)


def test_table_sizes():
    """US5-3 and the table_w / table_h Params: other widths and heights read at their own normalized coordinates."""
    for rows, width in ((1, 128), (3, 64), (8, 200)):
        tab = table(rows, width, seed=rows)
        params = dict(table_w=float(width), table_h=float(rows), frame_pos=0.43)
        check(f"table {width} x {rows} vs mirror", worst(gpu(params, [tab])[0][..., :3], mirror(tab, params)[0][..., :3]), TOL_READ)


def test_modulation_matches_mirror():
    """US4: FM, PM and the PWM phase warp with constants and ramps; position modulation per pixel."""
    tab = table(4)
    ramp_a, ramp = field("ramp")
    half_a, half = field("half")
    cases = [
        ("FM constant 0.5, fm 1, freq 4 (6 stripes)", dict(fm=1.0, freq=4.0), [tab, half_a], dict(fm=2), dict(fm=half)),
        ("FM ramp", dict(fm=1.5, freq=5.0), [tab, ramp_a], dict(fm=2), dict(fm=ramp)),
        ("PM ramp", dict(pm=0.7), [tab, ramp_a], dict(pm=2), dict(pm=ramp)),
        ("PWM ramp, pwm 0.8", dict(pwm=0.8), [tab, ramp_a], dict(pwm=2), dict(pwm=ramp)),
        ("PWM ramp, pwm -0.8", dict(pwm=-0.8), [tab, ramp_a], dict(pwm=2), dict(pwm=ramp)),
        ("position ramp", dict(frame_pos=0.0), [tab, ramp_a], dict(pos=2), dict(pos=ramp)),
        ("position ramp + dial 0.3 (clamps)", dict(frame_pos=0.3), [tab, ramp_a], dict(pos=2), dict(pos=ramp)),
    ]
    for label, params, inputs, slots, mir in cases:
        o = gpu(params, inputs, **slots)
        m = mirror(tab, params, **mir)
        check(f"[{label}] vs mirror", worst(o[0][..., :3], m[0][..., :3]), TOL_MOD)


def test_blend():
    """US5: 0 is table A, 1 is table B, 0.5 the mean; b_on 0 means blend has no effect."""
    ta, tb = table(4, seed=1), table(4, seed=2)
    for blend in (0.0, 0.5, 1.0):
        params = dict(tbl_blend=blend, b_on=1.0, frame_pos=0.4)
        o = gpu(params, [ta, tb], table_b=2)
        check(f"blend {blend} vs mirror", worst(o[0][..., :3], mirror(ta, params, tab_b=tb)[0][..., :3]), TOL_READ)
    off = gpu(dict(tbl_blend=1.0, b_on=0.0, frame_pos=0.4), [ta, tb], table_b=2)
    base = gpu(dict(tbl_blend=0.0, b_on=0.0, frame_pos=0.4), [ta, tb], table_b=2)
    check("b_on 0: blend 1 equals blend 0 (no table B)", worst(off[0], base[0]), 0.0)


def test_additive():
    """US3: single harmonic is a sine at k times the fundamental; sum, cap and normalization against the mirror."""
    tab = np.zeros((1, 128, 4), F32)
    tab[..., 3] = 1.0
    tab[0, 2, 0] = 1.0                      # texel 2 = harmonic 3
    tab[0, 4, 0] = 0.5
    params = dict(wt_mode=1.0, table_h=1.0, harmonics=16.0)
    for h in (1, 3, 5, 16):
        p = {**params, "harmonics": float(h)}
        check(f"additive, harmonics {h}", worst(gpu(p, [tab])[0][..., :3], mirror(tab, p)[0][..., :3]), TOL_ADD)
    flat = table(1)
    for h in (16, 64):
        p = dict(wt_mode=1.0, table_h=1.0, harmonics=float(h))
        o = gpu(p, [flat])[0]
        check(f"additive, harmonics {h}: random row vs mirror", worst(o[..., :3], mirror(flat, p)[0][..., :3]), TOL_ADD)
        check(f"additive, harmonics {h}: in 0..1", 0 if (o[..., :3].min() >= 0 and o[..., :3].max() <= 1) else 1, 0)


def test_bipolar_table():
    """FR-008: -1..1 mapped to 0..1 for a patched table."""
    tab = (table(1) * F32(2.0) - F32(1.0)).astype(F32)
    tab[..., 3] = 1.0
    p = dict(tbl_pol=1.0, table_h=1.0)
    check("bipolar vs mirror", worst(gpu(p, [tab])[0][..., :3], mirror(tab, p)[0][..., :3]), TOL_READ)


def test_builtin_table_when_nothing_is_patched():
    """US6-1, US6-3: src_mode 0 draws the built-in frames (sine, triangle, saw, pulse), position 0 and 1 differ."""
    blank = np.zeros((4, 4, 4), F32)
    nx, ny, _, _ = g.grid(H, W)
    u = (nx * F32(W / H)).astype(F32)
    p = ((u * F32(6.0)) - np.floor(u * F32(6.0))).astype(F32)
    frames = [0.5 + 0.5 * np.sin(2 * np.pi * p.astype(np.float64)), 1 - 2 * np.abs(p - 0.5), p, (p < 0.5).astype(np.float64)]
    for pos, f in zip((0.0, 1.0 / 3.0, 2.0 / 3.0, 1.0), frames):
        o = gpu(dict(src_mode=0.0, frame_pos=pos), [blank])[0][..., 0]
        # the pulse edge and the seam are a texel of float32 phase wide: compare the interior
        tol_bad = float((np.abs(o - f) > 5e-3).mean())
        check(f"built-in frame at position {pos:.2f}: fraction of pixels off the closed form", tol_bad, 0.01)
    a = gpu(dict(src_mode=0.0, frame_pos=0.0), [blank])[0]
    b = gpu(dict(src_mode=0.0, frame_pos=1.0), [blank])[0]
    check("built-in frames at position 0 and 1 differ", 0 if worst(a, b) > 0.1 else 1, 0)


def test_bypass_is_black_and_white():
    """T015: outlet 1 black, outlet 2 white, alpha 1 (a generator has no source)."""
    o = gpu(dict(bypass_gate=1.0), [table(4)])
    check("bypass: outlet 1 is black, A = 1", worst(o[0], np.array([0, 0, 0, 1.0])), 1e-6)
    check("bypass: outlet 2 is white, A = 1", worst(o[1], np.array([1, 1, 1, 1.0])), 1e-6)


def test_safety_non_finite_and_huge_texels():
    """US8-2, FR-010: NaN, inf and huge texels leave the output finite and in 0..1 on the GPU."""
    tab = table(4)
    tab[1, 10, 0] = np.nan
    tab[2, 20, 0] = np.inf
    tab[3, 30, 0] = 1e30
    tab[0, 40, 0] = -1e30
    for pos in (0.0, 0.34, 0.67, 1.0):
        for mode in (0.0, 1.0):
            o = gpu(dict(frame_pos=pos, wt_mode=mode, freq=3.0), [tab])
            for i in (0, 1):
                ok = np.isfinite(o[i]).all() and o[i][..., :3].min() >= 0.0 and o[i][..., :3].max() <= 1.0
                check(f"position {pos:.2f}, mode {int(mode)}, outlet {i + 1}: finite and in 0..1", 0 if ok else 1, 0)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
