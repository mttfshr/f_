# Spec: f_singularities

> **Superseded in part, 2026-11-29:** the density/count outlet this spec leaves out of v1 was built and merged into `f_singularities` as outlets 2 to 5 (floats and bangs); see `count/spec.md` and `count/tasks.md`. "Two outlets" below is the marks side only.

_Created: 2026-11-28 (Claude offline, with Matt)_
_Status: Built 2026-11-29 (`src/f_singularities/`); decisions D1 to D9 in `tasks.md`, numbers in its Record. The spike's scratch codebox and bench are in `tests/records/`._
_Origin: `ideas/field_object_bridge.md` section A (emergent objects), `ideas/f_defects_spike.md` (results 2026-11-28), commit `61678e6`._
_Renamed 2026-11-29 from `f_defects` to `f_cores` (Matt, chat: \"rename it to f_cores\"); see D1. The spike's own files keep their historical `defects` names (`ideas/f_defects_spike.md`, `tests/records/*defects*`)._

---

## Clarifications

### Resolved with Matt (2026-11-28)

- **Build it as a module** (chat: "yes built as a module").
- **One shared reader for several sources**, not a stage inside each source module. The spike's evidence: the identical detector was exact on `f_cgl` outlet 1 and on both `f_nematic` tensor outlets (`ideas/f_defects_spike.md`, "Result, second source").

### What the spike established (the evidence this spec rests on)

All offline by Claude with Matt's go on 2026-11-28 unless marked; nothing here was seen live. Numbers are from `tests/records/spike_defects.py`, `spike_defects_nematic.py` and `bench_defects_spike.py` (log `tests/logs/20261128-224456-bench.log`).

| Fact | Evidence |
|---|---|
| A crossing-count winding detector, no `atan2` (f_cgl D12), matched the wrapped-sum reference exactly | 0 missed, 0 invented, 0 flipped over 2528 `f_cgl` cores and 5660 `f_nematic` cores; net charge 0 in every sample |
| The same detector reads `f_cgl` outlet 1 (D10 encoding) and `f_nematic`'s packed and raw outlets | no per-source change; the packed R, G is already the angle-doubled field |
| A GPU pix stage matched NumPy texel for texel | 16 inputs: 12 real states, white noise (10,977 + / 10,977 −), uniform, a ± vortex pair on exact texel centers, a 1080 × 1920 input |
| Thresholding `\|A\|` or `\|q\|` is not a substitute in busy fields | `f_cgl` defect turbulence: about 1 blob in 5 carries no charge; `f_nematic` active regimes: about 1 in 4; cores merge in dense fields |
| The detector stage costs no more than the bench floor | upper bound 0.418 ms per pass at 256 × 256 (an empty pass reads 0.439); not resolved |
| Render-size input works with the plain 2 × 2 loop | counts equal the solver grid on `f_cgl`; up to +3% extra ± pairs in dense `f_nematic` (cause not examined) |

### Decided in Phase 0 (Matt accepted all recommendations on 2026-11-28, chat: "Accept all"; gates T001 to T007 in `tasks.md`)

- **D1 Name.** Accepted as `f_defects` 2026-11-28 (Claude's recommendation: it reads a complex field stored as a vecfield, a packed director tensor and any vecfield, so `f_vf_` and `f_tf_` would each mislead). **REOPENED and CHANGED to `f_cores` 2026-11-29 (Matt, chat: "rename it to f_cores")**: "defects" is the physics word and reads as glitches or damage in a video setting, and Matt could not tell what the helpfile digest meant. **CHANGED again to `f_singularities` 2026-12-05 (Matt, chat; see tasks.md).** Physics, and the `f_cgl` and `f_nematic` docs, still call these points defects.
- **D2 Input contract.** Recommend **one texture inlet that reads R, G as a signed 2-vector with 0.5 = zero**, the encoding `f_cgl` outlet 1, `f_nematic` outlet 1 (packed) and every f_vecfield share. The raw tensor outlet (a different packing, `c1 = B − R`, `c2 = (0.5 − G) · 4`) is not accepted in v1: patch the packed outlet.
- **D3 Outlets.** Recommend two in v1: **out0 marks** (white discs on black, luma, shaped to feed `f_vf_stamp`) and **out1 signed marks** (R = +1 charge, G = −1 charge, B = 0, for charge-dependent color or for a signed consumer). A **density outlet** (a 1×1 float, the defect count as a control) is Story 5, not v1: it needs a reduction chain nobody has built or measured here. Decide whether an outlet position is held for it.
- **D4 Mark size.** The detector's mark is ONE texel at the input's resolution, so seeing it needs a spread. Recommend `size` as a **fraction of the frame height** (the performer's unit; the same dial then looks the same at 256² and at 1080p), default about 1%, with a hard cap on the loop (16 texels each side) that is documented in the panel's range. The alternative, `size` in input texels, changes meaning with the render size.
- **D5 Mark shape and edge.** Recommend a **round disc with a soft edge** from an exact separable Euclidean distance (a horizontal pass finds each row's nearest mark, a vertical pass combines them: exact for the distance, two loops instead of one square one). A square mark (separable max) is cheaper and uglier.
- **D6 Charge filter.** Recommend a `charge` menu, **Both / Plus / Minus**: it costs nothing, and it is how a performer separates a nematic's +1/2 comet from its −1/2 partner.
- **D7 Bypass.** Recommend the **neutral on every outlet** (black with A = 1 on out0 and out1), declared as `("const", (0, 0, 0, 1), 1e-6)` in `BYPASS_EXPECT`, not an input passthrough: the outlets are not images of the input (the `f_tf_hatch` precedent).
- **D8 Empty and neutral input.** Not a gate. (Tier 1 confirmed the uniform and neutral cases, `tests/modules/singularities/test_singularities.py`; a plaquette with an exact zero vector has an undefined winding, see the Record in `tasks.md`.) A uniform field (any constant R, G, including `vs_black`'s all zeros that decodes to (−1, −1)) has no crossings, and a neutral vecfield (0.5, 0.5, exact zero vectors) has none either under the half-open rule *(inferred; closed-form test T009)*. So the detector needs no `src_vecfield` gate, unlike `f_vf_fluid`, which holds state. Confirm at Phase 1.
- **D9 Menu category.** Held by `G-menu`; decide at Phase 3. (Not part of the 2026-11-28 acceptance.)

---

## User Stories

### User Story 1 — Mark the cores of an `f_cgl` field (Priority: P1)

A performer patches `f_cgl` outlet 1 into `f_singularities`. Each spiral core shows as a mark, + and − distinguishable; they appear and vanish in pairs as the field evolves.

**Independent Test**: tier 1 closed forms (a single vortex gives one mark at the plaquette that holds it; the conjugate field flips every sign; a global phase rotation changes no count; a periodic roll rolls the marks; net charge is zero on a periodic grid) and tier 2 GPU against the mirror on the spike's `f_cgl` states.

**Acceptance Scenarios**:
1. **Given** a defect-turbulence `f_cgl` field, **Then** out1's R and G counts are equal (net charge 0) and equal the float64 winding reference.
2. **Given** a phase-turbulence field (no defects), **Then** out0 and out1 are black.

### User Story 2 — Mark the defects of an `f_nematic` field (Priority: P1)

The same module, packed outlet in, marks the ±1/2 defects; the `charge` menu isolates the +1/2 comets.

**Acceptance Scenarios**:
1. **Given** `f_nematic` outlet 1 and Charge = Plus, **Then** only +1/2 defects are marked.
2. **Given** an `f_nematic` field in its Kinem (analytic) source, **Then** the marks sit on the prescribed defects *(not tested: the spike used the mirror's Active solver only)*.

### User Story 3 — Mark the singular points of any vecfield (Priority: P2)

Patch a derived vecfield (`f_vf_lk` motion, `f_vf_vortex_multi`, a tensor bridge) and the marks show its zeros with their index (sources, sinks and centers wind +1, saddles −1).

**Why P2**: bridge-note open question 5. Matt's live look on a derived vecfield, 2026-11-28: "yes -- they're interesting" (the field was not recorded, and the marks' index meaning, sources and sinks +1 and saddles −1, was not checked).

### User Story 4 — Shape the marks (Priority: P2)

`size`, `soft` and `charge` shape out0 and out1 (D4 to D6).

### User Story 5 — A defect-count outlet (Priority: P3, not v1)

A 1×1 float, defect density, to drive other modules (D3). Needs a reduction chain; nothing in the library does a per-frame 1×1 reduction on the GPU here (the platform has `jit.fx.an.mean`, whose output is a 1×1 texture, per `docs/max-reference/jit_fx_vs_ideas.md`).

---

## Functional Requirements

- **FR-001** One texture inlet, read as R, G = 0.5 + 0.5 · (x, y); stateless, no feedback, no frame memory.
- **FR-002** The winding is counted around each 2 × 2 loop (this texel, the **next column**, the next row and column, the next row: counterclockwise in array coordinates, the order of `nematic_mirror.winding()`, so a plus mark is a +1/2 defect) as signed crossings of the positive real axis, half-open on y; **no `atan2`** anywhere in a codebox. The spike's scratch codebox used the opposite order; the shipped stage flips it (tasks T020, T023).
- **FR-003** Periodic: neighbors wrap, so a mark on the seam is found.
- **FR-004** out0 is a soft white disc mask at each mark; out1 is R = +1 charge, G = −1 charge, B = 0, A = 1 (D3).
- **FR-005** The module follows the RENDER size (`render_dim`; `dim` reads 1 in a live pix, so the frame size comes from `width` and `height` Params), and the input must be at the render size (the `f_` solver outlets are): a smaller input is read at the wrong pitch. The cap on mark size is documented.
- **FR-006** Bypass is the neutral on every outlet (D7), through `bypass_mode: "param"` and `Param bypass_gate`, never native `@bypass`.
- **FR-007** Non-finite input maps to no mark (`abs(x) < 1e30` guard; `NaN == NaN` is TRUE on this GPU, per `codebox_encv.gen`).

## Success Criteria

- GPU marks equal the mirror texel for texel on the spike's real states, white noise, a uniform field, a vortex pair and a render-size input (the spike already does this for the detector alone).
- Net charge zero on a periodic grid for every tested field.
- Cost: the detector stage at the solver grid under about 0.5 ms (spike: upper bound 0.418); the full chain's **resolved** per-frame cost at 256², 1080p, measured by amplification and recorded, with the target set by Matt afterwards.
- A live look (Matt): marks sit on the cores, appear and vanish in pairs, and `f_vf_stamp` fed from out0 does something worth keeping.

## Edge Cases

- An exact (0, 0) texel: the half-open convention decides it; the spike's test matched NumPy on one.
- Very dense or under-sampled fields: the detector was exact with 13.7% of plaquettes above π/2 per step; steps above π were not counted.
- A mark closer than `size` to another merges visually (a display matter, not a counting one).
- Marks are one texel before the spread, so an input at 256² gives marks 1/256 of the frame wide: `size` is what makes them visible.

## Out of Scope (v1)

- Tracking defect identity across frames (a CPU stage, unmeasured).
- The density outlet (Story 5) unless D3 says otherwise.
- The raw tensor outlet decode, and Texture seeds.
- Any change to `f_cgl` or `f_nematic`. `f_cgl` spec D11 (a defect-marks outlet, "not v1") stays as written; `f_singularities` is the answer to its tripwire, and Matt decides whether to close D11 and User Story 6 there.
- Any `src/` or `package/` file other than this module's own.

---

## Provenance and verification state

- Mirror, GPU and offline results above: **observed offline by Claude, 2026-11-28, with Matt's go**; the GPU numbers are the scratch codebox on the codebox bench, not the shipped patcher (none exists).
- **Inferred, not observed:** the spread stages (D4, D5) and everything about the chain's cost; D8's neutral-input claim; the dense-field overcount's cause; the module-level behavior on a derived vecfield (Story 3).
- **Live (Matt, 2026-11-28, in chat):** the marks sit on `f_cgl` cores and come in pairs; out0 into `f_vf_stamp` reads as worth keeping; a derived vecfield gave marks he found interesting (which one was not recorded); the panel is fine. **Also live (Matt, 2026-11-29):** on `f_nematic`, Charge = Plus marks travel farther than Charge = Minus marks (T032), as the offline mirror predicted (about 2.5 times).
