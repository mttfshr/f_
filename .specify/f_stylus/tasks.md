# Tasks: f_stylus

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: probes in Max

- [x] T001 Read and credit a source on wavetable playback and limiting harmonics (`docs/provenance.md` first). Update Sources in `spec.md`. 2026-12-27 (Claude, offline): Redmon's EarLevel series, read as a subagent's summary; no license stated, nothing taken; recorded in `spec.md` Sources. The provenance table row is T019.
- [x] T002 [US1] Scratch patch in `scratch/stylus/`, made by a script: `f_ks` into Vsynth's `vector_tex2audio`, with a `cycle~` pair drawing the circle, at a low level. The quickest way to hear the idea; nothing of it is kept. Made 2026-12-23 (Claude), checked offline only: `scratch/probes/orbit_probe.maxpat`, from `.specify/max_probes/build_sound.py`. Waits for Matt's run (T004). One patch covers T002 and T003, and also plays our crossfade beside Vsynth's reader.
- [x] T003 [US1] Probe patch in the same folder: a 1024 x 2 strip read back every frame for a minute, alone and beside `f_cgl`. It logs the gaps between arrivals (median, 99th percentile, longest), dropped and repeated strips, and script time with ten wave versions (P-5). In the same patch. `f_ks` and `f_cgl` run throughout, so there is no run of the strip alone; frames slowed on purpose were added.
- [x] T004 **[Matt]** Turns audio on, volume low, runs both once and says whether the first is worth playing. First run 2026-12-23 (Matt live, read by Claude, `.specify/max_probes/orbit_result_1.txt`): only Vsynth's reader played (99.9% on the note, frame buzz -63 dB on `f_ks`, -61 on `f_cgl`, peaks reach full scale). The crossfaded sections were silent: a fault in the probe script, fixed, not yet rerun. No readback timing came out of it. Second run the same day (Matt live, read by Claude, `orbit_result_2.txt`): every section passes. Strips every 17 ms (99% within 21 to 39), none missed, 2 frames late. Ten wave versions .26 to .68 ms, writing the buffer .10 to .27 ms. Frame buzz, ours against Vsynth's reader: `f_ks` -58 and -63 dB (Vsynth's is lower), `f_cgl` -57 and -48; frozen -110; frames slowed on purpose -47, 95.6% on the note. Both readers reach full scale on moving pictures, so the soft ceiling (P-7) is needed. Settled: P-3, P-4, P-5, P-9 (default readback mode). **Matt's ear, 2026-12-23:** "as far as I can recall I might have like ours a little better", said in one message with his notes on `f_attractor`; taken by Claude as a mild preference for the crossfaded reader. Go with ours. Whether it is worth playing he did not say; ask at the first live look (T016). Claude reads the log, records it here and settles P-3 to P-5 and P-9.
- [x] T005 **[Matt]** 2026-12-23: yes to a hand-written builder and a drift list entry for `f_stylus` (then `f_orbit`) (plan P-1).

## Phase 1: offline core

**Verify**: test: `tests/run.sh -q tests/modules/stylus/test_stylus.py` -> all pass

- [x] T006 [US1, US2] `package/javascript/f_stylus.js`: average, wave versions, slots, fade length, no script globals inside loops. 2026-12-27 (Claude, offline, Node only). Changes from the plan, not reviewed: 16 slots; version lengths 8192, 4096, 2048, 1024, then 512 (18,432 points a channel a slot against the probe's 20,480); a slot is rewritten only two fades after it stopped being the newest. Script time in Max not measured.
- [x] T007 [US1, US2, US3] `tests/modules/stylus/stylus_mirror.py`: ring, show and the player, one sample at a time. 2026-12-27 (Claude, offline). For T011: four-point reading; on a change of version the old one keeps its old pitch for the 5 ms crossfade. The panel's wave display (US3) has no outlet yet: T014.
- [x] T008 [US1] `tests/modules/stylus/test_stylus.py` with `run_script.js`: 90% of power on the harmonics and 60 Hz buzz 40 dB down, with the arrival gaps recorded in T004; a frozen picture holds its tone; a flat one is silent. 2026-12-27 (Claude, offline): `tests/run.sh -q tests/modules/stylus/test_stylus.py` passes (`tests/logs/20261227-221925-offline.log`, run before the rename from `test_orbit.py`). Made-up drifting pictures: at least 99.9% on the note; buzz -52 to -56 dB steady and -41 to -47 slowed. A one-off on the `f_ks` and `f_cgl` mirrors, not in the test: 98.8% and 99.8% or more, buzz -40 to -49 dB (`f_cgl` slowed is at the limit). Only percentiles of the gaps were logged in T004, so their spread is assumed.
- [x] T009 [US2] Same file: note, radius and center jumps give no step larger than the wave's own; a white flash stays under the ceiling; notes from 40 to 2000 Hz do not alias (60 dB down). 2026-12-27 (Claude, offline): jumps (1.00 times the wave's own) and the flash (0.90 at most) pass. Aliasing passes **below half scale only** (worst -71 dB). **Missed where the ceiling (P-7) bends:** -28 dB at 1318.5 Hz on a fine picture at gain 1; a one-off found -20 dB at 987 Hz at gain 2. The fold-back comes from the ceiling, not the wave reading. **Matt, 2026-12-27: "Accept it"**: the limit applies below half scale; no anti-aliased ceiling. T017 keeps the default Level low.
- [x] CHECKPOINT: commit.

## Phase 2: codeboxes and player

**Verify**: command: `tests/bench.sh -q tests/modules/stylus/bench_stylus.py` -> all pass

- [x] T010 [US1, US3] `src/f_stylus/codebox_ring.gen` and `codebox_show.gen` (`jit-gen-codebox` skill first). 2026-12-27 (Claude, offline, after Matt's "continue"): `codebox_ring.gen` and `codebox_show.gen`, their own text run in NumPy against the mirror by `test_stylus.py` (`tests/logs/20261227-224947-offline.log`). Not compiled in Max. `dim` added to `tests/lib/gen_numpy.py`; `f_rain`, `f_soap` and drift tests pass with it (`tests/logs/20261227-225017-offline.log`). (T012 found the ring's `sample()` reading nearest and replaced it.)
- [x] T011 [US1, US2] `src/f_stylus/codebox_play.gen` for `gen~` (`gen-tilde-codebox` skill first; a trigger is never named `reset`). 2026-12-27 (Claude, offline): `codebox_play.gen`, its own text run one sample at a time by `play_codebox.py` against the mirror, the same to 1e-9 (same log). **Not compiled in gen~**: reserved names, `peek` on two channels, `log2`, `sign`, loop use and cost are unchecked. T014 gives each copy its own `buffer~` name in place of `f_stylus_wave`.
- [x] T012 `tests/modules/stylus/bench_stylus.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): ring and show against T007 at a non-square size; GPU cost at 1080p. 2026-12-27 (Claude, bench, Max 9.2.2): 3 of 3 pass (`tests/logs/latest-bench`, run of 23:06, this checkout). The first run failed the ring by 0.4: `sample()` reads the nearest pixel at these points (matched nearest to 6e-8), so the ring now blends four pixels itself and takes the picture's size as `fw`, `fh`, which T014 sends. Cost at 1080p, upper bounds: ring 0.29 ms, show 0.77 ms. One rerun in between failed with "invalid message" for every Param and passed after the bench was reopened (cause not found).
- [x] T013 [US1, US2] A patch in `scratch/stylus/` that records ten seconds of the player to a file from a fixed wave and a moving one. **[Matt]** runs it once; T008's limits run on the file. 2026-12-27 (Claude, offline): made by `tests/modules/stylus/build_rec.py` into `scratch/stylus/stylus_rec.maxpat` (gitignored), with `check_rec.py` to judge the two files; the checker passes on the mirror's own sound. Not opened in Max. **Run by Matt live, 2026-12-27** (`.specify/max_probes/stylus_rec_result_1.txt`), judged by Claude with `check_rec.py`: all pass. Moving picture: 100.0% on the note, buzz -55 to -59 dB. Still picture: buzz -95 dB or lower, -76 dB off the harmonics, level steady. 60 waves a second, audio load about 1.3. The player compiled in `gen~` as written.
- [x] CHECKPOINT: commit.

## Phase 3: module

**Verify**: command: `tests/bench.sh -q tests/modules/stylus/bench_stylus_module.py` -> all pass

- [x] T014 [US1 to US3] `src/f_stylus/build_stylus_patcher.py`: picture inlet, picture outlet, two audio outlets, panel with the wave and the audio-off note, bypass (`vsynth-bpatcher` and `maxpat-json-authoring` skills first; `references/signal-model.md`). The `demo_stylus` stub row in `README.md` in the same change. 2026-12-27 (Claude, offline): built by `src/f_stylus/build_stylus_patcher.py`, display `f_stylus_display.js`, script outlet 2 feeds it. The demo stub row is in `.specify/demos/status.md` (the table moved there). No drift entry needed. Found by T015: `dim` reads 1 in a live pix, so both passes take the frame size as `fw`, `fh` from the render size; a picture of another size is read as if render-sized. README and menu are T021, so `test_launch`, `test_refpages` and `test_generate_menu` fail until then. Panel not seen on screen.
- [x] T015 `tests/modules/stylus/bench_stylus_module.py`: the picture passes with audio off; bypass is exact; two copies keep their own waves. 2026-12-27 (Claude, live in Max by bench): 1 of 1 passed (picture with circles; two copies, each its own buffer and circle) and `bench_modules.py` for f_stylus 2 of 2 (loads, bypass exact); codebox bench 3 of 3 again. Run with the three files copied into `tests/bench/`, as Max loads the package from the main checkout. Audio was not heard.
- [x] CHECKPOINT: commit.
- [x] T016 **[Matt]** [US1, US2] `f_ks` and `f_cgl`, a held note, then notes; move and resize the circle; freeze the picture. 2026-12-27, Matt, live, on `scratch/stylus/stylus_look.maxpat` (`tests/modules/stylus/build_look.py`), T016 and T017 in one look: "all looks pass".
- [x] T017 **[Matt]** [US3] The circle on the picture and the panel. Two copies as a chord. He sets the default Level and the rest. 2026-12-27, Matt, live: passed with T016. He asked for no change, so the defaults stand (Level 0.25).
- [x] T018 Tuning goes back into `src/f_stylus/` and the mirror; tests rerun. Commit. 2026-12-27: nothing to write back; the look asked for no tuning.

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_stylus` -> no RED

- [ ] T019 `docs/f-reference/f_stylus.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001, and note Vsynth's `vector_tex2audio` as compared only.
- [ ] T020 `package/help/f_stylus.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
- [ ] T021 README Patches row (110 characters) and `src/f_modules/menu.py` (Audio is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
- [ ] T022 `module-preflight` skill; counts recorded here. Reconcile `gates.md` (`P-chladni-audio`, not reopened), the root `.specify/plan.md` and this file.
- [ ] T023 **[Matt]** Go for `.specify/stable/f_stylus/`.

## Order

T002 and T003 in one sitting for T004. T004 blocks T006: its gaps are the test's input. T005 blocks T014. T013 needs T011. T016 and T017 in one session.
