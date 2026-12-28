"""
caustic_runner.py -- module-bench runner shared by tests/record_caustic_baseline.py and
tests/modules/caustic/bench_caustic_sheets.py (.specify/f_caustic_scatter/tasks.md). The spike's runner pattern
(tests/records/spike_scatter.py `run`) without its dependency on scratch/.

Needs Max with tests/bench/bench_module.maxpat open and every Vsynth performance patch CLOSED (the bench and a
live patch share the `vsynth` render context). Each job: a module bpatcher in a wrapper, textures fed to its
inlets, params sent as control messages (all of them, every job: the bench keeps a Param's last value between jobs).
Tags in the result: 'base' = captured at frame W+1, BEFORE the job's own `params` are sent; 'bypassed' = captured
at the END of the bench timeline, after the bypass test (a module that honors bypass shows a passthrough there).
Neither is "after the params, bypass off". To measure that, pass `settings=`: a message-box string that the
wrapper's loadbang sends 200 ms after load (so after the first renders: a Param sent before a pix's first render is
lost), and read the 'base' tag (the precedent: tests/modules/fluid/bench_fluid_module.py `taps_wrapper`). A spike module that
ignores bypass is the exception, where 'bypassed' also meant "after the params". Output arrays are keyed by outlet
number starting at 1.
"""
import json
from pathlib import Path

import numpy as np

import benchclient as bc
import jxf
from modulebench import make_wrapper

HERE = Path(__file__).resolve().parent
F32 = np.float32
WARMUP, SETTLE = 30, 24


_refreshed = False


def refresh_file_db(wait=4.0, new_files=False):
    """Max's file database does not see files created after launch until `max.refresh()` has run (it works a few
    seconds later for folders already on the search path; a NEW folder needs a relaunch: task T007).

    Done once per process: what the runners need indexed exists before the run starts (job wrappers are written after
    this call and load without it). A test that then writes another file Max must find passes new_files=True."""
    global _refreshed
    if _refreshed and not new_files:
        return
    import time
    import modulebench as mb
    mb.bench_eval("try { max.refresh(); } catch (e) {} 'ok';")
    time.sleep(wait)
    _refreshed = True


def ensure_bench():
    if not bc.ping(2.0, ports=bc.MODULE_PORTS):
        print("module bench not open: reopening (Max comes to the front)")
        bc.reopen(wait=40.0, ports=bc.MODULE_PORTS, patch="bench_module.maxpat")
    refresh_file_db()


def settings_wrapper(module, n_in, n_out, settings, delay_ms=200):
    """make_wrapper plus loadbang -> delay -> a message box sending `settings` into the module's inlet 0."""
    w = make_wrapper(module, n_in, n_out)
    boxes, lines = w["patcher"]["boxes"], w["patcher"]["lines"]
    boxes.append({"box": {"id": "lb", "maxclass": "newobj", "text": "loadbang", "numinlets": 1, "numoutlets": 1,
                          "outlettype": ["bang"], "patching_rect": [320.0, 20.0, 60.0, 22.0]}})
    for i, text in enumerate([settings] if isinstance(settings, str) else list(settings)):
        # one delay per message, all from the loadbang: 200 ms, 700 ms, 1200 ms ... (a switch-and-back needs time between)
        boxes.append({"box": {"id": f"dl{i}", "maxclass": "newobj", "text": f"delay {delay_ms + 500 * i}", "numinlets": 2,
                              "numoutlets": 1, "outlettype": ["bang"], "patching_rect": [320.0 + 150 * i, 48.0, 70.0, 22.0]}})
        boxes.append({"box": {"id": f"setmsg{i}", "maxclass": "message", "text": text, "numinlets": 2, "numoutlets": 1,
                              "outlettype": [""], "patching_rect": [320.0 + 150 * i, 76.0, 420.0, 22.0]}})
        lines.append({"patchline": {"source": ["lb", 0], "destination": [f"dl{i}", 0]}})
        lines.append({"patchline": {"source": [f"dl{i}", 0], "destination": [f"setmsg{i}", 0]}})
        lines.append({"patchline": {"source": [f"setmsg{i}", 0], "destination": ["mod", 0]}})
    return w


def run(inputs, params, module, n_out=2, n_in=None, timeout_ms=90000, settle=SETTLE, warmup=WARMUP,
        settings=None):
    """One module-bench job. With `settings` (a message-box string) the job's own `params` stay empty and the
    settings are in place for the 'base' capture (use a warmup of 60 or more). `inputs`: float32 RGBA arrays for the module's inlets 0, 1, ... in order (an inlet
    without an array stays UNCONNECTED when n_in is smaller than the module's inlet count). Returns
    (result, {tag: {outlet: array}})."""
    n_in = len(inputs) if n_in is None else n_in
    job, job_dir = bc.new_job("module", warmup=warmup, settle=settle, timeout_ms=timeout_ms)
    job["wrapper"] = f"mjob_{job['id']}.maxpat"
    job["inputs"] = []
    for i, arr in enumerate(inputs):
        fn = f"in{i + 1}.jxf"
        jxf.write_rgba(job_dir / fn, np.asarray(arr, F32))
        job["inputs"].append(fn)
    job["params"] = params
    job["readback"], job["controls"] = {}, []
    wrapper = bc.BENCH_DIR / job["wrapper"]
    wrapper.write_text(json.dumps(settings_wrapper(module, n_in, n_out, settings) if settings
                                  else make_wrapper(module, n_in, n_out), indent=2))
    result = bc.run_job(job, job_dir, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != wrapper:
            old.unlink()
    out = {}
    for tag, ks in (result.get("outputs") or {}).items():
        out[tag] = {k: jxf.read_rgba(job_dir / f"{tag}_out{k}.jxf") for k in ks}
    return result, out


def report(result, label):
    errs = result.get("errors") or []
    print(f"  [{label}] status={result.get('status')} frames={result.get('frames_rendered')} "
          f"elapsed={result.get('elapsed_ms')} ms errors={len(errs)}")
    for e in errs[:6]:
        print(f"      max error: {e[:200]}")
    return errs


CAP_MS = 1000.0 / 60.0           # the bench paces frames at 60 fps: a pass cheaper than this is invisible to it


def period_ms(inputs, params, module, n_out=2, n_in=None):
    """Frame period in ms: the slope between a short and a long job (cancels the one-off lattice build). A value at
    or under CAP_MS only means "within the frame budget": the bench cannot see a cost below its own pacing."""
    kw = dict(n_out=n_out, n_in=n_in, timeout_ms=300000, warmup=12)
    r1, _ = run(inputs, params, module, settle=12, **kw)
    r2, _ = run(inputs, params, module, settle=48, **kw)
    df = r2["frames_rendered"] - r1["frames_rendered"]
    return (r2["elapsed_ms"] - r1["elapsed_ms"]) / df if df > 0 else float("nan")
