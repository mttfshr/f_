"""
bench_rain.py -- f_rain Phase 3 (tasks.md T014): the six codeboxes under src/f_rain/ run on the GPU through the codebox bench and diffed against
rain_mirror.py, at a wide and a tall frame, the film over 100 frames, then the cost of the stages at 1080p.

Stage jobs:
    pic    in1 = black (a bang in the module), in2 = the picture, rendered 54 high
    film   in1 = the capture (here: the drops and strokes run_script.js draws by formula), in2 = the film before, in3 = the glass
    water  in1 = the capture, in2 = the film, in3 = the glass
    half   in1 = the picture, or the copy before; `cut` written in as the definition does
    motion in1 = the second capture (here: the script's mesh added up by the mirror)
    look   in1 = the picture, in2 to in4 = its copies, in5 = the water

Not covered: the script (test_rain.py), the mesh added up by the GPU, the plane order of the two textures the script sends, the readback and the
shipped patcher (T016).
Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q --slow tests/modules/rain/bench_rain.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 60

import functools
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
import benchclient as bc
import paths as _paths
import rain_mirror as m
from gpu_sim import F32
from harness import check, note, run, slow
from test_rain import comet_capture, gray, saved

SRC = _paths.REPO / "src" / "f_rain"
SHAPES = ((180, 320), (320, 180))            # h, w
# The bench keeps a Param's last value between jobs: every job pins every Param its codebox declares.
SIZE = {"fw": 640, "fh": 640}
PINNED = {"motion": {**SIZE, "gain": 1.0, "bypass_gate": 0}, "pic": {**SIZE, "gw": 54}, "water": {**SIZE, "bypass_gate": 0}, "half": SIZE, "look": {**SIZE, "lens": 1.0, "edge_dark": .5, "mix_pct": 0.0, "bypass_gate": 0},
          "film": {**SIZE, "frame_dt": 1 / 60, "drop_size": 1.0, "film_clear": 0, "wipe_ax": 0.0, "wipe_ay": 0.0, "wipe_bx": 0.0, "wipe_by": 0.0, "wipe_r": 0.0, "bypass_gate": 0}}


def code(stage, cut=1):
    return (SRC / f"codebox_{stage}.gen").read_text().replace("cut = 1;", f"cut = {cut};")


def ok(stage, out, r):
    if r["status"] != "ok" or not out:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")


def gpu(stage, images, dim, cut=1, **deltas):
    out, r = bc.run_pass(code(stage, cut), [np.asarray(i, F32) for i in images], dim=dim, params={**PINNED[stage], **deltas}, timeout_ms=30000)
    ok(stage, out is not None, r)
    return out


def gpu3(stage, images, dim, n=3, **deltas):
    """The first n outs"""
    out, r = bc.run_pass(code(stage), [np.asarray(i, F32) for i in images], dim=dim, params={**PINNED[stage], **deltas}, timeout_ms=30000, all_outputs=True)
    ok(stage, out and all(o is not None for o in out[:n]), r)
    return out[:n]


def picture(h, w, seed=3):
    return np.random.default_rng(seed).random((h, w, 4)).astype(F32)


@functools.lru_cache(None)
def rain(h, w):
    """A pane after 20 s: its capture, the film before and after, the glass and the scene behind"""
    s = saved(secs=20, h=h, aspect=w / h)
    assert s["pic"].shape == (h, w)
    return dict(cap=np.dstack([s["S"], s["G"], s["B"], np.ones((h, w))]), before=s["before"], film=s["film"], tile=s["tile"], pic=s["pic"], moves=comet_capture(s))


def test_pic():
    """White noise: a read of the wrong texel shows at once."""
    for h, w in SHAPES + ((720, 1280), (720, 720)):
        im, gw = picture(h, w), int(54 * w / h + .5)
        g = gpu("pic", [np.zeros((4, 4, 4)), im], (gw, 54), fw=w, fh=h, gw=gw)
        check(f"{w} x {h}: output is {gw} x 54 (0 = yes)", 0.0 if g.shape[:2] == (54, gw) else 1.0, 0)
        check(f"{w} x {h}: picture", np.abs(g[..., 0] - m.pic(im)).max(), 2e-6)


def test_film():
    """2e-6 frame heights (the film is about .005 deep): float32 arithmetic, no sample()."""
    for h, w in SHAPES:
        s, size = rain(h, w), dict(fw=w, fh=h)
        images = [s["cap"], gray(s["before"]), gray(s["tile"])]
        note(f"{w} x {h}: deepest film, share of the frame", (round(float(s["film"].max()), 4), round(float((s["film"] > 0).mean()), 3)))
        for what, a, b in (("as it runs", {}, {}), ("under a finger", dict(wipe_ax=.1, wipe_ay=.4, wipe_bx=.4, wipe_by=.6, wipe_r=.09), dict(wipe=(.1, .4, .4, .6, .09))),
                           ("cleared", dict(film_clear=1), dict(clear=True)), ("large drops, slow frame", dict(drop_size=2.5, frame_dt=1 / 20), dict(size=2.5))):
            want = m.film(s["before"], s["cap"], s["tile"], a.get("frame_dt", 1 / 60), **b)
            check(f"{w} x {h}, {what}", np.abs(gpu("film", images, (w, h), **size, **a)[..., 0] - want).max(), 2e-6)
        check(f"{w} x {h}: holds still in bypass", np.abs(gpu("film", images, (w, h), bypass_gate=1, **size)[..., 0] - s["before"].astype(F32)).max(), 0)


def test_film_over_100_frames():
    """The same strokes every frame, from a film that covers the glass: some of it thins to nothing, some is held.  1e-5: 100 frames of rounding."""
    h, w = SHAPES[0]
    s = rain(h, w)
    start = .02 * picture(h, w)[..., 0].astype(float)
    frames, r = bc.run_temporal(code("film"), [s["cap"].astype(F32), gray(start), gray(s["tile"])], steps=[1, 10, 100], feedback=(1, 2), dim=(w, h), params={**PINNED["film"], "fw": w, "fh": h}, timeout_ms=30000)
    ok("film", frames, r)
    f = start
    for k in range(1, 101):
        f = m.film(f, s["cap"], s["tile"], 1 / 60)
        if k in frames:
            note(f"frame {k}: mean depth, share dry", (round(float(f.mean()), 5), round(float((f == 0).mean()), 3)))
            check(f"frame {k}", np.abs(frames[k][0][..., 0] - f).max(), 1e-5)


def test_water():
    """1e-5 frame heights: a square root and two divisions in float32, on heights to about .05."""
    for h, w in SHAPES:
        s = rain(h, w)
        images, want = [s["cap"], gray(s["film"]), gray(s["tile"])], m.water(s["cap"], s["film"], s["tile"])
        g = gpu("water", images, (w, h), fw=w, fh=h)
        note(f"{w} x {h}: highest water, share of the frame", (round(float(want.max()), 4), round(float((want > 0).mean()), 3)))
        check(f"{w} x {h}", np.abs(g[..., 0] - want).max(), 1e-5)
        check("gray, alpha 1", max(np.abs(g[..., 0] - g[..., 2]).max(), np.abs(g[..., 3] - 1).max()), 0)
        check("bypass is black", np.abs(gpu("water", images, (w, h), fw=w, fh=h, bypass_gate=1) - (0, 0, 0, 1)).max(), 0)


def test_motion():
    """1e-5: two divisions in float32, on a field of length up to 1.  The landings are a copy of alpha."""
    for h, w in SHAPES:
        s, size = rain(h, w), dict(fw=w, fh=h)
        note(f"{w} x {h}: share of the frame moving", round(float((s["moves"][..., 2] > .01).mean()), 3))
        for g in (1, -4, 0):
            check(f"{w} x {h}, Gain {g}", np.abs(gpu("motion", [s["moves"]], (w, h), gain=g, **size) - m.motion(s["moves"], g)).max(), 1e-5)
        check(f"{w} x {h}: bypass is the zero field", np.abs(gpu("motion", [s["moves"]], (w, h), gain=4, bypass_gate=1, **size) - (.5, .5, .5, 1)).max(), 0)
        for on in (1, 0):
            check(f"{w} x {h}: landings{'' if on else ' in bypass'}", np.abs(gpu3("motion", [s["moves"]], (w, h), n=2, bypass_gate=1 - on, **size)[1] - m.landings(s["moves"], on)).max(), 1e-6)


def copies(im):
    out = [im]
    for _ in range(3): out.append(m.half(out[-1]).astype(F32))
    return out


def test_half():
    """White noise, even and odd sizes.  1e-4: at an odd size the blend's weight comes from a place in float32, good to about 3e-5 of a texel."""
    for h, w in ((180, 320), (321, 181)):
        L = copies(picture(h, w))
        for k, cut in enumerate((1, 2, 4)):
            b = L[k + 1]
            check(f"{w} x {h}, copy {2 * cut} times smaller", np.abs(gpu("half", [L[k]], (b.shape[1], b.shape[0]), cut=cut, fw=w, fh=h) - b).max(), 1e-4)


