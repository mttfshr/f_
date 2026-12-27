"""Tier 2 for hatch's Lines style (T106): each new codebox against tf_hatch_lines_mirror.py on the GPU.

  blur_h, blur_v   Soften
  along, across    one step of the loop from a mirror state; then 40 frames closed on the GPU
  stage_e3         Strokes ignores the line inputs; Lines equals the mirror's `draw`
  cost             the loop stages, measured at 3840 x 2160 and divided by 16 for the 960 x 540 grid (inferred scale)

Sizes are non-square (97 x 64 and 128 x 96). Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/tf_hatch/bench_tf_hatch_lines.py
"""
GROUP = "regression"
ORDER = 160

import paths as _paths  # noqa: F401
import sys

import numpy as np

import benchclient as bc
import gpu_sim as g
import tf_hatch_lines_mirror as L
from harness import check, note, run

REPO = _paths.REPO
SRC = REPO / "src" / "f_tf_hatch"
F32 = np.float32
H, W = 64, 97
SP = 10.0                       # spacing in texels of the test grid
GAP = SP / H                    # the same as a fraction of the grid height (the Param)


def code(name):
    return (SRC / f"codebox_{name}.gen").read_text()


def ok(label, cond):
    check(label, 0 if cond else 1, 0)


def gpu(name, inputs, params, size=(H, W), all_outputs=False):
    out, r = bc.run_pass(code(name), inputs, dim=(size[1], size[0]), params=params, all_outputs=all_outputs)
    if out is None:
        raise RuntimeError(f"{name}: {r}")
    return out


def close(label, got, ref, tol):
    d = np.abs(got - ref)
    note(f"{label}: max, 99.9 percentile", (float(d.max()), float(np.quantile(d, 0.999))))
    check(label, float(np.quantile(d, 0.999)), tol)


def tensor(h=H, w=W, seed=None, along_deg=None):
    y, x = np.mgrid[0:h, 0:w].astype(F32) + F32(0.5)
    if along_deg is None:
        def ang(cx, cy, k):
            return k * 0.5 * np.arctan2(y - cy * h, x - cx * w)
        a = ang(.3, .45, 1) + ang(.7, .45, 1) + ang(.5, .8, -1) + 0.3
    else:
        a = np.full((h, w), np.deg2rad(along_deg) + np.pi / 2)
    c, s = np.cos(a), np.sin(a)
    return np.stack([c * c, c * s * 0.5 + 0.5, s * s, np.ones_like(c)], -1).astype(F32)


def along_params(restart=0.0, gap=GAP, size=(H, W)):
    return {"line_gap": gap, "inject": 0.02, "restart": restart, "grid_w": float(size[1]), "grid_h": float(size[0])}


def across_params(gap=GAP, size=(H, W), bite=4.0):
    return {"line_gap": gap, "bite": bite, "grid_w": float(size[1]), "grid_h": float(size[0])}


def test_blur():
    tex = tensor()
    soft = 12.0 / H
    h_gpu = gpu("lines_blur_h", [tex], {"soften": soft, "grid_w": float(W), "grid_h": float(H)})
    h_ref = L.blur(tex, 12.0, False, (H, W))
    close("blur_h", h_gpu, h_ref, 1e-3)
    close("blur_v", gpu("lines_blur_v", [h_ref], {"soften": soft}), L.blur(h_ref, 12.0, True, (H, W)), 1e-3)


def test_one_step_of_the_loop():
    state, aux, _ = L.run(tensor(), 10, spacing=SP)
    ref = L.along(aux, state, L.uneven_steps(SP))
    close("along", gpu("lines_along", [aux, state], along_params())[..., 0], ref[..., 0], 2e-3)
    close("across", gpu("lines_across", [ref, aux], across_params())[..., 0], L.across(ref, aux, SP)[..., 0], 4e-3)
    noise = L.along(aux, state, L.uneven_steps(SP), restart=1.0)
    # restart puts out the hash itself: it ends in fract, so compare round the circle; float32 rounding differs by <1e-2.
    d = np.abs(gpu("lines_along", [aux, state], along_params(1.0))[..., 0] - noise[..., 0])
    d = np.minimum(d, 1.0 - d)
    note("along, restart: max, 99.9 percentile (circular)", (float(d.max()), float(np.quantile(d, 0.999))))
    check("along, restart", float(np.quantile(d, 0.999)), 1e-2)


def test_unset_axis():
    aux = np.zeros((H, W, 4), F32)
    state = np.random.default_rng(2).random((H, W, 4)).astype(F32)
    ref = L.along(aux, state, L.uneven_steps(SP))
    close("along on an unset axis", gpu("lines_along", [aux, state], along_params())[..., 0], ref[..., 0], 2e-3)


