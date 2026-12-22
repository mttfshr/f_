# Tasks: f_splitscreen

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. **Bench runs need Matt's go,
one named test, `-q`.** Records say who observed what and when.

## Phase 0: mirror (blocking)

- [x] T001 NumPy mirror `tests/modules/splitscreen/splitscreen_mirror.py` and
  `test_splitscreen.py` (float32): region partition (all three modes, line sides, ring),
  feather with renormalization, gap, Fit-Rect UV remap, mask channels, bypass, unconnected
  black; the acceptance scenarios as named tests; degenerate cases (collapsed region, equal
  angles, ring_r 0/1, non-square aspect). Mutation check once (a wrong side sign must fail).
      _Claude, offline, 2026-12-18: `test_splitscreen.py` 24/24
      (`tests/logs/20261218-210144-offline.log`). Conventions settled in the mirror
      docstring (the codebox follows them): angles are true screen line directions
      (0 = horizontal), signed distance s = dy*cos a - dx*sin a on aspect-corrected x,
      the NEGATIVE side is the region-A side; Rect: line1 = X split (side0 left), line2 =
      Y split (side0 top) -> A TL, B TR, C BL, D BR; **Angle: line1 = the ANGLE-2 line,
      line2 = the ANGLE-1 line, so defaults angle1 0 / angle2 270 reproduce Rect XY
      exactly, labels included** (the low bit belongs to angle2; goes in the helpfile);
      Ring: line1 = the ring boundary (side0 = inside), line2 = the angle-1 line ->
      A inner-1, B outer-1, C inner-2, D outer-2 (D2). feather and gap are px at 1080p
      scaled by render height/1080; region weights renormalize (sum to 1, checked at
      feather overlap); the mask is (A, B, C, D) packed RGBA. Angle mode always runs both
      lines (no axes menu there; the one-line case is Rect's). Observed: quadrant
      membership matches direct coordinates (mismatch 0 at feather 0); Angle 0/270 equals
      Rect XY to 0 in composite and mask; the 45-degree wedge partition equals the Rect
      partition rotated by 45 (label mismatch 0.023 near edges, tol 0.05); the ring is
      circular on screen (crossings at u 0.3 / 0.7 on a 2:1 frame at ring_r 0.4); a
      45-degree line crosses the v=0.25 row at u=0.375 on 2:1 (screen-true). The mutation
      check (flipped side sign) changes the region at a known pixel. Four of my first-draft
      test expectations were wrong, not the mirror (single-line Angle = Rect X is invalid —
      Angle has no off line; split_x 0 collapses A/C not B; equal angles leave B/C empty;
      the rotation check must compare region LABELS, not composites, since regions show
      different pictures).
- [x] T002 Fix constants and defaults in the mirror (feather's 1 px at 1080p in UV units,
  angle ranges, gap range, gap_color default); record here.
      _Claude, offline, 2026-12-18: recorded in the mirror's constants block. feather 0..100
      px at 1080p, default 1 px (D4), scaled by render height/1080 (1 px is one pixel at any
      size; at tiny renders the default is effectively hard, observed 0.0015 uv at n=16);
      gap 0..100 px at 1080p, default 0 (off), verified drawing the gap color at 1080p
      (10 px gap -> black at the split, 0.08 s for the whole 1080p stage in NumPy);
      gap_color default black opaque, sliced to the input's channel count (4-channel
      inputs keep alpha 1, observed). angle1/angle2 0..360 screen line directions,
      defaults 0 / 270 (reproduce Rect XY). ring_r 0..1 default 0.5; split_x/split_y
      0..1 default 0.5; fit Reveal default, inert outside Rect (D1).
      **FR-004 wording correction (recorded for T008's docs): the disableable line is
      ANGLE1's, not angle2's.** The reading order decides: with one line the two regions
      must be A and B, and the region index puts the low bit on line1 = the angle-2 line,
      so lines One turns the angle-1 line OFF and angle2's line survives (spec FR-004 said
      "angle2 disableable" before the reading-order mapping existed). New `lines` menu
      (One / Two, default Two) covers Angle (one wedge line) and Ring (disc/ring only,
      FR-005); `test_splitscreen.py` 26/26 (`tests/logs/20261218-210254-offline.log`):
      Angle lines One equals Rect X exactly; Ring lines One uses A/B only.

