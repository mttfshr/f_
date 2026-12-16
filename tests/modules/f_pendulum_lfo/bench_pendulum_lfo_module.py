"""
bench_pendulum_lfo_module.py -- f_pendulum_lfo T024: the shipped patcher in the live module bench. The Node check (test_pendulum_lfo_engine.py) covers the
engine's math; this file covers what only Max can: that the patcher loads clean, `r draw` ticks the engine, the four sources reach the 1x1 float32 texture in
the right planes (R G B A = angle 1, angle 2, speed 1, speed 2: the ARGB cell is written alpha first), the gray texture on outlet 1 carries the `source` menu's value (R = G = B, alpha 1), outlet 2 (a list of the same four values) agrees with the color texture, the
window and bipolar reach both outlets (negatives survive float32), `restart` returns to the start angles, `bypass` holds, and the panel's echo loop ends
(a theta message echoes `energy` into its dial, which sends it back; the engine must ignore it).

Written offline by Claude 2026-12-15 on the pattern of tests/modules/f_lfo/bench_lfo_module.py (whose first-run findings are in its docstring and are
assumed to carry over: the 1x1 capture goes through a `jit.gl.slab @dim 4 4` and reads back flat; the float outlet is made into a texture in the wrapper).
**Not run yet** (needs Matt's go, Max foreground).

Static rows use `speed 0`, so the state is the start angles and the values do not depend on timing. With theta1 90 and theta2 -90 degrees:
angle sources (sin map) 1 and 0, speed sources 0.5 and 0.5. Wrapped map: 0.25 and 0.75.

Asserted:
  - loads with no Max errors; snapshots are 4 x 4 float32, every texel equal
  - the color texture's planes for the static start, the wrapped map, depth / offset, bipolar; the list outlet equals them (the wrapper turns the list into the same ARGB cell); the gray texture for each `source`
  - running at the default energy and speed: the angle moves between snapshots; the list outlet equals the color texture's four planes (loose bound: one gate apart)
  - `speed 0` then `restart`: back to the default start (both angles 0.9, speeds 0.5)
  - `bypass 1` holds the output (the capture before and twice while held are identical), `bypass 0` resumes
  - the echo loop ends: from the default start, `theta1 90` leaves theta2 at its start (B stays 0.9)
Display, pill, presets and the echo into the panel's number boxes are not covered (Matt's looks).

Needs Max with tests/bench/bench_module.maxpat open (Vsynth performance patches closed).
Run:  tests/bench.sh -q tests/modules/f_pendulum_lfo/bench_pendulum_lfo_module.py
"""
GROUP = "regression"
ORDER = 197            # integers only

import paths as _paths
import json
import sys

import numpy as np

import benchclient as bc
import jxf
from harness import check, note, run

SETTLE = 20            # frames after a message: the next tick sets the value, then the matrix and the texture follow in the same tick
TOL = 1e-6             # float32 rounding of a double (values 0, 0.25, 0.5, 0.75, 1, -1 and the sin of 126.87 degrees, 0.9): 1e-6 covers all of them


def wrapper_patch():
    """The module bpatcher, messages in on `r bench_min1`; outlet 0 (texture) and outlet 1 (float, made into a texture here) each scaled to 4 x 4."""
    B, L = [], []

    def box(i, maxclass, text, rect, nin, nout, types=None, **kw):
        b = {"id": i, "maxclass": maxclass, "numinlets": nin, "numoutlets": nout, "outlettype": types or [""] * nout, "patching_rect": rect}
        if text is not None:
            b["text"] = text
        b.update(kw)
        B.append({"box": b})

    def ln(a, ao, b, bi):
        L.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})

    slab = "jit.gl.slab vsynth @file cc.scalebias.jxs @dim 4 4 @type float32 @rectangle 0"
    box("mod", "bpatcher", None, [20.0, 60.0, 330.0, 146.0], 1, 3, ["jit_gl_texture", "jit_gl_texture", ""], name="f_pendulum_lfo.maxpat", varname="bench_module")
    box("rin1", "newobj", "r bench_min1", [20.0, 20.0, 85.0, 22.0], 0, 1)
    ln("rin1", 0, "mod", 0)
    box("slabA", "newobj", slab, [20.0, 300.0, 330.0, 22.0], 1, 2, ["jit_gl_texture", ""])
    box("sout1", "newobj", "s bench_mout1", [20.0, 330.0, 95.0, 22.0], 1, 0)
    ln("mod", 0, "slabA", 0); ln("slabA", 0, "sout1", 0)
    box("tr", "newobj", "t b l", [400.0, 300.0, 40.0, 22.0], 1, 2, ["bang", ""])
    box("cell", "message", "setcell 0 0 val $4 $1 $2 $3", [440.0, 330.0, 170.0, 22.0], 2, 1, [""], fontsize=9.0)
    box("mx", "newobj", "jit.matrix 4 float32 1 1", [400.0, 360.0, 150.0, 22.0], 1, 2, ["jit_matrix", ""])
    box("tex", "newobj", "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", [400.0, 390.0, 330.0, 22.0], 1, 2, ["jit_gl_texture", ""])
    box("slabB", "newobj", slab, [400.0, 420.0, 330.0, 22.0], 1, 2, ["jit_gl_texture", ""])
    box("sout2", "newobj", "s bench_mout2", [400.0, 450.0, 95.0, 22.0], 1, 0)
    ln("mod", 2, "tr", 0); ln("tr", 1, "cell", 0); ln("cell", 0, "mx", 0); ln("tr", 0, "mx", 0); ln("mx", 0, "tex", 0); ln("tex", 0, "slabB", 0); ln("slabB", 0, "sout2", 0)
    box("slabC", "newobj", slab, [20.0, 400.0, 330.0, 22.0], 1, 2, ["jit_gl_texture", ""])
    box("sout3", "newobj", "s bench_mout3", [20.0, 430.0, 95.0, 22.0], 1, 0)
    ln("mod", 1, "slabC", 0); ln("slabC", 0, "sout3", 0)
    return {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1},
                        "classnamespace": "box", "rect": [100.0, 100.0, 760.0, 500.0], "boxes": B, "lines": L}}


