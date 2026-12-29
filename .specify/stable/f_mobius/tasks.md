# Tasks: f_mobius

_Last updated: 2026-05-26_

## Phase 0 — Codebox

- [x] T001: Write codebox code (params, identity path, inversion path, blend, fract wrap, bypass)
- [x] T002: Paste into scratch patch; verify passthrough — `invert=0, rotate=0, zoom=0.5` → pixel-perfect
- [x] T003: Verify inversion — `invert=1, cx=0.5, cy=0.5` → inside-out, center expands
- [x] T004: Verify rotation — `invert=0, rotate=0.25` → 90° rotation of sampling coordinates
- [x] T005: Verify singularity guard — `invert=1, cx=0.5, cy=0.5`, cursor near center — no NaN / no frozen band

## Phase 1 — Bpatcher Wrapper

- [x] T006: Write Python build script for f_mobius.maxpat
- [x] T007: Run script; open patch in Max; verify no load errors
- [x] T008: Confirm signal flow — texture in → pix → texture out
- [x] T009: Confirm all 6 params respond (cx, cy, rotate, zoom, invert, bypass)
- [ ] T010: Confirm autopattr present; state saves and restores with parent patch
- [ ] T011: Confirm moduleSize.js chain fires on load
- [x] T012: Load in Vsynth signal chain; verify no context errors

## Phase 2 — Performance Validation

- [ ] T013: Drive cx/cy via xy encoder (named messages on in1) — confirm routing works
- [x] T014: Tune zoom range empirically — settled on pow(10, (zoom-0.5) * 5.0)
- [x] T015: Explore loxodromic territory — invert 0.2–0.8 + rotate; behavior understood
- [ ] T016: Compose with f_droste — verify both orders work, no artifacts

## Phase 3 — Documentation

- [ ] T017: Write docs/f_mobius.md (as-built: params, signal chain, usage, known behaviors)
- [x] T018: Update README.md — status to ✅ Working
- [ ] T019: Update HANDOFF.md

---

## Maintenance (2026-10-12 audit)

- [ ] T020: Resolve the open "f_mobius performance gap" note in
  ideas/scratchpad.md (limited in use, missing animation-friendly
  handles — never profiled): a param/handle audit pass. Filed here
  rather than moving the folder: one investigation task doesn't by
  itself drop the module below stable/'s bar — if it turns into real
  work, move it off stable/ then (.specify/maintenance/SKILL.md).

- [x] T021 **Tier-1 NumPy mirror (omp run mirror-build-1, landed 2026-10-19).** `tests/modules/mobius/{mobius_mirror,test_mobius}.py`, 10/10 offline. Checks: identity at neutral, the doc's zoom law 10^((zoom - 0.5) * 5), rotation and 1/z in complex float64, period under fract(), and a generic-parameter check (angle, zoom, centre and invert together; added 2026-10-20 after review found only special angles and the default centre were tested). See `HANDOFF.md` 2026-10-19.

## Two paths (2026-12-27, Matt's call: Möbius default, Joukowski second)

- [x] T022 `inv_path`: a true Möbius path (default) beside the old blend, now Joukowski; Inv 0-1 under Möbius,
  0-10 under Joukowski; panel labels above the dials (`8a727744`). Offline test 12/12; range switch passed
  Matt's look, live.
- [x] T023 GPU bench (2026-12-28, Claude, in Max): `tests/modules/mobius/bench_mobius.py` written, 5/5
  (`tests/logs/20261228-165751-bench.log`); module contract bench 2/2 (`tests/logs/20261228-165802-bench.log`). The GPU matches the mirror once each pixel is compared with
  nearest or bilinear: `sample()` reads nearest where the warp shrinks the picture. 1080p: default at most
  0.77 ms, Mobius Inv 0.5 1.03 ms.
- [ ] T024 Not tried: a preset saved in Joukowski with Inv above 1 may come back clipped to 1.
