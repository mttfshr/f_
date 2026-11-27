"""
test_codebox_constants.py -- no codebox assigns to a predefined GenExpr constant.

Max 9.2 refuses to compile `pi = ...` ("can't assign to predefined constant"); the pix then renders nothing and every Param
message reports "invalid message" (jit-gen-codebox, "Assigning to a predefined constant"). The skill treats every predefined
constant as read-only, `phi` (the golden ratio) included, and `codebox_step.gen` of f_wavetable broke on `phi = ...` at its first
live load (2026-11-26). This scans every src/*/*.gen for an assignment (or a compound assignment) to one of those names at the
start of a statement. Only `PI` was observed to fail; the rest are treated alike (inferred).
"""
import re
import sys

import paths as _paths
from harness import check, run

CONSTANTS = ("pi", "PI", "halfpi", "twopi", "invpi", "e", "ln2", "ln10", "log2e", "log10e", "sqrt2", "sqrt1_2",
             "phi", "degtorad", "radtodeg", "samplerate", "vectorsize", "norm", "dim")
PAT = re.compile(r"^\s*(" + "|".join(CONSTANTS) + r")\s*(?:[-+*/]?=)(?!=)", re.M)


def test_no_codebox_assigns_a_predefined_constant():
    bad = []
    for f in sorted((_paths.REPO / "src").glob("*/*.gen")):
        text = re.sub(r"//[^\n]*", "", f.read_text())
        for m in PAT.finditer(text):
            bad.append(f"{f.parent.name}/{f.name}: {m.group(1)}")
    for b in bad:
        print("    BAD  assigns a predefined constant:", b)
    check("codeboxes that assign to a predefined constant", len(bad), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
