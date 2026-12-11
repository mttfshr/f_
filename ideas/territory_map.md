# Territory map (draft, 2026-12-11)

A first draft of what the library is for, written as questions for Matt, not conclusions. Status: 🔵 framing note. It feeds the class learning path (`.specify/plan.md` "Goals"), which is deliberately not written yet.

## How this was made (sourcing)

- **Read directly by Claude (offline):** `CLAUDE.md`, `HANDOFF.md` (START HERE and latest entry), `.specify/plan.md`, `.specify/gates.md`, `ideas/INDEX.md`, `ideas/axes_of_investigation.md`, `ideas/vsynth_gaps.md`, `ideas/media_artifacts_map.md`, `docs/f-reference/library-characteristics.md`, `docs/f-reference/module-inventory.md`. Also counted `package/patchers/` (78 files) and `package/help/` (65 files).
- **Read via digests:** the rest of `ideas/` (S01 to S08), the per-module docs in `docs/f-reference/` (S09 to S12), and `docs/max-reference`, `docs/vsynth-reference`, `docs/INDEX.md` (S13). Thirteen Sonnet subagents wrote these; they are in `scratch/ideas_digest/` (gitignored). **No digest claim was checked against its source file. Everything attributed to "digests" below is agent-read, not verified.**
- Nothing here was seen in Max. Almost every Max/Vsynth doc is itself an offline read. Anything marked **(inferred)** is Claude's own synthesis.

## 1. The thesis, as the docs state it

- **Producer/consumer:** shape the field at the producer layer, keep the consumer fixed. Consumers differ by accumulation operator: "the field is the shape, the consumer is the character" (`library-characteristics.md`).
- **Solvers, not filters:** pattern generators (`f_ks`, `f_cgl`, `f_wc`, `f_nematic`, `f_chladni`) are systems that run, not looks applied to a frame. Warps bend space and do not generate color.
- **Structure as a signal:** the vecfield and tensor types let one module's output steer another's (type contracts: vecfield RG=XY, 0.5=zero; tensor Jxx/Jxy/Jyy plus packed form; scalar).
- **Digest finding:** no document says in one sentence what the library is *for* or who it is *for*. All docs are developer-facing (S13 and every digest). **(Q1 below.)**

## 2. The gap it fills (from `vsynth_gaps.md`, stale in parts)

Vsynth covers compositing, color, keying and mixing; f_ stays out of those. The gaps f_ targets: texture analysis to control, temporal synthesis (high priority; solvers fill it), non-rectilinear geometry, coordinate transforms, and "structured displacement field generators (the f_vf_ family) are the interesting f_ contribution." The note is dated 2026-06-09 and calls some built modules "planned". **Open:** `f_blend`, `f_crossover`, `f_dynamics` exist even though the note says compositing and color are not worth pursuing.

## 3. The eight axes (from `axes_of_investigation.md`; a lens, not a rule)

1. Source: authored / derived / emergent. 2. World-to-percept chain (matter → light → camera → medium → display → eye and brain). 3. State and time: stateless / feedback / self-sustaining. 4. Coupling: pointwise / local / global. 5. Dial type: attribute vs regime. 6. Fidelity: faithful / phenomenological / stylized. 7. Driver: nothing / texture / motion / audio / control. 8. Overlay vs system (a taste axis).

The note names missing axes (scale; rhythm/event structure; legibility to a performer). Per a digest, `field_object_bridge.md` proposes field vs object as a representation axis, and leaves adding it to Matt.

## 4. Module families (from `module-inventory.md`, 78 patchers)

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
| Utility/audio | `f_lfo`, `f_util_*`, `f_texrouter`, `f_a_*` | Support; audio cannot join the texture chain |

## 5. The taste filter (`media_artifacts_map.md`, Matt 2026-11-27)

Stated: avoid ready-made "Instagram filter" looks (tape hiss, scanlines, VHS bars). **Inferred by Claude, not stated by Matt:** the working criterion is "acts as a system (content- or state-dependent), not an overlay". Related statements gathered from digests: general tools over one-offs; curated regime menus over equation entry; print is "a vocabulary, not the goal"; "emulate the consequence, not the mechanism"; continuous distance fields, never grid-quantized; color and flash controls belong downstream of generators.

