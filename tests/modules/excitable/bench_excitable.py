"""
bench_excitable.py -- tier-2: f_excitable's stim, pass, step, enc and encv codeboxes on the GPU against the mirror (task T004).

Every Param is pinned in every job from one base dict per stage (bench-test-authoring 2). The harness carries at most 4
inputs and a pass job keeps its Params fixed, so a moving clock is driven by single-stage jobs with the output fed back
(bench-test-authoring 1). A codebox reads `dim` from its first input, so the grid stages get a first input at the grid's
size. Tolerances are first guesses (the step is pure float32 arithmetic: 1e-6; the encoders blend four nearest taps by
hand: 1e-5; the stimulus reads one bilinear sample at a texel centre: 1e-5); the first run's numbers go in the docstring.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/excitable/bench_excitable.py
"""
GROUP = "regression"
ORDER = 210

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

from excitable_mirror import (F, disc_frames, frame, kick, new_state, noise_kicks, pass_stage, recovery_encode, rest,
                              seed_spiral, step, stim_stage, look_encode)

SRC = REPO / "src" / "f_excitable"
CODE = {k: SRC / f"codebox_{k}.gen" for k in ("stim", "pass", "step", "enc", "encv")}

PIN = {
    "stim": dict(stim_mode=0, gain=3.0, floor_amt=0.02),
    "pass": dict(reseed=0, life=2, src_stim=0, noise_rate=0.002, frame_n=0, reset_num=1, seed_pattern=0, seed_cores=1, curl_amt=0.5, grid_w=64, grid_h=36),
    "step": dict(step_rate=1.0, eps_rec=0.08, excite_amt=0.8, curl_amt=0.5, grid_w=64, grid_h=36),
    "enc": dict(bypass_gate=0, grid_w=64, grid_h=36),
    "encv": dict(bypass_gate=0, grid_w=64, grid_h=36),
}


def bang(w=64, h=36):
    return np.zeros((h, w, 4), F)


def s4(s):
    """A (rows, cols, 2) state as the RGBA texture the stages hold."""
    out = np.zeros(s.shape[:2] + (4,), F)
    out[..., :2], out[..., 3] = s, 1
    return out


def gray(v):
    return np.stack([v, v, v, np.ones_like(v)], -1).astype(F)


def luma_of(v):
    return F(0.2126) * v + F(0.7152) * v + F(0.0722) * v


def go(stage, inputs, params, dim, all_outputs=False):
    p = {**PIN[stage], **params}
    out, r = bc.run_pass(CODE[stage].read_text(), inputs, dim=dim, params=p, timeout_ms=60000, all_outputs=all_outputs)
    for e in r["errors"]:
        print(f"      error text: {e}")
    assert r["status"] == "ok" and out is not None, f"{stage}: {r['status']} ({r['job_dir']})"
    return out


def grid_params(w, h):
    return dict(grid_w=w, grid_h=h)


def running_state(seed_, w, h):
    """A state spread over the range the step sees: u in [-2.2, 1.8], v in [-1.2, 1.2]."""
    rng = np.random.default_rng(seed_)
    s = np.empty((h, w, 2), F)
    s[..., 0] = rng.uniform(-2.2, 1.8, (h, w))
    s[..., 1] = rng.uniform(-1.2, 1.2, (h, w))
    return s


def test_step():
    for (w, h) in ((64, 36), (640, 360), (50, 30)):
        st = running_state(1, w, h)
        for kw in (dict(), dict(step_rate=0.0), dict(step_rate=0.5), dict(step_rate=1.5), dict(eps_rec=0.01),
                   dict(eps_rec=0.1, excite_amt=0.0), dict(excite_amt=1.0), dict(curl_amt=0.0), dict(curl_amt=1.0), dict(curl_amt=0.2, step_rate=0.5)):
            g = go("step", [s4(st)], {**grid_params(w, h), **kw}, (w, h))[..., :2]
            want = step(st, rate=min(kw.get("step_rate", 1.0), 1.0), eps=kw.get("eps_rec", 0.08), a=0.7 - 0.25 * kw.get("excite_amt", 0.8), curl=kw.get("curl_amt", 0.5))
            check(f"step {w}x{h} {kw}: GPU vs mirror", float(np.abs(g - want).max()), 1e-6)


