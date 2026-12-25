"""
bench_faraday_module.py -- the built f_faraday in the live module bench (tasks.md T013): what the codebox bench cannot see, which
is everything the patcher does around the chain: load, Restart, the messages, the jolt, the sway's clock, the picture inlet.

Checked: with nothing connected a pattern stands two seconds after load and after Restart, at the default pitch; hz and note set the
wave count; amp 0 and note 0 go flat, and a new note brings the waves back; at full Sway the surface turns over; a picture places
the waves; two copies do not affect each other, and what one and two cost at 1080p.  Bypass is in tests/contracts/bench_modules.py.

Two seconds is 120 frames.  The solver counts a frame as its measured time, at most 1/30 s, so a bench running faster than 60 frames
a second gives it less than two seconds, never more than four.

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/faraday/bench_faraday_module.py
"""
GROUP = "regression"
ORDER = 192

import functools
import json
import sys

import numpy as np

import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
from faraday_mirror import cycles
from harness import check, note, run

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

N = 640                                     # vs_render's own size in bench_module.maxpat
BLACK = np.zeros((64, 64, 4), np.float32) + np.float32([0, 0, 0, 1])
STANDS, FLAT = .05, .01                     # contrast (standard deviation of the height outlet): visible, and gone


def two_copies():
    """Copy 1 gets the messages, copy 2 nothing; the height of each is captured, as 1 and 3."""
    w = mb.make_wrapper("f_faraday.maxpat", 1, 2)["patcher"]
    w["boxes"] += [
        {"box": {"id": "mod2", "maxclass": "bpatcher", "name": "f_faraday.maxpat", "numinlets": 2, "numoutlets": 2,
                 "varname": "bench_module2", "patching_rect": [500.0, 60.0, 300.0, 200.0]}},
        {"box": {"id": "sout3", "maxclass": "newobj", "text": "s bench_mout3", "numinlets": 1, "numoutlets": 0,
                 "patching_rect": [600.0, 280.0, 160.0, 22.0]}}]
    w["lines"].append({"patchline": {"source": ["mod2", 0], "destination": ["sout3", 0]}})
    return {"patcher": w}


def no_copy():
    """A plain cord, so the bench's own frame can be timed."""
    w = mb.make_wrapper("f_faraday.maxpat", 1, 1)["patcher"]
    w["boxes"] = [b for b in w["boxes"] if b["box"]["id"] in ("rin1", "sout1")]
    w["lines"] = [{"patchline": {"source": ["rin1", 0], "destination": ["sout1", 0]}}]
    return {"patcher": w}


def play(segments, wrapper=None, picture=None, restore=(), raw=False):
    """Segments: (messages, frames to wait, snapshot name or None), or the bench's own dicts.  Returns the bench's result if raw, else
    {snapshot: {outlet number from 1: array}}.  Inlet 1 is left unconnected unless there is a picture."""
    cr.ensure_bench()
    cr.refresh_file_db(1.0)
    q, d = bc.new_job("module", warmup=60, settle=6, timeout_ms=150000)
    inputs = [BLACK] if picture is None else [BLACK, picture]
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", [f"in{i + 1}.jxf" for i in range(len(inputs))]
    q["segments"] = [g if isinstance(g, dict) else dict(params=g[0], wait=g[1], **({"snap": g[2]} if g[2] else {})) for g in segments]
    q["restore"] = list(restore)
    for name, a in zip(q["inputs"], inputs):
        jxf.write_rgba(d / name, a)
    path = bc.BENCH_DIR / q["wrapper"]
    path.write_text(json.dumps(wrapper or mb.make_wrapper("f_faraday.maxpat", len(inputs), 2)))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"
    if raw:
        return r
    return {s: {k: jxf.read_rgba(d / f"{s}_out{k}.jxf").astype(np.float64) for k in ks} for s, ks in (r.get("outputs") or {}).items()}


def waves(h):
    """Waves across the frame: the mean distance from the center of the spectrum, weighted by power."""
    F = np.abs(np.fft.fft2(h - h.mean())) ** 2
    m = np.fft.fftfreq(len(h)) * len(h)
    return float((F * np.hypot(*np.meshgrid(m, m))).sum() / F.sum())


@functools.lru_cache(None)
def main_run():
    return play([([], 60, "load"),                          # 60 frames of warmup before it
                 ([["reset"]], 1, "cleared"), ([], 120, "restart"),
                 ([["hz", 440]], 150, "hz"), ([["note", 45]], 150, "note"),
                 ([["note", 0]], 150, "note_off"), ([["note", 45]], 120, "note_on"),
                 ([["amp", 0]], 150, "amp_off"), ([["amp", .6]], 120, "amp_on")])


