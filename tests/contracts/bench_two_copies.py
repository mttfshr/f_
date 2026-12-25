"""
bench_two_copies.py -- two copies of one module in one patch, live.  Jitter object names are shared by the whole
render context, so a pix with a fixed @name fails in the second copy ("name X_pix already in use. ob3d does not
allow multiple bindings") and that copy's dials reach nothing.

For each module: both copies load without an error, no pix name is used twice, and every dial, number box and button moved in
one copy reaches that copy's pix and leaves the other copy alone, both ways round.
The offline half, which covers every patcher, is tests/build/test_pix_names.py.

Needs Max with tests/bench/bench_module.maxpat (it opens it) and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/contracts/bench_two_copies.py                    (~5 s a module)
      TWO_COPIES=f_a,f_b tests/bench.sh -q tests/contracts/bench_two_copies.py     other modules
"""
GROUP = "record"
ORDER = 71

import json
import os
import sys
import time

import benchclient as bc
import jxf
import modulebench as mb
from harness import check, run
from module_contract import Module, PATCHERS, _is_pix, pix_name

MODULES = [m for m in os.environ.get("TWO_COPIES", "f_vf_vortex,f_weave").split(",") if m]

# Finds copy "bench_module" / "bench_module2" in the loaded wrapper.
JS = """
(function () {
    function sub(copy) {
        var w = obj("bench_mslot").subpatcher();
        for (var o = w.firstobject; o; o = o.nextobject) if (o.varname === copy) return o.subpatcher();
        return null;
    }
    function one(v) { return (v && v.length !== undefined && typeof v !== "string") ? v[0] : v; }
    var copies = ["bench_module", "bench_module2"], sets = %s, reads = %s, out = [];
    copies.forEach(function (c, i) {
        var p = sub(c), r = { names: [], values: {} };
        (sets[i] || []).forEach(function (s) { p.getnamed(s[0]).message("float", s[1]); });
        collect(p, function (o) { return o.maxclass === "jit.gl.pix"; }, []).forEach(function (x) {
            var n = String(x.getattr("name"));
            r.names.push(n);
            reads.forEach(function (a) { if (endsWith(n, a[1])) r.values[a[0]] = one(x.getattr(a[2])); });
        });
        out.push(r);
    });
    return out;
})()
"""


def ask(sets, reads):
    r = mb.bench_eval(JS % (json.dumps(sets), json.dumps(reads)))
    if not r.get("ok"):
        raise RuntimeError(r.get("error"))
    return r["value"]


def controls(mod):
    """[(control varname, pix name suffix, attribute, value a, value b)]: float dials, number boxes and
    buttons wired to one attrui on one pix."""
    out = []
    for aid, a in mod.attruis().items():
        pix = [t for t in mod.attrui_targets(aid) if _is_pix(mod.boxes[t])]
        src = [b for b in mod.boxes.values() if b.get("maxclass") in ("live.dial", "live.numbox", "live.text")
               and any(d == aid for k in range(b.get("numoutlets", 0)) for d, _ in mod.out.get((b["id"], k), []))]
        if len(pix) != 1 or len(src) != 1 or not src[0].get("varname"):
            continue
        rng = mb._control_range(src[0])
        if src[0]["maxclass"] == "live.text":              # a button: off and on
            out.append((src[0]["varname"], pix_name(mod.boxes[pix[0]]).replace("#0", ""), a["attr"], 0, 1))
            continue
        if rng is None or rng[2]:                          # menus and whole numbers are left out
            continue
        lo, hi, _ = rng
        out.append((src[0]["varname"], pix_name(mod.boxes[pix[0]]).replace("#0", ""), a["attr"],
                    lo + .3 * (hi - lo), lo + .7 * (hi - lo)))
    return out


def load(name):
    """Both copies on the same inlets; returns the job's result.  The patch stays loaded afterwards."""
    bc.reopen(ports=bc.MODULE_PORTS, patch="bench_module.maxpat")
    mod = Module(PATCHERS / f"{name}.maxpat")
    n_in, n_out = mb.module_io(mod)
    w = mb.make_wrapper(f"{name}.maxpat", n_in, n_out)
    p = w["patcher"]
    p["boxes"].append({"box": {"id": "mod2", "maxclass": "bpatcher", "name": f"{name}.maxpat", "numinlets": n_in,
                               "numoutlets": n_out, "varname": "bench_module2",
                               "patching_rect": [500.0, 60.0, 300.0, 200.0]}})
    p["lines"] += [{"patchline": {"source": [f"rin{i + 1}", 0], "destination": ["mod2", i]}} for i in range(n_in)]
    job, job_dir = bc.new_job("module", warmup=10, settle=6, timeout_ms=15000)
    job["wrapper"] = f"mjob_{job['id']}.maxpat"
    job["segments"] = [{"wait": 60, "snap": "both"}]
    job["inputs"] = []
    for i in range(min(n_in, 5)):
        jxf.write_rgba(job_dir / f"in{i + 1}.jxf", mb.neutral() if i else mb.test_input())
        job["inputs"].append(f"in{i + 1}.jxf")
    path = bc.BENCH_DIR / job["wrapper"]
    path.write_text(json.dumps(w))
    r = bc.run_job(job, job_dir, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    return r, mod


def near(a, b):
    return a is not None and b is not None and abs(float(a) - b) <= 1e-3 * max(1.0, abs(b))


def issues(name):
    r, mod = load(name)
    out = [e for e in r["errors"] if not e.startswith("jpatcher: doesn't understand getattr")]
    cs = controls(mod)
    reads = [[c[0], c[1], c[2]] for c in cs]
    names = [n for copy in ask([[], []], reads) for n in copy["names"]]
    out += [f"pix name used twice: {n}" for n in sorted(set(names)) if names.count(n) > 1]
    if not cs:
        out.append("no control found to move")
    for a, b in ((3, 4), (4, 3)):                          # copy 1 low and copy 2 high, then the other way round
        ask([[[c[0], c[a]] for c in cs], [[c[0], c[b]] for c in cs]], reads)
        time.sleep(.3)
        got = ask([[], []], reads)
        out += [f"copy {i + 1} {c[0]}: pix has {got[i]['values'].get(c[0])}, its control is at {c[k]:.4g}"
                for i, k in enumerate((a, b)) for c in cs if not near(got[i]["values"].get(c[0]), c[k])]
    return out, len(cs), names


def test_two_copies_run_together():
    bad = 0
    for name in MODULES:
        out, n, names = issues(name)
        print(f"    {name}: {n} controls moved in each copy; pix {names}")
        for line in out[:12]:
            print(f"      BAD {line}")
        bad += len(out)
    check("faults with two copies loaded", bad, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
