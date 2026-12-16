"""bench_pendulum_field.py -- f_pendulum_field Phase 0 (tasks.md T011): the codeboxes under src/f_pendulum_field/ on the
GPU through the codebox bench, against pf_mirror.py. Chaos limits the comparison (NF-002): a host-sequenced chain of
K = 100 steps is compared per texel (tolerance 1e-4, T008: float32 against float64 p99 5.5e-6 at 100 steps), a longer
chain only by statistics; everything else is a single stage with an exact or near-exact comparison.

Tolerances are starting values with their mechanism: single stage 5e-5 (GPU sin and cos, four evaluations, divisions),
seed and wrap 1e-5 (float32 coordinate arithmetic), encode 1e-4 (float32 `norm * grid_w`, as bench_gs).

Needs Max with tests/bench/bench.maxpat open and in the foreground. Matt's go, one named file, -q.
Run:  tests/bench.sh -q tests/modules/pendulum_field/bench_pendulum_field.py
"""
GROUP = "regression"
ORDER = 186

import paths as _paths
import sys

import numpy as np

import benchclient as bc
import pf_mirror as pf
from pf_mirror import F32, PI
from harness import check, note, run

SRC = _paths.REPO / "src" / "f_pendulum_field"
W, H = 48, 32                                    # a non-square grid
BANG = np.zeros((4, 4, 4), np.float32)           # stand-in for the `r draw` bang inlet
GRAY = np.full((4, 4, 4), 0.5, np.float32)       # the torque inlet at rest
ZERO = np.zeros((4, 4, 4), np.float32)           # an unconnected inlet (alpha 0)
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
GRID = {"grid_w": float(W), "grid_h": float(H)}
PINNED = {"step": {"idx": 0.0, "n_steps": 1.0, "coupling": 0.0, "sync": 0.0, "damp": 0.0, **GRID},
          "pass": {"reseed": 0.0, "spread": 1.0, "n_steps": 0.0, "push": 0.0, "src_torque": 0.0, "kick_gate": 0.0,
                   "kick_amt": 6.0, "kick_salt": 0.0, **GRID},
          "wrap": {},
          "flip": {"reseed": 0.0, "t_now": 0.0},
          "enc": {"look": 0.0, "gain": 1.0, "bypass_gate": 0.0, **GRID},
          "encs": {"bypass_gate": 0.0, **GRID}}


