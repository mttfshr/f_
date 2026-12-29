"""
test_preflight.py -- the exemption rules for build/preflight.py (preflight T013), modelled on test_drift.py's
ratchet.  tests/build/preflight_exemptions.json lists, per module and check, a RED that is accepted: each needs a
non-empty reason and a gate ID that is a row in .specify/gates.md.  It fails when an exemption names an unknown
check or module, has no reason, cites a gate that is not there, or is no longer needed (the check now passes:
remove it).  A list that only shrinks.

    tests/run.sh -q tests/build/test_preflight.py
"""
import hashlib
import paths as _paths
import json
import re
import tempfile
from pathlib import Path

import preflight as pf      # noqa: E402

from harness import run     # noqa: E402

# check name -> the check function that produces it
FUNC = {"patcher": pf.check_patcher, "drift": pf.check_drift, "contracts": pf.check_contracts,
        "registration": pf.check_registration, "readme": pf.check_readme, "doc": pf.check_doc,
        "helpfile": pf.check_helpfile, "content-fit": pf.check_helpfile, "bypass": pf.check_bypass,
        "provenance": pf.check_provenance, "carryover": pf.check_carryover, "demo": pf.check_demo,
        "console": pf.check_console}


def problems(exemptions, gates, shipped, still_red):
    """Human-readable problems with an exemption table (empty = fine).
    still_red(module, check) -> True if the check is RED without the exemption."""
    out = []
    for module, checks in sorted(exemptions.items()):
        if module not in shipped:
            out.append(f"{module}: exempt but not a shipped patcher")
        for check, e in sorted(checks.items()):
            where = f"{module}/{check}"
            if check not in pf.CHECK_NAMES:
                out.append(f"{where}: unknown check (known: {', '.join(pf.CHECK_NAMES)})")
                continue
            if not str(e.get("reason", "")).strip():
                out.append(f"{where}: no reason recorded")
            gate = str(e.get("gate", "")).strip()
            if not gate:
                out.append(f"{where}: no gate ID")
            elif gate not in gates:
                out.append(f"{where}: gate {gate} is not a row in .specify/gates.md")
            if module in shipped and not still_red(module, check):
                out.append(f"{where}: no longer needed (the check passes), remove the exemption")
    return out


def _still_red(module, check):
    ctx = {**pf.default_ctx()}
    return any(r.check == check and r.status == "RED" for r in FUNC[check](module, ctx))


def test_every_shipped_exemption_is_justified_and_still_needed():
    ex = pf.load_exemptions(pf.EXEMPTIONS)
    shipped = {p.stem for p in pf.PATCHERS_DIR.glob("f_*.maxpat")}
    bad = problems(ex, pf.gate_ids(), shipped, _still_red)
    for b in bad:
        print(f"    BAD   {b}")
    assert not bad, f"{len(bad)} exemption problem(s)"
    print(f"    ({sum(len(v) for v in ex.values())} exemptions in {len(ex)} modules)")


def test_problems_rules():
    gates = {"G-x"}
    ok = {"f_a": {"bypass": {"reason": "kept", "gate": "G-x"}}}
    yes = lambda m, c: True            # noqa: E731
    assert problems(ok, gates, {"f_a"}, yes) == []
    assert len(problems(ok, gates, {"f_a"}, lambda m, c: False)) == 1        # no longer needed
    assert len(problems(ok, gates, set(), yes)) == 1                         # not shipped
    assert len(problems({"f_a": {"bypass": {"reason": " ", "gate": "G-x"}}}, gates, {"f_a"}, yes)) == 1
    assert len(problems({"f_a": {"bypass": {"reason": "r", "gate": "G-nope"}}}, gates, {"f_a"}, yes)) == 1
    assert len(problems({"f_a": {"bypass": {"reason": "r"}}}, gates, {"f_a"}, yes)) == 1
    assert len(problems({"f_a": {"nonsense": {"reason": "r", "gate": "G-x"}}}, gates, {"f_a"}, yes)) == 1