def test_stim():
    w, h = 64, 36
    rng = np.random.default_rng(2)
    pic0 = rng.random((h, w)).astype(F) * F(0.5)
    pic1 = rng.random((h, w)).astype(F)
    prev = None
    for label, kw in (("first frame (no kick)", dict()), ("second frame", dict()), ("Level", dict(stim_mode=1)),
                      ("gain 1, floor 0.3", dict(gain=1.0, floor_amt=0.3))):
        feedback = np.zeros((h, w, 4), F) if prev is None else prev
        cur = pic0 if prev is None else pic1
        g = go("stim", [bang(w, h), gray(cur), feedback], kw, (w, h))
        want = stim_stage(prev, luma_of(cur), kw.get("stim_mode", 0), kw.get("gain", 3.0), kw.get("floor_amt", 0.02))
        check(f"stim {label}: GPU vs mirror", float(np.abs(g - want).max()), 1e-5)
        if label.startswith("first"):
            check("stim first frame: no kick", float(np.abs(g[..., 1]).max()), 0)
            prev = g
    big = go("stim", [bang(w, h), gray(np.full((216, 384), F(0.4))), prev], dict(stim_mode=1), (w, h))
    check("stim reads a larger picture: a flat 0.4 gives luma 0.4, kick 1.2", float(np.abs(big[..., 0] - 0.4).max() + np.abs(big[..., 1] - 1.2).max()), 1e-5)


def test_pass():
    w, h = 64, 36
    st = s4(running_state(3, w, h) * F(0.9))
    z = np.zeros((h, w, 4), F)
    kicks = np.zeros((h, w, 4), F)
    kicks[5, 7, 1], kicks[20, 30, 1], kicks[0, 0, 1] = 0.5, 1.5, 9.0
    cases = [
        ("fresh (zero) texture takes the spiral seed", dict(), z, z, dict()),
        ("fresh texture, Reactive (rest)", dict(life=1), z, z, dict(seed_mode=0)),
        ("fresh texture, Auto with no stimulus patched (spiral)", dict(life=0), z, z, dict()),
        ("fresh texture, Auto with a stimulus patched (rest)", dict(life=0, src_stim=1), z, z, dict(seed_mode=0)),
        ("reseed", dict(reseed=1), st, z, dict(reseed=1)),
        ("reseed, Rings", dict(reseed=1, seed_pattern=1), st, z, dict(reseed=1, pattern=1)),
        ("reseed, Waves", dict(reseed=1, seed_pattern=2), st, z, dict(reseed=1, pattern=2)),
        ("reseed, Spirals 3 cores, curl 0.2", dict(reseed=1, seed_pattern=0, seed_cores=3, curl_amt=0.2), st, z,
         dict(reseed=1, cores=3, curl=0.2)),
        ("reseed, 6 cores, curl 1", dict(reseed=1, seed_pattern=0, seed_cores=6, curl_amt=1.0), st, z, dict(reseed=1, cores=6, curl=1.0)),
        ("live state holds", dict(), st, z, dict()),
        ("kicks add, capped at 1.8", dict(), st, kicks, dict()),
        ("Noise 0.2", dict(life=3, noise_rate=0.2, frame_n=9, reset_num=2), st, z, dict(noise=0.2, frame_n=9, reset_num=2)),
        ("Seeded with noise_rate set draws no noise", dict(life=2, noise_rate=0.2, frame_n=9), st, z, dict()),
        ("Noise, large frame and reset counts", dict(life=3, noise_rate=0.3, frame_n=5000, reset_num=200000), st, kicks,
         dict(noise=0.3, frame_n=5000, reset_num=200000)),
    ]
    for label, gp, fb, ks, mk in cases:
        g = go("pass", [bang(w, h), fb, ks], gp, (w, h))[..., :2]
        want = pass_stage(None if not fb.any() else fb[..., :2], ks, mk.get("reseed", 0), mk.get("seed_mode", 1),
                          mk.get("noise", 0.0), mk.get("frame_n", 0), mk.get("reset_num", 1),
                          **{k: mk[k] for k in ("pattern", "cores", "curl") if k in mk})
        if "reseed" in label or "no stimulus" in label or label.startswith("fresh (zero)"):
            # a seeded texel goes through atan2, a fract and a table: not bit-exact (tolerance inferred). A texel on the front's edge
            # can land either side, so the check is the share of texels that differ, not the largest difference
            check(f"pass {label}: share of texels off by over 1e-3, GPU vs mirror", float((np.abs(g - want).max(-1) > 1e-3).mean()), 2e-3)
            check(f"pass {label}: largest difference outside those texels", float(np.where(np.abs(g - want).max(-1, keepdims=True) > 1e-3, 0, np.abs(g - want)).max()), 2e-4)
        else:
            check(f"pass {label}: GPU vs mirror", float(np.abs(g - want).max()), 1e-6)
    for (cw, ch) in ((640, 360), (50, 30), (101, 57)):
        zz = np.zeros((ch, cw, 4), F)
        g = go("pass", [bang(cw, ch), zz, zz], dict(grid_w=cw, grid_h=ch), (cw, ch))[..., :2]
        check(f"pass seed at {cw}x{ch}: share of texels off by over 1e-3, GPU vs mirror", float((np.abs(g - pass_stage(None, zz)).max(-1) > 1e-3).mean()), 2e-3)
        g = go("pass", [bang(cw, ch), s4(new_state(ch, cw)), zz], dict(grid_w=cw, grid_h=ch, life=3, noise_rate=0.2, frame_n=3),
               (cw, ch))[..., :2]
        want = pass_stage(new_state(ch, cw), zz, noise=0.2, frame_n=3)
        check(f"pass Noise at {cw}x{ch}: GPU vs mirror", float(np.abs(g - want).max()), 1e-6)
    check("Noise at rate 0 draws nothing", float(np.abs(go("pass", [bang(w, h), s4(new_state(h, w)), z], dict(life=3, noise_rate=0.0, frame_n=4), (w, h))[..., :2] - new_state(h, w)).max()), 1e-6)


