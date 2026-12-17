"""
test_formula.py -- the typed-formula translator (package/javascript/f_bitfield_formula.js), offline.

Ground truth: JavaScript's own integer operators. The emitted helper functions are run as emitted.
Also: the codebox copy the package ships is the module's codebox, byte for byte.
"""
import ast
import json
import shutil
import subprocess
import sys
from pathlib import Path

from harness import check, run, skip  # noqa: E402
from paths import REPO  # noqa: E402

SCRIPT = Path(__file__).with_name("formula.js")


def test_shipped_codebox_is_the_modules():
    a = (REPO / "src" / "f_bitfield" / "codebox_bitfield.gen").read_bytes()
    b = (REPO / "package" / "javascript" / "f_bitfield_codebox.gen").read_bytes()
    check("package copy identical to src (0 = yes)", 0 if a == b else 1, 0)


def test_translator_matches_integer_math():
    if not shutil.which("node"):
        skip("node not installed")
    r = json.loads(subprocess.run(["node", str(SCRIPT), "check"], capture_output=True, text=True, check=True).stdout)
    check(f"wrong results out of {r['total']}", r["wrong"], 0)
    check("bad inputs accepted", r["accepted_bad"], 0)


def test_every_example_translates():
    if not shutil.which("node"):
        skip("node not installed")
    src = (REPO / "src" / "f_bitfield" / "definition.py").read_text()
    examples = ast.literal_eval(src.split("EXAMPLES = ", 1)[1].split("\n]", 1)[0] + "\n]")
    failed = [e for e in examples
              if subprocess.run(["node", str(SCRIPT), "code", e], capture_output=True).returncode != 0]
    # Max's menu takes an item wrapped in ( ) as disabled
    check("examples wrapped in brackets", sum(e.startswith("(") and e.endswith(")") for e in examples), 0)
    check(f"examples that do not translate, of {len(examples)} {failed}", len(failed), 0)


def test_typed_codebox_keeps_the_display_controls():
    if not shutil.which("node"):
        skip("node not installed")
    code = subprocess.run(["node", str(SCRIPT), "code", "x ^ y"], capture_output=True, text=True, check=True).stdout
    for needle in ("bt_bits(xi, yi, 0)", "bf_shade(v, n", "mod_n", "bypass_gate", "Param time_step"):
        check(f"has {needle} (0 = yes)", 0 if needle in code else 1, 0)
    check("menu formula removed (0 = yes)", 0 if "moves_counter" not in code else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
