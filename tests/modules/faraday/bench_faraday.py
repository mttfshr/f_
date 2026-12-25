"""bench_faraday.py -- f_faraday Phase 2 (.specify/stable/f_faraday/tasks.md T011): every codebox under src/f_faraday/ on the GPU
against faraday_mirror.py, one whole step, the jolt, a short run, and what a frame costs at 1080p.

The bench drives one codebox per job, so a frame is chained from Python (the f_ks method).
Needs Max with tests/bench/bench.maxpat open.  Run: tests/bench.sh -q tests/modules/faraday/bench_faraday.py  (--slow adds the
600-frame run and the cost)
"""
GROUP = "regression"
ORDER = 330

import paths as _paths
import sys
import time

import numpy as np

import benchclient as bc
import faraday_mirror as M
from faraday_mirror import F32, N, Params
from harness import check, note, run, slow

SRC = _paths.REPO / "src" / "f_faraday"
BANG = np.zeros((4, 4, 4), F32)
BLACK = np.zeros((4, 4, 4), F32)
SIZE = {"width": 640.0, "height": 640.0}
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
PINNED = {"pass": {"reset_gate": 0.0},
          "spec": {"pitch": 165.0, "loud": 0.6, "dt": 1 / 60, "rise": 0.0, "salt": 0.0, **SIZE},
          "real": {"loud": 0.6, "square": 0.0, "skew": 0.0, "dt": 1 / 60, "salt": 0.0, "src_pic": 0.0},
          "enc": {"sway": 0.1, "turn": 0.0, "bypass_gate": 0.0, **SIZE}}


def code(stage):
    return (SRC / (f"codebox_dft_{stage}.gen" if stage in ("fx", "fy", "iy", "ix") else f"codebox_{stage}.gen")).read_text()


def gpu(stage, inputs, dim=(N, N), outs=False, **deltas):
    out, r = bc.run_pass(code(stage), inputs, dim=dim, params={**PINNED.get(stage, {}), **deltas}, timeout_ms=30000, all_outputs=outs)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def spec_params(p, rise=0.0, salt=0):
    return dict(pitch=p.hz, loud=p.loud, dt=p.dt, rise=rise, salt=float(salt), width=640.0 * p.aspect, height=640.0)


def real_params(p, salt=0, pic=False):
    return dict(loud=p.loud, square=p.square, skew=p.skew, dt=p.dt, salt=float(salt), src_pic=float(pic))


def g_frame(hold, p, rise=0.0, salt=0, pic=None):
    """One module frame from real GPU passes (pass is identity)."""
    lin = gpu("ix", [gpu("iy", [gpu("spec", [hold], **spec_params(p, rise, salt))])])
    st = gpu("real", [lin, BLACK if pic is None else pic], **real_params(p, salt, pic is not None))
    return gpu("fy", [gpu("fx", [st])]), lin


def rgba(gray):
    return np.repeat(gray[..., None], 4, axis=2).astype(F32)


_CACHE = {}


def settled(**kw):
    """A sheet after two seconds in the mirror: real wave shapes, and a real held spectrum."""
    key = tuple(sorted(kw.items()))
    if key not in _CACHE:
        p = Params(**{**dict(hz=165.0, loud=0.8, square=1.0, skew=0.5), **kw})
        _CACHE[key] = (M.Sheet(3).run(2, p), p)
    return _CACHE[key]


mx = lambda a, b: float(np.abs(a - b).max())
rel = lambda a, b: mx(a, b) / float(np.abs(b).max())
picture = lambda: (0.5 + 0.5 * np.sin(np.arange(N) / 23.0)[None, :] * np.cos(np.arange(N) / 31.0)[:, None]).astype(F32)


# ---------------------------------------------------------------- stages

def test_pass_holds_clears_and_heals():
    s, _ = settled()
    check("hold: unchanged", mx(gpu("pass", [BANG, s.hold]), s.hold), 0.0)
    check("restart: zero", float(np.abs(gpu("pass", [BANG, s.hold], reset_gate=1.0)).max()), 0.0)
    bad = s.hold.copy()
    bad[5, 6, 0], bad[7, 8, 3] = np.nan, np.inf
    out = gpu("pass", [BANG, bad])
    check("NaN and Inf become 0", mx(out, M.pass_stage(bad)), 0.0)