def test_encoders():
    for (gw, gh, ow, oh) in ((64, 36, 128, 72), (64, 36, 100, 60), (64, 36, 640, 360), (40, 30, 1920, 1080)):
        st = running_state(4, gw, gh)
        for stage, fn in (("enc", look_encode), ("encv", recovery_encode)):
            for byp in (0, 1):
                g = go(stage, [bang(ow, oh), s4(st)], dict(grid_w=gw, grid_h=gh, bypass_gate=byp, **(dict(look_mode=0, hue_off=0.0) if stage == "enc" else {})), (ow, oh))
                check(f"{stage} {gw}x{gh} to {ow}x{oh} bypass {byp}: GPU vs mirror", float(np.abs(g - (fn(st, ow, oh, byp, look=0) if stage == "enc" else fn(st, ow, oh, byp))).max()), 1e-5 if ow < 1920 else 5e-5)
    # phase look: atan2 and cos on the GPU, so the tolerance is looser (inferred ~1e-4; the bench reports the error)
    st = running_state(4, 64, 36)
    for hue in (0.0, 133.0):
        g = go("enc", [bang(128, 72), s4(st)], dict(grid_w=64, grid_h=36, bypass_gate=0, look_mode=1, hue_off=hue), (128, 72))
        check(f"enc phase look hue {hue}: GPU vs mirror", float(np.abs(g - look_encode(st, 128, 72, 0, look=1, hue=hue)).max()), 2e-4)


