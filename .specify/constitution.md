# f_ — Project Constitution

_Last updated: 2026-12-22 (fourth codebox-first exception: lines kept as a list, widened to drops)_

## Identity

**f_** is an open-ended collection of visual processing bpatchers for [Vsynth](https://www.kevinkripper.com/vsynth) in Max. It is developed alongside live performance work and grows incrementally as new processing needs emerge.

The package is a collaboration artifact — its structure and conventions are designed to support working with Claude across sessions on an evolving, open-ended set of files.

---

## What f_ IS

- A **Max package** following Cycling '74 package conventions
- A collection of **Vsynth-compatible bpatchers**, each self-contained and independently usable
- Developed **alongside performance work** — real needs drive new bpatchers
- **Open-ended** in scope — no fixed feature set, new bpatchers are added as needed
- **Codebox-first** — GLSL logic lives in jit.gl.pix codeboxes; patchers are thin wrappers. One exception class: an effect that needs a many-to-one write (scatter), which a per-pixel codebox cannot express, may draw a `jit.gl.mesh` with a `.jxs` shader into a `jit.gl.node`, as Vsynth's own `vs_xyz_disp` does; everything around it (composite, tone map, mode selection, bypass) stays in pix codeboxes. (First use: `f_caustic`'s sheets mode, 2026-10-07; `f_particles` draws the same way.) A second exception class (added 2026-12-06, Matt): a read a `jit.gl.pix` codebox could not be made to do, such as a per-pixel read from a 3D texture, may be a `.jxs` shader on `jit.gl.slab`, with a script managing the texture; bypass and any other processing stay in pix codeboxes. (First use: `f_timemap`, `.specify/stable/f_timemap/`.) A third exception class (added 2026-12-21, Matt): contact between bodies, which a per-pixel codebox cannot compute, may use the `jit.phys.*` objects, with a script for the setup and the field lookup and `jit.gl.multiple` to draw the bodies into a `jit.gl.node`; everything after that draw (maps, look, bypass) stays in pix codeboxes. (First use: `f_jam`, `.specify/stable/f_jam/`.) A fourth exception class (added 2026-12-22, Matt): a line or network kept as a list, where each step depends on the last one and which a per-pixel codebox cannot hold, may be computed in a script and drawn as a `jit.gl.mesh` into a `jit.gl.node`; everything after that draw (look, masks, maps, bypass) stays in pix codeboxes. (First use: `f_meander`, `.specify/f_meander/`, not built yet.) Widened 2026-12-22 (Matt, `f_rain` D7) to drops kept as a list that land, join and run, on the same terms. (First use: `f_rain`, `.specify/stable/f_rain/`, not built yet.)
- **Signal-chain oriented** — each bpatcher has defined inputs, outputs, and parameter contracts
- Designed to be **understood and modified** by anyone who knows Max and Vsynth

## What f_ IS NOT

- Not a monolithic application with a fixed roadmap
- Not standalone — requires Max 9 and Vsynth
- Not a framework or abstraction layer over Vsynth
- Not optimized for generality — bpatchers solve specific problems
- Not finished software — it evolves with the work that uses it

---

## Bpatcher Conventions

Every bpatcher in `patchers/` follows the vsynth-bpatcher skill conventions:

- Vsynth owns render tempo and cornerpins
- `routepass` pattern for parameter routing
- `moduleSize` chain for UI sizing
- Single Vsynth inlet; parameters via message
- GLSL in codebox, not inline (exception: see Codebox-first)

### Naming Convention: f_vf_ prefix for vecfield producers

Bpatchers that produce **f_vecfield textures** (float32, RG=XY, 0.5=zero) use the `f_vf_` prefix:

