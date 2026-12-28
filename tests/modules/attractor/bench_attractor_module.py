"""bench_attractor_module.py -- the shipped f_attractor in the live module bench (.specify/stable/f_attractor/tasks.md T018): it loads with no console errors, alone and
twice over (two copies name their own buffers, node and pix), and its picture is black in bypass, and black while audio is off. Only outlet 0 is wired: outlets
1 and 2 are audio and the bench carries textures.

Needs Max with tests/bench/bench_module.maxpat (it opens it) and Vsynth performance patches closed. It turns Max's audio off for the captures and
puts it back as it was.
Run:  tests/bench.sh -q tests/modules/attractor/bench_attractor_module.py
"""
GROUP = "regression"
ORDER = 332

import json
import sys
import time
from contextlib import contextmanager

import numpy as np

import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
from harness import check, run

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

W, H = 320, 180


@contextmanager
def audio_off():
    """Max's audio off inside the block, then as it was (dspstate~ into a number box: 1 = on)."""
    mb.bench_eval("""(function (p) { var d = p.newdefault(900, 900, "dspstate~"), n = p.newdefault(900, 940, "flonum"), m = p.newdefault(900, 980, "message");
        d.varname = "bench_dsp"; n.varname = "bench_dsp_on"; m.varname = "bench_dsp_ask"; p.connect(d, 0, n, 0); p.connect(m, 0, d, 0);
        m.message("set", "bang"); m.message("bang"); return 1; })(this.patcher)""")
    time.sleep(1)
    was_on = mb.bench_eval("""(function (p) { var v = Number(p.getnamed("bench_dsp_on").getvalueof());
        ["bench_dsp", "bench_dsp_on", "bench_dsp_ask"].forEach(function (k) { p.remove(p.getnamed(k)); }); return v; })(this.patcher)""")["value"] == 1
    mb.bench_eval('messnamed("dsp", "stop"); 1')
    time.sleep(1)
    try:
        yield
    finally:
        if was_on:
            mb.bench_eval('messnamed("dsp", "start"); 1')


def play(copies):
    """Load `copies` of the module, then capture outlet 0 of the first: running, and bypassed."""
    cr.ensure_bench()
    job, job_dir = bc.new_job("module", warmup=60, settle=6, timeout_ms=60000)
    job["wrapper"] = f"mjob_{job['id']}.maxpat"
    jxf.write_rgba(job_dir / "none.jxf", np.zeros((H, W, 4), np.float32))
    job["inputs"] = ["none.jxf"]
    job["segments"] = [{"vsctl": [["dim", W, H]], "wait": 90, "snap": "on"}, {"params": [["bypass", 1]], "wait": 10, "snap": "off"}]
    job["restore"] = [["dim", 640, 640]]
    wrapper = mb.make_wrapper("f_attractor.maxpat", 2, 1)
    for k in range(1, copies):
        wrapper["patcher"]["boxes"].append({"box": {"id": f"mod{k}", "maxclass": "bpatcher", "name": "f_attractor.maxpat", "numinlets": 2, "numoutlets": 3,
                                                    "patching_rect": [20.0 + 320 * k, 60.0, 300.0, 200.0]}})
    path = bc.BENCH_DIR / job["wrapper"]
    path.write_text(json.dumps(wrapper))
    with audio_off():
        r = bc.run_job(job, job_dir, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in (r.get("errors") or []) if "getattr" not in e]
    assert not errs, f"max errors: {errs[:4]}"
    return {tag: jxf.read_rgba(job_dir / f"{tag}_out1.jxf") for tag in ("on", "off")}


def test_one_copy():
    out = play(1)
    for tag, what in (("on", "audio off"), ("off", "bypassed")):
        a = out[tag]
        check(f"{what}: shape", float(a.shape != (H, W, 4)), 0)
        check(f"{what}: black", float(np.abs(a[..., :3]).max()), 1e-6)


def test_two_copies_load():
    play(2)


if __name__ == "__main__":
    sys.exit(run(globals()))