def job(segments, warmup=30):
    """One segments job. Returns ({tag: {outlet: array}}, errors). Capture 1 is the module's color texture (outlet 0), 2 its list (outlet 2) made into a texture, 3 its gray texture (outlet 1)."""
    bc.reopen(ports=bc.MODULE_PORTS, patch="bench_module.maxpat")
    j, job_dir = bc.new_job("module", warmup=warmup, settle=6, timeout_ms=60000)
    j["wrapper"] = f"mjob_{j['id']}.maxpat"
    j["inputs"] = []
    j["segments"] = segments
    wrapper = bc.BENCH_DIR / j["wrapper"]
    wrapper.write_text(json.dumps(wrapper_patch(), indent=2))
    r = bc.run_job(j, job_dir, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != wrapper:
            old.unlink()
    assert r["status"] != "stalled", r["errors"][-3:]
    frames = {tag: {k: jxf.read_rgba(job_dir / f"{tag}_out{k}.jxf") for k in ks} for tag, ks in (r.get("outputs") or {}).items()}
    return frames, r.get("errors") or []


def rgba(frames, tag, k):
    """The one RGBA value of outlet k's snapshot (4 x 4, every texel equal). Outlet 1 is the module's texture, outlet 2 the float made into a texture (R = G = B = the float)."""
    note(f"{tag} outlets captured / shapes / first texel", {kk: (frames[tag][kk].shape, str(frames[tag][kk].dtype), frames[tag][kk].reshape(-1, 4)[0].tolist()) for kk in frames.get(tag, {})})
    assert tag in frames and k in frames[tag], f"no {tag} snapshot for outlet {k}: {sorted(frames)} (a 1x1 capture is skipped by the bench: is the slab scaling it?)"
    a = frames[tag][k]
    flat = a.reshape(-1, 4)
    check(f"{tag} out{k}: float32 with 4 planes", float(a.dtype != np.float32 or a.shape[-1] != 4), 0.0)
    check(f"{tag} out{k}: every texel equal", float(np.ptp(flat, axis=0).max()), TOL)
    return flat[0]


def expect(frames, tag, want, source=0):
    """The texture reads `want` (R G B A = angle 1, angle 2, speed 1, speed 2); so does the list outlet (made into the same ARGB cell by the wrapper)."""
    got = rgba(frames, tag, 1)
    check(f"{tag}: texture {list(map(float, want))}", float(np.max(np.abs(got - np.array(want, np.float32)))), TOL)
    fl = rgba(frames, tag, 2)
    check(f"{tag}: list outlet {list(map(float, want))}", float(np.max(np.abs(fl - np.array(want, np.float32)))), TOL)
    g = rgba(frames, tag, 3)
    check(f"{tag}: gray texture (source {source}) = {float(want[source])} in R G B, alpha 1", float(np.max(np.abs(g - np.array([want[source]] * 3 + [1.0], np.float32)))), TOL)


BASE = [["speed", 0], ["map", 0], ["depth", 1], ["offset", 0.5], ["bipolar", 0], ["source", 0]]


def test_static_planes_and_float():
    f, errors = job([
        {"params": BASE + [["theta1", 90], ["theta2", -90]], "wait": SETTLE, "snap": "start"},
        {"params": [["source", 1]], "wait": SETTLE, "snap": "src1"},
        {"params": [["source", 2]], "wait": SETTLE, "snap": "src2"},
        {"params": [["source", 3]], "wait": SETTLE, "snap": "src3"},
        {"params": [["source", 0], ["map", 1]], "wait": SETTLE, "snap": "wrapped"},
        {"params": [["map", 0], ["depth", 0.5]], "wait": SETTLE, "snap": "depth"},
        {"params": [["depth", 1], ["bipolar", 1]], "wait": SETTLE, "snap": "bipolar"},
        {"params": [["bipolar", 0], ["depth", 0], ["offset", 0.3]], "wait": SETTLE, "snap": "const"},
    ])
    if errors:
        note("errors", errors[:5])
    check("no Max errors on load", float(len(errors)), 0.0)
    expect(f, "start", [1.0, 0.0, 0.5, 0.5])          # sin(90 deg) = 1, sin(-90 deg) = -1 -> 0; speeds 0 -> 0.5; the planes are not swapped
    for k in (1, 2, 3):
        expect(f, f"src{k}", [1.0, 0.0, 0.5, 0.5], k)       # the gray texture follows the source menu
    expect(f, "wrapped", [0.25, 0.75, 0.5, 0.5])     # 90 / 360 and -90 / 360 wrapped
    expect(f, "depth", [0.75, 0.25, 0.5, 0.5])       # offset 0.5, depth 0.5: 0.5 + 0.5 * (v - 0.5)
    expect(f, "bipolar", [1.0, -1.0, 0.0, 0.0])      # 2 v - 1; negatives survive the float32 matrix and texture
    expect(f, "const", [0.3, 0.3, 0.3, 0.3])         # depth 0: the offset on every plane


def test_running_moves_and_float_agrees():
    f, errors = job([
        {"params": BASE + [["speed", 100], ["energy", 0.3], ["energy", 0.8]], "wait": 15, "snap": "a"},
        {"wait": 25, "snap": "b"},
        {"wait": 25, "snap": "c"},
    ])
    if errors:
        note("errors", errors[:5])
    check("no Max errors", float(len(errors)), 0.0)
    vals = []
    for tag in ("a", "b", "c"):
        t, fl = rgba(f, tag, 1), rgba(f, tag, 2)
        vals.append(float(t[0]))
        check(f"{tag}: texture and list outlet agree (all four planes)", float(np.max(np.abs(t - fl))), 5e-2)     # the two captures are one gate apart and the angle moves fast at 100 steps/s: a loose bound
    note("angle 1 samples (R)", [round(v, 4) for v in vals])
    check("the angle moves between snapshots", float(abs(vals[0] - vals[1]) > 1e-3 and abs(vals[1] - vals[2]) > 1e-3), 1.0)


def test_restart_returns_to_the_start():
    f, errors = job([
        {"params": BASE + [["speed", 100], ["energy", 0.3], ["energy", 0.8]], "wait": 40, "snap": "moving"},
        {"params": [["speed", 0], ["restart"]], "wait": SETTLE, "snap": "back"},
    ])
    check("no Max errors", float(len(errors)), 0.0)
    expect(f, "back", [0.9, 0.9, 0.5, 0.5])          # theta = acos(1 - 2 * 0.8): sin = 0.8 -> 0.5 + 0.4; speeds 0


def test_bypass_holds_then_resumes():
    f, errors = job([
        {"params": BASE + [["speed", 100], ["energy", 0.3], ["energy", 0.8]], "wait": 20, "snap": "pre"},
        {"params": [["bypass", 1]], "wait": 10},
        {"wait": 6, "snap": "held1"},
        {"wait": 30, "snap": "held2"},
        {"params": [["bypass", 0]], "wait": 30, "snap": "post"},
    ])
    check("no Max errors", float(len(errors)), 0.0)
    v = {t: float(rgba(f, t, 1)[0]) for t in ("pre", "held1", "held2", "post")}
    note("pre, held1, held2, post (R)", {t: round(x, 4) for t, x in v.items()})
    check("held: first look equals the value before bypass 1", abs(v["held1"] - v["pre"]), TOL)
    check("held: second look equals the first", abs(v["held2"] - v["held1"]), TOL)
    check("bypass 0 resumes: the value has moved", float(abs(v["post"] - v["held2"]) > 1e-3), 1.0)


def test_echo_loop_ends():
    """theta1 90 changes the start energy; the engine echoes `energy` into the panel's dial, whose output comes back as an `energy` message. If the engine acted on
    it, both arms would be reset to one angle: theta2 would leave 126.87 degrees (B 0.9) for acos(1 - 2 * 0.6)."""
    f, errors = job([
        {"params": BASE + [["energy", 0.3], ["energy", 0.8], ["theta1", 90]], "wait": 40, "snap": "after"},
    ])
    check("no Max errors (a runaway echo loop would raise a stack error)", float(len(errors)), 0.0)
    expect(f, "after", [1.0, 0.9, 0.5, 0.5])


if __name__ == "__main__":
    sys.exit(run(globals()))
