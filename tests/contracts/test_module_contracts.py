"""
test_module_contracts.py -- offline contract check of every shipped f_
bpatcher (.specify/test_bench/tasks_extensions.md T101). No Max needed.

For each module: every `route` name reaches an attrui; every attrui
attribute exists on the pix it drives (a codebox Param or a built-in
jit.gl.pix attribute); no route name that is itself a Param is wired to a
*different* attribute (cross-wiring). Per jit.gl.pix (all stages of a
multi-stage module, not just the first): every codebox Param has a driver and
is actually read, a pix without a codebox is a pure in->out identity pass, and
every gen `in N` / `out N` has a cord on the pix. (These last checks were
ported from the retired build/audit_interface.py.)

Known, recorded issues are reported as XFAIL with a pointer instead of
failing the suite; if one starts passing it reports XPASS -- remove it from
KNOWN_ISSUES then. Anything not listed fails.

Run:  tests/run.sh tests/contracts/test_module_contracts.py
"""
import sys
from collections import defaultdict

from harness import check, run
from module_contract import Module, shipped_modules, pix_params

# Modules whose control structure isn't route -> attrui -> pix Param.
NOT_APPLICABLE = {
    "f_a_ripple": "gen~ audio, no jit.gl.pix",
    "f_a_decorrelate": "pfft~ audio, no jit.gl.pix",
    "f_a_purr": "gen~ audio, no jit.gl.pix",
    "f_chladni_audio": "audio companion patch, no jit.gl.pix",
    "f_modules": "module menu, no jit.gl.pix",
    "f_brush": "picture source: `brush` and `path` drive the script (js f_brush.js), not a pix; its one pix Param is wired from the Invert toggle (src/f_brush/build_brush_patcher.py)",
    "f_texrouter": "texture routing utility; routes drive routing logic, not pix Params",
    "f_lfo": "CPU LFO (js engine, jit.matrix to jit.gl.texture); no jit.gl.pix, so the pix-based harness does not apply; its texture outlet has its own bench, tests/modules/f_lfo/bench_lfo_module.py (f_lfo tasks.md T024)",
    "f_pendulum_lfo": "CPU pendulum control source (js engine, jit.matrix to jit.gl.texture); no jit.gl.pix, so the pix-based harness does not apply; its outlets have their own bench, tests/modules/f_pendulum_lfo/bench_pendulum_lfo_module.py (f_pendulum_lfo tasks.md T024)",
    "f_util_matrix_2": "modulation-routing utility (draft); routes go to js",
    "f_util_vary_row": "one row of f_util_vary (hand-built js control utility); routes go to the row UI and js, no jit.gl.pix",
    "f_util_profile": "CPU-side profiler; routes drive jit/js objects, not pix Params",
}

# (module, kind, detail) -> pointer to where it's recorded.
# undriven / unused details are "<pix name>.<param>".
_SEEDS_NOTE = ("documented in the shipped codebox header: active_blend/sentinel are live "
               "Params in both search stages, only stage 1b's active_blend is wired (to `bomb`); "
               ".specify/stable/f_vf_seeds/plan.md addendum on active_blend")
_MASONRY_NOTE = ("dead mod-matrix cell: declared, never read by the codebox (the phantom cells "
                 "noted in .specify/plan.md 'Infrastructure: f_util_matrix' and "
                 "ideas/f_util_mod_texture.md); resolves with the mod-texture convention decision")
KNOWN_ISSUES = {
    ("f_vf_seeds", "undriven", "#0_vfseeds_search_a.active_blend"): _SEEDS_NOTE,
    ("f_vf_seeds", "undriven", "#0_vfseeds_search_a.sentinel"): _SEEDS_NOTE,
    ("f_vf_seeds", "undriven", "#0_vfseeds_search_b.sentinel"): _SEEDS_NOTE,
}
_KS_NOTE = ("documented in src/f_ks/codebox_pass.gen header: {} is a fixed solver constant that stays a Param "
            "only so the bench can vary it (tests/modules/ks/bench_ks.py); it is not a performable "
            "control (spec FR-001: L = 50, FR-003: seed amplitude 1)")
