# Territory map (draft, 2026-12-11; section 9 added 2026-12-15)

A first draft of a chart of the idea space f_ explores, written as questions for Matt, not conclusions. Framing, per Matt (2026-12-11): this is not a statement of intent. f_ is his open-ended exploration of video synthesis and image generation concepts, so the map charts territory (what has been visited, what is nearby, what is unvisited) and does not say what the library is for. Breadth is not a problem to resolve. The audio is admittedly tacked on, and that is fine. Status: 🔵 framing note. It feeds the class learning path (`.specify/plan.md` "Goals"), which is deliberately not written yet.

## How this was made (sourcing)

- **Read directly by Claude (offline):** `CLAUDE.md`, `HANDOFF.md` (START HERE and latest entry), `.specify/plan.md`, `.specify/gates.md`, `ideas/INDEX.md`, `ideas/axes_of_investigation.md`, `ideas/vsynth_gaps.md`, `ideas/media_artifacts_map.md`, `docs/f-reference/library-characteristics.md`, `docs/f-reference/module-inventory.md`. Also counted `package/patchers/` (78 files) and `package/help/` (65 files).
- **Read via digests:** the rest of `ideas/` (S01 to S08), the per-module docs in `docs/f-reference/` (S09 to S12), and `docs/max-reference`, `docs/vsynth-reference`, `docs/INDEX.md` (S13). Thirteen Sonnet subagents wrote these; they are in `scratch/ideas_digest/` (gitignored). **No digest claim was checked against its source file. Everything attributed to "digests" below is agent-read, not verified.**
- Nothing here was seen in Max. Almost every Max/Vsynth doc is itself an offline read. Anything marked **(inferred)** is Claude's own synthesis.

## 1. Descriptions that came later (landmarks, not rules)

Matt, 2026-12-11: lines like "the field is the shape, the consumer is the character" are assessments made after the fact, in conversation and in Claude-written docs such as `library-characteristics.md` (offline, 2026-11-30). They describe patterns noticed in what got built. They are not design rules, and nothing here should be used to accept or reject a module. Read the bullets below as observations.


- **Producer/consumer (an observation):** shape the field at the producer layer, keep the consumer fixed. Consumers differ by accumulation operator: "the field is the shape, the consumer is the character" (`library-characteristics.md`).
- **Solvers, not filters (an observation):** pattern generators (`f_ks`, `f_cgl`, `f_wc`, `f_nematic`, `f_chladni`) are systems that run, not looks applied to a frame. Warps bend space and do not generate color.
- **Structure as a signal:** the vecfield and tensor types let one module's output steer another's (type contracts: vecfield RG=XY, 0.5=zero; tensor Jxx/Jxy/Jyy plus packed form; scalar).
- **Digest finding:** no document states a purpose in one sentence, and all docs are developer-facing (S13 and every digest). That fits: nothing here needs a purpose sentence. These observations are where the exploration has landed so far, not a charter.

## 2. The gap it fills (from `vsynth_gaps.md`, stale in parts)

Vsynth covers compositing, color, keying and mixing; f_ stays out of those. The gaps f_ targets: texture analysis to control, temporal synthesis (high priority; solvers fill it), non-rectilinear geometry, coordinate transforms, and "structured displacement field generators (the f_vf_ family) are the interesting f_ contribution." The note is dated 2026-06-09 and calls some built modules "planned". **Open:** `f_blend`, `f_crossover`, `f_dynamics` exist even though the note says compositing and color are not worth pursuing.

## 3. The axes (eight original, four added 2026-12-11) (from `axes_of_investigation.md`; a lens, not a rule)

1. Source: authored / derived / emergent. 2. World-to-percept chain (matter → light → camera → medium → display → eye and brain). 3. State and time: stateless / feedback / self-sustaining. 4. Coupling: pointwise / local / global. 5. Dial type: attribute vs regime. 6. Fidelity: faithful / phenomenological / stylized. 7. Driver: nothing / texture / motion / audio / control. 8. Overlay vs system (a taste axis).

