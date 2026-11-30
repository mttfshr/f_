# f_peaks_spike — can local maxima and minima of a scalar field be read out as clean objects?

_Working name `f_peaks` (plain words on purpose: `f_cores` showed that physics words read as jargon in a video menu). The name is Matt's call (gate D1 below)._

_Status: 🔵 spike plan, decisions D1 to D6 accepted 2026-11-29, tier 1 not started; written 2026-11-29 (Claude, offline, at Matt's go: "Start item 4, write the spec"). Nothing run, nothing built. This is item 4 of `ideas/cores_next_steps.md`, parked as `P-cores-sibling-reader` in `.specify/gates.md`; Matt reopened it this session. Format follows `ideas/f_defects_spike.md`._

## The question

`f_cores` reads one kind of object out of a field: the points where a signed 2-vector field winds. Does the same reader idea work for a **scalar** field: mark each local maximum (and, as the second channel, each local minimum) as an object, with a clean count, on the scalar fields this library already makes? The cases named in the next-steps note: droplets of `f_vf_ch` (its phase outlet), and blobs in a scalar made from `f_cgl`'s amplitude. Vorticity of `f_vf_fluid` is a third candidate **(from memory, not looked up; out of v1 until it is)**.

The risk is known in advance: a bare local-maximum test fires on every ripple, and on every flat top (ties). `f_cores` was easy because winding is topological, so noise does not create it. A maximum is not, so this spike is mostly about **what has to be added to a 3×3 comparison to make it trustworthy**, and whether that addition is cheap on the GPU.

## What already overlaps (checked 2026-11-29 offline; per `CLAUDE.md`)

- **f_ library** (`docs/f-reference/module-inventory.md`): nothing finds extrema of a scalar. `f_cores` finds windings of a 2-vector; `f_vf_seeds` places marks from a vecfield and takes an external mask; `f_vf_ch` outputs the phase as grey and never reports droplets as objects; `f_vf_vorticity` adds swirl back to a field, it does not read objects out.
- **jit.fx** (`docs/max-reference/jit_fx.md`, `jit_fx_vs_ideas.md`): `an.mean`, `an.min`, `an.max` give GLOBAL 1×1 values only; centroid and regional analysis are listed there as not covered. No local-extremum or blob object.
- **Vsynth** (`docs/vsynth-reference/module-inventory.md`, `patterns.md`): only audio peak followers (`peakamp~`) turn up in a search; nothing for image extrema.
- **Reusable from `f_cores`:** its downstream stages draw marks from a one-texel (plus, minus) mask in R and G, and its sum chain, readback and js turn a mask into count, bangs and rate. If a peaks detector writes maxima to R and minima to G, those stages should apply unchanged **(inferred from the definition's data flow, not tried)**.

## What to find out

1. **Agreement with a reference.** Define the reference object count per field by a method independent of the detector: a connected-component labelling of a superlevel set, one peak per component, swept over a few levels (a persistence-style reference). How often does each candidate detector (below) agree with it, per source and regime? Report missed, invented, and merged objects.
2. **Noise and ties.** How many spurious maxima does a bare strict 3×3 test (with a fixed tie rule) invent on each source? **Hypothesis to test, not a finding:** `f_vf_ch`'s phase should be close to flat inside a droplet (Cahn-Hilliard drives the bulk toward ±1), so the interior is a plateau and a bare test either misses droplets or fires on rounding noise. The spike measures this on real states.
3. **What fixes it, and what it costs.** Candidates, cheapest first:
   - **A.** strict 3×3 maximum with a half-open tie rule (the same idea as `f_cores`' half-open crossing convention) plus a **prominence** threshold (the peak must beat its eight neighbors by at least `p`);
   - **B.** a blur at the object scale, then candidate A (a blur module exists in the library; the spike measures how wide);
   - **C.** only if A and B fail: a peak of distance-to-edge for flat-topped blobs. Multi-pass and likely heavy, so it is a stop-and-ask, not part of v1 here.
4. **Count stability.** The count outlets drive bangs (`f_cores` outlets 3 and 4). A detector whose count flips by plus or minus one on noise would chatter. Measure, in each regime, the share of steps where the count changes against the share where the reference changes (the `f_cores` spike did this per step).
5. **Render size.** As for `f_cores` (input must be at the render size): does the detector run on a bilinearly upsampled field and give the same objects as on the solver grid? Counts and positions.
6. **Both signs.** Maxima in one channel, minima in the other: is the minima channel useful on these sources, or empty or redundant (`f_cgl` amplitude minima are exactly `f_cores`' cores, so they duplicate it there)?
7. **Output contract.** One inlet, R = the scalar (the gray a module already outputs, such as `f_vf_ch` outlet 0)? Which encoding range does each source emit, and does clamping (as in the D10 vecfield encode) flatten the very peaks being looked for? **Not read yet:** the exact range of `f_vf_ch` outlet 0 and of `f_cgl`'s Amplitude view; read `docs/f-reference/f_vf_ch.md` and `f_cgl.md` first.

## Proposed method (the f_ verification tiers)

- **Tier 1, NumPy** (offline, no Max, no API calls). Sources: `f_vf_ch` states from `tests/modules/vf_ch/vf_ch_mirror.py`; `f_cgl` states from `tests/modules/cgl/cgl_mirror.py` (as `tests/records/spike_defects.py` loaded them). Reuse its periodic-component helper (`blobs()` in `tests/records/spike_defects.py`) for the reference. Answers questions 1 to 6 and the range half of 7. Script: `tests/records/spike_peaks.py`, summaries to `scratch/experiments/peaks_spike/` (gitignored).
- **Tier 2, bench** (Max foreground, Matt's go, announce first), only if tier 1 passes stop rules 1 to 3. One scratch codebox (`tests/records/codebox_peaks_spike.gen`): eight neighbor reads, the tie rule, the prominence test; GPU against NumPy on every texel; cost with the amplified method (`bench-test-authoring` 9). Read `jit-gen-codebox` first.
- **Tier 3, live look**: Matt's. Do the marks sit on the droplets and the blobs, do they stay put frame to frame, and do the bangs chatter or track births and deaths of droplets?

## Stop rules (the numbers are my picks, not derived)

1. **If a bare 3×3 test already agrees** at roughly 0.9 precision and 0.9 recall on both sources, no blur or prominence is needed; the finding is that the reader is as cheap as the `f_cores` one.
2. **If no cheap candidate (A or B) reaches about 0.9 on `f_vf_ch`,** stop and say what the droplet object really is (a blob, not a peak), who decides, and that C would be the next idea. No stage is built.
3. **Cost (tier 2 only):** a detector pass above about 0.5 ms per frame at the solver grid is too heavy beside a 3 to 4 ms solver (the budget `f_defects_spike` used).
4. **Chatter:** if, in a settled regime, the count changes on more than about 10% of steps where the reference does not, the count outlets would be unusable from this detector: marks only, and say so.
5. **A merge is not a failure:** if the shared stages of `f_cores` apply unchanged, record that and stop; the module question is gate D2.

## Phase 0 gates (Matt decides; Claude's lean in each)

- **D1 Name.** Lean `f_peaks` as a working name. Matt picks before any build; the spike scripts can use it.
- **D2 Sibling or a mode of `f_cores`.** Matt's own question on the count was "why isn't this part of cores?", and the answer was to merge. Same question here: the downstream marks and count chain are shared; the input differs (a 2-vector against a scalar). Lean: decide after tier 1, because a `Source` menu (Field winding / Scalar peaks) on `f_cores` is plausible only if one inlet can carry both, and nothing here says so yet.
- **D3 Sources in v1.** Lean `f_vf_ch` phase (droplets) first, `f_cgl` amplitude second; vorticity only after it is looked up.
- **D4 Detector family.** Lean A, then B; C not in this spike.
- **D5 Tiers.** Lean tier 1 now; tier 2 only if the stop rules pass; tier 3 is Matt's.
- **D6 Stop rules.** Lean as above; Matt may move the 0.9, 0.5 ms and 10% picks.

## Decisions

**Matt, 2026-11-29 (chat: "Accept all"): D1 to D6 as leaned.** Working name `f_peaks`; D2 (sibling or a mode of `f_cores`) stays open until tier 1 reports; sources `f_vf_ch` phase first, `f_cgl` amplitude second; detector A then B; tier 1 NumPy next, tier 2 only if stop rules 1 to 3 pass; stop-rule numbers as written.

## Gate

`P-cores-sibling-reader` in `.specify/gates.md` is the parent row: reopened by Matt 2026-11-29; its tripwire (items 2 and 3 done) is also met. After the spike, the row either becomes a module spec (a new gates row for D1 and D2) or closes on stop rule 2.

## Related

[cores_next_steps.md](cores_next_steps.md), [field_object_bridge.md](field_object_bridge.md), [f_defects_spike.md](f_defects_spike.md) (the format this follows), `docs/f-reference/f_cores.md`, `docs/f-reference/f_vf_ch.md`, `docs/f-reference/f_cgl.md`, `docs/max-reference/jit_fx.md`.
