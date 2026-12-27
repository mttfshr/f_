---
theme: vector-field
status: concept
checked: 2026-12-27
summary: Ways to show off tensors besides hatch: polarized light, painterly smear, crossed strain stripes, brushed metal. Kept for later; none chosen.
axes: derived, field, signal-marks
---

# Other ways to show off tensors

_History: 2026-12-27, Matt noticed that we keep reaching for `f_tf_hatch` to show tensors and asked for other ideas.
Claude listed these (the first was Claude's second pick after stripes); Matt asked the same day to keep them. Module
states below read from the module inventory and notes, offline. Nothing here was tried for this note._

## The ideas

| Idea | What it shows | State |
|---|---|---|
| **Polarized light:** color fringes and dark brushes, with a turnable polarizer | Direction and strength at once; defects become obvious | New for a general tensor. Likely cheap, no memory (not measured) |
| **Painterly smear** (`f_tf_aniso_blur`) | A picture pulled along its own structure | Module built; could be shown now |
| **Crossed stripes** from `f_tf_strain` | Stretch and squeeze lines of a moving flow | The stripes now exist (hatch's Lines style); not tried |
| **Brushed metal highlights** | A light sweeping across the grain | Noted in the backlog (`f_tf_glint`), not built |

## Notes on each

- **Polarized light.** Between crossed polarizers, intensity goes as sin^2(2(angle - polarizer)), which draws dark brushes
  around each defect; strength (coherence) can drive brightness or a birefringence color. `f_nematic` already has this look
  for its own state and `f_lc_panel` (not built) reads a panel this way; nothing takes any tensor. One stateless pass.
- **Painterly smear.** Needs no build: a demo patch or a `demos` entry. `f_tf_aniso_blur` takes the raw tensor and a picture.
- **Crossed stripes.** Listed as waiting on the stripes; those were built the same day as the Lines style. Inferred, not
  tried: two `f_tf_hatch` in Lines on one `f_tf_strain`, Offset 0 and 1 (lines at 90 degrees), blended, would give both
  families with no new module.
- **Brushed metal.** `f_tf_backlog.md` defers it: worth building only if the highlight's width comes from coherence at each
  pixel (a dial-set width needs no tensor), and when a live rig wants it.

## What already overlaps

Named above: `f_nematic`, `f_tf_aniso_blur`, `f_tf_hatch`, `f_tf_strain`, `f_tf_glint` (backlog). jit.fx: `cf.kuwahara` is a
painterly smear with its own tensor inside (`jit_fx.md`); no grade changes. Gates: none touched.

## Sources

- Polarized light through a birefringent or nematic layer (schlieren texture): from model memory, not checked here; also
  recorded in `f_nematic.md`. Took: formula.
