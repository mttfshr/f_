"""
bench_sirds_module.py -- the shipped f_sirds (13 jit.gl.pix in a row) in the live module bench (.specify/f_sirds/tasks.md).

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


def play(arrays, segments):
    """arrays: {name: texture}. Segments name them: "inputs": [pattern, depth], None = unchanged. Returns {snap: frame}."""
    cr.ensure_bench()
    job, job_dir = bc.new_job("module", warmup=60, settle=6, timeout_ms=60000)
    job["wrapper"] = f"mjob_{job['id']}.maxpat"
    for name, a in arrays.items():
        jxf.write_rgba(job_dir / f"{name}.jxf", a)
    job["inputs"] = [f"{n}.jxf" for n in segments[0]["inputs"]]
    job["segments"] = [dict(s, inputs=[n and f"{n}.jxf" for n in s["inputs"]]) if "inputs" in s else s for s in segments]
    path = bc.BENCH_DIR / job["wrapper"]
    path.write_text(json.dumps(mb.make_wrapper("f_sirds.maxpat", 2, 1)))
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
