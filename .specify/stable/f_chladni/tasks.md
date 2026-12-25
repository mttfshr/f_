# Tasks: f_chladni Refactor

_Last updated: 2026-06-17_
**Spec**: `.specify/stable/f_chladni/spec.md`
**Plan**: `.specify/stable/f_chladni/plan.md`

> Previous tasks (T001–T034) are superseded by the 2026-06-17 reframe.
> Completed work retained: rename (T001–T005), ph0 fix (T006–T008), view_mode verification (T029–T030).
> **Reconciled 2026-12-25 (Claude, from the record and the code; see the last section).** The boxes in Phases 0 to 3 and 5 were ticked then, not as the work was done.
> Audio companion patch (T009–T019) and EEG companion patch (T020–T028) are superseded — companion patch interface changes from 8 amplitudes to note + amp.

---

## Phase 0: Scratch Patch

- [x] T100 Create scratch patch `~/Vsynth/patterns/chladni_scratch.maxpat` with `jit.gl.pix`, `note` and `amp` float params, `dishradius`/`reflectamt`/`linesharpness` params, luma out
- [x] T101 Implement Mode A codebox: map `note` linearly across Bessel zero span (z0=2.4048–z7=11.0864); blend between two adjacent modes
- [x] T102 Implement Mode B codebox: resonance snap — compute distance from `note` to each Bessel zero; weight modes by falloff curve (Gaussian or 1/d²); `spread` param controls falloff width
- [x] T103 Evaluate Mode A in Max: does pattern transition feel smooth and useful, or visualizer-like?
- [x] T104 Evaluate Mode B in Max: does pattern snap feel sculptural? What `spread` value feels right?
- [x] T105 Determine preferred MIDI range: which octave span gives expressive mode navigation?
- [x] T106 Write `.specify/stable/f_chladni/scratch_notes.md`: record observations, preferred behavior, MIDI range, whether `spread` param is worth keeping

**Checkpoint**: Written notes exist. Mode selection behavior decided. MIDI range decided. Proceed to Phase 1.

---

## Phase 1: Definition Rewrite

- [x] T107 Rewrite `src/f_chladni/definition.py`:
  - Params: `note` (float, 0–127), `amp` (float, 0–1), `dishradius`, `reflectamt`, `linesharpness`, `view_mode`, `ph0`, optional `spread`, `bypass`
  - Three outlets: `{"comment": "luma"}`, `{"comment": "vecfield", "signal_type": "float32"}`, `{"comment": "magnitude"}`
  - `pix_type: "float32"` (required for vecfield outlet)
- [x] T108 Write codebox implementing chosen mode selection behavior from scratch patch
- [x] T109 Add vecfield gradient computation: evaluate `total` at `norm + epsilon` offsets; central difference → gx, gy; encode as f_vecfield (RG, 0.5=zero)
- [x] T110 Calibrate `epsilon` for gradient: should resolve mode-scale features without aliasing (start ~0.004, same as fieldmap default)

**Checkpoint**: definition.py complete; codebox reviewed; ready to build.

---

## Phase 2: Build + Verify

- [x] T111 Run `build/py.sh build/build_patcher.py src/f_chladni/definition.py`
- [x] T112 Open `package/patchers/f_chladni.maxpat` in Max; verify loads without errors
- [x] T113 Test `note` param: sweep 0–127; confirm pattern reorganizes across modes
- [x] T114 Test `amp` param: sweep 0–1; confirm output scales correctly
- [x] T115 Test `ph0`: confirm global phase shift visible across all modes
- [x] T116 Test `view_mode`: confirm circular ↔ strip blend smooth
- [x] T117 Run `tests/run.sh tests/contracts/test_module_contracts.py` (replaced `audit_interface.py`); resolve any issues

**Checkpoint**: Bpatcher verified in Max. Audit passing. Both outlets present.

---

## Phase 3: Vecfield Outlet Verification

- [x] T118 Route f_chladni out2 → f_caustic; confirm caustic accumulation at nodal lines
- [x] T119 Route f_chladni out2 → f_vf_warp with source texture; confirm warp toward nodal lines
- [x] T120 Route f_chladni out2 → f_vf_glow; confirm glow organized along nodal geometry
- [x] T121 Document signal chain recipes in `docs/f-reference/f_chladni.md`

**Checkpoint**: Vecfield outlet verified with at least two consumers. Recipes documented.

---

## Decision 7: out3 magnitude scalar + gain param (2026-07-12)

**Phases 0-3 above confirmed already shipped in production** (`note`/`amp`
interface, dual luma+vecfield outlet, verified working). This section is
new work: Decision 7's out3 magnitude scalar + `gain` param, now built
and confirmed in Max.

- [x] T133 Add `gain` param and `out3` outlet to `definition.py`, `out3 = clamp(abs(total)*gain, 0, 1)`, black on bypass
- [x] T134 Rebuild via `build/build_patcher.py`; validate JSON
- [x] T135 Verify in Max: `gain` affects only `out3`, confirmed no effect on `out1`/`out2`; `gain=1.0` default confirmed visually correct, no further tuning needed
- [x] T136 Rewrite `docs/f-reference/f_chladni.md` to reflect as-built state (was badly stale, pre-2026-06-17 reframe)
- [x] T137 Update HANDOFF.md and README.md if needed

---

## Phase 4: Companion Patches (parked: gate `P-chladni-audio`; does not hold the module)