def test_loop_closed_on_the_gpu():
    h, w, sp = 96, 128, 10.0
    for name, tex in (("defects", tensor(h, w)), ("vertical", tensor(h, w, along_deg=90))):
        ref, aux, _ = L.run(tex, 40, spacing=sp)
        state = np.zeros((h, w, 4), F32)
        for _ in range(40):
            smear = gpu("lines_along", [aux, state], along_params(gap=sp / h, size=(h, w)), size=(h, w))
            state = gpu("lines_across", [smear, aux], across_params(gap=sp / h, size=(h, w)), size=(h, w))
        sd, sd_ref = float(state[..., 0].std()), float(ref[..., 0].std())
        note(f"{name}: std after 40 frames, GPU / mirror", (round(sd, 3), round(sd_ref, 3)))
        ok(f"{name}: full-contrast lines, as the mirror", sd > 0.35 and abs(sd - sd_ref) < 0.05)
        if name == "vertical":
            s = state[8:-8, 8:-8, 0]
            r = float(np.sqrt(np.mean((s[1:-1] - 0.5 * (s[2:] + s[:-2])) ** 2)))
            note("vertical: ripple along the lines", round(r, 4))
            ok("vertical: no zigzag", r < 0.05)


def _draw_inputs():
    state, aux, _ = L.run(tensor(), 20, spacing=SP)
    rng = np.random.default_rng(3)
    aux2 = np.zeros((H, W, 4), F32)
    aux2[..., 0] = rng.random((H, W))
    aux2[..., 1] = rng.random((H, W))
    aux2[..., 3] = 1.0
    pic = rng.random((H, W, 4)).astype(F32)
    return aux2, state, aux, pic


def test_draw_strokes_ignores_the_line_inputs():
    aux2, state, aux, pic = _draw_inputs()
    for line, contrast in ((0.0, 0.5), (0.7, 0.8)):
        p = {"contrast": contrast, "line_hard": line, "bypass_gate": 0.0, "lines_on": 0.0, "tone": 1.0, "src_stroke": 1.0}
        out = gpu("stage_e3", [aux2, state, aux, pic], p, all_outputs=True)
        ref = gpu("stage_e3", [aux2, aux2, aux2, aux2], dict(p, tone=0.0, src_stroke=0.0), all_outputs=True)
        for k in (0, 1):
            close(f"strokes outlet {k}", out[k], ref[k], 0.0)


def test_draw_lines_from_a_half_size_state():
    """In the module the state is 960 x 540 and the frame is larger: the read must blend, not block."""
    aux2, state, aux, _pic = _draw_inputs()
    big = (H * 2, W * 2)
    up = np.repeat(np.repeat(aux2, 2, 0), 2, 1)
    p = {"contrast": 0.5, "line_hard": 0.0, "bypass_gate": 0.0, "lines_on": 1.0, "tone": 0.0, "src_stroke": 0.0}
    out = gpu("stage_e3", [up, state, aux, up], p, size=big, all_outputs=True)[0][..., 0]
    u, v = L._uv(*big)
    ref = np.clip((g.sample(state, u, v, oob="clamp")[..., 0] - 0.5) * 1.3 + 0.5, 0, 1) * g.nearest(aux, u, v)[..., 3]
    close("half-size state", out, ref, 4e-3)


def test_draw_lines():
    aux2, state, aux, pic = _draw_inputs()
    for line, contrast, tone, src, byp in ((0.0, 0.5, 0.0, 0.0, 0.0), (1.0, 0.8, 1.0, 1.0, 0.0), (0.5, 0.2, 1.0, 0.0, 0.0),
                                           (0.0, 0.5, 0.0, 0.0, 1.0)):
        p = {"contrast": contrast, "line_hard": line, "bypass_gate": byp, "lines_on": 1.0, "tone": tone, "src_stroke": src}
        out = gpu("stage_e3", [aux2, state, aux, pic], p, all_outputs=True)
        ref = L.draw(state, aux, line, contrast, pic if src else None, tone, byp)
        for k in (0, 1):
            close(f"lines line={line} tone={tone} src={src} bypass={byp} outlet {k}", out[k][..., 0], ref[k], 2e-3)


def test_cost():
    rng = np.random.default_rng(0)
    tex = [rng.random((540, 960, 4)).astype(F32) for _ in range(2)]
    gap = 12.0 / 540.0
    total = 0.0
    for name, n_in, params in (("lines_blur_h", 1, {"soften": gap, "grid_w": 960.0, "grid_h": 540.0}),
                               ("lines_blur_v", 1, {"soften": gap}),
                               ("stage_e1", 1, {"angle_offset": 0.0, "structure_floor": 0.1}),
                               ("lines_along", 2, along_params(gap=gap, size=(540, 960))),
                               ("lines_across", 2, across_params(gap=gap, size=(540, 960)))):
        r = bc.measure(code(name), tex[:n_in], dim=(3840, 2160), chain=8, params=params)
        ms = r.get("ms_per_pass", r.get("ms_per_pass_upper_bound"))
        if ms is None:
            raise RuntimeError(f"{name}: no timing: {r}")
        total += ms / 16.0
        note(f"{name}: ms at 960x540 ({'measured' if 'ms_per_pass' in r else 'upper bound'})", round(ms / 16.0, 3))
    note("five loop stages, ms", round(total, 3))
    ok("loop stages within 2 ms", total <= 2.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