def test_loop():
    """Forty chained single-step jobs, the output fed back as the next input (the harness's feedback only reaches inlets 2 and 3)."""
    w, h = 64, 36
    g = m = seed_spiral(h, w)
    for i in range(1, 41):
        g = go("step", [s4(g[..., :2])], grid_params(w, h), (w, h))[..., :2]
        m = step(m)
        if i in (1, 8, 40):
            check(f"loop step {i}: GPU vs mirror", float(np.abs(g - m).max()), {1: 1e-6, 8: 1e-5, 40: 1e-4}[i])


def test_frames():
    """Whole frames, stage by stage: stim, pass, then 8 chained steps, a disc moving across; the mirror runs frame()."""
    w, h = 128, 72
    fr = disc_frames(h, w, 5.0, 12, radius=6)
    feed = np.zeros((h, w, 4), F)               # the stim stage's own last output
    st = np.zeros((h, w, 4), F)                 # a fresh texture: the pass takes the seed
    m, prev = None, None
    for n in range(12):
        feed = go("stim", [bang(w, h), gray(fr[n]), feed], {}, (w, h))
        st = go("pass", [bang(w, h), st, feed], dict(grid_w=w, grid_h=h), (w, h))
        for _ in range(8):
            st = go("step", [st], grid_params(w, h), (w, h))
        m = frame(seed_spiral(h, w) if m is None else m, prev, fr[n], {}, n)
        prev = fr[n]
    # The seed differs from the mirror by up to about 4e-6 (atan2, fract), and the wave front amplifies that over 96 substeps
    # (1.7e-2 measured at the front, 2026-12-18), so the check is the share of cells that differ visibly, not the maximum
    note("12 frames: largest difference", float(np.abs(st[..., :2] - m).max()))
    check("12 frames of stim + pass + 8 steps: share of cells off by over 0.05, GPU vs mirror", float((np.abs(st[..., :2] - m).max(-1) > 0.05).mean()), 2e-3)
    check("12 frames: share of cells whose excited state differs", float(((st[..., 0] > 0) != (m[..., 0] > 0)).mean()), 0.002)


def test_cost():
    """Constitution 7: 2 ms typical, 5 ms heavy, 1080p. Upper bounds unless GPU bound (bench-test-authoring 9)."""
    def cost(label, stage, inputs, params, dim):
        r = bc.measure(CODE[stage].read_text(), inputs, dim=dim, chain=8, params={**PIN[stage], **params})
        check(f"{label}: status ok", 0 if r["status"] == "ok" else 1, 0)
        key = "ms_per_pass" if r["gpu_bound"] else "ms_per_pass_upper_bound"
        note(f"{label} {dim[0]}x{dim[1]} {key}", r[key])
        return r[key]

    tot = {}
    for (gw, gh) in ((640, 360), (1920, 1080)):
        st = s4(running_state(5, gw, gh))
        g = grid_params(gw, gh)
        step_ms = cost(f"step grid {gw}x{gh}", "step", [st], g, (gw, gh))
        pass_ms = cost(f"pass grid {gw}x{gh}", "pass", [bang(gw, gh), st, st], dict(g, life=3), (gw, gh))
        stim_ms = cost(f"stim grid {gw}x{gh}, 1080p stimulus", "stim", [bang(gw, gh), np.zeros((1080, 1920, 4), F), st], {}, (gw, gh))
        tot[gw] = (step_ms, pass_ms, stim_ms)
    for ow, oh in ((1920, 1080),):
        st = s4(running_state(6, 640, 360))
        g = grid_params(640, 360)
        enc_ms = cost("enc, grid 640x360", "enc", [bang(ow, oh), st], g, (ow, oh))
        encv_ms = cost("encv, grid 640x360", "encv", [bang(ow, oh), st], g, (ow, oh))
        s, p, t = tot[640]
        note("whole chain at the 640x360 grid, 8 steps + pass + stim + enc (hold copies and encv not included) ms, sum of the measured stages", 8 * s + p + t + enc_ms)
        note("same with encv", 8 * s + p + t + enc_ms + encv_ms)
        s, p, t = tot[1920]
        note("whole chain simulated at 1080p, 8 steps + pass + stim + enc ms", 8 * s + p + t + enc_ms)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