def test_look():
    """2e-3 on white noise, the worst picture there is: a lookup off by 1/1000 of a pixel changes it by up to that.  The field: 1e-5, arithmetic."""
    for h, w in SHAPES:
        s, im = rain(h, w), picture(h, w)
        z = m.water(s["cap"], s["film"], s["tile"]).astype(F32)
        images = copies(im) + [gray(z)]
        for lens, edge in ((1, .5), (3, 1), (0, 0)):
            g, want = gpu("look", images, (w, h), fw=w, fh=h, lens=lens, edge_dark=edge), m.look(im, z, lens, edge)
            note(f"Lens {lens}, Edge {edge}: share of the frame changed by the water", round(float((np.abs(want - im).max(-1) > .01).mean()), 3))
            check(f"{w} x {h}, Lens {lens}, Edge {edge}", np.abs(g - want).max(), 2e-3)
        for mix in (0, 40, 100):
            g, want = gpu3("look", images, (w, h), fw=w, fh=h, mix_pct=mix), m.look3(im, z, mix=mix)
            for what, a, b, tol in zip(("picture", "rain alone", "lens field"), g, want, (2e-3, 2e-3, 1e-5)):
                check(f"{w} x {h}, Mix {mix}: {what}", np.abs(a - b).max(), tol)
        check(f"{w} x {h}: nothing between the drops at Mix 0", np.abs(gpu3("look", images, (w, h), fw=w, fh=h)[1][z == 0]).max(), 0)
        for what, a, b in zip(("picture", "rain alone", "lens field"), gpu3("look", images, (w, h), fw=w, fh=h, bypass_gate=1), (im, im, F32([.5, .5, .5, 1]))):
            check(f"{w} x {h}: bypass, {what}", np.abs(a - b).max(), 0)


