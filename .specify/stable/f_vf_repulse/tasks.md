# Tasks: f_vf_repulse

No `tasks.md` existed before this maintenance pass (2026-10-09,
`.specify/maintenance/SKILL.md`) — only `spec.md`; this module never had a
plan/tasks pipeline completed (`spec.md`'s own status note: "audit and
build sign-off still open"). Folder moved back from `stable/` since it's
gaining real tasks. Full findings in `.specify/maintenance/status.json`.

---

- **T001 — convention, high priority: the reference doc's central claim
  about this module's bypass behavior is wrong, and resolves its own
  open question incorrectly.** `docs/f-reference/f_vf_repulse.md` states
  bypass "passes the *source texture* through, not a neutral vecfield,"
  cites the codebox as `mix(field, sample(in1,uv), bypass)`, and flags
  this as a deliberate divergence from the rest of the vecfield family
  "worth confirming... intentional." The actual shipped codebox in
  `definition.py` is `mix(vec(field_x, field_y, 0.5, 1.0), vec(0.5, 0.5,
  0.5, 1.0), bypass)` — bypass mixes to a **neutral field**, matching
  `f_vf_vortex`/`f_vf_vortex_multi` and the rest of the family. There is
  no divergence; the doc's own uncertainty was based on describing code
  that isn't what's shipping. Rewrite the Parameters row, the Signal
  Flow/Algorithm pseudocode, and the Notes section's open question (which
  this resolves — not "confirm intentional," but "doc was wrong, already
  matches convention").

- **T002 — bench: no contract coverage, and this exact gap is why T001
  went unnoticed.** No `BYPASS_EXPECT` entry in `tests/contracts/bench_modules.py`
  — a single automated check of "does out1 equal a neutral field under
  bypass" would have caught the doc/code mismatch in T001 immediately
  instead of it sitting undiscovered. No tier-1 mirror either (predates
  Verification Tiers); the 16-sample ring + 4-mode branch is more
  involved than most generators audited so far and would benefit from
  one, though it's a reasonable candidate for a deliberate, recorded
  skip instead if Matt judges the per-mode branching not worth mirroring.
- **T003 — perf: no cost measurement.** 16 ring samples × luma dot
  product per pixel, single-pass (no multi-stage chain, unlike
  `f_sirds`/`f_vf_seeds`) — moderate sample count but architecturally
  simple. Lower priority than `f_sirds`'s finding, but still an unmeasured
  cost on a module that's one of the more sample-heavy single-pass
  generators in the library.

- [x] **Tier-1 NumPy mirror (omp run mirror-build-2, landed 2026-10-20).** `tests/modules/vf_repulse/{vf_repulse_mirror,test_vf_repulse}.py`, 22/22 offline. Checks: ring geometry and the four modes in float64, the reach remap, bypass mixing to a neutral vecfield. Doc corrected to follow the codebox (Matt, 2026-10-20): it said the source texture passes through on bypass (algorithm block and Notes), and the algorithm block now includes the norm remap into [reach, 1-reach]. See `HANDOFF.md` 2026-10-20.

## 2026-12-25 (Claude, offline)

- [x] T001 closed, but its premise was wrong: the shader mixes to neutral, yet the toggle is native `@bypass`, which skips the shader, so the picture does pass through. The doc's first version was right about the behavior, and the 2026-10-20 correction made it wrong. Doc corrected again. The neutral mix was the fix of 2026-06-18 (`HANDOFF.md` at `a608b770`), which never took effect.
- [x] T002 closed: the contract bench covers this module without an entry (a processor's outlet 0 must equal its input under bypass). It ran today with no issue reported for it (`tests/logs/20261225-010921-bench.log`). The mirror exists (2026-10-20).
- [x] T003 Cost, bench 2026-12-25 (Claude; `tests/logs/20261225-125915-bench.log`): at most 0.75 ms at 1920 x 1080 and at most 0.36 ms at 512 x 512, all four modes. Upper bounds: the pass was too cheap for the bench to resolve. Under the 2 ms target.
- [x] T004 DECIDED (Matt, 2026-12-25: "Make it neutral"). Built the same day: `bypass_mode: "param"`, `Param bypass_gate`, a `BYPASS_EXPECT` entry, exemption removed. Offline tests pass.
- [x] T006 Contract bench for this module 2026-12-25 (Claude; `tests/logs/20261225-125852-bench.log`): 2/2, bypassed outlet 0 is the neutral field.
- [x] T005 Matt's sign-off, live, 2026-12-25: "Both pass" (the demo patch, with the four modes and bypass; and the helpfile). Moved to `stable/`.
