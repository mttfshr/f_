"""f_tf_hatch: the hand-wired parts of the Lines style (raw ids in definition.py must still name the right boxes).

Run:  tests/run.sh -q tests/build/test_tf_hatch_wiring.py
"""
import json
import re
import sys

import paths as _paths
from harness import check, run

P = json.loads((_paths.REPO / "package" / "patchers" / "f_tf_hatch.maxpat").read_text())["patcher"]
BOX = {b["box"]["id"]: b["box"] for b in P["boxes"]}
CORDS = {(tuple(l["patchline"]["source"]), tuple(l["patchline"]["destination"])) for l in P["lines"]}
JS = (_paths.REPO / "package" / "javascript" / "f_hatch_style.js").read_text()


def ok(label, cond):
    check(label, 0 if cond else 1, 0)


def find(sub):
    hits = [i for i, b in BOX.items() if sub == b.get("varname") or (b.get("maxclass") == "newobj" and sub in b.get("text", "") and sub != "lines_on")]
    assert len(hits) == 1, (sub, hits)
    return hits[0]


def stage(name):
    return find(f"@name #0_hatch_stage_{name} ")


def test_style_script_wiring():
    js, menu = find("js f_hatch_style.js"), find("lines_on")
    pre, size = find("prepend style"), find("prepend size")
    ok("menu -> prepend style -> script", ((menu, 0), (pre, 0)) in CORDS and ((pre, 0), (js, 0)) in CORDS)
    ok("render size -> script", ((find("route dim"), 0), (size, 0)) in CORDS and ((size, 0), (js, 0)) in CORDS)
    state, src = [s[0] for (s, d) in CORDS if d[0] == find("prepend param src_stroke")][0], find("prepend source")
    ok("second inlet's connected flag -> script", ((state, 1), (src, 0)) in CORDS and ((src, 0), (js, 0)) in CORDS)
    ok("script -> thispatcher", ((js, 0), (find("thispatcher"), 0)) in CORDS)
    for name in ("blur_h", "along", "across"):
        ok(f"grid params -> {name}", ((js, 1), (stage(name), 0)) in CORDS)
    sized = {d for (s, d) in CORDS if s == (js, 2)}
    ok("dim -> exactly the six loop stages", sized == {(stage(n), 0) for n in ("blur_h", "blur_v", "axis", "along", "across", "hold")})


def test_loop():
    ok("tensor -> blur_h", (("obj-3", 0), (stage("blur_h"), 0)) in CORDS)
    for a, b, i in (("across", "hold", 0), ("hold", "along", 1), ("along", "across", 0), ("axis", "along", 0),
                    ("axis", "across", 1), ("across", "e3", 1), ("axis", "e3", 2), ("pre_v", "e3", 3)):
        ok(f"{a} -> {b} inlet {i}", ((stage(a), 0), (stage(b), i)) in CORDS)


def test_script_names_exist():
    names = {b.get("varname") for b in BOX.values()}
    listed = re.findall(r'"([a-z_0-9]+)"', JS[JS.index("var PICTURE"):JS.index("function style")])
    missing = [n for n in listed if n not in names]
    ok(f"every scripted box exists (missing: {missing})", not missing)


if __name__ == "__main__":
    sys.exit(run(globals()))