def test_demo_is_owed_until_a_built_demo_lists_the_module():
    d = Path(tempfile.mkdtemp())
    table = d / "status.md"
    table.write_text("| Demo | Stage | Last look | Preset | Modules | Note |\n|---|---|---|---|---|---|\n"
                     "| demo_a | untriaged | | no | f_a, f_b | |\n| demo_c | unbuilt | | no | f_c | |\n"
                     "| demo_sampleplatter | done | | no | f_d | |\n")
    ctx = {**pf.default_ctx(), "demos": table, "repo_root": d}
    status = lambda m: pf.check_demo(m, ctx)[0].status          # noqa: E731
    assert status("f_a") == status("f_b") == "ok"
    assert status("f_c") == status("f_d") == status("f_e") == "owed"
    assert status("f_modules") == "exempt"


def test_console_is_owed_until_the_record_matches_the_patcher():
    d = Path(tempfile.mkdtemp())
    (d / "f_x.maxpat").write_text("{}")
    record, known = d / "console.json", d / "console_known.json"
    known.write_text(json.dumps({"lines": [{"pattern": "^meh$", "level": "warning", "modules": "*",
                                            "reason": "r", "gate": "P-console"}]}))
    ctx = {**pf.default_ctx(), "patchers_dir": d, "console_record": record, "console_known": known}
    status = lambda: pf.check_console("f_x", ctx)[0].status       # noqa: E731
    assert status() == "owed"
    sha = hashlib.sha1(b"{}").hexdigest()
    entry = {"patcher_sha": sha, "date": "2026-01-01", "errors": []}
    put = lambda **kw: record.write_text(json.dumps({"f_x": {**entry, **kw}}))   # noqa: E731
    put()
    assert status() == "owed"                       # no warnings captured
    put(errors=["boom"])
    assert status() == "RED"
    put(lines=[])
    assert status() == "ok"
    put(lines=[{"level": "warning", "text": "meh", "count": 2}])
    assert status() == "ok"
    put(lines=[{"level": "warning", "text": "new thing", "count": 1}])
    assert status() == "RED"
    put(lines=[{"level": "error", "text": "meh", "count": 1}])   # known as a warning only
    assert status() == "RED"
    (d / "f_x.maxpat").write_text("{ }")
    assert status() == "owed"


def test_every_known_console_line_has_a_reason_and_a_gate():
    entries = json.loads(pf.CONSOLE_KNOWN.read_text())["lines"]
    gates = pf.gate_ids()
    for e in entries:
        re.compile(e["pattern"])
        assert e["level"] in ("warning", "error"), e
        assert e["modules"] == "*" or isinstance(e["modules"], list), e
        assert e["reason"].strip() and e["gate"] in gates, e


def test_gate_ids_reads_the_table_first_column():
    p = Path(tempfile.mkdtemp()) / "gates.md"
    p.write_text("| ID | Q |\n|---|---|\n| G-one | a |\n| P-two-2 | b |\n| not-an-id | c |\ntext | G-three |\n")
    assert pf.gate_ids(p) == {"G-one", "P-two-2"}


def test_apply_exemptions_only_turns_red_into_exempt():
    ex = {"f_a": {"bypass": {"reason": "kept", "gate": "G-x"}, "doc": {"reason": "r", "gate": "G-x"}}}
    res = [pf.Result("bypass", "RED", "native", "s"), pf.Result("doc", "ok", "", "s"),
           pf.Result("readme", "RED", "missing", "s")]
    got = {r.check: r.status for r in pf.apply_exemptions("f_a", res, ex)}
    assert got == {"bypass": "exempt", "doc": "ok", "readme": "RED"}
    exempted = [r for r in pf.apply_exemptions("f_a", res, ex) if r.check == "bypass"][0]
    assert "G-x" in exempted.detail and "kept" in exempted.detail
    assert pf.apply_exemptions("f_b", res, ex)[0].status == "RED"            # other modules unaffected


