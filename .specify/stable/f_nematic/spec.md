# Spec: f_nematic

_Created: 2026-11-27 (Claude, offline)_
_Status: Built through Phase 3 and benched (see tasks.md; spec text below was written before the build and is kept as the record: where a number differs, the doc `docs/f-reference/f_nematic.md` and the shipped module win, for example `gamma` ships as 0.1 to 1, not 0.05 to 1, and the `dt` ceiling is 0.2). **Decisions N1 to N22 accepted by Matt wholesale in chat 2026-11-27 ("go with all your recommendations"; "take all your recommendations for nematic"), as recommended, with no per-row discussion; they stay subject to the Phase 0 findings (R1, the cap constant, the gamma and scale ranges), which can reopen a row (Phase 0 has already raised one candidate for N8: see tasks.md "Phase 0 findings"). **N13 to N15 (emission, packed-angle convention, trace and cores) stay inferred and still need Matt's live look in Phase 2 (T050 to T053).** Matt's only decisions so far are: specify `f_nematic` and `f_cgl` both (2026-11-27, gate `P-pattern-gen`). Nothing here was run in Max or on a GPU; the only numbers are the NumPy float64 spike's._
_Origin: `ideas/f_nematic.md` ("Spike result" is the evidence base), spike script `ideas/f_nematic_spike.py`, `ideas/f_solver_outlets.md`. Siblings: `plan.md`, `tasks.md` in this folder. Sibling spec `f_cgl` is written by another session and not read._

An emergent oriented-texture generator. Its state is a **Q-tensor** (a traceless symmetric 2x2, two
real components `q1, q2` with `|q| = S`, the order parameter); it needs no input and never settles
(active mode); its outlets are **f_ tensors** (`docs/f-reference/f_tensor_type.md`), so
`f_tf_hatch`, `f_tf_glyph`, `f_tf_aniso_blur`, `f_tf_sharpen`, `f_tf_smooth` and, through
`f_tf_axisflow`, the vecfield consumers all get a demo source with nothing patched in. It would be
the **first emergent tensor source** in f_: today the only tensor producer is `f_tf_tensormap`
(from an image). A schlieren (crossed-polarizer) look is a third outlet.

Evidence labels used throughout: **observed (spike)** = NumPy float64, `ideas/f_nematic.md` "Spike
result"; **inferred** = worked out from code or docs, not run; **not verified** = a doc was leaned on
and not rechecked. Nothing is **observed (Max)**.

---

## Clarifications: Decisions, all CONFIRMED by Matt 2026-11-27 as recommended

