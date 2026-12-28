"""
bench_rain_module.py -- the built f_rain in the live module bench (tasks.md T016): the script, its two meshes, their captures, the readback and
the order of a frame together, which neither the codebox bench nor the offline tests can see.  640 x 640 render, and once 1280 x 720.

Checked: one placed drop has the place, height and size the formulas give (so the bump texture's planes are in the right order and nothing is
flipped); outlet 0 is the mirror's picture through the water's height; steady rain covers what it does offline; a running drop and a wind show in
the field, on the drop and the right way; Gain; the steering picture, from inlet 0 and from inlet 1 over it; finger; Clear; a new frame shape;
bypass stops the script; two copies do not affect each other; the script's time in Max; the whole module's cost at 1080p.
The height has no outlet (D10): these run a copy built from the same definition with the height on outlet 1.  The landings run the shipped module.
Bypass pictures are in tests/contracts/bench_modules.py.

Needs Max with tests/bench/bench_module.maxpat able to open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/rain/bench_rain_module.py
"""
GROUP = "regression"
ORDER = 191

import functools
import json
import re
import sys
import time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
import rain_mirror as m
from gpu_sim import F32
from harness import check, note, run
from test_rain import comet_capture, saved

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402
sys.path.insert(0, str(_paths.REPO / "build"))
import build_patcher                        # noqa: E402

N, RC = 640, .024
MAXLOG = Path.home() / "Library/Application Support/Cycling '74/Max 9/Logs/Max.log"
BLACK = np.zeros((4, 4, 4), F32)
SEEN, WATER, LANDINGS, MOTION = 1, 2, 2, 3                  # the bench counts outlets from 1
STILL = [["rain", 0], ["dry", 0], ["clear"]]   # an empty pane that stays empty


def yes(cond):
    return 0.0 if cond else 1.0


def with_height(name):
    """f_rain as its definition builds it, but for one wire: the water's height goes to outlet 1"""
    d = build_patcher.load_definition(_paths.REPO / "src/f_rain/definition.py")
    d["outlet_source"][1] = ["water", 0]
    (bc.BENCH_DIR / name).write_text(json.dumps(build_patcher.build(d, side_files={})))


def wrapper(copies, taps, module):
    """The bench catches four outlets; taps names the module's, from 0.  Copy 1 gets the messages; copy 2 only the picture, and its water is captured as outlet 4.  With none, a plain cord keeps the first outlet fed"""
    w = mb.make_wrapper(module, 2, 5)["patcher"]
    for k, outlet in enumerate(taps):
        next(l for l in w["lines"] if l["patchline"]["destination"][0] == f"sout{k + 1}")["patchline"]["source"] = ["mod", outlet]
    if copies == 0:
        w["boxes"] = [b for b in w["boxes"] if b["box"]["id"] in ("rin1", "sout1")]
        w["lines"] = [{"patchline": {"source": ["rin1", 0], "destination": ["sout1", 0]}}]
    if copies == 2:
        w["boxes"] = [b for b in w["boxes"] if b["box"]["id"] != "sout4"]
        w["lines"] = [l for l in w["lines"] if l["patchline"]["destination"][0] != "sout4"]
        w["boxes"] += [{"box": {"id": "mod2", "maxclass": "bpatcher", "name": module, "numinlets": 2, "numoutlets": 5, "varname": "bench_module2", "patching_rect": [500.0, 60.0, 300.0, 200.0]}},
                       {"box": {"id": "sout4", "maxclass": "newobj", "text": "s bench_mout4", "numinlets": 1, "numoutlets": 0, "patching_rect": [420.0, 280.0, 95.0, 22.0]}}]
        w["lines"].append({"patchline": {"source": ["mod2", 1], "destination": ["sout4", 0]}})
    return {"patcher": w}


