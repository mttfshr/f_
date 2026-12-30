"""
test_soap.py -- f_soap offline (tasks T010 to T014): soap_mirror.py against the script Matt judged (reference.npz, from make_soap_reference.py), the
spec's limits on the mirror, and the shipped script (package/javascript/f_soap.js, run in Node) against its Python twin, and the shipped codeboxes' own text, run
in NumPy, against the mirror.  Nothing here runs Max.

The long runs use half the cells (long side 128) and shorter times than the limits ask, to stay near a minute. At full size and length the limits
hold in the spike with the mirror's own feed streams: make_soap_reference.py limits.

Run:  tests/run.sh -q tests/modules/soap/test_soap.py
"""
import json
import shutil
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor
from functools import lru_cache
from pathlib import Path

import numpy as np

from gen_numpy import python, run_gen  # noqa: E402
import paths as _paths  # noqa: F401  (puts build/ on the path)
from cords import unroute  # noqa: E402  (reads sends and receives as direct cords)
from harness import check, note, run, skip  # noqa: E402

sys.path.insert(0, str(Path(__file__).parent))
import soap_mirror as m

HERE = Path(__file__).parent
WIDE, TALL = 16 / 9, 9 / 16
WHITE = m.table(0)
POP_AT = 300                                            # frame of the pop in the Heal runs


def no_wall(w, h):
    return m.wall(None, w, h, None)


def shape_mask(w, h):
    """A disc with a bite of gray and a slot, sharp, in a frame of any shape."""
    _, _, x, y = m.grid(h, w)
    long = max(w, h)
    x, y = (x + .5 - w / 2) / long, (y + .5 - h / 2) / long
    a = np.where(np.hypot(x, y) < .24, 1., 0.) * np.where((abs(x) < .02) & (y > 0), 0, 1) * np.where(x > .15, .4, 1)
    return m.rgba(*[a.astype(m.F32)] * 3)


def bad(cond):
    return 0.0 if cond else 1.0


# ---- one step against the spike ----

def reference_step(tag, k, spots):
    r = np.load(HERE / "reference.npz")
    s = m.Soap(long=128, d=m.Dials(hold=1.5))
    s.flow = m.rgba(r[f"{tag}_u"], r[f"{tag}_v"])
    s.film, s.holes = m.rgba(r[f"{tag}_h"]), np.moveaxis(r[f"{tag}_p"], 0, -1)
    g, dt = np.radians(20.), 1 / 60
    n = m.Numbers(dt=dt, gx=np.sin(g), gy=np.cos(g), ages=tuple(r[f"{tag}_ck"]), close=.077, life=m.OPEN + 1.6, turn=k * .618 % 1 * np.pi / 8,
                  clock=40 + float(r[f"{tag}_t"]), spots=spots, pushsize=.05)
    before = s.film[..., 0].copy()
    s.step(n, picture=m.rgba(*[r["pic"]] * 3))
    q = lambda name: r[f"{tag}1_{name}"]
    moved = np.abs(q("h") - before).max()
    note(f"{tag}: thickness moves by up to", f"{moved:.3f} in this step")
    assert moved > .01, "nothing happens in this step"
    check(f"{tag}: flow", max(np.abs(s.flow[..., 0] - q("u")).max(), np.abs(s.flow[..., 1] - q("v")).max()), 1e-5)
    check(f"{tag}: holes", np.abs(np.moveaxis(s.holes, -1, 0) - q("p")).max(), 1e-5)
    e = np.abs(s.film[..., 0] - q("h"))
    check(f"{tag}: thickness", e[1:-1, 1:-1].max(), 1e-4)
    check(f"{tag}: thickness in the outermost cells (the spike stops .001 cell short of the edge)", e.max(), 5e-4)


def test_one_step_while_two_holes_open():
    reference_step("a", 29, ((.5, .28, 9 / 60, -4 / 60),))


def test_one_step_while_they_close():
    reference_step("b", 60, ())


def test_color_table_against_the_spike():
    r = np.load(HERE / "reference.npz")
    check("white", np.abs(m.table(0)[0, :, :3] - r["white"]).max(), 1e-6)
    check("lamp", np.abs(m.table(1)[0, :, :3] - r["lamp"]).max(), 1e-6)


# ---- walls, inlets, restart ----

def blown(aspect, x, y, vx, vy, secs=.5):
    s, c = m.Soap(aspect, 128), m.Clock(aspect, 128)
    t = m.Soap(aspect, 128)
    for i in range(int(secs * 60)):
        n = c.frame(1 / 60)
        t.step(n)
        n.spots = ((x, y, vx / 60, vy / 60),)
        s.step(n)
    return s, t


def test_walls():
    for aspect in (WIDE, TALL):
        s, t = blown(aspect, .02, .3, -10., 0.)
        u, v = s.flow[..., 0], s.flow[..., 1]
        top = np.abs(s.flow).max()
        note("fastest", f"{top:.2f} long sides a second")
        check("net flow through any upright line, share of the fastest", np.abs(u.mean(0)).max() / top, 1e-5)
        check("net flow through any level line", np.abs(v.mean(1)).max() / top, 1e-5)
        d = np.abs(s.film[..., 0] - t.film[..., 0])
        w = d.shape[1] // 10
        note("film changed near the pushed side, by up to", f"{d[:, :w].max():.3f}")
        assert d[:, :w].max() > .05
        check("and at the other side, share of that", d[:, -w:].max() / d[:, :w].max(), .05)


def test_field_inlet():
    for aspect in (WIDE, TALL):
        w, h = m.shape(aspect, 128)
        flow, thick = m.texture(h, w), m.rgba(np.full((2 * h, 2 * w), .3, m.F32))
        n, d = m.Numbers(), m.Dials(force=1.)
        f = m.texture(1080 if aspect > 1 else 1920, 1920 if aspect > 1 else 1080)
        check("an empty inlet does nothing", np.abs(m.carry(flow, thick, f, n, d)).max(), 0)
        f[:] = (1, 0, .5, 1)
        out = m.carry(flow, thick, f, n, d)
        long = max(w, h)
        check("a full push right and up, on screen", max(np.abs(out[..., 0] - w / long / 60).max(), np.abs(out[..., 1] + h / long / 60).max()), 1e-6)
        f[:] = (np.nan, np.nan, .5, 1)
        check("not-a-number is ignored", bad((m.carry(flow, thick, f, n, d) == 0).all()), 0)


