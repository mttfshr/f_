# Doc refresh queue (queued by Matt 2026-12-11)

Stale or inconsistent docs found by the territory-map read (`ideas/territory_map.md` section 7). **Every item is from a Sonnet digest, not checked against its source file**: open the file and confirm before fixing. Do them when the class path needs them or when Matt says go. Ports are indexed from 0 in anything edited.

- [ ] D01 `ideas/f_vecfield.md` (2026-06-09) is stale.
- [ ] D02 `ideas/vsynth_gaps.md` calls `f_weave` planned and `f_cymascope` "natural next".
- [ ] D03 `ideas/pattern_formation_orientation.md` predates `f_cgl` and `f_nematic`.
- [ ] D04 `f_ks.md`: "only generator with memory and chaos" is stale.
- [ ] D05 Status headers lag their bodies: `f_cgl`, `f_nematic`, `f_poincare`, `f_ngon`, `f_peaks_spike`, `f_particles_spike`, `f_vf_lk.md`; `vorticity_confinement.md` says SHIPPED but "not confirmed".
- [ ] D06 `docs/f-reference/f_tensor_type.md` lacks an `f_nematic` row.
- [ ] D07 `docs/f-reference/f_vecfield_type.md` table omits `flow`, `lk`, `repulse`, `lbm`, `erode`, `seeds`.
- [ ] D08 Port numbering is mixed 0-based and 1-based across docs (convert only when editing for another reason; CLAUDE.md).
- [ ] D09 Module counts differ across files (about 40 / 58 / 63 / 78; `package/patchers/` has 78 files on 2026-12-11).
- [ ] D10 `f_a_decorrelate`: header vs its packaging section disagree.
- [ ] D11 `f_vf_vortex`: bypass is described differently in its doc and in `module-inventory.md`; the unconnected-mod-inlet offset bug (Matt, 2026-11-06) is missing from the inventory.
- [ ] D12 `G-weave-scope`: its clear condition may already be met (check `.specify/gates.md` row).
- [ ] D13 `docs/f-reference/library-characteristics.md` states the thesis as defining rules ("the pipeline characteristic that defines it"); Matt, 2026-12-11: those lines are later observations, not rules. Soften if Matt agrees.
- [ ] D14 Docs that name the old menu categories (PDE, Routing / Mod, Tensor Fields / Tensor Effects) after the 2026-12-11 menu rewrite: `docs/f-reference/f_halftone.md`, `f_separate.md`, `f_util_vary.md`, `f_vf_erode.md`, `.specify/stable/*/tasks.md` (found by grep for "Space & Optics", "Color / Tone", "Routing / Mod").