def play(segments, picture=None, steering=None, copies=1, restore=(), raw=False, taps=(0, 1, 2, 3), shipped=False):
    """Segments: (messages, frames to wait, snapshot name or None[, messages to vs_render]), or the bench's own dicts.  Returns the bench's result if raw, else {snapshot: {outlet number from 1: array}}."""
    cr.ensure_bench()
    cr.refresh_file_db(1.0)
    q, d = bc.new_job("module", warmup=30, settle=6, timeout_ms=150000)
    images = [BLACK if picture is None else picture] + ([] if steering is None else [steering])
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", [f"in{i + 1}.jxf" for i in range(len(images))]
    q["segments"] = [s if isinstance(s, dict) else dict(params=s[0], wait=s[1], **({"snap": s[2]} if s[2] else {}), **({"vsctl": s[3]} if len(s) > 3 else {})) for s in segments]
    q["restore"] = list(restore)
    for name, im in zip(q["inputs"], images):
        jxf.write_rgba(d / name, np.asarray(im, F32))
    path = bc.BENCH_DIR / q["wrapper"]
    module = "f_rain.maxpat" if shipped else f"mjob_{q['id']}_height.maxpat"
    if not shipped:
        with_height(module)
        cr.refresh_file_db(1.0, new_files=True)          # or Max does not find it
    path.write_text(json.dumps(wrapper(copies, taps, module)))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old.name not in (path.name, module):
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"
    shots = {s: {k: jxf.read_rgba(d / f"{s}_out{k}.jxf").astype(np.float64) for k in ks} for s, ks in (r.get("outputs") or {}).items()}
    return (r, shots) if raw else shots


def water(shot):
    return shot[WATER][..., 0]


def field(shot):
    return (shot[MOTION][..., :2] - .5) * 2


