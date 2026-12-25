"""
bench_soap.py -- f_soap's codeboxes (src/f_soap/codebox_*.gen) on the GPU against exact answers (transforms) and the mirror (T008, T015): each stage
alone, then whole frames, every stage fed the one before it. The pictures the stages get are test_soap.py's.

The film is chaotic, so long runs are held to averages, not texels. The bench cannot loop a whole chain by itself: a frame is eight jobs.
What a frame costs is measured elsewhere, all stages at once: .specify/max_probes/soap_frame.py.

Needs Max with tests/bench/bench.maxpat open.  Run: tests/bench.sh -q tests/modules/soap/bench_soap.py   (--slow adds the long run)
"""
GROUP = "regression"
ORDER = 320

import paths as _paths
import shutil
import sys
import time

import numpy as np

import benchclient as bc
import dst_mirror as dm
import soap_mirror as m
import test_soap as T
from harness import check, note, run, slow

SRC = _paths.REPO / "src" / "f_soap"
F32 = np.float32


def code(stage):
    return (SRC / (f"codebox_dst_{stage}.gen" if stage in ("fx", "fy", "iy", "ix") else f"codebox_{stage}.gen")).read_text()


def flt(p):
    return {k: float(v) for k, v in p.items()}


def gpu(stage, inputs, dim, outs=False, **params):
    out, r = bc.run_pass(code(stage), [np.asarray(a, F32) for a in inputs], dim=dim, params=flt(params), timeout_ms=30000, all_outputs=outs)
    assert r["status"] == "ok" and not r["errors"] and out is not None, f"{stage}: {r['status']} {r['errors']} ({r['job_dir']})"
    shutil.rmtree(r["job_dir"], ignore_errors=True)
    return out


def dst(stage, st, size=None):
    """As dst_mirror.stage(): size = waves kept (fx, fy) or cells made (iy, ix)."""
    h, w = st.shape[:2]
    n = w if stage[1] == "x" else h
    size = size or n
    return gpu(stage, [st], (size, h) if stage[1] == "x" else (w, size), axis_cells=size if stage[0] == "i" else n, modes_kept=n if stage[0] == "i" else size)


def flow(h, w, seed):
    st = np.random.default_rng(seed).uniform(-1, 1, (h, w, 4)).astype(F32)
    st[..., 2:] = 0
    return st


# ---------------------------------------------------------------- the transforms

def test_each_transform_against_the_exact_answer():
    for h, w in ((144, 256), (256, 144), (256, 256)):
        st = flow(h, w, h)
        for k in ("fx", "fy", "iy", "ix"):
            got, want = dst(k, st)[..., :2], dm.stage(k, st)[..., :2]
            assert got.std() > 0.1, f"{k}: blank picture"
            check(f"{k} at {w} x {h}, largest error", np.abs(got - want).max(), 1e-4)
        mw, mh = m.modes(w, h)
        for k, size in (("fx", mw), ("fy", mh), ("iy", h), ("ix", w)):
            want = dm.stage(k, st, size)
            check(f"{k}, half the waves", np.abs(dst(k, st, size) - want).max(), 1e-4)
            st = want.astype(F32)


def test_there_and_back():
    for h, w in ((144, 256), (256, 144)):
        st = dm.keepable(flow(h, w, 7)).astype(F32)
        t = st
        for k in ("fx", "fy", "iy", "ix"):
            t = dst(k, t)
        assert t[..., :2].std() > 0.1, "blank picture"
        check(f"there and back at {w} x {h}, largest error", np.abs(t[..., :2] - st[..., :2]).max(), 1e-4)


# ---------------------------------------------------------------- each stage against the mirror

def apart(name, got, want, most, worst):
    """99.9% of the texels, then all of them."""
    e = np.abs(got - want)
    check(f"{name}, 99.9% of texels", np.percentile(e, 99.9), most)
    check(f"{name}, worst", e.max(), worst)


