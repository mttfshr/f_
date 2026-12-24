"""
bench_branch_module.py -- the built f_branch in the live module bench (tasks.md T014): the script, its two meshes, their captures and the
readback together, which neither the codebox bench nor the offline tests can see.  640 x 640 render, and once 1280 x 720.

Checked: with nothing patched it draws and moves; the branches are as many and as gray as the exact drawing's; a dot sits on the end of
branches; a picture bright in one corner draws the tree to that corner and no other, with the flow pointing there (so nothing is flipped on
the way round), at both frame shapes; a new shape starts over; a black picture leaves only the root; root, cut and replant; the flash;
Gain; bypass stops the script; two copies do not affect each other; the script's time in Max.  Bypass pictures are in
tests/contracts/bench_modules.py.

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/branch/bench_branch_module.py
"""
GROUP = "regression"
ORDER = 190

import functools
import json
import re
import sys
import time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
import benchclient as bc
import branch_mirror as m
import jxf
import modulebench as mb
import paths as _paths
from gpu_sim import F32
from harness import check, note, run
from test_branch import saved

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

N = 640
MAXLOG = Path.home() / "Library/Application Support/Cycling '74/Max 9/Logs/Max.log"
BLACK = np.zeros((4, 4, 4), F32)
BRANCHES, TIPS, FLOW, FLASH = 1, 2, 3, 4       # the bench counts outlets from 1


def yes(cond):
    return 0.0 if cond else 1.0


def two_copies():
    """Copy 1 gets the messages, copy 2 nothing; outlet 0 of each is captured, as 1 and 3."""
    w = mb.make_wrapper("f_branch.maxpat", 2, 2)["patcher"]
    w["boxes"].append({"box": {"id": "mod2", "maxclass": "bpatcher", "name": "f_branch.maxpat", "numinlets": 2, "numoutlets": 4,
                               "varname": "bench_module2", "patching_rect": [500.0, 60.0, 300.0, 200.0]}})
    for k in (3, 4):
        w["boxes"].append({"box": {"id": f"sout{k}", "maxclass": "newobj", "text": f"s bench_mout{k}", "numinlets": 1, "numoutlets": 0,
                                   "patching_rect": [200.0 * k, 280.0, 95.0, 22.0]}})
        w["lines"].append({"patchline": {"source": ["mod2", k - 3], "destination": [f"sout{k}", 0]}})
    return {"patcher": w}


def play(segments, picture=None, wrapper=None, restore=(), raw=False):
    """Segments: (messages, frames to wait, snapshot name or None[, messages to vs_render]), or the bench's own dicts.  Returns the bench's result if raw, else {snapshot: {outlet number from 1: array}}."""
    cr.ensure_bench()
    cr.refresh_file_db(1.0)
    q, d = bc.new_job("module", warmup=30, settle=6, timeout_ms=120000)
    images = [BLACK] + ([] if picture is None else [picture])
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", [f"in{i + 1}.jxf" for i in range(len(images))]
    q["segments"] = [s if isinstance(s, dict) else dict(params=s[0], wait=s[1], **({"snap": s[2]} if s[2] else {}), **({"vsctl": s[3]} if len(s) > 3 else {})) for s in segments]
    q["restore"] = list(restore)
    for name, im in zip(q["inputs"], images):
        jxf.write_rgba(d / name, np.asarray(im, F32))
    path = bc.BENCH_DIR / q["wrapper"]
    path.write_text(json.dumps(wrapper or mb.make_wrapper("f_branch.maxpat", 2, 4)))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"
    if raw:
        return r
    return {s: {k: jxf.read_rgba(d / f"{s}_out{k}.jxf").astype(np.float64) for k in ks} for s, ks in (r.get("outputs") or {}).items()}


def drawn(shot, k=BRANCHES):
    return shot[k][..., 0]


def vec(shot):
    return (shot[FLOW][..., :2] - .5) * 2


