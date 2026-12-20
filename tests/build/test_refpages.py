"""
test_refpages.py -- offline checks of build/generate_refpages.py and the committed
package/docs/*.maxref.xml (the pages Max's documentation window shows). No Max needed.

Run:  tests/run.sh -q tests/build/test_refpages.py
If it fails with "stale": regenerate with build/py.sh build/generate_refpages.py
"""
import paths as _paths  # noqa: F401
import sys
import xml.etree.ElementTree as ET

from harness import check, run

import generate_refpages as gr  # noqa: E402


def test_committed_pages_are_current():
    check("pages missing, stale or extra", len(gr.stale(gr.generate())), 0)


def test_pages_parse_and_match_their_patcher():
    bad = ports = 0
    for file, text in gr.generate().items():
        name = file.removesuffix(".maxref.xml")
        try:
            root = ET.fromstring(text.encode("utf-8"))
        except ET.ParseError:
            bad += 1
            continue
        inlets, outlets, _ = gr.read_patcher(name)
        ok = (root.get("name") == name and len(root.findall("inletlist/inlet")) == len(inlets)
              and len(root.findall("outletlist/outlet")) == len(outlets))
        ports += 0 if ok else 1
    check("pages that are not valid XML", bad, 0)
    check("pages whose name or port count differs from the patcher", ports, 0)


def test_markdown_conversion():
    check("table, list and emphasis converted (1 = wrong)",
          0 if gr.markup("| a | b |\n|---|---|\n\n- **one**\n  two\n\nx < `n_arms`")
          == "a | b<br/><br/>• one two<br/><br/>x &lt; n_arms" else 1, 0)
    check("repo pointers dropped (1 = wrong)",
          0 if gr.scrub("Fixed (T003). See docs/f-reference/x.md for more. Kept.") == "Fixed. Kept." else 1, 0)
    url = "W3C formulas, notes in ideas/x.md, https://www.w3.org/TR/compositing-1/"
    check("a sentence with a web address is kept (1 = dropped)", 0 if gr.scrub(url) == url else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