Each row: Claude's recommendation and why. "Reverse it if" is what would change the answer. Matt
answers by editing the status cell (or in chat); until then `tasks.md` builds only what the
recommendation makes safe (Phase 0, and Phase 1's reads).

| # | Question | Recommendation | Why | Status |
|---|---|---|---|---|
| N1 | Name | `f_nematic` (prefix `ne`), the idea note's working name. Alternatives: `f_qtensor`, `f_schlieren` (the third is a look, not the module) | It names the phenomenon; the tensor family is `f_tf_`, but this is a generator, so no `f_tf_` prefix (it consumes no tensor) | accepted 2026-11-27 (wholesale, chat) |
| N2 | Which levels ship | **C (active nematic with Stokes flow) is the module.** **A (kinematic defect field) ships as a `source` menu mode** (Active / Kinematic). **B (relaxational) ships as nothing on its own.** | Spike: B is the real-coefficient Ginzburg-Landau relaxation and ends at 0 defects, S = 1.000 in all 5 runs (t <= 1000, observed (spike) claim 1); as a demo source it is a short transient. C stays alive to T = 600 (claim 7). A is the cheapest tensor source with defects and de-risks the consumers before C is paid for. Reverse A-as-mode if Matt prefers A as development scaffolding only (then it is built and not exposed) | accepted 2026-11-27 (wholesale, chat) |
| N3 | B as a mode? | No. B is **the activity dial's low end**: `zeta` 0 (passive) is B plus the flow, and decays from a quench in about 100 to 1000 time units; that transient is a feature ("it relaxes") reachable by turning `zeta` down. Below `zeta` about 0.3 the pattern decays (claim 8, finite-size, 64 box) | A mode would add a menu item that behaves like a dial position. Note the passive transient is about 300 to 3000 frames at the usable 0.35 time units per step (inferred arithmetic, dt not tested for long passive runs) | accepted 2026-11-27 (wholesale, chat) |
| N4 | Level A inside the same module: what it saves | A is a **branch of the render stage**: Q is computed analytically at render resolution from `defects` +/- 1/2 pairs on closed paths, same emission path as C. It saves **no runtime cost** (the solver stages still run underneath unless `P-bypass-guard` is revived; f_ks and f_vf_fluid do the same, `f_ks.md` Notes). Its value is: build and look first, deterministic and controllable defects, and a shared, testable emission path | Be explicit so nobody expects a cheap mode. Alternative: a separate tiny module `f_nematic_kin` (no solver chain, really cheap). Not recommended (two panels, two docs, one overlap); reverse if Matt wants a cheap tensor source for slow machines | accepted 2026-11-27 (wholesale, chat) |
| N5 | Dial set | `zeta` (activity, 0 to 4, default 2), `lambda` (flow alignment, -1 to 1, default 0), `gamma` (friction, 0.05 to 1, default 0.1), `scale` (domain size L), `rate` (time per frame, capped), `reset`, `source` (Active / Kinematic), `defects` and `orbit` (level A only), `look` (schlieren polarizer angle), `bypass`. Panel layout decided later (`G-ui-density`) | See N6 to N9 for each range. `gamma` and `eta` were NOT swept in the spike ("Not tested"), so `gamma` ships as an unverified dial: either a Phase 0 sweep first or it stays internal (recommended: sweep first, then decide) | accepted 2026-11-27 (wholesale, chat) |
| N6 | `zeta` and `lambda` ranges and sign | `zeta` 0 to 4 (nonnegative), `lambda` -1 to 1 (signed). Density scales about linearly in `zeta` (15.6, 28, 49, 93, 177 defects at 0.5, 1, 2, 4, 8, 128 squared, lambda 0; claim 11) | At lambda 0 the equations have q to -q symmetry that flips zeta (claim 10, observed: zeta +/-1 gave 28.0 / 28.1 defects). **Inferred, not run:** the full symmetry is (zeta, lambda) with q to -q equals (-zeta, -lambda), so a nonnegative `zeta` and a signed `lambda` cover every case; Phase 0 tests it (T024). Which sign is "extensile" in the literature was not checked, so the dial is not labeled extensile or contractile | accepted 2026-11-27 (wholesale, chat) |
| N7 | Seed | The **quench**: independent noise on both components, standard deviation 0.1, replaced on `reset` and on load; a texture inlet is **not v1** | Spike's only initial state is Gaussian sigma 0.1 per component (not swept: "Not tested"). f_ks seeds from a uniform hash; a uniform of the same standard deviation (about +/-0.173) avoids a log and a cosine in the shader. **Inferred** that defect statistics do not depend on the noise shape; Phase 0 checks it (T025). A texture inlet (seed the director from an image) is a nice idea but breaks "needs no input" and the type story (a structure tensor of a picture would be the natural seed); revisit after the first looks. Quench growth: S reaches order by t about 10 (256 squared: 88 defects at t = 10, observed (spike) claim 1), about 30 frames at dt 0.35, so no long near-flat warm-up like f_ks's about 1 s (inferred) | accepted 2026-11-27 (wholesale, chat) |
| N8 | One step per frame, substeps, speed cap | **One solver step per frame. No substeps in v1.** `rate` is the time step per frame in relaxation times, and the **effective step is capped by activity**: `dt_eff = min(rate, 0.2, c / (zeta * (1 + abs(lambda))))`, `c` provisional 0.4. **Ceiling lowered from 0.35 to 0.2 by Matt 2026-11-27 (after Phase 0 showed the 1.5 clamp hit at 0.35 and the defect count biased +25-30 percent; see tasks.md "Phase 0 findings")** | Spike, 128 squared and 256 squared: usable dt (defect count within 30 percent of the dt 0.02 run over 60 time units) 0.35 at zeta 2 lambda 0, 1.0 at zeta 0.5, 0.05 at zeta 8 (lambda 0), 0.05 at zeta -4 lambda 1, 0.12 at zeta 8 lambda 1 (claim 5). `c` = 0.4 sits at or under every one of those points (checked by hand: 0.4/(0.5) = 0.8 <= 1.0; 0.4/2 = 0.2 <= 0.35; 0.4/8 = 0.05; 0.4/(4*2) = 0.05; 0.4/(8*2) = 0.025 <= 0.12). The rule shape is a three-point fit of dt_max times zeta being about 0.4 to 0.9, **inferred**, to be re-derived over a (zeta, lambda) grid in float32 (T026). Substeps would mean repeating the chain per frame (cost times k) or several draw bangs per frame; not worth it in v1. The dial range caps at 4 so the cap never goes below about 0.05 (dt_eff x zeta <= 0.4 means a defect moves at most about 1 pixel per frame, inferred: speed about 1.55 zeta, claim 9's 3.1 at zeta 2). Document that at high activity the pattern's apparent speed saturates. Reverse if Matt wants speed independent of activity (then substeps: a Decision about cost) | accepted 2026-11-27 (wholesale, chat) |
| N9 | Solver grid and `scale` | **128 x 128 float32 solver**, `scale` = domain size L in core units (dx = L / 128), range 48 to 192 (dx 0.375 to 1.5), default 64 (dx 0.5, the spike's main case: 15 to 60 defects in a 64 box, claim 7). 256 x 256 stays the fallback | Spike: dx 0.5 to 2 core sizes per cell all stayed bounded and sustained, with defect density per core area drifting upward as cores go under-resolved, 1.17 to 1.75 per 100 core areas (claim 12); dx below 0.5 was **not tested**, and the dt cap likely shrinks with dx (inferred; B's explicit bound scales as dx squared, C's grid-dependence at fixed dx was none). 256 squared at dx 0.5 is a 128-wide box with 174 to 230 defects (claim 7): dense. f_ks and f_vf_fluid use 256, but their DFT stages are an O(N) loop per texel (`src/f_ks/codebox_dft_fx.gen`), so a 128 pass is about 1/8 the work of a 256 pass (**inferred from the loop, unmeasured**). Whether `gen_dft.py` can emit N = 128 is a read in T010. Reverse if the 128 render looks coarse at 1080p (Matt's look, T081) | accepted 2026-11-27 (wholesale, chat) |
| N10 | float32 | Float32 state and stages throughout, containment as in f_ks (non-finite zapped, |q| clamped) | Spike: float32 and float64 agree at 128 squared at dt 0.05 from one snapshot, T = 300: defects 53.0 against 54.8, S_late 0.767 against 0.765 (claim 13). **Not tested at dt 0.35, at dt_max, or on a GPU**; T027 (mirror in float32 at the cap) and the first GPU bench cover it | accepted 2026-11-27 (wholesale, chat) |
| N11 | Outlet set | Outlet 0 **raw tensor**, outlet 1 **packed tensor**, outlet 2 **schlieren look** (RGB, A = 1). **No S scalar outlet**, **no vecfield outlet in v1** | Raw and packed are both exact from the state (spike claim 14). S needs no outlet: with a constant trace the packed outlet's A is **exactly S** (coherence equals S, spike "Tensor emission"; `f_vf_split` or a matte reads it). No vecfield **of the director**: the type doc's rule (`f_tensor_type.md` "Why not a vecfield"). The flow `u` is a true vector, so a vecfield outlet would not break the rule; see N12 for why it is deferred, and the P2 story | accepted 2026-11-27 (wholesale, chat) |
| N12 | Flow `u` as a vecfield outlet | Not v1. Specify as story US7 (P3), build only if Matt wants it | The spike ran only the idea (u_rms about 1.6 core units per time, so it needs a gain; incompressible and signed, already computed each step). It needs an extra render-size stage and a gain/limit dial, would be neutral (0.5, 0.5) in Kinematic mode, and `f_vf_advect` and friends use it as displacement per unit time (units to define). It is the best demo hook ("stuff drifts with the active flow") but expands v1. Reverse if Matt wants it from day one | accepted 2026-11-27 (wholesale, chat) |
| N13 | Emission recipe | As the spike: constant trace 1, `J = 1/2 [[1 - q1, -q2], [-q2, 1 + q1]]`, `q` clamped to |q| <= 1 first, raw encoding (R = Jxx, G = Jxy*0.5 + 0.5, B = Jyy, A = 1) and packed encoding from the same J. The dominant eigenvector is **perpendicular** to the director, i.e. the `f_tf_tensormap` convention (gradient across, structure along theta + 90 degrees), so consumers that draw along the structure draw along the director | **Checked by Claude on paper 2026-11-27 (algebra, not run):** `J = (1/2)(I - S R(2 phi))` with `R(a) = [[cos a, sin a], [sin a, -cos a]]` whose +1 eigenvector is at angle phi, so J's **smallest** eigenvalue (1 - S)/2 is along the director and the dominant (1 + S)/2 is perpendicular: consistent with `f_tensor_type.md` ("theta is the dominant gradient direction, across the edge") and with `f_tf_hatch.md` (strokes along "the structure axis"). Spike's numeric round trip (float64): coherence error 3e-16, axis error 4e-16 rad. **Still inferred for the consumers:** that hatch, glyph and aniso_blur draw along the director with no extra step (they were read, not run, with this input); that is Matt's live look (T050) | accepted 2026-11-27 (wholesale, chat); **inferred, live look owed (Phase 2)** |
| N14 | Trace, cores, strength | Trace **constant** (so S shows in coherence only); cores read as isotropic (coherence 0), not absent. `strength` fixed at 1 (not a dial) and **documented** because the consumers decode with the producer's `strength` | Spike: trace S would make `f_tf_glyph` (gates on trace, default 0.05) drop cores; constant trace keeps a glyph drawn at every core, round. Not tested in any consumer (Q3, Q4 stay live looks). Strength: `f_tf_aniso_blur` has a `strength` dial that "must be dialed together" with the producer's (`f_tf_aniso_blur.md` "The strength pairing", not verified), range 1 to 1000, tensormap default 100; **our trace-1 tensor is already a unit-scale tensor, so the user sets the consumer's strength to 1.** `f_tf_hatch`'s Floor reads trace times strength with "strong structure about 1" (`f_tf_hatch.md`), consistent. A `strength` dial would be harmless, but then every user must match it; recommend none. Phase 0 checks that clamped J is positive semi-definite and decodes without NaN at |q| = 0 (T022). Cores are a visible 1.2 defects per 100 core areas (spike, Q4): feature or flaw is Matt's | accepted 2026-11-27 (wholesale, chat); **inferred, live look owed (Phase 2)** |
| N15 | The packed-angle convention, Q1/Q3/Q4 summary | Emit as N13/N14, flag all three as **inferred, needing a consumer look** in Phase 2 (with level A, before C is built) | The spike's three questions (Q1 angle convention, Q3 trace, Q4 cores) can all be answered with level A's analytic field, which exists at Phase 1; if the convention is wrong it is a one-line change in the render stage, cheap before C | accepted 2026-11-27 (wholesale, chat); **inferred, live look owed (Phase 2)** |
| N16 | How the spectral flow solve maps onto the DFT chain | Follow the f_ks / f_vf_fluid chain: `pass` (state), forward DFT (`fx`, `fy`), per-bin `spec` stages, inverse (`iy`, `ix`), a real-space `rhs` stage, forward DFT of the right-hand side, a semi-implicit per-bin update, inverse, `nl`-style containment. Detail and the pass count: `plan.md` ADR-3. **Labeled inferred: nothing here was built.** The spike counted 11 real 2-D transforms per step against f_ks's 2 | The mapping reuses the one-texture-carries-two-complex-fields packing of f_vf_fluid (`f_vf_fluid.md` "Algorithm"; `codebox_spec.gen` reads u and v hats from R,G,B,A). Pass count with that packing is about 10 to 12 separable DFT passes against f_ks's 4 (plan ADR-3), i.e. about 2.5 to 3 times f_ks's DFT passes at equal N, **not** the 5.5 times the raw transform count suggests; at N = 128 each pass is also cheaper (N9). Both figures inferred. Gradient fields of `u` (vorticity and strain) either come from extra spectral outputs (what the spike did) or from real-space central differences of `u` (fewer passes, a **different scheme** the spike did not test): plan ADR-3, decision for Phase 0 (T020) | accepted 2026-11-27 (wholesale, chat) |
| N17 | Bypass | Codebox `bypass_gate` Param, never native `@bypass`; the solver keeps running underneath. Per-outlet neutral values: raw tensor `(0, 0.5, 0, 1)`, packed `(0.5, 0.5, 0, 0)`, schlieren black with A = 1 | `f_tensor_type.md`: neutral raw and neutral packed values. `f_ks`/`f_chladni` convention: generator bypass is neutral and the solver keeps running (`f_ks.md`). **Trap to verify at contract-bench time:** a neutral raw tensor is the zero tensor, which consumers treat as "no structure" (hatch guards trace below `eps_trace`); all-zeros through the raw decode is the non-SPD phantom (`f_tensor_type.md` rule 5), so the bypass value is (0, 0.5, 0, 1) **not** black. `BYPASS_EXPECT` row per outlet (`vsynth-bpatcher` all-outlets rule, per the f_vf_resonate record) | accepted 2026-11-27 (wholesale, chat) |
| N18 | Output size | `render_dim` on the render stage only (`@adapt 0`, `r dim`, the `vs_mixer_3` convention as f_ks); solver stages fixed at the solver size; the three outlets are render size | f_ks and f_vf_fluid do exactly this (`f_ks.md`, `f_vf_fluid.md`). The upsample is periodic bilinear on `q` **before** emission (never on J after clamping) so S and orientation stay consistent; a clamp after the upsample | accepted 2026-11-27 (wholesale, chat) |
| N19 | Menu category | Provisional: the Patterns group where f_ks sits (`f_lfo` was placed under Patterns 2026-11-23, `G-menu` row). Check `src/f_modules/menu.py` at the menu task | `G-menu` is open and owns every category choice; this is provisional like the others | accepted 2026-11-27 (wholesale, chat) |
| N20 | `G-tensor-t3` | The module touches `G-tensor-t3` as a **new source for its live looks**: Matt's tier-3 looks for `f_tf_smooth` release default, `f_tf_glyph` variants, `f_tf_sharpen` mapping and `f_tf_aniso_blur` kernel family (the four rows holding README warnings, per the gates row) could be done on this source instead of or beside a tensormap patch. **No gates row is cleared or advanced by this spec**; what a look on this source would settle is Matt's call. The row stays Waiting on "Matt's live looks" | The gates row (read 2026-11-27) lists four consumers with open tier-3 items; a tensor source with nothing patched in makes the looks easier, but looks at a synthetic source do not replace looks at real video, which is what those gates were about (inferred reading of the row) | accepted 2026-11-27 (wholesale, chat) |
| N21 | Cost target | **None set.** First bench measures 128 squared (and 256 squared fallback), active and bypassed, per stage, at render sizes 512 squared and 1080p; the target is set from that (a gate after the bench) | Nothing is measured on a GPU. NumPy (observed (spike), float64, one process): level C 0.79 ms at 128 squared, 2.9 ms at 256 squared per step; B semi-implicit 0.28 / 1.05 ms. For orientation only: f_ks measured 2.39 ms/frame for its whole chain at 256 (`f_ks.md`, bench, not rerun); f_vf_resonate's target was set after the first bench at 5 ms at 1080p (its tasks T073). The spike's "about 5 times f_ks" GPU figure is **inferred**, and plan ADR-3's pass count suggests 2.5 to 3 times the DFT cost at equal N (also inferred) | accepted 2026-11-27 (wholesale, chat) |
| N22 | Verification tiers, docs | Tier 1: NumPy mirror from the spike script with closed forms (this folder `tasks.md` Phase 0). Tier 2: codebox bench GPU against mirror plus the contract bench (needs Matt's go, one named test, `-q`). Tier 3: Matt's live looks, listed as owed. Helpfile via `f-helpfile` skill in a Claude session. README Patches row (110 chars) and `demo_nematic` unbuilt stub row in the same change as the patcher | `.specify/constitution.md` "Verification Tiers" (cited by `f_vf_resonate/spec.md` G22, not reread here); `CLAUDE.md` (Helpfiles, Demos) | accepted 2026-11-27 (wholesale, chat) |

### Risks Claude found that are not Decisions

- **R1: the spike's "alive and chaotic" runs used dt 0.05, not the shipped dt.** The long runs (T = 600, claims 7, 9) were at dt 0.05; dt 0.35 was only shown *bounded and usable over 60 time units* (claim 5). Whether the defect population stays sustained over thousands of frames at dt 0.35 (and at the cap rule of N8) is **not shown**. T023 and T026 in Phase 0 measure it before any build; if it fails, the cap drops and N8 changes.
- **R2: strong activity is dial-capped, not solved.** Above zeta of about 4 to 8 one step per frame needs dt of about 0.05 or less (claim 5), so the apparent motion saturates (N8). A "fast" demo may want substeps; deferred.
- **R3: the spike's consumer story is algebra only.** Nothing was run in a consumer; Phase 2 is the first look and is Matt's.

---

## User Stories

### User Story 1 - A tensor source with nothing patched in (Priority: P1)

A performer drops `f_nematic` on a canvas, patches its raw-tensor outlet into `f_tf_hatch` (or glyph or
aniso_blur), and sees oriented strokes that follow an evolving director field. No video needed.

**Why this priority**: the point of the module; the first emergent tensor source.

**Independent Test**: the tensor decodes to the expected eigenstructure everywhere (trace 1, coherence S, dominant axis perpendicular to the director) in the math mirror, then on the GPU for a level-A field; then a consumer draws along the director.

**Verify**: test: `tests/modules/nematic/test_nematic.py` (NumPy mirror, round trip) -> coherence equals S and axis error within the recorded tolerance; bench: `tests/modules/nematic/bench_nematic.py` GPU against the mirror (Matt's go); manual: Matt feeds `f_tf_hatch` and `f_tf_glyph` (T050). None of these files exists yet.

**Acceptance Scenarios**:
1. **Given** a level-A field with one +1/2 defect, **When** the raw outlet is decoded, **Then** trace is 1 everywhere, coherence is S, and the structure axis (dominant eigenvector plus 90 degrees) equals the director angle within tolerance.
2. **Given** `f_tf_hatch` on the raw outlet, **When** run, **Then** strokes run along the director with no `angle_offset` (Matt's look; if they run across, the convention of N13 flips in one place).
3. **Given** no connection on any input (it has none), **When** loaded, **Then** the outlets carry a developed pattern within about a second (inferred from the quench growth in N7) rather than neutral.

### User Story 2 - Alive without driving: the active nematic (Priority: P1)

With `source` Active and `zeta` above its threshold, the field keeps moving: +1/2 comet defects
self-propel, defects nucleate and annihilate in pairs, the population does not die out.

**Why this priority**: the `f_ks` property, the reason to build C.

**Independent Test**: in the mirror, counts of +1/2 and -1/2 defects stay equal at every record; the defect population from a developed state stays inside a band; the passive control (`zeta` 0) decays.

**Verify**: test: `tests/modules/nematic/test_nematic.py` -> equal counts, sustained band at the shipped dt cap, passive control decay (Phase 0, T023 to T026); bench: GPU against mirror on each stage (Matt's go); manual: Matt watches 10 minutes (owed).

**Acceptance Scenarios**:
1. **Given** a developed state at `zeta` 2, `lambda` 0, 128 squared, dx 0.5, **When** run 600 time units at the shipped step, **Then** the defect count stays in a band (spike's band at dt 0.05: 34 to 66 after t = 100, seeds 0 to 2; **the band at the shipped dt is to be measured, R1**) and +1/2 and -1/2 counts are equal at every record.
2. **Given** the same state at `zeta` 0, **When** run, **Then** the count falls below a quarter of its starting value by t = 100 and does not recover (spike: 46 to 4 by t = 100, claim 7).
3. **Given** +1/2 cores tracked, **When** `zeta` is 2, **Then** their mean speed exceeds the -1/2's (spike: 3.1 against 1.4, ratio about 1.7 to 2.2 trusted, absolute speeds not converged, claim 9).

### User Story 3 - Dials that map to what modules react to (Priority: P1)

`zeta` sets defect density and how wild; `scale` sets feature size; `rate` sets speed (capped by `zeta`); `lambda` changes character; `reset` re-quenches.

**Why this priority**: demo-source dials (`f_solver_outlets.md` "Dials that set properties modules care about").

**Independent Test**: sweeping `zeta` from 0.5 to 4 raises the defect count roughly linearly in the mirror; no dial setting makes the module blow up or produce a non-finite texel (cap rule of N8 in force).

**Verify**: test: mirror dial sweep (counts against `zeta`, boundedness, cap rule vs the dt_max table); bench: GPU boundedness at the dial extremes; manual: Matt's feel for ranges (tier 3, owed).

**Acceptance Scenarios**:
1. **Given** `zeta` swept 0.5, 1, 2, 4 at lambda 0, **When** run to steady state, **Then** defect counts rise monotonically (spike 15.6, 28, 49, 93).
2. **Given** `zeta` 4 and `lambda` 1, **When** run at `rate` at its maximum, **Then** the effective step is the cap, not the dial, and the state stays bounded.
3. **Given** `reset`, **When** pressed, **Then** a new quench replaces the state and a pattern re-develops.

### User Story 4 - A kinematic defect field (Priority: P2)

With `source` Kinematic, `defects` +/- 1/2 pairs move on closed paths and the exact analytic tensor is emitted: a controllable, deterministic source, and the cheapest way to test the consumers.

**Why this priority**: first build step (Phase 1) and a deterministic fallback, but not the module's value (N2, N4).

**Independent Test**: the analytic director angle equals `theta0 + sum s_i atan2(y - y_i, x - x_i)` with `s_i = +/- 1/2`; the winding of `2 phi` around each defect is +/- 1.

**Verify**: test: mirror closed form and winding check; bench: GPU level-A render against mirror (Matt's go); manual: look.

**Acceptance Scenarios**:
1. **Given** `defects` 1, **When** rendered, **Then** one +1/2 and one -1/2 defect are present and charge is zero.
2. **Given** `orbit` 0, **When** run, **Then** the field is static.
3. **Given** a switch from Kinematic to Active, **When** pressed, **Then** the solver's state is the quench (not the analytic field) unless Matt chose seed-from-A (not v1).

### User Story 5 - A schlieren look (Priority: P2)

Outlet 2 shows the classic crossed-polarizer picture: dark brushes meeting at each core, intensity `(q2 cos 2 pol - q1 sin 2 pol)^2`.

**Why this priority**: the module should show something at load without consumers; zero extra state (spike: "A schlieren look needs no extra state").

**Independent Test**: the intensity equals the polynomial of the components; it vanishes where `q` is zero and where the director is parallel to a polarizer axis.

**Verify**: test: mirror formula; manual: Matt looks (Michel-Levy palette is out of scope for v1).

**Acceptance Scenarios**:
1. **Given** a +1/2 defect, **When** rendered, **Then** two dark brushes meet at its core (four for a +/-1, none generated here).
2. **Given** `look` rotated, **When** run, **Then** the brushes sweep.

### User Story 6 - Bypass, size, containment (Priority: P2)

Bypass gives neutral outlets and the solver keeps running; outlets follow the render size; a non-finite or zero state self-heals.

**Why this priority**: library conventions needed for chains.

**Independent Test**: contract bench passes outlets, size and per-outlet neutral bypass values; the mirror's containment keeps the state finite after an injected NaN.

**Verify**: test: contract bench `tests/contracts/bench_modules.py` (Matt's go); mirror containment case.

**Acceptance Scenarios**:
1. **Given** bypass on, **When** the raw outlet is read, **Then** it is (0, 0.5, 0, 1) (N17), packed (0.5, 0.5, 0, 0), schlieren black A = 1.
2. **Given** an all-zero state (a lost GL context), **When** a frame runs, **Then** the state is reseeded (q = 0 exactly is a fixed point, inferred from the equation: all terms vanish).

### User Story 7 - The active flow as a vecfield (Priority: P3, not v1, N12)

An outlet with the Stokes flow `u`, so `f_vf_advect` and others move stuff with the nematic's flow.

**Verify**: none yet (P3, not in v1).

**Acceptance Scenarios**:
1. **Given** this outlet, **When** run, **Then** it follows `f_vecfield_type.md` and is incompressible within the mirror's tolerance.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST have no texture inlet in v1 (control messages and the draw bang only, as `f_ks`), and MUST output a developed pattern without any input (N7).
- **FR-002**: Outlet 0 MUST be a raw tensor and outlet 1 a packed tensor, both float32 and exactly per `f_tensor_type.md`; outlet 2 a schlieren look RGB with A = 1 (N11).
- **FR-003**: The emitted tensor MUST be `J = 1/2 [[1 - q1, -q2], [-q2, 1 + q1]]` with `q` clamped to |q| <= 1, trace 1, strength 1 (N13, N14); packed A MUST equal S.
- **FR-004**: The state MUST be the two real components of `q`, advanced one step per rendered frame at `dt_eff` given by the cap rule of N8 (provisional constants).
- **FR-005**: Active mode MUST be the overdamped Stokes active nematic of the spike (flow from `zeta * div Q` per Fourier bin, divergence-free, `lambda` flow alignment, advection and corotation, Landau relaxation); the 2D cubic Landau term is zero and MUST NOT be modeled (spike, claim 1 notes tr Q^3 = 0).
- **FR-006**: `zeta` MUST be nonnegative and `lambda` signed (N6), `zeta` 0 giving the passive relaxation.
- **FR-007**: A `source` menu MUST offer Active and Kinematic; Kinematic emits the analytic field of `defects` pairs on closed paths (N2, N4).
- **FR-008**: `reset`, a message, and load MUST replace the state with the quench of N7; an exactly-zero state texel MUST be reseeded (N7, US6).
- **FR-009**: The state MUST stay finite: non-finite zapped, |q| clamped (limit to be set in Phase 0 from the observed maximum, spike's |q|max 1.008 at 256 squared); no dial setting makes it non-finite.
- **FR-010**: Bypass MUST use a codebox `bypass_gate` Param with the per-outlet neutral values of N17, never native `@bypass`; the solver keeps running.
- **FR-011**: The outlets MUST follow the render size (`render_dim`, N18); solver stages MUST be a fixed size.
- **FR-012**: The module MUST be built from `src/f_nematic/definition.py` by `build/build_patcher.py`, registered in `src/f_modules/menu.py`, with README Patches row and `demo_nematic` stub row (N19, N22).
- **FR-013**: The module MUST NOT output a vecfield of the director (type doc rule); a flow vecfield is US7 only.

### Non-Functional Requirements

- **NF-001**: The mirror's emitted tensor MUST round-trip through the documented decode within recorded tolerances (spike float64: 3e-16 coherence, 4e-16 rad axis; float32 target proposed 1e-5, inferred, to calibrate).
- **NF-002**: Cost per frame MUST be measured on the bench at the solver size and two render sizes, active and bypassed, with the target set from it (N21).
- **NF-003**: Dial names, units, ranges, the cap rule and the `strength` = 1 pairing MUST be recorded in `docs/f-reference/f_nematic.md`.
- **NF-004**: The shipped codebox MUST match the NumPy mirror stage by stage (tier 2).

---

## Success Criteria

1. Mirror: equal +1/2 and -1/2 counts at every record; passive control decays; the active population is sustained at the shipped dt cap (R1 closed or the cap lowered), with log paths.
2. Tensor round trip within the recorded tolerance in float64 and float32.
3. GPU stages match the mirror within the recorded tolerance; contract bench passes both bypass and size.
4. Matt, live: `f_tf_hatch` and `f_tf_glyph` draw along the director; the active pattern still moves after 10 minutes; cores read as feature or flaw (his call, recorded with the date).
5. Cost at the solver size and two render sizes reported from the bench with the log path; the target set from it.

---

## Edge Cases

- `zeta` below about 0.3: the pattern decays toward uniform (finite-size, 64 box, spike claim 8); the doc says so. A uniform field emits a valid tensor (coherence 1, one axis) which is no longer "alive".
- Defect cores: `q` near zero decodes to coherence near 0, not NaN, but the type doc's rule 6 (bias the denominator of `atan2`) applies in any codebox decoding the tensor (consumers do; we only encode).
- `|q|` above 1 (0.05 percent of pixels at 256 squared, max 1.008): clamped before emission.
- `scale` extremes: the spike tested dx 0.5 to 2 only (claim 12); below 0.5 is untested and the dial stops at 0.375 pending T027.
- `lambda` 1 with `zeta` large: the cap rule (N8) lowers `dt_eff`; speed saturates.
- Level A across the frame edge: analytic, not periodic; the solver state is periodic. Documented; no seam handling in v1.
- Render size smaller than the solver: a periodic 4-tap read, exact at any size (as f_ks `enc`).
- Zero state after a GL context rebuild: self-heal (US6).

---

## Out of Scope

- Level B as a mode (N3); the elastic back-stress, dealiasing, `eta` and `gamma` sweeps are "not tested" in the spike and not specified (a `gamma` sweep is a Phase 0 task).
- A texture inlet and seed-from-image (N7); non-periodic or non-square domains (not tested).
- A flow vecfield outlet (US7) and the Michel-Levy interference palette.
- Any change to `f_tf_*` consumers, `f_ks`, `f_vf_fluid`, or their docs; a producer feeding `f_tf_axisflow` is the user's patch.
- Changes to `HANDOFF.md`, `.specify/plan.md`, `.specify/gates.md`, README (the main session's); proposed rows are in `tasks.md` "Handover".
- Any `src/` or `package/` file; this kit only.

---

## Provenance and verification state

- **Read offline by Claude, 2026-11-27:** `CLAUDE.md`; `ideas/f_nematic.md` (all); `ideas/f_nematic_spike.py` (the integrators `step_B`, `step_Bfd`, `step_C`, `flow_field`, `winding`, `tensor_test`, read; the run helpers and PNG code only by name); `ideas/f_solver_outlets.md`; `docs/f-reference/f_tensor_type.md`; `docs/f-reference/f_ks.md`; `docs/f-reference/f_vf_fluid.md`; `docs/f-reference/pattern_formation_orientation.md`; grepped: `ideas/f_tf_backlog.md` (opening only), `docs/f-reference/module-inventory.md`, `f_tf_hatch.md`, `f_tf_glyph.md`, `f_tf_aniso_blur.md`, `f_tf_tensormap.md` (strength and orientation lines); `.specify/gates.md` rows `G-tensor-t3`, `P-pattern-gen`, `G-ui-density`, `G-menu`, `P-bypass-guard`; `src/f_ks/codebox_spec.gen`, `codebox_nl.gen`, `codebox_pass.gen`, `codebox_dft_fx.gen`, `codebox_enc.gen`, `definition.py` (head); `src/f_vf_fluid/codebox_spec.gen`; models `.specify/f_vf_resonate/{spec,plan,tasks}.md` and the layout of `.specify/stable/f_dynamics/`.
- **Not read:** `.specify/constitution.md`; the `vsynth-bpatcher` and `jit-gen-codebox` skill reference files (the skill index only, via the repo's docs); `src/f_vf_fluid/` other codeboxes and `gen_dft.py` internals; `ideas/f_cgl*` and `.specify/stable/f_cgl/` (another session's); `docs/f-reference/f_vecfield_type.md`; the spike's raw outputs in `scratch/` (gitignored).
- **Observed (spike), not by me:** every number attributed to the spike (NumPy float64, 2026-11-27). I did not rerun it (no runs in this session).
- **Observed by me (algebra only, no run):** the eigenstructure of the emitted J (N13).
- **Inferred:** everything labeled so above, notably the GPU cost multiples, the pass count, the cap constant and the symmetry `(zeta, lambda) = (-zeta, -lambda)`.
- Nothing was run in Max.
