"""
test_blur_js.py -- f_blur's script (package/javascript/f_blur.js, run in Node) against the mirror's plan and the sizes of
.specify/stable/f_blur/plan.md. Nothing here runs Max.

Run:  tests/run.sh -q tests/modules/blur/test_blur_js.py
"""
import json
import shutil
import subprocess
import sys
from pathlib import Path

from harness import check, run, skip  # noqa: E402

import blur_mirror as m

SCRIPT = Path(__file__).with_name("run_script.js")


def node(**q):
    if not shutil.which("node"):
        skip("node not installed")
    r = subprocess.run(["node", str(SCRIPT), json.dumps(q)], capture_output=True, text=True)
    if r.returncode:
        raise AssertionError(r.stderr[-800:])
    return json.loads(r.stdout)


def test_plan_and_sizes():
    cases = [(wd, w, h) for w, h in ((1920, 1080), (641, 359), (3840, 2160))
             for wd in (0.0, 0.002, 0.0037, 0.005, 0.02, 0.05, 0.1, 0.2)]
    wrong, sigma_off = [], 0.0
    for (width, w, h), s in zip(cases, node(cases=cases)):
        levels, sigma = m.plan(width, h)
        L = s["levels"]
        sizes = [[-(-w // 2 ** k) + m.MARGIN * 2 ** (levels - k), -(-h // 2 ** k) + m.MARGIN * 2 ** (levels - k)]
                 for k in range(1, levels + 1)]
        small = sizes[-1] if sizes else [w, h]
        want = sizes + [small, small, [w, h]]
        gates = [1 if levels else 2] + [1 if k < levels else 2 if k == levels else 0 for k in range(1, 7)]
        if L != levels or [t["dim"] for t in s["stages"]] != want or s["gates"] != gates:
            wrong.append((width, w, h, L, levels))
        sigma_off = max(sigma_off, abs(dict(s["stages"][L]["params"])["sigma"] - sigma))
    check(f"levels, sizes and gates in {len(cases)} cases (wrong: {wrong[:3]})", len(wrong), 0)
    check("small sigma against the mirror", sigma_off, 1e-9)


def test_a_stage_is_resized_only_when_its_size_changes():
    sent = node(messages=[["dim", 1920, 1080], ["width", 0.02], ["width", 0.021], ["width", 0.05]])
    parts, part = [], None
    for msg in sent:
        if msg[0] == "--":
            part = []
            parts.append(part)
        else:
            part.append(msg)
    dims = [[x for x in p if x[1:2] == ["dim"]] for p in parts]
    check("the render size sizes the stages", 0 if dims[0] else 1, 0)
    check("a Width inside one level resizes nothing", len(dims[2]), 0)
    check("crossing a level resizes", 0 if dims[3] else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
