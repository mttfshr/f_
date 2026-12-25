"""
test_soap.py -- f_soap offline (tasks T010 to T013): soap_mirror.py against the script Matt judged (reference.npz, from make_reference.py), the
spec's limits on the mirror, and the shipped script (package/javascript/f_soap.js, run in Node) against its Python twin, and the shipped codeboxes' own text, run
in NumPy, against the mirror.  Nothing here runs Max.

The long runs use half the cells (long side 128) and shorter times than the limits ask, to stay near a minute. At full size and length the limits
hold in the spike with the mirror's own feed streams: make_reference.py limits.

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
from harness import check, note, run, skip  # noqa: E402

sys.path.insert(0, str(Path(__file__).parent))
import soap_mirror as m

HERE = Path(__file__).parent
WIDE, TALL = 16 / 9, 9 / 16
WHITE = m.table(0)
POP_AT = 300                                            # frame of the pop in the Heal runs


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
    film, gray, flow = m.look(s.film, s.holes, WHITE, s.flow, W, H, m.Dials(flow=2.))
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
    off = m.look(s.film, s.holes, WHITE, s.flow, W, H, m.Dials(), bypass=True)
    check("bypass: black, black, neutral", bad((off[0][..., :3] == 0).all() and (off[1][..., :3] == 0).all() and (off[2][..., :3] == .5).all()), 0)


# ---- the spec's limits on the mirror (short, half size) ----

def picture(s):
    return m.look(s.film, s.holes, WHITE, s.flow, 256, 144, s.d)[0][..., :3]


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
        check("grid sent once, right", bad(got["grid"] == [[w, h]]), 0)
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
        got = run_gen(box("carry"), w, h, flow, thick, field_tex, **params)[0]
        want = m.carry(flow, thick, field_tex, n, d)
        note(f"{w} x {h}: flow changes by up to", f"{np.abs(want - flow).max():.2f}")
        check("carry", np.abs(got - want).max(), 5e-6)
        black = m.texture(3 * h, 3 * w)
        check("empty inlet", np.abs(run_gen(box("carry"), w, h, flow, thick, black, **params)[0] - m.carry(flow, thick, None, n, d)).max(), 5e-6)
        check("restart", np.abs(run_gen(box("carry"), w, h, flow, thick, field_tex, **params, film_restart=1)[0]).max(), 0)


def test_spec_codebox():
    for aspect in (WIDE, 1., TALL):
        w, h = m.shape(aspect)
        st = np.random.default_rng(4).uniform(-1, 1, (h, w, 4)).astype(m.F32)
        want = m.spec(st, m.Numbers(dt=1 / 40))
        got = run_gen(box("spec"), w, h, st, grid_w=w, grid_h=h, frame_dt=1 / 40)[0]
        assert want.std() > .01
        check(f"spec at {w} x {h}", np.abs(got - want).max(), 2e-6)


def test_script_and_codeboxes_use_the_same_names():
    """A message to a Param that does not exist does nothing in Max but print an error."""
    sent = node(WIDE, [17])["frames"][0]
    for o, stage in enumerate(("carry", "spec")):
        missing = set(sent[str(o)]) - set(python(box(stage))[1])
        assert not missing, f"{stage} has no Param {missing}"
        note(stage, f"{len(sent[str(o)])} numbers a frame, all known")


if __name__ == "__main__":
    sys.exit(run(globals()))
