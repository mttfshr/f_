# Spec: f_cgl

_Created: 2026-11-27_
_Status: Built and benched (see `tasks.md` and `docs/f-reference/f_cgl.md`); this spec was written before the build and is the decision record, so where a number differs the doc wins. Matt accepted all of Claude's recommendations in the Decisions table on 2026-11-27 (in chat, "take all your recommendations for all gates"; no per-row discussion). Numeric ranges and defaults stay placeholders until T006, T007 and the first bench; D14 and D15 are reversed if Phase 0 tests T014 or T015 fail; D20 (cost target) stays a gate. Earlier decision: "both" (specify `f_cgl` and `f_nematic`; gate `P-pattern-gen`, 2026-11-27). Nothing in this file was run; the build and its runs are recorded in `tasks.md`._
_Kit: this file, `plan.md` (how) and `tasks.md` (the record), all in `.specify/stable/f_cgl/`; idea note `ideas/f_cgl.md`._
_Origin: `ideas/f_cgl.md` (concept note, with its "Spike result" section as the evidence base) and `ideas/f_cgl_spike.py` (the NumPy integrator). Grounded in an offline read of `docs/f-reference/f_ks.md`, `src/f_ks/` (definition and all nine codeboxes), `ideas/f_solver_outlets.md`, `docs/f-reference/pattern_formation_orientation.md`, `docs/f-reference/f_vecfield_type.md` (encoding section), the `jit-gen-codebox` skill (`atan2` and trig notes, grepped), and the comparable kits `.specify/f_vf_resonate/` and `.specify/stable/f_ks/`. See "Provenance"._

A generator with no texture inlet: a **complex Ginzburg-Landau (CGLE) medium**, solved on the GPU
with the same split-step spectral shape as `f_ks`. A complex field `A` (two floats per texel)
evolves forever with no forcing:

    dA/dt = A + (1 + i c1) lap(A) - (1 + i c3) |A|^2 A

Phase maps to hue and amplitude to luma, so unlike `f_ks` the output carries color that follows
structure: spiral waves, point defects that nucleate and annihilate (defect turbulence), and,
just past the Benjamin-Feir line, a smooth-amplitude chaotic phase field that is a KS-like
texture with a hue output. It also hands downstream modules the complex field itself as a
vecfield (a swirl field with exact zeros at the defect cores).

Why it is wanted: Matt named `f_ks` as a favorite demo source and asked what else could sit near
it (2026-11-27, per `ideas/f_cgl.md`). CGLE fills three gaps `f_ks` leaves: color, coherent
motion, spirals (the table in "As a demo source" of the note, inferred from the inventory, not
from the module docs). Taste constraint (memory, "Avoid filter looks"): the look must come from
the mechanism, not from a post-effect.

---

## Clarifications

### Decisions: all CONFIRMED by Matt 2026-11-27 as Claude's recommendations (the "Status" column is the same for every row)

Evidence tags: **[spike]** observed in `ideas/f_cgl.md` "Spike result" (NumPy, CPU, offline, Claude, 2026-11-27; not Matt live); **[code]** read in `src/f_ks/` this session (Claude, offline); **[derived]** worked out by hand in this kit, not run (a Phase 0 test checks it); **[inferred]** reasoning, nothing observed. Nothing is measured on the GPU.

