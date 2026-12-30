"""test_stipple_static.py -- static guard for the f_stipple source-mode render trigger (2026-11-01): what an offline run
CAN verify about the built patcher. With nothing on the inlet, vs_inState does not make the jit.gl.pix draw (the f_quasi
bug, Matt live), so source mode has its own per-frame trigger: `r draw` -> [gate 1 1] -> pix inlet 0. The gate starts
open and vs_inState's connected flag closes it through [== 0], so a connected stipple renders once per frame.

  1  `r draw` reaches the pix only through the gate (data inlet 1 -> outlet 0 -> pix inlet 0), never directly
  2  the gate starts open ("gate 1 1") and its control inlet 0 is fed by [== 0], fed by vs_inState outlet 1
  3  the old paths are intact: vs_inState outlet 0 -> pix inlet 0, and its flag still reaches `prepend param src_mode`
  4  the output follows the render size (render_dim, size_stages only): pix `@adapt 0 @dim ...`, `r dim` -> pix,
     loadbang -> `s trig_res`. Unconnected, the pix otherwise adapts to vs_black (1x1; inferred) and draws one pixel.

  5  the tensor inlet (2026-12-24): inlet 1 -> its own vs_inState -> pix inlet 1; Follow and the render size reach pix inlet 0

NOT covered offline: that a bang to an unconnected pix really draws, and the unconnected output size (Matt, live).

Run:  tests/run.sh -q tests/modules/stipple/test_stipple_static.py   (the built patcher must be current:
      build/py.sh build/build_patcher.py src/f_stipple/definition.py)
"""
import json
import os

import paths as _paths  # noqa: F401  (puts build/ on the path)
import cords  # noqa: E402  (reads sends and receives as direct cords)
from harness import check, run  # noqa: E402

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))


def _patcher():
    d = cords.unroute(json.load(open(os.path.join(REPO, "package", "patchers", "f_stipple.maxpat")))["patcher"])
    boxes = {b["box"]["id"]: b["box"] for b in d["boxes"]}
    lines = [(tuple(l["patchline"]["source"]), tuple(l["patchline"]["destination"])) for l in d["lines"]]
    return boxes, lines


def _ids(boxes, text):
    return [i for i, b in boxes.items() if b.get("text", "") == text]


def _pix(boxes):
    pix = [i for i, b in boxes.items() if b.get("text", "").startswith("jit.gl.pix")]
    assert len(pix) == 1, pix
    return pix[0]


def _instate(boxes, lines, inlet):
    """The vs_inState whose texture feeds this inlet of the pix."""
    got = [s[0] for s, d in lines if d == (_pix(boxes), inlet) and s[1] == 0 and s[0] in _ids(boxes, "vs_inState")]
    assert len(got) == 1, got
    return got[0]


def test_r_draw_reaches_the_pix_only_through_the_gate():
    boxes, lines = _patcher()
    pix, rdraw, gate = _pix(boxes), _ids(boxes, "r draw"), _ids(boxes, "gate 1 1")
    assert len(rdraw) == 1 and len(gate) == 1, (rdraw, gate)
    check("r draw -> gate data inlet 1", 0 if ((rdraw[0], 0), (gate[0], 1)) in lines else 1, 0)
    check("gate outlet 0 -> pix inlet 0", 0 if ((gate[0], 0), (pix, 0)) in lines else 1, 0)
    direct = [1 for s, d in lines if s[0] == rdraw[0] and d[0] == pix]
    check("no direct r draw -> pix cord (it would render twice when connected)", len(direct), 0)


def test_gate_starts_open_and_is_closed_by_the_connected_flag():
    boxes, lines = _patcher()
    gate, eq, inst = _ids(boxes, "gate 1 1"), _ids(boxes, "== 0"), [_instate(boxes, lines, 0)]
    assert len(gate) == 1 and len(eq) == 1, (gate, eq)
    check("vs_inState outlet 1 -> [== 0] inlet 0", 0 if ((inst[0], 1), (eq[0], 0)) in lines else 1, 0)
    check("[== 0] -> gate control inlet 0", 0 if ((eq[0], 0), (gate[0], 0)) in lines else 1, 0)


def test_existing_trigger_and_src_mode_paths_intact():
    boxes, lines = _patcher()
    pix, inst = _pix(boxes), _instate(boxes, lines, 0)
    pre = _ids(boxes, "prepend param src_mode")
    assert len(pre) == 1, pre
    check("vs_inState outlet 0 -> pix inlet 0", 0 if ((inst, 0), (pix, 0)) in lines else 1, 0)
    check("vs_inState outlet 1 -> prepend param src_mode", 0 if ((inst, 1), (pre[0], 0)) in lines else 1, 0)
    check("prepend param src_mode -> pix inlet 0", 0 if ((pre[0], 0), (pix, 0)) in lines else 1, 0)


def test_output_follows_the_render_size():
    boxes, lines = _patcher()
    pix = _pix(boxes)
    text = boxes[pix]["text"]
    check("pix is @adapt 0 (the size is set, not adapted to vs_black's 1x1)", 0 if "@adapt 0" in text else 1, 0)
    check("pix has an explicit @dim", 0 if "@dim " in text else 1, 0)
    rdim = _ids(boxes, "r dim")
    assert len(rdim) == 1, rdim
    check("r dim -> pix inlet 0", 0 if ((rdim[0], 0), (pix, 0)) in lines else 1, 0)
    trig = _ids(boxes, "s trig_res")
    check("loadbang -> s trig_res (Vsynth re-sends the size)", 0 if trig and any(d[0] == trig[0] for _, d in lines) else 1, 0)


def test_tensor_inlet_follow_and_render_size():
    boxes, lines = _patcher()
    pix, pic, ten = _pix(boxes), _instate(boxes, lines, 0), _instate(boxes, lines, 1)
    check("the tensor has a vs_inState of its own", 0 if ten != pic else 1, 0)
    src = [boxes[s[0]] for s, d in lines if d == (ten, 0)]
    check("a bpatcher inlet labeled tensor feeds it", 0 if [b for b in src if b["maxclass"] == "inlet" and b["comment"].startswith("tensor")] else 1, 0)
    for name in ("width", "height"):
        pre = _ids(boxes, f"prepend param {name}")
        check(f"{name} -> pix inlet 0", 0 if len(pre) == 1 and ((pre[0], 0), (pix, 0)) in lines else 1, 0)
    box = [i for i, b in boxes.items() if b.get("varname") == "follow"]
    att = [d[0] for s, d in lines if box and s == (box[0], 0)]
    check("Follow -> attrui -> pix inlet 0", 0 if att and boxes[att[0]].get("attr") == "follow" and ((att[0], 0), (pix, 0)) in lines else 1, 0)


def test_zoom_is_applied_once_to_the_displaced_outlet():
    """Regression (2026-11-06): disp_uv divided by zoom a second time, so zoom != 1 magnified the displaced
    outlet by 1/zoom^2 against the hash's 1/zoom. Exact at zoom 1, so the contract bench cannot see it."""
    boxes, _ = _patcher()
    code = boxes[_pix(boxes)].get("patcher", {})
    text = json.dumps(code)
    check("no second divide by zoom in disp_uv", 0 if "along_disp / max(zoom" not in text else 1, 0)
    check("disp_uv takes the zoomed coords as they are", 0 if "disp_uv = vec(along_disp, across_disp)" in text else 1, 0)


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
