"""
particles_scene.py -- generates the standalone scatter scenes of the f_particles spike (T2.2), derived by script like
src/f_caustic/scatter_scene.py (which it imports for the Graph helper): one patcher per mesh budget,
  tests/bench/particles_points_standalone_k4.maxpat    4 meshes   (for N = 1024: 4 x 1M points)
  tests/bench/particles_points_standalone_k16.maxpat  16 meshes  (for N = 512)
  tests/bench/particles_points_standalone_k64.maxpat  64 meshes  (for N = 256)
so that meshes x points stays near f_caustic's 4.2M vertices (about 200 MB). Written 2026-11-29 (Claude, offline); never opened in Max.

  inlet 0   control messages + the particle STATE as a matrix (R, G = position in [0, 1)); the texture message is the control
            route's reject outlet, as in f_caustic's scene
  outlet 0  the jit.gl.node float32 capture
Control tokens (route weight r n k, n LAST so the lattice is built once): weight = intensity per splat, r = capture size,
n = state size (the lattice is n x n), k = how many of the meshes draw (the others are disabled). Every enabled mesh draws
the SAME point set into the capture, so the cost per frame grows with k and its slope is the cost of one scatter (the
amplified method: the module bench cannot see a pass cheaper than its 16.7 ms pacing; see ideas/f_particles_spike.md T2.2).
Run:  python3 tests/records/particles_scene.py        writes the three patchers
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
sys.path.insert(0, str(REPO / "src" / "f_caustic"))
import scatter_scene as sc  # noqa: E402

NODE = "#0.pnode"
SHADER = "#0.ps"
CTRL = "obj-920"
TOKENS = ("weight", "r", "n", "k", "ry")   # ry = capture height (send it BEFORE r: r is the hot side of the pak); 1920 x 1080 rows use r 1920, ry 1080
KS = (4, 16, 64)


def scene(kmax):
    g = sc.Graph()
    g.port("in0", "inlet", [20, 20, 30, 22])
    g.port("out0", "outlet", [20, 900, 30, 22])
    g.obj(CTRL, "route " + " ".join(TOKENS), 1, len(TOKENS) + 1, [20, 60, 60 + 60 * len(TOKENS), 22])
    g.wire("in0", 0, CTRL, 0)

    # the state adapter: a normalized 2D float32 texture (a vertex program wants a sampler2D), name -> `texture <name>`
    g.obj("obj-901", "jit.gl.slab vsynth @inputs 1 @rectangle 0 @type float32", 1, 2, [20, 120, 330, 22],
          ["jit_gl_texture", ""])
    g.obj("obj-903", "route out_name", 1, 2, [20, 160, 100, 22])
    g.obj("obj-906", "prepend texture", 1, 1, [20, 200, 110, 22])
    g.wire(CTRL, len(TOKENS), "obj-901", 0)                 # the reject outlet: the jit_matrix (state) message
    g.wire("obj-901", 1, "obj-903", 0)
    g.wire("obj-903", 0, "obj-906", 0)
    g.obj("obj-907", "r draw", 0, 1, [180, 90, 50, 22])
    g.msg("obj-908", "getout_name", [180, 120, 90, 22])
    g.wire("obj-907", 0, "obj-908", 0)
    g.wire("obj-908", 0, "obj-901", 0)

    g.obj("obj-909", f"jit.gl.node vsynth @capture 1 @name {NODE} @type float32 @adapt 0 @dim 1024 1024 @erase_color 0 0 0 0",
          1, 3, [400, 300, 400, 22], ["jit_gl_texture", "", ""])
    g.obj("obj-910", f"jit.gl.shader vsynth @name {SHADER} @file f_particles_points.jxs", 1, 2, [20, 300, 330, 22])
    g.obj("obj-911", "jit.gl.gridshape vsynth @shape plane @dim 2 2 @matrixoutput 1 @automatic 0", 1, 2,
          [20, 400, 400, 22], ["jit_matrix", ""])
    g.wire("obj-909", 0, "out0", 0)

    for i in range(kmax):
        mid = f"obj-m{i}"
        g.obj(mid, f"jit.gl.mesh {NODE} @draw_mode points @shader {SHADER} @blend_enable 1 @blend_mode 1 1 "
                   f"@depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable {1 if i == 0 else 0}",
              1, 2, [20 + (i % 8) * 150, 480 + (i // 8) * 30, 140, 22], ["", ""])
        g.wire("obj-911", 0, mid, 0)
        g.wire("obj-906", 0, mid, 0)
        g.obj(f"obj-e{i}", f"expr $i1 > {i}", 1, 1, [20 + (i % 8) * 150, 700 + (i // 8) * 30, 100, 22])
        g.obj(f"obj-p{i}", "prepend enable", 1, 1, [20 + (i % 8) * 150, 700 + (i // 8) * 30 + 60, 110, 22])
        g.wire(CTRL, 3, f"obj-e{i}", 0)
        g.wire(f"obj-e{i}", 0, f"obj-p{i}", 0)
        g.wire(f"obj-p{i}", 0, mid, 0)

    g.obj("obj-921", "prepend param weight", 1, 1, [20, 350, 130, 22])
    g.obj("obj-923", "prepend param resx", 1, 1, [160, 350, 120, 22])
    g.obj("obj-928", "prepend param resy", 1, 1, [160, 380, 120, 22])
    g.obj("obj-927", "prepend param n", 1, 1, [290, 350, 110, 22])
    g.obj("obj-937", "pak 1024 1024", 1, 1, [440, 320, 90, 22])
    g.msg("obj-924", "dim $1 $2", [440, 350, 70, 22])
    g.msg("obj-925", "dim $1 $1, bang", [520, 350, 110, 22])
    g.wire(CTRL, 0, "obj-921", 0)
    g.wire(CTRL, 1, "obj-923", 0)
    g.wire(CTRL, 4, "obj-928", 0)
    g.wire(CTRL, 4, "obj-937", 1)
    g.wire(CTRL, 1, "obj-937", 0)
    g.wire("obj-937", 0, "obj-924", 0)
    g.wire(CTRL, 2, "obj-927", 0)
    g.wire(CTRL, 2, "obj-925", 0)
    for src in ("obj-921", "obj-923", "obj-928", "obj-927"):
        g.wire(src, 0, "obj-910", 0)
    g.wire("obj-924", 0, "obj-909", 0)
    g.wire("obj-925", 0, "obj-911", 0)

    # a sane default at load (the bench sends its own tokens, n last): capture 1024, weight 1, one mesh, a 64 x 64 lattice
    g.obj("obj-935", "loadbang", 0, 1, [640, 60, 70, 22], ["bang"])
    g.msg("obj-936", "r 1024, weight 1, k 1, n 64", [640, 100, 330, 22])
    g.wire("obj-935", 0, "obj-936", 0)
    g.wire("obj-936", 0, CTRL, 0)
    return {"patcher": {"fileversion": 1, "appversion": dict(sc.APPVERSION), "classnamespace": "box",
                        "rect": [100.0, 100.0, 1300.0, 960.0], "boxes": g.boxes, "lines": g.lines}}


def main():
    out = REPO / "tests" / "bench"
    for k in KS:
        p = out / f"particles_points_standalone_k{k}.maxpat"
        p.write_text(json.dumps(scene(k), indent=2))
        print("wrote", p.relative_to(REPO))


if __name__ == "__main__":
    main()
