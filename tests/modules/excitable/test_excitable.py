"""
test_excitable.py -- f_excitable's math, offline: rest, stability, the stimulus, the three mover regimes, rest after
motion, the three life modes (tasks T001, T002). NumPy mirror only; nothing is measured in Max.
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

from excitable_mirror import (F, SUBSTEPS, UE, disc_frames, frame, kick, look_encode, new_state, noise_kicks, pass_stage,
                              recovery_encode, rest, seed, seed_spiral, grid_cells, step, stim, stim_stage)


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
    below, above = np.full_like(cur, 0.1), np.full_like(cur, 0.6)
    check("Trigger: a rise across floor kicks gain x luma", float(np.abs(stim(below, above, mode=2, gain=2.0, floor=0.3) - 1.2).max()), 1e-6)
    check("Trigger: a steady bright area kicks nothing", float(np.abs(stim(above, above, mode=2, floor=0.3)).max()), 0)
    check("Trigger: a fall kicks nothing", float(np.abs(stim(above, below, mode=2, floor=0.3)).max()), 0)
    check("Trigger: the first frame kicks nothing", float(np.abs(stim(None, above, mode=2, floor=0.3)).max()), 0)
    o1 = stim_stage(None, above, mode=2, floor=0.3)
    o2 = stim_stage(o1, above, mode=2, floor=0.3)
    check("Trigger (stage): nothing on the first frame, nothing while it stays bright", float(np.abs(o1[..., 1]).max() + np.abs(o2[..., 1]).max()), 0)
    o3 = stim_stage(stim_stage(None, below, mode=2, floor=0.3), above, mode=2, gain=2.0, floor=0.3)
    check("Trigger (stage): a rise kicks gain x luma", float(np.abs(o3[..., 1] - 1.2).max()), 1e-6)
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
    check("Seeded: the spirals are still alive after 1200 frames (excited over 20%)", bad(frac > 0.2), 0)
    check("Seeded: and still moving (mean change per frame over 0.001)", bad(float(np.mean(ex)) > 1e-3), 0)


def test_seed_patterns():
    """The seed fills the whole frame, each pattern differs, and every pattern survives."""
    rows, cols = 90, 160
    u0, _ = rest()
    for pat, cores in ((0, 1), (0, 3), (1, 1), (2, 1)):
        s = seed_spiral(rows, cols, pattern=pat, cores=cores)
        quad = [float((s[a:b, c:d, 0] > u0 + 0.5).mean()) for a, b, c, d in
                ((0, rows // 2, 0, cols // 2), (0, rows // 2, cols // 2, cols), (rows // 2, rows, 0, cols // 2), (rows // 2, rows, cols // 2, cols))]
        check(f"seed pattern {pat} cores {cores}: every quarter of the frame has wave in it (least share over 5%)", bad(min(quad) > 0.05), 0)
        for n in range(250):
            s = frame(s, None, None, {}, n)
        frac = float((s[..., 0] > 0).mean())
        if pat == 0:
            check(f"seed pattern {pat} cores {cores}: still excited after 250 frames (over 5%)", bad(frac > 0.05), 0)
        else:   # rings and plane waves have no core: they travel, meet across the periodic edge and annihilate
            note(f"seed pattern {pat}: excited fraction after 250 frames", round(frac, 3))
    check("seed: opposite cores turn opposite ways (mirror symmetry of 2 cores)", bad(float(np.abs(seed_spiral(rows, cols, cores=2)[:, :80, 0] - seed_spiral(rows, cols, cores=2)[:, 80:, 0][:, ::-1]).max()) > 0.5), 0)


def test_curl_grid():
    """Curl sets the grid size; the spirals keep their size in texels, so a finer grid curls tighter on screen at the same speed."""
    cells = [grid_cells(c / 20) for c in range(21)]
    check("curl: cells grow with curl", bad(all(a <= b for a, b in zip(cells, cells[1:])) and cells[0] < cells[-1]), 0)
    check("curl: 320 cells at 0, 800 at 1, 640 at the default 0.75", float(abs(cells[0] - 320) + abs(cells[-1] - 800) + abs(grid_cells(0.75) - 640)), 0)
    check("curl: every size is a multiple of 16", float(sum(c % 16 for c in cells)), 0)
    for w in (grid_cells(0.0),):        # the coarse end: do spirals keep going on a 320 x 180 grid?
        h = int(w * 9 / 16 + 0.5)
        s = seed_spiral(h, w)
        for n in range(200):
            s = frame(s, None, None, {}, n)
        check(f"curl 0 ({w} x {h}): still excited after 200 frames (over 5%)", bad(float((s[..., 0] > 0).mean()) > 0.05), 0)
        u = s[h // 2, :, 0]
        note("wave fronts per 100 texels along the middle row (about 2 from the earlier runs)", round(int(((u[:-1] <= 0) & (u[1:] > 0)).sum()) / w * 100, 2))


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


def test_stim_stage():
    cur = np.zeros((6, 8), F)
    cur[2, 3] = 0.5
    o1 = stim_stage(None, cur)
    check("stim stage, first frame: no kick", float(np.abs(o1[..., 1]).max()), 0)
    check("stim stage: R carries the luma, B the valid flag", float(abs(o1[2, 3, 0] - 0.5) + abs(o1[0, 0, 2] - 1)), 1e-7)
    o2 = stim_stage(o1, np.zeros((6, 8), F))
    check("stim stage, second frame: the change kicks 3 x 0.5", abs(o2[2, 3, 1] - 1.5), 1e-6)
    o3 = stim_stage(o2, np.zeros((6, 8), F))
    check("stim stage, still picture: no kick", float(np.abs(o3[..., 1]).max()), 0)
    lv = stim_stage(None, cur, mode=1)
    check("stim stage, Level: kicks on the first frame", abs(lv[2, 3, 1] - 1.5), 1e-6)
    check("stim stage agrees with stim() on a frame pair", float(np.abs(o2[..., 1] - stim(cur, np.zeros((6, 8), F))).max()), 1e-6)


def test_pass_stage():
    z = np.zeros((20, 24, 4), F)
    check("pass: a fresh (zero) texture takes the seed", float(np.abs(pass_stage(None, z) - seed(20, 24)).max()), 0)
    check("pass: seed_mode 0 seeds rest", float(np.abs(pass_stage(None, z, seed_mode=0) - new_state(20, 24)).max()), 0)
    s = np.random.default_rng(3).random((20, 24, 2)).astype(F) + F(0.1)
    check("pass: a live state with no kick holds", float(np.abs(pass_stage(s, z) - s).max()), 0)
    check("pass: reseed takes the seed", float(np.abs(pass_stage(s, z, reseed=1) - seed(20, 24)).max()), 0)
    st = z.copy()
    st[3, 4, 1] = 0.5
    out = pass_stage(new_state(20, 24), st)
    check("pass: the kick adds to u only where it lands", float(abs(out[3, 4, 0] - (rest()[0] + 0.5)) + np.abs(np.delete(out[..., 0].ravel(), 3 * 24 + 4) - rest()[0]).max()), 1e-6)
    bad_in = s.copy()
    bad_in[0, 0, 0] = np.nan
    zp = pass_stage(bad_in, z)[0, 0]
    check("pass: a non-finite u is zapped to 0 (v kept; only a texel exactly (0, 0) reseeds)", float(abs(zp[0]) + abs(zp[1] - bad_in[0, 0, 1])), 0)
    nz = pass_stage(new_state(20, 24), z, noise=0.2, frame_n=9, reset_num=2)
    check("pass: Noise matches noise_kicks", float(np.abs((nz[..., 0] >= UE - 1e-6) ^ noise_kicks(20, 24, 9, 2, 0.2)).max()), 0)


def test_encoders():
    s = new_state(6, 8)
    look = look_encode(s, 40, 30, look=0)
    u, v = rest()
    check("look: a flat field is flat gray (u + 1.2) / 3", float(np.abs(look[..., 0] - (u + 1.2) / 3).max()), 1e-6)
    check("look: alpha 1, bypass black", float(abs(look[..., 3].min() - 1) + look_encode(s, 40, 30, bypass=1)[..., :3].max() + look_encode(s, 40, 30, bypass=1, look=0)[..., :3].max()), 0)
    check("recovery: flat gray (v + 1) / 2", float(np.abs(recovery_encode(s, 40, 30)[..., 0] - (v + 1) / 2).max()), 1e-6)
    s[..., 0] = 1.8
    s[0, 0, 0] = -2.5
    ex = look_encode(s, 16, 12, look=0)
    check("look: wraps at the edge (the corner texel bleeds to the opposite corner)", bad(ex[-1, -1, 0] < ex[6, 8, 0]), 0)


def test_phase_look():
    """The phase palette: rest is black, a front and a tail differ in hue, the hue control turns the palette."""
    s = new_state(6, 8)
    check("phase: rest is black", float(look_encode(s, 16, 12)[..., :3].max()), 1e-5)
    u, v = rest()
    front, tail = s.copy(), s.copy()
    front[..., 0], front[..., 1] = 1.8, v          # excited, not yet recovered: the plateau
    tail[..., 0], tail[..., 1] = u, 0.9            # back at the u of rest, v still high: the refractory tail
    a, b = look_encode(front, 8, 6)[3, 4, :3], look_encode(tail, 8, 6)[3, 4, :3]
    check("phase: front and tail are both lit", bad(a.max() >= 0.2 and b.max() >= 0.2), 0)
    check("phase: front and tail differ in color", bad(np.abs(a / a.max() - b / b.max()).max() >= 0.15), 0)
    r0, r1 = look_encode(front, 8, 6, hue=0.0)[3, 4, :3], look_encode(front, 8, 6, hue=120.0)[3, 4, :3]
    check("phase: hue 120 degrees rotates the channels (r1[k] = r0[k+1])", float(np.abs(r1 - np.roll(r0, -1)).max()), 1e-4)
    check("phase: look 0 is the gray of before", float(np.abs(look_encode(front, 8, 6, look=0)[..., 0] - np.clip((1.8 + 1.2) / 3, 0, 1)).max()), 1e-6)


if __name__ == "__main__":
    sys.exit(run(globals()))
