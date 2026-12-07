"""
f_timemap -- per-pixel frame delay (slit scan, time displacement); .specify/f_timemap/.  Input to build/build_patcher.py.
Written 2026-12-06 (Claude, offline); not opened in Max.

  v8 f_timemap_ring.js    keeps the last 60 frames in a 3D texture
  f_timemap_read.jxs      on jit.gl.slab: each pixel reads offset + map * depth frames back
  out pix                 black with no source; bypass = the source

Regenerate the raw layer:  build/py.sh src/f_timemap/timemap_scene.py
Build:                     build/py.sh build/build_patcher.py src/f_timemap/definition.py
"""
import json
from pathlib import Path

_HERE = Path(__file__).resolve().parent
_RAW = json.loads((_HERE / "raw_ui.json").read_text()) if (_HERE / "raw_ui.json").exists() else {}
_RING, _SLAB = "obj-raw-1", "obj-raw-4"
_HAS_RAW = bool(_RAW)

patcher = {
    "name":      "f_timemap",
    "prefix":    "timemap",
    "title":     "Timemap",
    "archetype": "dual",

    "bypass_mode":   "param",
    "bypass_target": ["out"],
    "render_dim":    {"size_stages": ["out"]},

    "presentation_width":  150,
    "presentation_height": 120,

    "pix_chain": [
        {"id": "out", "name": "#0_timemap_out", "gen": "codebox_out.gen", "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 640 640", "primary": True},
    ],

    # Inlet 0 through vs_inState: to the frame store, and to the out stage for bypass.
    "inlet_fanout": {"texture": [["out", 1]] + ([[_RING, 0]] if _HAS_RAW else []),
                     "state": ["out"], "state_param": "src_mode"},

    "mod_inlets": [
        {"type": "texture", "label": "time map (red: 0 = now, 1 = Depth frames back)", "vs_instate": True,
         "state_param": "map_on", **({"fanout": [[_RING, 1]], "state_nodes": [_SLAB]} if _HAS_RAW else {})},
    ],

    "outlets": [{"comment": "texture out"}],

    "params": [
        {"name": "depth", "type": "float", "min": 0.0, "max": 59.0, "default": 59.0, "label": "Depth", "pix_wire": False,
         "hint": "Frames back where the time map is 1 (white). 0 shows the live picture."},
        {"name": "offset", "type": "float", "min": 0.0, "max": 59.0, "default": 0.0, "label": "Offset", "pix_wire": False,
         "hint": "Frames back added everywhere. With Freeze on, sweep it to move through the stored frames."},
        {"name": "map_mode", "type": "menu", "options": ["Ramp X", "Ramp Y", "Radial"], "default": 0, "label": "Map",
         "pix_wire": False, "hint": "The built-in time map, used when nothing is patched into the second inlet."},
        {"name": "interp", "type": "menu", "options": ["Step", "Blend"], "default": 1, "label": "Interp",
         "pix_wire": False, "hint": "Step: whole frames. Blend: mixes neighboring frames."},
        {"name": "freeze", "type": "menu", "options": ["Off", "On"], "default": 0, "label": "Freeze",
         "pix_wire": False, "hint": "On: stop storing new frames; the 60 held ones stay."},
        {"name": "reset", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},
        {"name": "src_mode", "type": "internal"},
    ],

    "raw_boxes":      _RAW.get("raw_boxes", []),
    "raw_lines":      _RAW.get("raw_lines", []),
    "raw_parameters": _RAW.get("raw_parameters", {}),
}


# BEGIN overrides (build/capture.py rewrites only this block)
# Dials and Reset on the top row, the three choices on the second
patcher["overrides"] = {'map_mode.ctl': {'presentation_rect': [4.0, 102.0, 44.0, 15.0]}, 'map_mode.label': {'presentation_rect': [1.0, 84.0, 50.0, 18.0]}, 'interp.ctl': {'presentation_rect': [53.0, 102.0, 44.0, 15.0]}, 'interp.label': {'presentation_rect': [50.0, 84.0, 50.0, 18.0]}, 'freeze.ctl': {'presentation_rect': [102.0, 102.0, 44.0, 15.0]}, 'freeze.label': {'presentation_rect': [99.0, 84.0, 50.0, 18.0]}}
# END overrides
