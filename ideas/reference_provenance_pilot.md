# Reference provenance pilot: three modules read as a skeptical user

_2026-12-11. Claude, offline, at Matt's request ("how we arrived at the techniques we used"). Status: 🔵 pilot; nothing was run or opened in Max. Format is for Matt to react to before the pass is scaled to the other ~75 modules._

**What was read, in full:** for `f_ks`: `docs/f-reference/f_ks.md`, `.specify/stable/f_ks/{spec,tasks}.md`, `ideas/ceyron_simulation_scripts_notes.md` section 3, the `nl`, `spec` and `pass` codeboxes, the header of `tests/records/spike_ks_ceiling_vs_L.py`. `f_ks` has no helpfile. For `f_halftone`: `docs/f-reference/f_halftone.md`, its helpfile text, and the gate and measurement lines of `.specify/stable/f_halftone/tasks.md`. For `f_vf_fieldmap`: `docs/f-reference/f_vf_fieldmap.md`, its helpfile text, and the decisions in its spec and plan. **Not read:** the test code itself, the other codeboxes, the rest of the three tasks files.

The lens: for each claim, where did it come from, what shows it is true, and what would a curious person still ask.

---

## f_ks (Kuramoto-Sivashinsky generator)

**Technique.** Exact per-bin linear step, explicit real-space nonlinearity, DC bin zeroed, one step per frame, N = 256 float32.

**Where it came from.** A notebook from Ceyron's simulation-scripts repo, of which only the **intro cell** was read (`ceyron_simulation_scripts_notes.md`, "Files actually read this pass"). The method is Claude's own, from a NumPy spike (`spike_ks_stability.py`, 2026-10-12) that showed real-space finite differences need about 2,000 substeps per frame, and that reusing `f_vf_fluid`'s spectral stage shape works. That is a well-recorded reason for the choice. The notebook's own solver (ETDRK) was not adopted.

**What backs it.** NumPy mirror (17 tests, closed forms for the single-mode rate, mean after the nonlinear step and the u = 0 fixed point; mutants 27/30 with 3 unreviewed survivors); GPU against mirror (spec stage 7.8e-8, 100 frames 2.3e-6). The mean drift that makes DC zeroing mandatory was measured (-0.2 to -15 over 200 steps).

**A skeptic would still ask.**
1. **Is it really KS dynamics?** The checks are closed forms and self-consistency. No comparison against the notebook's own solver or a known statistic (for example the dominant wavelength, 2π√2 ≈ 8.9 domain units from the linear rate K2 − K2²) is recorded. First-order splitting error is not quantified. For a visual module this may not matter, but the docs call it Kuramoto-Sivashinsky without saying so.
2. **The stability ceiling has four different figures.** The notes say the simple scheme "holds dt ~0.076" (600-step soak). The `scale` row says 0.075 held "up to 100" (a spike of **500 frames, one seed**). The `rate` row says "0.075 diverged". The Notes bullet says the smallest failure at N = 256 was 0.09375 (2 seeds, 2,000 frames). The first two and the last agree with each other; the `rate` row does not.
3. **"No setting blows the solver up."** The dial tops out at 0.0625, the largest rung that survived 2 seeds × 2,000 frames. The 10,000-frame soaks at N = 256 were run at **0.03125**, half the dial's top (`tasks.md` T004). The module also has a ±100 clamp and a NaN zap, which stop a divergence from reaching the outlet but would not stop it looking wrong.
4. **Why is the ceiling roughly the same from N = 64 to N = 256?** Recorded (T004: "DX did not matter") but not explained. The tighter follow-up (`ks-limits-2`) was queued and has no recorded result.
5. **Resolution.** 256² against 128² cost in a real Vsynth patch (T006) was never run.

**Doc and helpfile issues.**
- No helpfile exists, yet T040 ("Reference doc, helpfile, menu, README row, final name") is ticked as passing "no details given".
- The reference doc (2026-10-22) says output mapping, `rate` default and warm-up are still open. `tasks.md` closed them 2026-10-31 after Matt's live look.
- "The library's only generator with memory and chaos" is stale: `f_cgl`, `f_nematic` and `f_wc` exist.
- The doc and the spec disagree on `rate` (doc: it is `dt`; spec: a multiplier with an internal clamp); the doc says it follows the shipped module, and the spec's header still says "Draft — not yet built".

---

## f_halftone

**Technique.** Amplitude-modulated screening: rotated lattice per plate, area-preserving spot function, plus Bayer, blue-noise and random dithers.

