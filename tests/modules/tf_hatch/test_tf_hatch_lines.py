"""
test_tf_hatch_lines.py -- Tier 1 for hatch's Lines style (.specify/stable/f_tf_hatch/spec_lines.md, T103 and T104),
on the NumPy mirror tf_hatch_lines_mirror.py. Synthetic tensor fields with a known axis.

Run:  tests/run.sh -q tests/modules/tf_hatch/test_tf_hatch_lines.py
"""
import sys

import numpy as np

import gpu_sim as g
import tf_hatch_lines_mirror as L
from harness import check, note, run

F32 = np.float32
H, W = 96, 128


def ok(label, cond):
    check(label, 0 if cond else 1, 0)


def grid(h=H, w=W):
    y, x = np.mgrid[0:h, 0:w].astype(F32)
    return x + F32(0.5), y + F32(0.5)


def tensor(along_deg, h=H, w=W):
    """Outlet-0 tensor whose along-line axis is `along_deg` (scalar or (h, w)), coherent, trace 1."""
    a = np.deg2rad(np.broadcast_to(np.asarray(along_deg, np.float64), (h, w))) + np.pi / 2
    c, s = np.cos(a), np.sin(a)
    return np.stack([c * c, c * s * 0.5 + 0.5, s * s, np.ones_like(c)], -1).astype(F32)


def defects():
    x, y = grid()

    def ang(cx, cy, k):
        return k * 0.5 * np.arctan2(y - cy * H, x - cx * W)

    return tensor(np.rad2deg(ang(.3, .45, 1) + ang(.7, .45, 1) + ang(.5, .8, -1)) + 20)


def ripple(state, aux, m=8):
    """RMS of the state minus its mean one texel either way ALONG the line."""
    h, w = state.shape[:2]
    x, y = grid(h, w)
    u, v = x / w, y / h
    a = g.nearest(aux, u, v)
    du, dv = a[..., 0] / w, a[..., 1] / h
    near = 0.5 * (g.sample(state, u + du, v + dv, oob="clamp")[..., 0] + g.sample(state, u - du, v - dv, oob="clamp")[..., 0])
    return float(np.sqrt(np.mean((state[..., 0] - near)[m:-m, m:-m] ** 2)))


def wavelength(profile):
    """Dominant period of a 1-D profile, in texels."""
    p = profile - profile.mean()
    spec = np.abs(np.fft.rfft(p, 4096))
    spec[:8] = 0
    return 4096.0 / int(spec.argmax())


def test_lines_follow_the_axis():
    for deg in (0, 30, 90, 135):
        state, aux, _ = L.run(tensor(deg), 30, spacing=10)
        s = state[..., 0]
        gy, gx = np.gradient(s)
        a = np.deg2rad(deg)
        al = float(np.abs(gx * np.cos(a) + gy * np.sin(a))[8:-8, 8:-8].mean())
        ac = float(np.abs(-gx * np.sin(a) + gy * np.cos(a))[8:-8, 8:-8].mean())
        note(f"{deg} deg: change across / along", round(ac / max(al, 1e-6), 1))
        ok(f"{deg} deg: lines run along the axis", ac > 4 * al)