- [ ] T122 Design audio→note mapping: sigmund~ pitch output → MIDI note scaling; document approach
- [ ] T123 Create `patchers/f_chladni_audio.maxpat`: sigmund~ or pitch follower → `note`; peakamp~ → slide~ → `amp`; master gain; outlet contract `note <int>` / `amp <float>`
- [ ] T124 Test audio companion with mic: note input tracks pitch; amp responds to dynamics; figure animates sculpturally
- [ ] T125 Design EEG→note mapping: decide between weighted centroid and highest-amplitude band; document reasoning
- [ ] T126 Create `package/patchers/f_chladni_eeg.maxpat`: Muse OSC → note + amp; line smoothing ~150ms; outlet contract matches audio companion
- [ ] T127 Test EEG companion with Muse: smooth animation; no 10Hz stepping visible

**Checkpoint**: Both companion patches working. Outlet contracts consistent.

---

## Phase 5: Docs + Registration

- [x] T128 Update `docs/f-reference/f_chladni.md`: new architecture, params, signal chain, outlet contract, recipes
- [x] T129 Verify f_modules registration is correct (signal_type may have changed)
- [x] T130 Update README.md description if needed
- [x] T131 Commit all changes in logical units
- [x] T132 Update `HANDOFF.md`

**Checkpoint**: Docs consistent with as-built state. Build complete.

---

## Maintenance (2026-10-12 audit)

- [x] T138: Profile whether a bypass_gate guard (or a cheaper gradient)
  is worth it: the vecfield outlet's central-difference gradient calls
  modal_A/modal_B 4 more times on top of the center evaluation — ~5
  full modal evaluations per pixel (each 8+ cos/exp/atan2 terms), all
  running full cost while bypassed. This is the one genuinely heavy
  param-bypass codebox among the Tier-B trio (stipple/split are
  single-pass trivial kernels where a guard would save ~nothing).
  Same profiling session as glow/prism/streak would cover it.

- [x] T138a (2026-10-13): Profiled on the live bench
  (`tests/records/spike_four_module_cost.py`, 512², chain=128, median of 3):
  ~0.0199 ms/pass active, ~0.0243 ms/pass bypassed — **not GPU-bound
  even at chain=128** (upper-bound figures only, below the bench's
  CPU-overhead floor at this resolution/chain). The ~5 modal
  evaluations/pixel are confirmed negligible at practical resolution
  regardless of bypass state; no bypass_gate guard or cheaper gradient
  is warranted on cost grounds alone.

- [x] T139: Record a tier-1 decision: the closed-form modal field is
  directly NumPy-mirrorable (mode A blend + mode B Gaussian-resonance
  weights, plus the gradient), or write the deliberate skip. Also fix
  the stale definition.py path reference in this file (now
  src/f_chladni/definition.py).
- [ ] T140: (f_chladni_audio) Do T124: verify with a mic that note
  tracks pitch and amp responds to dynamics — that single unchecked
  task is the whole content of README's ⚠ "Unverified" on the companion
  patch. **2026-10-22: the shipped patch has no `note`/`amp` to verify**
  (it is the 8-band filterbank, see T141). Until T123 builds the
  `note`/`amp` patch, the real check is that the shipped one's bands
  track an instrument (and the Log/Bessel switch, see T141).
- [x] T141: (f_chladni_audio) Write docs/f-reference/f_chladni_audio.md
  **Done 2026-10-22.** The doc describes the patch as built. **The
  original premise was wrong:** the shipped patch is NOT the
  sigmund~/peakamp~ `note`/`amp` companion. It is the superseded 8-band
  filterbank (8 band-pass `biquad~` resonators, abs~/slide~ envelope
  followers, `m0amp`–`m7amp` messages every 20 ms), a contract `f_chladni`
  no longer implements. So T123 stays OPEN (the `note`/`amp` patch does
  not exist), and T122 is not closed by this. The README row, the
  `f_chladni.md` Companion Patches section and `.specify/plan.md` were
  corrected to match. The doc also records a likely bug read from the
  wiring (not tested in Max): `[select 0 1]` is fed from the umenu's text
  outlet, so the Log/Bessel switch probably does nothing and the
  filters stay on the typed Log set.

- [x] T142 **Tier-1 NumPy mirror (omp run mirror-build-3, landed 2026-10-20).** `tests/modules/chladni/{chladni_mirror,test_chladni}.py`, 19/19 offline. Checks: the doc's per-mode formula in float64, rotation symmetry, linear amp and gain, the unit gradient vector, bypass states. Found 2026-10-20 in the float32 NumPy mirror: z_pos came out just past z7 at note 127 and blanked mode 0. Probe P3 (run 2026-10-20) showed the GPU was NOT blank (the old unclamped codebox peaked at out3 0.576), so this was a mirror artifact; the codebox now clamps z_pos with min(., z7) as harmless hardening (mirror and test follow, patcher regenerated), and on the GPU mode 0 equals the pure mode-7 pattern at note 127 (6e-8). Documented caveat: view_mode = 1 only changes mode 1's own total. See `HANDOFF.md` 2026-10-20.

## 2026-12-25: reconciled and moved to stable/ (Matt's go)

- **T100 to T121:** ticked on the 2026-07-12 entry above ("already shipped in production ... verified working") and `scratch_notes.md` (T106: both modes kept, full 0 to 127 range, `spread` kept). T118 to T120 name three consumers, and no separate look at each is recorded. What is recorded: outlet 1 moves `f_vf_fluid` (Matt, live, 2026-12-24).
- **T128 to T132, T137:** overtaken; docs, README and menu entry exist and preflight checks them.
- **T138:** answered by T138a (cost too small to measure). **T139:** answered by T142 (the mirror exists; the path is fixed).
- **T122 to T127, T140** stay open as the companion patches, under `P-chladni-audio`.
- Fixed in the same change: provenance section, helpfile box enlarged (it cropped the module) and linked, README row no longer promises a working audio companion, and two stale claims in the reference doc (the view dial, fixed 2026-10-26 in `5ee86606`; the field's direction).
