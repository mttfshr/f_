"""
bench_modules.py -- E3 live module contract suite
(.specify/test_bench/tasks_extensions.md T105-T107). Needs Max with
tests/bench/bench_module.maxpat open (Vsynth performance patches closed).
Each module gets a freshly reopened bench (see modulebench.run_module).

Per module, asserted:
  - loads and every outlet produces a frame
  - no unexpected Max errors (environment noise and known issues excluded)
  - every route parameter with a known range, sent as a control message,
    reads back unchanged on its target pix attribute
  - bypass (jsui, i.e. a click): a processor's out1 == in1 exactly, and every outlet listed
    in BYPASS_EXPECT shows what that table says (tests/contracts/test_bench_expect.py keeps it complete)
Reported, not asserted:
  - whether the documented `bypass 1` control message works
  - pix objects the bypass leaves active

Run:  tests/bench.sh tests/contracts/bench_modules.py   (~3 s per module)
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 70

import datetime
import hashlib
import json
import re
import os
import sys
import time
from pathlib import Path

import numpy as np

import benchclient as bc
import maxlog
import modulebench as mb
from harness import check, run
from module_contract import shipped_modules
from test_module_contracts import NOT_APPLICABLE

# BENCH_MODULES=f_a,f_b limits the run to those modules (tests/bench.sh --changed
# sets it when only some patchers changed). Empty means all.
ONLY = {m for m in os.environ.get("BENCH_MODULES", "").split(",") if m}

# Known live issues, XFAIL with a pointer: {(module, kind, detail): why}. An entry that no longer occurs is reported as XPASS and
# must be removed (test_known_live_issues_still_present).
KNOWN = {
    ("f_wavetable", "param", "rotation"): ("by design, as vs_wfg_3: the bench sends every route message in order and the later "
                                           "`sync_lock` presets the rotation dial (45 x index), so the readback is the preset, not the sent value"),
    # 2026-11-29: f_singularities' count params go to the singularities_count.js (obj-raw-90), not to a pix, so there is no pix attribute to read back.
    ("f_singularities", "param", "debounce"): "targets the singularities_count.js, not a pix; its effect is tested under node (test_singularities_count.py)",
    ("f_singularities", "param", "full_scale"): "targets the singularities_count.js, not a pix; its effect is tested under node (test_singularities_count.py)",
}

# What each outlet must show under bypass: {module: {outlet: expectation}}.  A processor's
# out1 is checked as `in1` without being listed (the implicit default, see module_issues);
# every other outlet of a module moved to `bypass_mode: "param"` (plan.md item 10, Matt's
# 2026-10-05 passthrough rule) is listed here, and tests/contracts/test_bench_expect.py fails when one
# is missing.  The bench feeds in1 random char-representable RGBA and every other inlet
# neutral gray (128/255 in all four channels, modulebench.neutral).  Expectations:
#   ("in", k)            equals the texture fed to inlet k, exactly
#   ("vec", k, tol)      the vecfield passthrough of inlet k: (R, G, 0.5, 1.0); a char outlet
#                        cannot hold 0.5 exactly, hence the tolerance there
#   ("red", k)           the red channel of inlet k on r, g and b, alpha 1 (f_engrave's mask and phase outlets)
#   ("packed", k, tol)   the raw tensor of inlet k in the packed form (f_tensor_type.md; f_tf_blend)
#   ("const", rgba, tol) a constant (a module with no texture input, bypassed to neutral values)
# Expectations other than ("in", 1) for f_stipple, f_grain, f_chladni and the out3 of
# f_vf_prism / f_vf_advect were derived from the codeboxes (2026-10-06); both have since passed live
# (contract bench, tests/logs/20261106-081412-bench.log, 0 unexpected issues).
IN1 = ("in", 1)
BYPASS_EXPECT = {
    "f_vf_warp": {2: IN1},      # out2 is the isolated warped layer; bypassed it is the unwarped source (fixed 2026-09-23)
    "f_vf_glow": {2: IN1},
    "f_vf_streak": {2: IN1},
    "f_crossover": {2: IN1, 3: IN1, 4: IN1},            # high, mid, low outlets: bypassed they are the source (G14)
    "f_dynamics": {2: IN1, 3: IN1},                     # level and gate outlets: bypassed they are the source (G4)
    "f_wavetable": {                                    # generator, no source (T015): outlet 1 black, outlet 2 white, A = 1
        1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),
        2: ("const", (1.0, 1.0, 1.0, 1.0), 0.0),
    },
    "f_vf_resonate": {2: IN1},                          # out2 is the isolated signed layer; bypassed it is the source (G20)
    "f_vf_chroma": {2: IN1},
    "f_vf_seeds": {                                     # generator (shape tex on inlet 0); Matt 2026-11-06: bypass passes inlet 0 on out1
        1: IN1,                                         # composite stage: the shape texture
        2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # mask: black, A = 1
        3: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # seed coord: black, A = 1
    },
    "f_vf_lk": {2: ("const", (0.0, 0.5, 0.5, 1.0), 1e-6)},   # confidence: neutral; out1 is the source frame (implicit)
    "f_vf_prism": {2: IN1, 3: ("vec", 2, 0.0042)},     # out3: the vecfield input (neutral 0.5 if unconnected)
    "f_caustic": {2: IN1},
    "f_particles": {1: IN1, 2: IN1},   # 2026-11-29: both outlets are the source under bypass (composite and density layer; the state keeps running); dual archetype, so out1 is not implicit
    "f_vf_split": {2: IN1},
    "f_substitution": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},   # generator: black, A = 1
    "f_ca": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),              # generator: cells and trail black, A = 1
             2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},
    "f_rulerow": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},        # generator: black, A = 1
    "f_sandpile": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # generator: heights and topplings black, A = 1
                   2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},
    "f_slip": {2: ("const", (0.5, 0.5, 0.5, 1.0), 0.0)},      # outlet 1 is the shift, 0.5 = none; outlet 0 passes the picture
    "f_crack": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0), 2: ("const", (0.5, 0.5, 0.5, 1.0), 0.0),
                3: ("const", (0.5, 0.5, 0.5, 1.0), 0.0), 4: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},   # generator: cracks and flash black, A = 1; two zero vecfields
    "f_attractor": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},   # generator: bypassed the figure is black, A = 1 (outlets 1 and 2 are audio)
    "f_branch": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0), 2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),
                 3: ("const", (0.5, 0.5, 0.5, 1.0), 0.0), 4: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},   # generator: branches, tips and flash black, A = 1; a zero vecfield
    "f_tf_tracer": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0), 2: ("in", 2),    # bypassed: no dots, black; the picture through;
                    3: ("const", (-1.0, -1.0, 0.0001, 1.0), 1e-4)},           # an empty center map
    "f_meander": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # generator: line and mask black, A = 1
                  2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},
    "f_rain": {1: IN1, 2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0), 3: ("const", (0.5, 0.5, 0.5, 1.0), 0.0),   # the picture; no landings; a zero vecfield;
               4: IN1, 5: ("const", (0.5, 0.5, 0.5, 1.0), 0.0)},   # the picture; a zero vecfield (out5 is past the bench's four slots: bench_rain.py has it)
    "f_jam": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0), 2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0), 3: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},   # generator: discs, center map and density black, A = 1
    "f_rivalry": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # generator: picture and dominance map black, A = 1
                  2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},
    "f_faraday": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # generator: height black, A = 1; the solver keeps running
                  2: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6)},      # neutral vecfield
    "f_soap": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0), 2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),
               3: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6)},      # generator: color and thickness black, A = 1; a neutral vecfield; the film keeps moving
    "f_rt": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),              # generator: look black, A = 1
             2: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6),             # neutral vecfield
             3: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},             # density black, A = 1
    "f_bitfield": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},   # generator: black, A = 1, with anything on inlet 0 (FR-009)
    "f_blend": {1: IN1},       # bypass_gate on the single pix: the base (inlet 0), rgb and alpha
    "f_splitscreen": {1: IN1,   # bypass_gate: input A on the composite (rgb and alpha)
                      2: ("const", (1.0, 0.0, 0.0, 0.0), 0.0)},   # the mask neutral: region A = 1
    "f_convolve": {1: IN1},    # bypass_gate on the out stage: the source (rgb and alpha); the transform stages keep running
    "f_phasemag": {1: IN1},    # bypass_gate on the out stage: A (rgb and alpha); the transform stages keep running
    "f_timemap": {1: IN1},     # bypass_gate on the out stage: the source; the frame store keeps running underneath
    "f_vf_flow": {1: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6)},       # bypass_gate: neutral vecfield
    "f_vf_fieldmap": {1: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6)},   # bypass_gate: neutral vecfield
    "f_vf_repulse": {1: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6)},    # bypass_gate: neutral vecfield (Matt, 2026-12-25)
    "f_vf_potential": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},   # bypass_gate: black, A = 1
    "f_tf_axisflow": {1: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6)},   # bypass_gate: neutral vecfield
    "f_tf_tensormap": {                                 # producer: bypass = zero tensor on both outlets, not a passthrough
        1: ("const", (0.0, 0.5, 0.0, 1.0), 1e-6),      # raw tensor: zero tensor
        2: ("const", (0.5, 0.5, 0.0, 0.0), 1e-6),      # packed: neutral direction, no trace, no coherence
    },
    "f_tf_author": {                                    # producer: bypass = neutral on both outlets, not a passthrough
        1: ("const", (0.0, 0.5, 0.0, 1.0), 1e-6),      # raw tensor: zero tensor
        2: ("const", (0.5, 0.5, 0.0, 0.0), 1e-6),      # packed: neutral
    },
    "f_tf_strain": {                                    # producer: bypass = neutral on every outlet, not a passthrough
        1: ("const", (0.0, 0.5, 0.0, 1.0), 1e-6),      # raw tensor: zero tensor
        2: ("const", (0.5, 0.5, 0.0, 0.0), 1e-6),      # packed: neutral
        3: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6),      # spreading: none
        4: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6),      # spin: none
    },
    "f_tf_blend": {1: ("in_a1", 1), 2: ("packed", 1, 2e-5)},   # bypass = tensor A on both outlets; alpha 1 is the raw contract
    "f_tf_smooth": {1: IN1},                            # bypass = exact passthrough of the inlet tensor (ADR-4), not a freeze
    "f_tf_glyph": {1: ("in_a1", 2)},                    # bypass_gate = source passthrough of inlet 2; outlet alpha is the contractual A=1 (mix has no alpha arm)
    "f_tf_aniso_blur": {1: ("in", 2)},                  # bypass = passthrough of the module's in2 — rgb AND alpha (the bypass mix has an alpha arm; the harness neutral's alpha 0.502 passes through exactly)
    "f_tf_hatch": {1: ("const", (0.0, 0.0, 0.0, 1.0), 1e-6),
                   2: ("const", (0.0, 0.0, 0.0, 1.0), 1e-6)},   # out2 (streak field): bypass_gate mixes it to the same black in codebox_stage_e3.gen
                                                        # bypass = the module neutral (black, A=1 per family convention; spec: Outputs the module neutral)
    "f_singularities": {k: ("const", (0.0, 0.0, 0.0, 1.0), 1e-6) for k in (1, 2)},   # spec D7: bypass = the neutral (black, A = 1) on the two texture outlets (outlets 2 to 5 are floats and bangs since 2026-11-29: zeros, no bangs, from singularities_count.js; not capturable here); bypass_gate in the shade stage
    "f_vf_advect": {2: IN1, 3: ("vec", 2, 1e-5)},      # out3: the vecfield input (neutral 0.5 if unconnected)
    "f_masonry": {2: IN1},                              # out2 is the brick mask
    "f_engrave": {2: ("red", 1), 3: ("red", 1), 4: ("red", 1)},   # out1 is the picture (implicit); the mask and the two phase maps pass its red channel
    "f_stipple": {1: IN1, 2: IN1, 3: IN1},              # dual: the source when connected, black when not
    "f_grain": {1: IN1, 2: IN1, 3: IN1},                # dual: the source when connected, black when not
    "f_vf_lbm": {1: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6)},   # producer: bypass_gate = neutral vecfield (the solver keeps running)
    "f_nematic": {                                      # generator, no texture input: neutral per outlet (spec N17)
        1: ("const", (0.0, 0.5, 0.0, 1.0), 1e-6),       # raw tensor: the neutral (zero) tensor, NOT black (f_tensor_type.md rule 5)
        2: ("const", (0.5, 0.5, 0.0, 0.0), 1e-6),       # packed tensor: neutral
        3: ("const", (0.0, 0.0, 0.0, 1.0), 1e-6),       # schlieren: black, A = 1
    },
    "f_ks": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},  # generator: bypass_gate = black, A=1 (the solver keeps running)
    "f_gs": {                                   # generator: bypass_gate on enc and encg (the solver keeps running)
        1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # pattern: black, A = 1
        2: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6),       # gradient: the zero vector
    },
    "f_fn": {                            # generator: bypass_gate on enc and encv (the solver keeps running)
        1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # waves: black, A = 1
        2: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # recovery: black, A = 1
    },
    "f_pendulum_field": {                       # generator: bypass_gate on enc and encs (the solver keeps running)
        1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # picture: black, A = 1
        2: ("const", (0.5, 0.5, 0.5, 0.5), 1e-6),       # state: angles 0, speeds 0 (a modulation texture, A carries omega2)
    },
    "f_cgl": {                                  # generator: bypass_gate on enc and encv (the solver keeps running)
        1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # look: black, A = 1
        2: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6),       # vecfield A: the zero vector
    },
    "f_wc": {1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0)},  # generator: bypass_gate = black, A=1 (the solver keeps running)
    "f_vf_ch": {                                # producer: bypass_gate on enc, both outlets neutral (G5); the solver keeps running
        1: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6),       # phi grey: mid grey
        2: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6),       # blended velocity: neutral vecfield
    },
    "f_wave_field": {                                   # generator with an optional force inlet: neutral values
        1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # luma: black, A = 1
        2: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6),       # gradient vecfield: neutral
    },
    "f_separate": {2: IN1, 3: IN1, 4: IN1},             # the (zapped) source on all four outlets (spec FR-012, P10)
    # T038: the bench leaves every control at 37% of its range (modulebench.param_plan), so Plate = Single and Out = Color
    # when bypass is clicked: the plate outlets R and G are off (black, alpha 0), outlet 4 carries the source
    "f_halftone": {2: ("const", (0.0, 0.0, 0.0, 0.0), 0.0), 3: ("const", (0.0, 0.0, 0.0, 0.0), 0.0), 4: IN1},
    "f_vf_erode": {1: IN1, 2: IN1},                          # bypass_gate in enc: the zapped source on both outlets (spec FR-113)
    "f_vf_stamp": {2: ("vec", 2, 1e-6)},                # G5: out1 is in1 (implicit), out2 the field on inlet 2
    "f_quasi": {                                        # dual generator: bypass_gate = neutral values on every outlet
        1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # look: black, A = 1
        2: ("const", (0.5, 0.5, 0.5, 1.0), 1e-6),       # gradient vecfield: neutral
        3: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # potential: black, A = 1
    },
    "f_chladni": {                                      # generator, no texture input: neutral values
        1: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # luma: black
        2: ("const", (0.5, 0.5, 0.5, 1.0), 0.0),        # vecfield: zero vector
        3: ("const", (0.0, 0.0, 0.0, 1.0), 0.0),        # magnitude: black
    },
}


def bypass_expected(spec, inputs):
    """(expected array or color, tolerance) for one BYPASS_EXPECT entry; inputs maps inlet -> array."""
    kind = spec[0]
    if kind == "in":
        return inputs[spec[1]], 0.0
    if kind == "in_a1":
        # passthrough of inlet N with the outlet contract's alpha 1 forced:
        # modules whose bypass mixes rgb only (A=1 outlets per f_tensor_type.md).
        a = inputs[spec[1]].copy()
        a[..., 3] = np.float32(1.0)
        return a, 0.0
    if kind == "vec":
        a = inputs[spec[1]].copy()
        a[..., 2] = np.float32(0.5)
        a[..., 3] = np.float32(1.0)
        return a, spec[2]
    if kind == "packed":
        a = inputs[spec[1]]
        t, p, q = a[..., 0] + a[..., 2], a[..., 0] - a[..., 2], (a[..., 1] - np.float32(0.5)) * 4
        gap = np.sqrt(p * p + q * q)
        out = np.zeros_like(a)
        aims, safe = (t >= 1e-6) & (gap >= 1e-6), np.maximum(gap, 1e-6)
        out[..., 0], out[..., 1] = 0.5 + 0.5 * aims * p / safe, 0.5 + 0.5 * aims * q / safe
        out[..., 2], out[..., 3] = np.clip(t, 0, 1), np.clip(gap / np.maximum(t, 1e-6), 0, 1) * (t >= 1e-6)
        return out, spec[2]
    if kind == "red":
        # the red channel of inlet N on all three color channels, alpha 1 (f_engrave's out2 to out4 under bypass)
        a = np.repeat(inputs[spec[1]][..., :1], 4, axis=-1).copy()
        a[..., 3] = np.float32(1.0)
        return a, 0.0
    if kind == "const":
        return np.array(spec[1], np.float32), spec[2]
    raise ValueError(f"unknown bypass expectation {spec!r}")


def bypass_issues(name, info, n, bypassed):
    """The bypass findings for one module, as module_issues() tuples.  `bypassed` maps
    outlet number -> captured frame; info carries archetype, n_in and the first input.
    Pure (no Max), so tests/contracts/test_bench_expect.py can exercise it with synthetic frames."""
    issues = []
    expect = dict(BYPASS_EXPECT.get(name, {}))
    implicit = set()
    if info["archetype"] == "processor" and name not in NEUTRAL_BYPASS_BY_DESIGN and 1 not in expect:
        expect[1] = IN1                     # a processor's out1 is its input under bypass, always
        implicit.add(1)                     # (and is skipped silently when no frame was captured)
    ins = {1: info["input"]}
    for k in range(2, info["n_in"] + 1):
        ins[k] = mb.neutral(n)              # what run_module feeds every inlet after the first
    for k, spec in sorted(expect.items()):
        got = bypassed.get(k)
        if got is None and k > 4:           # modulebench.make_wrapper catches four outlets; a fifth is the module's own bench's to check
            print(f"      note  bypass_out{k} is past the bench's four slots, not checked here")
            continue
        if got is None:
            if k not in implicit:
                issues.append((f"bypass_out{k}", "", "no bypassed frame captured"))
            continue
        want, tol = bypass_expected(spec, ins)
        if spec[0] != "const" and want.shape != got.shape:
            issues.append((f"bypass_out{k}", "", f"bypassed frame is {got.shape}, expected {want.shape}"))
            continue
        d = float(np.abs(got - want).max())
        if d > tol:
            mean = lambda a: np.round(np.asarray(a, np.float64).reshape(-1, 4).mean(axis=0), 4).tolist()
            issues.append((f"bypass_out{k}", "",
                           f"max |out{k} - expected {spec[0]}{spec[1]}| = {d:.4g} under bypass (tol {tol:g}); "
                           f"mean out {mean(got)}, mean expected {mean(np.broadcast_to(want, got.shape))}"))
    return issues

# Multi-stage modules whose specs deliberately gate bypass at the final stage
# only (feedback loops stay warm / intermediate stages need no gating):
# f_vf_advect (plan.md: feedback keeps running through bypass),
# f_vf_seeds (ADR 8: bypass applied only at the composite stage),
# f_vf_lk (per-stage bypass Params, see codebox_stage_e.gen header).
# Any change is a GPU-cost decision, not a bug.
PARTIAL_BYPASS_BY_DESIGN = {"f_vf_advect", "f_vf_seeds", "f_vf_lk",
                            "f_tf_tensormap",   # bypass_gate on stage_c only; stages A/B keep running (spec: Parameters)
                            "f_tf_hatch",       # bypass_gate on stage e3 only; E1/E2 keep decoding (spec: Parameters)
                            "f_particles",    # bypass_gate on the composite stage only; the state loop and the scatter keep running (spec FR-008)
                            "f_singularities",        # bypass_gate on the shade stage only; detect and hdist keep running (spec D7, definition.py)
                            "f_tf_aniso_blur",  # single codebox; bypass_gate inside the pass (spec: bypass = passthrough of inlet 1)
                            "f_vf_fluid",     # fluid: Param gate on enc, not native @bypass (plan ADR-8)
                            "f_vf_ch",  # same: Param gate on enc, the solver keeps running (spec FR-011)
                            "f_wave_field",   # bypass_gate on enc only; the solver keeps running underneath (spec FR-013)
                            "f_vf_stamp"}     # single codebox; bypass_gate inside the pass (spec G5)

# Processors whose bypass is DOCUMENTED to output a neutral field, not to pass the input through,
# so the strict `out1 == in1 under bypass` check does not apply. (f_vf_lk left this set
# 2026-11-06: Matt's rule is that it passes inlet 0 through on out1.)
NEUTRAL_BYPASS_BY_DESIGN = {"f_tf_tensormap", "f_tf_axisflow", "f_vf_ch",
                            "f_vf_flow", "f_vf_fieldmap", "f_vf_potential", "f_vf_repulse",
                            "f_wave_field"}   # a generator: the force inlet is optional, bypass = black / neutral vecfield

# Modules whose output follows the render CONTEXT size, not the input texture's: feed them an input of
# that size so the passthrough check is like for like.  f_vf_fluid follows the same 640 context (a 512 here
# failed its bypass frame as (640, 640, 4) in the live runs of 2026-11-15; fluid's module bench is 4/4 at 640).  The
# render_dim modules follow the `dim W H` that the bench's real vs_render broadcasts, 640 x 640 as seen
# 2026-10-31 (their bypass frame was (640, 640, 4) against the 64 x 64 input); inlets 2+ use the same n.
# Only the modules with a passthrough bypass expectation need it: the const-expectation ones skip the
# shape check.
RENDER_DIM_SIZE = 640
# Modules whose first N outlets are textures and the rest messages (floats, bangs): the bench can only capture textures.
TEXTURE_OUTLETS = {"f_singularities": 2, "f_stylus": 1,   # f_stylus: outlets 1 and 2 are audio
                   "f_attractor": 1,                        # outlets 1 and 2 are audio
                   "f_firefly": 1}                          # outlets 1 to 10 are bangs and ints

INPUT_SIZE = {"f_vf_fluid": RENDER_DIM_SIZE,
              "f_sirds": RENDER_DIM_SIZE,   # 2026-12-25: every stage follows render_dim, so its bypass frame is render sized
              "f_faraday": RENDER_DIM_SIZE,
              "f_stylus": RENDER_DIM_SIZE,   # the show pass follows render_dim
              "f_soap": RENDER_DIM_SIZE,
              "f_rt": RENDER_DIM_SIZE,   # the enc stage follows render_dim
              "f_substitution": RENDER_DIM_SIZE,
              "f_rulerow": RENDER_DIM_SIZE,
              "f_slip": RENDER_DIM_SIZE,
              "f_meander": RENDER_DIM_SIZE,
              "f_tf_tracer": RENDER_DIM_SIZE,
              "f_rain": RENDER_DIM_SIZE,
              "f_ca": RENDER_DIM_SIZE,
              "f_sandpile": RENDER_DIM_SIZE,
              "f_rivalry": RENDER_DIM_SIZE,
              "f_bitfield": RENDER_DIM_SIZE,   # the pix follows render_dim
              "f_timemap": RENDER_DIM_SIZE,
              "f_blend": RENDER_DIM_SIZE,   # 2026-12-10: the pix follows render_dim, so its bypass frame is (640, 640, 4)
              "f_convolve": RENDER_DIM_SIZE,   # 2026-12-09: the out stage follows render_dim, so its bypass frame is (640, 640, 4)
              "f_phasemag": RENDER_DIM_SIZE,   # 2026-12-10: the out stage follows render_dim, so its bypass frame is (640, 640, 4)
              "f_particles": RENDER_DIM_SIZE,   # 2026-11-29: the composite follows render_dim, so its bypass frame is (640, 640, 4)
              "f_grain": RENDER_DIM_SIZE, "f_tf_aniso_blur": RENDER_DIM_SIZE,
              "f_tf_glyph": RENDER_DIM_SIZE, "f_vf_vorticity": RENDER_DIM_SIZE,
              # 2026-11-01: f_stipple took render_dim (T045); live run 08:48 failed its three passthrough outlets
              # with (640, 640, 4) against the 64 x 64 input, the same shape as the four above.
              "f_stipple": RENDER_DIM_SIZE,
              # 2026-11-25: f_vf_resonate follows the render size (NF-004); live run 10:59 failed both bypass frames,
              # (640, 640, 4) against the 64 x 64 input.
              "f_vf_resonate": RENDER_DIM_SIZE,
              # 2026-11-25: f_dynamics follows the render size (render_dim) and passes the source through on all three outlets.
              "f_dynamics": RENDER_DIM_SIZE,
              "f_crossover": RENDER_DIM_SIZE,
              "f_blur": RENDER_DIM_SIZE,     # the stages follow the render size (f_blur.js), so its bypass frame is (640, 640, 4)
              # 2026-11-01: f_weave took render_dim (T057); live run 09:53 failed its bypass frame, (640, 640, 4)
              # against the 64 x 64 input, the same shape as f_stipple.
              "f_weave": RENDER_DIM_SIZE,
              "f_engrave": RENDER_DIM_SIZE,     # 2026-12-09: follows render_dim, so its bypass frames are render sized
              "f_vf_stamp": RENDER_DIM_SIZE,
              # 2026-11-08: f_separate follows render_dim (size_stages) and passes the source through on all four outlets.
              "f_separate": RENDER_DIM_SIZE,
              # 2026-11-09: f_vf_erode follows render_dim (size_stages) and passes the source through.
              "f_vf_erode": RENDER_DIM_SIZE,
              # 2026-11-13: f_halftone follows render_dim and passes inlet 0 through when bypassed (not yet run).
              "f_halftone": RENDER_DIM_SIZE,
              # 2026-11-07: f_poincare follows render_dim and passes inlet 0 through when bypassed.
              "f_poincare": RENDER_DIM_SIZE,
              # 2026-11-06: f_vf_seeds follows render_dim and now passes inlet 0 through on out1.
              "f_vf_seeds": RENDER_DIM_SIZE,
              # 2026-12-18: f_splitscreen follows render_dim and passes inlet 0 (A) through on out1.
              "f_splitscreen": RENDER_DIM_SIZE,
              # 2026-12-24: f_tf_blend follows render_dim and passes inlet 0 (A) through.
              "f_tf_blend": RENDER_DIM_SIZE}

# Modules whose primary inlet takes a VECFIELD (B = 0.5, A = 1): a random-RGBA input is not one,
# and f_vf_fluid (correctly) refuses a texture whose B is not ~0.5 as a force. Char-representable
# k/255 values, B = 128/255, so a passthrough stays exact.
VECFIELD_INPUT = {"f_vf_fluid"}


def vecfield_input(n):
    x = mb.test_input(n)
    x[..., 2] = np.float32(128) / np.float32(255)
    return x

# vs_render's frame clock here (60 elsewhere): the job is a frame-counted timeline, so this only shortens the waits.
BENCH_FPS = 120

_seen = set()
# Informational only: whether the optional `bypass <0|1>` control *message*
# reaches the pix. The toggle path (jsui -> attrui -> pix) is the supported
# bypass and is what bypass_out1 above tests; only the oldest modules also
# route the message.
_bypass_msg = {"works": [], "no": []}


def module_issues(name):
    n = INPUT_SIZE.get(name, 64)
    r, plan, info = mb.run_module(name, n=n, first_input=vecfield_input(n) if name in VECFIELD_INPUT else None,
                                fps=BENCH_FPS)
    issues = []
    if r["status"] == "stalled":
        issues.append(("stalled", "", str(r["errors"][-1:])))
        return issues, r, info
    base = (r.get("outputs") or {}).get("base", [])
    for k in range(1, min(info["n_out"], 4, TEXTURE_OUTLETS.get(name, 4)) + 1):
        if k not in base:
            issues.append(("outlet", str(k), "no frame"))
    for e in r["errors"]:
        issues.append(("error", re.sub(r"index \d+", "index N", e), ""))
    for p in plan:
        for a in p["attrs"]:
            vals = (r.get("params_readback") or {}).get(a) or {}
            if not vals:
                issues.append(("param", p["name"], f"no attribute '{a}' on target pix"))
            elif p["value_comparable"]:
                for pix, v in vals.items():
                    if v is None or abs(float(v) - p["value"]) > 1e-4 * max(1.0, abs(p["value"])):
                        issues.append(("param", p["name"], f"{pix}.{a} = {v}, sent {p['value']:.6g}"))
    issues += bypass_issues(name, info, n, (r.get("arrays") or {}).get("bypassed", {}))
    bm = r.get("bypass_msg_readback") or {}
    (_bypass_msg["works"] if bm and all(v == 1 for v in bm.values()) else _bypass_msg["no"]).append(name)
    return issues, r, info


# What each module printed on its last run here, read by build/preflight.py (check `console`).  `errors` is what
# reached Max's [error] object; `lines` is every warning and error in Max.log since the job's marker (maxlog.py),
# stored unfiltered so a change to console_known.json applies without a re-run.
CONSOLE_RECORD = Path(__file__).resolve().parents[1] / "records" / "console.json"


def console_lines(job_id, since):
    """({(level, text): count}, marker found) from Max.log for one job; (None, False) if there is no log."""
    time.sleep(0.3)                                    # in case the log trails the job's reply
    lines = maxlog.read(since)
    if lines is None:
        return None, False
    lines, marked = maxlog.after_marker(lines, f"f_bench load {job_id}")
    return maxlog.problems(lines), marked


def record_console(path, errors, lines):
    record = json.loads(CONSOLE_RECORD.read_text()) if CONSOLE_RECORD.exists() else {}
    record[path.stem] = {"patcher_sha": hashlib.sha1(path.read_bytes()).hexdigest(),
                         "date": datetime.date.today().isoformat(), "errors": [maxlog.clean(str(e)) for e in errors]}
    if lines is not None:
        record[path.stem]["lines"] = [{"level": lv, "text": t, "count": n} for (lv, t), n in lines.items()]
    CONSOLE_RECORD.write_text(json.dumps(record, indent=1, sort_keys=True) + "\n")


def test_live_module_contracts():
    unexpected, n, unmarked = [], 0, 0
    known_lines = maxlog.load_known()
    for path in shipped_modules():
        name = path.stem
        if name in NOT_APPLICABLE or name.endswith("_version"):
            continue
        if ONLY and name not in ONLY:
            continue
        n += 1
        since = time.time()
        issues, r, info = module_issues(name)
        lines, marked = console_lines(r.get("id"), since)
        unmarked += not marked
        record_console(path, r.get("errors", []), lines)
        by = r.get("bypass_jsui_readback") or {}
        idle = [k for k, v in by.items() if v != 1]
        line = f"    {name:22s} outs={(r.get('outputs') or {}).get('base')} pix={len(r.get('pix') or [])}"
        if idle:
            line += f" bypass-leaves-active={len(idle)}"
            if name in PARTIAL_BYPASS_BY_DESIGN:
                line += " (by design)"
        print(line)
        for (level, text), count in (lines or {}).items():
            if not maxlog.known_entry(known_lines, level, text, name):
                print(f"      note  console {level} x{count}: {text}")
        for kind, detail, why in issues:
            key = (name, kind, detail)
            if key in KNOWN:
                _seen.add(key)
                print(f"      XFAIL {kind} {detail} {why} -- {KNOWN[key]}")
            else:
                unexpected.append(f"{name}: {kind} {detail} {why}")
                print(f"      BAD   {kind} {detail} {why}")
    if unmarked:
        print(f"    note  console marker not found in Max.log for {unmarked} of {n} modules: their lines are by time only")
    print(f"    ({n} modules{', limited by BENCH_MODULES' if ONLY else ''})")
    print(f"    documented `bypass 1` control message works in {len(_bypass_msg['works'])}, "
          f"not in {len(_bypass_msg['no'])}: {_bypass_msg['no']}")
    check("unexpected live contract issues", len(unexpected), 0)


def test_known_live_issues_still_present():
    # With BENCH_MODULES set, known issues of modules that were not run cannot show
    # up, and must not be reported as fixed.
    gone = sorted(k for k in set(KNOWN) - _seen if not ONLY or k[0] in ONLY)
    for key in gone:
        print(f"    XPASS {key} -- remove from KNOWN")
    check("known issues that now pass (remove them)", len(gone), 0)


if __name__ == "__main__":
    # Each module reopens the bench itself (modulebench.run_module, fresh=True),
    # so don't require it to be open: open it, which also fails fast if Max isn't up.
    bc.reopen(ports=bc.MODULE_PORTS, patch="bench_module.maxpat")
    sys.exit(run(globals()))