KNOWN_ISSUES[("f_ks", "undriven", "#0_ks_pass.amp")] = _KS_NOTE.format("amp")
_PC_NOTE = ("documented in src/f_poincare/definition.py and tasks.md T004/T032: {} is a fixed constant ({}) that stays a Param "
            "only so the bench can vary it (tests/modules/poincare/bench_poincare.py); not a performable control (Matt decides "
            "in T050 whether iterations is exposed)")
KNOWN_ISSUES[("f_poincare", "undriven", "#0_poinc_pix.iterations")] = _PC_NOTE.format("iterations", "32")
KNOWN_ISSUES[("f_poincare", "undriven", "#0_poinc_pix.rim_fade")] = _PC_NOTE.format("rim_fade", "0.99, moved in by the camera inside the codebox")
_WF_NOTE = ("documented in src/f_wave_field/codebox_spec.gen and codebox_real.gen headers: dt is the per-frame model step "
            "(gate G3: one draw = 1/60 model second), a fixed constant that stays a Param only so the bench can vary it "
            "(tests/modules/wave_field/bench_wave_field.py); it is not a performable control")
for _n in ("spec", "real"):
    KNOWN_ISSUES[("f_wave_field", "undriven", f"#0_wf_{_n}.dt")] = _WF_NOTE
_RT_NOTE = ("set as DT and DRAG in tests/modules/rt/rt_mirror.py: {} is a fixed constant of the simulation that stays a Param "
            "only so the bench can set it (tests/modules/rt/bench_rt.py); it is not a performable control")
for _stage, _name in (("dye", "dt"), ("adv", "dt"), ("spec", "dt"), ("spec", "drag"), ("enc", "dt")):
    KNOWN_ISSUES[("f_rt", "undriven", f"#0_rt_{_stage}.{_name}")] = _RT_NOTE.format(_name)

_FC_NOTE = ("documented in src/f_wc/codebox_*.gen headers and spec Revision 2: {} is a settled "
            "constant of the parity build ({}) that stays a Param only so the bench can vary it "
            "(tests/modules/wc) and Phase D can drive it (T061 s_depth/s_rate, T064 n); "
            "it is not a performable control yet")
for _n in ("seed", "blurx", "blury", "enc"):
    KNOWN_ISSUES[("f_wc", "undriven", f"#0_wc_{_n}.n")] = _FC_NOTE.format(
        "n", "the 1024 solver grid size, S1; default asserted equal to the @dim by test_wc_codebox_static.py")
# s_depth / s_rate: removed 2026-10-24 (T061) -- the Depth / Period dials drive s_depth / s_period now.
for _p in ("drift", "phase", "regularity", "skip", "speed_var"):
    KNOWN_ISSUES[("f_masonry", "unused", f"masonry_pix.{_p}_mod_amt_a")] = _MASONRY_NOTE

KNOWN_ISSUES[("f_bitfield", "unused", "#0_bitfield_pix.src_mode")] = (
    "vs_inState's flag, driven by the builder; the codebox declares it so the message is accepted and does not need it: "
    "nothing patched is vs_black, which adds no offset")

KNOWN_ISSUES[("f_substitution", "unused", "#0_substitution_pix.src_mode")] = (
    "vs_inState's flag, driven by the builder (dual archetype); the codebox declares it and never reads the inlet")

KNOWN_ISSUES[("f_quasi", "unused", "#0_quasi_pix.src_mode")] = (
    "documented in src/f_quasi/codebox_quasi.gen header: src_mode is the dual archetype's vs_inState flag, driven by "
    "the builder; this generator has no processor mode, so the codebox declares it and never reads it "
    "(declared so the prepend param does not raise an invalid message)")

KNOWN_ISSUES[("f_vf_stamp", "unrouted", "stamp")] = (
    "the press is real but long: stamp -> gate_button -> `param stamp_gate` -> the envelope -> `param env` -> the stage "
    "(FR-007, FR-008, src/f_vf_stamp/definition.py). The pix is one hop past reach()'s max_depth of 6 and is found at 7. "
    "The gate's logic is tested in tests/build/test_build_gate_button.py, the path by bench_vf_stamp_module.py")

