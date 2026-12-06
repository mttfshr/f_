"""test_singularities_count.py -- tier-1 tests for the count chain of f_singularities (merged 2026-11-29) (tasks T011; spec SC-001).

Ground truth is independent of the mirror: the plain sum of a 0/1 image (any size), the stage-size ladder worked by
hand, the detector's own float64 reference on saved spike states, and closed forms for the counter (a constant change
per frame gives rate_n = d (1 - (1 - a)^n)). A mutation check follows, and one test shows why jit.fx.an.mean was not
used (a model of its source, the edge read assumed to clamp: inferred).

Run:  tests/run.sh -q tests/modules/singularities/test_singularities_count.py
"""
import sys
from pathlib import Path

import numpy as np

import paths as _paths
from harness import check, note, run  # noqa: E402
from singularities_count_mirror import (F32, ancestor_mean_model, block_sum, count, counter_step, reduce_count,
                                stage_sizes, total_marks, bang_sequence)  # noqa: E402

for sub in ("cgl", "singularities"):
    sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / sub))
sys.path.insert(0, str(_paths.REPO / "tests" / "records"))
import cgl_mirror as cm  # noqa: E402

STATES = _paths.REPO / "scratch" / "experiments" / "defects_spike"
SIZES = ((256, 256), (1080, 1920), (255, 129), (1001, 563), (1, 7), (7, 1), (1, 1), (9, 9), (64, 33))


def sparse(h, w, seed, p=0.003):
    r = np.random.default_rng(seed)
    return (r.random((h, w)) < p).astype(F32)


def test_stage_ladder():
    check("1080x1920, k 8: sizes", float(stage_sizes(1080, 1920, 8) != [(135, 240), (17, 30), (3, 4), (1, 1)]), 0)
    check("256x256, k 8: sizes", float(stage_sizes(256, 256, 8) != [(32, 32), (4, 4), (1, 1)]), 0)
    check("1x1: no stages", float(stage_sizes(1, 1, 8) != []), 0)
    note("1080x1920, k 2: stages", len(stage_sizes(1080, 1920, 2)))


def test_block_sum_equals_plain_sum_at_any_size():
    for k in (2, 8):
        for h, w in SIZES:
            for seed in (1, 2):
                a = sparse(h, w, seed, p=0.2)
                check(f"k {k} {h}x{w} seed {seed}: |sum - plain sum|", abs(reduce_count(a, k) - float(a.sum())), 0)


def test_dense_exactness():
    a = np.ones((1080, 1920), F32)
    check("all ones 1080x1920: |sum - 2073600|", abs(reduce_count(a, 8) - 1080 * 1920), 0)


def test_count_equals_detector_marks_on_noise():
    for seed in (3, 4):
        r = np.random.default_rng(seed)
        t = np.zeros((130, 70, 4), F32)
        t[..., 0] = F32(0.5) + F32(0.5) * r.standard_normal((130, 70)).astype(F32).clip(-1, 1)
        t[..., 1] = F32(0.5) + F32(0.5) * r.standard_normal((130, 70)).astype(F32).clip(-1, 1)
        t[..., 3] = 1
        m = total_marks(t)
        check(f"seed {seed}: count vs mark total", abs(count(t) - float(m.sum())), 0)
        note(f"seed {seed} count", count(t))


def test_count_on_saved_spike_states_equals_float64_reference():
    import spike_defects as sd
    done = 0
    for regime in ("PT", "DT", "STAB", "FRZ"):
        path = STATES / f"states_{regime}.npy"
        if not path.exists():
            note(f"{regime}", f"{path.name} missing (scratch is gitignored): skipped")
            continue
        states = np.load(path)
        for idx in (0, 4, 9):
            A = states[idx]
            tex = cm.vec_encode(cm.from_complex(A), dt=0.1)
            ref = sd.count_pm(sd.w_ref(A)[0])
            check(f"{regime}[{idx}] count vs float64 reference {ref}", abs(count(tex) - (ref[0] + ref[1])), 0)
            done += 1
    note("states checked", done)


def test_uniform_and_neutral_fields_count_zero():
    t = np.zeros((64, 64, 4), F32)
    t[..., 0], t[..., 1], t[..., 3] = 1.0, 0.5, 1.0
    check("uniform field", count(t), 0)


def test_counter_pulses():
    check("rise", float(counter_step(5, 7)[:2] != (1.0, 0.0)), 0)
    check("fall", float(counter_step(7, 5)[:2] != (0.0, 1.0)), 0)
    check("unchanged", float(counter_step(5, 5)[:2] != (0.0, 0.0)), 0)
    check("first frame: no pulse", float(counter_step(None, 5)[:2] != (0.0, 0.0)), 0)
    note("birth and death in one frame", "net change 0 -> no pulse (spec Edge Cases)")
    check("birth + death same frame: no pulse", float(counter_step(5, 5)[:2] != (0.0, 0.0)), 0)


def test_rate_is_the_unsmoothed_absolute_change():
    """Matt, 2026-11-29: no Smooth control, the rate outlet is abs(count change) / Scale; smooth it downstream."""
    check("rise by 6", abs(counter_step(3, 9)[2] - 6.0), 0)
    check("fall by 6", abs(counter_step(9, 3)[2] - 6.0), 0)
    check("unchanged", abs(counter_step(4, 4)[2]), 0)
    check("first frame", abs(counter_step(None, 40)[2]), 0)


