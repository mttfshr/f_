# f_ — Project Constitution

_Last updated: 2026-12-24 (cut to identity, verification tiers and constraints; the old package layout, module table, lifecycle and handoff rules came out, and git has them)_

What the project is, how its work is verified, and the constraints every module meets. Other rules live in one place each:

| For | Read |
|---|---|
| Session rules, records, claims, commits | `CLAUDE.md` |
| Which modules exist, and their state | `README.md`, Patches |
| Folders and what is in them | `README.md`, Repo Structure |
| A module's life from idea to finished | `docs/guides/development-flow.md`, `docs/guides/documentation-trail.md` |
| Patcher conventions (routing, bypass, panels, naming controls) | the `vsynth-bpatcher` skill |
| Definition keys and the builder | `build/spec.md` |

## Identity

**f_** is an open-ended collection of bpatchers for [Vsynth](https://www.kevinkripper.com/vsynth) in Max. It is developed alongside live performance work and grows as new needs emerge. The repository is also a collaboration artifact: its structure is designed to support working with Claude across many sessions.

It is:

- a **Max package** that follows Cycling '74's package conventions
- a set of **Vsynth-compatible bpatchers**, each self-contained and independently usable, with defined inlets, outlets and parameters
- **open-ended** in scope: no fixed feature set or roadmap
- meant to be **understood and modified** by anyone who knows Max and Vsynth

It is not:

- standalone: it needs Max 9 and Vsynth
- a framework or abstraction layer over Vsynth
- optimized for generality: modules solve specific problems
- finished software

## Codebox first

Image processing is GenExpr in `jit.gl.pix` codeboxes, and patchers are thin wrappers built from `definition.py`, which is the source of truth. Audio modules (`f_a_`) do the same with `gen~` codeboxes or a `pfft~` inner patcher.

Four kinds of work may leave the codebox, because a per-pixel codebox cannot do them. In each, everything around the exception (composite, look, masks, maps, bypass) stays in pix codeboxes.

1. **A many-to-one write (scatter)** may draw a `jit.gl.mesh` with a `.jxs` shader into a `jit.gl.node`, as Vsynth's own `vs_xyz_disp` does. First use: `f_caustic`'s sheets mode, 2026-10-07; `f_particles` draws the same way.
2. **A read a `jit.gl.pix` codebox could not be made to do**, such as a per-pixel read from a 3D texture, may be a `.jxs` shader on `jit.gl.slab`, with a script managing the texture. Added 2026-12-06 (Matt). First use: `f_timemap`.
3. **Contact between bodies** may use the `jit.phys.*` objects, with a script for the setup and the field lookup and `jit.gl.multiple` to draw the bodies into a `jit.gl.node`. Added 2026-12-21 (Matt). First use: `f_jam`.
4. **A line or network kept as a list**, where each step depends on the last one, may be computed in a script and drawn as a `jit.gl.mesh` into a `jit.gl.node`. Added 2026-12-22 (Matt), for `f_meander` (`.specify/stable/f_meander/`, not built yet). Widened the same day (Matt, `f_rain` D7) to drops kept as a list that land, join and run. First use: `f_rain`.

## Name prefixes

| Prefix | Modules that | Format |
|---|---|---|
| `f_vf_` | make a vecfield or are built around one | `docs/f-reference/f_vecfield_type.md` |
| `f_tf_` | make, transform or draw from a structure tensor | `docs/f-reference/f_tensor_type.md` |
| `f_a_` | process audio | `docs/f-reference/module-inventory.md` |
| `f_util_` | are utilities | |

The prefix is a hint, not a complete list: modules without it (`f_caustic`, `f_lens`, `f_quasi`) also take or put out vecfields.

A tensor outlet is not a vecfield. `f_tf_axisflow` is the only sanctioned route from the tensor family into anything that reads a vecfield's sign.

## Verification Tiers

*Adopted 2026-09-22, after the Max test bench (`.specify/test_bench/`)
proved out on the FFT work.* Judging a patch by eye tests two things at once — is
the math right, and does Max/the GPU run it — so failures can't be
attributed. Verification is split into tiers, cheapest and most attributable
first:

1. **Math — NumPy mirror** (`tests/**/test_*.py`, `tests/run.sh`). A pass-for-
   pass float32 mirror of the codebox, checked against *independent* ground
   truth (analytic results, NumPy reference functions). For nontrivial math:
   transforms, solvers, geometry, anything with a known reference. No Max.
2. **Execution — test bench** (`tests/**/bench_*.py`, `tests/bench.sh`). The
   module's real codebox file from `src/` runs on the GPU in a live Max and is
   diffed numerically against tier 1 or against invariants (identity at
   bypass, round trips, symmetries, ranges). Also catches compile errors, and
   measures cost when cost is a question. Template:
   `tests/templates/bench_module_template.py`.
3. **Judgment — the real module.** Expressive tuning, parameter ranges,
   visual character, Vsynth integration, UI — what numbers can't judge. Once
   tiers 1–2 pass, the module is built directly from its `definition.py`
   (`build/build_patcher.py`) and judged live on the shipped bpatcher; what
   tuning changes goes back into the codebox file and `definition.py`, and
   tiers 1–2 are re-run. A scratch patch (`~/Vsynth/patterns/`) is the
   exception, for investigating something that is not a module yet (an
   unfamiliar Max object, a Vsynth integration question, a comparison of
   existing modules), not a stage every module passes through.

**Rule of thumb:** if "correct" can be stated as numbers or invariants,
verify it in tiers 1–2 before the module is built or judged live; if success is "it looks
right", tier 3 is the test. Skip tiers 1–2 for trivial codeboxes, purely
aesthetic changes and UI work — but say so.

**Amended 2026-10-26 (Matt).** Tier 3 used to be a scratch patch built before the
module. In practice (`f_wave_field`, `f_wc`) the flow was NumPy mirror, bench of
the real codebox, module built from `definition.py`, then tuning live on the
module, and a scratch-patch stage added only a detour (`f_quasi` T007). Trigger:
implementation discovery; no ADR. Impact: wording only; older `tasks.md` files
describe their own history and are left as written.

**Which tiers apply is a decision gate** — the first task of Phase 0 in a
module's `tasks.md`, recorded with a reason for any tier skipped.

**Modules that predate this convention (decided 2026-10-19).** Tier 1 is
required when the codebox has a closed-form check or invariant a NumPy
mirror can test against and the mirror costs no more than moderate effort.
Otherwise the module records a tier-1 skip, with its reason, in its
`tasks.md`; triviality, judgment-only output, and "a mirror would only
restate the codebox" are valid reasons. Mirrors for existing modules are
queued by value, not required before other work. A module may be mirrored
by choice when the mirror is cheap (`f_vf_streak` was, 2026-10-19).

**Debugging:** when the question is "math or plumbing?", bench the codebox
in isolation before touching the patch.

**Evidence standard:** a claim that something is "confirmed" or "verified"
says how — bench (numeric), live look at the module (visual), or docs (unverified).
Prefer bench evidence for claims about GenExpr/jit.gl.pix behavior.

**What the bench covers** (since E1–E4, 2026-09-22): up to 3 inputs and all
4 outputs, float32 or char, params, multi-frame runs with feedback (Pattern
1), cost. Separately, **shipped bpatchers** are contract-tested: offline
(`tests/contracts/test_module_contracts.py` — route → attrui → Param wiring) and live in
Vsynth's real `vs_render` context (`tests/contracts/bench_modules.py` — params arrive,
every outlet renders, bypass passes through). Run both after changing any
shipped bpatcher. Not covered: whole multi-stage chains as one job (test
stage by stage), `gen~` audio.