@slow
def test_cost_at_1080p():
    h, w, big = 1080, 1920, lambda a: np.kron(a, np.ones((4, 4) + (1,) * (a.ndim - 2), F32)).astype(F32)
    s, im = rain(270, 480), picture(h, w)
    cap, film, tile, L = big(s["cap"]), gray(big(s["film"])), gray(s["tile"]), copies(im)
    z = gray(m.water(s["cap"], s["film"], s["tile"]))
    total = 0.0
    for name, stage, images, dim, cut, p in (("pic", "pic", [np.zeros((4, 4, 4), F32), im], (96, 54), 1, dict(gw=96)), ("film", "film", [cap, film, tile], (w, h), 1, {}), ("water", "water", [cap, film, tile], (w, h), 1, {}), ("motion", "motion", [big(s["moves"])], (w, h), 1, {}),
                                             ("half", "half", [L[0]], (w // 2, h // 2), 1, {}), ("quarter", "half", [L[1]], (w // 4, h // 4), 2, {}), ("eighth", "half", [L[2]], (w // 8, h // 8), 4, {}), ("look", "look", L + [big(z)], (w, h), 1, {})):
        r = bc.measure(code(stage, cut), images, dim=dim, chain=8, params={**PINNED[stage], "fw": w, "fh": h, **p})
        bound = r.get("gpu_bound")
        ms = r["ms_per_pass"] if bound else r.get("ms_per_pass_upper_bound", float("nan"))
        note(f"{name}: ms per pass ({'GPU bound' if bound else 'UPPER BOUND, not resolved'})", round(ms, 3))
        total += ms
    check("eight passes, ms per frame, against 5 ms (the mesh draws are not in it)", total, 5.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
