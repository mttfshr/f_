# f_engrave: per-area mark styles (scope, not built)

_Scoped 2026-12-09 (offline, Claude; Matt: "Yes, scope it"). Nothing here is built or tested. Depends on Matt's live look at Lattice (built 2026-12-09, 6eaf7d4), whose defects at field singularities decide whether dot areas are worth having._

**Superseded 2026-12-09 (Matt: "Yes, build it" to the alternative):** per-area looks are done by stacking modules with a tone range (Tone Lo, Tone Hi, Falloff, set as `f_tone_curve` sets its bands), built as `tone_lo`, `tone_hi` and `tone_falloff`; the preset menu and per-kernel along period below are not planned. Option 2 (pass the area map to other modules, or take areas from any mask) is a later possibility.

## What it is

Today every area uses the same marks: lines whose dot, dash and line type changes with tone (Marks), one Length, one global Lattice. This lets each area have its own vocabulary: dots in the lights and lines in the darks, flicks in the lights, dots in the darks, alternating areas. The classic engraving look: a dotted sky, a lined figure.

## Design

- **A Styles menu of presets**, not per-area controls (eight areas would need eight menus). Each preset gives every area a lattice amount (0 lines, 1 dots) and a length, as a function of the area's position in the tone ladder, `frac = level / (areas - 1)` (0 darkest, 1 lightest), so it works at any Areas count:
  - **Off** (today): all areas use the global Lattice and Length.
  - **Dots in lights:** lattice 1 where frac > 0.66.
  - **Flicks in lights:** length 0 where frac > 0.66.
  - **Dots in darks:** lattice 1 where frac < 0.34.
  - **Alternate:** odd areas dotted.
- The global Lattice and Length stay and combine with the preset: an area's lattice = the larger of the global value and the preset's.
- **A per-kernel along period.** The along period now comes from the globals (9 pitches times Length, brought to 1 by Lattice). Per area it differs, so it is stored per kernel, exactly as the spacing is: the field's unused A channel carries it, and `align`, `phase` and `draw` read it at each kernel's center and at the pixel (the same neighbor read the spacing already does). Kernels only couple within their own level, so two areas with different periods never fight.
- **`draw`** picks the dot or line ink and the length from the pixel's own level, using the same table (one shared function).

## Cost and risk

- Model: a style table, per-level lattice and length, the along period in the field's A channel; tests (a dotted area beside a lined one, the border stays put, Off equals today). One phase of work, no new stage.
- Shaders: a few more reads in `phase` (already near its statement budget by estimate; one more nearest read per kernel) and the table in `field` and `draw`.
- Panel: one menu, a fifth row is not needed (the panel is 247 high after Lattice).
- Risks: the border between a dot area and a line area (not mocked); thin areas that cannot hold a dot lattice; Lattice's defects (unseen live). A mock of the border is cheap if wanted first.

## Not included

- A custom per-area list (a `style` message with one number per area): possible later, if the presets are too few.
- Per-area spacing, angle or outline: spacing already follows tone, angle is already per area.
