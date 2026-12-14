"""
bench_gs.py -- f_gs Phase 1 (tasks.md T014): the step, pass and encode codeboxes under src/f_gs/ on the GPU
through the codebox bench, against gs_mirror.py. The 20-substep chain is host-sequenced (one job per substep).

Written 2026-12-14 (Claude); first run the same day. Tolerances are starting values: 1e-6 for one substep and 1e-4
for 20 (the stepper spike measured 6e-8 and 1.8e-7), 1e-5 for the encode.

The pass stage's patch positions come from a hash the mirror does not reproduce, so its seed and drop rows are
checked by their values and areas.

Needs Max with tests/bench/bench.maxpat open. Matt's go, one named test, -q.
Run:  tests/bench.sh -q tests/modules/gs/bench_gs.py
"""
GROUP = "regression"
ORDER = 185

import paths as _paths
import sys

import numpy as np

import benchclient as bc
import gs_mirror as gs
from gs_mirror import F32
from harness import check, note, run

SRC = _paths.REPO / "src" / "f_gs"
N = 256
BANG = np.zeros((4, 4, 4), np.float32)          # stand-in for the `r draw` bang inlet
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
GRID = {"grid_w": float(N), "grid_h": float(N)}
PINNED = {"step": {"regime": 0.0, "cell_h": 3.0, "step_rate": 2.0, "src_map": 0.0, "mix_pct": 100.0, **GRID},
          "pass": {"reseed": 0.0, "salt": 0.0, "drop_gate": 0.0, "drop_salt": 0.0, **GRID},
          "enc": {"gain": 2.4, "bypass_gate": 0.0, **GRID},
          "encg": {"bypass_gate": 0.0, **GRID}}