def test_carry():
    for aspect in (T.WIDE, T.TALL):
        s, _ = T.worked(aspect)
        w, h = s.w, s.h
        n, d = m.Numbers(dt=1 / 40, gx=.6, gy=-.8, spots=((.2, .1, .5, -.3), (.4, .3, -.8, .2), (.1, .4, 0., .6), (.5, .5, .3, .3)), pushsize=.07), m.Dials(weight=1.7, force=2.5)
        p = dict(grid_w=w, grid_h=h, frame_dt=n.dt, weight=d.weight, grav_x=n.gx, grav_y=n.gy, force=d.force, taps=8, push_size=n.pushsize)
        p.update({f"push_{q}{k}": v for k, q4 in zip("abcd", n.spots) for q, v in zip("xyuv", q4)})
        f = .5 + T.soft(4 * h, 4 * w, 3, .4)
        f[..., 2:] = (.5, 1)
        black = m.texture(4 * h, 4 * w)
        apart(f"{w} x {h}, empty inlet", gpu("carry", [s.flow, s.film, black, T.no_wall(2 * w, 2 * h)], (w, h), **p), m.carry(s.flow, s.film, None, n, d), 5e-6, 2e-4)
        apart("a vecfield", gpu("carry", [s.flow, s.film, f, T.no_wall(2 * w, 2 * h)], (w, h), **p), m.carry(s.flow, s.film, f, n, d), 5e-4, 2e-3)       # shrinking reads the nearest texel
        check("restart", np.abs(gpu("carry", [s.flow, s.film, f, T.no_wall(2 * w, 2 * h)], (w, h), **{**p, "film_restart": 1})).max(), 0)


def test_spec():
    for aspect in (T.WIDE, T.TALL):
        w, h = m.shape(aspect)
        mw, mh = m.modes(w, h)
        st = flow(mh, mw, 4)
        check(f"spec at {mw} x {mh}", np.abs(gpu("spec", [st], (mw, mh), grid_w=w, grid_h=h, modes_w=mw, modes_h=mh, frame_dt=1 / 40) - m.spec(st, m.Numbers(dt=1 / 40), w, h)).max(), 1e-5)


def test_hole():
    for aspect in (T.WIDE, T.TALL):
        s, n = T.worked(aspect)
        w, h = 2 * s.w, 2 * s.h
        p = dict(grid_w=w, grid_h=h, **T.params_of(n, "hole"))
        got, want = gpu("hole", [s.holes, s.film], (w, h), **p), m.hole(s.holes, s.film, n)
        assert np.abs(want - s.holes).max() > 1e-3
        for o, name in enumerate(("gone", "closing", "opening", "just popped")):
            apart(f"{w} x {h}, {name}", got[..., o], want[..., o], 5e-5, 5e-4)
        check("restart", np.abs(gpu("hole", [s.holes, s.film], (w, h), **{**p, "film_restart": 1}) - F32(m.BAND)).max(), 1e-7)
        broken = s.holes.copy()
        broken[40:50, 40:50] = np.nan
        check("not-a-number does not stay", T.bad(np.isfinite(gpu("hole", [broken, s.film], (w, h), **p)).all()), 0)


def test_film():
    for aspect in (T.WIDE, T.TALL):
        s, n = T.worked(aspect)
        w, h = 2 * s.w, 2 * s.h
        new, pic, d = m.hole(s.holes, s.film, n), np.clip(.5 + T.soft(h * 2, w * 2, 6, .5), 0, 1), m.Dials(drain=.8, feed=.9, hold=2.)
        ins, p = (s.film, s.holes, new, s.flow, pic), dict(grid_w=w, grid_h=h, drain=d.drain, feed=d.feed, hold=d.hold, **T.params_of(n, "film"))
        gin = (*ins, T.no_wall(w, h))
        note("thickness moves by up to", f"{np.abs(m.film(*ins, n, d) - s.film).max():.3f}")
        apart(f"{w} x {h}", gpu("film", gin, (w, h), src_picture=1, **p), m.film(*ins, n, d), 1e-4, 2e-3)
        apart("no picture", gpu("film", gin, (w, h), src_picture=0, **p), m.film(*ins[:4], None, n, d), 1e-4, 2e-3)
        check("restart", np.abs(gpu("film", gin, (w, h), **{**p, "film_restart": 1, "start_seed": 41.7})[..., 0] - m.start(w, h, 41.7)).max(), 1e-4)


