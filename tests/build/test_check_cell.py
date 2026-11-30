"""
test_check_cell.py -- offline checks of build/notebook/check_cell.py (the notebook live-cell checker).

  1. the real cgl cell passes
  2. mutation checks: a scratch cell that is valid passes, and each deliberate defect (forbidden import,
     out-of-range default, non-US spelling, constant output, NaN state, wrong render dtype, missing
     function) makes the checker fail.

Run:  tests/run.sh -q tests/build/test_check_cell.py
Spec: .specify/notebook/contract.md section 5.
"""
import contextlib
import io
import json
import sys
import tempfile
from pathlib import Path

import paths as _paths
from harness import check, run

sys.path.insert(0, str(_paths.REPO / "build" / "notebook"))
sys.path.insert(0, str(_paths.REPO / "build"))
import check_cell as cc  # noqa: E402
import export_notebook as ex  # noqa: E402

GOOD_PY = '''import numpy as np


def init(ctx):
    return np.random.RandomState(ctx.seed).rand(ctx.n, ctx.n).astype(np.float32)


def render(state, ctx):
    g = np.roll(state, ctx.t, axis=1) * ctx.params["amount"]
    return ctx.viz.tex_to_rgb(np.stack([g, g * 0.5, 1 - g], axis=-1))
'''

GOOD_JSON = {
    "id": "scratch", "title": "scratch cell", "module": "f_cgl", "class": "G", "adapter": "scratch.py", "size": 128,
    "params": {"amount": {"label": "amount", "default": 1.0, "min": 0.2, "max": 1.0, "step": 0.1}},
    "fixed": {}, "inputs": None, "reseed": True, "reference": "f_cgl",
    "blurb": "A scratch cell used only by the checker's own tests.",
    "controls": ["`amount` scales the noise."], "status": "proposed",
}


def run_cell(py, mutate=None):
    """Check a scratch cell in a temp run folder; returns True if the checker passed it."""
    cell = json.loads(json.dumps(GOOD_JSON))
    if mutate:
        mutate(cell)
    with tempfile.TemporaryDirectory() as d:
        sub = Path(d) / "scratch"
        sub.mkdir()
        (sub / "scratch.py").write_text(py, encoding="utf-8")
        (sub / "scratch.json").write_text(json.dumps(cell), encoding="utf-8")
        saved_dir, saved_out = ex.CELLS_DIR, cc.OUT
        cc.OUT = Path(d) / "out"
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                rc = cc.main(["scratch", "--run-dir", d, "--n", "12"])
        finally:
            ex.CELLS_DIR, cc.OUT = saved_dir, saved_out
            sys.path[:] = [p for p in sys.path if not p.startswith(tempfile.gettempdir())]
    return rc == 0


def test_real_cgl_cell_passes():
    with contextlib.redirect_stdout(io.StringIO()):
        rc = cc.main(["cgl", "--n", "12"])
    check("cgl cell fails the checker (1 = fails)", 0 if rc == 0 else 1, 0)


def test_scratch_cell_passes():
    check("valid scratch cell fails the checker (1 = fails)", 0 if run_cell(GOOD_PY) else 1, 0)


def _rejects(label, py=GOOD_PY, mutate=None):
    check(f"{label} accepted by the checker (1 = wrongly accepted)", 1 if run_cell(py, mutate) else 0, 0)


def test_forbidden_import_rejected():
    _rejects("import os", "import os\n" + GOOD_PY)


def test_forbidden_call_rejected():
    _rejects("open() call", GOOD_PY.replace("return np.random", "open('x'); return np.random"))


def test_missing_render_rejected():
    _rejects("missing render", GOOD_PY.split("def render")[0])


def test_default_outside_range_rejected():
    _rejects("default outside range", mutate=lambda c: c["params"]["amount"].update(default=5.0))


def test_us_spelling_enforced():
    _rejects("British spelling in blurb", mutate=lambda c: c.update(blurb="A scratch cell with some colour in it."))


def test_bad_class_rejected():
    _rejects("class X", mutate=lambda c: c.update({"class": "X"}))


def test_constant_output_rejected():
    _rejects("constant output", GOOD_PY.replace("g = np.roll(state, ctx.t, axis=1) * ctx.params[\"amount\"]",
                                                "g = np.zeros_like(state) + 0.5"))


def test_nan_state_rejected():
    _rejects("NaN state", GOOD_PY.replace("return np.random.RandomState(ctx.seed).rand(ctx.n, ctx.n).astype(np.float32)",
                                          "return np.full((ctx.n, ctx.n), np.nan, np.float32)"))


def test_wrong_dtype_rejected():
    _rejects("float render output", GOOD_PY.replace("return ctx.viz.tex_to_rgb(np.stack([g, g * 0.5, 1 - g], axis=-1))",
                                                    "return np.stack([g, g * 0.5, 1 - g], axis=-1)"))


def test_unused_param_is_a_warning_not_a_failure():
    # a slider that does nothing must warn (visible in the report) but not fail
    py = GOOD_PY.replace(" * ctx.params[\"amount\"]", "")
    check("dead slider fails the checker (1 = fails)", 0 if run_cell(py) else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
