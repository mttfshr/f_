# Tasks: primary / secondary params spike

Spec: `spec.md`. Record of results: this file. Who observed what is stated per task (CLAUDE.md Claims).

## Phase 0: scaffold (2026-11-22, offline, Claude)

- [x] T001 `inventory.py` and `inventory.json`: 53 non-paused modules, 407 params, 0 definition errors (observed by running the script, 2026-11-22). Widgets: 331 dial, 47 number box, 15 menu, 10 text_button, 3 gate_button, 1 header_toggle. 14 modules already mix dials and number boxes; 38 modules have 4 or more dial/number params, 15 have 3 or fewer.
- [x] T002 `spec.md`: hypotheses, definitions, three judges, success and stop rules, pilot set.
- [x] T003 Matt reviewed `spec.md` and said it looks good to try (2026-11-22, after H2 was softened to a default).

## Phase 1: assess (the actual test)

- [x] T010 J1 rubric (Claude, offline, Matt's go 2026-11-22): `roles.json`, 91 float/int params over the 8 pilot modules, role + confidence + reason each; checked against `inventory.json` (none missing or extra). Read: every pilot module's `definition.py` hints; reference docs for `f_vf_advect`, `f_vf_glow`, `f_grain` only (`f_lens`, `f_weave`, `f_halftone`, `f_separate`, `f_vf_erode` were judged from hints). No runs.
- [~] T011 **Dropped 2026-12-16 (Matt, closing `G-ui-density`): the layouts were accepted on look.** J2 blind sheets. Generated 2026-11-22 (Claude, `make_sheets.py`), regenerated the same day after H3: `sheets/sheet_<module>.md` for the 8 pilot modules, 63 untyped params (the other 28 are typed by H3 and listed under each sheet), name, label, range and default only, widgets and J1 labels left off. Matt may do the hands-on version instead (rearranged named scratch copy, top row primary); not yet chosen. **Waiting on Matt to fill them in** (P / S / ? and optional notes). Do not show `roles.json` before he returns them.
- [x] T012 J3 feasibility (Claude, offline, reading the mirrors and their tests only, 2026-11-27; all of it inferred from reading, nothing run). **5 of the 8 pilot modules can be swept from a public mirror function with no change to the mirror; `f_vf_ch` can with a reduced solver; `f_vf_seeds` cannot; `f_stipple` has no mirror at all** (the spec said 7 mirror directories; `tests/modules/stipple/` holds only `test_stipple_static.py`, a patcher wiring test, so the real count is 7 directories of which 6 are usable). Paths below are under `tests/modules/<dir>/`; `gpu_sim` is in `tests/lib/` (put it and the mirror dir on `sys.path`, as `tests/_log.sh` does through PYTHONPATH).

  | Module | Public function | Returns | Sweepable params | Not sweepable | What it takes |
  |---|---|---|---|---|---|
  | `f_vf_advect` | `advect_stage(src, vec, prev, dt, decay, injection, gain, mix_pct, bypass_gate, src_vecfield, trail)` | out1 (loop state), out2, out3 (flow gradient), (H,W,4) | dt, decay, injection, gain, mix_pct, trail | `separate` (and `mode`, a menu): the chroma pass stage has no mirror | Needs `prev`: loop it N frames with the pass stage as identity (as `run_frames` does, which drops out2/out3). Inputs: a src image and an encoded vecfield. |
  | `f_vf_glow` | `glow_stage(src, vec, mod, radius, falloff, gain, mix_pct, color_mix, direction, bypass_gate)` | out1 composite, out2 glow layer | all 6 (`direction` as a float 0/1/2) | none | Stateless, one call per point. `mod=None` is the unconnected inlet. 48-step march, so the slowest per pixel of the cheap ones. |
  | `f_vf_vortex` | `vortex(h, w, cx, cy, convergence, curl, falloff, *_amt, bypass, mod_*)` | encoded field (H,W,4) | all 9 | none | Stateless, no input image. The four `*_amt` depths do nothing useful without a mod texture: with `mod_*=None` the mirror reads 0, so amt shifts the base by -amt (a different effect from a connected modulator). |
  | `f_quasi` | `render(h, w, bands, gain, zoom, drift, density, envelope, angle)` | (tex, vecfield, scalar) | zoom, drift, density, envelope, bands, angle, gain | `zoom_rate`, `drift_rate`: per-frame rates, the mirror is a pure function of coordinates | Stateless generator, no input. `gain` only touches the vecfield encoding, `bands` only the tex, so the outlet matters. |
  | `f_tf_hatch` | `chain(tex, angle_offset, floor, aux_mode, length, grain, contrast, line, fill, coh_floor, seed, ...)` | (styled, raw) | all 8 (`reach` -> `length`, `line_hard` -> `line`, `structure_floor` -> `floor`, `density` -> `fill=fill_from_density(density)`) | none | Needs a tensor texture as input (`test_tf_hatch.field()` shows the encoding) and a pixel size large enough for `grain` (about 128; the test uses 128). The module's `density` is not a mirror arg, it goes through `fill_from_density`. Cost grows with 16 steps each way. |
  | `f_vf_ch` | `Params` + `seed` + N x `step(state, A, B, src, p)` + `outputs(...)` | out0 (phi), out1 (vecfield) | dt, iface, coarsen, inject, thresh, pull, fill, mix_pct, taps | none (`blend` is the Mode menu) | Stateful: each point needs a spin-up (separation takes about 60 frames at coarsen 1 per the mirror's own comment). The solver grid is 256 by design and `iface` is in its texels; a full sweep at 256 is minutes per param (inferred), so `sweep.py` uses 128 with `iface` scaled by 128/256 and 40 frames, which under-resolves the interface at the low end of `iface` (IFACE_MIN is stated as 1.5 texels at 256). Needs fixtures for both vecfields and a source. |
  | `f_vf_seeds` | `merge_stage`, `composite_stage`, `seeds_chain` | merge / composite outputs | **none** | all params | The mirror's own docstring: only Stage 1c and Stage 4 are mirrored; the search (1a/1b) and render (2/3) stages, where density, jitter, size, stretch and the rest act, are not. A sweep would need a new mirror of the search and render stages: out of scope here. |
  | `f_stipple` | none | | none | all params | No mirror exists. |

  Consequences (inferred): J3 covers 6 of the 8 pilot modules and 45 params (advect 6 of its 7 numeric params, quasi 7 of 9; seeds and stipple none). Spec success rule 3 ("5 of 7 modules") now has a denominator of 6, so T014 should state the threshold it uses (5 of 6 is a stricter bar than 5 of 7; 4 of 6 the proportional one); say so before looking at results. `f_vf_seeds` and `f_stipple` stay J1/J2-only, as the spec's "skipped for a module with no mirror" says.
- [x] T013 J3 sweeps: `sweep.py` in this folder, NumPy only, written 2026-11-27 (Claude, offline), **run 2026-11-27 on Matt's go (relayed by the handoff session), see Result below.** `sweep.py` runs nothing unless given `--run`; `--plan` prints the count below without importing NumPy.
  - **Run plan (count first, per CLAUDE.md):** 6 modules, 45 params, 5 sweep points per param (int params use their distinct rounded points: `direction` 3, `taps` 5), each param swept at 4 contexts (the defaults plus 3 random draws inside the ranges, the same draws for every param of a module) = **892 renders** of a mirror. Input: one fixed synthetic image/vecfield/tensor per module (seeded), 48 px (advect, glow), 64 px (vortex), 96 px (quasi), 128 px (hatch, ch; ch runs 40 frames, advect 12). Per module: advect 6 params / 120 renders, glow 6 / 112, vortex 9 / 180, quasi 7 / 140, hatch 8 / 160, ch 9 / 180.
  - **Estimated time: about 220 s total (about 4 minutes), range 1.5 to 12 minutes.** Per module (s): advect 4, glow 6, vortex 1, quasi 3, hatch 64, ch 144. **Inferred from counting ops in the mirrors, not timed**; `f_vf_ch` and `f_tf_hatch` carry almost all of it. Model: no model calls, no Max, NumPy only, nothing installed system-wide (uv ephemeral env). `--only f_vf_glow,f_quasi` runs a subset; the cheap four take under 15 s by the same estimate.
  - **Measures** (defined in the `sweep.py` docstring; mine, not yet agreed): `change` = mean pairwise absolute difference between the sweep's images in encoded 0..1 units; `structure` = distance between the images after z-scoring each channel (0.5 * the total-variation distance of the radial power spectra plus that of the gradient-magnitude histograms; shift-invariant, 0 to 1, flat vs non-flat counts 1); `interaction` = spread of both across the 4 contexts (std, and std / mean with a floor). Headline per param is the max over the module's outlets; all outlets are kept. Output: `sweep_results.json` here plus a table on stdout.
  - **Known limits:** one input per module (a different image can reorder ranks); linear sweeps, not each dial's taper; spatial structure only, so rate and drift params look small; `f_vf_vortex` `*_amt` swept with the mod inlet unconnected; `f_vf_ch` at 128 not 256. None of this is verified; a first look at the numbers should check them against the mirrors' own test expectations (e.g. a param known to do nothing reads as dead).
  - **Command used:** `uv run --no-project --with numpy python3 .specify/ui_primary_params/sweep.py --run`. Per the session rules the run is started in the background and Matt says when it is done; no polling.

  - **Result (observed by running, 2026-11-27; `sweep_results.json` is the full record).** 892 renders, **actual wall time 54.6 s** (estimate was about 220 s; per module s: advect 2.9, glow 3.1, vortex 0.1, quasi 0.3, hatch 5.2, ch 43.1). Columns: mean over the 4 contexts of `change` (encoded units) and `structure` (0..1); `int.chg` / `int.str` = interaction (std / mean across contexts). J1 role and typed flag are copied from `roles.json`. Not compared with J1 here (that is T014).

    | Module.param | J1 | typed | change | struct | int.chg | int.str |
    |---|---|---|---|---|---|---|
    | advect.dt | P | | 0.024 | 0.082 | 0.86 | 0.73 |
    | advect.decay | P | | 0.131 | 0.097 | 1.67 | 1.31 |
    | advect.injection | S | | 0.107 | 0.131 | 1.65 | 1.43 |
    | advect.gain | S | y | 0.389 | 0.130 | 0.51 | 1.21 |
    | advect.mix_pct | S | y | 0.237 | 0.162 | 0.27 | 0.92 |
    | advect.trail | S | | 0.015 | 0.044 | 0.86 | 1.54 |
    | glow.radius | P | | 0.070 | 0.210 | 0.30 | 0.19 |
    | glow.falloff | S | | 0.052 | 0.133 | 0.10 | 0.21 |
    | glow.gain | S | y | 0.152 | 0.078 | 0.69 | 0.92 |
    | glow.mix_pct | S | y | 0.162 | 0.029 | 0.19 | 0.39 |
    | glow.color_mix | S | | 0.024 | 0.073 | 0.21 | 0.12 |
    | glow.direction | P | y | 0.043 | 0.096 | 0.37 | 0.28 |
    | vortex.cx | S | | 0.064 | 0.029 | 1.12 | 0.45 |
    | vortex.cy | S | | 0.068 | 0.030 | 1.15 | 0.49 |
    | vortex.convergence | P | | 0.078 | 0.105 | 0.99 | 1.61 |
    | vortex.curl | P | | 0.080 | 0.009 | 0.99 | 0.07 |
    | vortex.falloff | S | | 0.130 | 0.079 | 0.27 | 0.82 |
    | vortex.cx_amt / cy_amt / convergence_amt / curl_amt | S | y | 0.058 / 0.052 / 0.040 / 0.038 | 0.077 / 0.033 / 0.103 / 0.005 | 1.2 / 1.1 / 1.0 / 1.0 | 1.00 / 0.53 / 1.66 / 0.71 |
    | quasi.zoom | S | | 0.310 | 0.382 | 0.06 | 0.15 |
    | quasi.drift | S | | 0.298 | 0.036 | 0.23 | 0.37 |
    | quasi.density | P | | 0.340 | 0.519 | 0.05 | 0.15 |
    | quasi.envelope | P | | 0.220 | 0.136 | 0.25 | 0.19 |
    | quasi.bands | S | | 0.353 | 0.088 | 0.02 | 0.30 |
    | quasi.angle | S | y | 0.341 | 0.139 | 0.05 | 0.44 |
    | quasi.gain | S | y | 0.163 | 0.435 | 0.02 | 0.02 |
    | hatch.reach | P | | 0.142 | 0.458 | 1.09 | 0.05 |
    | hatch.grain | P | | 0.179 | 0.324 | 1.15 | 0.27 |
    | hatch.density | P | | 0.117 | 0.130 | 1.39 | 0.13 |
    | hatch.contrast | S | | 0.046 | 0.046 | 1.37 | 0.57 |
    | hatch.line_hard | P | | 0.023 | 0.182 | 1.30 | 0.71 |
    | hatch.structure_floor | S | | 0.063 | 0.113 | 1.42 | 0.83 |
    | hatch.angle_offset | S | y | 0.109 | 0.047 | 1.45 | 0.62 |
    | hatch.coh_floor | S | | 0.092 | 0.288 | 1.04 | 0.30 |
    | ch.dt | P | | 0.231 | 0.022 | 0.81 | 0.84 |
    | ch.iface | S | | 0.236 | 0.193 | 0.58 | 0.23 |
    | ch.coarsen | P | | 0.224 | 0.217 | 0.55 | 0.23 |
    | ch.inject | P | | 0.165 | 0.038 | 0.67 | 0.66 |
    | ch.thresh | S | | 0.236 | 0.076 | 0.71 | 0.98 |
    | ch.pull | S | | 0.019 | 0.108 | 0.96 | 1.68 |
    | ch.fill | S | | 0.282 | 0.070 | 0.57 | 0.63 |
    | ch.mix_pct | S | y | 0.349 | 0.055 | 0.27 | 0.79 |
    | ch.taps | S | y | 0.0005 | 0.000 | 0.78 | 0.18 |

  - **Sanity checks (observed in `per_outlet_default`, 2026-11-27):** no param flagged dead. Params known by construction to touch one outlet do: `quasi.gain` change 0.167 on the vecfield, 0.000 on the texture; `quasi.bands` 0.343 on the texture, 0.000 on the vecfield; `glow.mix_pct` 0.161 on out1, 0.000 on the isolated-glow out2; `ch.taps` near 0 (0.002, a box-minify setting). Not checked against the mirrors' own test numbers beyond this.
  - **First reading, not the verdict (inferred; T014 does the comparison):** magnitude alone does not separate J1's roles (e.g. `quasi` secondaries `bands`, `drift`, `angle` have change above the primary `envelope`; `ch.dt` is J1 primary with the lowest structure in its module, 0.022; `vortex.curl` primary has structure 0.009). `structure` and `interaction` are noisier measures than `change`: interaction is mostly above 1 for hatch and vortex and under 0.3 for quasi, which looks like a module property more than a param one. Caveats from the plan still apply (one input per module, linear sweeps, `*_amt` unconnected, ch at 128).
- [~] T014 **J1 vs J2 dropped with T011, 2026-12-16.** **Part done 2026-11-27 (J1 vs J3, rule 3, threshold 4 of 6 per Matt; see the 2026-11-27 record at the bottom). Open: J1 vs J2 (rules 1, 2, stop rule) waits on T011.** Compare J1, J2, J3 against the spec's rules; write the result table and a verdict (proceed, park, or amend the definition) at the bottom of this file. Gate row `P-ui-roles` if parked.

## Phase 2: layout test (only if T014 says proceed)

- [x] T020 (changed 2026-11-22, Matt: build all 8 pilot layouts from J1's recommendations now, before J2 and without waiting for T014; `f_weave` / `f_vf_erode` are set aside by the pool rule). Role split = `roles.json` (J1) plus H3 typing.
- [x] T021 Scratch layouts built 2026-11-22 (Claude, offline, Matt's go): `scratch/experiments/ui_roles/<module>_roles.maxpat` x 8 and `make_roles_layouts.py` (gitignored). Made through the real builder (a copy of each definition with widgets set and rects as `overrides`), not hand JSON; nothing in `src/` or `package/` touched. Offline check only: each reloads as JSON, same box count as the stock build, every control inside its panel, no control overlaps, no number box on the dial row. Not opened in Max.
- [x] T022 Matt looked at all 8 scratch layouts in Max, 2026-11-22: "these 8 all look great", proceed. (Live look by Matt; no per-module notes given.) Whether a `role` key in `definition.py` is worth a schema change is still open. J2 (T011) and J3 (T012-T013) were not done; the layouts were judged on look alone, so H1's thresholds in the spec were never tested.

## Record

### 2026-11-22: J1 result (Claude, offline; inferred from text, not observed in use)

- **Primaries per module** (spec rule: 2 to 5): halftone 3 (pitch, jitter, level), separate 4 (three ink hues, n_inks), erode 3 (flow, lift, settle), weave 5 (density, angle, weight, marklen, offset), lens 3 (aberration, distortion, transmission), advect 2 (decay, dt), glow 2 (radius, direction), grain 4 (density, size, persistence, luma_gate). All 8 are in range; 26 of 91 params are primary. 9 of the 26 are low confidence (jitter, level, n_inks, settle, offset, transmission, dt, direction, luma_gate): expect J2 to differ there.
- **Where the rubric strained (findings for the spec):**
  1. *Mode-conditional primaries.* `f_halftone` `level` matters only on the Threshold screen, `jitter` only on Dot. The true primary there is the `screen` menu, which is out of scope, so the dial role depends on a menu state.
  2. *Bundles of independent effects.* `f_lens` is five separate effects, each with its own amount; kind versus degree barely separates them, so its split is a judgment call and a good J2 test.
  3. *Groups.* `f_separate` repeats one group (H, S, L, gain) three times: hue primary, the rest secondary, which cuts across Matt's 2026-11-18 finding that an HSL triple reads best as three boxes together (an H2 exception, spec).
  4. *Live-performed secondaries* (`f_weave` `phase`, `f_vf_advect` `dt`): criterion 2 and the role disagree.
- **Side findings, not fixed (not mine):** `f_grain` hints for `fade` and `ch_diverge` repeat `persistence`'s text, and its `shape` hint says -1..1 against a 0..1 range; `f_vf_glow` `radius`, `falloff`, `color_mix`, `direction` and `f_vf_advect` `dt`, `gain`, `separate`, `mode` have empty hints.
- **Not a result for H1:** J1 alone cannot support or fail it (spec). Next is T011 (the blind sheets for Matt), then T012.

### 2026-11-22: H3 soft typing and H4 top-row rule added (Matt's calls, Claude wrote them)

- Spec now has H3 (five ordered rules: small discrete -> menu, companion amounts -> number box incl. gain even when primary, circular -> dial, else H2, groups may override) and H4 (number boxes generally not on the first row). Gain as a number box is a proposal only: 26 of 29 gain params are dials today (observed in `inventory.json`), so applying it would flip about 26 across 23 modules; nothing changed in any definition.
- `roles.json`: 28 of the 91 pilot params carry a `typed` key (rule and widget by type); their J1 role is kept as a record. 63 untyped remain for J2. J1's primaries among the untyped: 20.
- Success rule 2 amended (spec): with H3, `f_separate` has 0 untyped primaries (its character is in the typed ink hues and `n_inks`), so "2 to 5" would fail it for a structural reason. Changed after seeing J1, not J2; flagged in the spec.

### 2026-11-22: pool rule

- Matt: set aside modules with substantive layout customization already; when in doubt, set aside. 15 clear, 11 light, 3 audio set aside (lists in spec). Six of the original pilot are in that set; T010 and T011 stand for `f_vf_advect` and `f_vf_glow` only. Sheets for the six moved to `sheets/_set_aside/` so they are not filled in by mistake.

### 2026-11-22: J1 for the new pilot (Claude, offline; inferred from text)

- `roles.json` now covers `f_stipple`, `f_quasi`, `f_vf_seeds`, `f_vf_vortex`, `f_tf_hatch`, `f_vf_ch`, with H3 typing applied. Read: definition hints for all six; reference doc tables for all but `f_quasi` (none found; hints only). No runs.
- **Untyped primaries per module** (typed params excluded): stipple 3 (coarseness, anisotropy, threshold), quasi 2 (density, envelope), seeds 4 (density, size, jitter, stretch), vortex 2 (convergence, curl), hatch 4 (reach, grain, density, line_hard), ch 3 (coarsen, inject, dt); with the carried-over advect 2 (decay, dt) and glow 1 (radius). All 8 are in range of the amended rule 2 (none has zero).
- **Typed:** `*_amt` / `*_mod` depths and `gain` / `mix_pct` (number box); `angle`, `angle_offset` (dial); `taps` (big int, number box); `bomb` (on/off, toggle).
- **Judgment calls to watch (low confidence):** `dt` is primary in both `f_vf_advect` and `f_vf_ch` for consistency (degree more than kind, but a live lever); `f_quasi` `zoom` and `drift` are cyclic wraps by design and might extend H3 rule 3 (circular -> dial): left untyped, secondary, for Matt to decide; `f_stipple` `threshold`; `f_tf_hatch` `line_hard`; `f_vf_seeds` `stretch` and `field_priority`; `f_vf_vortex` `cx` / `cy` (placement, performed live).
- **Sheets:** `sheets/sheet_<module>.md` for the 8 pilot modules (untyped params only: advect 5, glow 3, stipple 9, quasi 7, seeds 10, vortex 5, hatch 7, ch 7 = 53); T011 waits on Matt.

### 2026-11-22: scratch role layouts for the 8 pilot modules (Claude, offline; unlooked-at in Max)

- **Rule applied** (spec H2, H3, H4, from J1 roles, not J2): dial = untyped primary or typed circular (`angle`, `angle_offset`); number box = every other float or int; menus keep their widget; dial row first, number boxes below on the builder's own grid (pitch 37, label above, rows 38 px). Panel width unchanged from stock; height follows the content.
- **Result** (dials | number boxes | panel W x H): advect 2 | 5 + the Mode menu | 190 x 160; glow 1 | 5 | 190 x 122; stipple 4 | 6 | 191 x 160; quasi 3 | 6 | 227 x 122; seeds 4 | 9 + the range menu | 190 x 160; vortex 2 | 7 | 196 x 160; hatch 5 | 3 | 190 x 122; ch 3 | 5 | 190 x 160.
- **Stand-ins and gaps:** H3 rule 1 (small discrete -> menu or stepper) is a plain int/float number box here (`f_vf_glow` `direction`, `f_vf_seeds` `bomb`); `f_vf_ch` `taps` has no panel slot in the stock module either; the `f_vf_ch` reset button has no override key, so it stays put and the grid skips its cells; `f_vf_seeds`'s range menu stays where the stock panel puts it (under the first-row labels, as stock); number formats and decimals not tuned; label widths as stock.
- **What the layouts show (inferred, not seen):** the top row is sparse for modules with few primaries (glow 1 dial, advect 2, vortex 2); stipple and hatch fill a row; no module needed more than one dial row. Whether the sparse rows look wrong is Phase 2's question (T022).
- **Use:** put a `bpatcher` of the `_roles` file (same folder as the scratch parent patch, or on the search path) in a patch with its render chain; stock and `_roles` instances can sit side by side (`#0` names are per instance; two instances sharing a name was not tried).

### 2026-11-22: Matt's verdict

- All 8 role layouts look great (Matt, live). He said to proceed; what "proceed" covers is not yet stated (asked). Not run: J2, J3, T014. The spec's H1 success rules are untested; H2 to H4 were accepted on the look.

### 2026-11-22: the rule written down (Matt: "write the rule down")

- `ideas/ui_design_concepts.md`: new section "Rules Matt has confirmed: widget roles" (role, soft typing, spatial, scope, evidence stated plainly) and a status line; `G-ui-density` row updated in `.specify/gates.md`. Docs only; no module, definition or patcher changed.
- Left open: apply to the 8 for real (definition overrides, rebuild), extend to the other untouched pool modules, finish J2/J3. None started.

### 2026-11-22: applied to 16 shipped modules (Claude, Matt's go: "go on 2 and 3"; not committed; not looked at in Max)

- **Applied (8 pilot):** `f_vf_advect`, `f_vf_glow`, `f_stipple`, `f_quasi`, `f_vf_seeds`, `f_vf_vortex`, `f_tf_hatch`, `f_vf_ch`. **Applied (8 pool):** `f_caustic`, `f_chladni`, `f_ks`, `f_tf_glyph`, `f_vf_flow`, `f_vf_fluid`, `f_vf_prism`, `f_wc`. Method: a one-off script (`scratch/experiments/ui_roles/apply_roles.py`, gitignored) set `"widget": "numbox"` on secondary float params, wrote `presentation_height`, filled the overrides block through `build/capture.py`'s `write_block`, and rebuilt each patcher with `build_patcher.py`. J1 roles for the pool are in `roles.json` (hints only, no docs read).
- **Checked (offline, observed):** `tests/build/test_drift.py` 16/16 after each batch (`tests/logs/20261122-171756-offline.log`, `20261122-171939-offline.log`); rebuilt panels equal the planned size, no control overlaps or sits outside the panel; `generate_menu.py --check` was stale for `f_addmod.js` (the size table), regenerated, now up to date. No bench or live run (layout only). One mistake caught: a regex slip added a duplicate `"widget": "numbox"` key to `mix_pct` in advect, glow and ch; removed by hand, the definitions load.
- **Held back, in doubt (Claude's call, growth over 12 px or nothing to lay out):** `f_ngon` (91 -> 122), `f_tf_aniso_blur` (90 -> 122), `f_vf_optical_flow` (130 -> 160), `f_vf_potential` (100 -> 122), `f_vf_repulse` (80 -> 122), `f_vf_streak` (100 -> 122), `f_sirds` (one param). The dial-then-number-box rule forces two rows, which grows a small panel a lot. Matt decides.
- **Panel size changes:** taller: advect +10, glow +2, stipple +3, vf_ch +10, wc +10, flow +8; shorter: quasi -42, hatch -28, caustic 0, chladni -4, ks -22, glyph -28, fluid -28, prism -38; seeds and vortex unchanged. Helpfiles that now embed a module smaller than its panel: `f_vf_ch.maxhelp` (190 x 150, panel 160), `f_wc.maxhelp` (272 x 150, panel 160), `f_chladni.maxhelp` (154 x 91, already below the old frame, Phase 0 of `.specify/preflight/`). Not fixed.
- **Stand-ins:** `f_chladni` `mode` and `view_mode` (0/1 switches) are number boxes now, as are `f_vf_seeds` `bomb` and `f_vf_glow` `direction`; H3's menu/stepper is not built.
- **Judgment calls to watch:** `dt` is primary in advect, ch and potential but secondary in fluid; `f_tf_glyph` has one primary (`grid`); `f_vf_repulse` `gain` is a number box by H3 although it is the effect's magnitude (held anyway).

### 2026-11-22: range selects tucked in (Matt's note; Claude, offline; not committed, not looked at in Max)

- Cause: the small range menus (`range_tiers`) kept their stock positions after the layout change, so they sat on the wrong labels. Fixed in `f_vf_seeds` (`field_gain`) and `f_caustic` (`gain`, `scale`), the only applied modules with range menus (`f_lens` is set aside, `f_vf_vorticity` is paused).
- Rule used: next to a number box, the 16 x 15 menu sits immediately right of it on the same row, and that param takes two grid slots; on a dial (`f_caustic` `scale`) it stays where the builder puts it, at the right end of the label. Observed afterwards: drift 16/16 (`tests/logs/20261122-175910-offline.log`), no control overlaps. The panel sizes did not change.

### 2026-11-22: the held-back seven (Matt: "all 7"; Claude, offline; not committed, not looked at in Max)

- **Applied (6):** `f_vf_optical_flow` (130 -> 160), `f_vf_streak` (100 -> 122), `f_tf_aniso_blur` (90 -> 122), `f_vf_potential` (100 -> 122), `f_vf_repulse` (80 -> 122), `f_ngon` (91 -> 122). Same method and checks as the earlier batches: drift 16/16 (`tests/logs/20261122-180453-offline.log`), no overlaps, `generate_menu.py` rerun (size table).
- **`f_sirds` reverted, not applied:** rebuilding it failed `test_drift.py` (15/16, `tests/logs/20261122-180446-offline.log`: `f_sirds` drifted from its definition, 11 boxes each way). Its shipped patcher does not reproduce from `definition.py` (known side finding, HANDOFF 2026-11-21: a definition plus an older build script, which governs is not established). Restored `src/f_sirds/definition.py` and `package/patchers/f_sirds.maxpat` from git. It has one param, so there was nothing to lay out anyway.
- **Helpfile embeds smaller than the new panel (not fixed):** `f_vf_optical_flow.maxhelp` 154 x 91, `f_vf_streak.maxhelp` 154 x 91, `f_vf_potential.maxhelp` 208 x 110, `f_vf_repulse.maxhelp` 182 x 91, `f_ngon.maxhelp` 172 x 101; most were already below the old frame (preflight Phase 0).
- Totals now: 22 shipped modules carry the role layout (8 pilot, 8 pool, 6 held-back).

### 2026-11-22: f_sirds looked at (Claude, offline, read-only)

- `f_sirds` does not drift. It is built by `src/f_sirds/build_sirds.py` (13 pix stages, depth and bypass broadcast to every stage); `definition.py` documents it and says it is NOT built by `build_patcher.py`. `build/py.sh build/drift.py f_sirds`: `[script] ok`, reproduces exactly (observed). The 15/16 failure was my doing: `apply_roles.py` rebuilt it with the generic builder. Reverted the same session; nothing of it was committed.
- Of the 22 modules that carry the layout, none has a `build_*.py` (only `f_sirds` and `f_util_vary` do; checked with `ls src/*/build_*.py`), so none was built the wrong way; drift 16/16 agrees.
- Open, not mine: `docs/f-reference/f_sirds.md` and the script's docstring point at `.specify/f_sirds/` (the files are in `src/f_sirds/`; `.specify/f_sirds/tasks.md` T003). Role layout for `f_sirds` would be a one-param change in `build_sirds.py` (`PH` 130); not done.

### 2026-11-27: J3 vs J1, spec rule 3 (Claude, offline; computed from `sweep_results.json`, Matt's go and threshold "4 of 6")

- **Scope and definitions (mine, fixed before the verdict but AFTER I had seen the sweep table, so not blind; stated so you can discount it).** 6 usable modules (rule 3's "5 of 7" becomes 4 of 6 per Matt). Ranked set: the module's untyped numeric params (H3 settles typed ones; the same ranking over all params is in the last bullet). A J1 primary "hits" if it is in the top half (ceil(n/2)) by `structure` (mean over contexts) or by structure-interaction (`interaction_structure`), the two things rule 3 names; magnitude (`change`) is not allowed to count. A module passes if **every** J1 primary hits (strict, the rule's wording); a lenient variant (at least half of the primaries hit) is shown because the strict one is harsh for modules with 3 or 4 primaries.
- **Result (inferred from the numbers; observed means the script ran, the ranking is arithmetic on it):**

  | Module | untyped n, top half | J1 primaries: rank by structure / by interaction | strict (all hit) | lenient (half hit) |
  |---|---|---|---|---|
  | advect | 4, top 2 | dt 3 / 4 (miss); decay 2 / 3 (hit) | fail | pass |
  | glow | 3, top 2 | radius 1 / 2 | pass | pass |
  | vortex | 5, top 3 | convergence 1 / 1; curl 5 / 5 (miss) | fail | pass |
  | quasi | 5, top 3 | density 1 / 5; envelope 3 / 3 | pass | pass |
  | hatch | 7, top 4 | reach 1; grain 2; line_hard 4 / 2; density 5 / 6 (miss) | fail | pass |
  | ch | 7, top 4 | dt 7 / 3; coarsen 1 / 6; inject 6 / 4 | pass | pass |
  | **modules passing** | | | **3 of 6 (fails the 4 of 6 bar)** | 6 of 6 |

- **Verdict on rule 3: not met under the rule's own wording (3 of 6 < 4 of 6), and the lenient pass (6 of 6) is not evidence either.** Chance baseline (inferred): a random param lands in the top half by at least one of two measures about 75% of the time, so "every primary hits" has probability about 0.56 for a module with 2 primaries and about 0.3 for 3; 3 of 6 strict passes is what chance gives, and a lenient "half hit" test passes almost any module. J3 as built does not discriminate J1's primaries from its secondaries. Per the spec, a ranking that magnitude alone cannot separate is "a fail of the method, not of H1". The `change` column agrees: J1's primaries are not the biggest movers (quasi's secondaries `bands`, `drift`, `angle` out-move the primary `envelope`; ch.dt is a primary with the lowest structure score in its module).
- **What that does and does not say.** It does not refute H1 or H2 (J1 vs J2 is still untested: T011 is waiting on Matt). The stop rule (J1 and J2 disagree on more than 40%) cannot fire without J2. Matt accepted all 8 layouts on the look (T022) and the rule is written in `ideas/ui_design_concepts.md`; J3 neither supports nor undoes that.
- **Why the measure is weak (inferred, not tested):** (1) one synthetic input per module; (2) `structure` is spectrum plus gradient histogram, blind to rotation, shift and rate (so drift, angle, dt and zoom_rate look small or arbitrary); (3) interaction is dominated by the module (vortex and hatch are mostly above 1, quasi below 0.3 for every param), not by the param; (4) linear sweeps over ranges that include dead zones; (5) criterion 2 (reached for live) is not something J3 can see at all. Rule 3 asks J3 to support criteria 1 and 3 only.
- **Options for Matt, no recommendation beyond the first:** (a) record J3 as inconclusive and rely on J2 when it arrives (nothing else to do now); (b) a better J3 (several inputs per module, a rotation- and rate-aware structure measure, interaction from a proper pairwise design): cheap to run (the whole sweep took 55 s) but the design work is the cost, and the J1 answer key can bias it; (c) drop J3 and say the spike rests on J1, J2 and the look.
- **Same ranking over all numeric params (typed included), for reference:** strict (structure or structure-interaction, top half) passes glow, quasi, ch = 3 of 6 again (advect `dt` 5 / 6 of 6, vortex `curl` 8 / 9, hatch `density` 5 / 7 of 8 miss), so the result does not depend on whether typed params are ranked. (Corrected the same day: an earlier draft of this bullet used a looser test and said 5 of 6.)
- **Matt's call, 2026-11-27: option (a).** J3 is recorded as inconclusive (not a pass, not a fail of H1); the spike relies on J2 when Matt returns the T011 sheets. No better J3 is built. T014 stays open for J1 vs J2 only. T011 is still Matt's (nothing for Claude to do on it).
