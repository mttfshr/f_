"""
bench_singularities_count_cost_amp.py -- RESOLVED cost of the f_singularities count stages, by the amplified method (bench-test-authoring 9).
A record, NOT a gate. Written 2026-11-29 (Claude, offline); first run on Matt's go.

Why: bench_singularities_count_cost.py could only give UPPER BOUNDS (each pass hides under the bench's per-frame floor, about 5 ms at
1080p). Method here: the shipped codebox (src/f_singularities/codebox_detect.gen and codebox_sum.gen, read from the files) is wrapped
in a Param-bounded repeat loop, `reps`, whose coordinates shift by mod(rep, 3) texels per repeat so the repeats cannot be
hoisted; each repeat does one original pass of work. Ms per pass is measured at several `reps` (chain 8) until two or more are
GPU bound, and the SLOPE of frame cost against reps is the cost of one original pass (the intercept is the fixed per-frame
cost of the bench and the pass's write). The amplified source at reps = 1 must equal the shipped codebox on the same input
(row 0), so what is timed is what ships.

Rows: detect, then s1..s4 at 256 x 256 and 1920 x 1080 (input sizes as the module's size network gives them). The chain
total per frame is the sum of the slopes. NOT covered: jit.gl.asyncread readback and the js (CPU; a 1x1 readback), which only
a live frame-time look sees.

Needs Max with tests/bench/bench.maxpat open and Matt's go (Max foreground, nothing else benching).
Run:  tests/bench.sh -q tests/modules/singularities/bench_singularities_count_cost_amp.py
"""
GROUP = "record"
ORDER = 182

import sys

import paths as _paths
import numpy as np

import benchclient as bc
from singularities_count_mirror import F32
from harness import check, note, run

SRC = _paths.REPO / "src" / "f_singularities"
DETECT = (SRC / "codebox_detect.gen").read_text()
SUM = (SRC / "codebox_sum.gen").read_text()
K = 8
REPS = (8, 16, 32, 64, 128, 256, 512)
MAX_ROW_POINTS = 4        # resolved points kept per row


def amp_detect(code):
    """The detector body in a `reps` loop; out1 = vec(+ share, - share, 0, 1), equal to the original at reps = 1."""
    head, rest = code.split("xa = floor(norm.x * width);", 1)
    body, tail = rest.split("out1 = ", 1)
    assert "Param height(" in head and "w = wedge" in body
    head = head.replace("Param height(1080.0);", "Param height(1080.0);\nParam reps(1.0);")
    assert "Param reps" in head
    loop = ("accp = 0;\naccm = 0;\nfor (rr = 0; rr < reps; rr += 1) {\n"
            "shf = mod(rr, 3);\n"
            "xa = wrap(floor(norm.x * width) + shf, 0, width);" + body.replace("ya = floor(norm.y * height);",
                                                                          "ya = wrap(floor(norm.y * height) + shf, 0, height);") +
            "accp = accp + switch(w > 0.5, 1, 0);\naccm = accm + switch(w < -0.5, 1, 0);\n}\n")
    assert "ya = wrap(" in loop
    return head + loop + "out1 = vec(accp / reps, accm / reps, 0, 1);\n"


def amp_sum(code):
    """The 8 x 8 block sum in a `reps` loop with a per-repeat shift; out1 = vec(acc / reps, 0, 0, 1)."""
    code = code.replace("Param out_h(32.0);", "Param out_h(32.0);\nParam reps(1.0);")
    assert "Param reps" in code
    old = "acc = 0;\nfor (j = 0; j < 8; j += 1) {"
    assert old in code
    code = code.replace(old, "acc = 0;\nfor (rr = 0; rr < reps; rr += 1) {\nsh = mod(rr, 3);\nfor (j = 0; j < 8; j += 1) {")
    code = code.replace("yy = oy * 8 + j;", "yy = oy * 8 + j + sh;").replace("xx = ox * 8 + i;", "xx = ox * 8 + i + sh;")
    assert "+ sh;" in code
    tail = "    }\n}\nout1 = vec(acc, 0, 0, 1);"
    assert tail in code, "sum codebox tail changed: update amp_sum"
    return code.replace(tail, "    }\n}\n}\nout1 = vec(acc / reps, 0, 0, 1);")


