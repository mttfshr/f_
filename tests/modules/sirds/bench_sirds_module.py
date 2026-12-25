"""
bench_sirds_module.py -- the shipped f_sirds (13 jit.gl.pix in a row) in the live module bench (.specify/stable/f_sirds/tasks.md).

Same frame (T001): the pattern, then the depth map, is swapped on a known frame and the next two renders are captured. A stage that
drew a frame late would leave its strip, and every strip after it, showing the old input, so each captured frame must be the
settled old picture or the settled new one in ALL strips. Only the module's own frames are compared, so no tolerance is needed
for bilinear weights. The pattern swap must show on the first render. The depth map is fed after the pattern in each frame, so the
first render after its swap may still be the old picture, but the whole of it: which one it is gets noted, not judged.
Edge sampling: at a negative depth_factor strip 1 reads left of the picture; does the shipped chain wrap or clamp there?

Needs Max with tests/bench/bench_module.maxpat (it opens it) and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/sirds/bench_sirds_module.py
"""
GROUP = "regression"
ORDER = 203

import functools
import json
import sys

import numpy as np

import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
from harness import check, note, run

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

STRIPS, SW = 13, 80                         # 13 strips of 80 px: the width must be a multiple of 13
W, H = STRIPS * SW, 64
TOL = 1.0 / 255.0


def noise(seed):
    a = (np.random.default_rng(seed).integers(0, 256, (H, W, 4)) / 255.0).astype(np.float32)
    a[..., 3] = 1.0
    return a


def gray(v):
    a = np.full((H, W, 4), v, np.float32)
    a[..., 3] = 1.0
    return a


def play(arrays, segments, module="f_sirds.maxpat"):
    """arrays: {name: texture}. Segments name them: "inputs": [pattern, depth], None = unchanged. Returns {snap: frame}."""
    cr.ensure_bench()
    job, job_dir = bc.new_job("module", warmup=60, settle=6, timeout_ms=60000)
    job["wrapper"] = f"mjob_{job['id']}.maxpat"
    for name, a in arrays.items():
        jxf.write_rgba(job_dir / f"{name}.jxf", a)
    job["inputs"] = [f"{n}.jxf" for n in segments[0]["inputs"]]
    job["segments"] = [dict(s, inputs=[n and f"{n}.jxf" for n in s["inputs"]]) if "inputs" in s else s for s in segments]
    job["segments"][0]["vsctl"] = [["dim", W, H]]     # the module draws at the render size
    job["restore"] = [["dim", 640, 640]]
    path = bc.BENCH_DIR / job["wrapper"]
    path.write_text(json.dumps(mb.make_wrapper(module, 2, 1)))
    r = bc.run_job(job, job_dir, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in (r.get("errors") or []) if "getattr" not in e]
    assert not errs, f"max errors: {errs[:4]}"
    out = {s["snap"]: jxf.read_rgba(job_dir / f"{s['snap']}_out1.jxf") for s in segments if "snap" in s}
    for tag, a in out.items():
        assert a.shape == (H, W, 4), f"{tag}: captured {a.shape}, expected {(H, W, 4)}"
    return out


@functools.lru_cache(None)
def swaps():
    arrays = {"pa": noise(1), "pb": noise(2), "da": gray(0.2), "db": gray(0.9)}
    return play(arrays, [
        {"inputs": ["pa", "da"], "params": [["depth_factor", 0.3]], "wait": 30, "snap": "old"},
        {"inputs": ["pb", None], "wait": 0, "snap": "p1"},       # first render with the new pattern
        {"wait": 0, "snap": "p2"},
        {"wait": 30, "snap": "pnew"},
        {"inputs": [None, "db"], "wait": 0, "snap": "d1"},       # first render after the depth map changed
        {"wait": 0, "snap": "d2"},
        {"wait": 30, "snap": "dnew"},
    ])


def off(a, b):
    """Largest difference in each of the 13 strips."""
    return np.abs(a - b)[..., :3].reshape(H, STRIPS, SW, 3).max(axis=(0, 2, 3))


def which(frame, old, new):
    """Per strip: 'o' old, 'n' new, '?' neither."""
    return "".join("n" if n <= TOL else "o" if o <= TOL else "?" for o, n in zip(off(frame, old), off(frame, new)))


def test_pattern_swap_reaches_every_strip_in_one_render():
    s = swaps()
    d = off(s["old"], s["pnew"])
    check("old and new differ in every strip (else the test sees nothing)", float((d <= 10 * TOL).sum()), 0)
    for tag in ("p1", "p2"):
        got = which(s[tag], s["old"], s["pnew"])
        note(f"{tag}, strips 0-12 (n new, o old, ? neither)", got)
        check(f"{tag}: strips not showing the new pattern", float(STRIPS - got.count("n")), 0)


def test_depth_swap_never_mixes_old_and_new():
    s = swaps()
    d = off(s["pnew"], s["dnew"])[1:]
    check("the two depth maps differ in strips 1-12", float((d <= 10 * TOL).sum()), 0)
    for tag in ("d1", "d2"):
        got = which(s[tag], s["pnew"], s["dnew"])[1:]
        note(f"{tag}, strips 1-12 (n new, o old, ? neither)", got)
        check(f"{tag}: strips out of step with the rest", float(12 - max(got.count("n"), got.count("o"))), 0)
    check("d2 shows the new depth", float(12 - which(s["d2"], s["pnew"], s["dnew"])[1:].count("n")), 0)


