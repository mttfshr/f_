"""
bench_particles_scatter.py -- f_particles spike, tier 2, stage T2.2 (ideas/f_particles_spike.md "T2.2"): the scatter. The scratch shader
package/code/f_particles_points.jxs draws one point per particle of a state texture into a float32 capture; this checks it against the NumPy splat
mirror (tests/records/particles_splat_mirror.py) and measures its cost by COPIES (K meshes draw the same points; the slope of the frame period against
K is the cost of one scatter, because the module bench cannot see a pass below its 16.7 ms pacing). A RECORD, not a gate. Written 2026-11-29
(Claude, offline); the first run is the one in the spike note.

Uses the MODULE bench: Max with tests/bench/bench_module.maxpat open, every Vsynth performance patch closed (not tests/bench/bench.maxpat).
The scenes are generated: python3 tests/records/particles_scene.py -> tests/bench/particles_points_standalone_k{4,16,64}.maxpat. The seed states come from
uv run --no-project --with numpy python3 tests/records/particles_states.py -> scratch/experiments/particles_spike/states/ (the tier 1 model's
uniform start and its converged states at 100 and 400 steps).

Rows:
  renders       the shader loads and draws (a black capture means it did not)
  orientation   one particle at (0.25, 0.75): where it lands decides the mirror's vertical flip
  energy        capture sum = N x weight within 1e-3 at K = 1 and K = 4 (weight / K per mesh); every index is drawn once
  one_pixel     N particles on one pixel: the total and the share outside a 4 x 4 block (the f_caustic precedent, 1e-3)
  parity        the capture against the splat mirror on the uniform start and on the converged states (relative error)
  tier1_share   the capture's mass within 1.5 texels of the nodal lines against the tier 1 value (0.98 at 400 steps)
  cost          ms per scatter from the slope of the frame period against K, per N and distribution, capture 1024 and one 2048 row
Run:  tests/bench.sh -q tests/records/bench_particles_scatter.py        (the cost rows are in the log; -q hides notes)
"""
GROUP = "record"
ORDER = 184

import json
import sys

import paths as _paths
import numpy as np

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
sys.path.insert(0, str(_paths.REPO / "tests" / "records"))
import caustic_runner as cr          # noqa: E402
import scatter_mirror as sm          # noqa: E402  (rel_err only)
import particles_splat_mirror as ps  # noqa: E402
from harness import check, note, run  # noqa: E402

F32 = np.float32
STATES = _paths.REPO / "scratch" / "experiments" / "particles_spike" / "states"
MODULE = {256: "particles_points_standalone_k64.maxpat", 512: "particles_points_standalone_k16.maxpat",
          1024: "particles_points_standalone_k4.maxpat"}
KS = {256: (8, 16, 32, 64), 512: (4, 8, 16), 1024: (1, 2, 4)}
R = 1024
TOL = 1e-3          # the f_caustic scatter tolerance (bench_caustic_sheets.py); the first run records the real error
_flip = {}


def load(n, kind):
    p = STATES / f"state_{n}_{kind}.npy"
    if not p.exists():
        raise AssertionError(f"{p} missing: run tests/records/particles_states.py first")
    return np.load(p)


def tokens(w, r, n, k, ry=None):
    # ry (capture height) goes BEFORE r so the pak's hot side fires once with both; ry defaults to r (a square capture)
    return [["weight", float(w)], ["ry", int(r if ry is None else ry)], ["r", int(r)], ["k", int(k)], ["n", int(n)]]       # n LAST: the lattice is built once


def capture(state, w=1.0, r=R, k=1, module=None, warmup=40):
    n = state.shape[0]
    res, out = cr.run([state], tokens(w, r, n, k), module or MODULE.get(n, "particles_points_standalone_k4.maxpat"),
                      n_out=1, warmup=warmup)
    errs = [e for e in (res.get("errors") or []) if "getattr" not in e]
    assert not errs, f"max errors: {errs[:3]}"
    arrs = out.get("bypassed")
    assert arrs and 1 in arrs, f"capture missing: {sorted(arrs) if arrs else None}"
    return arrs[1][..., 0].astype(np.float64)


