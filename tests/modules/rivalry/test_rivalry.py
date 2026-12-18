"""
test_rivalry.py -- f_rivalry's math, offline: the three behaviors of the regime dial, coupling, input strength,
stability and the mix (tasks T001, T002).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

from rivalry_mirror import DEFAULT, mix, new_state, step, step_stage, view

F = np.float32
N = 48


def stats(steps=2500, burn=800, n=N, **kw):
    """Decisive flips per cell per 1000 steps, clustering of flips over 50-step windows (observed minus chance share
    of flipped cells with a flipped neighbor), patch autocorrelation, mean A weight."""
    s = new_state(n, n)
    st = np.zeros((n, n))
    win = np.zeros((n, n))
    flips, ac_sum, k, wins, cl = 0.0, 0.0, 0, 0.0, []
    for t in range(1, steps + 1):
        s = step(s, t, **kw)
        d = s[..., 0] - s[..., 1]
        new = np.where(d > 0.15, 1, np.where(d < -0.15, -1, st))
        f = (new != st) & (st != 0) & (new != 0)
        win += f
        if t > burn:
            flips += float(f.mean())
            z = (new > 0) * 1.0
            z = z - z.mean()
            ac_sum += float((z * np.roll(z, 1, 1)).mean() / max((z * z).mean(), 1e-9))
            k += 1
            wins += float((d > 0).mean())
            if t % 50 == 0:
                w = win > 0
                if w.any() and not w.all():
                    nb = np.roll(w, 1, 0) | np.roll(w, -1, 0) | np.roll(w, 1, 1) | np.roll(w, -1, 1)
                    p = w.mean()
                    cl.append(float((nb & w).sum() / w.sum()) - (1 - (1 - p) ** 4))
        if t % 50 == 0:
            win[:] = 0
        st = new
    return flips / (steps - burn) * 1000, (float(np.mean(cl)) if cl else 0.0), ac_sum / max(k, 1), wins / max(k, 1)


def test_regime_dial():
    r = {v: stats(rivalry=v) for v in (0.0, 1 / 12, 1 / 3, 0.5, 5 / 6)}
    for v, (f, sp, ac, w) in r.items():
        note(f"rivalry {v:.2f}: flips per 1000 steps / clustering / autocorrelation", (round(f, 1), round(sp, 2), round(ac, 2)))
    check("dial at 0: a steady blend, no flips", r[0.0][0], 0.5)
    check("dial at 1/12: still no flips (below the threshold)", r[1 / 12][0], 0.5)
    check("middle: patches alternate (at least 2 flips per cell per 1000 steps)", float(r[1 / 3][0] < 2), 0)
    check("dial at 5/6: stuck, no flips", r[5 / 6][0], 0.5)
    check("alternation is the highest of the five", float(max(v[0] for v in r.values()) in (r[1 / 3][0], r[0.5][0])), 1)


def test_blend_end_is_a_blend():
    s = new_state(N, N)
    for t in range(1, 1501):
        s = step(s, t, rivalry=0.0)
    d = np.abs(s[..., 0] - s[..., 1])
    check("at 0 neither picture wins: mean |A - B| (blend)", float(d.mean()), 0.1)
    check("weights stay near half", abs(float(mix(s).mean()) - 0.5), 0.05)


def test_coupling():
    f0, sp0, ac0, _ = stats(coupling=0.0)
    f1, sp1, ac1, _ = stats(coupling=0.67)
    note("coupling 0 then 0.67: clustering, autocorrelation", (round(sp0, 2), round(ac0, 2), round(sp1, 2), round(ac1, 2)))
    check("coupling 0: speckle (neighbor autocorrelation near 0)", abs(ac0), 0.1)
    check("coupling high: patches (autocorrelation above 0.8)", float(ac1 < 0.8), 0)
    check("coupling 0: flips are not clustered (observed minus chance below 0.05)", float(sp0 > 0.05), 0)
    check("coupling high: flips cluster, edges travel (above 0.15)", float(sp1 < 0.15), 0)


def test_stronger_input_wins():
    s = new_state(N, N)
    ia = np.full((N, N), 1.0, F)
    ib = np.full((N, N), 0.7, F)   # input sensitivity 0.25 (SENS)
    wins, n = 0.0, 0
    for t in range(1, 2501):
        s = step(s, t, ia=ia, ib=ib)
        if t > 800:
            wins += float(((s[..., 0] - s[..., 1]) > 0).mean())
            n += 1
    note("share of cells where A (input 1.0) leads B (0.7)", round(wins / n, 3))
    check("the stronger input wins more often (share above 0.55)", float(wins / n < 0.55), 0)
    check("the weaker one still wins sometimes (share below 0.9)", float(wins / n > 0.9), 0)


def test_balance():
    wa = stats(balance=0.5)[3]
    wb = stats(balance=-0.5)[3]
    note("A lead share at balance +0.5 and -0.5", (round(wa, 2), round(wb, 2)))
    check("balance pushes toward A and toward B (both still alternate)", float(wa > 0.6 and wb < 0.4 and 0 < wa < 1), 1)


def test_adaptation_needed_to_flip():
    check("adaptation 0: no alternation", stats(adapt=0.0)[0], 0.5)


def test_noise_floor_unfreezes_symmetry():
    s = np.zeros((N, N, 4), F)
    s[..., 0] = 0.1
    s[..., 1] = 0.1                    # exactly symmetric start
    for t in range(1, 1501):
        s = step(s, t, noise=0.0)
    check("a symmetric start breaks (above 0.05)", float(np.abs(s[..., 0] - s[..., 1]).mean() < 0.05), 0)


def test_bounded_and_stable():
    s = new_state(N, N)
    last = None
    for t in range(1, 2001):
        s = step(s, t, rivalry=1.0, adapt=1.0, coupling=1.0, noise=1.0)
        if t == 1999:
            last = s.copy()
    check("state finite", float(np.isfinite(s).sum() != s.size), 0)
    check("state within 0..1", float(s.min() < 0 or s.max() > 1), 0)
    # no checkerboard oscillation: at the calm end the step-to-step change is small
    s = new_state(N, N)
    for t in range(1, 1501):
        s = step(s, t, rivalry=0.0, noise=0.0)
        if t == 1499:
            prev = s.copy()
    check("calm end: step-to-step change", float(np.abs(s - prev).max()), 0.01)


def test_mix():
    s = new_state(4, 4)
    s[..., 0], s[..., 1] = 0.9, 0.1
    check("A far ahead shows A", abs(float(mix(s)[0, 0]) - 1), 0.001)
    s[..., 0], s[..., 1] = 0.1, 0.9
    check("B far ahead shows B", abs(float(mix(s)[0, 0])), 0.001)
    s[..., 0], s[..., 1] = 0.4, 0.4
    check("a tie is half", abs(float(mix(s)[0, 0]) - 0.5), 0.001)
    s[..., 0], s[..., 1] = 0.55, 0.45
    check("softness widens the edge", float(mix(s, soft=1.0)[0, 0] < mix(s, soft=0.0)[0, 0]), 1)


def test_stages_chain_like_steps():
    s = new_state(16, 9)
    tag = 3                                  # reset count 1 already applied
    want = s.copy()
    for k in range(3):
        want = step(want, 100 + k)
    got = s
    for k in range(4):
        got, tag = step_stage(got, tag, k, 3, 100)
    check("three of four stages step, with hash steps 100, 101, 102", float(np.abs(got - want).max()), 0)
    still, _ = step_stage(s, tag, 2, 2, 50)
    check("a stage beyond n_steps passes the state through", float(np.abs(still - s).max()), 0)
    zero = s
    for k in range(4):
        zero, tag = step_stage(zero, tag, k, 0, 7)
    check("n_steps 0 holds", float(np.abs(zero - s).max()), 0)


def test_reset_seeds_only_in_stage_zero():
    s = new_state(16, 9) + 0.3
    fresh, tag = step_stage(s, 1, 0, 1, 5, num=2)
    check("stale tag: stage 0 reseeds (adaptation zero, dominance below 0.2)",
          float(fresh[..., 2:].max()) + float(fresh[..., :2].max() > 0.2), 0)
    check("the tag comes back as count + 2", tag - 4, 0)
    same, _ = step_stage(s, 1, 1, 1, 5, num=2)
    check("stage 1 never reseeds", float(np.abs(same - s).max()), 0)


def test_view():
    s = new_state(8, 5)
    s[..., 0], s[..., 1] = 0.9, 0.1
    pic, dom = view(s, 32, 20)
    check("A far ahead: the picture is the A grating (no B in it)", float(np.abs(pic[..., 2] - 0.2 * (pic[..., 0])).max()), 1e-5)
    check("dominance map white where A leads", float(np.abs(dom[..., 0] - 1).max()), 1e-6)
    s[..., 0], s[..., 1] = 0.1, 0.9
    pic, dom = view(s, 32, 20)
    check("B far ahead: dominance map black", float(np.abs(dom[..., 0]).max()), 1e-6)
    check("B far ahead: red is 0.15 x blue", float(np.abs(pic[..., 0] - 0.15 * pic[..., 2]).max()), 1e-5)
    s[..., 0], s[..., 1] = 0.4, 0.4
    check("a tie is mid gray", float(np.abs(view(s, 32, 20)[1][..., 0] - 0.5).max()), 1e-6)
    check("bypass is black", float(view(s, 32, 20, bypass=1)[0][..., :3].sum()), 0)
    pa = np.ones((20, 32, 4), F) * F(0.7)
    s[..., 0], s[..., 1] = 0.9, 0.1
    check("a patched picture A replaces the grating", float(np.abs(view(s, 32, 20, pic_a=pa)[0][..., 0] - 0.7).max()), 1e-5)
    s[0, 0, 0], s[0, 0, 1] = 0.1, 0.9
    d = view(s, 256, 160)[1][..., 0]       # 32 pixels per cell
    jump = float(max(np.abs(np.diff(d, axis=0)).max(), np.abs(np.diff(d, axis=1)).max()))
    note("largest step between neighboring pixels at the edge of a one-cell patch", round(jump, 3))
    check("patch edges are smooth: no step above 0.3 between neighboring pixels (measured 0.21)", float(jump > 0.3), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
