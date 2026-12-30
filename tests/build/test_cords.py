"""
test_cords.py -- offline checks of build/cords.py (the edit view's sends and receives). No Max needed.

Run:  tests/run.sh tests/build/test_cords.py
"""
import paths as _paths            # noqa: F401  (puts build/ on the path)
import sys
from collections import Counter

from harness import check, run

import cords                      # noqa: E402


def _box(i, maxclass="newobj", text="", x=0.0, y=0.0, w=60.0, nin=1, nout=1, **kw):
    return {"box": {"id": i, "maxclass": maxclass, "text": text, "numinlets": nin, "numoutlets": nout,
                    "patching_rect": [x, y, w, 22.0], **kw}}


def _cord(a, o, b, i=0):
    return {"patchline": {"source": [a, o], "destination": [b, i]}}


def _patcher():
    """one dial writing two pix stages (the builder's shared and extra attrui), a prepend, and a texture"""
    return {"boxes": [
        _box("in", "inlet", y=20),
        _box("dial", "live.dial", x=60, y=250), _box("dial2", "live.dial", x=170, y=250),
        _box("shared", "attrui", x=60, y=310, attr="gain", varname="g"), _box("extra", "attrui", x=400, y=170, attr="gain"),
        _box("one", "attrui", x=170, y=310, attr="decay"),
        _box("byp", text="prepend param bypass_gate", x=900, y=160),
        _box("a", text="jit.gl.pix vsynth @name #0_a", x=30, y=380, w=200, nin=2),
        _box("b", text="jit.gl.pix vsynth @name #0_b", x=30, y=430, w=200),
        _box("out", "outlet", x=30, y=500),
    ], "lines": [
        _cord("in", 0, "a"), _cord("dial", 0, "shared"), _cord("dial", 0, "extra"), _cord("dial2", 0, "one"),
        _cord("shared", 0, "a"), _cord("shared", 0, "b"), _cord("extra", 0, "b"), _cord("one", 0, "b"),
        _cord("byp", 0, "b"), _cord("a", 0, "b"), _cord("b", 0, "out"),
    ]}


def _wiring(p):
    boxes = {b["box"]["id"]: {k: v for k, v in b["box"].items() if k != "patching_rect"} for b in p["boxes"]}
    return boxes, Counter((tuple(l["patchline"]["source"]), tuple(l["patchline"]["destination"])) for l in p["lines"])


def test_route():
    p = cords.route(_patcher())
    B = {b["box"]["id"]: b["box"] for b in p["boxes"]}
    src = lambda l: B[l["patchline"]["source"][0]]
    pix = [i for i, b in B.items() if b.get("text", "").startswith("jit.gl.pix")]
    params = [l for l in p["lines"] if l["patchline"]["destination"][0] in pix and src(l)["maxclass"] == "attrui"]
    check("a pix lost an attrui", len(params), 4)
    check("an attrui writes two pix", len({l["patchline"]["source"][0] for l in params}), 4)
    fed = {l["patchline"]["destination"][0] for l in p["lines"] if src(l).get("text", "").startswith("r #0_")}
    check("an attrui not fed by a receive", all(l["patchline"]["source"][0] in fed for l in params), True)
    names = sorted(b["text"] for b in B.values() if b.get("text", "").startswith("s #0_"))
    check("send names wrong or doubled", names == ["s #0_bypass_gate", "s #0_decay", "s #0_gain"], True)


def test_round_trip():
    check("unroute(route(p)) differs from p", _wiring(cords.unroute(cords.route(_patcher()))) == _wiring(_patcher()), True)
    check("unroute changed an unrouted patcher", _wiring(cords.unroute(_patcher())) == _wiring(_patcher()), True)


if __name__ == "__main__":
    sys.exit(run(globals()))