def gpu(stage, inputs, dim=None, **deltas):
    params = dict(PINNED[stage])
    params.update(deltas)
    code = (SRC / f"codebox_{stage}.gen").read_text()
    if stage == "pass":
        pad = [GRAY, ZERO]                                    # torque inlet at rest; angles-picture inlet unconnected (alpha 0 = none)
        inputs = [*inputs, *pad[len(inputs) - 2:]]
    out, r = bc.run_pass(code, inputs, dim=dim, params=params, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def tex(y):
    return np.stack(list(y), -1).astype(F32)


def untex(a):
    return tuple(a[..., i].astype(F32).copy() for i in range(4))


def mx(a, b):
    return float(np.max(np.abs(a - b)))


def moving(frames=8, w=W, h=H, spread=1.0):
    """A state with motion: the seed run forward in the mirror (float32)."""
    y, _, _ = pf.run_frames(pf.seed(w, h, spread), frames, 16)
    return y


def test_step_matches_mirror():
    y = moving()
    for k, sync in ((0.0, 0.0), (6.0, 0.0), (0.0, 3.0), (20.0, 4.0)):
        out = gpu("step", [tex(y)], coupling=k, sync=sync)
        want = tex(pf.step(y, pf.DT, k, sync=sync))
        check(f"one step, coupling {k:g}, sync {sync:g}: max error", mx(out, want), 5e-5)


def test_step_gating():
    y = moving()
    st = tex(y)
    check("n_steps 0 is the exact identity", mx(gpu("step", [st], idx=0.0, n_steps=0.0), st), 0.0)
    check("idx 3, n_steps 3 is the exact identity", mx(gpu("step", [st], idx=3.0, n_steps=3.0), st), 0.0)
    check("idx 2, n_steps 3 steps", mx(gpu("step", [st], idx=2.0, n_steps=3.0), tex(pf.step(y))), 5e-5)


def test_step_chain_K100_and_statistics():
    """Host-sequenced single steps. Per-texel comparison at K = 10, 50, 100; then statistics at 300 steps."""
    y = pf.seed(W, H, 1.0)
    g = tex(y)
    m = y
    marks = {10, 50, 100}
    for s in range(1, 301):
        g = gpu("step", [g])
        m = pf.rk4(m, F32(pf.DT))
        if s % 16 == 0:
            g = tex(pf.wrap_stage(untex(g)))             # the wr stage runs once per frame; checked on its own below
            m = pf.wrap_stage(m)
        if s in marks:
            d = mx(g, tex(m))
            note(f"step {s}: max GPU-vs-mirror error", f"{d:.2e}")
            if s == 100:
                check("K = 100 steps: max error", d, 1e-4)
    gy = untex(g)
    eg, em = pf.energy(*[a.astype(np.float64) for a in gy]), pf.energy(*[a.astype(np.float64) for a in m])
    note("after 300 steps: mean energy GPU, mirror", f"{eg.mean():.4f}, {em.mean():.4f}")
    note("after 300 steps: mean |omega| GPU, mirror, energy std GPU, mirror", f"{np.abs(gy[2]).mean():.4f}, {np.abs(m[2]).mean():.4f}, {eg.std():.4f}, {em.std():.4f}")
    check("statistics: mean energy", abs(eg.mean() - em.mean()), 1e-2)
    check("statistics: mean |omega|", abs(np.abs(gy[2]).mean() - np.abs(m[2]).mean()), 2e-2)
    check("statistics: spread of energy", abs(eg.std() - em.std()), 5e-2)


def test_pass_stage():
    for spread in (1.0, 0.37):
        dead = np.zeros((H, W, 4), np.float32)
        out = gpu("pass", [BANG, dead], dim=(W, H), spread=spread)
        check(f"all-zero heals to the seed, spread {spread}", mx(out, tex(pf.seed(W, H, spread))), 1e-5)
    st = tex(moving())
    check("a live state is held", mx(gpu("pass", [BANG, st], dim=(W, H)), st), 0.0)
    check("reseed gives the seed", mx(gpu("pass", [BANG, st], dim=(W, H), reseed=1.0, spread=0.6), tex(pf.seed(W, H, 0.6))), 1e-5)
    a = gpu("pass", [BANG, st], dim=(W, H), reseed=1.0)
    b = gpu("pass", [BANG, st], dim=(W, H), reseed=1.0)
    check("two reseeds are identical", mx(a, b), 0.0)
    bad = st.copy()
    bad[5, 6, 2] = np.nan
    out = gpu("pass", [BANG, bad], dim=(W, H))
    check("a non-finite texel is reseeded", mx(out[5, 6], tex(pf.seed(W, H, 1.0))[5, 6]), 1e-5)
    check("its neighbor is held", mx(out[5, 7], st[5, 7]), 0.0)


def test_step_damp():
    y = moving()
    for d in (0.5, 5.0):
        out = gpu("step", [tex(y)], damp=d)
        check(f"one step, damp {d:g}: max error", mx(out, tex(pf.step(y, pf.DT, damp=d))), 5e-5)
    out = gpu("step", [tex(y)], coupling=6.0, sync=3.0, damp=2.0)
    check("coupling, sync and damp together: max error", mx(out, tex(pf.step(y, pf.DT, 6.0, sync=3.0, damp=2.0))), 5e-5)


def test_pass_torque_and_kick():
    y = moving()
    st = tex(y)
    r = np.random.default_rng(5)
    tx = r.uniform(0, 1, (H, W, 4)).astype(np.float32)          # same size as the grid: the bilinear sample at texel centers is exact
    q = pf.torque_from_texture((tx[..., 0], tx[..., 1]), 3.0)
    want = tex(pf.torque_stage(y, q[0], q[1], 5))
    check("torque: push 3, 5 steps, picture connected", mx(gpu("pass", [BANG, st, tx], dim=(W, H), src_torque=1.0, push=3.0, n_steps=5.0), want), 1e-4)
    for name, kw in (("no picture connected (src_torque 0)", dict(src_torque=0.0, push=3.0, n_steps=5.0)),
                     ("push 0", dict(src_torque=1.0, push=0.0, n_steps=5.0)),
                     ("n_steps 0", dict(src_torque=1.0, push=3.0, n_steps=0.0))):
        check(f"torque off: {name} holds the state exactly", mx(gpu("pass", [BANG, st, tx], dim=(W, H), **kw), st), 0.0)
    check("mid-gray picture is no torque", mx(gpu("pass", [BANG, st, np.full((H, W, 4), 0.5, np.float32)], dim=(W, H), src_torque=1.0, push=9.0, n_steps=16.0), st), 1e-6)
    for salt in (0.0, 3.0, 4.0):
        out = gpu("pass", [BANG, st], dim=(W, H), kick_gate=1.0, kick_amt=6.0, kick_salt=salt)
        want = tex(pf.kick_stage(y, 6.0, int(salt)))
        d = mx(out, want)
        note(f"kick salt {salt:g}: max error, texels changed", f"{d:.2e}, {int((np.abs(out - st).max(-1) > 0).sum())}")
        check(f"kick, salt {salt:g}, matches the mirror", d, 1e-4)
    check("kick_gate 0 holds the state exactly", mx(gpu("pass", [BANG, st], dim=(W, H), kick_gate=0.0, kick_salt=3.0), st), 0.0)
    check("reseed beats the kick", mx(gpu("pass", [BANG, st], dim=(W, H), reseed=1.0, kick_gate=1.0), tex(pf.seed(W, H, 1.0))), 1e-5)


def test_wrap_stage():
    r = np.random.default_rng(3)
    y = tuple(r.uniform(-40, 40, (H, W)).astype(F32) for _ in range(4))
    out = gpu("wrap", [tex(y)])
    check("wrap against the mirror", mx(out, tex(pf.wrap_stage(y))), 1e-5)
    check("range (-pi, pi]", float(max(-out[..., :2].min() - PI, out[..., :2].max() - PI, 0.0)), 1e-5)
    check("omega unchanged", mx(out[..., 2:], tex(y)[..., 2:]), 0.0)


def test_flip_stage():
    r = np.random.default_rng(4)
    y = tuple(r.uniform(-4, 4, (H, W)).astype(F32) for _ in range(4))
    aux = np.zeros((H, W, 4), np.float32)
    out = gpu("flip", [tex(y), aux], t_now=1.5)
    want = pf.flip_stage(y, aux[..., 0], 1.5)
    check("first flip stores t_now", mx(out[..., 0], want), 1e-6)
    out2 = gpu("flip", [tex(y), out], t_now=2.5)
    check("a stored flip time is kept", mx(out2[..., 0], out[..., 0]), 0.0)
    check("reseed clears", float(np.abs(gpu("flip", [tex(y), out], t_now=2.5, reseed=1.0)[..., 0]).max()), 0.0)


def test_look_encode():
    y = moving(12)
    aux = np.zeros((H, W), F32)
    aux[::3, ::2] = 1.0 + np.arange(H)[::3, None] * 0.7
    st = tex(y)
    ax = np.stack([aux, np.zeros_like(aux), np.zeros_like(aux), np.ones_like(aux)], -1)
    for view in (0, 1, 2):
        for ow, oh in ((W, H), (171, 97), (320, 180)):
            out = gpu("enc", [BANG, st, ax], dim=(ow, oh), look=float(view), gain=1.3)
            check(f"view {view} at {ow}x{oh}: max error", mx(out, pf.look_encode(y, aux, view, 1.3, oh, ow)), 1e-4)
    off = gpu("enc", [BANG, st, ax], dim=(171, 97), bypass_gate=1.0)
    check("bypass: black, A = 1", float(np.abs(off[..., :3]).max() + np.abs(off[..., 3] - 1).max()), 0.0)


def test_pass_angles_picture():
    """Phase 5 (US4, tasks T062): the picture sets the opening at reseed and heal only; unconnected is the gradient."""
    st = tex(moving())
    r = np.random.default_rng(9)
    pic = r.uniform(0, 1, (H, W, 4)).astype(np.float32)          # grid-sized: the bilinear sample at texel centers is exact
    pic[..., 3] = 1.0
    want = tex(pf.seed_from_picture(pic, 0.7))
    d = mx(gpu("pass", [BANG, st, GRAY, pic], dim=(W, H), reseed=1.0, spread=0.7), want)
    check("reseed with a picture connected follows the picture", d, 1e-3)
    zero = np.zeros((H, W, 4), np.float32)
    check("nothing connected (an all-zero picture): the gradient seed", mx(gpu("pass", [BANG, st, GRAY, zero], dim=(W, H), reseed=1.0, spread=0.7), tex(pf.seed(W, H, 0.7))), 1e-5)
    check("a connected picture changes nothing in a running state", mx(gpu("pass", [BANG, st, GRAY, pic], dim=(W, H)), st), 0.0)
    dead = np.zeros((H, W, 4), np.float32)
    check("an all-zero state heals from the picture", mx(gpu("pass", [BANG, dead, GRAY, pic], dim=(W, H), spread=0.7), want), 1e-3)
    a = gpu("pass", [BANG, st, GRAY, pic], dim=(W, H), reseed=1.0)
    b = gpu("pass", [BANG, st, GRAY, pic], dim=(W, H), reseed=1.0)
    check("two reseeds from one picture are identical", mx(a, b), 0.0)


def test_state_encode():
    """Phase 6 (US5, tasks T072): the state outlet's stage against the mirror, at three sizes, and its bypass."""
    y = moving(12)
    st = tex(y)
    for ow, oh in ((W, H), (171, 97), (320, 180)):
        out = gpu("encs", [BANG, st], dim=(ow, oh))
        check(f"state encode at {ow}x{oh}: max error", mx(out, pf.state_encode(y, oh, ow)), 1e-4)
    off = gpu("encs", [BANG, st], dim=(171, 97), bypass_gate=1.0)
    check("bypass: the neutral 0.5 on every channel", float(np.abs(off - 0.5).max()), 1e-6)


if __name__ == "__main__":
    sys.exit(run(globals()))