def test_spec_matches_mirror():
    for kw in ({}, dict(aspect=16 / 9), dict(aspect=9 / 16, hz=880.0), dict(loud=0.0), dict(hz=55.0, dt=1 / 30), dict(dt=0.2)):
        s, p = settled()
        p = p.with_(**kw)
        check(f"spec {kw or 'defaults'}: relative to the largest bin",
              rel(gpu("spec", [s.hold], **spec_params(p)), M.spec_stage(s.hold, p)), 1e-5)


def test_real_matches_mirror():
    """The noise floor is a hash whose last digits differ on the GPU, so the height gets the floor's own size as its limit."""
    s, p = settled()
    pic = picture()
    for name, kw, pc in (("Square 1 Skew .5", {}, None), ("Square 0 Skew 0", dict(square=0.0, skew=0.0), None), ("picture", {}, pic)):
        q = p.with_(**kw)
        got, want = gpu("real", [s.lin, BLACK if pc is None else rgba(pc)], **real_params(q, 7, pc is not None)), M.real_stage(s.lin, q, pc, 7)
        d = np.abs(got - want)
        check(f"real {name}: median error", np.median(d), 1e-6)
        check(f"real {name}: height, against the noise floor's range", d[..., 0].max(), 1.1e-3)
        # the pointwise terms may differ only by what the height's own noise difference makes of them: |dn/du| <= 3 u^2 + 2.4 |u| + 3
        # (a flat 1e-2 failed at Square 0, 2026-12-24: 3 u^2 times the hash's 1e-3)
        u = np.maximum(np.abs(got[..., 0]), np.abs(want[..., 0]))
        check(f"real {name}: pointwise terms, beyond the noise's share", (d[..., 1] - (3 * u * u + 2.4 * u + 3) * d[..., 0]).max(), 1e-5)
        check(f"real {name}: fluxes", d[..., 2:].max(), 2e-6)
    flat = np.zeros((N, N, 4), F32)
    a, b = (gpu("real", [flat, BLACK], salt=float(k))[..., 0] for k in (1, 2))
    check("noise floor: size, relative", abs(a.std() / float(M.FLOOR) - 1), 0.03)
    check("noise floor: a new salt is new noise", abs(np.corrcoef(a.ravel(), b.ravel())[0, 1]), 0.02)
    # a picture that is unconnected must not be read as black
    check("unconnected picture is ignored", mx(gpu("real", [s.lin, rgba(pic)], **real_params(p, 7))[..., 1:],
                                                 gpu("real", [s.lin, BLACK], **real_params(p, 7))[..., 1:]), 0.0)


def test_one_step_matches_mirror():
    """The whole chain, with a picture, on a wide frame: transforms, packing and all."""
    s, p = settled(aspect=16 / 9)
    pic = picture()
    hold, lin = g_frame(s.hold, p, 0.0, 9, rgba(pic))
    mh, ml = M.frame(s.hold, p, pic, 0.0, 9)
    check("height and slopes after spec, iy, ix", mx(lin[..., :3], ml[..., :3]), 2e-5)
    check("held spectrum, relative to its largest bin", rel(hold, mh), 1e-4)


def test_jolt_is_a_real_picture():
    """P-7's probe. If the paired noise did not match, height would leak into the slope and back."""
    p = Params(hz=165.0, loud=1.0, aspect=16 / 9)
    stds = []
    for salt in (0, 500, 1023):
        spec = gpu("spec", [np.zeros((N, N, 4), F32)], **spec_params(p, 1.0, salt))
        lin = gpu("ix", [gpu("iy", [spec])])
        u = lin[..., 0].astype(np.float64)
        m = np.fft.fftfreq(N) * N
        U = np.fft.fft2(u)
        k0 = float(M.cycles(p.hz))
        ux = np.fft.ifft2(1j * np.where(np.abs(m) == N / 2, 0, m)[None, :] / k0 * U).real
        uy = np.fft.ifft2(1j * np.where(np.abs(m) == N / 2, 0, m)[:, None] * p.aspect / k0 * U).real
        check(f"salt {salt}: slopes are the slopes of the height", max(mx(lin[..., 1], ux), mx(lin[..., 2], uy)), 1e-4)
        stds.append(u.std())
    check("jolt size, relative", abs(np.mean(stds) / float(M.JOLT) - 1), 0.2)