def lagged_copy():
    """The shipped patcher with one extra pix between stages 6 and 7 that hands on the previous frame's picture (out 1 = in 2,
    and in 2 is fed its own out 2 = in 1). Returns the file, in the bench folder so the wrapper finds it."""
    pat = json.loads((_paths.REPO / "package" / "patchers" / "f_sirds.maxpat").read_text())
    p = pat["patcher"]
    boxes = {b["box"]["id"]: b["box"] for b in p["boxes"]}
    before, after = [next(i for i, b in boxes.items() if f"@name #0_sirds_stage{k} " in b.get("text", "")) for k in (6, 7)]
    gen = json.loads(json.dumps(boxes[after]["patcher"]))
    code = next(b["box"] for b in gen["boxes"] if b["box"]["maxclass"] == "codebox")
    code.update(code="out1 = in2;\nout2 = in1;\n", numoutlets=2)
    out = next(b["box"] for b in gen["boxes"] if b["box"].get("text") == "out 1")
    gen["boxes"].append({"box": dict(out, id="gen-obj-out2", text="out 2", patching_rect=[120.0, 420.0, 35.0, 22.0])})
    gen["lines"].append({"patchline": {"source": [code["id"], 1], "destination": ["gen-obj-out2", 0]}})
    p["boxes"].append({"box": dict(boxes[after], id="obj-lag", patcher=gen, numoutlets=3, varname="#0_sirds_lag",
                                   outlettype=["jit_gl_texture", "jit_gl_texture", ""],
                                   text="jit.gl.pix vsynth @name #0_sirds_lag @adapt 1")})
    cord = next(l["patchline"] for l in p["lines"]
                if l["patchline"]["source"] == [before, 0] and l["patchline"]["destination"] == [after, 0])
    cord["destination"] = ["obj-lag", 0]
    p["lines"] += [{"patchline": {"source": ["obj-lag", 1], "destination": ["obj-lag", 1]}},
                   {"patchline": {"source": ["obj-lag", 0], "destination": [after, 0]}}]
    path = bc.BENCH_DIR / "mjob_sirds_lagged.maxpat"
    path.write_text(json.dumps(pat))
    return path


def test_the_bench_sees_a_picture_drawn_a_frame_late():
    """The control for the two tests above: with a one-frame delay put into the chain, p1 must still be the old picture."""
    path = lagged_copy()
    try:
        s = play({"pa": noise(1), "pb": noise(2), "da": gray(0.2)}, [
            {"inputs": ["pa", "da"], "params": [["depth_factor", 0.3]], "wait": 30, "snap": "old"},
            {"inputs": ["pb", None], "wait": 0, "snap": "p1"},
            {"wait": 0, "snap": "p2"},
            {"wait": 30, "snap": "pnew"}], module=path.name)
    finally:
        path.unlink(missing_ok=True)
    p1, p2 = which(s["p1"], s["old"], s["pnew"]), which(s["p2"], s["old"], s["pnew"])
    note("lagged copy, p1 then p2", (p1, p2))
    check("p1: strips that show the late picture as new", float(STRIPS - p1.count("o")), 0)
    check("p2: strips not caught up", float(STRIPS - p2.count("n")), 0)


def test_draws_at_the_render_size():
    """A 64 x 64 pattern at a W x H render: the output is the render's size (play() asserts it)."""
    small = noise(4)[:, :64]
    out = play({"ps": small, "dw": gray(1.0)},
               [{"inputs": ["ps", "dw"], "params": [["depth_factor", 0.1]], "wait": 30, "snap": "a"}])["a"]
    check("output is not blank", 0.0 if out[..., 0].std() > 0.1 else 1.0, 0)


def test_a_near_surface_repeats_all_the_way_across():
    """depth white, depth_factor 0.25: the repeat is 60 px, so every column past strip 0 equals the one 60 to its left.
    Until 2026-12-25 the last 20 px of each strip read their own, unwritten, strip (tasks.md T006)."""
    out = play({"pa": noise(5), "dw": gray(1.0)},
               [{"inputs": ["pa", "dw"], "params": [["depth_factor", 0.25]], "wait": 30, "snap": "a"}])["a"][..., :3]
    off_px = float((np.abs(out[:, SW:] - out[:, SW - 60:-60]).max(axis=2) > 2 * TOL).mean())
    check("share of pixels that do not repeat", off_px, 1e-3)


def test_strip_1_left_of_the_picture_wraps():
    """depth white, depth_factor -0.3: the first 24 px of strip 1 read 24..1 px left of the picture. Wrapped they land
    on the right of the last strip, which no stage before this one has moved, so it holds the tile."""
    out = play({"pa": noise(3), "dw": gray(1.0)},
               [{"inputs": ["pa", "dw"], "params": [["depth_factor", -0.3]], "wait": 30, "snap": "a"}])["a"]
    tile = out[:, :SW, :3]
    got = out[:, SW:SW + 24, :3]
    wrap = float(np.abs(got - tile[:, SW - 24:]).max())
    clamp = float(np.abs(got - tile[:, :1]).max())
    note("worst difference from a wrapped read, from a clamped read", (round(wrap, 4), round(clamp, 4)))
    check("strip 1 reads wrap around", wrap, 2 * TOL)


if __name__ == "__main__":
    sys.exit(run(globals()))