| ID | Question | Decision (= recommendation) | Why | Reverse it if |
|---|---|---|---|---|
| **D1** | Name, title, prefix | File `f_cgl`, prefix `cgl`, title bar "Complex Ginzburg-Landau" (as `f_ks` carries "Kuramoto-Sivashinsky", `src/f_ks/definition.py` [code]) | `f_cgl` is the note's working name; nothing else in the inventory uses `cgl` | Matt prefers a looser name; `f_ks`'s was closed by Matt 2026-11-06 per its tasks T010, so he does decide these |
| **D2** | Dial pair | **`c1` and `eps`**, with `c3 = (eps - 1) / c1` computed inside. `eps = 1 + c1 c3`; `eps = 0` is the Benjamin-Feir line | [spike] the (c1, c3) rectangle is a poor pair: from a near-uniform start everything with `eps >= 0` stays uniform, PT is a thin sliver, only 6 of 60 coarse points were uniform from white noise. In (c1, eps) the lively part is contiguous: `eps` just below 0 to about `-c1/3` is PT (slow to grow near 0), below that defect turbulence with count rising with `|eps|` ([spike], the `-c1/3` rule is a fit through four columns, not theory). The note itself says this is a design suggestion "not tested as a dial" | A live look shows the (c1, eps) sweep still has dead stretches the sliders cannot avoid |
| **D3** | How `c3` is exposed, and ranges | `c3` is **not a dial** (derived, never shown). `c1` 0.5 to 4; `eps` -1.5 to +0.5; **`c3` is clamped inside to [-3, 2]**, the box the spike sampled. Defaults to be set from the spike CSV at Phase 0 (provisional: `c1` 2, `eps` -1 gives `c3` -1, a coarse-grid point at `eps` -1 [spike]) | Beyond c1 4 or c3 -3 nothing was run [spike "Not tested at all"]. The clamp means at low `c1` a very negative `eps` is cut off (c1 0.5, eps -1.5 would need c3 -5, clamped to -3, effective eps -0.5): document it, or raise the `c1` floor to 1 | The clamp surprises in a live look (then floor `c1` at 1 and shrink the `eps` range) |
| **D4** | `scale` (domain size) and grid | Solver grid **256 x 256 fixed** (the shared DFT template is generated at N = 256, `src/f_ks/codebox_dft_*.gen` [code]). `scale` = domain size `L`, **range 10 to 200 (lowered from 50 on 2026-12-06 at Matt's word; see `docs/f-reference/f_cgl.md`), default 200**, bigger = finer grain, as `f_ks` | The spike ran N = 128, L = 100, so dx = 0.78. At N = 256, L = 200 keeps that dx and so the same local physics. Smaller `L` makes bolder, fewer cells; over-resolves. dx above about 1 is untested (inferred risk at L above 250). L was **not varied** in the spike [spike "Not tested"], so the range is a recommendation with a Phase 0 sweep behind it (task T006) | The sweep shows structure breaking down at some `L` |
| **D5** | `rate`, steps per frame | `rate` = `dt` per frame directly, as `f_ks`. **One step per frame, no substeps.** Range 0 to 0.2, default 0.1 | [spike] dt 0.1 held in 308 runs and 0.2 in the KS-comparison runs; no ceiling was looked for. Both sub-steps are exact (linear per bin, cubic per texel), so large dt costs accuracy, not stability ([derived]; the sweep checks it). Time budget [inferred]: at 60 fps and dt 0.2, 600 time units is about 50 s | T006 finds a ceiling below 0.2 (then end the dial there, as `f_ks` ends at its ceiling) |
| **D6** | `reset`, warm start | `reset` button, `reset` message and once on load (the `f_ks` mechanism: `reseed` held for three draw bangs, `salt` counted per reset [code]). No warm-up work in v1 | `f_ks` has the same dead-start problem and Matt judged it fine live (its T012, 2026-10-31). Worse here for PT: linear e-folding about 110 time units at c1 1, eps -0.2, over 1000 near eps -0.1 [spike]; DT shows within about 100 units. So the Uniform seed near the line is slow by nature: say so in the doc | A live look finds PT unusably slow after reset: then try a larger seed perturbation (task T007 measures it) |
| **D7** | Seed choice | `seed` menu, v1 has two: **Noise** (`A0 = 0.5 (n1 + i n2)`, white, many initial defects) and **Uniform** (`A0 = 1 + 0.05 (n1 + i n2)`, no initial defects) | [spike] PT is reached only from a defect-free start (34 near1 runs; the same parameters from white noise give defects). DT works from white noise. These are the two starts the spike used, so they are the only ones with evidence. Default **Noise** (lively at once) | Matt wants one fewer control: then default Noise and put Uniform behind `reset` with a modifier. Avoid |
| **D8** | Texture seed or pin inlet in v1 | **No.** Pure generator, no texture inlet. A Texture seed (luma to amplitude, hue to phase, the inverse of the look) is a P3 story, parked | Untested: the spike used only random starts; note thread 4 (pin with a texture) is "Untested". Adds the generator-with-inlet archetype and a `vs_inState` decode. `f_ks` is a pure generator and that is part of why it demos well | Matt wants "plant spirals where a shape is" in v1 |
| **D9** | Output menu | `view` menu with four looks: **Hue+Luma** (default), **Phase** (hue only, full brightness), **Amplitude** (`|A|` as luma), **Gradient** (phase-current magnitude as luma, with a `gain` dial). Plus a `twist` integer 1 to 4 (hue cycles faster, see D12) | [spike] phase as hue works for spirals but not PT (narrow blue band in the PT gallery frame); amplitude is flat 0.9 to 1.0 in PT; phase-gradient rms is 0.01 to 0.14 in PT, so Gradient is the informative PT look; `|A|` shows DT cores as black dots. Gradient as `Im(conj(A) grad A)` (a current, [derived]) is bounded, zero at cores, needs no division and no `atan2`; the plain `|grad phi|` is singular at cores | Matt wants raw `|grad phi|`: add `(|A|^2 + 0.05)` regularization, a one-line change |
| **D10** | Outlets | **Two fixed outlets.** 0: the look (float32 RGBA, A = 1). 1: **`A` as a vecfield**, `R,G = 0.5 + 0.5 clamp(Re A, Im A, -1, 1)`, B = 0.5, A = 1, per `f_vecfield_type.md` (R,G = XY, 0.5 = zero, B 0.5, A 1; read) | [spike] the phase-gradient vecfield is singular at every core in DT (10 to 170 cores at 128 squared). `A` itself is a smooth 2D vector field whose zeros are exactly the cores (neutral vector there), `|A|` about 1 elsewhere: consumers get a swirl field with no singularity and no wrap, which also answers note thread 6 (consumers want cos and sin, not raw phase). It is a "jointly computed" field in the contract's sense. No separate phase or amplitude outlets: they are `view` modes and a phase-only scalar wraps (inferred) | Matt finds `A` a poor vecfield (all vectors near full length: little magnitude variation): drop outlet 1 for v1 |
| **D11** | Defect-marks outlet | **CLOSED 2026-11-29 (Matt, chat: "Yes, close them"): answered by the separate `f_singularities` module (`.specify/stable/f_singularities/`), which reads this module's outlet 2; `f_cgl` gets no marks outlet.** Was: not v1 (P3 story). A threshold on `|A|` already marks cores (a mask is derivable from luma, `f_solver_outlets.md` heuristic: "binary mask: probably little") | The 2x2 winding sum is cheap (four neighbor reads, [spike] says inferred) but marks ride the cores and an outlet needs its own stage; `f_vf_seeds` can take a thresholded `|A|` (inferred, not tried) | A live look shows thresholded `|A|` is a poor seed source |
| **D12** | `atan2` and the singular phase at cores | **No `atan2` in any codebox.** Hue is a cosine palette from `cos phi = Re A / |A|` and `sin phi = Im A / |A|` with the angle-addition formulas: `rgb_j = 0.5 + 0.5 cos(phi - j * 2 pi / 3)`; `|A|` guarded as `max(|A|, 1e-6)`. `twist` n multiplies the phase by repeated complex multiplication of `(cos, sin)` | `jit-gen-codebox` rule 11: runtime `atan2(0, 0)` returns NaN on the GPU and a `mix` guard cannot clear it (SKILL.md lines 76 and 272, grepped). Cores are exactly where `A` is near 0. The cosine palette is the same hue wheel (120 degrees apart) but not exactly HSV saturation-1 colors [derived]; the spike gallery used HSV. Luma `|A|` also hides the core's undefined hue | Matt wants exact HSV: use `atan2(y, x + 1e-7)` per the skill, with the NaN bench row of task T033 |
| **D13** | Mapping a complex field onto the DFT chain | Pack `A` as **R = Re A, G = Im A**. The forward template passes accept it unchanged; the spectral stage multiplies by a complex factor; the last inverse stage needs a variant that keeps **(acc0, acc1) / N** instead of the real part only. f_cgl gets its **own `gen_dft.py`** (an option on the template, default unchanged), so `f_ks` and `f_vf_fluid` do not change and `f_ks`'s drift stays 0 | [code] `codebox_dft_fx.gen`: R,G = Re,Im of field 1 and B,A of field 2, four accumulators computed unconditionally, so a complex field costs no more per pass than `f_ks`'s one real field **(inferred for the GPU)**. [code] `codebox_dft_ix.gen` keeps only the real parts (`out1 = vec(ru, 0, rv, 0)`): this is the one stage that cannot be reused. **Not read:** `src/f_vf_fluid/` codeboxes and `docs/f-reference/f_vf_fluid.md` (a grep of the doc for packing text found nothing; `f_ks`'s headers say the DFT is generated from fluid's template, so the shape is the same) | The bench shows the keep-complex variant diverges from the mirror |
| **D14** | Reference frame | Evolve in the frame **co-rotating with the uniform state**: `A = B exp(-i c3 t)`, so the linear term gains `i c3`: `B_t = (1 + i c3) B + (1 + i c1) lap B - (1 + i c3)|B|^2 B`. Spectral factor per bin: `exp((1 - k^2) dt) * (cos th + i sin th)` with `th = (c3 - c1 k^2) dt` | [derived, not run; Phase 0 tests it against the spike's lab-frame integrator] In the lab frame the uniform state `|A| = 1` rotates at angular speed `c3`: at c3 = -1, dt = 0.1, 60 fps that is 0.1 rad per frame, a full hue cycle in about a second, so the whole picture would strobe through hue. The change of variables is an exact gauge: amplitudes, defects and dynamics are identical; only a global phase differs. It is free (it sits in the factor the spectral stage already computes) | The mirror test finds the frames differ in more than a global phase |
| **D15** | Splitting scheme | **Merged Strang**: per frame, linear step by the full `dt`, then the exact per-texel cubic step by `dt` (one transform pair per frame, as `f_ks`). The displayed state is the Strang scheme's mid-step state | [derived] Strang `L(h) N(dt) L(h)` repeated has `L(h) L(h) = L(dt)` between the cubic steps; the merged scheme is the same sequence with the end half-steps moved, so it keeps second order **for the Strang state `X = L(h) P`; the carried and displayed `P` has an O(dt) amplitude offset (`|P| = |X| e^(-dt/2)` at the uniform state), handled by D15a**. Spike used Strang with a transform pair per half step (`make_stepper`); doing that on the GPU would double the DFT passes (inferred cost, about 2x). A Phase 0 test checks the equivalence in float64 | The equivalence test fails |
| **D15a** | **Carried-state amplitude offset (new, from Phase 0)**: CONFIRMED (Matt, 2026-11-27, in chat: "go with D15a") | **Scale the readout by `e^(dt/2)`** (decided as recommended): both encode stages multiply `A` by `exp(0.5 * dt)` (a Param `dt` on `enc` and `encv`) before the look, the vecfield and the gradient | [derived and tested T015] The merged scheme carries `P = X e^(-dt/2)` at the uniform state, so the picture is about 5% dim at dt 0.1 and 10% at dt 0.2: `rate` would also dim the look and shrink the vecfield. [tested, tolerance loose] A global gain `e^(dt/2)` makes the offset 0.0001 in a PT field (raw 0.049) and 0.013 in a DT field (raw 0.031), mean absolute error of `|A|` against the Strang readout. Alternatives: accept the dimming; or add a half-step linear readout (one more transform pair, about double the DFT cost, inferred) | A bench look shows the gain is wrong in DT |
| **D16** | Float32, containment, self-heal | float32 state. Containment in the `nl` stage: non-finite becomes 0, `Re` and `Im` clamped to +-4 (backstop; `|A|` is bounded near 1 by the cubic term). **Self-heal as `f_ks`**: a feedback texel that is exactly `(0, 0)` is reseeded from the noise | [spike] `|A|` stayed bounded in all 308 runs and none diverged (float64). `A = 0` is an *unstable* fixed point here (growth rate +1), unlike KS's `u = 0`, but an exactly-zero state (a fresh module, a GL context rebuilt by a window-mode change, [code] the `f_ks` pass stage comment) never leaves it in exact arithmetic, so the same heal is cheap insurance. The clamp +-4 is a guess above the Gaussian seed's tails (inferred) | The bench shows the clamp is ever active in normal running (then the bound is wrong) |
| **D17** | Mean mode | **Not zeroed** (no DC special case) | [spike] never zeroed in 308 runs; the cubic term kept `|A|` bounded, no drift or NaN. Differs from `f_ks`, whose spectral stage zeroes k = 0 | A long GPU soak drifts |
| **D18** | Bypass | `bypass_mode: "param"`, `Param bypass_gate` on the two encode stages, never native `@bypass`. Look outlet: black, A = 1 (the `f_ks` and `f_chladni` generator convention, decided by Matt for `f_ks` on 2026-10-21 per its T011). Vecfield outlet: the zero vector `(0.5, 0.5, 0.5, 1)`. Solver keeps running underneath | Per-outlet neutral values, `f_solver_outlets.md` "Practical constraints"; `BYPASS_EXPECT` row needed in `tests/contracts/bench_modules.py` | Matt wants the vecfield bypass to be something else |
| **D19** | Output size | Solver stages at a fixed 256 x 256 `@adapt 0`; the two encode stages follow the render size via `r dim` and `@adapt 0` (the `f_ks` pattern [code]) with a periodic bilinear upsample of **A (both components)** before the look map | Upsampling A, not the already-mapped color, avoids hue seams at the phase wrap. The `f_ks` doc says render-size following "needs a live look" (its T022): the same check is owed here | The live look finds the output not following the render size |
| **D20** | Cost target | **Set 2026-11-27 (Matt, in chat, "that's fine", on the first measured figure of about 3.5 ms per frame for the chain at 256 squared, an upper bound, `tests/logs/20261127-161354-bench.log`): the target is about 3.5 ms per frame; revisit if the Gradient view or the vecfield outlet add measurable cost (T053).** Earlier text: not set, a gate, to be set after the first bench. Orientation only [inferred, nothing measured]: `f_ks` is 2.39 ms per frame at 256 squared for the chain (DFT passes about 0.5 ms each); CGLE has the same stages, two encode stages instead of one, so a first guess is 2.4 to 3 ms if the complex field does not slow the passes. The spike's 4 ms upper figure assumed the passes double; the code read says they should not | The first bench |
| **D21** | Menu category | Same category as `f_ks`; `G-menu` is provisional (open in `.specify/gates.md`). Where `f_ks` sits was not read: tasks T009 and T051 check `src/f_modules/menu.py` | n/a | `G-menu` lands elsewhere |
| **D22** | Real GL as a second mode (note thread 2) | **Not v1**, not specced | Untested: the real-valued GL was never run [spike]. Needs its own look | The spike extension in T006 is extended to run it |

---

## User Stories

### User Story 1 - A living spiral and defect pattern that never settles (Priority: P1)

A performer drops `f_cgl` into a patch with nothing connected. After load it fills with colored
spiral waves and point defects that keep nucleating and annihilating, and `c1` and `eps` move it
between calm, rotating spirals and dense defect turbulence.

**Why this priority**: the module's reason to exist, and the regime a "never settles" demo needs.

**Independent Test**: from the Noise seed at a defect-turbulence setting, run a few hundred
frames: the defect count stays above zero and changes repeatedly; `|A|` has near-zero cores.

**Verify**: test: `tests/modules/cgl/test_cgl.py` (NumPy mirror: defect-turbulence spot points, equal + and - counts, the c1 = 0 conjugation symmetry); bench: `tests/modules/cgl/bench_cgl.py` and `bench_cgl_module.py` (GPU against the mirror, the real patcher seeds and evolves); manual: Matt looks (tier 3). None of these files exists yet.

**Acceptance Scenarios**:
1. **Given** the Noise seed and a setting the spike labeled sustained defect turbulence, **When** the mirror runs the last 25% of a T = 600 run, **Then** defects are present and the total count changes at least 3 times in the window (the spike's own label rule).
2. **Given** any run, **When** defects are counted by the winding sum over each 2x2 plaquette, **Then** the + and - counts are equal at every sample (the spike observed this in all 308 runs; a periodic box has zero net winding).
3. **Given** the patcher is loaded, **When** a few seconds pass with nothing connected, **Then** the look outlet is not flat (std well above 0) and keeps changing; **Given** `reset`, **Then** the pattern restarts as a new one (a new `salt`).

---

### User Story 2 - A KS-like phase-turbulence texture with a hue output (Priority: P1)

With the Uniform seed and `eps` just below 0, the field grows a smooth-amplitude, chaotic phase
pattern, a close relative of `f_ks` that carries a hue.

**Why this priority**: it links the new module to the shipped one (the note's "parent of KS" claim) and gives the calm, no-defect look.

**Independent Test**: from the Uniform seed at a spike PT point, defects stay at zero while `act` (rms change of `|A|` over 50 time units over mean `|A|`) is above 2e-3.

**Verify**: test: mirror PT spot point (zero defects in every sample, mean `|A|` 0.97 to 1.00, `act` above 2e-3) and the phase-equation-to-KS comparison at one or more of the spike's five points (rms wavenumber ratio and gradient-squared ratio within the spike's 10 to 20 percent band); bench: GPU statistics against the mirror; manual: Matt looks at PT with the Gradient view.

**Acceptance Scenarios**:
1. **Given** Uniform, c1 = 1 and eps = -0.2 (c3 = -1.2), **When** the mirror runs T = 600, **Then** zero defects at every sample, mean `|A|` 0.97 to 1.00, `act` above 2e-3 (spike: PT at eps -0.2 to -0.3, c1 = 1).
2. **Given** Uniform and `eps >= 0` at c1 = 1 to 4, **When** run to T = 600, **Then** the field stays uniform (spike, all points `eps >= 0`).
3. **Given** the Noise seed at the same `c1`, `eps`, **When** run, **Then** defects appear (the PT-only-from-smooth-start finding), which the doc states.

---

### User Story 3 - A look that shows the structure (Priority: P1)

A `view` menu chooses Hue+Luma, Phase, Amplitude or Gradient so every regime has a look that
shows its structure, including PT, where plain hue and amplitude are nearly flat.

**Why this priority**: [spike] the PT gallery frame is a narrow blue band in Hue+Luma and `|A|` is 0.9 to 1.0; without Gradient and `twist` the calm regime looks dead.

**Independent Test**: each view equals its closed form on a constructed field (plane wave, a single vortex, a constant).

**Verify**: test: mirror closed forms: cosine palette `0.5 + 0.5 cos(phi - j 2 pi / 3)`; Amplitude `|A|`; Gradient of a plane wave `a^2 sin(k dx) / dx` for central differences; the singular case `A = 0` gives finite output; bench: `enc` stage against the mirror at render sizes other than 256; manual: Matt looks at each view on PT and DT.

**Acceptance Scenarios**:
1. **Given** a uniform `A` of phase `phi`, **When** `view` is Hue+Luma, **Then** the color equals the cosine palette at `phi` times `|A|`.
2. **Given** `A = 0` at a texel, **When** any view runs, **Then** the output is finite (no NaN from the phase).
3. **Given** `twist` 3, **When** a field has phase range `Dphi`, **Then** the hue range is `3 Dphi`.

---

### User Story 4 - The complex field as a vecfield (Priority: P2)

Outlet 1 delivers `A` as a vecfield, so `f_vf_warp`, `f_vf_advect` and other consumers can use a
swirl field with zeros at the cores.

**Why this priority**: the library's "one solver, several outlets" idea (`f_solver_outlets.md`); not needed for the demo-source job.

**Independent Test**: `A = (0.6, -0.3)` encodes to `(0.8, 0.35)`; `A = 0` encodes to exactly `(0.5, 0.5)`; components above 1 clamp.

**Verify**: test: mirror closed forms; bench: GPU against the mirror; contract bench `BYPASS_EXPECT` row for outlet 2 (zero vector); manual: Matt patches it into a consumer and looks.

**Acceptance Scenarios**:
1. **Given** a field, **When** outlet 1 is read, **Then** R,G equal `0.5 + 0.5 clamp(Re A, Im A)`, B = 0.5, A = 1.
2. **Given** bypass, **When** read, **Then** outlet 1 is `(0.5, 0.5, 0.5, 1)` and outlet 0 black A = 1.

---

### User Story 5 - Generator conventions: sizing, reset, bypass, safety (Priority: P1)

The module follows the library's generator rules: output follows the render size, `reset` works
three ways, bypass is a gate and the solver stays finite for every dial value.

**Why this priority**: needed for any use in a chain; the failure modes of a feedback solver (NaN, a lost state) are silent otherwise.

**Independent Test**: a sweep of every dial extreme from both seeds for several hundred frames yields no non-finite texel and `|A|` inside the containment bound.

**Verify**: test: mirror boundedness sweep (`c1` and `eps` dial extremes including the `c3` clamp, both seeds); contract bench `tests/contracts/bench_modules.py` -> outlets, size, bypass rows; bench: `bench_cgl_module.py` (seeds on load, evolves).

**Acceptance Scenarios**:
1. **Given** any `c1`, `eps`, `rate`, `scale`, **When** run from either seed, **Then** no non-finite texel.
2. **Given** the feedback state is exactly zero, **When** a frame runs, **Then** the self-heal reseeds it.
3. **Given** the render size differs from 256, **When** run, **Then** both outlets are render-size textures.

---

### User Story 6 - Texture seed (Priority: P3, not v1); the defect-marks half is CLOSED, answered by `f_singularities` (Matt, 2026-11-29)

An image seeds the field (luma to amplitude, hue to phase). (This story also had a marks outlet that flags defect cores. Matt closed that half on 2026-11-29 as answered by the separate `f_singularities` module; the Texture seed half stays open and unbuilt.)

**Why this priority**: untested ideas (note thread 4; D8, D11); listed so the design leaves room (a `seed` menu slot, a spare outlet position).

**Verify**: none yet (P3, not in v1).

**Acceptance Scenarios**:
1. **Given** a texture, **When** seeded, **Then** the field starts as the image and evolves.
2. ~~**Given** a defect-turbulence frame, **When** the marks outlet is read, **Then** it marks cores found by the winding sum.~~ Closed 2026-11-29: `f_singularities` does this (`.specify/stable/f_singularities/`).

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST be a pure generator: no required inlet; one control inlet (messages and the draw bang), as `f_ks` (D8).
- **FR-002**: Each frame MUST advance the field exactly once: the spectral step with factor `exp((1 - k^2) dt) * exp(i (c3 - c1 k^2) dt)` per bin, then the exact per-texel cubic step `A <- A / sqrt(1 + 2|A|^2 dt) * exp(-i (c3 / 2) ln(1 + 2|A|^2 dt))` (D14, D15; the cubic step is the spike's `make_stepper`).
- **FR-003**: `c3` MUST be derived as `(eps - 1) / c1` and clamped to [-3, 2]; it MUST NOT be a dial (D2, D3).
- **FR-004**: The k = 0 bin MUST NOT be zeroed (D17).
- **FR-005**: The solver MUST run at 256 x 256 float32 on a periodic domain of size `scale`, with the complex field packed R = Re, G = Im (D4, D13).
- **FR-006**: `reset`, a `reset` message and load MUST reseed from the selected seed (Noise or Uniform), each reset with a new `salt` (D6, D7).
- **FR-007**: The module MUST NOT use `atan2`; hue MUST be the cosine palette of D12 with `|A|` guarded.
- **FR-008**: `view` MUST offer Hue+Luma, Phase, Amplitude, Gradient; `twist` 1 to 4 and `gain` MUST act as specified in D9 and D12.
- **FR-009**: Outlet 0 MUST be the look (float32 RGBA, A = 1) and outlet 1 `A` as a vecfield per `f_vecfield_type.md` (D10).
- **FR-010**: Bypass MUST be a codebox `bypass_gate` Param (never native `@bypass`): outlet 0 black A = 1, outlet 1 `(0.5, 0.5, 0.5, 1)`; the solver MUST keep running (D18).
- **FR-011**: The `nl` stage MUST contain non-finite values and clamp the components; a feedback texel of exactly `(0, 0)` MUST be reseeded (D16).
- **FR-012**: Both encode stages MUST follow the render size with a periodic bilinear upsample of both components of `A` (D19), and MUST scale `A` by `exp(0.5 * dt)` (a Param `dt` on each) before any view or the vecfield encode (D15a).
- **FR-013**: The module MUST be built from `src/f_cgl/definition.py` by `build/build_patcher.py`, registered in `src/f_modules/menu.py` (D21), with a README Patches row (110 characters) and a `demo_cgl` `unbuilt` stub row in `## Demos` (CLAUDE.md).
- **FR-014**: The module MUST change nothing under `src/f_ks/`, `src/f_vf_fluid/`, their docs, tests or drift baselines (D13).

### Non-Functional Requirements

- **NF-001**: The mirror MUST reproduce the spike's observed numbers (linear growth rate, equal defect counts, regime labels at the named points) within the tolerances recorded in `tests/modules/cgl/test_cgl.py`; the tolerances start at the spike's observed spreads and are recorded at the first run.
- **NF-002**: The shipped codeboxes MUST match the mirror on the bench stage by stage (spec, cubic, encodes); a long run compares statistics, not pixels (chaos, as `f_ks`).
- **NF-003**: Cost per frame at 256 squared MUST be measured on the bench, chain total and per stage, and the target set from it (D20). Each bench run needs Matt's go.
- **NF-004**: `docs/f-reference/f_cgl.md` MUST state the regime map in (c1, eps) with its source, the seed dependence, the `c3` clamp and the co-rotating frame, with every claim tagged observed or inferred.

---

## Success Criteria

1. The mirror reproduces the spike's linear check (growth rates against the closed-form eigenvalue, spike worst error 7e-5), equal + and - defect counts at every sample, and the named PT and DT spot points (test log path recorded).
2. The merged scheme equals the Strang mid-step state to float64 roundoff, and the co-rotating frame equals the lab frame up to a global phase `exp(-i c3 t)` (Phase 0 tests).
3. For every dial extreme and both seeds, no non-finite texel and `|A|` inside the clamp (mirror, then bench).
4. GPU stages match the mirror within the tolerance recorded at the first bench (log path); cost per frame is reported and a target set (D20).
5. Matt, live: Hue+Luma at default shows moving colored spirals and defects with no hue strobing; the PT setting from the Uniform seed reads as a KS-like texture; the vecfield outlet drives a consumer. Recorded with the date.

---

## Edge Cases

- **Uniform seed with `eps >= 0`**: the field stays uniform, in the co-rotating frame a static image (flat color); [spike] observed. The doc says so; it is not a bug.
- **Uniform seed near the line** (`eps` -0.1 to -0.3): slow to grow, over 1000 time units at some `c1` ([spike]); looks dead for a long time after reset.
- **Noise seed on the stable side**: bistable with the uniform state; the same point can be lively from Noise and flat from Uniform ([spike]).
- **Weak end is seed-dependent**: 48 of 60 coarse points gave the same label for both seeds; frozen or slow spirals depend on the seed ([spike]).
- **`c3` clamped**: at low `c1` and negative `eps` the effective `eps` is above the dial value (D3).
- **`A = 0` at a core**: hue undefined; the guard keeps the output finite and luma hides it; the vecfield there is exactly neutral.
- **Defect count and cost with `scale`**: more cells at larger `L`; no defect-count-dependent cost expected (the solver is fixed-size, inferred).
- **GL context rebuilt** (window mode change): state lost; the self-heal reseeds, as `f_ks`.
- **Very large `rate`**: accuracy degrades before stability does (derived); the dial ends at the tested value (D5).

---

## Out of Scope

- A texture or pin inlet, a Texture seed (D8, User Story 6). (The defect-marks outlet, D11, is closed: answered by `f_singularities`, 2026-11-29.)
- Real GL, Swift-Hohenberg and Stuart-Landau lattice modes (note threads 2, 3, 7); audio tie-in (thread 8).
- Any change to `f_ks`, `f_vf_fluid` or their generated DFT stages (FR-014).
- Substeps, a 128 squared fallback grid, higher grid sizes.
- Any `src/` or `package/` file in this spec's own change.

---

## Provenance and verification state

- Design: Claude, offline, 2026-11-27, from the spike's observations. The equation matches the Wikipedia "Ginzburg-Landau equation" page with `c1` = alpha and `c3` = beta (per `ideas/f_cgl.md`, checked 2026-11-27 via a fetch subagent). The literature (Aranson and Kramer; Kuramoto) was **not** consulted: regime ordering and the KS limit are the spike's numbers.
- **Read offline by Claude, 2026-11-27:** `ideas/f_cgl.md` (whole), `ideas/f_cgl_spike.py` (whole), `ideas/f_solver_outlets.md`, `docs/f-reference/pattern_formation_orientation.md`, `docs/f-reference/f_ks.md`, `src/f_ks/definition.py` and all codeboxes (`seed`, `pass`, `dft_fx/fy/iy/ix`, `spec`, `nl`, `enc`), `.specify/stable/f_ks/tasks.md` (spec.md only grepped), `.specify/f_vf_resonate/{spec,plan,tasks}.md`, `docs/f-reference/f_vecfield_type.md` (encoding section), `jit-gen-codebox` (`atan2` lines, grepped).
- **Not read:** `src/f_vf_fluid/` and its doc; `docs/f-reference/module-inventory.md` beyond the `f_ks` rows; `src/f_modules/menu.py`; `.specify/stable/f_dynamics/` (shape only, listed in the brief, not opened); `jit-gen-codebox` `references/numerics-and-limits.md` beyond the grep (trig precision for large angles is a Phase 1 read); `.specify/gates.md` beyond the grepped rows. The `f_nematic` kit is another session's and was not touched.
- **Derived, not run:** the co-rotating frame (D14), the merged Strang equivalence (D15), the phase-current gradient (D9), the cosine palette (D12), the vecfield encoding of `A` (D10). Each has a Phase 0 test. **Tested 2026-11-27 (Claude, offline, float64 and float32 mirror, `tests/modules/cgl/test_cgl.py` 26/26, log `tests/logs/20261127-151749-offline.log`):** D14, the merged-equals-Strang-mid-step core of D15, the palette, the plane-wave current and the vecfield encode held; the fixed point of the uniform state is at `sqrt(sinh(dt)/dt)`, not 1, and the carried state is offset (D15a). **Slow set run 2026-11-27 (same session, Matt's go): 30/30, log `tests/logs/20261127-152150-offline.log`:** PT spot point (mean `|A|` 0.9996, `act` 0.0078, zero defects), DT spot points and (0, +-2) counts 58 to 60, merged vs Strang statistics (37.0 vs 38.6 defects, mean `|A|` 0.793 vs 0.792), and the KS link at (2, -0.6) (rescaled gradient-squared ratio 0.810, wavenumber ratio 0.930, zero defects; the spike's bands were 0.78 to 0.84 and 0.92 to 0.94). The weak-end point (1, -0.5) is seed-dependent: seed 1 gives 'still evolving' and seed 2 sustained, in the spike's own `run()` as well.
- **Observed offline by Claude (not Matt live):** everything tagged [spike], from NumPy runs at N = 128, L = 100, dt 0.1 (0.2 for the KS comparison), float64, T up to 2000; raw runs were in a gitignored `scratch/experiments/cgle_spike/` and are not in this checkout. **Inferred for the GPU:** every cost figure and the claim that a complex field costs the same per DFT pass as one real field.
- Nothing was run in Max, nothing on the GPU, no test run for this kit.
