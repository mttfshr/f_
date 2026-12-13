"""
test_ideas_index.py -- offline checks of the ideas/ note header and
build/generate_ideas_index.py. No Max needed.

Run:  tests/run.sh tests/build/test_ideas_index.py
If the first check fails: build/py.sh build/generate_ideas_index.py
"""
import paths as _paths  # noqa: F401
import sys

from harness import check, run

import generate_ideas_index as gi  # noqa: E402
import ideas_header as ih          # noqa: E402

GOOD = "---\ntheme: audio\nstatus: built\nchecked: 2026-01-02\nsummary: One line.\n---\n# x\n"
DOC = ("intro\n## Active right now\n- **[a.md](a.md)** 🟡 — old\n  more old\n"
       "## Audio modules\n- **[b.md](b.md)** ⚪ — hand kept\n  more\n\n---\n## Other\n")


def _raises(text):
    try:
        ih.parse(text)
    except ih.HeaderError:
        return 1
    return 0


def test_committed_index_is_current():
    text = gi.INDEX.read_text()
    check("ideas/INDEX.md stale (1 = wrong)", int(gi.render(text, ih.read_all()) != text), 0)


def test_header_validation():
    check("good header rejected", _raises(GOOD), 0)
    check("note without a header not None", int(ih.parse("# x\n") is not None), 0)
    check("unknown status accepted", _raises(GOOD.replace("built", "done")), 1)
    check("missing summary accepted", _raises(GOOD.replace("summary: One line.\n", "")), 1)
    check("unknown tag accepted", _raises(GOOD.replace("\n---\n#", "\ntags: nope\n---\n#")), 1)
    needs = lambda v: GOOD.replace("\n---\n#", f"\nneeds: {v}\n---\n#")
    check("known needs rejected", _raises(needs("P-feasibility, f_gs")), 0)
    check("unknown gate accepted", _raises(needs("P-nope")), 1)
    check("unknown name accepted", _raises(needs("f_nope")), 1)


def test_render():
    out = gi.render(DOC, {"a.md": ih.parse(GOOD)})
    check("old entry text kept", int("old" in out.split("## Audio")[0]), 0)
    check("hand-kept entry changed", int("hand kept\n  more\n" not in out), 0)
    check("missing entry not added to its theme", int("[a.md]" not in out.split("## Audio")[1]), 0)
    check("second render differs", int(gi.render(out, {"a.md": ih.parse(GOOD)}) != out), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
