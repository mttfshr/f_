"""
bench_soap_module.py -- the built f_soap in the live module bench (tasks.md T017): what the codebox bench cannot see, which is everything the
patcher does around the chain: the script, the order of a frame, the messages, both inlets, the grid on a new frame shape.

Checked: with nothing connected the film moves within two seconds of loading and after Restart; Light; a pop leaves black where it was asked for,
round, and closes; push, Tilt, Drain and Feed; a vecfield, a picture and a mask; 1280 x 720; two copies do not affect each other; what a copy costs.
Bypass is in tests/contracts/bench_modules.py.  The film starts at random, so nothing is compared pixel by pixel.

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/soap/bench_soap_module.py
"""
GROUP = "regression"
ORDER = 195

import json
import sys

import numpy as np

import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
from harness import check, note, run
import soap_mirror                          # noqa: E402

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

N = 640                                     # vs_render's own size in bench_module.maxpat
BLACK = np.zeros((64, 64, 4), np.float32) + np.float32([0, 0, 0, 1])
COLOR, THICK, FLOW = 1, 2, 3                # the bench counts outlets from 1
LAMP = soap_mirror.table(1)[..., :3].reshape(-1, 3).max(0) ** (1 / 2.2)
SQUARE = [["dim", N, N], ["fps", 60]]


def yes(ok):
    return float(not ok)


def two_copies():
    """Copy 1 gets the messages, copy 2 nothing; copy 2's color is captured as 4."""
    w = mb.make_wrapper("f_soap.maxpat", 1, 3)["patcher"]
    w["boxes"] += [
        {"box": {"id": "mod2", "maxclass": "bpatcher", "name": "f_soap.maxpat", "numinlets": 4, "numoutlets": 3,
                 "varname": "bench_module2", "patching_rect": [500.0, 60.0, 300.0, 200.0]}},
        {"box": {"id": "sout4", "maxclass": "newobj", "text": "s bench_mout4", "numinlets": 1, "numoutlets": 0,
                 "patching_rect": [600.0, 280.0, 160.0, 22.0]}}]
    w["lines"].append({"patchline": {"source": ["mod2", 0], "destination": ["sout4", 0]}})
    return {"patcher": w}


def disc(n=N, r=.3):
    """A sharp white disc in the middle, on black"""
    j, i = (np.mgrid[:n, :n] + .5) / n - .5
    return np.concatenate([np.repeat((np.hypot(i, j) < r).astype(np.float32)[..., None], 3, 2), np.ones((n, n, 1), np.float32)], 2)


def copies(k, mask=False):
    """k copies, all of them getting the messages, and the second texture on inlet 3 if mask; only the first is looked at."""
    w = mb.make_wrapper("f_soap.maxpat", 1, 3)["patcher"]
    for i in range(2, k + 1):
        w["boxes"].append({"box": {"id": f"mod{i}", "maxclass": "bpatcher", "name": "f_soap.maxpat", "numinlets": 4, "numoutlets": 3,
                                   "varname": f"bench_module{i}", "patching_rect": [20.0 + 60 * i, 400.0, 50.0, 50.0]}})
        w["lines"].append({"patchline": {"source": ["rin1", 0], "destination": [f"mod{i}", 0]}})
    if mask:
        w["boxes"].append({"box": {"id": "rin2", "maxclass": "newobj", "text": "r bench_min2", "numinlets": 0, "numoutlets": 1, "outlettype": [""],
                                   "patching_rect": [110.0, 20.0, 85.0, 22.0]}})
        w["lines"] += [{"patchline": {"source": ["rin2", 0], "destination": [i, 3]}} for i in ("mod", *(f"mod{i}" for i in range(2, k + 1)))]
    return {"patcher": w}


def play(segments, inputs=(), wrapper=None, restore=(), raw=False):
    """Segments: (messages, frames to wait, snapshot name or None[, messages to vs_render]), or the bench's own dicts.  inputs: textures for
    inlets 1 and 2; an inlet with none stays unconnected.  Returns {snapshot: {outlet, from 1: array}}, or the bench's result if raw."""
    cr.ensure_bench()
    q, d = bc.new_job("module", warmup=60, settle=6, timeout_ms=200000)
    arrays = [BLACK, *inputs]
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", [f"in{i + 1}.jxf" for i in range(len(arrays))]
    q["segments"] = [g if isinstance(g, dict) else dict(params=g[0], wait=g[1], **({"snap": g[2]} if g[2] else {}), **({"vsctl": g[3]} if len(g) > 3 else {}))
                     for g in segments]
    q["restore"] = list(restore)
    for name, a in zip(q["inputs"], arrays):
        jxf.write_rgba(d / name, np.asarray(a, np.float32))
    path = bc.BENCH_DIR / q["wrapper"]
    path.write_text(json.dumps(wrapper or mb.make_wrapper("f_soap.maxpat", len(arrays), 3)))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"
    if raw:
        return r
    return {s: {k: jxf.read_rgba(d / f"{s}_out{k}.jxf").astype(np.float64) for k in ks} for s, ks in (r.get("outputs") or {}).items()}


