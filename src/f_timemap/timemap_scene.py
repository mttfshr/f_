"""
timemap_scene.py -- generates src/f_timemap/raw_ui.json: the frame store script, the read shader and their
wiring (.specify/f_timemap/plan.md).  Depth, Offset, Map, Interp and Freeze do not drive a pix, so their
widgets are wired here; their ids are looked up by varname in a build of the definition without this layer.
Run:  build/py.sh src/f_timemap/timemap_scene.py     (before a build)
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
sys.path[:0] = [str(REPO / "build"), str(HERE)]

RING, UNPACK, PHEAD, SLAB, PWRITTEN = "obj-raw-1", "obj-raw-2", "obj-raw-3", "obj-raw-4", "obj-raw-5"
OUT_PIX, ROUTE = "obj-5", "obj-4"
SHADER_PARAMS = {"depth": "depth", "offset": "offset", "map_mode": "mode", "interp": "interp"}


def obj(i, text, nin, nout, rect, otypes=None):
    return {"box": {"id": i, "maxclass": "newobj", "text": text, "numinlets": nin, "numoutlets": nout,
                    "outlettype": otypes or [""] * nout, "patching_rect": [float(v) for v in rect]}}


def line(src, so, dst, di):
    return {"patchline": {"source": [src, so], "destination": [dst, di]}}


def build(control_ids, reset_outlet):
    b = [obj(RING, "v8 f_timemap_ring.js vsynth", 2, 3, [400, 400, 180, 22]),
         obj(UNPACK, "unpack i i", 1, 2, [460, 440, 70, 22], ["int", "int"]),
         obj(PHEAD, "prepend param head", 1, 1, [460, 470, 120, 22]),
         obj(PWRITTEN, "prepend param written", 1, 1, [590, 470, 130, 22]),
         obj(SLAB, "jit.gl.slab vsynth @file f_timemap_read.jxs @inputs 2 @adapt 0 @dim 640 640 @type char",
             2, 2, [400, 540, 480, 22], ["jit_gl_texture", ""]),
         obj("obj-raw-6", "r dim", 0, 1, [900, 440, 40, 22]),
         obj("obj-raw-7", "route dim", 1, 2, [900, 470, 70, 22]),
         obj("obj-raw-8", "prepend dim", 1, 1, [900, 500, 80, 22])]
    ln = [line(RING, 0, SLAB, 0), line(RING, 1, UNPACK, 0), line(RING, 2, SLAB, 1),
          line(UNPACK, 0, PHEAD, 0), line(UNPACK, 1, PWRITTEN, 0),
          line(PHEAD, 0, SLAB, 0), line(PWRITTEN, 0, SLAB, 0),
          line(SLAB, 0, OUT_PIX, 0),
          line("obj-raw-6", 0, "obj-raw-7", 0), line("obj-raw-7", 0, "obj-raw-8", 0), line("obj-raw-8", 0, SLAB, 0)]
    n = 10
    for name, uniform in SHADER_PARAMS.items():
        p = f"obj-raw-{n}"
        b.append(obj(p, f"prepend param {uniform}", 1, 1, [100, 300 + 30 * (n - 10), 130, 22]))
        ln += [line(control_ids[name], 0, p, 0), line(p, 0, SLAB, 0)]
        n += 1
    b.append(obj("obj-raw-20", "prepend freeze", 1, 1, [250, 300, 90, 22]))
    ln += [line(control_ids["freeze"], 0, "obj-raw-20", 0), line("obj-raw-20", 0, RING, 0)]
    # Reset: the button or the `reset` message
    b += [{"box": {"id": "obj-raw-30", "maxclass": "button", "numinlets": 1, "numoutlets": 1, "outlettype": ["bang"],
                   "patching_rect": [250.0, 350.0, 24.0, 24.0], "presentation": 1,
                   "presentation_rect": [114.0, 40.0, 28.0, 28.0], "varname": "reset_button",
                   "hint": "Forget the stored frames and start again"}},
          {"box": {"id": "obj-raw-31", "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "text": "Reset",
                   "fontname": "Ableton Sans Light", "fontsize": 9.5, "textjustification": 1,
                   "patching_rect": [250.0, 376.0, 50.0, 18.0], "presentation": 1,
                   "presentation_rect": [103.0, 22.0, 50.0, 18.0], "varname": "lbl_reset"}},
          {"box": {"id": "obj-raw-32", "maxclass": "message", "numinlets": 2, "numoutlets": 1, "outlettype": [""],
                   "text": "reset", "patching_rect": [250.0, 400.0, 45.0, 22.0]}}]
    ln += [line("obj-raw-30", 0, "obj-raw-32", 0), line(ROUTE, reset_outlet, "obj-raw-30", 0),
           line("obj-raw-32", 0, RING, 0)]
    return {"raw_boxes": b, "raw_lines": ln, "raw_parameters": {}}


if __name__ == "__main__":
    import build_patcher as bp
    import definition
    out = HERE / "raw_ui.json"
    built = REPO / "package" / "patchers" / "f_timemap.maxpat"
    boxes = [x["box"] for x in json.loads(built.read_text())["patcher"]["boxes"]]
    ids = {x["varname"]: x["id"] for x in boxes if x.get("varname") and x["maxclass"].startswith("live.")}
    ids = {k: ids[k] for k in (*SHADER_PARAMS, "freeze")}
    route = next(x for x in boxes if x["id"] == ROUTE)["text"].split()[1:]
    out.write_text(json.dumps(build(ids, route.index("reset")), indent=1))
    print("wrote", out.relative_to(REPO), ids)