```
f_vf_vortex         — single analytic fixed-point vortex field
f_vf_vortex_multi   — three-site additive vortex field
f_vf_fieldmap       — scalar texture → vecfield via spatial derivative
f_vf_warp           — UV warp consumer
f_vf_streak         — directional blur consumer
f_vf_chladni        — modal superposition, audio-driven (vecfield outlet pending; currently f_chladni)
f_vf_cymascope      — FDTD wave propagation, audio-driven (not yet built)
```

The `f_vf_` prefix signals to users that the primary output is a vecfield texture consumed by specific downstream modules (f_caustic, f_lens field inlet). Bpatchers without this prefix produce standard Vsynth char textures. User-facing disambiguation (UI badge, helpfile explanation) reinforces the distinction.

The type contract is documented in `docs/f-reference/f_vecfield_type.md`.

### Naming Convention: f_tf_ prefix for tensor-field modules

Bpatchers that produce or transform **tensor-field textures** (structure tensor: raw and packed, see `docs/f-reference/f_tensor_type.md`) use the `f_tf_` prefix, parallel to `f_vf_`:

```
f_tf_tensormap      — scalar texture → structure tensor (raw + packed)
f_tf_axisflow       — packed tensor → seam-free vecfield (the bridge into f_vf_ consumers)
```

Neither tensor outlet is an f_vecfield; f_tf_axisflow (which outputs a vecfield) is the only sanctioned route from the tensor family into sign-sensitive consumers.

---

## Development Approach

### The Bpatcher Lifecycle

Each bpatcher moves through three stages, each with a distinct home:

**1. `ideas/scratchpad.md`** — half-formed, no structure required. A name, a feeling, a reference. Low friction.

**2. `ideas/f_name.md`** — graduated from scratchpad when the idea has a concept, rough parameter contract, and known open questions. Not yet built. `f_cymascope` lives here.

**3. `docs/f_name.md`** — as-built reference. The bpatcher is working. Documents params, signal chain, usage, and known issues as they actually exist. Stable unless the bpatcher changes.

A bpatcher moves from `ideas/` to `docs/` when it is built and confirmed working. Nothing lives in `docs/` that isn't working.

### Verification Tiers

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

### Skills in the Flow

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

### Planning Workspace

`.specify/` is a planning workspace, not a reference directory. It contains:

- **`constitution.md`** — project identity and conventions (this file)
- **`f_name/spec.md`** — what the bpatcher does, for whom, and how you know it's working
- **`f_name/plan.md`** — ADRs, dependency blocks, implementation phases; derived from spec
- **`f_name/tasks.md`** — flat ordered task list; the session anchor for that build

Each bpatcher gets its own subdirectory when actively being built. `spec.md` is written first. `plan.md` and `tasks.md` are added when the build begins. The folder is removed (or archived) when the bpatcher graduates to `docs/`.

### Sessions May Touch Multiple Bpatchers

Cross-session state lives in:
- **`docs/f_name.md`** — what a working bpatcher is and how it behaves
- **`ideas/f_name.md`** — what a planned bpatcher should be
- **`.specify/f_name/tasks.md`** — what's in progress for the active build

### Handoff Protocol

At the end of every session, update **both**:

**`README.md`** (permanent project state):
- Bpatcher status table — add new bpatchers, update status changes
- Build queue — reflect any priority changes
- `.specify/` structure — update if directories were added or removed

**`HANDOFF.md`** (session notes — ephemeral):
- What was done this session
- What to do first next session
- Any loose threads or open decisions

HANDOFF.md is written fresh each session. README.md is maintained continuously. Do not put permanent project state in HANDOFF — it will be overwritten.

At the start of each session, read `.specify/plan.md` for workstream orientation, then HANDOFF.md for the specific state of the last session.

---

## Package Structure