Matt said yes on 2026-12-11 to adding four more, now in `axes_of_investigation.md`: 9 field or object (a representation axis that crosses the chain; `field_object_bridge.md`), 10 scale, 11 rhythm and event structure, 12 legibility to a performer. Placements for axes 9 to 12 for one or two modules per family are in `axes_of_investigation.md` (Claude offline; axis 12 is inferred and needs Matt's look).

## 4. Module families (from `module-inventory.md`, 78 patchers)

Matt, 2026-12-11: with utility and audio split, these eleven families are what the `f_modules` menu should look like. `src/f_modules/menu.py` was rewritten to them the same day (menu labels: Patterns, ∇ Fields, ∇ Effects, Tensor, Discrete Items, Space & Optics, Color / Tone, Print, Adapters, Utility, Audio), so the table below is the menu. The table's own wording differs slightly ("UV warps" is the Space & Optics menu category, which also holds `f_convolve` and `f_phasemag`; the PDE category is gone). Offline only: the menu and launcher were regenerated and `generate_menu.py --check` passes, but the menu was not opened in Max.

| Family | Examples | Role in the thesis |
|---|---|---|
| Pattern solvers | `f_ks`, `f_cgl`, `f_wc`, `f_chladni`, `f_quasi`, `f_nematic`, `f_particles`, `f_wavetable` | Sources that run on their own |
| Vecfield producers | `f_vf_vortex`, `fieldmap`, `flow`, `repulse`, `lk`, solvers `fluid`, `lbm`, `ch`, `erode` | Shape the field |
| Vecfield consumers | `f_vf_warp`, `streak`, `glow`, `advect`, `prism`, `chroma`, `f_caustic` | Fixed characters |
| Tensor `f_tf_*` | `tensormap`, `smooth`, `sharpen`, `axisflow`, `glyph`, `aniso_blur`, `hatch` | Orientation as a first-class signal |
| Discrete items | `f_grain`, `masonry`, `weave`, `stipple`, `vf_seeds` | Marks placed by a field |
| UV warps | `f_droste`, `mobius`, `poincare`, `lens`, `stereo`, `sirds`, `ngon`, `timemap` | Geometry |
| Color/tone | `f_tone_curve`, `crossover`, `dynamics`, `blend`, processors | Vsynth-adjacent |
| Print stages | `f_separate`, `halftone`, `engrave`, `vf_erode` | Medium vocabulary |
| Adapters/readers | `f_singularities`, `vf_split`, `vf_stamp` | Fields to events |
| Utility | `f_lfo`, `f_util_*`, `f_texrouter` | Support: routing and modulation |
| Audio | `f_a_ripple`, `f_a_decorrelate`, `f_a_purr`, `f_chladni_audio` | Tacked on, by Matt's own account; cannot join the texture chain |

## 5. Sensibility, not a gate (`media_artifacts_map.md`, Matt 2026-11-27)

Matt, 2026-12-11: this is only a sensibility about looks he has seen a lot of and finds a little cliche (tape hiss, scanlines, VHS bars). It is not a filter that admits or rejects modules, and this map should not use it as one. My earlier "system, not overlay" criterion was Claude's inference and is withdrawn as a rule; axis 8 stays as a descriptive axis only. Related statements gathered from digests: general tools over one-offs; curated regime menus over equation entry; print is "a vocabulary, not the goal"; "emulate the consequence, not the mechanism"; continuous distance fields, never grid-quantized; color and flash controls belong downstream of generators.

## 6. Open questions the sources leave

1. **Engineering axes vs phenomenon axes.** Producer/consumer and type contracts are how modules connect. The twelve axes are how phenomena differ. Placements are arguable and Claude-synthesized.
2. **Entry path (reframed 2026-12-15: the class is a continuation after core Vsynth, not an introduction).** Vecfield and tensor modules need a producer upstream and render nothing alone. No doc names a first chain or an entry path, so a class needs a chosen route through a wide library. Audio modules are built; per the docs nothing has been heard in Max.
3. **Mod-texture convention** (`P-mod-textures`, `named_mod_textures.md`) is unresolved and cited everywhere.
4. **Open scope forks:** `f_weave` identity (`G-weave-scope`), mode-vs-sibling choices (Voronoi vs bombing, `f_halftone` vs `f_dither_grain`, glow afterimage, caustic sheets).

## 7. Reliability of the sources (per digests, not verified)

Stale or inconsistent: `ideas/f_vecfield.md` and `vsynth_gaps.md` (June); `pattern_formation_orientation.md` predates `f_cgl`/`f_nematic`; `f_ks.md` claims it is the only generator with memory and chaos; several status headers lag their bodies (`f_cgl`, `f_nematic`, `f_poincare`, `f_ngon`, `f_vf_lk`); `f_tensor_type.md` lacks `f_nematic`; `f_vecfield_type.md` omits `flow`, `lk`, `repulse`, `lbm`, `erode`, `seeds`; ports are numbered from 0 and from 1 in different docs; module counts differ (about 40 / 58 / 63 / 78). `f_vf_vortex` bypass is described differently in its doc and the inventory, and the unconnected-mod-inlet offset bug (Matt, 2026-11-06) is missing from the inventory.

## 8. Entry-level candidates (all inferred, none tested with a student; the class is a continuation after core Vsynth, 2026-12-15)

Modules likely to render something alone or with one patch cord, per digests: `f_quasi`, `f_ks`, `f_cgl`, `f_wc`, `f_vf_fieldmap`, `f_tone_curve`, `f_timemap`, `f_mobius`, `f_droste`, `f_halftone`. Modules with a live look by Matt recorded in the plan and gates: `f_halftone`, `f_engrave`, `f_singularities`, `f_cgl`, `f_nematic` (per the docs, not re-opened).

## Gates this touches (scan of `.specify/gates.md` tripwires)

`P-pattern-gen`, `P-taxonomy`, `P-mod-textures`, `G-weave-scope`, `G-packaging` (class install), `G-ui-density`, `G-menu`. No gate is cleared or changed by this note. `G-weave-scope`'s clear condition may already be met (digest claim, not checked).

## Matt's answers so far (2026-12-11)

- Menu: rewritten to the eleven families, "much better this way".
- Axes 9 to 12 table: "feels good".
- Audio is not in the class.
- Stale-doc fixes: queued in `.specify/docs_refresh/tasks.md`, no go to start.
- First chain for the class: still undecided, Matt is thinking about it.

## 9. Outline: axes and open questions (2026-12-15, Claude, offline, from the notes named under Sources)

Form chosen: this section, not a new file, so the map and its questions stay together. Nothing here is a decision; each question is for Matt to answer, skip or reword. Counts are from the `status:` headers in `ideas/*.md` (grep 2026-12-15; notes without a header are not counted): 26 concept, 16 research, 23 built or building, 8 parked, 10 superseded, 3 process.

### A. What the map shows (observations, from the axes note's placement tables)

- **Where the built things cluster.** Emergent sources sit at the matter-and-dynamics and percept stages, self-sustaining, spectral or local (`f_ks`, `f_wc`, `f_cgl`, `f_vf_fluid`). Medium-stage modules (`f_halftone`, `f_vf_erode`) are derived and mostly stateless.
- **Empty cells the axes note names** (`axes_of_investigation.md`, "Using the axes to suggest things"): an emergent source at the medium stage or the display stage; a derived `f_ks` (driven by an input image); a self-sustaining `f_halftone`; chain stages stacked on an emergent source. The one compress-and-transmit entry, `f_mosh`, is an idea only.
- **Axes 9 to 12** (field or object, scale, rhythm, legibility) are placed for one or two modules per family. Axis 12 is inferred from dial descriptions and is the least supported.

### B. Open questions, grouped

**Class and entry (needed within about a month).** Reframed by Matt 2026-12-15: the class learns the core Vsynth modules first and `f_` second, so `f_` is a continuation, not an introduction. Students arrive knowing Vsynth's texture chains, so the question is what `f_` adds and where it differs, not how a beginner gets started.
1. First step past Vsynth: does the `f_` part open with a module that behaves like a Vsynth one (texture in, texture out: `f_tone_curve`, `f_halftone`, `f_timemap`, `f_mobius`, `f_droste`) or with one that adds a new idea (a source that runs on its own: `f_ks`, `f_cgl`, `f_quasi`)? Which one or two?
2. Which core Vsynth modules does the `f_` part assume the students already know? (Also needed for the install test: their Max and Vsynth versions are unknown, `G-packaging`.)
3. Organized by what Vsynth cannot do (the gaps in `vsynth_gaps.md`, which is stale in parts: texture analysis to control, temporal synthesis, non-rectilinear geometry, coordinate transforms, displacement field generators) or by the eleven menu families or by axis? The gaps framing fits a continuation best (inferred).
4. Types are the real step up: vecfield and tensor modules render nothing alone and need a producer upstream. Where does the class introduce them, and is a float32 texture a new idea for Vsynth users or a known one?

**Territory**
5. Which empty cell, if any, is worth visiting next: emergent at the medium stage (the Liesegang and thin-film ideas in `phenomena_survey.md`), a derived `f_ks`, or an emergent source pushed through a camera or medium? `P-pattern-gen` reopens when you want another generator.
6. Of the 26 concept and 16 research notes, is there a cluster you want to look at together before choosing, or do you pick one thread at a time?
7. Several RD-family modules share the stepper (`f_excitable`, `f_turing` are served but not built). Stay with it or move to another family?

**The axes themselves**
8. Do all twelve axes earn their place, or do some collapse (for example 3 state and 11 rhythm)?
9. Axis 8 (overlay or system) is descriptive only. Keep it as a column or drop it?
10. Axis 12 (legibility to a performer) needs your hands. Which two or three modules would you play with to fill that column?

**Forks that block or shape other work**
11. `G-weave-scope`: is `f_weave` still the right name, and what is it?
12. `P-mod-textures`: is the convention settled enough to teach (`f_weave_char` tags, dedicated inlets), or is it left out of the class?
13. Mode versus sibling forks listed in section 6: Voronoi vs bombing, `f_halftone` vs `f_dither_grain`, glow afterimage, caustic sheets. Any you want decided now?

**Audio**
14. Audio is out of the class (your call, 2026-12-11). Leave the four audio modules as they are, unheard, or schedule a listening session at some point?

### C. Sources

`ideas/axes_of_investigation.md` (placements and prompts, read directly 2026-12-15), `ideas/territory_map.md` sections 1 to 8, `.specify/gates.md` rows named above, `HANDOFF.md`, `.specify/plan.md`. Status counts: a grep of `ideas/*.md` front matter, 2026-12-15. Nothing was seen in Max.

## Asks for Matt

1. **First `f_` modules after the core Vsynth part.** Which one or two open the `f_` half (see question 1 and section 8)? Open; no rush.
2. **Section 9.** Answer, skip or reword any of questions 1 to 14 in your own time; the ones that matter for the class are 1 to 4.