KNOWN_ISSUES[("f_rivalry", "unrouted", "rate")] = (
    "the rate sets vs_newTime's speed; the step count it makes is stored cold in an [i] and read at each draw "
    "(the draw order needs the clock to fire before the stages), so the cord from the dial stops at that store and the "
    "pix is reached only through the draw bang (src/f_rivalry/definition.py, clock). The count reaches n_steps and "
    "tick_base on the stages; a bench of the whole module varies Rate")

for _n in ("freeze", "reset"):
    KNOWN_ISSUES[("f_timemap", "unrouted", _n)] = (
        "drives the frame store script (v8 f_timemap_ring.js), not a pix (src/f_timemap/definition.py); "
        "the script's behavior is tested in tests/modules/timemap/test_timemap.py")

for _n in ("push", "gravity", "angle", "turn", "count", "fill", "sizemix", "restart", "drag", "friction"):
    KNOWN_ISSUES[("f_jam", "unrouted", _n)] = (
        "drives the script (v8 f_jam.js) or the physics (jit.phys.multiple), not a pix (src/f_jam/definition.py); "
        "the script is tested in tests/modules/jam/test_jam.py, the live module in bench_jam_module.py")
for _n in ("pitch", "glide", "level", "note", "hz"):
    KNOWN_ISSUES[("f_stylus", "unrouted", _n)] = (
        "drives the sound player (gen~, src/f_stylus/codebox_play.gen), not a pix (src/f_stylus/build_stylus_patcher.py); "
        "the player is tested in tests/modules/stylus/test_stylus.py")
for _n in ("grip", "damping", "pull", "detune", "roll", "feedback", "hit", "timing"):
    KNOWN_ISSUES[("f_slip", "unrouted", _n)] = (
        "drives the script (v8 f_slip.js) or picks what the edge stage measures, not a pix (src/f_slip/definition.py); "
        "the script is tested in tests/modules/slip/test_slip.py")
for _n in ("shrink", "bond", "dry", "run", "spacing", "width", "level", "heal", "steer", "fade", "hit", "wet", "restart", "timing"):
    KNOWN_ISSUES[("f_crack", "unrouted", _n)] = (
        "drives the script (v8 f_crack.js), not a pix (src/f_crack/definition.py); "
        "the script is tested in tests/modules/crack/test_crack.py")
for _n in ("circuit", "chaos", "hz", "note", "bright", "fade", "size", "push", "level", "gray", "bypass"):
    KNOWN_ISSUES[("f_attractor", "unrouted", _n)] = (
        "drives the script (v8 f_attractor.js) and through it the gen~, not a pix; the script is tested in tests/modules/attractor/test_attractor_script.py")
for _n in ("#0_attractor_fade.kr", "#0_attractor_fade.kg", "#0_attractor_fade.kb", "#0_attractor_look.gray", "#0_attractor_look.bypass_gate"):
    KNOWN_ISSUES[("f_attractor", "undriven", _n)] = "set by the script (`param ...` from its outlets 3 and 4), not by a control wired to the pix"
for _n in ("speed", "linger", "level", "density", "width", "fade", "cut", "restart", "root", "replant", "timing"):
    KNOWN_ISSUES[("f_branch", "unrouted", _n)] = (
        "drives the script (v8 f_branch.js), not a pix (src/f_branch/definition.py); "
        "the script is tested in tests/modules/branch/test_branch.py")
KNOWN_ISSUES[("f_branch", "undriven", "#0_branch_pic.gw")] = (
    "set by the script (`param gw` from its outlet 6, with the stage's size) on every new frame shape, not by a control; "
    "bench_branch_module.py checks it at 1280 x 720")
for _n in ("grow", "shrink", "level", "speed", "stiffness", "width", "spacing", "restart", "timing"):
    KNOWN_ISSUES[("f_meander", "unrouted", _n)] = (
        "drives the script (v8 f_meander.js), not a pix (src/f_meander/definition.py); "
        "the script is tested in tests/modules/meander/test_meander.py")
for _n in ("gw", "gh", "lap"):
    KNOWN_ISSUES[("f_meander", "undriven", f"#0_meander_pic.{_n}")] = (
        "set by the script (`param` from its outlet 6): the grid on every new frame shape, lap on every new frame")
