# Tasks: f_weave

**Spec**: `.specify/stable/f_weave/spec.md`
**Plan**: `.specify/stable/f_weave/plan.md`
**Build order**: Sequential. Complete each phase before next.
**Commits**: Per phase checkpoint, or per logical milestone within a phase.

---

## Expected File Layout

```
~/Vsynth/patterns/
  f_weave_scratch.maxpat        — scratch patch (not version controlled)

/Users/matt/Github/f_/
  .specify/f_weave/
    spec.md                     ✅ done
    plan.md                     ✅ done
    tasks.md                    ✅ this file
  src/f_weave/
    definition.py               — Phase 3 (shipped; lives in src/, per build/spec.md)
  package/patchers/
    f_weave.maxpat              — Phase 3
  javascript/
    f_addmod.js                 — Phase 4 (add SIZES entry)
  src/f_modules/
    menu.py                     — Phase 4 (add category entry; build_cleanup T020/T021 superseded the old build_modules.py)
  package/patchers/
    f_modules.maxpat            — Phase 4 (regenerated)
```

---

## Phase 1: Codebox in scratch patch — ✅ COMPLETE

All tasks verified empirically. Architecture changed significantly from original plan —
see spec.md for rationale.

### Key findings from Phase 1:

- **No euclidean_hit function** — Euclidean rhythm requires metered slots (grid
  structure). Replaced with continuous fract-based mark distance field.
- **No band_idx as grid identity** — line_idx used only as hash seed for per-line
  phase offset. Not a grid lane.
- **No curl param** — per-pixel orientation rotation aliases at any meaningful density.
  Vecfield inlet provides smooth orientation variation correctly.
- **No continuity, swing** — both require slot/band identity. Deferred to v2.
- **`marklen` not `softness`** — renamed to reflect actual function (mark length
  along line). Note: `length` is a reserved word in GenExpr — use `marklen`.
- **`regularity` must be clamped [0,1]** — unbounded values corrupt the hash.
- **Droste compatibility confirmed** — distance field marks survive singularity
  cleanly. Reference implementation for correct approach vs f_masonry.

### Confirmed working codebox (paste into gen subpatcher):

```
Param density(0.5);
Param angle(0.0);
Param weight(0.1);
Param marklen(0.3);
Param regularity(0.5);
Param phase(0.0);
Param bypass(0.0);

cs = cos(angle * pi);
sn = sin(angle * pi);
across = norm.x * cs + norm.y * sn;
along  = norm.x * (-sn) + norm.y * cs;

density_scale = pow(2.0, density * 5.0 - 1.0);

dist_to_line = abs(fract(across * density_scale) - 0.5);

line_idx = floor(across * density_scale);
line_hash = fract(sin(line_idx * 127.1) * 43758.5453) * (1.0 - clamp(regularity, 0.0, 1.0));
pos = along * density_scale + phase + line_hash;
dist_to_mark = abs(fract(pos) - 0.5);

mark = smoothstep(weight, 0.0, dist_to_line) * smoothstep(marklen, 0.0, dist_to_mark);

out1 = mix(vec(mark, mark, mark, 1.0), vec(0.5, 0.5, 0.5, 1.0), bypass);
```

### Completed tasks:
- [x] T001 Scratch patch scaffolded
- [x] T002–T006 Euclidean rhythm core — superseded; continuous fract approach used instead
- [x] T007–T011 Orientation field and rotation — working cleanly
- [x] T012–T014 Band structure — redesigned as continuous distance field
- [x] T015–T018 Mark rendering — confirmed working
- [x] T019 Denim character verified (low weight, high marklen, regularity=0.5)
- [x] T020 Scattered character verified (low regularity)
- [x] T021 Continuous woven surface verified (high weight + marklen)
- [x] T022 Phase animation smooth and continuous
- [x] T023 Droste compatibility confirmed ✅

---

## Phase 2: Vecfield inlet in scratch patch

**Purpose**: Verify additive vecfield orientation contribution.

- [ ] T024 Add `in2` reference to codebox; add `in 2` gen object in gen subpatcher;
      wire to codebox in2
- [ ] T025 Add `vs_inState` bpatcher on pix inlet 1 in scratch patch; wire mode
      outlet to `prepend param src_vecfield` → pix inlet 0
- [ ] T026 Add `Param src_vecfield(0.0)` to codebox (system-driven, not user-facing)
- [ ] T027 Refactor orientation to use theta variable:
      `theta = angle * pi;`
      `cs = cos(theta); sn = sin(theta);`