**Where it came from.** Classical practice. The doc says outright that the code was written "from these ideas, not taken from an implementation", cites Bayer (1973) and Ulichney (1993), and says the round-dot area function A(r) was derived in development. That is the clearest provenance statement of the three modules.

**What backs it.** Mirror tests (20 + 11 + 6 + 9), A(r) against Monte Carlo within 4e-3 with the ends exact, GPU against mirror 20/20, and several live looks by Matt.

**A skeptic would still ask.**
1. **The defaults came from Claude and were confirmed in bulk.** Angles 15/75/45, pitch, softness and the per-cell read were Claude's recommendations (`G-print-prelim`). Matt's confirmation was a single "confirm all" gate sweep (2026-11-14). The docs name no source for 15/75/45 (they match the classic CMYK angles for C, M and K). The reasoning "30 degrees apart to limit moire" holds only because screens repeat every 90 degrees.
2. **The 10-pixel pitch floor is a judgment, not a limit.** The doc shows the area law degrading below it (8% at 3 pixels, GPU and mirror agree) but `tasks.md` T007 calls about 10 texels "the floor Matt accepted".
3. **Tone is not converted to linear light.** The maths runs on display-encoded values, so "inked area equals the tone" is true for the encoded value. That is deferred (`G-linear-light`), and the helpfile does not mention it.
4. **The live looks are not itemized.** "Every live look passed" lists looks by task ID. What was seen is not recorded.
5. **Cost.** Dot at jitter 1 was never measured (bench "busy" twice); 4K is unresolved.

**Doc and helpfile issues.** The helpfile's references line sends the reader to `docs/f-reference/f_halftone.md` for full citations; that path is not shipped in the package (see below).

---

## f_vf_fieldmap

**Technique.** Central-difference gradient of Rec. 601 luma, with `gain`, `scale` (step size), `rotate` and `thresh`.

**Where it came from.** The helpfile says "classical technique, no single external source". The plan (ADR 1, 2026-06) lists forward difference, central difference and a 5-point stencil as considered and chooses central for its symmetry and exact zero on flat input.

**What backs it.** The reasoning in ADR 1 and a working chain (`jit.gl.bfg → fieldmap → f_caustic`) in the spec's acceptance. I found no mirror, bench or measurement record in what I read.

**A skeptic would still ask.**
1. **Why not Sobel or Scharr?** Neither is mentioned in the spec or plan, although they are standard for noise robustness and isotropy, and `jit.sobel` exists. `scale` already acts as a coarse derivative width, which may be the answer, but it is not stated.
2. **Where do the calibration numbers come from?** The default `gain` of 4.0 is justified in ADR 3 by an expectation ("expect RG values roughly 0.3–0.7"). The Calibration table (simplex 4.0, fbm 0.1 and so on) has no source note.
3. **The doc says "no auto-normalization"** and also describes dividing the vector by `max(|gx|,|gy|,1)` when it exceeds 1. That is a soft cap, not normalization, but the wording invites confusion.

**Doc and helpfile issues.**
- The reference doc labels its claims well: the no-input behavior is "inferred, not run", and the energy-survival numbers for `f_vf_fluid` are a "NumPy estimate, not run in Max". The **helpfile drops those labels**: "Rotate 90 turns it along the contours, which Fluid needs" is stated as fact.
- The helpfile lists `scale` from −0.05 to 0.05, but the reference doc says negative values sample outside the texture and wrap (`G-edge-wrap`).

---

## Patterns across the three

1. **Methods are well sourced and checked.** Standard technique, a NumPy mirror against closed forms, then GPU against mirror. Evidence is usually labeled "inferred" or "not run in Max". That is the strong part.
2. **Defaults and ranges are weaker.** They rest on Matt's live looks (often unitemized) or Claude's recommendation plus a blanket confirmation. A skeptic asking "why this default?" will often find "Matt looked and it was fine".
3. **Reference docs freeze.** They are written once, from sources at a date. Open items (`f_ks`) stay open in the doc after the record closes them, and stale statements stay.
4. **Helpfiles and docs drift apart.** Helpfiles carry conclusions without the doc's evidence labels, and 57 of 64 helpfiles point to `docs/f-reference/...`, which an installed package does not contain (`package/docs` does not exist). For the class, that reference is a dead end.
5. **Disagreeing numbers.** `f_ks` shows how a figure can appear four ways across a spike, a note, a table and a task record. A curious user cannot tell which is current.

## Proposed format if scaled

For each module: technique, where it came from, what backs it, what a skeptic would still ask, doc and helpfile issues. Findings stay in one file per family. Fixes to the docs themselves are queued, not made, in `.specify/docs_refresh/tasks.md`.