for _n in ("mode", "count", "speed", "threshold", "motion", "life", "extra", "tail", "size", "fade", "mark", "bonds", "link", "snap", "timing"):
    KNOWN_ISSUES[("f_tf_tracer", "unrouted", _n)] = (
        "drives the script (v8 f_tf_tracer.js), not a pix (src/f_tf_tracer/definition.py); "
        "the script is tested in tests/modules/tf_tracer/test_tracer.py")
for _n in ("gw", "gh"):
    KNOWN_ISSUES[("f_tf_tracer", "undriven", f"#0_tracer_field.{_n}")] = (
        "set by the script (`param` from its outlet 2) on every new frame shape, not by a control")
for _n in ("rain", "size", "grip", "wind", "land", "slip", "dry", "clear", "gust", "finger", "lift", "fingersize", "drop", "timing"):
    KNOWN_ISSUES[("f_rain", "unrouted", _n)] = (
        "drives the script (v8 f_rain.js), not a pix (src/f_rain/definition.py); "
        "the script is tested in tests/modules/rain/test_rain.py")
for _n in ("tilt", "heal", "pop", "push", "pushsize", "restart"):
    KNOWN_ISSUES[("f_soap", "unrouted", _n)] = (
        "drives the script (v8 f_soap.js), not a pix (src/f_soap/definition.py); the script is tested in tests/modules/soap/test_soap.py")
_SOAP_GRID = {"carry": "grid_w grid_h", "spec": "grid_w grid_h modes_w modes_h", "hole": "grid_w grid_h", "film": "grid_w grid_h", "wall": "grid_w grid_h", "look": "grid_h",
              **{_s: "axis_cells modes_kept" for _s in ("fx", "fy", "iy", "ix")}}
_SOAP_FRAME = {"carry": "frame_dt film_restart grav_x grav_y push_size " + " ".join(f"push_{_a}{_b}" for _a in "xyuv" for _b in "abcd"), "spec": "frame_dt",
               "hole": "frame_dt film_restart close_speed hole_life ring_turn " + " ".join(f"{_a}{_b}" for _a in ("age_", "ring_", "hole_x", "hole_y") for _b in "abcd"),
               "wall": "grav_x grav_y",
               "film": "frame_dt film_restart grav_x grav_y feed_clock start_seed age_a age_b age_c age_d"}
for _list, _why in ((_SOAP_GRID, "set from the script's `grid` message on every new frame shape (message boxes in src/f_soap/definition.py), not by a control"),
                    (_SOAP_FRAME, "sent by the script (v8 f_soap.js) every frame, not by a control")):
    for _s, _names in _list.items():
        for _n in _names.split():
            KNOWN_ISSUES[("f_soap", "undriven", f"#0_soap_{_s}.{_n}")] = _why + "; checked in test_soap.py, test_every_param_is_driven"
for _s, _n in (("carry", "taps"), ("film", "pic_taps"), ("wall", "mask_taps")):
    KNOWN_ISSUES[("f_soap", "undriven", f"#0_soap_{_s}.{_n}")] = "how finely an inlet is averaged down: a correctness setting, fixed at its default (as f_vf_fluid's taps)"
for _s, _n in (("blur_h", "grid_w"), ("blur_h", "grid_h"), ("along", "grid_w"), ("along", "grid_h"),
               ("across", "grid_w"), ("across", "grid_h")):
    KNOWN_ISSUES[("f_tf_hatch", "undriven", f"#0_hatch_stage_{_s}.{_n}")] = (
        "the Lines grid: set by js f_hatch_style.js from the Style menu and the render size; "
        "the cords are checked in tests/build/test_tf_hatch_wiring.py")
KNOWN_ISSUES[("f_rain", "undriven", "#0_rain_pic.gw")] = (
    "set by the script (`param gw` from its outlet 7, with the stage's size) on every new frame shape, not by a control")
for _n in ("frame_dt", "drop_size", "film_clear", "wipe_ax", "wipe_ay", "wipe_bx", "wipe_by", "wipe_r"):
    KNOWN_ISSUES[("f_rain", "undriven", f"#0_rain_film.{_n}")] = (
        "set by the script every frame (`param ...` from outlet 5 of v8 f_rain.js), not by a control; the stage is benched in bench_rain.py")