def light(o):
    return o[COLOR][..., :3].max(-1)


def flow(o):
    return (o[FLOW][..., :2] - .5) * 2


def around(a, x, y, r):
    """The part of a picture within r (a share of its long side) of a place, 0 to 1 from the top left"""
    h, w = a.shape[:2]
    j, i = np.mgrid[:h, :w] + .5
    return a[np.hypot(i - x * w, j - y * h) < r * max(w, h)]


def hole(o):
    """Width, height and middle (0 to 1) of what is fully black"""
    j, i = np.nonzero(light(o) == 0)
    h, w = o[COLOR].shape[:2]
    return (np.ptp(i) + 1, np.ptp(j) + 1, i.mean() / w, j.mean() / h) if len(i) else (0, 0, 0, 0)


def test_unconnected():
    out = play([([], 60, "load"), ([], 60, "later"), ([["restart"]], 2, "restart"), ([], 120, "after"), ([["light", 0]], 10, "white")])
    for s, o in out.items():
        check(f"{s}: three outlets at the render size", yes(all(o[k].shape[:2] == (N, N) for k in (COLOR, THICK, FLOW))), 0)
        a = np.stack([o[k] for k in (COLOR, THICK, FLOW)])
        check(f"{s}: finite, inside 0 to 1", yes(np.isfinite(a).all() and a.min() >= 0 and a.max() <= 1), 0)
    moved = np.sqrt(((light(out["load"]) - light(out["later"])) ** 2).mean()) / light(out["load"]).std()
    note("contrast two seconds after load; change over the next second, in contrasts; fastest", (round(light(out["load"]).std(), 3), round(moved, 2),
         round(np.abs(flow(out["later"])).max(), 3)))
    check("a film stands (.1 over its contrast)", .1 / light(out["load"]).std(), 1)
    check("it moves (.3 over the change)", .3 / moved, 1)
    t = out["restart"][THICK][..., 0]
    note("just after Restart: thickness at the top and the bottom, microns", (round(2 * t[:30].mean(), 3), round(2 * t[-30:].mean(), 3)))
    check("Restart: thin at the top, thick at the bottom", yes(2 * t[:30].mean() < .15 and 2 * t[-30:].mean() > .4), 0)
    check("Restart: at rest", np.abs(flow(out["restart"])).max(), .05)
    moved = np.sqrt(((light(out["restart"]) - light(out["after"])) ** 2).mean()) / light(out["restart"]).std()
    check("two seconds later it has moved (.3 over the change)", .3 / moved, 1)
    amber, white = (o[COLOR][..., :3].reshape(-1, 3) for o in (out["after"], out["white"]))
    check("Lamp: its amber, most of red, green and blue as in the mirror's table", np.abs(amber.max(0) - LAMP).max(), .02)
    check("White: blue too (.9 over its most)", .9 / white[:, 2].max(), 1)


def test_pop():
    out = play([([["pop", .5, .5]], 30, "center"), ([["heal", 1], ["restart"]], 60, None), ([["pop", .25, .7]], 30, "corner"), ([], 150, "closed")])
    c = light(out["center"])
    check("half a second after `pop .5 .5`: black at the center", around(c, .5, .5, .03).max(), 0)
    for s, x, y in (("center", .5, .5), ("corner", .25, .7)):
        w, h, cx, cy = hole(out[s])
        note(f"{s}: hole, pixels wide and high; middle", (w, h, round(cx, 3), round(cy, 3)))
        check(f"{s}: where it was asked for", max(abs(cx - x), abs(cy - y)), .02)
        check(f"{s}: round", abs(w / max(h, 1) - 1), .15)
    note("closed: pixels still black", int((light(out["closed"]) == 0).sum()))
    check("Heal 1: closed 2.5 s later", (light(out["closed"]) == 0).sum(), 0)


def test_push():
    out = play([([["weight", 0], ["restart"]], 60, "still"), ([["push", .3, .5, .1, 0]], 3, "right"), ([["restart"]], 60, None), ([["push", .7, .3, 0, .1]], 3, "down")])
    note("still: fastest", round(np.abs(flow(out["still"])).max(), 4))
    for s, x, y, k in (("right", .3, .5, 0), ("down", .7, .3, 1)):
        f = flow(out[s])
        at = around(f, x, y, .02).mean(0)
        note(f"{s}: flow at the place, across and down", np.round(at, 3).tolist())
        check(f"{s}: it runs that way there (.2 over its speed)", .2 / max(at[k], 1e-6), 1)
        check(f"{s}: and not sideways", abs(at[1 - k]), .25 * at[k])


