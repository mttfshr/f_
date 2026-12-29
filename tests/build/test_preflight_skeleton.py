"""
test_preflight_skeleton.py -- build/preflight.py (skeleton T011, checks T012) and build/helpfile_fit.py (T010).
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


def test_a_centered_label_is_measured_by_its_text():
    label = lambda text, **kw: {"maxclass": "comment", "fontsize": 10.0, "text": text,
                                "presentation_rect": [60, 0, 50, 18], **kw}
    assert hf.right_edge(label("Gain", textjustification=1)) == 97      # 4 characters of 6 px, centered on 85
    assert hf.right_edge(label("Gain gain gain", textjustification=1)) == 110      # text as wide as the box: all of it
    assert hf.right_edge(label("Gain")) == 110                          # not centered: the box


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
    ctx = {"patchers_dir": d / "patchers", "checks": [pf.check_patcher]}
    assert _main([], ctx)[0] == 2
    assert _main(["f_x", "f_y"], ctx)[0] == 2
    assert _main(["f_nope"], ctx)[0] == 2
    assert _main(["nope"], ctx)[0] == 2


def test_text_report_lines_carry_status_and_source():
    d = _tree()
    code, out, _ = _main(["f_x"], {"patchers_dir": d / "patchers", "checks": [pf.check_patcher]})
    assert code == 0
    lines = out.splitlines()
    assert lines[0].startswith("preflight f_x:")
    assert lines[1].startswith("ok") and "[source: " in lines[1]


def test_json_report_and_exit_code_one_on_red():
    d = _tree()
    ctx = {"patchers_dir": d / "patchers", "checks": [pf.check_patcher]}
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


def _ctx(d, **kw):
    return {"patchers_dir": d / "patchers", "help_dir": d / "help", "docs_dir": d / "docs",
            "readme": d / "README.md", "src_dir": d / "src", "repo_root": d, **kw}


def test_names_module_matches_whole_names_only():
    assert pf.names_module("patcher f_vf_vortex.maxpat is neither in the menu", "f_vf_vortex")
    assert not pf.names_module("f_vf_vortex_multi is in README group", "f_vf_vortex")
    assert pf.names_module("tf_glyph: in the tensor category", "f_tf_glyph")
    assert not pf.names_module("f_stereo_x: bad", "f_stereo")


def test_bypass_kind_reads_the_patcher():
    def pat(*boxes):
        return {"patcher": {"boxes": [{"box": b} for b in boxes]}}
    assert pf.bypass_kind(pat({"maxclass": "attrui", "attr": "bypass"})) == "native"
    assert pf.bypass_kind(pat({"maxclass": "newobj", "text": "prepend param bypass_gate"})) == "param"
    assert pf.bypass_kind(pat({"maxclass": "dial"})) == "none"


def test_doc_and_helpfile_checks_on_a_synthetic_tree():
    d = _tree(embed=(90, 80), content=(102, 70))
    (d / "docs").mkdir()
    ctx = _ctx(d)
    assert pf.check_doc("f_x", ctx)[0].status == "RED"
    (d / "docs" / "f_x.md").write_text("word " * pf.STUB_WORDS)
    assert pf.check_doc("f_x", ctx)[0].status == "ok"
    got = {r.check: r.status for r in pf.check_helpfile("f_x", ctx)}
    assert got == {"helpfile": "RED", "content-fit": "owed"}
    d = _tree()
    got = {r.check: r.status for r in pf.check_helpfile("f_x", _ctx(d))}
    assert got == {"helpfile": "ok", "content-fit": "ok"}
    d = _tree(help_=False)
    assert pf.check_helpfile("f_x", _ctx(d))[0].status == "RED"


def test_every_result_from_the_real_checks_has_a_source():
    results = pf.run_checks("f_tone_curve")          # shipped module; static checks only
    assert {r.check for r in results} >= {"patcher", "drift", "contracts", "registration", "readme", "doc",
                                           "helpfile", "bypass"}
    assert all(r.source for r in results)


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