for _n in ("wall", "0", "1", "2", "3"):
    KNOWN_ISSUES[("f_jam", "unrouted", _n)] = (
        "not a control: an inner route that hands the script's wall positions to the four jit.phys.body walls")

KNOWN_ISSUES[("f_blur", "unrouted", "width")] = (
    "drives the script (v8 f_blur.js), which sizes the stages, not a pix (src/f_blur/definition.py); "
    "the script is tested in tests/modules/blur/test_blur_js.py")
_BLUR = {**{f"down{_i}": "src_w src_h dst_w dst_h" for _i in range(1, 8)},
         "blurh": "tex_w tex_h sigma vertical", "blurv": "tex_w tex_h sigma vertical", "last": "tex_w tex_h ren_w ren_h level"}
for _s, _names in _BLUR.items():
    for _n in _names.split():
        KNOWN_ISSUES[("f_blur", "undriven", f"#0_blur_{_s}.{_n}")] = (
            "sent by the script (`param` from v8 f_blur.js) with each stage's size, not by a control; checked in test_blur_js.py")
for _n, _d in (("hue_lower", "84.0"), ("hue_upper", "156.0")):
    KNOWN_ISSUES[("f_hue_processor", "default_mismatch", f"#0_hp_pix.{_n} (dial {_d} vs codebox 36.0)")] = (
        "the box holds an end of the band in degrees; hue_range.js turns the two ends into a center and half-widths (84 to 156 is 120 +/- 36), "
        "which this tracer cannot see. The values are tested in tests/modules/hue_processor/test_hue_band_ui.py")

# default_mismatch: f_masonry (mortar/width) and f_hue_processor (hue_upper) were initially
# flagged here pending Matt's call on which side -- dial or codebox literal -- was stale.
# Resolved 2026-10-15: masonry's shipped dial (0.5/0.5) confirmed as an intentional hand
# tune, not drift. hue_processor's hue_upper went to 156.0 then and back to 36.0 on 2026-12-25:
# 156 was the panel's absolute top degree reaching a half-width param through a direct binding,
# the bug fixed that day (f_hue_processor T001). Neither needs an entry here.

_seen_known = set()


def _issues(report, pix_param_union):
    issues = []
    for name in report["unrouted"]:
        issues.append(("unrouted", name))
    for b in report["bad_attr"]:
        issues.append(("bad_attr", b["attr"]))
    for name, attrs in report["route_map"].items():
        if name in pix_param_union and name not in attrs:
            issues.append(("cross_wired", name))
    for kind in ("undriven", "unused"):
        for d in report[kind]:
            issues.append((kind, f"{d['pix']}.{d['param']}"))
    for d in report["default_mismatch"]:
        issues.append(("default_mismatch",
                        f"{d['pix']}.{d['param']} (dial {d['widget_default']} vs codebox {d['codebox_default']})"))
    for nm in report["no_codebox"]:
        issues.append(("no_codebox", nm))
    for gap in report["port_gaps"]:
        issues.append(("port_gap", gap))
    return sorted(set(issues))


def _check_module(path):
    m = Module(path)
    r = m.analyze()
    union = set().union(*[pix_params(b) for b in m.pix().values()]) if m.pix() else set()
    unexpected = []
    for kind, detail in _issues(r, union):
        key = (r["module"], kind, detail)
        if key in KNOWN_ISSUES:
            _seen_known.add(key)
            print(f"    XFAIL {r['module']} {kind} '{detail}': {KNOWN_ISSUES[key]}")
        else:
            unexpected.append(f"{kind} '{detail}'")
    return r, unexpected


def test_all_modules_contract():
    bad = []
    checked = 0
    for path in shipped_modules():
        name = path.stem
        if name in NOT_APPLICABLE:
            print(f"    n/a   {name}: {NOT_APPLICABLE[name]}")
            continue
        if name.endswith("_version"):
            print(f"    skip  {name}: archived version file")
            continue
        r, unexpected = _check_module(path)
        checked += 1
        if unexpected:
            bad.append(f"{name}: {', '.join(unexpected)}")
            print(f"    BAD   {name}: {', '.join(unexpected)}")
    print(f"    ({checked} modules checked)")
    check("modules with unexpected contract issues", len(bad), 0)


