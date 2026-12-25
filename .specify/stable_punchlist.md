# Punchlist: built modules not yet in stable

_Written 2026-12-25 (Claude, offline) from each `tasks.md`, `gates.md` and a static `build/preflight.py` run per module. Nothing was opened in Max. Tick a line here and in the module's `tasks.md`; when a module's lines are all ticked, move it._

Rule (Matt, 2026-12-25): a module that waits only on a helpfile check moves now. Moved that day: `f_bitfield`, `f_ca`, `f_cgl`, `f_gs`, `f_particles`, `f_rulerow`, `f_vf_stamp`, `f_vf_vorticity`, `f_wave_field`, `f_weave`.
Then, on Matt's "move all the quick look modules to stable, the defaults are fine": `f_nematic`, `f_sandpile`, `f_substitution`, `f_tf_aniso_blur`, `f_tf_glyph`, `f_tf_sharpen`, `f_tf_smooth`. Then `f_vf_lk`, its gaps accepted as limits (Matt).

## A. A decision from Matt

- [ ] **`f_engrave`**: looks and helpfile passed. Matt wants the plate toggle before stable (2026-12-25), but Revision 2 removed the channel plates it was written for. Built offline as Picture / Plate the same day (T033a). Shaders and Input menu built the same day (T033b). Benched the same day, 12/12. Next: Matt's live look. The preliminary gates (`G-print-prelim`) did not hold `f_halftone`.

## B. Claude's work first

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

## Still owed on the modules moved 2026-12-25

These do not hold anything.

- [ ] Helpfile looks (Matt): `f_bitfield`, `f_substitution`, `f_vf_stamp` (also its button outline and drawing), `f_vf_vorticity`, `f_weave`, and the four `f_tf_*`.
- [ ] README "⚠ Unverified" on the four `f_tf_*` rows: Matt's word to clear it.
- [ ] `f_nematic`: bench the dial extremes for bad values (T071; Claude, needs Max).