def gpu(stage, inputs, dim=None, **deltas):
    params = dict(PINNED[stage])
    params.update(deltas)
    if stage == "step" and len(inputs) == 1:
        inputs = [inputs[0], np.zeros_like(inputs[0])]          # no map: a black second input, as vs_black
    code = (SRC / f"codebox_{stage}.gen").read_text()
    out, r = bc.run_pass(code, inputs, dim=dim, params=params, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def mx(a, b):
    return float(np.max(np.abs(a - b)))


def grown(steps=300, w=N, h=N):
    """A state with real structure: the seed field run forward in the mirror."""
    s = gs.seed_field(h, w, gs.positions(gs.N_SEED, [w, h], 1), 1)
    for _ in range(steps):
        s = gs.step_stage(s)
    return s


def test_step_matches_mirror():
    st = grown()
    for regime, h, rate in ((0, 3.0, 2.0), (1, 2.0, 2.0), (2, 4.0, 2.0), (3, 2.5, 0.5), (0, 3.5, 1.0), (4, 3.0, 1.0), (1.5, 1.0, 1.0), (3.3, 1.5, 0.8), (2.0, 6.0, 1.0)):
        out = gpu("step", [st], regime=regime, cell_h=h, step_rate=rate)
        want = gs.step_stage(st, regime=regime, h=h, rate=rate)
        check(f"regime {regime}, h {h}, rate {rate}: max error", mx(out[..., :2], want[..., :2]), 1e-6)
        check("B = 0 and A = 1", float(max(np.abs(out[..., 2]).max(), np.abs(out[..., 3] - 1).max())), 0.0)
    check("rate 0 holds the state", mx(gpu("step", [st], step_rate=0.0)[..., :2], st[..., :2]), 0.0)


def test_step_map():
    st = grown()
    m = np.zeros((N, N, 4), np.float32)
    m[:, N // 2:, 0], m[:, N // 2:, 1] = 0.5, 0.25          # feed 0.05, kill 0.055; left half black
    m[:8, :, 0], m[:8, :, 1] = np.nan, np.inf               # not finite: counts as black
    out = gpu("step", [st, m], regime=1.0, src_map=1.0)
    check("two-value map: max error", mx(out[..., :2], gs.step_stage(st, regime=1, map_tex=m)[..., :2]), 1e-6)
    menu = gs.step_stage(st, regime=1)
    check("black half equals the menu", mx(out[:, :N // 2, :2], menu[:, :N // 2, :2]), 1e-6)
    for pct in (0.0, 37.0):
        half = gpu("step", [st, m], regime=1.0, src_map=1.0, mix_pct=pct)
        check(f"mix {pct:g}: max error", mx(half[..., :2], gs.step_stage(st, regime=1, map_tex=m, mix=pct)[..., :2]), 1e-6)
    off = gpu("step", [st, m], regime=1.0, src_map=0.0)
    check("src_map 0 ignores the map", mx(off[..., :2], menu[..., :2]), 1e-6)


def test_step_contains_out_of_range_values():
    st = grown(50)
    st[10:20, 10:20, 0] = 9.0
    st[30:40, 30:40, 1] = -3.0
    out = gpu("step", [st])
    check("u, v inside [0, 4]", float(max(-out[..., :2].min(), out[..., :2].max() - 4.0, 0.0)), 0.0)
    check("max error", mx(out[..., :2], gs.step_stage(st)[..., :2]), 1e-5)


def test_twenty_substeps():
    out = want = grown()
    for _ in range(20):
        out = gpu("step", [out])
        want = gs.step_stage(want)
    check("after 20 substeps: max error", mx(out[..., :2], want[..., :2]), 1e-4)


def _check_seed_field(name, out):
    u, v = out[..., 0], out[..., 1]
    inside = u > 0.25
    check(f"{name}: background is exactly (0, 1)", float(np.abs(u[~inside]).max() + np.abs(v[~inside] - 1).max()), 0.0)
    check(f"{name}: patch u in [0.5, 0.51]", float(max(0.5 - u[inside].min(), u[inside].max() - 0.51, 0.0)), 1e-6)
    check(f"{name}: patch v = 0.25", float(np.abs(v[inside] - 0.25).max()), 0.0)
    note(f"{name}: patch texels (20 squares = 2000 without overlap)", int(inside.sum()))
    check(f"{name}: patch area in 1000..2000", float(not 1000 <= inside.sum() <= 2000), 0.0)


def test_pass_stage():
    dead = np.zeros((N, N, 4), np.float32)
    a = gpu("pass", [BANG, dead], dim=(N, N))
    _check_seed_field("heal", a)
    st = grown(50)
    # not 0: the GPU flushes denormals (u far from a patch is about 1e-38) to 0 (observed 1.2e-38, 2026-12-14)
    check("state held", mx(gpu("pass", [BANG, st], dim=(N, N))[..., :2], st[..., :2]), 1e-30)
    _check_seed_field("reseed", gpu("pass", [BANG, st], dim=(N, N), reseed=1.0))
    b = gpu("pass", [BANG, dead], dim=(N, N), salt=1.0)
    check("a new salt moves the patches", float(mx(a[..., 0], b[..., 0]) < 0.4), 0.0)

    bad = st.copy()
    bad[5, 6, 0], bad[5, 6, 1] = np.nan, 0.0
    out = gpu("pass", [BANG, bad], dim=(N, N))
    check("a non-finite texel is healed", float(not np.isfinite(out[5, 6]).all() or out[5, 6, 1] == 0.0), 0.0)

    masks = []
    for salt in (1.0, 2.0):
        out = gpu("pass", [BANG, st], dim=(N, N), drop_gate=1.0, drop_salt=salt)
        changed = (np.abs(out[..., :2] - st[..., :2]).max(axis=-1) > 1e-30)      # above the denormal flush
        note(f"drop salt {salt:g}: changed texels (4 squares = 400)", int(changed.sum()))
        check("drop changes 1 to 400 texels", float(not 0 < changed.sum() <= 400), 0.0)
        check("dropped texels are (0.5, 0.25)", mx(out[changed][:, :2], np.array([0.5, 0.25], F32)), 0.0)
        masks.append(changed)
    check("a new drop salt moves the patches", float((masks[0] == masks[1]).all()), 0.0)


def test_look_encode():
    st = grown()
    for w, h in ((N, N), (640, 360), (71, 45)):
        out = gpu("enc", [BANG, st], dim=(w, h))
        check(f"{w}x{h}: max error", mx(out, gs.look_encode(st, h, w)), 1e-5)
    off = gpu("enc", [BANG, st], dim=(N, N), bypass_gate=1.0)
    check("bypass: black, A = 1", float(np.abs(off[..., :3]).max() + np.abs(off[..., 3] - 1).max()), 0.0)


def test_non_square_grid():
    """The 16:9 grid the module uses: step, seed, drop and encode take their size from grid_w and grid_h."""
    w, h = gs.grid_size(1920, 1080)
    size = {"grid_w": float(w), "grid_h": float(h)}
    st = out = grown(100, w, h)
    check("one substep: max error", mx(gpu("step", [st], **size)[..., :2], gs.step_stage(st)[..., :2]), 1e-6)
    want = st
    for _ in range(20):
        out = gpu("step", [out], **size)
        want = gs.step_stage(want)
    check("20 substeps: max error", mx(out[..., :2], want[..., :2]), 1e-4)

    seed = gpu("pass", [BANG, np.zeros((h, w, 4), np.float32)], dim=(w, h), **size)
    inside = seed[..., 0] > 0.25
    cells = round(w / 57.24) * round(h / 57.24)
    note(f"{w}x{h}: seed texels against {cells} patches of 100", int(inside.sum()))
    check("one whole 10x10 patch per cell", float(abs(int(inside.sum()) - 100 * cells)), 0.0)
    check("background is exactly (0, 1)", float(np.abs(seed[~inside][:, 0]).max() + np.abs(seed[~inside][:, 1] - 1).max()), 0.0)
    drop = gpu("pass", [BANG, st], dim=(w, h), drop_gate=1.0, drop_salt=3.0, **size)
    changed = np.abs(drop[..., :2] - st[..., :2]).max(axis=-1) > 1e-30
    check("drop changes 1 to 400 texels", float(not 0 < changed.sum() <= 400), 0.0)
    for ow, oh in ((1920, 1080), (w, h)):
        got = gpu("enc", [BANG, st], dim=(ow, oh), **size)
        # float32 `norm * grid_w` carries an error proportional to the grid width, so the bilinear weights do too:
        # 2.05e-5 at 640 wide (2026-12-14), against 5.7e-6 at 256. 1e-4 is about 1/40 of an 8-bit step.
        check(f"encode at {ow}x{oh}: max error", mx(got, gs.look_encode(st, oh, ow)), 1e-4)


def test_gradient_encode():
    st = grown()
    for w, h in ((N, N), (640, 480), (171, 97)):
        check(f"{w}x{h}: max error", mx(gpu("encg", [BANG, st], dim=(w, h)), gs.grad_encode(st, h, w)), 1e-4)
    flat = gs.state_tex(np.full((N, N), 0.3, np.float32), np.ones((N, N), np.float32))
    got = gpu("encg", [BANG, flat], dim=(171, 97))
    check("flat field is exactly (0.5, 0.5, 0.5, 1)", float(np.abs(got - np.float32([0.5, 0.5, 0.5, 1])).max()), 0.0)
    off = gpu("encg", [BANG, st], dim=(N, N), bypass_gate=1.0)
    check("bypass is the zero vector", float(np.abs(off - np.float32([0.5, 0.5, 0.5, 1])).max()), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