def test_known_issues_still_present():
    """XPASS detector: a KNOWN_ISSUES entry that no longer occurs means it was
    fixed -- remove it so the suite guards against regressions."""
    if not _seen_known:
        for path in shipped_modules():
            if path.stem not in NOT_APPLICABLE and not path.stem.endswith("_version"):
                _check_module(path)
    gone = sorted(set(KNOWN_ISSUES) - _seen_known)
    for key in gone:
        print(f"    XPASS {key}: no longer occurs -- remove from KNOWN_ISSUES")
    check("known issues that now pass (remove them)", len(gone), 0)


def test_checker_catches_the_original_mix_amt_bug():
    """Self-check against the historical bug that motivated this test: a
    control bound to an attribute the codebox doesn't declare."""
    from module_contract import Module as M
    m = M.__new__(M)
    m.name = "synthetic"
    route = {"id": "r", "maxclass": "newobj", "text": "route strength", "numinlets": 1, "numoutlets": 2}
    dial = {"id": "d", "maxclass": "live.dial", "numinlets": 1, "numoutlets": 2}
    attr = {"id": "a", "maxclass": "attrui", "attr": "strength", "numinlets": 1, "numoutlets": 1}
    pix = {"id": "p", "maxclass": "newobj", "text": "jit.gl.pix vsynth @name x_pix", "numinlets": 1,
           "numoutlets": 2, "patcher": {"boxes": [{"box": {"maxclass": "codebox",
                                                           "code": "Param mix_amt(1);\nout1 = in1 * mix_amt;"}}]}}
    m.patcher = {"boxes": [{"box": b} for b in (route, dial, attr, pix)],
                 "lines": [{"patchline": {"source": s, "destination": d}}
                           for s, d in ((["r", 0], ["d", 0]), (["d", 0], ["a", 0]), (["a", 0], ["p", 0]))]}
    from collections import defaultdict
    m.boxes = {b["box"]["id"]: b["box"] for b in m.patcher["boxes"]}
    m.out = defaultdict(list)
    for line in m.patcher["lines"]:
        (s, so), (d, di) = line["patchline"]["source"], line["patchline"]["destination"]
        m.out[(s, so)].append((d, di))
    r = m.analyze()
    check("strength->mix_amt flagged as bad_attr",
          0 if any(b["attr"] == "strength" for b in r["bad_attr"]) else 1, 0)


# ---- synthetic fixtures: each new check must fire on a minimal bad patcher and
# ---- stay quiet on the matching good one (so it can't pass vacuously on the
# ---- shipped modules).

def _box(bid, maxclass="newobj", text="", outlets=1, **kw):
    return {"id": bid, "maxclass": maxclass, "text": text, "numinlets": 1,
            "numoutlets": outlets, **kw}


def _pix(code, gen_extra=(), gen_lines=()):
    """A jit.gl.pix box with an embedded gen patcher. code=None: no codebox."""
    gen = [] if code is None else [{"box": {"id": "cb", "maxclass": "codebox", "code": code}}]
    gen += [{"box": b} for b in gen_extra]
    return {"id": "p", "maxclass": "newobj", "text": "jit.gl.pix vsynth @name x_pix",
            "numinlets": 2, "numoutlets": 2,
            "patcher": {"boxes": gen,
                        "lines": [{"patchline": {"source": [s, so], "destination": [d, di]}}
                                  for s, so, d, di in gen_lines]}}


def _synth(boxes, lines):
    """A Module built from raw box dicts and (src, outlet, dst, inlet) cords."""
    m = Module.__new__(Module)
    m.name = "synthetic"
    m.patcher = {"boxes": [{"box": b} for b in boxes],
                 "lines": [{"patchline": {"source": [s, so], "destination": [d, di]}}
                           for s, so, d, di in lines]}
    m.boxes = {b["id"]: b for b in boxes}
    m.out = defaultdict(list)
    for s, so, d, di in lines:
        m.out[(s, so)].append((d, di))
    return m


def _ids(report, key):
    return sorted(d["param"] if isinstance(d, dict) else d for d in report[key])


GAIN = "Param gain(1);\nout1 = in1 * gain;"