def test_spacing_is_the_line_period():
    for sp in (8, 12, 20):
        state, _, _ = L.run(tensor(0), 40, spacing=sp)
        got = wavelength(state[:, W // 2, 0])
        note(f"spacing {sp}: period", round(got, 2))
        ok(f"spacing {sp}: period within 20 percent", abs(got - sp) < 0.2 * sp)


def test_defects_have_no_seam():
    state, aux, _ = L.run(defects(), 40, spacing=10)
    r, sd = ripple(state, aux), float(state[..., 0].std())
    note("defect field: ripple, std", (round(r, 3), round(sd, 2)))
    ok("lines are full contrast", sd > 0.35)
    ok("lines are smooth along themselves", r < 0.08)


def test_no_zigzag_on_vertical_lines():
    for sp in (10, 20):
        state, aux, _ = L.run(tensor(90), 40, spacing=sp)
        even, aux2, _ = L.run(tensor(90), 40, spacing=sp, step_px=sp / 5.0)
        note(f"spacing {sp}: ripple, uneven / even steps", (round(ripple(state, aux), 3), round(ripple(even, aux2), 3)))
        ok(f"spacing {sp}: no zigzag", ripple(state, aux) < 0.05)
        if sp == 10:
            ok("equal whole-texel steps do zigzag (the reason for uneven ones)", ripple(even, aux2) > 0.2)


def test_grows_from_zero_and_settles():
    _, _, kept = L.run(defects(), 60, spacing=10, keep=(1, 5, 15, 30, 59, 60))
    stds = {i: round(float(v.std()), 3) for i, v in kept.items()}
    change = float(np.abs(kept[60] - kept[59]).mean())
    note("std by frame", stds)
    note("mean change, frame 59 to 60", round(change, 5))
    ok("first frame is nearly flat", kept[1].std() < 0.05)
    ok("visible lines by frame 30", kept[30].std() > 0.3)
    # On a field with defects the lines never come fully to rest: they creep. No pixel should flicker.
    ok("on a defect field the creep is smooth (no pixel jumps)", float((np.abs(kept[60] - kept[59]) > 0.25).mean()) < 0.01)


def test_holds_still_on_an_even_field():
    _, _, kept = L.run(tensor(30), 240, spacing=10, keep=(239, 240))
    change = float(np.abs(kept[240] - kept[239]).mean())
    note("mean change, frame 239 to 240", round(change, 5))
    ok("lines come to rest", change < 0.004)


def test_holds_still_on_curved_lines():
    """Concentric circles: with straight march steps the lines crept inward forever (change 0.04 to 0.07 per frame)."""
    x, y = grid()
    t = tensor(np.rad2deg(np.arctan2(y - H / 2, x - W / 2)) + 90)
    _, _, kept = L.run(t, 240, spacing=10, keep=(239, 240))
    change = float(np.abs(kept[240] - kept[239]).mean())
    note("circles: mean change, frame 239 to 240", round(change, 5))
    ok("curved lines come to rest", change < 0.006)


def test_soften():
    state, _, _ = L.run(defects(), 30, spacing=10, soften=12.0)
    ok("a softened field still draws", np.isfinite(state).all() and state[..., 0].std() > 0.3)


def test_restart_regrows():
    state, aux, _ = L.run(tensor(30), 30, spacing=10)
    noise = L.along(aux, state, L.uneven_steps(10), restart=1.0)
    ok("restart gives noise", float(np.abs(noise[..., 0] - state[..., 0]).mean()) > 0.2)
    again, _, _ = L.run(tensor(30), 30, spacing=10, state=noise)
    ok("and the lines come back", again[..., 0].std() > 0.35)


def test_control_ends():
    for sp in (4, 30):
        for bite in (4.0, 10.0):
            for inject in (0.005, 0.3):
                state, aux, _ = L.run(defects(), 60, spacing=sp, bite=bite, inject=inject)
                sd = float(state[..., 0].std())
                note(f"spacing {sp} bite {bite} inject {inject}: std", round(sd, 3))
                ok(f"spacing {sp} bite {bite} inject {inject}: finite and drawing", np.isfinite(state).all() and sd > 0.2)


def test_where_the_dials_must_stop():
    """Low Bite or zero noise never grows lines, and wider spacing needs more Bite: the dial ranges (spec_lines.md,
    L6) stay inside these."""
    for bite in (1.0, 2.0, 2.5, 3.0):
        state, _, _ = L.run(defects(), 60, spacing=10, bite=bite)
        note(f"bite {bite}: std after 60 frames", round(float(state[..., 0].std()), 3))
    wide, _, _ = L.run(defects(), 60, spacing=40, bite=4.0)
    ok("spacing 40 at Bite 4 does not grow (why Spacing stops at 30)", wide[..., 0].std() < 0.1)
    dead, _, _ = L.run(defects(), 30, spacing=10, inject=0.0)
    ok("no noise from a zero state stays flat", dead[..., 0].std() < 0.01)


def test_shapes_and_empty_inputs():
    for h, w in ((64, 160), (160, 64)):
        state, aux, _ = L.run(tensor(45, h, w), 30, spacing=10)
        ok(f"{w}x{h}: finite and drawing", np.isfinite(state).all() and state[..., 0].std() > 0.35)
    for name, t in (("zero tensor", np.dstack([np.zeros((H, W)), np.full((H, W), .5), np.zeros((H, W)), np.ones((H, W))]).astype(F32)),
                    ("unconnected (all zeros)", np.zeros((H, W, 4), F32))):
        state, aux, _ = L.run(t, 10, spacing=10)
        out, soft = L.draw(state, aux)
        ok(f"{name}: finite", np.isfinite(state).all() and np.isfinite(out).all())
        ok(f"{name}: black", float(out.max()) == 0.0 and float(soft.max()) == 0.0)


def test_draw_controls():
    state, aux, _ = L.run(tensor(0), 30, spacing=12)
    soft, field = L.draw(state, aux, line=0.0)
    hard, field_h = L.draw(state, aux, line=1.0)
    mid = lambda a: float(((a > 0.1) & (a < 0.9)).mean())
    ok("Line 1 has fewer mid grays than Line 0", mid(hard) < mid(soft))
    ok("outlet 1 ignores Line", np.array_equal(field, field_h))
    for bright in (0.1, 0.9):
        pic = np.full((H, W, 4), bright, F32)
        o, _ = L.draw(state, aux, line=1.0, picture=pic, tone=1.0)
        note(f"tone 1, picture {bright}: mean ink", round(float(o.mean()), 3))
    dark = L.draw(state, aux, line=1.0, picture=np.full((H, W, 4), 0.1, F32), tone=1.0)[0].mean()
    light = L.draw(state, aux, line=1.0, picture=np.full((H, W, 4), 0.9, F32), tone=1.0)[0].mean()
    ok("bright picture draws thicker lines", light > dark + 0.15)
    off, off1 = L.draw(state, aux, bypass=1.0)
    ok("bypass is black on both", float(off.max()) == 0.0 and float(off1.max()) == 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