def carried(o):
    """Which way thicker film travels: across and down, x 1000.  Not where it is: film runs in at the edge on top, so on average it is thicker there
    (mirror, 40 s, 2026-12-24: upright and turned over settle as each other's reflection)."""
    t = 2 * o[THICK][..., 0]
    return 1000 * ((t - t.mean())[..., None] * flow(o)).mean((0, 1))


def test_tilt():
    for tilt, axis, sign in ((0, 1, 1), (90, 0, 1), (180, 1, -1), (-90, 0, -1)):
        out = play([([["weight", 2], ["tilt", tilt]], 540, None)] + [([], 60, f"s{i}") for i in range(4)])
        c = np.mean([carried(out[f"s{i}"]) for i in range(4)], 0)
        note(f"Tilt {tilt}: thick film travels, across and down", np.round(c, 2).tolist())
        check(f"Tilt {tilt}: {('right', 'down')[axis] if sign > 0 else ('left', 'up')[axis]} (.5 over it)", .5 / max(sign * c[axis], 1e-6), 1)


def test_drain_and_feed():
    out = play([([["feed", 0], ["drain", 0], ["restart"]], 420, "kept"), ([["restart"], ["drain", 1]], 420, "dry"), ([["feed", 1], ["drain", .5]], 420, "fed")])
    m = {s: 2 * out[s][THICK][..., 0].mean() for s in out}
    note("mean thickness, microns", {s: round(v, 3) for s, v in m.items()})
    # the mirror, full size, four feed clocks and films (2026-12-24): kept .275 to .276, dry .209 to .210, fed .219 to .224
    for s, want, tol in (("kept", .2755, .005), ("dry", .2095, .005), ("fed", .222, .008)):
        check(f"{s}: as in the mirror", abs(m[s] - want), tol)


def test_vecfield_on_inlet_1():
    """Top half to the right, bottom half to the left: one way everywhere would only press on the walls."""
    f = np.zeros((64, 64, 4), np.float32) + np.float32([.5, .5, .5, 1])
    f[:32, :, 0], f[32:, :, 0] = 1, 0
    v = flow(play([([["weight", 0], ["restart"]], 90, "a")], [f])["a"])
    a, b = v[100:220, 200:440, 0].mean(), v[420:540, 200:440, 0].mean()
    note("across: upper half, lower half", (round(a, 3), round(b, 3)))
    check("the film follows it", .05 / max(min(a, -b), 1e-6), 1)


def test_picture_on_inlet_2():
    p = BLACK.copy()
    p[:, 32:, :3] = 1
    t = 2 * play([([["hold", 4]], 180, "a")], [BLACK, p])["a"][THICK][..., 0]
    a, b = t[:, 80:240].mean(), t[:, 400:560].mean()
    note("thickness under black, under white, microns", (round(a, 3), round(b, 3)))
    check("thinner under white, by half or more", b / a, .5)


def test_another_frame_shape():
    out = play([([], 60, None), ([], 120, None, [["dim", 1280, 720]]), ([["pop", .25, .7]], 30, "wide"), ([], 120, None, [["dim", 720, 1280]]),
                ([["pop", .25, .7]], 30, "tall")], restore=SQUARE)
    for s, size in (("wide", (720, 1280)), ("tall", (1280, 720))):
        o = out[s]
        check(f"{s}: three outlets at the new size", yes(all(o[k].shape[:2] == size for k in (COLOR, THICK, FLOW))), 0)
        w, h, cx, cy = hole(o)
        note(f"{s}: hole, pixels wide and high; middle", (w, h, round(cx, 3), round(cy, 3)))
        check(f"{s}: where it was asked for", max(abs(cx - .25), abs(cy - .7)), .02)
        check(f"{s}: round", abs(w / max(h, 1) - 1), .15)