def scene(h, w):
    """Blocks, stripes and soft patches: nothing repeats, so a shifted or stale picture shows"""
    rng = np.random.default_rng(4)
    im = np.ones((h, w, 4), F32)
    for n, amount in ((8, .5), (40, .3), (160, .2)):
        g = rng.random((n, n, 3))
        im[..., :3] = im[..., :3] * (n != 8) + amount * g[np.arange(h) * n // h][:, np.arange(w) * n // w]
    return im


def corner(down, right):
    im = np.zeros((N, N, 4), F32); im[..., 3] = 1
    im[(slice(N // 2, N) if down else slice(0, N // 2)), (slice(N // 2, N) if right else slice(0, N // 2)), :3] = 1
    return im


def test_one_placed_drop():
    """Small and gripped, so it stands and is nearly round: its height is its radius r and it covers pi r^2.  With the bump's red and blue planes
    swapped it would cover 1.5 times that."""
    s, r = .6, RC * .6
    out = play([(STILL + [["grip", 4]], 10, "empty"), ([["drop", .3, .2, s]], 20, "a")])
    check("an empty pane holds no water", water(out["empty"]).max(), 0)
    check("an empty pane does not move", np.abs(field(out["empty"])).max(), 0)
    z = water(out["a"])
    j, i = np.nonzero(z > 0)
    check("no water at all (0 = there is)", yes(len(i) > 0), 0)
    if not len(i):
        return
    note("middle, height over r, area over pi r^2", (round(i.mean() / N, 4), round(j.mean() / N, 4), round(z.max() / r, 3), round(len(i) / N ** 2 / np.pi / r ** 2, 3)))
    check("its middle, off by, pixels", np.hypot(i.mean() + .5 - .3 * N, j.mean() + .5 - .2 * N), 3)
    check("height over its radius, off by", abs(z.max() / r - 1), .1)
    check("area over pi r^2, off by", abs(len(i) / N ** 2 / np.pi / r ** 2 - 1), .2)
    check("a standing drop has no motion", np.abs(field(out["a"])).max(), 0)


@functools.lru_cache(None)
def steady():
    im = scene(N, N)
    return im, play([([], 900, "a"), ([], 6, "b"), ([["lens", 3], ["edge", 1]], 6, "strong"), ([["gain", -1]], 6, "minus"), ([["gain", 0]], 6, "none"), ([["clear"], ["rain", 0]], 3, "clear")], im)


def test_picture_is_seen_through_this_water():
    """Outlet 0 against the mirror, given the water on outlet 1 of the same snapshot.  Water of another frame, a copy of the wrong size or a
    late picture would part them."""
    im, out = steady()
    for s, lens, edge in (("a", 1, .5), ("strong", 3, 1)):
        off = np.abs(out[s][SEEN] - m.look(im, water(out[s]), lens, edge)).max(-1)
        note(f"{s}: worst, share off by over .01, share changed by the water", (round(float(off.max()), 4), round(float((off > .01).mean()), 5), round(float((np.abs(out[s][SEEN] - im).max(-1) > .01).mean()), 3)))
        check(f"{s}: off by more than .01, share", (off > .01).mean(), 2e-3)


def test_steady_rain_as_offline():
    """Other drops than offline, so amounts: four offline panes give the spread."""
    share = lambda z: float((z > 0).mean())
    want, got = [share(saved(h=N, aspect=1, secs=15.5, seed=k)["z"]) for k in (1, 2, 3, 4)], [share(water(steady()[1][s])) for s in ("a", "b")]
    note("share of the frame under water: offline, in Max", ([round(q, 3) for q in want], [round(q, 3) for q in got]))
    check("off by, of the offline mean", abs(np.mean(got) / np.mean(want) - 1), .3)
    a, b = (water(steady()[1][s]) for s in ("a", "b"))
    check("it moves: 0.1 s apart (0 = yes)", yes(np.abs(a - b).max() > .002), 0)


def test_field_and_gain():
    _, out = steady()
    f = {s: field(out[s]) for s in ("a", "minus", "none")}
    note("share of the frame moving, mean right and down", (round(float((np.hypot(*np.moveaxis(f["a"], -1, 0)) > .02).mean()), 3), f["a"].mean((0, 1)).round(4).tolist()))
    check("the rain runs down (0 = yes)", yes(f["a"][..., 1].mean() > .001), 0)
    check("Gain -1 points up (0 = yes)", yes(f["minus"][..., 1].mean() < -.001), 0)
    check("Gain 0", np.abs(f["none"]).max(), 0)
    check("blue .5, alpha 1", max(np.abs(out["a"][MOTION][..., 2] - .5).max(), np.abs(out["a"][MOTION][..., 3] - 1).max()), 0)


def test_landings():
    """Outlet 1 of the shipped module: a dot where a drop is placed, 3 of its radii wide, gone within .25 s, and no motion under it; then the rain's."""
    out = play([(STILL + [["grip", 4]], 10, "empty"), ([["drop", .3, .2, .8]], 3, "new"), ([], 40, "old"), ([["rain", 250]], 120, "rain")], shipped=True)
    dot = {s: out[s][LANDINGS][..., 0] for s in out}
    check("an empty pane shows none", dot["empty"].max(), 0)
    j, i = np.nonzero(dot["new"] > 0)
    check("no dot (0 = there is)", yes(len(i) > 0), 0)
    note("middle, brightest, radius over the drop's", (round(i.mean() / N, 4), round(j.mean() / N, 4), round(dot["new"].max(), 3), round(np.sqrt(len(i) / np.pi) / N / (RC * .8), 3)))
    check("its middle, off by, pixels", np.hypot(i.mean() + .5 - .3 * N, j.mean() + .5 - .2 * N), 2)
    check("its radius over the drop's, off 3 by", abs(np.sqrt(len(i) / np.pi) / N / (RC * .8) - 3), .1)
    check("brightness, short of .4", max(0, .4 - dot["new"].max()), 0)
    check("a landing is not motion", np.abs(field(out["new"])).max(), 0)
    check("gone 40 frames later", dot["old"].max(), 0)
    want = (m.landings(comet_capture(saved(h=N, aspect=1, secs=15.5)))[..., 0] > .01).mean()
    note("share of the frame lit by the rain: offline, in Max", (float(want), float((dot["rain"] > .01).mean())))
    check("off by, of the offline share", abs((dot["rain"] > .01).mean() / want - 1), .5)


def test_clear():
    _, out = steady()
    a, b = water(out["strong"]).sum(), water(out["clear"]).sum()
    check("water left, share", b / a, .02)


def test_a_running_drop_shows_in_the_field():
    for name, wind in (("no wind", 0), ("wind right", 3), ("wind left", -3)):
        shot = play([(STILL + [["wind", wind]], 10, None), ([["drop", .5, .3, 1.6]], 40, "a")])["a"]
        z, f = water(shot), field(shot)
        size = np.hypot(f[..., 0], f[..., 1])
        check(f"{name}: nothing moves (0 = it does)", yes(size.max() > .2), 0)
        j, i = np.unravel_index(np.argmax(z), z.shape)
        v = f[j, i]
        note(f"{name}: the drop at, field on it (right, down)", ((round(i / N, 3), round(j / N, 3)), v.round(3).tolist()))
        check(f"{name}: field on the drop, short of .2 long", max(0, .2 - np.hypot(*v)), 0)
        check(f"{name}: it points the way the drop went (0 = yes)", yes(v[1] > 0 and (v[0] * wind > 0 if wind else abs(v[0]) < v[1])), 0)
        went = np.array([(i + .5) / N - .5, (j + .5) / N - .3])
        check(f"{name}: the drop went that way too, cosine short of .8", max(0, .8 - went @ v / np.hypot(*went) / np.hypot(*v)), 0)


def test_a_picture_steers():
    k = [(STILL + [["land", 1], ["grip", 4]], 30, None), ([["rain", 600]], 240, "a")]
    def quarters(z):
        h = N // 2
        return dict(tl=z[:h, :h].sum(), tr=z[:h, h:].sum(), bl=z[h:, :h].sum(), br=z[h:, h:].sum())
    for name, want, images in (("inlet 0, top right", "tr", (corner(0, 1), None)), ("inlet 0, bottom left", "bl", (corner(1, 0), None)), ("inlet 1 over inlet 0", "tl", (corner(1, 1), corner(0, 0)))):
        q = quarters(water(play(k, *images)["a"]))
        total = sum(q.values())
        note(f"{name}: share of the water by quarter", {a: round(float(b / total), 3) for a, b in q.items()})
        check(f"{name}: the bright quarter's share, short of .7", max(0, .7 - q[want] / total), 0)


def test_finger():
    """Grip 4 while it wipes: the finger lets water go along both its edges, and at the usual grip a drop from the upper one can run down through the
    strip before it is looked at (seen 2026-12-23: 80% left by that one drop)."""
    path = [([["finger", x, .5]], 3, None) for x in np.linspace(.15, .85, 12).round(3).tolist()]
    out = play([([], 600, None), ([["grip", 4]], 20, "before")] + path + [([], 1, "wiped"), ([["lift"]], 5, None)])
    strip = lambda s: water(out[s])[int(.46 * N):int(.54 * N), int(.2 * N):int(.8 * N)].mean()
    note("mean height in the strip before and after", (strip("before"), strip("wiped")))
    check("water left in the strip, share", strip("wiped") / strip("before"), .35)


def test_another_frame_shape():
    im = scene(720, 1280)
    try:
        out = play([([], 400, "before"), ([], 4, "changed", [["dim", 1280, 720]]), ([], 500, "after"), (STILL + [["grip", 4]], 5, None), ([["drop", .8, .25, .8]], 20, "drop")], im, restore=[["dim", N, N]])
    finally:
        time.sleep(.5)
    for k in (SEEN, WATER, MOTION):
        check(f"outlet {k - 1} is 1280 x 720 (0 = yes)", yes(out["after"][k].shape[:2] == (720, 1280)), 0)
    a, b = ((water(out[s]) > 0).mean() for s in ("changed", "after"))
    note("share under water 4 frames after the change, and later", (a, b))
    check("it started over (0 = yes)", yes(a < .3 * b), 0)
    off = np.abs(out["after"][SEEN] - m.look(im, water(out["after"]), 1, .5)).max(-1)
    check("the picture off by more than .01, share", (off > .01).mean(), 2e-3)
    j, i = np.nonzero(water(out["drop"]) > 0)
    check("no drop (0 = there is)", yes(len(i) > 0), 0)
    if len(i):
        check("a placed drop's middle, off by, pixels", np.hypot(i.mean() + .5 - .8 * 1280, j.mean() + .5 - .25 * 720), 4)
        check("as wide as high, off by", abs(np.ptp(i) / np.ptp(j) - 1), .25)


def test_two_copies():
    two = play([([], 300, None), (STILL, 10, "two")], copies=2)["two"]
    a, b = ((two[k][..., 0] > 0).mean() for k in (WATER, 4))
    note("share under water: copy 1 cleared, copy 2 not", (float(a), float(b)))
    check("copy 1 is clear", a, .005)
    check("copy 2 is untouched (0 = yes)", yes(b > .05), 0)


def log_during(work):
    """What `work` returns, and the script's own lines in Max's log meanwhile: (moving the drops, drawing, slowest call) in ms, one per 5 s"""
    start = MAXLOG.stat().st_size
    out = work()
    time.sleep(.5)
    with open(MAXLOG, "rb") as f:
        f.seek(start)
        text = f.read().decode("utf8", "replace")
    return out, [tuple(map(float, q)) for q in re.findall(r"\] ms ([\d.e-]+) ([\d.e-]+) ([\d.e-]+)", text)]


def test_script_time():
    """NF-001, 3 ms, moving and drawing together, at the defaults.  Rain at full is noted."""
    for name, set_, limit in (("defaults", [], 3), ("Rain 1000, a long gust", [["rain", 1000], ["gust", 3, 20]], None)):
        _, ms = log_during(lambda: play([(set_ + [["timing", 1]], 1600, None), ([["timing", 0]], 5, None)]))
        note(f"{name}, ms per frame: moving, drawing, slowest call", ms)
        check(f"{name}: windows logged, at least four (0 = yes)", yes(len(ms) >= 4), 0)
        if limit:
            check("slowest window, ms", max((a + b for a, b, _ in ms), default=99), limit)


def test_bypass_stops_the_script():
    def lines(on):
        r = mb.bench_eval(f'(function () {{ var j = bypassJsui(); j.message("int", {on}); return !!j; }})()')
        assert r.get("ok") and r["value"], r
        return len(log_during(lambda: time.sleep(12))[1])
    play([([["timing", 1]], 60, None)])
    off, on = lines(1), lines(0)
    note("timing lines in 12 s: bypassed, running", (off, on))
    check("bypassed", off, 0)
    check("running again (0 = yes)", yes(on >= 1), 0)


def test_cost_at_1080p():
    """Frame time of the whole patch with nothing holding it back, with no copy and with one, then whether one holds 60.  A record but for the last.
    Outlets 0, 1, 3 and 4 are taken off, and the last run ends with a picture of each: 3 and 4 against the mirror, given that frame's water."""
    windows, im, ms = 5, scene(1080, 1920), {}
    for name, copies, fps, set_ in (("no copy, unheld", 0, 1000, []), ("one, unheld", 1, 1000, []), ("one, Rain 1000 and wind, unheld", 1, 1000, [["rain", 1000], ["wind", 1.5]]), ("one, asked for 60", 1, 60, [["mix", 40]])):
        segments = [dict(vsctl=[["dim", 1920, 1080], ["fps", fps]], params=set_, wait=600)] + [dict(mark=f"t{k}", wait=120) for k in range(windows + 1)] + ([([], 6, "end")] if fps == 60 else [])
        r, shots = play(segments, im, copies=copies, restore=[["fps", 60], ["dim", N, N]], raw=True, taps=(0, 1, 3, 4))
        ms[name] = [(r[f"t{k + 1}"]["ms"] - r[f"t{k}"]["ms"]) / (r[f"t{k + 1}"]["frame"] - r[f"t{k}"]["frame"]) for k in range(windows)]
        note(f"{name}: ms a frame, mean and worst window", (round(np.mean(ms[name]), 2), round(max(ms[name]), 2)))
    base = np.mean(ms["no copy, unheld"])
    note("what a copy adds, ms a frame: defaults, Rain 1000 and wind", [round(float(np.mean(ms[k]) - base), 2) for k in ("one, unheld", "one, Rain 1000 and wind, unheld")])
    end = shots["end"]
    want = m.look3(im, water(end), mix=40)
    note("share of the frame under water", round(float((water(end) > 0).mean()), 3))
    for name, tap, w in (("outlet 0", 1, want[0]), ("outlet 3 at Mix 40", 3, want[1]), ("outlet 4", 4, want[2])):
        check(f"{name} against the mirror: off by more than .01, share", (np.abs(end[tap] - w).max(-1) > .01).mean(), 2e-3)
    check("one, asked for 60: frames a second, short of 58", max(0, 58 - 1000 / np.mean(ms["one, asked for 60"])), 0)


def test_two_copies_at_1080p():
    """T020: frame rate with two copies at the defaults, and the first one's script time.  A record: no limit was set for two."""
    segments = [dict(vsctl=[["dim", 1920, 1080], ["fps", 60]], params=[["timing", 1]], wait=600)] + [dict(mark=f"t{k}", wait=240) for k in range(6)]
    (r, _), ms = log_during(lambda: play(segments, scene(1080, 1920), copies=2, restore=[["fps", 60], ["dim", N, N]], raw=True))
    frames = [(r[f"t{k + 1}"]["ms"] - r[f"t{k}"]["ms"]) / (r[f"t{k + 1}"]["frame"] - r[f"t{k}"]["frame"]) for k in range(5)]
    note("two copies, asked for 60: ms a frame, mean and worst window; frames a second", (round(np.mean(frames), 2), round(max(frames), 2), round(1000 / np.mean(frames), 1)))
    note("script of one of them, ms per frame: moving, drawing, slowest call", ms)
    check("script, slowest window, ms (NF-001)", max((a + b for a, b, _ in ms), default=99), 3)


if __name__ == "__main__":
    sys.exit(run(globals()))