def probe_flip():
    """True when the matrix read back is flipped vertically against the framebuffer (a particle at y = 0.75 lands in a LOW row)."""
    if "v" not in _flip:
        s = np.zeros((8, 8, 4), F32)
        s[..., 0], s[..., 1], s[..., 3] = 0.25, 0.75, 1
        cap = capture(s, 1.0, R, 1, "particles_points_standalone_k4.maxpat")
        row, col = np.unravel_index(int(np.argmax(cap)), cap.shape)
        _flip["v"] = bool(row < R // 2)
        _flip["row"], _flip["col"] = int(row), int(col)
    return _flip["v"]


def mirror(state, w=1.0, r=R):
    img = ps.splat(state[..., 0], state[..., 1], r, w).astype(np.float64)
    return img[::-1] if probe_flip() else img


def test_renders():
    cap = capture(load(256, "u0"))
    note("capture shape / max / sum", f"{cap.shape} / {cap.max():.3f} / {cap.sum():.1f}")
    assert cap.shape == (R, R), f"capture {cap.shape}"
    check("the capture is not black", int(cap.max() > 0), 1)


def test_orientation():
    flip = probe_flip()
    note("particle at (0.25, 0.75) landed in row, col", f"{_flip['row']}, {_flip['col']} of {R} (flipped vertically: {flip})")
    check("x lands at 0.25 of the width (pixels off)", abs(_flip["col"] - 0.25 * R), 1.0 + 1e-9)
    want_row = (R - 0.75 * R) if flip else 0.75 * R
    check("y lands at the mirrored row (pixels off)", abs(_flip["row"] - want_row), 1.0 + 1e-9)


def test_energy():
    s = load(256, "u0")
    for k in (1, 4):
        cap = capture(s, 1.0 / k, R, k)
        check(f"K = {k}: |capture sum - N| / N", abs(cap.sum() - s.shape[0] ** 2) / s.shape[0] ** 2, TOL)


def test_one_pixel():
    n = 64
    s = np.zeros((n, n, 4), F32)
    s[..., 0], s[..., 1], s[..., 3] = 0.5, 0.5, 1
    cap = capture(s, 1.0, R, 1, "particles_points_standalone_k4.maxpat")
    c = R // 2
    block = cap[c - 2:c + 2, c - 2:c + 2].sum()
    check("N particles on one pixel: |sum - N| / N", abs(cap.sum() - n * n) / (n * n), TOL)
    check("share of the mass outside a 4 x 4 pixel block", 1.0 - block / cap.sum(), TOL)
    note("peak pixel (the pile-up extreme)", f"{cap.max():.0f}")


def test_parity():
    for n, kind in ((256, "u0"), (256, "c400"), (512, "u0"), (512, "c400")):
        s = load(n, kind)
        cap = capture(s)
        ref = mirror(s)
        e = sm.rel_err(cap[..., None].repeat(3, -1), ref[..., None].repeat(3, -1))
        mx = float(np.abs(cap - ref).max())
        note(f"N = {n} {kind}: mean relative error / max abs / peak pixel", f"{e:.2e} / {mx:.3g} / {cap.max():.0f}")
        check(f"N = {n} {kind}: capture against the splat mirror, relative error", e, TOL)


def test_tier1_share():
    meta = json.loads((STATES / "meta.json").read_text())
    dm = np.load(STATES / "dmap256.npy")
    s = load(256, "c400")
    cap = capture(s)
    cap = cap[::-1] if probe_flip() else cap
    band = np.kron((dm <= 1.5).astype(float), np.ones((R // 256, R // 256)))
    share = float((cap * band).sum() / cap.sum())
    note("mass within 1.5 texels of the nodal lines: capture / tier 1 positions", f"{share:.3f} / {meta['256_c400']['share_near']:.3f}")
    check("capture share against the tier 1 share (difference)", abs(share - meta["256_c400"]["share_near"]), 0.02)


def slope(n, kind, r=R, ry=None):
    state, mod = load(n, kind), MODULE[n]
    pts = []
    for k in KS[n]:
        ms = cr.period_ms([state], tokens(1.0, r, n, k, ry), mod, n_out=1)
        assert 5.0 < ms < 2000.0, f"invalid frame period {ms:.1f} ms (a stalled bench?)"
        pts.append((k, ms))
        above = [p for p in pts if p[1] > 1.1 * cr.CAP_MS]
        if len(above) >= 3:
            break
    above = [p for p in pts if p[1] > 1.1 * cr.CAP_MS]
    if len(above) >= 2:
        x = np.array([p[0] for p in above], float)
        y = np.array([p[1] for p in above], float)
        return float(np.polyfit(x, y, 1)[0]), pts, True
    k, ms = pts[-1]
    return ms / k, pts, False


def test_cost_render_size():
    """T2.2 follow-up (2026-11-29): the scatter into a RENDER-SIZE capture, 1920 x 1080 (the shipped module's capture follows the render size)."""
    for kind in ("u0", "c400"):
        ms, pts, resolved = slope(512, kind, r=1920, ry=1080)
        tag = "resolved" if resolved else "UPPER BOUND (every period at or under the 1.1 x cap; period / K at the largest K)"
        note(f"scatter N = 262144 {kind}, capture 1920 x 1080", f"{ms:.3f} ms per scatter ({tag}); (K, period ms) {[(k, round(m, 2)) for k, m in pts]}")
    check("ran", 1, 1)


def test_cost_report():
    rows = {}
    for n, kinds in ((256, ("u0", "c100", "c400")), (512, ("u0", "c100", "c400")), (1024, ("u0",))):
        for kind in kinds:
            ms, pts, resolved = slope(n, kind)
            rows[(n, kind)] = ms
            tag = "resolved" if resolved else "UPPER BOUND (every period at or under the 1.1 x cap; this is period / K at the largest K)"
            note(f"scatter N = {n * n} ({n}x{n}) {kind}, capture {R}", f"{ms:.3f} ms per scatter ({tag}); (K, period ms) {[(k, round(m, 2)) for k, m in pts]}")
    ms, pts, resolved = slope(512, "u0", r=2048)
    note("scatter N = 262144 u0, capture 2048", f"{ms:.3f} ms per scatter ({'resolved' if resolved else 'UPPER BOUND'}); (K, period ms) {[(k, round(m, 2)) for k, m in pts]}")
    check("the 262144-particle converged row exists", int((512, "c400") in rows), 1)


if __name__ == "__main__":
    sys.exit(run(globals()))