def test_why_not_an_mean():
    """A model of jit.fx.an.mean's source (inferred, edge read assumed to clamp): exact at 256x256, not at 1080x1920."""
    a = sparse(256, 256, 1, p=0.05)
    check("256x256: model mean * n vs sum", abs(ancestor_mean_model(a) * a.size - float(a.sum())), 1e-3)
    b = sparse(1080, 1920, 1, p=0.003)
    err = abs(ancestor_mean_model(b) * b.size - float(b.sum()))
    note("1080x1920 model error in marks (count %d)" % int(b.sum()), f"{err:.1f}")
    check("1080x1920: an.mean model is NOT exact (error > 0.5 mark)", float(err <= 0.5), 0)


def test_built_patcher_stage_ids_match_the_definition():
    import json
    d = json.load(open(_paths.REPO / "package" / "patchers" / "f_singularities.maxpat"))["patcher"]
    names = {b["box"]["id"]: b["box"].get("text", "") for b in d["boxes"]}
    for oid, stage in (("obj-52", "s1"), ("obj-53", "s2"), ("obj-54", "s3"), ("obj-55", "s4"), ("obj-56", "pack")):
        check(f"{oid} is stage {stage}", float(f"_stage_{stage} " not in names.get(oid, "") + " "), 0)


def run_js(steps):
    import json, shutil, subprocess
    node = shutil.which("node")
    if node is None:
        return None
    r = subprocess.run([node, str(_paths.REPO / "tests" / "modules" / "singularities" / "singularities_count_js_run.js"),
                        str(_paths.REPO / "package" / "javascript" / "singularities_count.js")],
                       input=json.dumps({"steps": steps}), capture_output=True, text=True, timeout=30)
    if r.returncode:
        raise AssertionError(r.stderr)
    return json.loads(r.stdout)


JS_SEQ = [(0, 16), (0, 16), (3, 16), (3, 33), (5, 16), (2, 16), (2, 500), (10, 16), (9, 16), (9, 16), (9, 16), (40, 16)]


def test_js_matches_the_mirror():
    """singularities_count.js (the CPU half: count and rate floats, up and down bangs) run under node against counter_step()."""
    for full_scale in (64.0, 100.0, 7.0):
        steps, t = [{"msg": "full_scale", "args": [full_scale]}], 1000
        for c, dt_ms in JS_SEQ:
            t += dt_ms
            steps.append({"count": c, "t": t})
        out = run_js(steps)
        if out is None:
            note("node", "not found: the js test is skipped")
            return
        prev = None
        for n, ((c, dt_ms), frame) in enumerate(zip(JS_SEQ, out)):
            up, down, change = counter_step(prev, float(c))
            prev = float(c)
            got = {}
            for o, v in frame["out"]:
                got.setdefault(o, []).append(v)
            tag = f"fs {full_scale:g} frame {n} count {c}"
            check(f"{tag}: count/full_scale", abs(got[0][0] - c / full_scale), 1e-12)
            check(f"{tag}: rate/full_scale (abs change)", abs(got[3][0] - change / full_scale), 1e-12)
            check(f"{tag}: up bang", float((1 in got) != bool(up)), 0)
            check(f"{tag}: down bang", float((2 in got) != bool(down)), 0)


def test_js_debounce_matches_the_model():
    """Debounce: a bang is dropped if the same kind fired less than the gap ago; count and rate are not debounced."""
    counts = [0, 2, 0, 3, 1, 4, 2, 5, 5, 1, 6, 0]
    times = [1000 + 40 * k for k in range(len(counts))]          # 40 ms frames
    for gap in (0.0, 50.0, 100.0, 500.0):
        steps = [{"msg": "debounce", "args": [gap]}] + [{"count": c, "t": t} for c, t in zip(counts, times)]
        out = run_js(steps)
        if out is None:
            note("node", "not found: the js test is skipped")
            return
        want = bang_sequence(counts, times, gap)
        for n, ((c, t), frame, (up, down)) in enumerate(zip(zip(counts, times), out, want)):
            got = {}
            for o, v in frame["out"]:
                got.setdefault(o, []).append(v)
            check(f"gap {gap:g} frame {n}: up bang", float((1 in got) != bool(up)), 0)
            check(f"gap {gap:g} frame {n}: down bang", float((2 in got) != bool(down)), 0)
            check(f"gap {gap:g} frame {n}: count still sent", abs(got[0][0] - c / 64.0), 1e-12)
    n0 = sum(u + d for u, d in bang_sequence(counts, times, 0.0))
    n500 = sum(u + d for u, d in bang_sequence(counts, times, 500.0))
    note("bangs over the 12 frames", f"gap 0: {int(n0)}, gap 500: {int(n500)}")
    check("a large gap drops bangs", float(n500 >= n0), 0)


def test_js_bypass_and_first_frame():
    steps = [{"msg": "param", "args": ["bypass_gate", 1]}, {"count": 9, "t": 1000}, {"count": 12, "t": 1016},
             {"msg": "param", "args": ["bypass_gate", 0]}, {"count": 15, "t": 1032}, {"msg": "reset"}, {"count": 40, "t": 1048}]
    out = run_js(steps)
    if out is None:
        note("node", "not found: the js test is skipped")
        return
    check("bypass: outlets 0 and 3 send 0, no bang", float(out[0]["out"] != [[3, 0], [0, 0]] or out[1]["out"] != [[3, 0], [0, 0]]), 0)
    check("after bypass: up bang on 12 -> 15", float(not any(o == 1 for o, v in out[2]["out"])), 0)
    check("after reset: first frame, no bang", float(any(o in (1, 2) for o, v in out[3]["out"])), 0)


def test_mutations_are_caught():
    a = sparse(1001, 563, 7, p=0.01)
    check("baseline exact", abs(reduce_count(a, 8) - float(a.sum())), 0)
    for bug in ("avg", "drop_edge"):
        e = abs(reduce_count(a, 8, bug) - float(a.sum()))
        note(f"bug {bug}: error", e)
        check(f"bug {bug} is detected (error >= 0.5)", float(e < 0.5), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
