"""The band editor of the built f_hue_processor: dragging the strip and typing in the number boxes must give the
shader the same band, and the strip must show it (T001). Runs the shipped patcher's cords and scripts in Node
(hue_band_sim.js); Max's own objects are stand-ins, so a live look is still needed. Skipped without Node.
"""
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import paths as _paths  # noqa: F401  (puts build/ on the path)
import cords  # noqa: E402  (reads sends and receives as direct cords)
from harness import check, note, run  # noqa: E402

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
PATCH = ROOT / "package/patchers/f_hue_processor.maxpat"
JS = ROOT / "package/javascript"
NODE = shutil.which("node")


def sim(steps, patch=PATCH):
    d = json.loads(Path(patch).read_text())
    cords.unroute(d["patcher"])           # the stand-in Max has no send or receive
    with tempfile.TemporaryDirectory() as t:
        direct = Path(t) / "direct.maxpat"
        direct.write_text(json.dumps(d))
        r = subprocess.run([NODE, str(HERE / "hue_band_sim.js"), str(direct), str(JS), json.dumps(steps)],
                           capture_output=True, text=True, check=True)
    return json.loads(r.stdout)


def error(state, lo, hi):
    """Largest difference in degrees from the band lo..hi, over the shader, the strip and the boxes."""
    p = state["pix"]
    got = [p.get("hue_center", 1e3) - p.get("hue_lower", 1e3), p.get("hue_center", 1e3) + p.get("hue_upper", 1e3),
           min(state["strip"]), max(state["strip"]), min(state["boxes"]), max(state["boxes"])]
    return max(abs(a - b) for a, b in zip(got, [lo, hi] * 3))


def test_load_type_and_drag_agree():
    if not NODE:
        note("skipped: Node is not installed")
        return
    s = sim([["load"], ["type", "hue_lower", 40.0], ["type", "hue_upper", 200.0],
             ["drag", 40.0, 60.0], ["drag", 200.0, 180.0], ["drag", 120.0, 150.0]])
    for state, (lo, hi), what in zip(s, [(84, 156), (40, 156), (40, 200), (60, 200), (60, 180), (90, 210)],
                                     ["at load", "low typed", "high typed", "low dragged", "high dragged", "band dragged"]):
        check(f"{what}: shader, strip and boxes all give {lo} to {hi}", error(state, lo, hi), 1e-6)


def test_ends_in_either_order():
    """A preset recalls the two boxes one at a time, so one can pass the other on the way."""
    if not NODE:
        note("skipped: Node is not installed")
        return
    s = sim([["load"], ["type", "hue_lower", 220.0], ["type", "hue_upper", 300.0],
             ["type", "hue_lower", 340.0], ["drag", 300.0, 280.0]])
    check("low passes the old high: band 156 to 220", error(s[1], 156, 220), 1e-6)
    check("then high arrives: 220 to 300", error(s[2], 220, 300), 1e-6)
    check("boxes swapped: 300 to 340", error(s[3], 300, 340), 1e-6)
    check("dragging from swapped boxes: 280 to 340", error(s[4], 280, 340), 1e-6)


def test_the_old_binding_is_caught():
    """Mutation: binding the high box straight to hue_upper again (degrees into a half-width) must fail."""
    if not NODE:
        note("skipped: Node is not installed")
        return
    d = json.loads(PATCH.read_text())
    for b in d["patcher"]["boxes"]:
        if b["box"].get("varname") == "hue_upper":
            b["box"]["param_connect"] = "jit.gl.pix_AA::hue_upper"
    lines = d["patcher"]["lines"]
    d["patcher"]["lines"] = [l for l in lines if l["patchline"]["destination"] != ["obj-910", 1]]
    with tempfile.TemporaryDirectory() as t:
        bad = Path(t) / "bad.maxpat"
        bad.write_text(json.dumps(d))
        e = error(sim([["load"], ["type", "hue_upper", 200.0]], bad)[1], 84, 200)
    check("the old binding is off by more than 10 degrees", max(10.0 - e, 0.0), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