def test_table():
    for lamp in (0, 1):
        got = gpu("table", [m.texture(1, m.STEPS)], (m.STEPS, 1), lamp_on=lamp)
        check(f"table, lamp {lamp}", np.abs(got - m.table(lamp)).max(), 1e-4)


def test_look():
    for aspect, W, H in ((T.WIDE, 1280, 720), (T.TALL, 540, 960)):
        s, _ = T.worked(aspect)
        ins, p = (m.texture(H, W), s.film, T.WHITE, s.flow, m.texture(8, 8)), dict(grid_w=2 * s.w, grid_h=2 * s.h, flow_gain=6.)
        for off in (0, 1):
            got, want = gpu("look", ins, (W, H), outs=True, bypass_gate=off, src_mask=0, **p), m.look(s.film, T.WHITE, s.flow, W, H, m.Dials(flow=6.), bypass=bool(off))
            for name, a, b in zip(("color", "gray", "flow"), got, want):
                apart(f"{W} x {H}, bypass {off}: {name}", a, b, 3e-3 if name == "color" else 1e-3, 3e-2 if name == "color" else 2e-3)


def test_wall():
    """Every stage that reads the mask, with one"""
    for aspect in (T.WIDE, T.TALL):
        s, n = T.worked(aspect)
        w, h = s.w, s.h
        mask, d, p = T.shape_mask(4 * w, 4 * h), m.Dials(drain=.8, feed=.9), dict(grid_w=2 * w, grid_h=2 * h)
        walls, black, g = m.wall(mask, 2 * w, 2 * h, n), m.texture(8, 8), dict(grav_x=n.gx, grav_y=n.gy)
        smooth = np.clip(.5 + T.soft(4 * h, 4 * w, 5, .5), 0, 1)
        apart(f"{w} x {h}: wall, soft mask", gpu("wall", [black, smooth], (2 * w, 2 * h), **p, **g, src_mask=1), m.wall(smooth, 2 * w, 2 * h, n), 4e-2, .12)      # G and B take 4 times the brightness, and so 4 times its reading error
        # A sharp edge: a read may take a neighbor of the texel it is at. So every value lies between those of a mask one texel smaller and one larger
        got = gpu("wall", [black, mask], (2 * w, 2 * h), **p, **g, src_mask=1)
        near = np.stack([np.roll(mask, (j, i), (0, 1)) for j in (-1, 0, 1) for i in (-1, 0, 1)])        # the shape is clear of the frame's edges
        less, more = m.wall(near.min(0), 2 * w, 2 * h, n), m.wall(near.max(0), 2 * w, 2 * h, n)
        lo, hi = np.minimum(less, more), np.maximum(less, more)
        check("wall, sharp mask: past what one texel can do", np.maximum(lo - got, got - hi).max(), 2e-2)
        apart("wall, sharp mask, where film can be", got[..., 0], walls[..., 0], .15, .3)
        note("wall, sharp mask, the feed, off by: mean, worst", (f"{np.abs(got - walls)[..., 1:3].mean():.1e}", f"{np.abs(got - walls)[..., 1:3].max():.2f}"))
        check("nothing connected: no wall", np.abs(gpu("wall", [black, black], (2 * w, 2 * h), **p, **g, src_mask=0) - T.no_wall(2 * w, 2 * h)).max(), 0)
        apart("carry", gpu("carry", [s.flow, s.film, black, walls], (w, h), grid_w=w, grid_h=h, frame_dt=n.dt, weight=d.weight, force=1, taps=8, film_restart=0, push_size=.03,
                                 **{f"push_{q}{k}": 0 for q in "xyuv" for k in "abcd"}, **g), m.carry(s.flow, s.film, None, n, d, walls=walls), 5e-6, 2e-4)
        new = m.hole(s.holes, s.film, n)
        apart("film", gpu("film", [s.film, s.holes, new, s.flow, black, walls], (2 * w, 2 * h), **p, drain=d.drain, feed=d.feed, hold=d.hold, src_picture=0, **T.params_of(n, "film")),
              m.film(s.film, s.holes, new, s.flow, None, n, d, walls=walls), 1e-4, 2e-3)
        W, H = 4 * w, 4 * h                              # the mask's own size, so its texels are read as they are
        got = gpu("look", [m.texture(H, W), s.film, T.WHITE, s.flow, mask], (W, H), outs=True, bypass_gate=0, flow_gain=1, src_mask=1, **p)
        for name, a, b in zip(("color", "gray", "flow"), got, m.look(s.film, T.WHITE, s.flow, W, H, d, mask=mask)):
            apart(f"look: {name}", a, b, 3e-3 if name == "color" else 1e-3, 3e-2 if name == "color" else 2e-3)