def test_undriven_param_detected_and_each_driver_kind_clears_it():
    pix = _pix(GAIN)
    bare = _synth([pix], []).analyze()
    check("bare Param is undriven", 0 if _ids(bare, "undriven") == ["gain"] else 1, 0)

    prep = _synth([pix, _box("pp", text="prepend param gain")], [("pp", 0, "p", 0)]).analyze()
    check("`prepend param gain` -> pix drives it", len(prep["undriven"]), 0)

    msg = _synth([pix, _box("mm", "message", "param gain 0.5")], [("mm", 0, "p", 0)]).analyze()
    check("`param gain 0.5` message -> pix drives it", len(msg["undriven"]), 0)

    attr = _box("at", "attrui", attr="gain")
    fed = _synth([pix, attr, _box("dl", "live.dial", outlets=2)],
                 [("dl", 0, "at", 0), ("at", 0, "p", 0)]).analyze()
    check("attrui fed by a dial drives it", len(fed["undriven"]), 0)

    inl = _synth([pix, attr, _box("in0", "inlet")],
                 [("in0", 0, "at", 0), ("at", 0, "p", 0)]).analyze()
    check("attrui fed by an inlet drives it", len(inl["undriven"]), 0)

    dangling = _synth([pix, attr], [("at", 0, "p", 0)]).analyze()
    check("an attrui nothing feeds does NOT count as a driver",
          0 if _ids(dangling, "undriven") == ["gain"] else 1, 0)

    shown = _synth([pix, dict(attr, presentation=1)], [("at", 0, "p", 0)]).analyze()
    check("an attrui on the presentation panel is its own control",
          len(shown["undriven"]), 0)

    other = _synth([pix, _box("pp", text="prepend param other")], [("pp", 0, "p", 0)]).analyze()
    check("a driver for a different name does not clear it",
          0 if _ids(other, "undriven") == ["gain"] else 1, 0)

    away = _synth([pix, _box("pp", text="prepend param gain")], []).analyze()
    check("an unconnected `prepend param gain` does not clear it",
          0 if _ids(away, "undriven") == ["gain"] else 1, 0)

    bypass = _synth([_pix("Param bypass(0);\nout1 = in1 * (1 - bypass);")], []).analyze()
    check("Param bypass needs no driver", len(bypass["undriven"]), 0)


def test_mod_handler_drives_only_mod_amt_params_and_only_while_wired():
    pix = _pix("Param foo(1);\nParam foo_mod_amt_a(0);\nout1 = in1 * foo + foo_mod_amt_a;")
    js = _box("js", text="js f_util_mod_handler.js")
    wired = _synth([pix, js], [("js", 0, "p", 0)]).analyze()
    check("handler wired: only the *_mod_amt_* Param is covered",
          0 if _ids(wired, "undriven") == ["foo"] else 1, 0)
    cut = _synth([pix, js], []).analyze()
    check("handler not wired: both flagged",
          0 if _ids(cut, "undriven") == ["foo", "foo_mod_amt_a"] else 1, 0)


def test_unused_param_detected_and_comments_dont_count_as_use():
    used = _synth([_pix(GAIN)], []).analyze()
    check("a read Param is not unused", len(used["unused"]), 0)
    dead = _synth([_pix("Param gain(1);\nout1 = in1;")], []).analyze()
    check("a never-read Param is unused", 0 if _ids(dead, "unused") == ["gain"] else 1, 0)
    cmt = _synth([_pix("Param gain(1);\n// gain is not used here\n/* gain */\nout1 = in1;")], []).analyze()
    check("mentions in comments are not use", 0 if _ids(cmt, "unused") == ["gain"] else 1, 0)
    sub = _synth([_pix("Param gain(1);\nParam gainer(1);\nout1 = in1 * gainer;")], []).analyze()
    check("a longer name does not count as use of a shorter one",
          0 if _ids(sub, "unused") == ["gain"] else 1, 0)


def _dial(bid, initial, varname="gain"):
    return _box(bid, "live.dial", outlets=2, varname=varname, saved_attribute_attributes={
        "valueof": {"parameter_initial": [initial], "parameter_initial_enable": 1}})