def noise_field(h, w, seed=1):
    r = np.random.default_rng(seed)
    t = np.zeros((h, w, 4), F32)
    t[..., 0] = np.clip(0.5 + 0.25 * r.standard_normal((h, w)), 0, 1)
    t[..., 1] = np.clip(0.5 + 0.25 * r.standard_normal((h, w)), 0, 1)
    t[..., 3] = 1
    return t


def run_pass(code, tex, dim, params):
    out, r = bc.run_pass(code, [tex], dim=dim, params=params, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"pass failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out.reshape(dim[1], dim[0], 4)


def test_amplified_equals_shipped_at_one_rep():
    h, w = 144, 256
    tex = noise_field(h, w)
    base = {"width": w, "height": h}
    a = run_pass(DETECT, tex, (w, h), base)
    b = run_pass(amp_detect(DETECT), tex, (w, h), {**base, "reps": 1})
    check("detect: amplified at reps 1 vs shipped, max |difference|", float(np.abs(a - b).max()), 0.0)
    ih, iw, oh, ow = 144, 256, 18, 32
    tex = noise_field(ih, iw, 2)
    p = {"in_w": iw, "in_h": ih, "out_w": ow, "out_h": oh}
    a = run_pass(SUM, tex, (ow, oh), p)
    b = run_pass(amp_sum(SUM), tex, (ow, oh), {**p, "reps": 1})
    check("sum: amplified at reps 1 vs shipped, max |difference|", float(np.abs(a - b).max()), 0.0)


def row_cost(code, tex, dim, params):
    """Resolved ms per original pass from the slope against reps, plus the points; None when never GPU bound."""
    pts = []
    for reps in REPS:
        r = bc.measure(code, [tex], dim=dim, chain=K, params={**params, "reps": reps})
        if r.get("gpu_bound"):
            pts.append((reps, r["ms_per_pass"]))
            if len(pts) >= MAX_ROW_POINTS:
                break
    if len(pts) < 2:
        return None, pts
    x = np.array([p[0] for p in pts], float)
    y = np.array([p[1] for p in pts], float)
    slope = float(np.polyfit(x, y, 1)[0])
    return slope, pts


def test_cost_report():
    totals = {}
    for w, h in ((256, 256), (1920, 1080)):
        rows = []
        slope, pts = row_cost(amp_detect(DETECT), noise_field(h, w), (w, h), {"width": w, "height": h})
        rows.append((f"detect {w}x{h}", slope, pts))
        ih, iw = h, w
        for s in range(1, 5):
            oh, ow = -(-ih // 8), -(-iw // 8)
            slope, pts = row_cost(amp_sum(SUM), noise_field(ih, iw, s + 10), (ow, oh),
                                  {"in_w": iw, "in_h": ih, "out_w": ow, "out_h": oh})
            rows.append((f"s{s} {iw}x{ih}->{ow}x{oh}", slope, pts))
            ih, iw = oh, ow
        for name, slope, pts in rows:
            shown = f"{slope:.4f} ms per pass" if slope is not None else "NOT RESOLVED (never GPU bound up to reps 512)"
            note(name, f"{shown}; points (reps, ms per pass at that reps) {[(r, round(m, 3)) for r, m in pts]}")
        if all(r[1] is not None for r in rows):
            totals[(w, h)] = sum(r[1] for r in rows)
            note(f"{w}x{h} count chain, resolved", f"{totals[(w, h)]:.3f} ms per frame (detect + s1..s4; the detector is shared with the marks)")
        else:
            note(f"{w}x{h} count chain", "at least one row did not resolve; the sum of resolved rows is a lower bound")
    check("1920x1080 chain resolved", int((1920, 1080) in totals), 1)


if __name__ == "__main__":
    sys.exit(run(globals()))
