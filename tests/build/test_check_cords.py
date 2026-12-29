"""
test_check_cords.py -- offline checks of build/check_cords.py on small made-up patches. No Max needed.

Run:  tests/run.sh tests/build/test_check_cords.py
"""
import paths as _paths            # noqa: F401  (puts build/ on the path)
import sys

from harness import check, run

import check_cords as cc          # noqa: E402


def _box(i, x, y, w=100, h=20, **kw):
    return {"box": {"id": i, "maxclass": "newobj", "text": i, "numinlets": 1, "numoutlets": 1,
                    "patching_rect": [x, y, w, h], **kw}}


def _cord(a, b, **kw):
    return {"patchline": {"source": [a, 0], "destination": [b, 0], **kw}}


ENDS = [_box("a", 0, 0), _box("b", 300, 0), _box("c", 0, 200), _box("d", 300, 200)]


def _counts(boxes, *cords):
    crossings, covered = cc.check({"boxes": boxes, "lines": list(cords)})
    return len(crossings), len(covered)


def test_crossings():
    check("straight cords reported", sum(_counts(ENDS, _cord("a", "c"), _cord("b", "d"))), 0)
    check("crossing cords missed", _counts(ENDS, _cord("a", "d"), _cord("b", "c"))[0], 1)
    check("hidden cord reported", _counts(ENDS, _cord("a", "d"), _cord("b", "c", hidden=1))[0], 0)
    check("two cords from one outlet reported", _counts(ENDS, _cord("a", "c"), _cord("a", "d"))[0], 0)


def test_covered():
    text = _box("t", 0, 100, 340, maxclass="comment", text="short", numoutlets=0)
    check("cord behind a comment's text missed", _counts(ENDS + [text], _cord("a", "c"))[1], 1)
    check("cord past the end of a short comment reported", _counts(ENDS + [text], _cord("b", "d"))[1], 0)
    panel = _box("p", 0, 80, 60, 60)
    check("cord behind a panel missed", _counts(ENDS + [panel], _cord("a", "c"))[1], 1)
    around = _cord("a", "c", midpoints=[9.5, 50.0, 200.0, 50.0, 200.0, 170.0, 9.5, 170.0])
    check("cord routed around the panel reported", _counts(ENDS + [panel], around)[1], 0)



def test_clipped():
    w, h = cc.panel("f_vf_seeds.maxpat")
    mod = lambda i, x, w, h: _box(i, x, 0, w, h, maxclass="bpatcher", name="f_vf_seeds.maxpat")
    found = cc.clipped({"rect": [0, 0, 1000, 500], "boxes": [mod("full", 0, w, h), mod("cut", 300, w - 40, h), mod("off", 1200, 9, 9)]})
    check("clipped module missed, or a full or off-screen one reported", len(found), 1)


if __name__ == "__main__":
    sys.exit(run(globals()))