def test_provenance_wants_section_link_notice_and_level_row():
    root = Path(tempfile.mkdtemp())
    for d in ("docs", "help", "package/licenses", "src/f_a"):
        (root / d).mkdir(parents=True)
    ctx = {"docs_dir": root / "docs", "help_dir": root / "help", "package_dir": root / "package",
           "src_dir": root / "src", "provenance": root / "provenance.md"}
    (root / "src/f_a/c.gen").write_text("// see package/licenses/x.txt\n")
    red = pf.check_provenance("f_a", ctx)[0]
    assert red.status == "RED" and "## Provenance" in red.detail and "web address" in red.detail
    assert "missing" in red.detail and "level table" in red.detail
    (root / "docs/f_a.md").write_text("# f_a\n\n## Provenance\n\n- **Used:** no source recorded.\n\n## Other\n")
    (root / "help/f_a.maxhelp").write_text(pf.DOC_URL + "f_a.md")
    (root / "package/licenses/x.txt").write_text("x")
    (root / "provenance.md").write_text("| `f_a` | Green | r |\n")
    assert "not listed" in pf.check_provenance("f_a", ctx)[0].detail
    (root / "package/license.md").write_text("[x](licenses/x.txt)")
    assert pf.check_provenance("f_a", ctx)[0].status == "ok"


def test_doc_is_red_for_a_stub_or_an_unmentioned_control():
    root = Path(tempfile.mkdtemp())
    for d in ("docs", "src/f_a"):
        (root / d).mkdir(parents=True)
    ctx = {"docs_dir": root / "docs", "src_dir": root / "src", "repo_root": root}
    check = lambda: pf.check_doc("f_a", ctx)[0]                              # noqa: E731
    assert check().status == "RED" and "no docs" in check().detail
    (root / "src/f_a/definition.py").write_text("patcher = " + repr({"params": [
        {"name": "amount", "type": "float"}, {"name": "num_a", "type": "float", "route_name": "num"},
        {"name": "bypass", "type": "bypass"}, {"name": "w", "type": "internal"},
        {"name": "hidden", "type": "float", "ui": False}]}))
    long = "word " * pf.STUB_WORDS
    (root / "docs/f_a.md").write_text(f"# f_a\n\nNot written.\n\n## Provenance\n\n{long}\n")
    red = check()                                                            # provenance does not count
    assert red.status == "RED" and "stub" in red.detail and "amount, num_a" in red.detail
    assert "hidden" not in red.detail
    (root / "docs/f_a.md").write_text(f"# f_a\n\n{long}\n\n`amount`, and a num of things.\n")
    assert check().status == "RED" and check().detail.endswith("never mentioned: num_a")
    (root / "docs/f_a.md").write_text(f"# f_a\n\n{long}\n\n`amount`, `num 0-32`.\n")
    assert check().status == "ok"
    (root / ".specify/paused/f_a").mkdir(parents=True)
    assert check().status == "exempt"


def test_doc_ranges_cover_the_controls_between_their_ends():
    params = [{"name": n, "type": "float"} for n in
              ("gain1", "ink1_h", "gain2", "ink2_h", "gain3", "ink3_h", "phase_r_x", "phase_r_y", "seed",
               "phase_b_x", "phase_b_y")]
    doc = "`gain1` - `gain3`, `ink1_h` – `ink3_h`, `phase_r_x` ... `phase_b_y`"
    assert pf.unmentioned_controls(params, doc) == ["seed"]
    assert pf.unmentioned_controls(params[:5], "`gain1` and `gain3`") == ["ink1_h", "gain2", "ink2_h"]


def test_doc_counts_a_panel_label_in_a_tables_first_column_only():
    params = [{"name": "crossover_low", "type": "float", "label": "Low X"}, {"name": "x", "type": "float", "label": ""}]
    assert pf.unmentioned_controls(params, "| Noise / Low X | 5 to 128 |\n| x | y |") == []
    assert pf.unmentioned_controls(params, "the Low X dial\n| a | Low X |\n| x |") == ["crossover_low"]


