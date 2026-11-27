"""
test_preflight_skeleton.py -- build/preflight.py skeleton and build/helpfile_fit.py (preflight T010/T011).
Synthetic trees only; nothing here reads a shipped module's status. test_preflight.py (T013) will own the
exemption rules.

    tests/run.sh -q tests/build/test_preflight_skeleton.py
"""
import paths as _paths
import contextlib
import io
import json
import tempfile
from pathlib import Path

import helpfile_fit as hf   # noqa: E402
import preflight as pf      # noqa: E402

from harness import run     # noqa: E402


def _panel(w, h, **kw):
    return {"box": {"maxclass": "panel", "presentation": 1, "presentation_rect": [0, 0, w, h], **kw}}


def _dial(x, y, w, h):
    return {"box": {"maxclass": "dial", "presentation": 1, "presentation_rect": [x, y, w, h]}}


def _write(path, boxes):
    path.write_text(json.dumps({"patcher": {"boxes": boxes}}))


def _tree(frame=(100, 80), content=(90, 70), embed=(100, 80), help_=True):
    d = Path(tempfile.mkdtemp())
    (d / "patchers").mkdir()
    (d / "help").mkdir()
    _write(d / "patchers" / "f_x.maxpat", [_panel(*frame), _dial(10, 10, content[0] - 10, content[1] - 10)])
    if help_:
        _write(d / "help" / "f_x.maxhelp",
               [{"box": {"maxclass": "bpatcher", "name": "f_x.maxpat", "patching_rect": [0, 0, *embed]}}])
    return d


def test_content_extent_finds_the_frame_and_the_far_edge():
    d = _tree()
    assert hf.content_extent(d / "patchers" / "f_x.maxpat") == ((100, 80), (90, 70))


def test_check_passes_when_content_and_embed_fit():
    d = _tree()
    r = hf.check("x", d / "patchers", d / "help")
    assert r["content_fits"] == (True, True) and r["embed_fits"] == (True, True) and r["embeds"] == 1


def test_check_flags_a_small_embed_and_content_past_the_slack():
    d = _tree(embed=(90, 80), content=(102, 70))          # 102 is within 1.5 of 100? no: 2 past
    r = hf.check("x", d / "patchers", d / "help")
    assert r["embed_fits"] == (False, True)
    assert r["content_fits"] == (False, True)
    d = _tree(content=(101, 70))                          # 1 px past is inside the slack
    assert hf.check("x", d / "patchers", d / "help")["content_fits"] == (True, True)


def test_check_reports_no_helpfile():
    d = _tree(help_=False)
    r = hf.check("x", d / "patchers", d / "help")
    assert r["has_helpfile"] is False and r["embed"] is None


def _main(argv, ctx=None):
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        code = pf.main(argv, ctx)
    return code, out.getvalue(), err.getvalue()


def test_one_module_only_and_unknown_modules_are_refused():
    d = _tree()
    ctx = {"patchers_dir": d / "patchers"}
    assert _main([], ctx)[0] == 2
    assert _main(["f_x", "f_y"], ctx)[0] == 2
    assert _main(["f_nope"], ctx)[0] == 2
    assert _main(["nope"], ctx)[0] == 2


def test_text_report_lines_carry_status_and_source():
    d = _tree()
    code, out, _ = _main(["f_x"], {"patchers_dir": d / "patchers"})
    assert code == 0
    lines = out.splitlines()
    assert lines[0].startswith("preflight f_x:")
    assert lines[1].startswith("ok") and "[source: " in lines[1]


def test_json_report_and_exit_code_one_on_red():
    d = _tree()
    ctx = {"patchers_dir": d / "patchers"}
    code, out, _ = _main(["f_x", "--json"], ctx)
    data = json.loads(out)
    assert code == 0 and data["exit"] == 0 and data["module"] == "f_x"
    assert set(data["results"][0]) == {"check", "status", "detail", "source"}
    red = [pf.Result("c", "RED", "bad", "somewhere"), pf.Result("d", "owed", "", "bench")]
    assert pf.exit_code(red) == 1
    assert pf.exit_code([pf.Result("c", "exempt", "", "x"), pf.Result("d", "owed", "", "y")]) == 0


def test_a_result_needs_a_known_status_and_a_source():
    for bad in (("c", "maybe", "", "s"), ("c", "ok", "", "")):
        try:
            pf.Result(*bad)
        except ValueError:
            continue
        raise AssertionError(f"accepted {bad}")


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
