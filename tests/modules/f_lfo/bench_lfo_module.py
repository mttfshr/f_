"""
bench_lfo_module.py -- f_lfo T024: the shipped patcher in the live module bench. The Node check (test_lfo_engine.py) covers the
engine's math; this file covers what only Max can: that the patcher loads clean, `r draw` ticks the engine, the float and the 1x1 float32
texture carry the same value, the texture holds negatives (float32, bipolar), and `bypass` holds the output.

First run 2026-11-23 (Claude, with Matt's go): found a real fault (a `setvalueof` message into the bypass pill, fixed in the patcher) and two wrong assumptions of mine (below). Still inferred:
  - the bench's capture skips a 1x1 matrix (bench_module.js writeCaps), so the wrapper below passes each outlet's texture through
    `jit.gl.slab @file cc.scalebias.jxs @dim 4 4`. Observed: the captures come back as one texel (shape (1, 4)), not 4 x 4, with the right values, so the slab
    is an identity and the capture is read flat; why it is not 4 x 4 was not traced;
  - the float outlet is turned into a texture in the wrapper (`t b f` -> `setcell 0 0 val 1. $1 $1 $1` -> 4-plane float32 1x1 matrix -> jit.gl.texture),
    the same ARGB cell the module writes, so a mismatch between outlets 1 and 2 means the module's two outlets disagree, and a shared mistake in
    the cell writing would not show here;
  - `r draw` reaches the module's own `r draw` (the bench patch says it does: bench_module.js "per-frame bang from [r draw]").

Each job is a `segments` timeline (bench_module.js): control messages one per frame, a wait in frames, a snapshot of both outlets.
The static rows use a Pulse (hard 0 or 1) so the value does not depend on timing; the moving rows compare snapshots.

Asserted:
  - loads with no Max errors; both snapshots are 4 x 4 float32, every texel equal
  - Pulse high / low, depth and offset, bipolar -1 and +1 (negatives survive: float32), on both outlets, equal to the expected value
  - a running Sine moves between snapshots, and the two outlets agree
  - `bypass 1` holds the output (the capture before and twice while held are identical), `bypass 0` resumes (the value moves)
Bypass pill, display and presets are not covered (Matt's looks, tasks.md T025, T053).

Needs Max with tests/bench/bench_module.maxpat open (Vsynth performance patches closed).
Run:  tests/bench.sh -q tests/modules/f_lfo/bench_lfo_module.py
"""
GROUP = "regression"
ORDER = 174            # integers only

import paths as _paths
import json
import sys

import numpy as np

import benchclient as bc
import jxf
from harness import check, note, run

SETTLE = 20            # frames after a message: the next tick sets the value, then the matrix and the texture follow in the same tick
TOL = 1e-6             # float32 rounding of a double (values are 0, 1, 0.5, -1 or a 1 Hz sine sampled twice): exact for the static rows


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
    box("mod", "bpatcher", None, [20.0, 60.0, 330.0, 224.0], 1, 2, ["jit_gl_texture", ""], name="f_lfo.maxpat", varname="bench_module")
    box("rin1", "newobj", "r bench_min1", [20.0, 20.0, 85.0, 22.0], 0, 1)
    ln("rin1", 0, "mod", 0)
    box("slabA", "newobj", slab, [20.0, 300.0, 330.0, 22.0], 1, 2, ["jit_gl_texture", ""])
    box("sout1", "newobj", "s bench_mout1", [20.0, 330.0, 95.0, 22.0], 1, 0)
    ln("mod", 0, "slabA", 0); ln("slabA", 0, "sout1", 0)
    box("tr", "newobj", "t b f", [400.0, 300.0, 40.0, 22.0], 1, 2, ["bang", "float"])
    box("cell", "message", "setcell 0 0 val 1. $1 $1 $1", [440.0, 330.0, 170.0, 22.0], 2, 1, [""], fontsize=9.0)
    box("mx", "newobj", "jit.matrix 4 float32 1 1", [400.0, 360.0, 150.0, 22.0], 1, 2, ["jit_matrix", ""])
    box("tex", "newobj", "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", [400.0, 390.0, 330.0, 22.0], 1, 2, ["jit_gl_texture", ""])
    box("slabB", "newobj", slab, [400.0, 420.0, 330.0, 22.0], 1, 2, ["jit_gl_texture", ""])
    box("sout2", "newobj", "s bench_mout2", [400.0, 450.0, 95.0, 22.0], 1, 0)
    ln("mod", 1, "tr", 0); ln("tr", 1, "cell", 0); ln("cell", 0, "mx", 0); ln("tr", 0, "mx", 0); ln("mx", 0, "tex", 0); ln("tex", 0, "slabB", 0); ln("slabB", 0, "sout2", 0)
    return {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1},
                        "classnamespace": "box", "rect": [100.0, 100.0, 760.0, 500.0], "boxes": B, "lines": L}}