## 6. Tensions the sources leave open

1. **Taste filter vs medium modules.** `f_halftone`, `f_engrave`, `f_separate` are justified as vocabulary for screens, and `f_vf_erode` is a solver, but `f_lens`, `f_grain` and `f_stipple` read closer to stock looks (**inferred**).
2. **Engineering axes vs phenomenon axes.** Producer/consumer and type contracts are how modules connect. The eight axes are how phenomena differ. Placements are arguable and Claude-synthesized.
3. **Breadth vs core.** The "interesting contribution" is fields plus consumers; the inventory is much wider (color, audio, print, utilities, readers).
4. **Emergent-solver identity vs the audio branch.** Audio modules are built; per the docs nothing has been heard in Max.
5. **Beginner access.** Vecfield and tensor modules need a producer upstream and render nothing alone. No doc names a first chain or an entry path.
6. **Mod-texture convention** (`P-mod-textures`, `named_mod_textures.md`) is unresolved and cited everywhere.
7. **Open scope forks:** `f_weave` identity (`G-weave-scope`), mode-vs-sibling choices (Voronoi vs bombing, `f_halftone` vs `f_dither_grain`, glow afterimage, caustic sheets).
8. **Field vs object** as a ninth axis.

## 7. Reliability of the sources (per digests, not verified)

Stale or inconsistent: `ideas/f_vecfield.md` and `vsynth_gaps.md` (June); `pattern_formation_orientation.md` predates `f_cgl`/`f_nematic`; `f_ks.md` claims it is the only generator with memory and chaos; several status headers lag their bodies (`f_cgl`, `f_nematic`, `f_poincare`, `f_ngon`, `f_vf_lk`); `f_tensor_type.md` lacks `f_nematic`; `f_vecfield_type.md` omits `flow`, `lk`, `repulse`, `lbm`, `erode`, `seeds`; ports are numbered from 0 and from 1 in different docs; module counts differ (about 40 / 58 / 63 / 78). `f_vf_vortex` bypass is described differently in its doc and the inventory, and the unconnected-mod-inlet offset bug (Matt, 2026-11-06) is missing from the inventory.

## 8. Entry-level candidates (all inferred, none tested with a beginner)

Modules likely to render something alone or with one patch cord, per digests: `f_quasi`, `f_ks`, `f_cgl`, `f_wc`, `f_vf_fieldmap`, `f_tone_curve`, `f_timemap`, `f_mobius`, `f_droste`, `f_halftone`. Modules with a live look by Matt recorded in the plan and gates: `f_halftone`, `f_engrave`, `f_singularities`, `f_cgl`, `f_nematic` (per the docs, not re-opened).

## Gates this touches (scan of `.specify/gates.md` tripwires)

`P-pattern-gen`, `P-taxonomy`, `P-mod-textures`, `G-weave-scope`, `G-packaging` (class install), `G-ui-density`, `G-menu`. No gate is cleared or changed by this note. `G-weave-scope`'s clear condition may already be met (digest claim, not checked).

## Asks for Matt

1. **One sentence.** Finish this: "f_ is for ___ , for people who ___." Q1 above has no answer in any doc.
2. **Core vs breadth.** Is the core "fields and their consumers plus emergent solvers", with color, print, audio and utilities as support? Or is the library meant to read as one whole?
3. **Print and medium modules.** Do `f_halftone`, `f_engrave`, `f_separate`, and the shipped looks (`f_lens`, `f_grain`, `f_stipple`) pass the taste filter, or are they exceptions to name?
4. **Taste criterion.** Is "system, not overlay" the right wording of your filter? Correct it if not.
5. **Axes.** Add field vs object as a ninth axis? Add scale, rhythm and legibility to a performer?
6. **First chain for the class.** Which one or two modules should a beginner meet first, from section 8 or others? Nothing in the repo picks them.
7. **Audio.** In scope for the class and for the map, or set aside until heard in Max?
8. **Stale docs.** Should the fixes in section 7 be queued, or left until the class path needs them?