def test_doc_on_the_shipped_modules_that_use_ranges():
    # the stub case is test_doc_is_red_for_a_stub_or_an_unmentioned_control: no shipped doc is relied on to stay one
    got = {m: pf.check_doc(m, pf.default_ctx())[0] for m in ("f_halftone", "f_separate", "f_splitscreen")}
    assert [r.status for r in got.values()] == ["ok"] * 3


def test_carryover_follows_the_spec_to_its_note():
    root = Path(tempfile.mkdtemp())
    for d in ("docs", "ideas", ".specify/f_a"):
        (root / d).mkdir(parents=True)
    ctx = {"repo_root": root, "docs_dir": root / "docs"}
    assert pf.check_carryover("f_a", ctx)[0].status == "ok"                  # nothing recorded
    (root / ".specify/f_a/spec.md").write_text("## Sources\n\n- Idea note: ideas/n.md\n- A, https://a.example/x.\n")
    (root / "ideas/n.md").write_text("## Sources\n\n- B, https://b.example/y, read today.\n  Took: idea.\n"
                                     "- C, https://c.example. Took: nothing.\n- hash: from model memory, not checked.\n")
    red, owed = pf.check_carryover("f_a", ctx)
    assert red.status == "RED" and "a.example" in red.detail and "b.example" in red.detail
    assert "c.example" not in red.detail and owed.status == "owed" and "model memory" in owed.detail
    (root / "docs/f_a.md").write_text("## Provenance\n\n[A](https://a.example/x) and <https://b.example/y>\n")
    assert [r.status for r in pf.check_carryover("f_a", ctx)] == ["owed"]


def test_a_missing_exemptions_file_means_none():
    assert pf.load_exemptions(Path(tempfile.mkdtemp()) / "nope.json") == {}


def _tests_tree():
    root = Path(tempfile.mkdtemp())
    for d, files in (("halftone", ["test_a.py", "bench_a.py", "mirror.py"]), ("f_lfo", ["test_l.py"])):
        (root / d).mkdir()
        for f in files:
            (root / d / f).write_text("")
    return root


def test_tests_for_finds_module_tests_and_benches_and_the_library_ones():
    root = _tests_tree()
    tests, bench = pf.tests_for("f_halftone", root)
    assert [Path(t).name for t in tests] == ["test_a.py", "test_launch.py", "test_generate_menu.py"]
    assert [Path(b).name for b in bench] == ["bench_a.py", "bench_modules.py"]
    assert [Path(t).name for t in pf.tests_for("f_lfo", root)[0]][0] == "test_l.py"      # keeps its f_ prefix
    assert [Path(t).name for t in pf.tests_for("f_none", root)[0]] == ["test_launch.py", "test_generate_menu.py"]


def test_check_tests_runs_through_the_runner_and_never_runs_a_bench():
    seen = []

    def runner(files):
        seen.extend(files)
        return 0, "ok   x: 1/1\nall test files passed (log: tests/logs/L.log)\n"
    res = pf.check_tests("f_halftone", {"tests_root": _tests_tree(), "run_tests": runner})
    assert res[0].status == "ok" and "tests/logs/L.log" in res[0].source
    assert all(Path(f).name.startswith("test_") for f in seen)
    assert {r.status for r in res[1:]} == {"owed"} and all(r.check == "bench" for r in res[1:])
    res = pf.check_tests("f_halftone", {"tests_root": _tests_tree(), "run_tests": lambda f: (1, "FAILED\n")})
    assert res[0].status == "RED" and pf.exit_code(res) == 1


def test_the_tests_flag_is_opt_in():
    import contextlib
    import io
    ctx = {"checks": [pf.check_patcher], "patchers_dir": pf.PATCHERS_DIR,
           "tests_root": _tests_tree(), "run_tests": lambda f: (0, "")}
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        pf.main(["f_halftone"], ctx)
        pf.main(["f_halftone", "--tests"], ctx)
    text = out.getvalue()
    assert text.count("tests ") >= 1 and text.count("preflight f_halftone") == 2
    first, second = text.split("preflight f_halftone")[1:]
    assert " tests " not in first and " tests " in second


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
