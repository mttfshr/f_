# Punchlist: built modules not yet in stable

_Written 2026-12-25 (Claude, offline) from each `tasks.md`, `gates.md` and a static `build/preflight.py` run per module. Nothing was opened in Max. Tick a line here and in the module's `tasks.md`; when a module's lines are all ticked, move it._

Rule (Matt, 2026-12-25): a module that waits only on a helpfile check moves now. Moved that day: `f_bitfield`, `f_ca`, `f_cgl`, `f_gs`, `f_particles`, `f_rulerow`, `f_vf_stamp`, `f_vf_vorticity`, `f_wave_field`, `f_weave`.

## A. One look in Max (Matt), then it moves

- [ ] **`f_sandpile`**: set Drop to Center and watch the pile grow (T008).
- [ ] **`f_substitution`**: let level step and speed run a few minutes; keep or change ranges and defaults (T010, T011).
- [ ] **`f_nematic`**: feel of the dials and `scale` at 1080p (T072); the schlieren outlet at a few `look` angles (T082); raw outlet into hatch, glyph, aniso blur and smooth (T081; the same patch serves section B).
  - [ ] Claude, needs Max: bench the dial extremes for bad values (T071).

## B. Tensor four: one session (gate `G-tensor-t3`)

Claude first, all four: provenance section and helpfile link (preflight RED), and tick the tasks already done.

- [ ] **`f_tf_smooth`**: the `release` default and ceiling; does it calm flicker on real video (T016, T017).
- [ ] **`f_tf_sharpen`**: dial 0 to 4 or bipolar (T016); keep the name (T017); raw against smoothed input (T018).
- [ ] **`f_tf_glyph`**: ellipse only, or cross and tick too (TG016); marks must not change when tensormap `strength` is swept (TG017, TG032); defaults (TG020).
- [ ] **`f_tf_aniso_blur`**: which kernel family (T015); strength, length and floor defaults (T018 to T020).

## C. A decision from Matt

- [ ] **`f_engrave`**: looks and helpfile passed. Is the Channels / Single plate toggle (T033a, T033b) wanted before stable, or parked? The preliminary gates (`G-print-prelim`) did not hold `f_halftone`.
- [ ] **`f_vf_lk`**: Matt called it "NOT stable" in July; the known gaps (fast motion, confidence outlet) are parked in `P-optflow`. Accept them as documented limits? Then Claude adds provenance (RED).

## D. Claude's work first

- [ ] **`f_chladni`**: helpfile crops the module, no provenance (both RED); `tasks.md` describes a superseded plan and needs reconciling. Audio companion is separate (`P-chladni-audio`).
- [ ] **`f_ks`**: has no helpfile, though T040 is ticked as if it did; write it. Then Matt: does the output follow the render size (T022).
- [ ] **`f_vf_repulse`**: provenance (RED); a bypass entry in the contract bench (T002) and a cost figure (T003), both need Max; Matt's build sign-off (spec).
- [ ] **`f_sirds`**: cost, and whether all 13 stages draw in step, never checked (T001); no contract bench entry (T002); source terms unsettled (`G-packaging`).
- [ ] **`f_vf_seeds`**: large rectangles in the mask at Priority 0.5 with a Vortex field, cause never found (`tasks.md`, "Reproduction"). Check whether it still happens, then fix. Tick the stale Phase 1 to 3 boxes.
- [ ] **`f_hue_processor`**: band drag and the number boxes disagree (T001, a real bug); helpfile crops the module and no provenance (RED).
- [ ] **`f_luma_processor`**, **`f_channel_grader`**: working, but have no `.specify/` folder to move. Provenance for both (RED), helpfile crop on luma (RED), then a short `tasks.md` straight into stable.

## Not candidates now

- Not heard yet, no helpfile: `f_a_decorrelate`, `f_a_purr`, `f_a_ripple`.
- Parked, refactoring or unfinished: `f_convolve` (`P-convolve`), `f_masonry` (`G-masonry`), `f_texrouter` (`G-drift`), `f_util_matrix_2` (draft), `f_chladni_audio` (`P-chladni-audio`), `f_search` (not seen in Max).
- Paused, left out: `.specify/paused/`.

## Helpfile looks still owed on the modules moved 2026-12-25

They do not hold anything: `f_bitfield`, `f_vf_stamp` (also its button outline and drawing), `f_vf_vorticity`, `f_weave`.