## Skills in the Flow

Skills are invoked primarily by the flow, and also by description matching. A `tasks.md` task that falls in a row below names its skill in the task text, and the skill is loaded before the task starts. Task generation reads this constitution, so each matching task carries the skill name when `tasks.md` is written.

| The task | Skill |
|---|---|
| creates or changes a module's patcher, its `definition.py`, params, dials, bypass or inlets, or chooses its archetype | `vsynth-bpatcher` |
| writes or debugs a gen~ codebox | `gen-tilde-codebox` |
| writes or debugs a jit.gl.pix codebox | `jit-gen-codebox` |
| writes or edits a bench test | `bench-test-authoring` |
| writes or fixes a helpfile | `f-helpfile` |
| checks readiness, or moves a module to `stable/` | `module-preflight` |

**Amended 2026-11-15 (Matt).** Trigger: the skill trigger evals. `vsynth-bpatcher` is the one skill Matt would not call by name, and its eval misses (9/12 on runner 2) all opened with a repo read, so the description is not the lever (cause inferred). Decision: the flow is the primary route and names skills explicitly; description matching stays as the second route, but no further description-trigger evals for it. Impact: new section only; older `tasks.md` files describe their own history and are left as written.

## Constraints

1. **Don't break Vsynth compatibility** — all bpatchers must follow Vsynth signal flow conventions
2. **Codebox before patcher** — write the codebox as a file (`src/f_name/codebox_*.gen`) and verify it before building JSON structure, following the Verification Tiers
3. **One bpatcher, one concern** — resist adding unrelated functionality to an existing bpatcher
4. **Specs before building** — for any new bpatcher, write the spec (concept + params + signal chain) before opening Max
5. **Tasks.md is the session anchor** — update `.specify/f_name/tasks.md` as work lands. What else to update at session end is in `CLAUDE.md`, Session rules
6. **Numbers before eyes** — if correctness can be stated as numbers or invariants, it is verified numerically (tiers 1–2) before the module is looked at live (tier 3)
7. **Cost target** (added 2026-12-06, Matt) — a module's whole-chain cost at 1080p, default settings, measured on its cost bench, is at or under **2 ms** for a typical module and at or under **5 ms** for a heavy solver or generator (the `f_ks`, `f_cgl`, `f_nematic`, `f_particles` family). A module above 5 ms needs a `.specify/gates.md` row saying why and who accepted it. A sum of stage upper bounds counts if it is labeled inferred. The numbers are a budget from a 60 fps frame (about 16.7 ms) shared by a chain of four to six modules, not a measurement of a real Vsynth frame. Modules already over the limit when this was added are listed in the gates row `P-cost-over`.