def test_default_mismatch_detected_between_dial_init_and_codebox_literal():
    """The f_vf_vorticity bug: a live.dial's parameter_initial (what the UI
    says the module should boot at) disagreeing with the codebox's own
    `Param name(X)` literal (what it silently boots at if that init message
    is ever dropped -- jit.gl.pix rejects a param sent before first render,
    see jit-gen-codebox skill). Both values are real and present; they just
    have to agree, or the module's true boot state is whichever one a given
    load happens to land on."""
    attr = _box("at", "attrui", attr="gain")

    mismatched = _synth([_pix("Param gain(0.0);\nout1 = in1 * gain;"), attr, _dial("dl", 0.1)],
                        [("dl", 0, "at", 0), ("at", 0, "p", 0)]).analyze()
    check("dial init 0.1 vs codebox literal 0.0 is flagged",
          0 if [(d["pix"], d["param"]) for d in mismatched["default_mismatch"]] == [("x_pix", "gain")] else 1, 0)

    matched = _synth([_pix("Param gain(0.1);\nout1 = in1 * gain;"), attr, _dial("dl", 0.1)],
                     [("dl", 0, "at", 0), ("at", 0, "p", 0)]).analyze()
    check("dial init matching the codebox literal is quiet", len(matched["default_mismatch"]), 0)

    no_init = _synth([_pix("Param gain(0.0);\nout1 = in1 * gain;"), attr,
                      _box("dl", "live.dial", outlets=2)],
                     [("dl", 0, "at", 0), ("at", 0, "p", 0)]).analyze()
    check("a dial with no parameter_initial isn't asserting a boot value -- quiet",
          len(no_init["default_mismatch"]), 0)

    jsui_fed = _synth([_pix("Param gain(0.0);\nout1 = in1 * gain;"), attr, _dial("dl", 0.1),
                       _box("js", "jsui")],
                      [("js", 0, "at", 0), ("at", 0, "p", 0)]).analyze()
    check("matched by name, not by wire -- a band-editor control whose attrui is "
          "wired from a jsui (f_luma_processor's real shape), with the dial itself "
          "unwired, is still caught",
          0 if [(d["pix"], d["param"]) for d in jsui_fed["default_mismatch"]] == [("x_pix", "gain")] else 1, 0)

    ambiguous = _synth([_pix("Param gain(0.0);\nout1 = in1 * gain;"), attr,
                        _dial("d1", 0.1), _dial("d2", 0.2)],
                       [("d1", 0, "at", 0), ("at", 0, "p", 0)]).analyze()
    check("two widgets answering to the same name is ambiguous -- quiet, not a guess",
          len(ambiguous["default_mismatch"]), 0)


def test_no_codebox_allows_only_a_pure_identity_pass():
    ports = [_box("i1", text="in 1"), _box("o1", text="out 1")]
    ident = _synth([_pix(None, ports, [("i1", 0, "o1", 0)])], []).analyze()
    check("in 1 -> out 1 identity pass is fine", len(ident["no_codebox"]), 0)
    unwired = _synth([_pix(None, ports, [])], []).analyze()
    check("in/out with no cord between them is flagged",
          0 if unwired["no_codebox"] == ["x_pix"] else 1, 0)
    empty = _synth([_pix(None)], []).analyze()
    check("an empty gen is flagged", 0 if empty["no_codebox"] == ["x_pix"] else 1, 0)
    other = _synth([_pix(None, ports + [_box("m", text="* 2")],
                         [("i1", 0, "m", 0), ("m", 0, "o1", 0)])], []).analyze()
    check("a gen that does any processing without a codebox is flagged",
          0 if other["no_codebox"] == ["x_pix"] else 1, 0)


def test_port_gaps_for_unconnected_gen_ports():
    ports = [_box("i1", text="in 1"), _box("i2", text="in 2"), _box("o1", text="out 1")]
    pix = _pix("out1 = in1 + in2;", ports)
    src, sink = _box("src"), _box("sink")
    gap = _synth([pix, src], [("src", 0, "p", 0)]).analyze()
    check("in 2 and out 1 uncabled are both reported",
          0 if gap["port_gaps"] == ["x_pix:in2", "x_pix:out1"] else 1, 0)
    full = _synth([pix, src, sink], [("src", 0, "p", 0), ("src", 0, "p", 1), ("p", 0, "sink", 0)]).analyze()
    check("fully cabled pix has no gaps", len(full["port_gaps"]), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