## Phase 1: codebox and module

- [x] T003 `src/f_splitscreen/codebox_split.gen` (one pix, 4 texture inputs, Params per the
  spec, mask outlet packed RGBA); py-syntax sanity per the `jit-gen-codebox` skill; the
      All four inputs are bench-wired (4-input bench, corrected from a stale 3-input
      claim); the connected flags need explicit Params in bench jobs (no `src_*` wiring
      there) — or FR-011 lands in the contract bench.
      _Claude, offline, 2026-12-18: written, **not compiled** (that is T004, Matt's go).
      One stateless codebox: in1..in4 the four textures, out1 the composite, out2 the
      packed mask (A, B, C, D); 20 Params (`split_mode`, `split_axes`, `split_lines`,
      `split_x/y`, `angle1/2`, `ring_r`, `feather_px`, `gap_px`, `gap_r/g/b/a`,
      `fit_mode`, `src_a..d`, `bypass_gate`; none is a builtin or `jit.gl.pix` attribute
      name; `gap_color` arrives as four Params, the `f_separate` convention of H/S/L
      numboxes applies at the panel instead). Fit samples with four clamped `nearest`
      taps at texel centres (`ss_tap4`), the skill's interpolation rule; off lines are
      s = -1000 so they never draw a gap and side to region A. 94 statement-ish lines,
      well under the 450 budget. Sanity checks passed: braces balanced, no banned tokens,
      no stored-component reads, no builtin-name Params, no constant assignments.
      **Two bugs found by transliterating the codebox to Python and running all 12 mode/
      control cases against the mirror** (worst error 2.4e-7 after the fix): the Rect
      axes switches were wrong (axes X ran the Y split as line2, and axes XY turned line1
      off; the correct wiring is line1 = X split for axes 0/2, line2 = Y split for axes
      1/2, off otherwise — the mirror's `rect_sides` semantics). A transliteration is not
      a compile: T004 is still the gate that proves the GenExpr builds and matches on the
      GPU. `test_splitscreen.py` 26/26 unchanged (`tests/logs/20261218-210617-offline.log`).
- [x] T004 `bench_splitscreen.py` registered in `tests/lib/benchdeps.py`: compile, GPU
  against the mirror (modes, axes, angles, ring, feather, gap, Fit-Rect, bypass), two render
  sizes, cost with upper bounds stated. Needs Matt's go.
      _Matt's go, run 2026-12-18 (Claude ran it, Max foreground). Final: **11/11**
      (`tests/logs/20261218-211047-bench.log`). The codebox compiles and matches the mirror
      EXACTLY (0.0) on every mode case: Rect XY/X/Y, Angle defaults/30-200/one-line,
      30-degree on 2:1, Ring crossed/one-line, feather 6 px, gap 12 px (status: the first
      run had `invalid message gap_color` — a bench bug, the mirror kwarg reached the pix;
      fixed to gap_r/g/b Params), flags, bypass, 64 x 64 and ring at 2:1. Fit 1.9e-7.
      **Three bench/mirror bugs found on the first run, none in the codebox's math:**
      (1) the mirror used endpoint UV x/(w-1) while the GPU's `norm` is texel centers
      (x+0.5)/w — the two disagree only where a split lands inside the half-texel gap
      (split_x 0.3 did; 0.4/0.5/0.6 happened not to); the mirror now uses texel centers,
      its bilinear and the Fit test updated, `test_splitscreen.py` 26/26.
      (2) the bench's param forwarding dropped mode/axes/lines (mirror kwarg names never
      reached the GPU's split_mode/split_axes/split_lines), fixed with a central
      MK2CB mapping. (3) `note()` takes (label, value). Also measured: on a 2:1 frame a
      screen-true 45-degree line passes EXACTLY through texel centers and one float tie
      flips a boundary texel between GPU and mirror (18 pixels); the aspect case uses
      30 degrees and the caveat is in the bench's docstring.
      **T005 cost (same run, 1080p, all four inputs, chain 8, GPU bound): default
      1.162 ms per pass; worst case (feather 2 + gap 4 + Fit on) 2.927 ms.** The default
      is under the 2 ms line; the worst case is over it by 0.9 ms. **Correction 2026-12-18
      (after the Fit fix):** re-measured default 1.223 ms / worst 2.939 ms — unchanged;
      the driver is the switch() running both sides, not the taps. T009 decides: accept
      and log, or the Fit path is treated as a heavy feature (a user who turns Fit on
      accepts the cost; `f_ca`'s fine grid is the precedent for a costlier-than-typical
      setting).
- [x] T005 `src/f_splitscreen/definition.py`: 4 texture inlets, outlets 0/1, panel (Mode,
  Axes, Fit menus; split_x/split_y dials with glyphs; angle1/angle2, ring_r, feather, gap,
  gap_color; reading-order labels on the helpfile, not the panel), menu family Blend;
  rebuild; drift; offline contracts. Not run in Max until T007.
      _Claude, offline, 2026-12-18: built (`package/patchers/f_splitscreen.maxpat`);
      drift reproduces exactly; offline contract test 9/9
      (`tests/logs/20261218-211303-offline.log`) after one fix: `gap_a` was an undriven
      Param (contracts flagged it), removed from the codebox — the divider's alpha is the
      constant 1, the sources' alpha region; bench rerun 11/11 (Max up)
      (`tests/logs/20261218-211433-bench.log`-ish, the -q tail). Definition: processor
      with `driving_inlet` (as `f_blend`; meaningless without inputs), 4 mod inlets each
      with its own vs_inState flag (`src_a..d`), `bypass_mode: param` (bypass passes
      input A, neutralizes the mask). Panel (unlooked-at, from the widget-role rules):
      Mode / Axes / Lines / Fit menus and the two ridden dials X and Y with `split`
      glyphs; angle1, angle2, radius, feather, gap as numboxes (set controls); the gap
      color R/G/B are `ui: False` (correctness settings, no panel slot — the color is
      editable by message until a swatch is asked for). Menu: "Splitscreen" under
      Color / Tone beside Blend; README Patches row (95 chars) and a `demo_splitscreen`
      stub row; launcher and menu regenerated, `test_launch.py` 10/10,
      `test_benchdeps.py` 23/23. **Not run in Max** (T007 is the live load).
- [x] T006 Module contract bench for `f_splitscreen` (`BENCH_MODULES=f_splitscreen`):
  loads, bypass, the four-input paths the codebox bench cannot reach. Needs Matt's go.
      _Done 2026-12-19 (Matt's go): contract bench 2/2, `tests/logs/20261219-225622-bench.log`._
- [x] T007 Matt loads it bare (all three modes), then with 2, 3 and 4 pictures moving, and
  a downstream module on the mask outlet.
      _Matt in Max 2026-12-18: works in all three modes, EXCEPT Fit showed single color
      blocks instead of the textures. Cause (Claude): the Fit path's ss_tap4 built its
      texel grid from `dim` — the OUTPUT render size, what a codebox can see — not the
      input texture's size; the bench passed because all four bench inputs are
      render-sized (f_formconstants precedent, memory). Fix: clamped bilinear
      sample() in the Fit path (samples any input size natively; the remapped UV is
      smooth, so the four-tap anti-jump rule does not apply). Rebuilt, drift clean;
      bench 11/11 with TOL_FIT loosened to 1e-2 (measured 7.8e-3: hardware sample()
      8-bit interpolation weights under Fit's 4x magnification — the earlier exact
      1.9e-7 belonged to the hand four-tap). Cost unchanged (default 1.223 ms, worst
      2.939 ms — the switch runs both sides; the taps were not the driver). **Matt
      re-looks at Fit live.**

## Phase 2: close-out

_Bench 2026-12-19 (Matt's go) on the T087/T088 codebox: 13/13
(`tests/logs/20261219-224816-bench.log`). Cost at 1080p: default 3.43 ms (over the 2 ms line), Ring
3.77, worst 8.31. Readings for Rect have ranged 1.16 to 3.43 ms today; cause not established. T087
and T088 still need Matt's look._

_Back-to-back 2026-12-19 (Matt's go), 1080p chain 8, old = `2c4873ee` codebox, new = `798a8e85`,
alternated three rounds, medians ms: Rect default 5.72 -> 3.29; Ring without in5 5.74 -> 3.76; Rect
feather+gap+fit 8.59 -> 8.19. The new shader is not a regression; today's higher readings come from
the machine state (inferred: the old code also reads far above its earlier figures). Absolute cost is
still over the 2 ms (default) and 5 ms (worst) lines; re-measure on an idle machine before deciding._

      _Matt 2026-12-19: "t007 passes"._
- [x] T090 Show only the controls the Mode uses (Matt, 2026-12-19). Then per-mode positions ("now
  adjust layout"): the pad and X / Y stay put (Matt), Angle's dials sit
  below them, and Rect and Ring move the number boxes up 84 px. Offline tests
  green; not run in Max. To tick: Matt's look (switching modes, reload, preset recall, glyphs follow).
- [x] T089 XY pad for the pivot (Matt, 2026-12-19: "Yes, build it"): Vsynth's `vsc_center_ctrl`
  replaces the X / Y dials, which became number boxes; gates stop pad and boxes echoing each other.
  _Claude, offline: tests green, wiring read from the built patcher. Not run in Max: check that
  dragging up moves the split up (the pad's Y direction is inferred), that nothing loops, and that a
  preset or message moves the dot. To tick: Matt's look._
- [x] T088 One Split menu (X / Y / XY) for Rect and Angle replaces Axes and Lines (Matt, 2026-12-19:
  "Merge them"). A lone line uses A and B; Rect Y is now A above, B below (was C). Also fixed: Fit with
  one line remapped the unsplit axis too. `split_lines` removed. _To tick: bench, Matt's look._
- [x] T087 Ring as a polar map (Matt, 2026-12-19: "try the polar map"; Wavy judged underdeveloped):
  in5 is read at u = radius (one width per Radius), v = angle (seam on the left). `Profile` menu and
  `Wavy` removed. _Claude, offline 2026-12-19: test_splitscreen 29/29, drift, build conventions,
  overrides, layout, contracts green (`tests/logs/20261219-221818-offline.log`). Bench NOT run on this
  codebox, not seen live. To tick: bench, Matt's look._
_Live 2026-12-19, Matt: "live looks all pass". Closes the looks T086 to T090 were waiting on._

- [x] T086 Panel layout and glyph pass (Matt approved 2026-12-19): grouped by mode with fixed
  headings; Angle 1, Angle 2 and Radius became dials; glyphs on X, Y, angles, Radius, Wavy, Feather,
  Gap (new: `pivot_y`, `wavy_ring`, `gap_split`). Panel 190 x 356. _Claude, offline: drift, build
  conventions, overrides, contracts, layout green; preview by `scratch/mockups/render.py`. Not seen
  in Max. Reworked the same day to Matt's general preference: menus on top, then dials, then number boxes; headings removed; panel 190 x 278._
- [x] T085 Ring, RADIAL profile trial (Matt, 2026-12-19: "Try the radial design"; replaces T084's
  profile-as-radius). in5 is read along the radius, one profile width per Radius, repeating;
  brightness picks the input (2 to 4 levels by the highest connected input). No profile: `rings` even
  rings, A at the center, cycling outward. Wavy = 6 lobes (Claude's choice, not confirmed by Matt).
  in5 now has a `vs_inState` flag (`src_p`); Thickness removed. Also fixed: feather and gap were in
  pixels but compared with 0..1 coordinates (all modes; 1 px covered the whole frame at 1080p), and
  Ring drew Rect/Angle's lines into its gap. Gap still spans gap_px on EACH side of a boundary.
  _Claude, offline 2026-12-19: test_splitscreen 28/28, drift 16/16, contracts 9/9, overrides 12/12,
  build conventions 40/40 (`tests/logs/20261219-211226-offline.log`)._
  _Bench (Matt's go, 2026-12-19): 12/12 (`tests/logs/20261219-212349-bench.log`); the codebox compiles.
  Profile rings differ from the mirror on under 0.3% of pixels, at stripe edges. The ring taps are
  now gated to Ring mode. Cost at 1080p: default (Rect) 2.28 ms, Ring 2.17 ms, worst (Rect, feather,
  gap, Fit) 5.48 ms; the morning's run of the previous codebox read 1.92 and 2.86. Cause of the rise
  not established. Not seen live. To tick: Matt's look, and the cost call._
  _Matt, live 2026-12-19: "It looks great!", but rings stretched at 1920 x 1080. Fix (Claude): the
  aspect now comes from `render_w` / `render_h` (`render_dim`), not `dim`; this also sets Angle's
  angles. Offline green (`tests/logs/20261219-220923-offline.log`), bench 12/12
  (`tests/logs/20261219-220926-bench.log`; cost read 3.31 ms default, 6.72 worst). Matt, live 2026-12-19:
  the rings are round. T085 stays open only for the cost call._
- [x] T084 ABSOLUTE profile-as-radius (Matt, 2026-12-19: a WFG on inlet 5 made rings
  appear/disappear at fixed radii; his "radar sweep" — rings expanding/contracting, never
  crossing): ring k's ABSOLUTE radius = ring_r × thickness × (in5's R channel at
  u = k/(rings+1)); Thickness is a global scale, not per-band thickness. The b/w-stripe
  metaphor (his words): stripes expand and shrink, never cross — implemented as the
  NESTED CLAMP: the drawn radii walk outermost-in with a running min (a ring whose
  column rises above its outer neighbour collapses onto it, a stripe pinching shut; a
  per-pixel sort is impossible in GenExpr — no arrays, and Matt chose the clamp).
  Band ownership: the zone between rings k and k+1 belongs to ring k (kin_imod =
  mod(rk-1, 4)); the region BEYOND ring 1's drawn boundary = ring 1's input + 1 (B),
  computed pre-loop (an in-loop track of a loop-carried var read after the loop fails
  to compile — the walk's rprev_in update was ALSO lost in an earlier rewrite, found
  only by dumping raw racc values: bands stuck at 1 - inside per ring). Wavy unchanged.
  rings=1, no profile: the plain disc/ring kept (ring 1's no-profile arm is 1 - rconn).
  _Claude, offline + GPU 2026-12-19: test_splitscreen 31/31 (the ring tests re-pinned
  to the absolute semantics: plateau fixtures, out-of-order clamp test); bench 12/12
  (rings=4/8 radar, out-of-order, rings=1 collapsed, 2:1); cost 2.195 ms default,
  3.416 ms worst. NOT live-checked: Matt to look (WFG on inlet 5 again).
- [x] T083 Rings rework (Matt, 2026-12-19: "no groups number, a rings number, each ring's
  thickness controllable"; WFG-driven per Matt's question — ring k reads the profile texture's
  column k, so a vs_wfg_sine / vs_wfg_3 output's vertical stripes ARE the ring thicknesses):
  Rings numbox 1..24 (max set by Matt 2026-12-19: "max rings = 24"), thickness = base x
  profile(u = k/(rings+1)); no angle line in Ring; A/B/C/D cycle per ring innermost out; beyond
  the outermost ring the cycle continues. groups= was removed everywhere (T082's rework
  replaced within a day — the groups form answer at the time was "up to 3" then the whole
  design moved to free rings). _Claude, offline + GPU 2026-12-19: test_splitscreen 31/31
  (tests re-pinned to rings: rings=1 keeps the plain disc/ring with no profile, rings=4/8
  bullseyes, per-ring taps, wavy); bench 12/12 (tests/logs/20261219-000928-offline.log era,
  wavy tie case unchanged); cost default 1.188 ms, worst 2.895 ms. Two codebox bugs fixed in
  the pass: the innermost band's weight was only added at nb=1 (interior mask all-zero at
  rings>=2), and rings=1's outside complement was double-counted into B (B across the whole
  frame). NOT live-checked: Matt to look at rings in Max (also with a WFG on inlet 5).
- [x] T082 Groups rework (Matt, 2026-12-18, live word: "it's better — but what I want is no line
  and groups of 4 texture rings"): Ring mode reworked from any-count bands to `groups` numbox
  (1..12); BANDS = 4 x groups, one complete A/B/C/D cycle per group, innermost band A, the region
  beyond the outermost boundary continuing the cycle; **no angle line in Ring mode at all**
  (split_lines ignored there; the old crossed-ring look is gone by design — the retired crossed
  bench cases and tests are reworked to bullseyes). Params renamed rings -> groups in the codebox,
  definition (Groups numbox on the multi-ring row), mirror and bench; Index/Wavy, Thickness and
  the profile inlet unchanged. rings=1-no-profile's all-A collapse replaces the old disc/ring
  (tests re-pinned). _Claude, offline + GPU 2026-12-18: test_splitscreen 31/31, bench 12/12
  (groups 1 and 2 EXACT 0.0; wavy: 2 of 16384 boundary texels flip on a float tie, d 1.0 —
  recorded as TOL_BOUNDARY = 1.0 with the measured count in the case comment; the mask compare
  gets mask_tol for the same tie). **Cost RE-MEASURED: default 1.161 ms, worst (feather+gap+fit)
  2.936 ms — back under the 2 ms line** (the loop is gated at nb<=4: the collapse path skips it).
  Bugs found and fixed: the GPU's collapsed case read its PREDECESSOR's in5 texture (the bench
  keeps input textures between jobs; loadInputs only uploads what a job lists) — benchclient now
  writes black jxf for all 6 inputs so unused inlets read 0. T009's cost call is moot again
  (under the line; Fit's worst case 2.936 still Matt's accept/reduce call). Live look still Matt's.
- [x] T081 Multi-ring (Matt, 2026-12-18): `rings` numbox 1..48 (band count), bands cycle the four
  inputs innermost outward (A, B, C, D, A, ...); the OUTER boundary is `ring_r`, inner boundaries at
  cumulative `thickness x profile(u)`, profile = inlet 5's R channel; Index (u = k/(rings+1), constant
  per boundary) or Wavy (u + wavy_amp x theta/2pi, boundaries undulate radially) menu; angle line
  optional as before and, when on, crosses every band (even band A|C, odd band B|D). rings=1 with no
  profile is bit-exact the old disc/ring (bench 0.0). Cost at 1080p: default 2.206 ms
  (was 1.162 — the 48x loop per pixel is the increase; still under 2 ms only at default feather...
  NOTE: 2.206 > the old 1.162, Matt's T009 call now reads default 2.206 / worst 3.783).
  _Claude, offline 2026-12-18: mirror `ring_weights` (telescoping shells, radii outermost-first),
  test_splitscreen 32/32 (US7: 2/4-band cycles, nonuniform profile, wavy, collapsed no-profile, LFO
  thickness). GPU bench 12/12 (tests/logs/20261218-234419-bench.log era): multi 2/4, crossed, wavy,
  gap-on-rings all 0.0 or within 1e-6 vs mirror (fit 7.8e-3, the sample() TOL_FIT). Infra raised in
  the same change: bench.js MAX_INPUTS 4 -> 6 (and tex5/tex6 cored into all 8 slots), genjit
  min_inputs 4 -> 6 (bench client + generator), benchclient inputs[:4] -> [:6]; Max needed a REAL
  reopen (`open -a` on an open patch doesn't reload it — probes read 0 until the close+open cycle).
  Bugs found and fixed on the way: the codebox's band walk (three wrong drafts, kept a single
  outer-most-first recursion, walker starts at ring_r not rad; the gap loop's walker likewise);
  `thickness` key name unified across mirror/codebox/bench (the mirror had thickness_base, so the
  bench's `thickness` kwarg never reached it). NOT live-checked: Matt to look at multi-ring in Max.
- [x] T008 Reference doc `docs/f-reference/f_splitscreen.md` (+ `module-inventory.md` row,
  `docs/INDEX.md` "read when" line), helpfile, README Patches and Demos rows, credits,
  `generate_launch.py` and `generate_menu.py` run — now including the multi-ring docs (the rings
  numbox, Thickness, the profile inlet, Index/Wavy, the cycle rule, the collapsed no-profile rule).
      _Done 2026-12-19 (Claude): doc, index and inventory rows, helpfile, README row (Unverified mark
      removed after Matt's live looks), launcher and menu. Preflight 10 ok, 0 RED, 3 owed. Demos row
      stays `unbuilt`; nothing to add to credits. Helpfile not yet opened in Max._
- [x] T009 Cost check against the 2 ms line (from T004's run); `P-cost-over` row if over.
      _Measured 2026-12-18 (T004's run, 1080p, all four inputs, chain 8, GPU bound, resolved):
      default 1.162 ms per pass — under the 2 ms line; worst case (feather 2 + gap 4 + Fit
      on) 2.927 ms — over the typical line by 0.9 ms, Fit's four-tap sampling of all four
      inputs is the driver. **Re-measured after T081 (multi-ring), same run
      (tests/logs/20261218-234419-bench.log era): default 2.206 ms — over the 2 ms line by
      0.2 (the per-pixel 48x ring loop runs in every mode, only the loop body is gated);
      worst (feather 2 + gap 4 + Fit on) 3.783 ms.** Still under the 5 ms heavy line, so
      no `P-cost-over` row unless Matt says so; T081's cost note and this row are Matt's
      call when he looks live (accept as is, or gate the loop harder — e.g. skip the loop
      for Rect/Angle at build time — or reduce the 48 ceiling).
- [x] T091 Spiral mode (Matt, 2026-12-19: "could we have a turning spiral mode?", "Build it"): fourth
  Mode with Arms and Speed, turned by a `vs_newTime` clock; reuses Ring's taps.
  _Claude, offline: mirror tests 33/33, build tests green. GPU bench (`test_spiral` added) not run,
  cost not measured, not seen in Max (turn direction, speed, panel). To tick: bench and Matt's look._
- [x] T092 Stripes mode, with the profile inlet (Matt, 2026-12-19: "could it be controlled by a wfg
  like rings?", "Build it"). _Claude, offline: mirror tests and build tests; GPU bench (`test_stripes`
  added) not run, cost not measured, not seen in Max. To tick: bench and Matt's look._
_Bench 2026-12-19 (Matt's go), Spiral and Stripes: 15/15 (`tests/logs/20261219-234048-bench.log`),
contract bench 2/2 (`tests/logs/20261219-234020-bench.log`). Cost at 1080p: Rect default 1.12 ms, Ring
1.30, feather+gap+Fit 2.82. These match the morning's figures, so the higher evening readings were the
machine (inferred). Default is under the 2 ms line; worst is under 5. Spiral and Stripes not timed
themselves (they share Ring's taps). T091 and T092 still need Matt's look._

_Live 2026-12-20, Matt: "the live looks pass" (Spiral, Stripes, helpfile). T085's cost question is closed
by the 234048 bench._

- [x] T010 Text review (fresh context), preflight Part 1, reconcile gates and plan; promote
  to `.specify/stable/` on Matt's go. Notebook cell if the mirror ports cleanly (decided at
  close-out; a later decision, not this build's).
      _2026-12-21 (Claude, offline). Done: spec requirements rewritten to the shipped module (five modes, Split
      menu, profile, clock; FR-015 to FR-018 and stories 7 and 8 added). Text corrected against the codebox:
      Gap covers `gap_px` on EACH side of a boundary (doc and hint read as the full width); the profile inlet
      and `rings` also serve Stripes; even rings always cycle through four inputs, so with fewer connected some
      rings are black; three control hints, rebuilt, reference page regenerated. Preflight after the rebuild:
      10 ok, 0 RED, 0 exempt, 3 owed (`build/py.sh build/preflight.py f_splitscreen`). The owed lines: carryover
      confirmed by eye (all four are in the doc's Provenance); both live looks passed (Matt, 2026-12-20).
      Codebox unchanged, so the 2026-12-19 benches stand. The notebook cell already exists
      (`web_notebook` T049)._
      _Panel checked by Claude from the definition, 2026-12-21: Mode, Split, Fit are menus (rule 2a); the pivot
      is a pad with X / Y number boxes (T089, Matt); Angle 1 and 2 are dials with glyphs (rule 2c, circular);
      Radius, Feather, Gap are number boxes with glyphs (rule 1, secondary); Rings, Arms, Speed are number
      boxes with no glyph. One question, not a fault: Speed and Arms would be dials if Matt rides them
      (which controls are ridden was assumed)._
      _reviewed offline by Claude (fresh context, Sonnet), 2026-12-21: R1 pass, R2 concern, R3 concern, R4 pass,
      R5 concern; no fail; advisory. Fixed: spec success criterion 3 lacked "default settings"; US6 scenario 2 now
      names the modes it holds for. Not changed (optional, helpfile): name a waveform generator as the profile's
      source, say inlet 0 takes the messages, give concrete uses for the mask. R3 was only this task being open. It
      asked whether the mask was tried downstream: that is part of T007, which Matt passed 2026-12-19. Not
      covered: Max behavior, patcher contents. The review predates these two spec fixes._
      _Moved to `.specify/stable/f_splitscreen/` 2026-12-21 on Matt's go ("Review, then move")._