- [ ] T028 Implement vecfield angle decode (inline — no stored vec component access):
      `vf_angle = atan2(sample(in2, norm).y - 0.5, sample(in2, norm).x - 0.5);`
- [ ] T029 Add gated vecfield contribution:
      `theta = angle * pi + vf_angle * src_vecfield * SCALE;`
      where SCALE is TBD from empirical testing
- [ ] T030 Connect f_vf_vortex to pix inlet 1; sweep SCALE value — field should
      deflect lines expressively without overwhelming angle param; document chosen value
- [ ] T031 Verify: vecfield connected → lines deflect along field direction
- [ ] T032 Verify: vecfield disconnected → orientation param-only, no residual
      from vs_black output

**Checkpoint**: Vecfield inlet working, scale factor documented.

---

## Phase 3: definition.py + built patcher

**Purpose**: Promote confirmed codebox to built patcher via build system.

- [ ] T033 Read `build/spec.md` for definition.py schema
- [ ] T034 Write `.specify/f_weave/definition.py`:
      - Confirmed codebox (Phase 1 + Phase 2 vecfield addition)
      - Params: density, angle, weight, marklen, regularity, phase, bypass, src_vecfield
      - Archetype: generator
      - Two inlets: char in0, float32 in1
      - `src_vecfield` system-driven: omit from route, UI objects, parameters block
- [ ] T035 Run build:
      `build/py.sh build/build_patcher.py src/f_weave/definition.py`
- [ ] T036 Validate JSON:
      `python3 -c "import json; json.load(open('patchers/f_weave.maxpat'))"`
- [ ] T037 Open in Max; verify patch loads without errors
- [ ] T038 Verify all params respond: density, angle, weight, marklen, regularity, phase
- [ ] T039 Verify bypass toggles correctly (output → mid-gray)
- [ ] T040 Verify UI layout in presentation mode
- [ ] T041 Commit: `feat: add f_weave generator (codebox + patcher)`

**Checkpoint**: Patcher opens, all params work, UI correct, committed.

---

## Phase 4: Integration + registration

**Purpose**: Register in f_modules, integration-test, finalize.

- [ ] T042 Measure `presentation_rect` of f_weave background panel (w, h)
- [x] T043 (already done) `package/javascript/f_addmod.js` SIZES dict already contains `"weave": [220, 219]`, generated by `build/generate_menu.py`
- [x] T044 (superseded by build_cleanup T020/T021) Add to `src/f_modules/menu.py`: Weave is already registered in the Discrete category
- [ ] T045 Regenerate f_modules:
      `build/py.sh build/generate_menu.py`
- [ ] T046 Validate f_modules JSON
- [ ] T047 Open f_modules in Max; confirm Weave in Generators menu
- [ ] T048 Spawn f_weave from menu; confirm size correct and patch loads
- [ ] T049 Integration test: f_weave → f_droste (distance field criterion)
- [ ] T050 Integration test: f_vf_vortex → f_weave in1 (vecfield deflection)
- [ ] T051 Integration test: f_weave → f_vf_fieldmap → f_caustic
- [ ] T052 Update `README.md` — add f_weave under Generators
- [ ] T053 Update `ideas/f_weave.md` — mark status as Built
- [ ] T054 Commit: `feat: register f_weave in f_modules menu`

**Checkpoint**: f_weave spawns from menu, integration tests pass, committed.

---

## Notes

- `marklen` not `length` — `length` is a reserved word in GenExpr
- `src_vecfield`: system-driven param, omit from route/UI/parameters block
- `regularity` clamped [0,1] in codebox — do not expose unbounded
- vecfield scale factor from T030: document in definition.py codebox comments
- Phase 2 vecfield decode: use inline sample() — no stored vec component access
  (GenExpr silent failure: `v = sample(...); v.x` → 0)

---

## Maintenance (2026-10-12 audit)

- [x] T055 (closed 2026-12-25, see the end of this file): Close out / correct this task file: it was abandoned
  mid-build — shipped phases sit unchecked (10 checked / 31 open,
  including "write definition.py" and "commit" long since done) and
  T034's "Archetype: generator" line contradicts the shipped
  definition.py ("processor"). One honest pass to mark reality.