def test_unconnected():
    out = main_run()
    for s in ("load", "restart"):
        h, v = out[s][1], out[s][2]
        note(f"{s}: contrast, waves", f"{h[..., 0].std():.3f}, {waves(h[..., 0]):.2f}")
        check(f"{s}: both outlets at the render size", float(h.shape[:2] != (N, N) or v.shape[:2] != (N, N)), 0)
        check(f"{s}: finite and inside 0 to 1", float(not np.isfinite([h, v]).all() or min(h.min(), v.min()) < 0 or max(h.max(), v.max()) > 1), 0)
        check(f"{s}: a pattern stands (.05 over its contrast)", STANDS / h[..., 0].std(), 1)
        check(f"{s}: the slope outlet shows it", STANDS / v[..., :2].std(), 1)
        check(f"{s}: waves across against 165 Hz", abs(waves(h[..., 0]) / cycles(165.) - 1), .1)
    # Restart clears the sheet and jolts it from flat: the mirror's contrast is .018 to .029 over the first six frames after that
    # (three seeds, 2026-12-24). A sheet not cleared reads .23, and one cleared with no jolt about 0.
    c = out["cleared"][1][..., 0].std()
    note("just after Restart: contrast", f"{c:.4f}")
    check("Restart: only the jolt is left", abs(c - .0235), .0065)


def test_messages():
    out = {s: o[1][..., 0] for s, o in main_run().items()}
    note("contrast", ", ".join(f"{s} {h.std():.4f}" for s, h in out.items()))
    for s, hz in (("hz", 440.), ("note", 110.), ("note_on", 110.), ("amp_on", 110.)):
        check(f"{s}: the waves stand", STANDS / out[s].std(), 1)
        check(f"{s}: waves across against {hz:g} Hz", abs(waves(out[s]) / cycles(hz) - 1), .1)
    check("note 0 goes flat", out["note_off"].std(), FLAT)
    check("amp 0 goes flat", out["amp_off"].std(), FLAT)


def test_full_sway_turns_it_over():
    """One sway a second, looked at 12 times over about 2 s: against the first strong look, a later one must be its opposite."""
    out = play([([["sway", 1], ["speed", 1]], 120, None)] + [([], 10, f"s{i}") for i in range(12)])
    h = [out[f"s{i}"][1][..., 0] - .5 for i in range(12)]
    ref = max(h, key=lambda a: a.std())
    c = [float((a * ref).sum() / (ref * ref).sum()) for a in h]
    note("height against the strongest look", " ".join(f"{x:+.2f}" for x in c))
    check("it turns over", min(c), -.5)


def test_picture_places_the_waves():
    pic = BLACK.copy()
    pic[:, 32:, :3] = 1
    h = play([([], 120, "a")], picture=pic)["a"][1][..., 0]
    left, right = h[:, 80:240].std(), h[:, 400:560].std()
    note("contrast under black, under white", f"{left:.4f}, {right:.4f}")
    check("waves under white", STANDS / right, 1)
    check("5 times fewer under black", 5 * left / right, 1)


def test_two_copies():
    a = play([([["amp", 0]], 180, "a")], two_copies())["a"]
    check("the silenced copy is flat", a[1][..., 0].std(), FLAT)
    check("the other still stands", STANDS / a[3][..., 0].std(), 1)


def test_cost_at_1080p():
    """T016: frame time of the whole patch with nothing holding it back, with no copy, one and two; then two copies asked for 60."""
    ms = {}
    for name, w, fps in (("no copy", no_copy(), 1000), ("one", None, 1000), ("two", two_copies(), 1000), ("two, asked for 60", two_copies(), 60)):
        r = play([dict(vsctl=[["dim", 1920, 1080], ["fps", fps]], params=[], wait=400)] + [dict(mark=f"t{k}", wait=120) for k in range(6)],
                 w, restore=[["fps", 60], ["dim", N, N]], raw=True)
        ms[name] = [(r[f"t{k + 1}"]["ms"] - r[f"t{k}"]["ms"]) / (r[f"t{k + 1}"]["frame"] - r[f"t{k}"]["frame"]) for k in range(5)]
        note(f"{name}: ms a frame, mean and worst window", (round(np.mean(ms[name]), 2), round(max(ms[name]), 2)))
    base = np.mean(ms["no copy"])
    note("what one and two copies add, ms a frame", [round(float(np.mean(ms[k]) - base), 2) for k in ("one", "two")])
    check("one copy adds at most 5 ms (NF-001)", np.mean(ms["one"]) - base, 5)
    check("two copies asked for 60: frames a second, short of 58", max(0, 58 - 1000 / np.mean(ms["two, asked for 60"])), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