def corner(h, w, down, right):
    im = np.zeros((h, w, 4), F32); im[..., 3] = 1
    im[(slice(h // 2, h) if down else slice(0, h // 2)), (slice(w // 2, w) if right else slice(0, w // 2)), :3] = 1
    return im


def quarters(v):
    h, w = v.shape[0] // 2, v.shape[1] // 2
    return dict(tl=v[:h - 20, :w - 20].mean(), tr=v[:h - 20, w + 20:].mean(), bl=v[h + 20:, :w - 20].mean(), br=v[h + 20:, w + 20:].mean())


@functools.lru_cache(None)
def main_run():
    return play([([], 300, "a"), ([], 120, "b"), ([], 480, "c"), ([["restart"]], 240, "restarted")])


def test_unconnected():
    out = main_run()
    for s, shot in out.items():
        note(f"{s}: share of the frame with branches, with tips, with flash", [round(float((drawn(shot, k) > .05).mean()), 4) for k in (BRANCHES, TIPS, FLASH)])
        check(f"{s}: branches (0 = yes)", yes(drawn(shot).mean() > .002), 0)
        check(f"{s}: tips (0 = yes)", yes(drawn(shot, TIPS).max() > .5), 0)
    for s, shot in out.items():
        check(f"{s}: whiskers in the flow, share (.02 to .03 before mesh.tuck, 2026-12-23)", m.whiskers(vec(shot)), .008)
    check("it moves: 2 s apart (0 = yes)", yes(np.abs(drawn(out["a"]) - drawn(out["b"])).mean() / drawn(out["a"]).mean() > .1), 0)


def test_branches_as_the_exact_drawing():
    """Other points than offline, so only amounts can be compared: three offline trees at the same moment give the spread."""
    want, share = [], lambda v: ((v > .02).mean(), v[v > .02].mean())
    for s in (1, 2, 3):
        S = saved(clip=None, aspect=1, secs=5.5, seed=s)[0]
        y, x = np.mgrid[0:N, 0:N]
        v = np.zeros((N, N))
        for x0, y0, x1, y1, r0, r1, own, _ in S.astype(float) * np.r_[np.full(6, N / m.H), 1, 1]:
            r = max(r0, r1) + 1
            j0, j1, i0, i1 = max(0, int(min(y0, y1) - r)), int(max(y0, y1) + r) + 2, max(0, int(min(x0, x1) - r)), int(max(x0, x1) + r) + 2
            py, px = y[j0:j1, i0:i1] + .5, x[j0:j1, i0:i1] + .5
            dx, dy = x1 - x0, y1 - y0
            t = np.clip(((px - x0) * dx + (py - y0) * dy) / max(dx * dx + dy * dy, 1e-9), 0, 1)
            q = own * np.clip(.5 - np.hypot(px - x0 - t * dx, py - y0 - t * dy) + r0 + (r1 - r0) * t, 0, 1)
            v[j0:j1, i0:i1] = np.maximum(v[j0:j1, i0:i1], q)
        want.append(share(v))
    got = share(drawn(main_run()["a"]))
    note("offline: share of the frame drawn, its mean brightness", np.round(want, 4).tolist())
    note("in Max", np.round(got, 4).tolist())
    for k, name in enumerate(("share drawn", "brightness")):
        check(f"{name}, off by", abs(got[k] / np.mean([q[k] for q in want]) - 1), .3)


def test_dots_sit_on_branches():
    """The middle of a dot is the end of a branch: a flip of one mesh against the other would part them."""
    out = main_run()["c"]
    t, v = drawn(out, TIPS), drawn(out)
    near = np.max([np.roll(v, (i, j), (0, 1)) for i in range(-2, 3) for j in range(-2, 3)], 0)
    on = t > .97 * np.max([np.roll(t, (i, j), (0, 1)) for i in range(-4, 5) for j in range(-4, 5)], 0)
    on &= t > .35
    note("dots' middles, pixels", int(on.sum()))
    check("middles found (0 = yes)", yes(on.sum() > 20), 0)
    check("with no branch within 2 pixels, share", (near[on] < .1).mean(), .05)


def aimed(out, tl, name):
    v, q = drawn(out), quarters(drawn(out))
    note(f"{name}: branches by quarter", {k: round(float(x), 4) for k, x in q.items()})
    other = "tr" if tl == "tl" else "tl"
    check(f"{name}: the bright quarter is full (0 = yes)", yes(q[tl] > .01), 0)
    check(f"{name}: the other top quarter, share of it", q[other] / q[tl], .05)
    f = vec(out)
    h, w = v.shape
    low = f[h // 2 + 20:h - 40]
    on = np.hypot(low[..., 0], low[..., 1]) > .3
    note(f"{name}: flow on the trunk, right and down", np.round(low[on].mean(0), 3).tolist())
    check(f"{name}: the trunk's flow points up and toward the light (0 = yes)", yes(low[on][:, 1].mean() < -.1 and low[on][:, 0].mean() * (1 if tl == "tr" else -1) > .1), 0)


def test_a_picture_leads_it():
    for right, tl in ((0, "tl"), (1, "tr")):
        out = play([([], 400, "a"), ([["gain", -1]], 20, "minus")], corner(N, N, 0, right))
        aimed(out["a"], tl, f"640 x 640, bright {tl}")
        check("Gain -1 is the opposite", np.abs(vec(out["a"]) + vec(out["minus"])).max(), .02)
        check("settled under a still picture: flash", drawn(out["minus"], FLASH).max(), .02)


def test_another_frame_shape():
    """The script sets the picture stage's size: with its old one the tree would still go to the right quarter, so the size of the outlets and
    the tree's shape are what this shows, and that it starts over."""
    try:
        out = play([([], 300, "before"), ([], 4, "changed", [["dim", 1280, 720]]), ([], 400, "after")], corner(720, 1280, 0, 1), restore=[["dim", N, N]])
    finally:
        time.sleep(.5)
    for k in (BRANCHES, TIPS, FLOW, FLASH):
        check(f"outlet {k - 1} is 1280 x 720 (0 = yes)", yes(out["after"][k].shape[:2] == (720, 1280)), 0)
    a, b = (float((drawn(out[s]) > .05).sum()) for s in ("changed", "after"))
    note("pixels drawn 4 frames after the change, and later", (a, b))
    check("it started over (0 = yes)", yes(a < .3 * b), 0)
    aimed(out["after"], "tr", "1280 x 720")


def test_dark_leaves_the_root():
    """Lights first, then a black picture is what a patched inlet gives."""
    im = np.zeros((N, N, 4), F32); im[..., 3] = 1
    v = drawn(play([([], 300, "a")], im)["a"])
    y, x = np.nonzero(v > .05)
    note("pixels left, and their middle", (len(y), round(float(x.mean()), 1) if len(y) else None, round(float(y.mean()), 1) if len(y) else None))
    check("only a dot (0 = yes)", yes(0 < len(y) < 30), 0)
    check("its distance from the root's place, pixels", np.hypot(x.mean() + .5 - .5 * N, y.mean() + .5 - .99 * N) if len(y) else 99, 2)


def near_a_branch(v, r=12):
    """True within r pixels of anything drawn"""
    on, out = v > .1, np.zeros(v.shape, bool)
    for i in range(-r, r + 1):
        for j in range(-r, r + 1):
            if i * i + j * j <= r * r:
                out |= np.roll(on, (i, j), (0, 1))
    return out


def away(v, x, y=.99):
    """Pixels from a place in the frame to the nearest thing drawn.  Not the middle of the lowest rows: a dragged trunk trails at a shallow
    angle, which put that middle 32 pixels from a root that was in place (2026-12-23)."""
    j, i = np.nonzero(v > .1)
    return float(np.hypot(i + .5 - x * N, j + .5 - y * N).min()) if len(i) else 999.


def test_root_cut_and_replant():
    out = play([([], 400, "a"), ([["root", .8, .99]], 60, "dragged"), ([], 240, "settled"), ([["cut", .8, .93]], 6, "cut"), ([], 114, "again"), ([], 126, None), ([["replant", .15, .99]], 200, "replanted"), ([["cut"]], 6, "cut2")], corner(N, N, 0, 0))
    for s, now, was in (("a", .5, .8), ("dragged", .8, .5), ("replanted", .15, .8)):
        check(f"{s}: from the root's place to the nearest branch, pixels", away(drawn(out[s]), now), 2)
        check(f"{s}: nothing stands at {was} (0 = yes)", yes(away(drawn(out[s]), was) > 20), 0)
    check("flash after a cut, by then regrowing (0 = yes)", yes(drawn(out["cut"], FLASH).max() > .5), 0)
    n = {s: int((drawn(v, TIPS) > .35).sum()) for s, v in out.items()}
    note("pixels in tips", n)
    check("cut near the root: tips left, share", n["cut"] / n["settled"], .3)
    lit = {s: float(near_a_branch(drawn(v))[:N // 2, :N // 2].mean()) for s, v in out.items()}
    note("share of the lit quarter within 12 pixels of a branch", {s: round(q, 3) for s, q in lit.items()})
    check("2 s after the cut, share of the light reached, short of .7 (spec.md, US2)", max(0, .7 - lit["again"]), 0)      # by then the cut pieces have faded
    check("cut with no place: tips fewer (0 = yes)", yes(n["cut2"] < n["replanted"]), 0)


def timed(segments, **k):
    """Runs the job and returns the script's own lines from Max's log: (growth, drawing, slowest call) in ms, one per 5 s"""
    start = MAXLOG.stat().st_size
    out = play(segments, **k)
    time.sleep(.5)
    with open(MAXLOG, "rb") as f:
        f.seek(start)
        text = f.read().decode("utf8", "replace")
    return out, [tuple(map(float, q)) for q in re.findall(r"\] ms ([\d.e-]+) ([\d.e-]+) ([\d.e-]+)", text)]


def test_script_time():
    """NF-001, 4 ms, growth and drawing together, at the defaults: 25 s with a restart in it.  The full-frame picture near the cap is noted."""
    _, ms = timed([([["timing", 1]], 700, None), ([["restart"]], 900, None), ([["timing", 0]], 5, None)])
    note("unconnected, ms per frame: growth, drawing, slowest call", ms)
    check("windows logged, at least four (0 = yes)", yes(len(ms) >= 4), 0)
    check("slowest window, ms", max((a + b for a, b, _ in ms), default=99), 4)
    im = np.ones((N, N, 4), F32)
    _, ms = timed([([["timing", 1], ["density", 1], ["level", 0]], 1000, None), ([["timing", 0]], 5, None)], picture=im)
    note("a white picture, Density 1, ms per frame: growth, drawing, slowest call", ms)


def test_bypass_stops_the_script():
    def lines(on):
        r = mb.bench_eval(f'(function () {{ var j = bypassJsui(); j.message("int", {on}); return !!j; }})()')
        assert r.get("ok") and r["value"], r
        start = MAXLOG.stat().st_size
        time.sleep(12)
        with open(MAXLOG, "rb") as f:
            f.seek(start)
            return len(re.findall(rb"\] ms [\d.e-]+ [\d.e-]+ [\d.e-]+", f.read()))
    play([([["timing", 1]], 60, None)])
    off, on = lines(1), lines(0)
    note("timing lines in 12 s: bypassed, running", (off, on))
    check("bypassed", off, 0)
    check("running again (0 = yes)", yes(on >= 1), 0)


def test_two_copies():
    out = play([([["level", .9], ["linger", 0], ["density", .05]], 300, "two")], wrapper=two_copies())["two"]
    a, b = ((drawn(out, k) > .05).mean() for k in (1, 3))
    note("share drawn: copy 1 at Level .9 and Density .05, copy 2 at the defaults", (round(float(a), 4), round(float(b), 4)))
    check("copy 2 is untouched (0 = yes)", yes(b > 1.5 * a and b > .004), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