- [x] T056 (done 2026-12-24: the doc's `f_weave` entries were checked against the definition and corrected, per its own header): Update docs/f-reference/discrete_item_conventions.md's
  f_weave section — it self-declares stale (softness/shape description
  predates the 2026-07-05 shipped param list). While there: the
  orientation-blend live A/B (ideas/f_weave_orientation_blend.md Fix
  A vs B — atan2 blocker closed 2026-10-12) was resolved 2026-10-13 by
  shipping both dials (`field_amount`/`fix_blend`), leaving no open item; keep it tracked in
  the ideas file until you want it on this queue.

---

## 2026-11-01 (Matt, live)

- [x] T057: Unconnected `f_weave` draws straight lines at `angle` (gated `r draw` trigger, `src_field` gates the field term, `@adapt 0 @dim 256 256` plus `render_dim` size stage). `tests/modules/weave/test_weave_static.py`. Commit 19792a6.
- [x] T058: Pack more marks: `density` exponent `5d-1+4*max(d-0.5,0)` (64 cells at 1.0, unchanged up to 0.5); `weight` and `marklen` range 0-1. Commit 369ac03.
- [x] T059: `softness` 0 = crisp, 1 = old softness 1 (feather `[w*max(1-s,0), w*(1+s)]`, min band 0.01), both axes. Commit 8890972.
- [x] T060: Inlets reordered scalars first and an along inlet added: 0 across (`in1`), 1 along (`in2`), 2 vecfield (`in3`); `processor` + `driving_inlet`. Flags `src_potential`/`src_along`/`src_field`.
- [x] T061: Live contract bench for weave: 09:53 failed on the bypass frame size (640x640 vs 64x64); `f_weave` added to `INPUT_SIZE`; rerun green 2/2 (`tests/logs/20261101-095527-bench.log`).
- [x] T062: Crisp `softness` look confirmed live (Matt, 2026-11-01 09:58).

## 2026-11-01 (Matt, evening)

- [x] T063: Vecfield inlet retired (`G-weave-scope` Q1, option C): inlet 2, `field_amount`, `fix_blend`, `src_field` and both orientation mechanisms removed; orientation is `angle` only. `definition.py`, `test_weave_static.py` (7/7), patcher rebuilt, `drift -v f_weave` ok. Commit 0834559. Docs, help, README, `f_Launch` and ideas updated after.
- [x] T064 (done 2026-11-01, shipped): Bring the five irregularity variants (`variant` 0-4, `irreg`, `nscale`; tried on the scratch copy `scratch/experiments/f_weave_character/`, Matt wants all of them) into the shipped `f_weave`. Matt also wants `variant` as a menu, `mmode` as a Unipolar/Bipolar toggle, and `regularity` renamed `offset` and inverted (`offset = 1 - regularity`, default 0.5 unchanged), all done on the scratch copy 2026-11-01 along with a compact panel (numbox depth under each dial, as in `f_grain`; Variant menu and Tex uni/bi toggle in the title bar). Matt also removed `shape` on the scratch copy (2026-11-01): its default 0 was the flat-top mark, so only the raised-cosine option is lost; whether the shipped module drops it too is part of T064. Not scheduled; open: a head-to-head of variant 2 vs 3, the `f_droste` check, the long-mark seam check, and dial layout (15 dials fit three rows in the scratch copy).
- [x] T065 (done 2026-11-01, shipped): Named-texture modulation of `weight` / `irreg` / `marklen` on inlet 0 in the shipped module, through the new `mod_inlets` `tag` builder key (`build/spec.md`, `tests/build/test_build_tag_key.py`).
- [x] T066 (closed 2026-11-01 21:00-21:17): after the promotion, Matt reported: live look at the shipped `f_weave` passes; the variant checks pass (Smooth vs Hashed, `f_droste`, long-mark seams; no detail recorded). Live contract bench green: `BENCH_MODULES` was ignored by `tests/bench.sh` (it unsets it for named files), so the run covered all 49 modules, 2/2 passed, 0 unexpected issues, `f_weave outs=[1] pix=1` with no issue lines (`tests/logs/20261101-210309-bench.log`, Max 9.2.0, git 968b7c2 dirty from Matt's demo patches). `marklen_tex` works on the shipped module (Matt, 21:17). T5 closed as a rule: one tag per named `<param>_tex`, no designed cap; the large exercise is `f_masonry`.

## 2026-12-25: moved to stable/ (Matt's go)

Matt: move a module now if all it waits on is a helpfile check. `build/py.sh build/preflight.py f_weave` 2026-12-25: 0 RED. T055: T024 to T054 are left unticked as history. The shipped module replaced that plan (vecfield inlet retired, T063); its live look and contract bench passed 2026-11-01 (T066). The name stays an open question in `G-weave-scope`, which holds nothing. Owed: Matt's look at the helpfile.