def test_mask_on_inlet_3():
    w, mask = copies(1, mask=True), disc()
    out = play([([["drain", 0], ["feed", 0], ["restart"]], 60, "start"), ([], 420, "held"), ([["drain", .5], ["feed", .5]], 240, "fed"), ([], 60, "later"),
                ([["tilt", 180], ["restart"]], 240, "turned"), ([["tilt", 0], ["pop", .5, .5]], 24, "hole"), ([["pop", .1, .1]], 24, "outside")], [mask], wrapper=w)
    j, i = (np.mgrid[:N, :N] + .5) / N - .5
    q = np.hypot(i, j)
    inside, wall = q < .29, q > .31
    for s, o in out.items():
        check(f"{s}: nothing outside the shape on any outlet", max(light(o)[wall].max(), o[THICK][..., :3].max(-1)[wall].max(), np.abs(flow(o))[wall].max()), 1e-6)
    a, b = (2 * out[s][THICK][..., 0][inside].mean() for s in ("start", "held"))
    note("mean thickness inside, microns, just after a start and 7 s later, Drain and Feed 0", (round(a, 3), round(b, 3)))
    check("it does not leak: change", abs(b / a - 1), .05)
    moved = np.sqrt(((light(out["fed"]) - light(out["later"]))[inside] ** 2).mean()) / light(out["fed"])[inside].std()
    note("change over a second, in contrasts", round(moved, 2))
    check("the film inside moves (.2 over the change)", .2 / moved, 1)
    speed = lambda o, where: np.hypot(*np.moveaxis(flow(o), -1, 0))[where].mean()
    note("mean speed in the middle and along the edge", (round(speed(out["fed"], q < .2), 4), round(speed(out["fed"], (q > .28) & (q < .298)), 4)))
    # thick film runs in where the shape's edge is above: at the top, and after turning over at the bottom
    top, low = inside & (q > .27) & (j < -.15), inside & (q > .27) & (j > .15)
    for s, first, second in (("fed", top, low), ("turned", low, top)):
        t = 2 * out[s][THICK][..., 0]
        a, b = t[first].max(), t[second].min()
        note(f"{s}: thickest at the edge on top, thinnest at the one below", (round(a, 3), round(b, 3)))
        check(f"{s}: thick film at the edge on top (.4 over it)", .4 / a, 1)
        check(f"{s}: thin film at the edge below", b, .2)
    black = lambda o: (light(o) == 0) & (q < .15)
    note("pixels of a hole in the middle", int(black(out["hole"]).sum()))
    check("a pop opens inside", yes(black(out["hole"]).sum() > 1000), 0)


def test_gray_mask_slows_the_film():
    v = {}
    for gray in (1., .8, .4, .1):
        mask = np.full((64, 64, 4), gray, np.float32)
        mask[..., 3] = 1
        out = play([([["flow", 4], ["restart"]], 180, None)] + [([], 40, f"s{i}") for i in range(5)], [mask], wrapper=copies(1, mask=True))
        # outlet 2 is dimmed by the mask as the picture is: taken out again. Near black (under .25) the film moves slower than the flow
        v[gray] = np.mean([np.sqrt((flow(o) ** 2).mean()) for o in out.values()]) / 4 / gray * min(4 * gray, 1)
    r = {k: float(x / v[1.]) for k, x in v.items()}
    note("speed as a share of white's", {k: round(x, 3) for k, x in r.items()})
    for light, dark, most in ((1., .8, 1.), (.8, .4, .7), (.4, .1, .5)):
        check(f"{dark} is slower than {light}", r[dark] / r[light], most)
    check(".4 still moves (.05 over it)", .05 / r[.4], 1)


def test_two_copies():
    o = play([([["pop", .5, .5]], 30, "a")], wrapper=two_copies())["a"]
    check("the popped copy is black at the center", around(light(o), .5, .5, .03).max(), 0)
    other = o[4][..., :3].max(-1)
    check("the other is not black there", yes(around(other, .5, .5, .03).max() > 0), 0)
    check("and has a film of its own (.05 over the difference)", .05 / np.abs(other - light(o)).mean(), 1)


def test_cost():
    """NF-001.  Frames come no faster than the display (8.3 ms at 120 Hz), so one copy cannot be timed: what 16 copies take over 8 can."""
    pops = [["heal", 10]] + [["pop", x, y] for x in (.25, .75) for y in (.3, .7)]
    for size in ((1920, 1080), (1080, 1080)):
        for name, first in (("no holes", []), ("four holes", pops), ("four holes and a mask", pops)):
            ms = {}
            for k in (8, 16):
                r = play([dict(vsctl=[["dim", *size], ["fps", 1000]], params=[], wait=240), dict(params=first, wait=60)] + [dict(mark=f"t{i}", wait=60) for i in range(6)],
                         inputs=[disc()] if "mask" in name else (), wrapper=copies(k, "mask" in name), restore=SQUARE, raw=True)
                t = [(r[f"t{i + 1}"]["ms"] - r[f"t{i}"]["ms"]) / (r[f"t{i + 1}"]["frame"] - r[f"t{i}"]["frame"]) for i in range(5)]
                ms[k] = np.median(t)
                note(f"{size[0]} x {size[1]}, {name}, {k} copies: ms a frame, middle, least, most", (round(np.median(t), 2), round(min(t), 2), round(max(t), 2)))
            assert ms[8] > 9, "8 copies still wait for the display"
            one = (ms[16] - ms[8]) / 8
            note(f"{size[0]} x {size[1]}, {name}: one copy", f"{one:.2f} ms; the 16 shared out, {ms[16] / 16:.2f}")
            check(f"{size[0]} x {size[1]}, {name}: one copy takes at most 5 ms", max(one, ms[16] / 16), 5)


if __name__ == "__main__":
    sys.exit(run(globals()))
