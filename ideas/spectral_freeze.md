---
theme: simulation
status: concept
checked: 2026-12-22
summary: Hold a moment's magnitude spectrum while the phase moves. Offline 2026-12-22: random phases look like noise, which f_phasemag should already give from a held picture and noise; a wave-like phase makes shapes spread as rings.
axes: derived, signal-time, field
---

# Spectral freeze

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Hold a moment's magnitude spectrum while the phase advances or smears; the image freezes into its own texture and drifts.

**Gap cell (axis space):** frame memory in the spectral domain. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: State lives in the DFT domain, which no module has. `f_dynamics` holds per-pixel state in the spatial domain only. Related drafts under `G-cross-synth` (`f_freqshift`, `f_vocoder`).

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `cross_synthesis.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/spectral_spike.py`; limits written before the first run. Method from model memory. Nothing in Max; Matt has not judged the look._ Stills: `scratch/experiments/spectral/` (local).

- **Contrast holds exactly**, as it must when only phases change. The picture is gone within a few seconds and does not return.
- **Each phase at its own random rate** ends as cloudy texture. It matches a held picture's magnitude with noise for phase, by construction the same spectrum and near the same histogram. So the chain is a frozen frame and noise into `f_phasemag` (not tried in Max).
- **Phase rate tied to size** is the interesting one: shapes keep hard edges while they swell into arcs. That is a one-way wave, close to what `f_wave_field` does (inferred; not compared).
- **The frame edge matters:** a picture with a strong bar puts 65% of its energy on the two axes, which shows as streaks; a Hann window brings that to 44%.
- **Reading (Claude):** a recipe, not a module.

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