def test_picture_inlet_with_bad_numbers():
    s = m.Soap(long=128)
    p = m.texture(288, 512)
    p[:, :256] = np.nan
    s.step(m.Numbers(), picture=p)
    check("film stays finite", bad(np.isfinite(s.film).all()), 0)


def test_restart_clears_everything():
    s, _ = blown(WIDE, .3, .3, 5., 0., .2)
    s.step(m.Numbers(restart=1., seed=12.))
    check("flow", np.abs(s.flow).max(), 0)
    check("holes", np.abs(s.holes - m.F32(m.BAND)).max(), 0)
    h = s.film[..., 0]
    check("thin at the top, thick at the bottom", bad(h[:20].mean() < .15 and h[-20:].mean() > .4), 0)
    check("another seed, another film", bad(np.abs(h - m.start(256, 144, 50.)).max() > .02), 0)


# ---- what comes out ----

def test_look():
    s, c = m.Soap(long=128), m.Clock(long=128)
    c.pop(.5, .5)
    for _ in range(31):
        s.step(c.frame(1 / 60))
    W, H = 640, 360
    film, gray, flow = m.look(s.film, WHITE, s.flow, W, H, m.Dials(flow=2.))
    check("black in the hole", film[H // 2 - 10:H // 2 + 10, W // 2 - 10:W // 2 + 10, :3].max(), 0)
    hole = (film[..., :3].max(-1) == 0)
    a, b = hole[:, W // 2 - 100:W // 2 + 100].any(0).sum(), hole[H // 2 - 100:H // 2 + 100].any(1).sum()
    note("hole", f"{a} x {b} pixels")
    check("round", abs(a / b - 1), .1)
    check("colors in range, gray in range", bad(0 <= min(film.min(), gray.min()) and max(film.max(), gray.max()) <= 1 and film[..., :3].std() > .1), 0)
    back = (flow[..., :2] - .5) * 2
    k = np.array([2., 2. * 128 / 72])
    near = m.sample(s.flow, *m.grid(H, W)[:2], oob="clamp")[..., :2] * k
    check("outlet 2 decodes to frame widths and heights a second", np.abs(back - near).max(), 1e-5)
    check("its blue is one half", np.abs(flow[..., 2] - .5).max(), 0)
    off = m.look(s.film, WHITE, s.flow, W, H, m.Dials(), bypass=True)
    check("bypass: black, black, neutral", bad((off[0][..., :3] == 0).all() and (off[1][..., :3] == 0).all() and (off[2][..., :3] == .5).all()), 0)


# ---- the spec's limits on the mirror (short, half size) ----

def picture(s):
    return m.look(s.film, WHITE, s.flow, 256, 144, s.d)[0][..., :3]


rms = lambda a, b: float(np.sqrt(((a - b) ** 2).mean()))


def corner(q):                                          # L1: stirred through the script's own push, popped every 5 s
    drain, feed, weight, tilt = q
    s, c = m.Soap(long=128, d=m.Dials(drain=drain, feed=feed, weight=weight)), m.Clock(long=128, tilt=tilt, heal=2.)
    hi = sp = 0.
    ok = True
    for i in range(25 * 60):
        a = 2 * np.pi * i / 90
        if i % 300 == 0:
            c.pop(*(.1 + .8 * np.random.default_rng(i).random(2)))
        if i % 300 < 90:
            c.push(.5 + .16 * np.cos(a), .5 + .28 * np.sin(a), -.0112 * np.sin(a), .02 * np.cos(a))
        if i % 300 == 150:
            c.push(.1, .5, 1, 0)                        # one full shove
        s.step(c.frame(1 / 60))
        if i % 10 == 0:
            ok &= bool(np.isfinite(s.film).all() and np.isfinite(s.flow).all())
            hi, sp = max(hi, s.film.max()), max(sp, np.hypot(s.flow[..., 0], s.flow[..., 1]).max())
    return ok, float(hi), float(sp)


def gestures(seed):                                     # L2 and L3
    s, c = m.Soap(long=128, seed=7.3 * seed), m.Clock(long=128, rnd=np.random.default_rng(seed).random)
    for _ in range(40 * 60):
        s.step(c.frame(1 / 60))
    r = dict(spread=float(np.subtract(*np.percentile(s.film[..., 0], [90, 10]))))
    base, ns = [picture(s)], []
    t = copy(s)
    for i in range(180):
        ns.append(c.frame(1 / 60))
        t.step(ns[-1])
        base.append(picture(t))
    r["std"], r["flick"], r["move"] = float(base[0].std()), rms(base[1], base[0]) / base[0].std(), np.mean([rms(base[k + 120], base[k]) / base[k].std() for k in (0, 30, 60)])
    for g in ("stir", "tilt", "blow", "pop"):
        t, d = copy(s), []
        for i in range(60):
            n, u = m.replace(ns[i]), i / 60
            a = 2 * np.pi * u / 1.2
            if g == "stir":
                n.spots = ((.5 + .16 * np.cos(a), .28 + .16 * np.sin(a), -9 / 60 * np.sin(a), 9 / 60 * np.cos(a)),)
            if g == "blow" and u < .4:
                n.spots, n.pushsize = ((.15, .3, 10 / 60, -2 / 60),), .06
            if g == "tilt":
                b = np.radians(70 * min(u / .25, 1))
                n.gx, n.gy = np.sin(b), np.cos(b)
            if g == "pop":
                n.ages, n.at = (-1. if i == 0 else (i - 1) / 60, 1e4, 1e4, 1e4), ((.5, .28),) * 4
            t.step(n)
            d.append(rms(picture(t), base[i + 1]) / base[i + 1].std())
        r[g] = [next(((i + 1) / 60 for i, v in enumerate(d) if v >= lim), 99.) for lim in (.1, .4)]
    return r


def copy(s):
    t = m.Soap(s.aspect, s.long, s.d, s.seed)
    t.flow, t.film, t.holes = s.flow, s.film, s.holes
    return t


def held(_):                                            # L7
    s, c = m.Soap(long=128), m.Clock(long=128)
    nx, ny, _, _ = m.grid(144, 256)
    soft = .5 + .25 * np.sin(9 * nx + 4 * ny) + .25 * np.sin(5 * nx - 8 * ny + 1)
    lum = np.clip(soft, 0, 1) * .7 + .3 * ((nx > .55) & (nx < .8) & (ny > .3) & (ny < .7))
    p = m.rgba(lum, lum, lum)
    for _ in range(600):
        s.step(c.frame(1 / 60), picture=p)
    like, a = -np.corrcoef(s.film[..., 0].ravel(), lum.ravel())[0, 1], picture(s)
    for _ in range(120):
        s.step(c.frame(1 / 60), picture=p)
    return float(like), rms(picture(s), a) / a.std()


def healed(q):                                          # L4: the script's own numbers, played on the mirror
    heal, numbers = q
    s, area = m.Soap(long=128), []
    for n in numbers:
        s.step(n)
        area.append((s.holes.min(-1) < 0).mean())
    area = np.array(area)
    k = int(area.argmax())
    e = next((i for i in range(k, len(area)) if area[i] < .05 * area[k]), None)
    return heal, float(area[k]), None if e is None else sum(n.dt for n in numbers[POP_AT:e]) - m.OPEN


@lru_cache(None)
def long_runs():
    with ProcessPoolExecutor(10) as pool:
        L1 = [pool.submit(corner, q) for q in ((0., 1., 2., 0.), (1., 0., 2., 90.), (0., 0., 2., 90.), (1., 1., 0., 0.))]
        L3 = [pool.submit(gestures, k) for k in range(2)]
        L7 = pool.submit(held, 0)
        L4 = [pool.submit(healed, (h, popped(h))) for h in (1., 3., 8.)] if shutil.which("node") else []
        return [f.result() for f in L1], [f.result() for f in L3], L7.result(), [f.result() for f in L4]


def test_L1_bounded():
    r = long_runs()[0]
    check("finite", bad(all(ok for ok, _, _ in r)), 0)
    check("thickest (microns)", max(h for _, h, _ in r), 4)
    check("fastest (long sides a second)", max(s for _, _, s in r), 3)


def test_L2_alive():
    r = long_runs()[1]
    note("each seed", str([{k: round(float(q[k]), 3) for k in ("move", "flick", "std", "spread")} for q in r]))
    check("change over 2 s, short of 30% by", max(0, .3 - min(q["move"] for q in r)), 0)
    check("frame to frame", max(q["flick"] for q in r), .15)
    check("picture std, short of .08 by", max(0, .08 - min(q["std"] for q in r)), 0)
    check("spread of thickness, short of .15 by", max(0, .15 - min(q["spread"] for q in r)), 0)


def test_L3_gestures_show():
    for g in ("stir", "tilt", "blow", "pop"):
        check(f"{g}: 10% of the picture after (s)", max(q[g][0] for q in long_runs()[1]), .5)
        check(f"{g}: 40% after (s)", max(q[g][1] for q in long_runs()[1]), 3)


def test_L7_picture_shows():
    like, move = long_runs()[2]
    check("likeness, short of .5 by", max(0, .5 - like), 0)
    check("change over 2 s, short of 20% by", max(0, .2 - move), 0)
    note("likeness, change", f"{like:.2f}, {move:.2f}")


def test_L4_heal():
    if not long_runs()[3]:
        skip("node not installed")
    for heal, peak, t in long_runs()[3]:
        note(f"Heal {heal:.0f}", f"closed {t or 99:.2f} s after opening, peak area {peak:.3f}")
        check(f"Heal {heal:.0f}: off by", 99 if t is None else abs(t / heal - 1), .25)


# ---- the script ----

RND = np.random.default_rng(5).random(997).tolist()


def node(aspect, frames, at=None, rnd=RND):
    if not shutil.which("node"):
        skip("node not installed")
    job = dict(aspect=aspect, frames=frames, at={str(k): v for k, v in (at or {}).items()}, rnd=rnd)
    r = subprocess.run(["node", str(HERE / "run_script.js"), json.dumps(job)], capture_output=True, text=True)
    assert r.returncode == 0, r.stderr[-800:]
    return json.loads(r.stdout)


def numbers(f):
    """Numbers from one frame of the script's messages."""
    a, b, c, d = (f[str(k)] for k in range(4))
    assert a["frame_dt"] == b["frame_dt"] == c["frame_dt"] == d["frame_dt"] and all(c["age_" + k] == d["age_" + k] for k in "abcd")
    spots = tuple(tuple(a[f"push_{q}{k}"] for q in "xyuv") for k in "abcd")
    return m.Numbers(dt=a["frame_dt"], gx=a["grav_x"], gy=a["grav_y"], ages=tuple(c["age_" + k] for k in "abcd"), at=tuple((c["hole_x" + k], c["hole_y" + k]) for k in "abcd"),
                     close=c["close_speed"], life=c["hole_life"], turn=c["ring_turn"], clock=d["feed_clock"], seed=d["start_seed"], restart=a["film_restart"],
                     spots=spots, pushsize=a["push_size"])


def popped(heal):
    """The script's numbers for a pop after five seconds of film, frames of 16 and 17 ms."""
    n = POP_AT + int((m.OPEN + 1.5 * heal + 1) * 60)
    return [numbers(f) for f in node(WIDE, [17, 17, 16] * (n // 3), {0: [["heal", heal]], POP_AT: [["pop", .5, .5]]})["frames"]]


def test_script_against_its_twin():
    for aspect in (WIDE, 1., TALL):
        rng = np.random.default_rng(3)
        ms = rng.choice([8, 16, 17, 33, 34, 90, 0], 600).tolist()
        at = {}
        for f in range(40, 600):
            k = rng.random()
            if k < .25:                                  # one to six pushes between two frames, some far apart, some opposite
                at[f] = [["push", *rng.random(2).round(3).tolist(), *(rng.random(2) * 2.4 - 1.2).round(3).tolist()] for _ in range(rng.integers(1, 7))]
            elif k < .3:
                at[f] = [["pop", *rng.random(2).round(3).tolist()] for _ in range(rng.integers(1, 6))]
            elif k < .32:
                at[f] = [["restart"]]
            elif k < .35:
                at[f] = [["tilt", float(rng.integers(-180, 180))], ["heal", float(rng.integers(1, 9))], ["pushsize", float(rng.random() * .1 + .01)]]
        got = node(aspect, ms, at)
        w, h = m.shape(aspect)
        check("grid sent once, right", bad(got["grid"] == [[w, h, *m.modes(w, h)]]), 0)
        draws = iter(RND if (w, h) == (256, 144) else RND[2:])      # a shape other than the one it starts with draws a second start
        c = m.Clock(aspect, rnd=lambda: next(draws))
        worst, most, warm = 0., 0, .5
        for f, x in enumerate(got["frames"]):
            for name, *a in at.get(f, []):
                if name in ("pop", "push", "restart"):
                    getattr(c, name)(*a)
                else:
                    setattr(c, name, a[0])
            want, have = c.frame(ms[f] / 1000 if f else 1 / 60), numbers(x)
            most = max(most, len(want.spots))
            spots = want.spots + ((0., 0., 0., 0.),) * (4 - len(want.spots))
            for a, b in ((want.dt, have.dt), (want.gx, have.gx), (want.gy, have.gy), (want.ages, have.ages), (want.at, have.at), (want.close, have.close), (want.life, have.life),
                         (want.turn, have.turn), (want.clock, have.clock), (want.seed, have.seed), (spots, have.spots), (want.pushsize, have.pushsize), (float(want.restart or warm > 0), have.restart)):
                worst = max(worst, float(np.abs(np.subtract(a, b)).max()))
            warm -= want.dt
        check(f"largest difference over 600 frames, shape {aspect:.2f}", worst, 1e-9)
        assert most == 4, "never four pushes at once: the test is too easy"


def total(frames, ms, at):
    r = [numbers(f) for f in node(WIDE, [ms] * frames, at)["frames"]]
    return np.sum([[s[2:] for s in n.spots] for n in r], (0, 1)), max(n.dt for n in r), r


def test_push_does_not_depend_on_message_or_frame_rate():
    way = lambda n: [["push", .5 + .2 * k / n, .5, .2 / n, 0] for k in range(n)]
    a, _, _ = total(60, 16, {10: way(1)})
    for text, frames, ms, at in (("12 messages in one frame", 60, 16, {10: way(12)}), ("one message a frame", 60, 16, {10 + k: [q] for k, q in enumerate(way(12))}), ("at 30 fps", 60, 33, {10: way(12)})):
        b, _, _ = total(frames, ms, at)
        check(f"total push, {text}", np.abs(b - a).max(), 1e-9)
    check("a move of .2 gives 2 long sides a second", abs(a[0] - 2), 1e-9)


def test_script_limits():
    _, dt, r = total(200, 200, {5: [["push", .5, .5, 1e9, 0]] * 500, 6: [["pop", "x", 1], ["push", 1], ["tilt", "no"], ["heal", -4]]})
    check("longest step (s)", dt, 1 / 30 + 1e-12)
    gone = next(k for k in range(6, 200) if all(s[2] == 0 for s in r[k].spots)) - 5
    check("500 huge shoves are over after (frames at 30 fps)", gone, 4)
    check("nonsense is ignored", bad(all(n.ages == (1e4,) * 4 and n.gx == 0 for n in r) and abs(r[-1].close - .077 / .25) < 1e-9), 0)


# ---- the codeboxes ----

SRC = HERE.parents[2] / "src" / "f_soap"


def box(stage):
    return (SRC / f"codebox_{stage}.gen").read_text()


def soft(h, w, seed, size):
    """Four channels of smooth noise."""
    r, (nx, ny, _, _) = np.random.default_rng(seed), m.grid(h, w)
    return (size * np.stack([sum(np.sin(a * nx + b * ny + p) for a, b, p in r.uniform(-25, 25, (6, 3))) / 3 for _ in range(4)], -1)).astype(m.F32)


def test_carry_codebox():
    spots = ((.2, .1, .5, -.3), (.4, .3, -.8, .2), (.1, .4, 0., .6), (.5, .5, .3, .3))
    for aspect in (WIDE, 1., TALL):
        w, h = m.shape(aspect)
        flow, thick = soft(h, w, 1, .8), np.abs(soft(2 * h, 2 * w, 2, .6))
        flow[..., 2:] = 0
        field_tex = .5 + soft(3 * h, 3 * w, 3, .4)
        field_tex[..., 2:] = (.5, 1)
        d, n = m.Dials(weight=1.7, force=2.5), m.Numbers(dt=1 / 40, gx=.6, gy=-.8, spots=spots, pushsize=.07)
        params = dict(grid_w=w, grid_h=h, frame_dt=n.dt, weight=d.weight, grav_x=n.gx, grav_y=n.gy, force=d.force, taps=8, push_size=n.pushsize)
        params.update({f"push_{q}{k}": v for k, s in zip("abcd", spots) for q, v in zip("xyuv", s)})
        got = run_gen(box("carry"), w, h, flow, thick, field_tex, no_wall(2 * w, 2 * h), **params)[0]
        want = m.carry(flow, thick, field_tex, n, d)
        note(f"{w} x {h}: flow changes by up to", f"{np.abs(want - flow).max():.2f}")
        check("carry", np.abs(got - want).max(), 5e-6)
        black = m.texture(3 * h, 3 * w)
        check("empty inlet", np.abs(run_gen(box("carry"), w, h, flow, thick, black, no_wall(2 * w, 2 * h), **params)[0] - m.carry(flow, thick, None, n, d)).max(), 5e-6)
        check("restart", np.abs(run_gen(box("carry"), w, h, flow, thick, field_tex, no_wall(2 * w, 2 * h), **params, film_restart=1)[0]).max(), 0)


def test_spec_codebox():
    for aspect in (WIDE, 1., TALL):
        w, h = m.shape(aspect)
        mw, mh = m.modes(w, h)
        st = np.random.default_rng(4).uniform(-1, 1, (mh, mw, 4)).astype(m.F32)
        want = m.spec(st, m.Numbers(dt=1 / 40), w, h)
        got = run_gen(box("spec"), mw, mh, st, grid_w=w, grid_h=h, modes_w=mw, modes_h=mh, frame_dt=1 / 40)[0]
        assert want.std() > .01
        check(f"spec at {w} x {h}", np.abs(got - want).max(), 2e-6)


def test_transform_codeboxes():
    """The four generated files, at the sizes the chain draws them."""
    for aspect in (WIDE, TALL):
        w, h = m.shape(aspect)
        mw, mh = m.modes(w, h)
        st = np.random.default_rng(2).uniform(-1, 1, (h, w, 4)).astype(m.F32)
        for key, size, dim, cells, kept in (("fx", mw, (mw, h), w, mw), ("fy", mh, (mw, mh), h, mh), ("iy", h, (mw, h), h, mh), ("ix", w, (w, h), w, mw)):
            want = m.transform(key, st, size)
            got = run_gen(box("dst_" + key), *dim, st, axis_cells=cells, modes_kept=kept)[0]
            check(f"{key}, {dim[0]} x {dim[1]}", np.abs(got - want).max(), 2e-5)
            st = want


def test_the_waves_left_out_do_not_matter():
    """A second of film with a pop and a push, at full size, all waves against the longest half."""
    s, c = m.Soap(), m.Clock()
    for _ in range(20):
        s.step(c.frame(1 / 60))
    c.pop(.5, .5)
    c.push(.3, .4, .3, .1)
    a, b, keep = copy(s), copy(s), m.MODES
    for _ in range(40):
        n = c.frame(1 / 60)
        a.step(n)
        try:
            m.MODES = 10 ** 6
            b.step(n)
        finally:
            m.MODES = keep
    assert m.modes(256, 144) == (128, 72)
    top = np.abs(b.flow).max()
    check("flow, rms difference as a share of the fastest", rms(a.flow, b.flow) / top, 2e-3)
    check("picture, rms difference as a share of its std", rms(picture(a), picture(b)) / picture(b).std(), .02)


def params_of(n, stage):
    """The script's messages for the hole and film stages, from the mirror's Numbers."""
    p = dict(frame_dt=n.dt, film_restart=n.restart, **{f"age_{k}": v for k, v in zip("abcd", n.ages)})
    if stage == "hole":
        p.update(close_speed=n.close, hole_life=n.life, ring_turn=n.turn, **{f"hole_{q}{k}": v for k, s in zip("abcd", n.at) for q, v in zip("xy", s)})
        p.update({f"ring_{k}": 16. if 0 <= v <= n.life else 0. for k, v in zip("abcd", n.ages)})
    else:
        p.update(grav_x=n.gx, grav_y=n.gy, feed_clock=n.clock, start_seed=n.seed)
    return p


@lru_cache(None)
def worked(aspect):
    """A film with four holes in it: one opening over a closing one, one whole again, one popped on the next frame."""
    s = m.Soap(aspect)
    s.film = s.film + soft(2 * s.h, 2 * s.w, 9, .05) * (1, 0, 0, 0)
    s.flow = m.transform("ix", m.transform("iy", m.spec(m.transform("fy", m.transform("fx", soft(s.h, s.w, 8, .5))), m.Numbers(), s.w, s.h)))
    c = m.Clock(aspect, tilt=30., heal=.5)
    for i in range(80):
        if i in (0, 40, 70):
            c.pop(*{0: (.3, .5), 40: (.6, .4), 70: (.63, .45)}[i])
        s.step(c.frame(1 / 60))
    c.pop(.8, .7)
    return s, c.frame(1 / 45)


def test_hole_codebox():
    for aspect in (WIDE, 1., TALL):
        s, n = worked(aspect)
        w, h = 2 * s.w, 2 * s.h
        want = m.hole(s.holes, s.film, n)
        got = run_gen(box("hole"), w, h, s.holes, s.film, grid_w=w, grid_h=h, **params_of(n, "hole"))[0]
        note(f"{w} x {h}, ages {np.round(n.ages, 2)}: each channel moves by up to", str(np.abs(want - s.holes).max((0, 1)).round(4)))
        assert (np.abs(want - s.holes).max((0, 1))[1:] > 1e-4).all(), "a hole stands still"
        check("hole", np.abs(got - want).max(), 2e-6)
        broken = s.holes.copy()
        broken[40:50, 40:50] = np.nan
        check("not-a-number does not stay", bad(np.isfinite(run_gen(box("hole"), w, h, broken, s.film, grid_w=w, grid_h=h, **params_of(n, "hole"))[0]).all()), 0)
        check("restart", np.abs(run_gen(box("hole"), w, h, s.holes, s.film, grid_w=w, grid_h=h, **{**params_of(n, "hole"), "film_restart": 1})[0] - m.F32(m.BAND)).max(), 0)


def test_film_codebox():
    for aspect in (WIDE, 1., TALL):
        s, n = worked(aspect)
        w, h = 2 * s.w, 2 * s.h
        new, pic, d = m.hole(s.holes, s.film, n), np.clip(.5 + soft(h * 2, w * 2, 6, .5), 0, 1), m.Dials(drain=.8, feed=.9, hold=2.)
        ins, p = (s.film, s.holes, new, s.flow), dict(grid_w=w, grid_h=h, drain=d.drain, feed=d.feed, hold=d.hold, **params_of(n, "film"))
        want = m.film(s.film, s.holes, new, s.flow, pic, n, d)
        note(f"{w} x {h}: thickness moves by up to", f"{np.abs(want - s.film).max():.3f}")
        for on, name, want in ((1, "film", want), (0, "no picture", m.film(s.film, s.holes, new, s.flow, None, n, d))):
            e = np.abs(run_gen(box("film"), w, h, *ins, pic, no_wall(w, h), src_picture=on, **p)[0] - want).max(-1)
            check(f"{name}, all but 1 texel in 10,000", np.percentile(e, 99.99), 2e-5)
            # liquid that comes from right on a cell's border: rounding decides which four neighbors hold it (one such texel seen, 7e-5)
            check(f"{name}, worst texel", e.max(), 2e-4)
        check("restart", np.abs(run_gen(box("film"), w, h, *ins, pic, no_wall(w, h), **{**p, "film_restart": 1, "start_seed": 41.7})[0][..., 0] - m.start(w, h, 41.7)).max(), 1e-5)


def test_table_codebox():
    for lamp in (0, 1):
        check(f"table, lamp {lamp}", np.abs(run_gen(box("table"), m.STEPS, 1, lamp_on=lamp)[0] - m.table(lamp)).max(), 2e-5)


def test_look_codebox():
    for aspect, W, H in ((WIDE, 1280, 720), (TALL, 540, 960)):
        s, _ = worked(aspect)
        ins, p = (m.texture(H, W), s.film, WHITE, s.flow, m.texture(8, 8)), dict(grid_w=2 * s.w, grid_h=2 * s.h, flow_gain=6.)
        for off in (0, 1):
            got, want = run_gen(box("look"), W, H, *ins, bypass_gate=off, **p), m.look(s.film, WHITE, s.flow, W, H, m.Dials(flow=6.), bypass=bool(off))
            for name, a, b in zip(("color", "gray", "flow"), got, want):
                check(f"{W} x {H}, bypass {off}: {name}", np.abs(a - b).max(), 1e-3 if name == "color" else 2e-6)


def test_wall_codeboxes():
    """Every stage that reads the mask, against the mirror, in a wide, a square and a tall frame."""
    for aspect in (WIDE, 1., TALL):
        s, n = worked(aspect)
        w, h = s.w, s.h
        mask, d = shape_mask(4 * w, 4 * h), m.Dials(drain=.8, feed=.9)
        walls = m.wall(mask, 2 * w, 2 * h, n)
        p = dict(grid_w=2 * w, grid_h=2 * h)
        assert all(walls[..., k].max() > .5 for k in range(3)) and walls[..., 0].min() == 0
        got = run_gen(box("wall"), 2 * w, 2 * h, m.texture(1, 1), mask, **p, grav_x=n.gx, grav_y=n.gy, src_mask=1)[0]
        check(f"{w} x {h}: wall", np.abs(got - walls).max(), 2e-5)
        got = run_gen(box("wall"), 2 * w, 2 * h, m.texture(1, 1), m.texture(1, 1), **p, grav_x=n.gx, grav_y=n.gy, src_mask=0)[0]
        check("nothing connected: no wall", np.abs(got - no_wall(2 * w, 2 * h)).max(), 0)
        want = m.carry(s.flow, s.film, None, n, d, walls=walls)
        got = run_gen(box("carry"), w, h, s.flow, s.film, m.texture(8, 8), walls, grid_w=w, grid_h=h, frame_dt=n.dt, weight=d.weight, grav_x=n.gx, grav_y=n.gy)[0]
        check("carry", np.abs(got - want).max(), 5e-6)
        new = m.hole(s.holes, s.film, n)
        want = m.film(s.film, s.holes, new, s.flow, None, n, d, walls=walls)
        got = run_gen(box("film"), 2 * w, 2 * h, s.film, s.holes, new, s.flow, m.texture(8, 8), walls, **p, drain=d.drain, feed=d.feed, **params_of(n, "film"))[0]
        e = np.abs(got - want).max(-1)
        check("film, all but 1 texel in 10,000", np.percentile(e, 99.99), 2e-5)
        check("film, worst texel", e.max(), 2e-4)
        W, H = 3 * w, 3 * h
        got = run_gen(box("look"), W, H, m.texture(H, W), s.film, WHITE, s.flow, mask, **p, src_mask=1)
        for name, a, b in zip(("color", "gray", "flow"), got, m.look(s.film, WHITE, s.flow, W, H, d, mask=mask)):
            # a dark texel's screen value is a 1 / 2.2 power: a rounding step near 0 is a large one there
            check(f"look: {name}", np.abs(a - b).max(), 1e-3 if name == "color" else 2e-6)


def test_the_wall_holds():
    """Half the cells, a shape in a wide frame, 8 s with Drain and Feed at 0: nothing runs out; then Feed brings film in from the shape's own top."""
    for name, mask in (("white", np.ones((288, 512, 4), m.F32)), ("shape", shape_mask(512, 288))):
        s, c = m.Soap(long=128, d=m.Dials(drain=0, feed=0)), m.Clock(rnd=np.random.default_rng(2).random)
        a = m.wall(mask, 2 * s.w, 2 * s.h, c.frame(0))[..., 0]
        t = copy(s)
        inside, wall, v = (a > .99)[::2, ::2], (a < .01)[::2, ::2], []
        for i in range(480):
            n = c.frame(1 / 60)
            s.step(n, mask=mask)
            if name == "white" and i < 60:
                t.step(n)
                if i == 59:
                    check("a white mask is no mask", max(np.abs(s.film - t.film).max(), np.abs(s.flow - t.flow).max()), 1e-4)
                    break
            if i > 240 and i % 20 == 0 and name == "shape":
                q = np.hypot(s.flow[..., 0], s.flow[..., 1])
                v.append((q[inside].mean(), q[wall].mean()))
            if i == 10:
                first = s.film[..., 0][a > .99].mean()
        if name == "white":
            continue
        check("mean thickness inside, change in 8 s", abs(s.film[..., 0][a > .99].mean() / first - 1), .05)
        v = np.mean(v, 0)
        note("speed inside and in the wall, 4 s", v.round(5).tolist())
        check("the wall stands still, share of the speed inside", v[1] / v[0], .25)
        b, n = copy(s), c.frame(1 / 60)
        b.d = m.Dials(drain=0, feed=1)
        s.step(n, mask=mask)
        b.step(n, mask=mask)
        gain = np.abs(b.film[..., 0] - s.film[..., 0])
        y = (np.mgrid[:2 * s.h, :2 * s.w][0] + .5) / (2 * s.h)
        assert gain[a > .99].max() > .005, "nothing runs in"
        note("share of the feed that lands in the shape's top and bottom", round(float((gain * (a > .5))[(y < .4) | (y > .6)].sum() / (gain * (a > .5)).sum()), 3))


def test_gray_slows_the_film():
    """Half the cells, the whole frame one gray, 5 s: the lighter the faster, and as much at 30 frames a second as at 60."""
    speed = {}
    for gray, fps in ((1., 60), (.8, 60), (.4, 60), (.4, 30), (.1, 60)):
        s, c, v = m.Soap(long=128), m.Clock(rnd=np.random.default_rng(2).random), []
        mask = np.full((8, 8, 4), gray, m.F32)
        for i in range(5 * fps):
            s.step(c.frame(1 / fps), mask=mask)
            if i > 2 * fps:
                v.append(np.sqrt((s.flow ** 2).mean()))
        speed[gray, fps] = np.mean(v) * min(4 * gray, 1)            # what the film is carried at
    r = {k: float(v / speed[1., 60]) for k, v in speed.items()}
    note("speed as a share of white's", {k: round(v, 3) for k, v in r.items()})
    check(".8 is no faster than white", r[.8, 60], 1.05)
    check(".8 still moves well (.4 over it)", .4 / r[.8, 60], 1)
    check(".4 is slower than .8", r[.4, 60] / r[.8, 60], .7)
    check(".4 still moves (.05 over it)", .05 / r[.4, 60], 1)
    check(".1 is slower than .4", r[.1, 60] / r[.4, 60], .5)
    check("30 frames a second against 60", abs(r[.4, 30] / r[.4, 60] - 1), .2)


def test_the_whole_chain_from_the_shipped_files():
    """Forty frames, every stage from its own .gen file, numbers from the shipped script."""
    s = m.Soap(long=64)
    w, h = s.w, s.h
    flow, thick, holes = s.flow, s.film, s.holes
    frames = node(WIDE, [17, 16] * 45, {40: [["pop", .5, .5]], 45: [["push", .3, .5, .3, .1]], 60: [["pop", .6, .5]]})["frames"][40:80]
    for f in frames:
        n = numbers(f)
        s.step(n)
        st = run_gen(box("carry"), w, h, flow, thick, m.texture(90, 160), no_wall(2 * w, 2 * h), grid_w=w, grid_h=h, **f["0"])[0]
        mw, mh = m.modes(w, h)
        st = run_gen(box("dst_fy"), mw, mh, run_gen(box("dst_fx"), mw, h, st, axis_cells=w, modes_kept=mw)[0], axis_cells=h, modes_kept=mh)[0]
        st = run_gen(box("spec"), mw, mh, st, grid_w=w, grid_h=h, modes_w=mw, modes_h=mh, **f["1"])[0]
        st = run_gen(box("dst_ix"), w, h, run_gen(box("dst_iy"), mw, h, st, axis_cells=h, modes_kept=mh)[0], axis_cells=w, modes_kept=mw)[0]
        new = run_gen(box("hole"), 2 * w, 2 * h, holes, thick, grid_w=2 * w, grid_h=2 * h, **f["2"])[0]
        thick = run_gen(box("film"), 2 * w, 2 * h, thick, holes, new, st, m.texture(90, 160), no_wall(2 * w, 2 * h), grid_w=2 * w, grid_h=2 * h, **f["3"])[0]
        flow, holes = st, new
    note("fastest, and share of the frame inside a hole", f"{np.abs(flow).max():.2f}, {(holes.min(-1) < 0).mean():.3f}")
    assert np.abs(flow).max() > .1 and (holes.min(-1) < 0).mean() > .01
    for name, a, b in (("flow", flow, s.flow), ("holes", holes, s.holes), ("thickness", thick, s.film)):
        check(f"after 40 frames: {name}", np.abs(a - b).max(), 1e-3)


def test_script_and_codeboxes_use_the_same_names():
    """A message to a Param that does not exist does nothing in Max but print an error."""
    sent = node(WIDE, [17])["frames"][0]
    for o, stage in enumerate(("carry", "spec", "hole", "film", None, "wall")):
        if stage is None:                                # outlet 4 is the grid
            continue
        missing = set(sent[str(o)]) - set(python(box(stage))[1])
        assert not missing, f"{stage} has no Param {missing}"
        note(stage, f"{len(sent[str(o)])} numbers a frame, all known")


# ---- the built patcher: who draws when, and at what size ----

def patch():
    p = unroute(json.loads((HERE.parents[2] / "package/patchers/f_soap.maxpat").read_text())["patcher"])
    boxes, cords = {b["box"]["id"]: b["box"] for b in p["boxes"]}, {}
    for ln in p["lines"]:
        (a, o), (b, i) = ln["patchline"]["source"], ln["patchline"]["destination"]
        cords.setdefault((a, o), []).append((b, i))
    stage = {i: b["text"].split("#0_soap_")[1].split()[0] for i, b in boxes.items() if b.get("text", "").startswith("jit.gl.pix vsynth @name #0_soap_")}
    return boxes, cords, stage


def test_a_frame_of_the_patcher():
    """Two frames, cord by cord. A stage draws when something reaches its inlet 0; its other inlets only take note of where to read."""
    boxes, cords, stage = patch()
    start = [i for i, b in boxes.items() if b.get("text") == "r draw"]
    assert len(start) == 1 and len(stage) == 14, (start, stage)
    for turned in (False, True):                        # the order of two cords from one outlet depends on where boxes sit: neither may matter
        source, drawn, order, read = {}, {s: 0 for s in stage.values()}, [], {}

        def send(box, outlet, what):
            for b, i in (reversed if turned else list)(cords.get((box, outlet), [])):
                arrive(b, i, what)

        def arrive(b, i, what):
            assert len(order) < 100, "a loop"
            text = boxes[b].get("text", "")
            if b in stage:
                s = stage[b]
                if what != "bang":
                    source[s, i] = what
                if i == 0:
                    read[s] = {k: (v, drawn[v]) for (t, k), v in source.items() if t == s}
                    drawn[s] += 1
                    order.append(s)
                    send(b, 0, s)
            elif text.startswith("v8"):
                order.append("script")
            elif text.startswith("t b"):
                for o in reversed(range(len(text.split()) - 1)):
                    send(b, o, "bang")

        for f in (1, 2):
            order.clear()
            send(start[0], 0, "bang")
            check(f"frame {f}: order, and each stage once",
                  bad(order == "script table wall vhold carry fx fy spec iy ix ohold hole fhold film look".split()), 0)
        want = dict(vhold={1: ("ix", 1)}, carry={0: ("vhold", 2), 1: ("film", 1), 3: ("wall", 2)}, ohold={1: ("hole", 1)}, hole={0: ("ohold", 2), 1: ("film", 1)},
                    fhold={1: ("film", 1)}, film={0: ("fhold", 2), 1: ("ohold", 2), 2: ("hole", 2), 3: ("ix", 2), 5: ("wall", 2)},
                    look={1: ("film", 2), 2: ("table", 2), 3: ("ix", 2)})
        for s, w in want.items():
            check(f"{s} reads the right frame of the right stage", bad(read[s] == w), 0)


def test_every_param_is_driven():
    """By the script, the grid, a control or an inlet's flag. What is left over is a constant, named here."""
    boxes, cords, stage = patch()
    sent = node(WIDE, [16])["frames"][0]
    js = next(i for i, b in boxes.items() if b.get("text") == "v8 f_soap.js")
    got = {s: set() for s in stage.values()}
    for o, params in sent.items():
        for b, i in cords[js, int(o)]:
            assert i == 0
            got[stage[b]] |= set(params)
    for (a, _), to in cords.items():
        b = boxes[a]
        for d, i in to:
            if d not in stage or i != 0:
                continue
            if b["maxclass"] == "attrui":
                got[stage[d]].add(b["attr"])
            elif "param " in b.get("text", ""):
                got[stage[d]] |= {t.split()[t.split().index("param") + 1] for t in b["text"].split(",") if "param" in t}
    for s in got:
        if s.endswith("hold"):
            continue
        have = {ln.split()[1].split("(")[0] for ln in box(f"dst_{s}" if s in ("fx", "fy", "iy", "ix") else s).splitlines() if ln.startswith("Param ")}
        constant = {"carry": {"taps"}, "film": {"pic_taps"}, "wall": {"mask_taps"}}.get(s, set())
        assert have - got[s] == constant and got[s] <= have, (s, "not driven:", have - got[s] - constant, "unknown:", got[s] - have)
        note(s, f"{len(have)} Params")


def test_the_patcher_sizes_its_stages():
    """The script's `grid` through the message boxes, against the sizes the tests of the codeboxes use; and the sizes it is saved with."""
    boxes, cords, stage = patch()
    js = next(i for i, b in boxes.items() if b.get("text") == "v8 f_soap.js")
    ids = {s: i for i, s in stage.items()}

    def told(grid):
        out = {}

        def go(b, args):
            text = boxes[b].get("text", "")
            if text == "route grid":
                nxt = args
            elif text == "vexpr $i1 * 2":
                nxt = [2 * a for a in args]
            else:
                assert boxes[b]["maxclass"] == "message", text
                for part in text.split(","):
                    k, *v = [str(args[int(w[1:]) - 1]) if w[0] == "$" else w for w in part.split()]
                    for d, i in cords[b, 0]:
                        assert i == 0
                        out.setdefault(stage[d], {})[v[0] if k == "param" else k] = tuple(map(int, v)) if k == "dim" else int(v[1])
                return
            for d, _ in cords[b, 0]:
                go(d, nxt)
        for d, _ in cords[js, 4]:
            go(d, grid)
        return out

    for aspect in (WIDE, 1., TALL):
        w, h = m.shape(aspect)
        mw, mh = m.modes(w, h)
        flow, film = dict(grid_w=w, grid_h=h), dict(grid_w=2 * w, grid_h=2 * h)
        want = dict(vhold=dict(dim=(w, h)), carry=dict(dim=(w, h), **flow), spec=dict(dim=(mw, mh), modes_w=mw, modes_h=mh, **flow),
                    fx=dict(dim=(mw, h), axis_cells=w, modes_kept=mw), fy=dict(dim=(mw, mh), axis_cells=h, modes_kept=mh),
                    iy=dict(dim=(mw, h), axis_cells=h, modes_kept=mh), ix=dict(dim=(w, h), axis_cells=w, modes_kept=mw),
                    ohold=dict(dim=(2 * w, 2 * h)), fhold=dict(dim=(2 * w, 2 * h)), hole=dict(dim=(2 * w, 2 * h), **film), wall=dict(dim=(2 * w, 2 * h), **film),
                    film=dict(dim=(2 * w, 2 * h), **film), look=film)
        got = told([w, h, mw, mh])
        for s in want:
            assert got[s] == want[s], (s, got[s], want[s])
        check(f"{w} x {h}: sizes and Params of {len(want)} stages", bad(got == want), 0)
        if aspect == WIDE:
            for s, n in want.items():
                if "dim" in n:
                    assert f"@dim {n['dim'][0]} {n['dim'][1]} " in boxes[ids[s]]["text"], (s, "is saved with another size")


if __name__ == "__main__":
    sys.exit(run(globals()))
