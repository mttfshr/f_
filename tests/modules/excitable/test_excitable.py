"""
test_excitable.py -- f_excitable's math, offline: rest, stability, the stimulus, the three mover regimes, rest after
motion, the three life modes (tasks T001, T002). NumPy mirror only; nothing is measured in Max.
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

from excitable_mirror import (F, SUBSTEPS, UE, disc_frames, frame, kick, new_state, noise_kicks, rest, seed_spiral,
                              step, stim)


def bad(cond):
    """check() passes when value <= tol: a condition that must hold becomes 0 when it does."""
    return 0.0 if cond else 1.0


def mover(speed, frames, rows=96, cols=512, radius=8):
    ys, xs = np.mgrid[0:rows, 0:cols]
    fr = [(((xs - (12 + speed * t)) ** 2 + (ys - rows / 2) ** 2) <= radius ** 2).astype(F) for t in range(frames)]
    s, prev = new_state(rows, cols), None
    for t in range(frames):
        s = frame(s, prev, fr[t], {}, t)
        prev = fr[t]
    u = (s[..., 0] > 0)[:, :400]                   # columns past 400 are waves that wrapped round
    cx, cy = 12 + speed * (frames - 1), rows // 2
    xs_ex = np.where(u[cy - 3: cy + 4].any(0))[0]
    return u, cx, cy, int(xs_ex.max() - cx), int(cx - xs_ex.min())


def test_rest():
    s = new_state(32, 40)
    t = s.copy()
    for _ in range(200):
        t = step(t)
    check("rest is a fixed point of the step (200 substeps)", float(np.abs(t - s).max()), 1e-5)
    u, v = rest()
    note("rest state (u, v)", (round(u, 4), round(v, 4)))
    check("rest is stable: a small bump decays", float(
        (lambda x: np.abs(x[..., 0] - u).max())(
            (lambda b: [b := step(b) for _ in range(400)][-1])(
                np.where(np.arange(40)[None, :, None] == 20, s + F(0.1), s)))), 1e-3)


def test_stability_and_clamp():
    rng = np.random.default_rng(1)
    s = new_state(48, 64)
    for n in range(300):
        cur = rng.random((48, 64)).astype(F)
        s = frame(s, rng.random((48, 64)).astype(F), cur, {"gain": 3.0, "noise": 0.01, "reset": 0}, n)
    check("finite after 300 frames of heavy random stimulus and noise at rate 1", float(not np.isfinite(s).all()), 0)
    check("u stays under the excited ceiling", float(s[..., 0].max() > UE + 1e-6), 0)


def test_stimulus():
    prev = np.zeros((8, 8), F)
    cur = prev.copy()
    cur[2, 3] = 0.5
    cur[4, 4] = 0.01                                    # under the floor
    k = stim(prev, cur)
    check("Difference: a change of 0.5 kicks 3 x 0.5 = 1.5", abs(k[2, 3] - 1.5), 1e-6)
    check("Difference: a change under the floor is ignored", float(k[4, 4]), 0)
    check("Difference: a still picture kicks nothing", float(np.abs(stim(cur, cur)).max()), 0)
    check("Difference: the first frame (no previous) kicks nothing", float(np.abs(stim(None, cur)).max()), 0)
    check("Difference is symmetric (darkening kicks too)", float(abs(stim(cur, prev)[2, 3] - 1.5)), 1e-6)
    check("Level: the texture's luma is the kick", abs(stim(None, cur, mode=1)[2, 3] - 1.5), 1e-6)
    s = new_state(8, 8)
    check("a kick is capped at the excited level", float(kick(s, np.full((8, 8), F(99)))[..., 0].max() > UE), 0)


def test_mover_regimes():
    u, cx, cy, lead, tail = mover(0.5, 60)
    note("0.5 texels per frame: lead, tail", (lead, tail))
    check("slow mover: rings outrun it (lead over 40 texels; measured 69)", bad(lead > 40), 0)
    u, cx, cy, lead, tail = mover(2, 60)
    note("2 texels per frame: lead, tail, rows excited 50 behind", (lead, tail, int(u[:, int(cx - 50)].sum())))
    check("mover at the front speed: the wave hugs it (lead 15 or less; measured 9)", bad(lead <= 15), 0)
    check("mover at the front speed: short tail (under 15; measured 8)", bad(tail < 15), 0)
    check("mover at the front speed: nothing 50 texels behind", float(u[:, int(cx - 50)].sum()), 0)
    u, cx, cy, lead, tail = mover(6, 40)
    wide = int(u[:, int(cx - 50)].sum())
    note("6 texels per frame: lead, tail, rows excited 50 behind", (lead, tail, wide))
    check("fast mover: the wave cannot get ahead (lead 15 or less; measured 9)", bad(lead <= 15), 0)
    check("fast mover: a long wake (tail over 25; measured 36)", bad(tail > 25), 0)
    check("fast mover: the wake is wide 50 texels behind (over 15 rows; measured 26): a V, not a thread", bad(wide > 15), 0)


def test_reactive_rests():
    rows, cols = 96, 160
    fr = disc_frames(rows, cols, 2.0, 40)
    s, prev = new_state(rows, cols), None
    for t in range(40):
        s = frame(s, prev, fr[t], {}, t)
        prev = fr[t]
    check("the mover left waves behind", bad(float((s[..., 0] > 0).mean()) > 0.01), 0)
    for t in range(40, 700):
        s = frame(s, prev, prev, {}, t)                  # the picture stops moving
    ex = float((s[..., 0] > 0).mean())
    u, _ = rest()
    check("a still picture: the field is back at rest (no excited cell)", ex, 0)
    check("a still picture: u back within 0.01 of rest", float(np.abs(s[..., 0] - u).max()), 1e-2)


def test_seeded_persists():
    s = seed_spiral(128, 128)
    ex = []
    for n in range(1200):
        prev = s
        s = frame(s, None, None, {}, n)
        if n >= 1100:
            ex.append(float(np.abs(s[..., 0] - prev[..., 0]).mean()))
    frac = float((s[..., 0] > 0).mean())
    note("excited fraction at frame 1200, mean change per frame over the last 100", (round(frac, 3), round(float(np.mean(ex)), 4)))
    check("Seeded: the spiral pair is still alive after 1200 frames (excited over 20%; measured 34%)", bad(frac > 0.2), 0)
    check("Seeded: and still moving (mean change per frame over 0.001)", bad(float(np.mean(ex)) > 1e-3), 0)


def test_noise_life():
    s = new_state(96, 160)
    for n in range(300):
        s = frame(s, None, None, {"noise": 0.0}, n)
    check("Noise at 0 and nothing else: the field stays at rest", float((s[..., 0] > 0).mean()), 0)
    ex = []
    s = new_state(96, 160)
    for n in range(900):
        s = frame(s, None, None, {"noise": 0.002, "reset": 0}, n)
        if n >= 500:
            ex.append(float((s[..., 0] > 0).mean()))
    note("Noise 0.002 per block per frame: excited fraction, last 400 frames, mean and min", (round(float(np.mean(ex)), 3), round(float(np.min(ex)), 3)))
    check("Noise at 0.002 keeps it going (mean over 5%; measured about 25%)", bad(float(np.mean(ex)) > 0.05), 0)


def test_noise_hash():
    m = np.mean([noise_kicks(128, 128, n, 0, 0.01).mean() for n in range(200)])
    check("Noise kick rate matches the dial (0.01, within 10%)", abs(m - 0.01) / 0.01, 0.1)
    a, b = noise_kicks(64, 64, 5, 0, 0.1), noise_kicks(64, 64, 6, 0, 0.1)
    check("different frames draw different cells", bad(bool((a != b).any())), 0)
    c = noise_kicks(64, 64, 5, 1, 0.1)
    check("a new reset count draws different cells", bad(bool((a != c).any())), 0)
    blk = noise_kicks(64, 64, 5, 0, 0.1)[:4, :4]
    check("a kick covers a whole 4 x 4 block", float(blk.min() != blk.max()), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