# ---------------------------------------------------------------- whole frames

def gpu_frame(st, f, w, h, field_tex, pic, **dials):
    """One frame from the script's messages f. st: flow, film, holes."""
    fl, thick, holes = st
    a, b = dict(grid_w=w, grid_h=h), dict(grid_w=2 * w, grid_h=2 * h)
    x = gpu("carry", [fl, thick, field_tex, T.no_wall(2 * w, 2 * h)], (w, h), **a, **f["0"])
    mw, mh = m.modes(w, h)
    x = dst("fy", dst("fx", x, mw), mh)
    x = gpu("spec", [x], (mw, mh), **a, modes_w=mw, modes_h=mh, **f["1"])
    x = dst("ix", dst("iy", x, h), w)
    new = gpu("hole", [holes, thick], (2 * w, 2 * h), **b, **f["2"])
    return x, gpu("film", [thick, holes, new, x, pic, T.no_wall(2 * w, 2 * h)], (2 * w, 2 * h), **b, **f["3"], **dials), new


def test_twenty_frames_against_the_mirror():
    s, _ = T.worked(T.WIDE)
    s = T.copy(s)
    s.holes = np.full_like(s.holes, m.BAND)
    st, black, w, h = (s.flow, s.film, s.holes), m.texture(90, 160), s.w, s.h
    t0, frames = time.time(), T.node(T.WIDE, [17, 16] * 30, {40: [["pop", .5, .5], ["push", .3, .5, .3, .1]], 50: [["pop", .6, .5]]})["frames"][40:60]
    for f in frames:
        st = gpu_frame(st, f, w, h, black, black)
        s.step(T.numbers(f))
    note("time a frame on the bench", f"{(time.time() - t0) / 20:.2f} s; share inside a hole {(st[2].min(-1) < 0).mean():.3f}, fastest {np.abs(st[0]).max():.2f}")
    assert (st[2].min(-1) < 0).mean() > .02
    for name, a, b, most in (("flow", st[0], s.flow, 1e-3), ("holes", st[2], s.holes, 5e-4), ("thickness", st[1], s.film, 5e-3)):
        check(f"after 20 frames: {name}, 99.9% of texels", np.percentile(np.abs(a - b), 99.9), most)


@slow
def test_six_hundred_frames_with_a_pop_every_five_seconds():
    """Half size, to get through it. Bounded, and the same averages as the mirror."""
    s = m.Soap(long=128)
    st, black, w, h = (s.flow, s.film, s.holes), m.texture(90, 160), s.w, s.h
    at = {40 + 300 * k: [["pop", .3 + .4 * k, .5], ["push", .5, .5, .4, -.2]] for k in range(2)}
    hi = sp = 0.
    means = []
    for i, f in enumerate(T.node(T.WIDE, [17, 17, 16] * 214, at)["frames"][40:640]):
        st = gpu_frame(st, f, w, h, black, black)
        s.step(T.numbers(f))
        assert np.isfinite(st[0]).all() and np.isfinite(st[1]).all() and np.isfinite(st[2]).all(), f"not finite at frame {i}"
        hi, sp = max(hi, st[1].max()), max(sp, np.abs(st[0]).max())
        means.append((st[1][..., 0].mean(), s.film[..., 0].mean(), (st[0] ** 2).mean() ** .5, (s.flow ** 2).mean() ** .5))
    a = np.array(means)
    check("thickest (microns)", hi, 4)
    check("fastest (long sides a second)", sp, 3)
    check("mean thickness over the run, off by", abs(a[:, 0].mean() / a[:, 1].mean() - 1), .05)
    check("mean speed over the run, off by", abs(a[:, 2].mean() / a[:, 3].mean() - 1), .15)


if __name__ == "__main__":
    sys.exit(run(globals()))