```
f_/
  patchers/       — bpatcher .maxpat files (source of truth)
  code/           — JS files used by patchers
  help/           — .maxhelp files (derived from docs/ eventually)
  docs/           — as-built reference docs (working bpatchers only)
  ideas/          — planned and half-formed bpatchers
    scratchpad.md — low-friction idea dump
    f_name.md     — specced, not yet built
  .specify/       — planning workspace
    constitution.md     — this file
    f_name/             — one dir per bpatcher under active development
      spec.md           — what it does and how you know it's working
      plan.md           — ADRs, blocks, phases (added when build begins)
      tasks.md          — flat task list, session anchor (added when build begins)
  package-info.json
  HANDOFF.md      — session notes (ephemeral; written fresh each session)
  README.md       — permanent project state: status table, build queue
```

---

## Current Bpatchers

| File | Description | Status |
|------|-------------|--------|
| `f_droste` | Log-polar spiral transform (Droste/Escher recursive zoom) | Working |
| `f_grain` | Stochastic grain field with per-grain displacement and luma gating | Working |
| `f_channel_grader` | Per-channel color grading | Working |
| `f_hue_processor` | Hue-selective processing | Working |
| `f_luma_processor` | Luminance-selective processing | Working |
| `f_tone_curve` | Tone curve adjustment | Working |
| `f_texrouter` | 4×4 texture routing matrix with preset system | Working |
| `f_chladni` | Chladni plate modal synthesis visualizer (Bessel modes), audio-reactive | Working — audio companion init issue open; vecfield outlet planned → rename f_vf_chladni |
| `f_caustic` | Optical caustic — streamline accumulation weighted by field convergence | Working |
| `f_lens` | Filmic lens — aberration, distortion, transmission, tilt-shift, spatial modulation | Working |
| `f_stereo` | Stereographic projection display layer | Working |
| `f_masonry` | Parametric masonry texture | Working |
| `f_stipple` | 2D hash field stipple texture | Working |
| `f_mobius` | Möbius transformation UV-space processor | Working |
| `f_vf_vortex` | Single fixed-point vortex field — f_vecfield producer | Working (renamed from f_vortex) |
| `f_vf_vortex_multi` | Three-site additive vortex field — f_vecfield producer | Working (renamed from f_vortex_multi) |
| `f_vf_fieldmap` | Scalar texture → vecfield via central difference gradient | Working |
| `f_tf_tensormap` | Scalar texture → structure tensor (raw + packed direction/trace/coherence) | Built 2026-10-16, live-checked |
| `f_tf_axisflow` | Packed tensor → seam-free vecfield (along/across edges) | Built 2026-10-16, live-checked |
| `f_vf_warp` | UV warp via f_vecfield | Working |
| `f_vf_streak` | Directional blur via f_vecfield — dual outlet | Working |

---

## Constraints

1. **Don't break Vsynth compatibility** — all bpatchers must follow Vsynth signal flow conventions
2. **Codebox before patcher** — write the codebox as a file (`src/f_name/codebox_*.gen`) and verify it before building JSON structure, following the Verification Tiers
3. **One bpatcher, one concern** — resist adding unrelated functionality to an existing bpatcher
4. **Specs before building** — for any new bpatcher, write the spec (concept + params + signal chain) before opening Max
5. **Tasks.md is the session anchor** — always update `.specify/f_name/tasks.md` at session end; also update README.md (project state) and HANDOFF.md (session notes)
6. **Numbers before eyes** — if correctness can be stated as numbers or invariants, it is verified numerically (tiers 1–2) before the module is looked at live (tier 3)
7. **Cost target** (added 2026-12-06, Matt) — a module's whole-chain cost at 1080p, default settings, measured on its cost bench, is at or under **2 ms** for a typical module and at or under **5 ms** for a heavy solver or generator (the `f_ks`, `f_cgl`, `f_nematic`, `f_particles` family). A module above 5 ms needs a `.specify/gates.md` row saying why and who accepted it. A sum of stage upper bounds counts if it is labeled inferred. The numbers are a budget from a 60 fps frame (about 16.7 ms) shared by a chain of four to six modules, not a measurement of a real Vsynth frame. Modules already over the limit when this was added are listed in the gates row `P-cost-over`.
