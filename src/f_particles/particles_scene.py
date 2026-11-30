"""
particles_scene.py -- generates src/f_particles/raw_ui.json: the raw layer of f_particles (spec.md FR-006, plan.md), derived by script like
src/f_caustic/scatter_scene.py. Written 2026-11-29 (Claude, offline); never opened in Max.

Boxes (ids obj-raw-N; builder ids as strings): the state adapter slab and the scatter scene (one points mesh, `package/code/f_particles_points.jxs`, additive
blend into a 1024 x 1024 float32 `jit.gl.node` capture), the seed loader (the builder's `static` boxes, replicated here because a static mod inlet can only feed the
PRIMARY pix and the seed belongs to the update stage), the reset network (f_cgl's pattern: `reset_gate` stays 1 for three draw bangs, never a timer), and the
frame counters for respawn (`rphase` = fract(frame * 0.61803398875), `roff` = (frame * 7919 + 13) mod 262144).
Builder ids this relies on (chain order comp, update, pass; build/spec.md): comp obj-5 (primary), update and pass at the computed support base (see UPDATE and PASS below), the route box obj-4.
Run:  python3 src/f_particles/particles_scene.py
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
import sys
sys.path[:0] = [str(REPO / "build"), str(HERE)]
import build_patcher as bp   # noqa: E402  (chain_id_base: where the builder puts the support pix ids)
import definition as _defn   # noqa: E402  (its params; it tolerates a missing or stale raw_ui.json)

NODE, SHADER = "#0.pnode", "#0.ps"
# Builder ids this layer addresses. The support pix ids start at obj-50 only below 10 widgets; from 10 up they start after the per-control objects
# (build_patcher.chain_id_base), so they are COMPUTED from the definition's controls, never typed (2026-11-29: adding three controls moved update from obj-50 to obj-52).
_UI = [p for p in _defn.patcher["params"] if p["type"] not in ("raw_ui", "internal", "bypass")]
_BASE = bp.chain_id_base(len(_UI))
COMP, UPDATE, PASS, ROUTE = "obj-5", f"obj-{_BASE}", f"obj-{_BASE + 1}", "obj-4"      # chain order: comp (primary), update, pass
RESET_ROUTE_OUTLET = len(_UI)       # `reset` is appended to the route after the controls; test_particles_build.py checks it against the built patcher
N_STATE, CAPTURE = 512, 1024
SEED_FILE = "f_particles_seed512.jxf"


def box(i, cls, rect, **kw):
    b = {"id": f"obj-raw-{i}", "maxclass": cls, "patching_rect": [float(v) for v in rect]}
    b.update(kw)
    return {"box": b}


def obj(i, text, nin, nout, rect, otypes=None):
    return box(i, "newobj", rect, text=text, numinlets=nin, numoutlets=nout, outlettype=otypes or [""] * nout)


def msg(i, text, rect):
    return box(i, "message", rect, text=text, numinlets=2, numoutlets=1, outlettype=[""])


def line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"      # int = a raw box, str = a full id
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


def build():
    b, ln = [], []
    # --- the scatter scene -------------------------------------------------------------------------------------
    b += [obj(1, "jit.gl.slab vsynth @inputs 1 @rectangle 0 @type float32", 1, 2, [20, 700, 330, 22], ["jit_gl_texture", ""]),
          obj(2, "route out_name", 1, 2, [20, 730, 100, 22]),
          obj(3, "prepend texture", 1, 1, [20, 760, 110, 22]),
          obj(4, "r draw", 0, 1, [180, 700, 50, 22], ["bang"]),
          msg(5, "getout_name", [180, 730, 90, 22]),
          obj(6, f"jit.gl.node vsynth @capture 1 @name {NODE} @type float32 @adapt 0 @dim {CAPTURE} {CAPTURE} @erase_color 0 0 0 0", 1, 3, [400, 700, 400, 22], ["jit_gl_texture", "", ""]),
          obj(7, f"jit.gl.shader vsynth @name {SHADER} @file f_particles_points.jxs", 1, 2, [20, 800, 330, 22]),
          obj(8, "jit.gl.gridshape vsynth @shape plane @dim 2 2 @matrixoutput 1 @automatic 0", 1, 2, [20, 830, 400, 22], ["jit_matrix", ""]),
          obj(9, f"jit.gl.mesh {NODE} @draw_mode points @shader {SHADER} @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0",
              1, 2, [20, 870, 600, 22], ["", ""]),
          obj(10, "loadbang", 1, 1, [640, 700, 60, 22], ["bang"]),
          obj(11, "delay 300", 2, 1, [640, 730, 60, 22], ["bang"]),
          obj(12, "t b b b b b b", 1, 6, [640, 760, 100, 22], ["bang"] * 6),
          msg(13, "param weight 1", [640, 800, 90, 22]),
          msg(15, f"param n {N_STATE}", [840, 800, 90, 22]),
          msg(17, f"dim {N_STATE} {N_STATE}, bang", [1040, 800, 110, 22]),
          msg(18, f"param nstate {N_STATE}", [1160, 800, 110, 22])]
    ln += [line(UPDATE, 0, 1, 0),                      # the update stage's new state -> the adapter slab
           line(4, 0, 5, 0), line(5, 0, 1, 0),         # every draw: ask the slab for its name
           line(1, 1, 2, 0), line(2, 0, 3, 0), line(3, 0, 9, 0),     # name -> `texture <name>` -> the mesh
           line(8, 0, 9, 0),                           # the lattice matrix -> the mesh
           line(6, 0, COMP, 1),                        # the capture -> the composite stage (its second inlet)
           line(10, 0, 11, 0), line(11, 0, 12, 0),
           line(12, 5, 18, 0), line(18, 0, UPDATE, 0),         # the state size, the first message after the delay
           line(12, 4, 13, 0), line(13, 0, 7, 0), line(12, 2, 15, 0), line(15, 0, 7, 0),
           line(12, 0, 17, 0), line(17, 0, 8, 0)]    # the lattice message goes out LAST (the left outlet); no init `dim` for the capture: the render-size broadcast sets it
    # (an init `dim 1024 1024` after the broadcast reset the capture to a square while the shader kept the render size: no particles, 2026-11-29)
    # --- the capture follows the RENDER size (Matt, 2026-11-29: the dots were stretched sideways at 16:9 because the capture was a fixed square): `dim W H` from Vsynth
    #     sets the node's size, the shader's resx / resy and the composite's capw / caph (its dilation taps are one capture pixel).
    b += [obj(60, "r dim", 0, 1, [400, 600, 40, 22], ["dim"]),
          obj(61, "route dim", 1, 2, [400, 630, 70, 22]),
          msg(62, "dim $1 $2", [400, 660, 70, 22]),
          obj(63, "unpack i i", 1, 2, [500, 630, 70, 22], ["int", "int"]),
          obj(64, "prepend param resx", 1, 1, [500, 660, 120, 22]),
          obj(65, "prepend param resy", 1, 1, [640, 660, 120, 22]),
          obj(66, "prepend param capw", 1, 1, [500, 690, 120, 22]),
          obj(67, "prepend param caph", 1, 1, [640, 690, 120, 22])]
    ln += [line(60, 0, 61, 0), line(61, 0, 62, 0), line(62, 0, 6, 0), line(61, 0, 63, 0),
           line(63, 0, 64, 0), line(64, 0, 7, 0), line(63, 1, 65, 0), line(65, 0, 7, 0),
           line(63, 0, 66, 0), line(66, 0, COMP, 0), line(63, 1, 67, 0), line(67, 0, COMP, 0)]
    # --- the seed texture (the builder's static boxes, fed to the update stage's third inlet) -------------------
    b += [obj(20, "loadbang", 1, 1, [900, 20, 58, 22], ["bang"]),
          obj(21, "t b b", 1, 2, [900, 50, 40, 22], ["bang", "bang"]),
          msg(22, f"read {SEED_FILE}, bang", [930, 80, 190, 22]),
          obj(23, f"jit.matrix 4 float32 {N_STATE} {N_STATE}", 1, 2, [930, 110, 190, 22], ["jit_matrix", ""]),
          obj(24, "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", 1, 2, [900, 140, 300, 22], ["jit_gl_texture", ""])]
    ln += [line(20, 0, 21, 0), line(21, 1, 22, 0), line(22, 0, 23, 0), line(23, 0, 24, 0), line(21, 0, 24, 0), line(24, 0, UPDATE, 2)]
    # --- reset (f_cgl's pattern): button / `reset` message / load -> reset_gate 1 for three draws -> 0 ------------
    b += [box(30, "button", [30, 300, 24, 24], numinlets=1, numoutlets=1, outlettype=["bang"], presentation=1,
              presentation_rect=[152.0, 164.0, 28.0, 28.0], varname="reset_button", hint="Return every particle to its seed position"),
          box(31, "comment", [30, 326, 50, 18], fontname="Ableton Sans Light", fontsize=9.5, numinlets=1, numoutlets=0, presentation=1,
              presentation_rect=[141.0, 146.0, 50.0, 18.0], text="Reset", textjustification=1, varname="lbl_reset"),
          obj(32, "t b b", 1, 2, [30, 360, 40, 22], ["bang", "bang"]),
          obj(33, "loadbang", 1, 1, [120, 300, 60, 22], ["bang"]),
          obj(34, "delay 400", 2, 1, [120, 330, 60, 22], ["bang"]),
          msg(35, "0", [90, 400, 30, 22]),
          msg(36, "param reset_gate 1", [30, 400, 110, 22]),
          obj(37, "r draw", 0, 1, [200, 400, 50, 22], ["bang"]),
          obj(38, "i", 2, 1, [200, 430, 30, 22], ["int"]),
          obj(39, "+ 1", 2, 1, [240, 460, 30, 22], ["int"]),
          obj(40, "sel 2", 2, 2, [200, 460, 40, 22], ["bang", ""]),
          msg(41, "param reset_gate 0", [200, 490, 120, 22])]
    ln += [line(ROUTE, RESET_ROUTE_OUTLET, 32, 0), line(30, 0, 32, 0), line(33, 0, 34, 0), line(34, 0, 32, 0),
           line(32, 1, 35, 0), line(35, 0, 38, 1), line(32, 0, 36, 0), line(36, 0, UPDATE, 0),
           line(37, 0, 38, 0), line(38, 0, 39, 0), line(39, 0, 38, 1),
           line(38, 0, 40, 0), line(40, 0, 41, 0), line(41, 0, UPDATE, 0)]
    # --- respawn counters: the frame number -> rphase, roff -------------------------------------------------------
    b += [obj(50, "r draw", 0, 1, [400, 300, 50, 22], ["bang"]),
          obj(51, "counter 0 262143", 5, 4, [400, 330, 110, 22], ["int", "", "", "int"]),
          obj(52, "expr $i1*0.61803398875 - floor($i1*0.61803398875)", 1, 1, [400, 370, 330, 22], ["float"]),
          obj(53, "prepend param rphase", 1, 1, [400, 400, 140, 22]),
          obj(54, "expr ($i1*7919+13) % 262144", 1, 1, [750, 370, 190, 22], ["int"]),
          obj(55, "prepend param roff", 1, 1, [750, 400, 130, 22])]
    ln += [line(50, 0, 51, 0), line(51, 0, 52, 0), line(52, 0, 53, 0), line(53, 0, UPDATE, 0),
           line(51, 0, 54, 0), line(54, 0, 55, 0), line(55, 0, UPDATE, 0)]
    return {"raw_boxes": b, "raw_lines": ln, "raw_parameters": {}}


def main():
    out = HERE / "raw_ui.json"
    out.write_text(json.dumps(build(), indent=1))
    print("wrote", out.relative_to(HERE.parent.parent))


if __name__ == "__main__":
    main()
