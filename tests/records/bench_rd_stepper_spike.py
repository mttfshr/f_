"""
bench_rd_stepper_spike.py -- reaction-diffusion stepper spike, tier 2 (ideas/f_rd_stepper_spike.md): one Gray-Scott substep,
tests/records/codebox_rd_stepper.gen, on the GPU. A RECORD, not a gate for a shipped module. Written 2026-12-14 (Claude, offline).

Rows:
  parity     1 and 20 chained substeps (run_pass, output fed back) against the float32 NumPy step of ideas/f_rd_stepper_spike.py
  chain      8 passes (= 8 substeps per frame, pass overhead included) at 256, 512, 1024 square: ms per substep, or an upper bound
  amp_equal  the amplified source at reps = 1 equals the codebox
  amp_slope  ms per extra stencil evaluation inside one pass, from the slope of frame cost against reps (excludes pass overhead,
             so it is a lower figure than a real substep)

The stop rule in the note: 4 ms per frame, i.e. about 0.5 ms per substep at 8 and 0.25 ms at 16, at 256 square.
Needs Max with tests/bench/bench.maxpat open and Matt's go (Max foreground, nothing else benching).
Run:  tests/bench.sh tests/records/bench_rd_stepper_spike.py
"""
GROUP = "record"
ORDER = 184

import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import check, note, run

sys.path.insert(0, str(_paths.REPO / "ideas"))
import f_rd_stepper_spike as mirror  # noqa: E402

CODE = (_paths.REPO / "tests" / "records" / "codebox_rd_stepper.gen").read_text()
PINNED = {"feed_rate": 0.037, "kill_rate": 0.06, "cell_h": 3.0, "step_dt": 0.9}
SIZES = (256, 512, 1024)
REPS = (1, 8, 16, 32, 64, 128, 256)


def amplified():
    """The codebox with its neighbor sum repeated `reps` times at shifted taps, so it cannot be hoisted."""
    head, tail = CODE.split("ring = ", 1)
    ring, tail = tail.split(";\n", 1)
    moved = ring.replace("norm", "at")
    loop = (f"ring = {ring};\nsum_ring = ring;\nat = norm;\ni = 0;\n"
            f"for (i = 1; i < reps; i += 1) {{\n    at = norm + vec(mod(i, 3) * dx, 0.0);\n    sum_ring += {moved};\n}}\n"
            "ring = mix(ring, sum_ring / reps, step(1.5, reps));\n")
    return "Param reps(1);\n" + head + loop + tail


def state(n, seed=1):
    u, v = mirror.gs_init(seed, np.float32)
    t = np.zeros((n, n, 4), np.float32)
    t[..., 0] = np.tile(u, (n // 256, n // 256))
    t[..., 1] = np.tile(v, (n // 256, n // 256))
    t[..., 3] = 1.0
    return t


def test_parity():
    gpu = state(256)
    u, v = gpu[..., 0].copy(), gpu[..., 1].copy()
    a, b, h, dt = (np.float32(PINNED[k]) for k in ("feed_rate", "kill_rate", "cell_h", "step_dt"))
    for i in range(1, 21):
        gpu, _ = bc.run_pass(CODE, [gpu], params=PINNED)
        u, v = mirror.gs_step(u, v, a, b, h, dt, True)
        if i in (1, 20):
            err = max(float(np.abs(gpu[..., 0] - u).max()), float(np.abs(gpu[..., 1] - v).max()))
            check(f"parity after {i} substeps (max error)", err, 1e-6 if i == 1 else 1e-4)  # nearest taps at texel centers: arithmetic only


def test_chain_cost():
    for n in SIZES:
        r = bc.measure(CODE, [state(n)], chain=8, params=PINNED)
        bound = bool(r.get("gpu_bound"))
        ms = r["ms_per_pass"] if bound else r["ms_per_pass_upper_bound"]
        print(f"    ...  {n:4d} square, 8 passes: {ms:7.3f} ms/substep{'' if bound else ' (UPPER BOUND)'}")
        note(f"{n} square chain of 8 (ms/substep){'' if bound else ', upper bound'}", ms)


def test_amplified():
    src = amplified()
    st = state(256)
    one, _ = bc.run_pass(src, [st], params={**PINNED, "reps": 1})
    ref, _ = bc.run_pass(CODE, [st], params=PINNED)
    check("amplified source at reps 1 equals the codebox", float(np.abs(one - ref).max()), 1e-6)  # the added mix() moves one float32 step
    for n in SIZES:
        points = []
        for reps in REPS:
            r = bc.measure(src, [state(n)], chain=8, params={**PINNED, "reps": reps})
            if r.get("gpu_bound"):
                points.append((reps, r["frame_ms"] / 8))
            if len(points) == 3:
                break
        if len(points) < 2:
            print(f"    ...  {n:4d} square, amplified: not resolved")
            continue
        slope = float(np.polyfit(*zip(*points), 1)[0])
        print(f"    ...  {n:4d} square, amplified: {slope:8.4f} ms per extra stencil evaluation  {points}")
        note(f"{n} square amplified slope (ms)", slope)


if __name__ == "__main__":
    sys.exit(run(globals()))