def job(segments, warmup=30):
    """One segments job. Returns ({tag: {outlet: array}}, errors). Outlet 1 is the module's texture, outlet 2 its float made into a texture."""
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
    """The one RGBA value of outlet k's snapshot (4 x 4, every texel equal)."""
    note(f"{tag} outlets captured / shapes / first texel", {kk: (frames[tag][kk].shape, str(frames[tag][kk].dtype), frames[tag][kk].reshape(-1, 4)[0].tolist()) for kk in frames.get(tag, {})})
    assert tag in frames and k in frames[tag], f"no {tag} snapshot for outlet {k}: {sorted(frames)} (a 1x1 capture is skipped by the bench: is the slab scaling it?)"
    a = frames[tag][k]
    flat = a.reshape(-1, 4)                  # the captured matrix came back with shape (1, 4) in the first run (2026-11-23), not 4 x 4: read the texels flat
    check(f"{tag} out{k}: float32 with 4 planes", float(a.dtype != np.float32 or a.shape[-1] != 4), 0.0)
    check(f"{tag} out{k}: every texel equal", float(np.ptp(flat, axis=0).max()), TOL)
    return flat[0]


def expect(frames, tag, v):
    """Both outlets read (v, v, v, 1): the texture and the float (made a texture here)."""
    want = np.array([v, v, v, 1.0], np.float32)
    for k in (1, 2):
        got = rgba(frames, tag, k)
        check(f"{tag} out{k} vs ({v}, {v}, {v}, 1)", float(np.max(np.abs(got - want))), TOL)


def test_static_values_both_outlets():
    f, errors = job([
        {"params": [["waveform", 2], ["pw", 100]], "wait": SETTLE, "snap": "hi"},
        {"params": [["pw", 0]], "wait": SETTLE, "snap": "lo"},
        {"params": [["bipolar", 1]], "wait": SETTLE, "snap": "neg"},
        {"params": [["pw", 100]], "wait": SETTLE, "snap": "pos"},
        {"params": [["bipolar", 0], ["depth", 0.5], ["offset", 0.25]], "wait": SETTLE, "snap": "win_hi"},
        {"params": [["pw", 0]], "wait": SETTLE, "snap": "win_lo"},
        {"params": [["depth", 0], ["offset", 0.3]], "wait": SETTLE, "snap": "const"},
    ])
    if errors:
        note("errors", errors[:5])
    check("no Max errors on load", float(len(errors)), 0.0)
    expect(f, "hi", 1.0)           # Pulse (waveform 2 since the 2026-11-23 menu reorder; it was 1), pw 100: always high
    expect(f, "lo", 0.0)           # pw 0: always low
    expect(f, "neg", -1.0)         # bipolar: 2 * 0 - 1; a negative survives the float32 matrix and texture
    expect(f, "pos", 1.0)
    expect(f, "win_hi", 0.5)       # depth 0.5, offset 0.25: 0.25 + 0.5 * (1 - 0.5)
    expect(f, "win_lo", 0.0)       # 0.25 + 0.5 * (0 - 0.5)
    expect(f, "const", 0.3)        # depth 0: the offset


def test_running_sine_moves_and_outlets_agree():
    f, errors = job([
        {"params": [["waveform", 0], ["pw", 50], ["freq", 1], ["freq_range", 0], ["depth", 1], ["offset", 0.5], ["bipolar", 0]], "wait": 15, "snap": "a"},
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
        check(f"{tag}: texture and float agree (R)", abs(float(t[0]) - float(fl[0])), 1e-3)     # the two captures are one gate apart: a tick may fall between them, so a loose bound
        check(f"{tag}: texture is a grey (R = G = B)", float(np.max(np.abs(t[:3] - t[0]))), TOL)
        check(f"{tag}: alpha 1", abs(float(t[3]) - 1.0), TOL)
    note("sine samples (R)", [round(v, 4) for v in vals])
    check("the sine moves between snapshots", float(abs(vals[0] - vals[1]) < 1e-3 and abs(vals[1] - vals[2]) < 1e-3), 0.0)


def test_bypass_holds_then_resumes():
    """The capture matrices keep their last frame (they are cleared only when a job ends), so a held module shows as an UNCHANGED capture: the
    value before `bypass 1` and both looks while it is held must be identical, and after `bypass 0` it must have moved (a 1 Hz sine, 30 frames)."""
    f, errors = job([
        {"params": [["waveform", 0], ["freq", 1], ["freq_range", 0], ["pw", 50], ["depth", 1], ["offset", 0.5], ["bipolar", 0]], "wait": 20, "snap": "pre"},
        {"params": [["bypass", 1]], "wait": 10},
        {"wait": 6, "snap": "held1"},
        {"wait": 30, "snap": "held2"},
        {"params": [["bypass", 0]], "wait": 30, "snap": "post"},
    ])
    if errors:
        note("errors", errors[:5])
    check("no Max errors", float(len(errors)), 0.0)
    v = {t: float(rgba(f, t, 1)[0]) for t in ("pre", "held1", "held2", "post")}
    note("pre, held1, held2, post (R)", {t: round(x, 4) for t, x in v.items()})
    check("held: first look equals the value before bypass 1", abs(v["held1"] - v["pre"]), TOL)
    check("held: second look equals the first", abs(v["held2"] - v["held1"]), TOL)
    check("bypass 0 resumes: the value has moved", float(abs(v["post"] - v["held2"]) < 1e-3), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