def test_enc_matches_mirror():
    s, p = settled(aspect=16 / 9)
    for w, h in ((N, N), (640, 360), (200, 150)):
        up = M.upsample(s.lin, h, w)
        for sway, turn in ((0.0, 0.0), (1.0, 0.3)):
            q = p.with_(sway=sway)
            got = gpu("enc", [BANG, s.lin], dim=(w, h), outs=True, sway=sway, turn=turn, width=640.0 * p.aspect, height=640.0)
            check(f"enc {w} x {h} Sway {sway:g}: height", mx(got[0], M.encode_height(up, q, turn)), 5e-5)
            check(f"enc {w} x {h} Sway {sway:g}: slope", mx(got[1], M.encode_slope(up, q, turn)), 5e-5)
    b = gpu("enc", [BANG, s.lin], dim=(320, 180), outs=True, bypass_gate=1.0)
    check("bypass: black, alpha 1", mx(b[0], np.array([0, 0, 0, 1], F32)), 0.0)
    check("bypass: neutral vecfield", mx(b[1], np.array([0.5, 0.5, 0.5, 1], F32)), 0.0)


# ---------------------------------------------------------------- runs

def gpu_run(p, frames):
    hold, worst, t0 = np.zeros((N, N, 4), F32), 0.0, time.time()
    for i in range(frames):
        hold, lin = g_frame(hold, p, p.loud if i == 0 else 0.0, i + 1)
        worst = max(worst, float(np.abs(lin[..., 0]).max()))
        assert np.isfinite(hold).all(), f"not finite at frame {i}"
    note(f"{frames} frames took (s)", round(time.time() - t0))
    return lin[..., 0], worst


def test_a_pattern_grows_from_nothing():
    """One second at 30 fps on the GPU alone, from silence: visible, as in the mirror's own second."""
    p = Params(hz=165.0, loud=0.8, square=1.0, dt=1 / 30)
    u, _ = gpu_run(p, 30)
    ref = M.Sheet(0).run(1, p).u
    note("height std after one second, GPU and mirror", (round(float(u.std()), 3), round(float(ref.std()), 3)))
    check("height std against the mirror's, relative", abs(u.std() / ref.std() - 1), 0.25)


@slow
def test_600_frames_bounded():
    """The mirror's worst corner: 880 Hz, Square 1, Skew 1, full loudness, 30 fps."""
    _, worst = gpu_run(Params(hz=880.0, loud=1.0, square=1.0, skew=1.0, dt=1 / 30), 600)
    check("largest height over 600 frames (mirror 4.98; the clamp is 10)", worst, 7.0)


# ---------------------------------------------------------------- cost

@slow
def test_cost_at_1080p():
    s, p = settled()
    plan = [("pass", [BANG, s.hold], (N, N)), ("spec", [s.hold], (N, N)), ("iy", [s.hold], (N, N)), ("ix", [s.hold], (N, N)),
            ("real", [s.lin, rgba(picture())], (N, N)), ("fx", [s.lin], (N, N)), ("fy", [s.lin], (N, N)), ("enc", [BANG, s.lin], (1920, 1080))]
    params = {"spec": spec_params(p), "real": real_params(p, 1, True)}
    total, bounds = 0.0, 0
    for stage, inputs, dim in plan:
        r = bc.measure(code(stage), inputs, dim=dim, chain=8, params={**PINNED.get(stage, {}), **params.get(stage, {})})
        ms = r["ms_per_pass"] if r.get("gpu_bound") else r.get("ms_per_pass_upper_bound", float("nan"))
        total, bounds = total + ms, bounds + (not r.get("gpu_bound"))
        note(f"{stage}: ms a pass", f"{ms:.3f}{'' if r.get('gpu_bound') else ' at most'}")
    note("stages that are only upper bounds", bounds)
    check("sum over a frame, ms, against the 5 ms limit", total, 5.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
