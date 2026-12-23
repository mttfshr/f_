---
theme: simulation
status: concept
checked: 2026-12-22
summary: Treat the image as an aperture and propagate it by an angular-spectrum phase: Talbot self-images near, diffraction spikes far. Includes a speckle mode. Works at 256 offline 2026-12-22; on simple pictures it is mostly soft ringing.
axes: derived, light, field
---

# Propagate

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

The image is an aperture; angular-spectrum propagation by a distance dial, Fresnel (Talbot self-images for periodic input) to Fraunhofer (diffraction spikes). Modes: far field, near field.

**Gap cell (axis space):** light stage from a plain texture; spectral. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: `f_phasemag` swaps phase between two images and `f_convolve` convolves with a real impulse response; neither multiplies the spectrum by a propagation phase, and nothing takes the squared magnitude to a display. Reuses the 256² DFT machinery (`tests/lib/dft_mirror.py`). `ideas/f_caustic.md` has a short flare and diffraction note; no module.

## Mode: speckle

A random phase screen through the aperture with a drifting phase, so the grain boils like coherent speckle (`optics_map.md` names it). Gap cell: light stage. Same reason as Propagate.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_caustic.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/spectral_spike.py`; limits written before the first run. Method from model memory. Nothing in Max; Matt has not judged the look._ Stills: `scratch/experiments/spectral/` (local).

- **The math holds:** a grating images itself exactly at the expected distance, and is shifted half a period halfway there. The 256 grid agrees with 512 (correlation 0.996 or better).
- **More than a filter only once the picture has dissolved.** Filters explain over 87% at short distances; under 80% from distance 1 on gravel, but only from 10 on a simple scene and 30 on a small light. By then gravel is unreadable texture.
- **Speckle works:** contrast 0.99 to 1.01 (textbook 1), and it boils smoothly as the phase drifts.
- **Seam:** a bright bar throws ringing across the whole frame and round its edges.

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
