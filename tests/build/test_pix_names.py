"""
test_pix_names.py -- every named jit.gl.* object in a shipped patcher carries #0_ in its @name.

Jitter object names are shared by the whole render context.  A fixed name works for one copy of a module; a second copy
in the same patch fails with "name X_pix already in use. ob3d does not allow multiple bindings" and its dials reach
nothing (seen live 2026-12-25 on f_vf_vortex and f_weave, tests/logs/20261225-010401-bench.log).  `#0_` makes the name
different in each copy.  The live half is tests/contracts/bench_two_copies.py.

EXCEPTIONS may only shrink: an entry whose name is gone fails too.

    tests/run.sh tests/build/test_pix_names.py
"""
import paths as _paths
import json
import re
import sys

from harness import check, run

PATCHERS = _paths.REPO / "package" / "patchers"
EXCEPTIONS = {
    ("f_masonry", "masonry_pix"): "never regenerated until its refactor (gate G-masonry); fix the name there",
    ("f_vf_chroma", "vfchroma_pix"): "paused (.specify/paused/f_vf_chroma); fix the name when it resumes",
    ("f_util_profile", "profile_rows_tex"): "a texture, not a pix; hand-built, no definition. Not tried with two copies",
    ("f_util_profile", "profile_cols_tex"): "as profile_rows_tex",
}


def bare_names(patcher):
    """Names of jit.gl.* objects, at any depth, whose @name does not start with #0 and a separator."""
    out = []
    for w in patcher.get("boxes", []):
        b = w["box"]
        text = b.get("text", "")
        if b.get("maxclass") == "newobj" and text.startswith("jit.gl."):
            out += [n for n in re.findall(r"@name\s+(\S+)", text) if not re.match(r"#0[._]", n)]
        if "patcher" in b:
            out += bare_names(b["patcher"])
    return out


def test_no_shipped_patcher_has_a_fixed_name():
    files = sorted(PATCHERS.glob("*.maxpat"))
    found = {(f.stem, n) for f in files for n in bare_names(json.loads(f.read_text())["patcher"])}
    for m, n in sorted(found - set(EXCEPTIONS)):
        print(f"    BAD {m}: @name {n} -> #0_{n} (object_name or pix_chain name in src/{m}/definition.py)")
    for k in sorted(set(EXCEPTIONS) - found):
        print(f"    GONE {k}: remove it from EXCEPTIONS")
    check("patchers were read", 0 if len(files) > 50 else 1, 0)
    check("fixed names not listed as exceptions", len(found - set(EXCEPTIONS)), 0)
    check("exceptions that are fixed (remove them)", len(set(EXCEPTIONS) - found), 0)


def test_the_check_sees_every_form():
    def names(*texts):
        return bare_names({"boxes": [{"box": {"maxclass": "newobj", "text": t}} for t in texts]})
    got = names("jit.gl.pix vsynth @name a_pix @type char", "jit.gl.pix @name b_pix @drawto vsynth",
                "jit.gl.pix vsynth @adapt 0 @name c_pix", "jit.gl.pix vsynth @name #0_d_pix", "jit.gl.texture #0.scene",
                "jit.gl.pix vsynth", "jit.gl.node vsynth @capture 1 @name #0.node", "print @name e")
    check("fixed names, whatever the argument order", 0 if got == ["a_pix", "b_pix", "c_pix"] else 1, 0)
    nested = {"boxes": [{"box": {"maxclass": "newobj", "text": "p sub", "patcher": {
        "boxes": [{"box": {"maxclass": "newobj", "text": "jit.gl.pix vsynth @name f_pix"}}]}}}]}
    check("inside a subpatcher", 0 if bare_names(nested) == ["f_pix"] else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
