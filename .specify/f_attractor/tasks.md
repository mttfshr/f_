# Tasks: f_attractor

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: offline sound tests

**Verify**: command: the script's own limits print ok

- [x] T001 [US2] `ideas/chaos_audio_spike.py`: three ways to do Bright (P-5) on all three circuits. Limits first: the share of power above 2 kHz moves by at least 12 dB over the dial; loudness within 3 dB; pitch unchanged; the figure's distance from the unfiltered one reported. 2026-12-23 (Claude, offline), in `ideas/chaos_audio_gaps.py`: **no way passes all limits on all three circuits.** The circuits have almost nothing above 2 kHz (60 to 150 dB down at 110 and 220 Hz), so the 12 dB limit can pass on a change nobody hears. Low-pass: passes on Chua and Lorenz, misses the 12 dB on Duffing. Tilt: passes only on Chua. Blend between voltages: misses on all. Added a fourth, a fold (a sine of the signal, which makes overtones): loudness within 1.1 dB on all three, misses the 12 dB on some cases with Chua and Lorenz, and moves the power above 4 times the note most (11 to 34 dB, median). Pitch never moves.
- [x] T002 [US2] Same script: the two fixes for level jumps (P-4) on Duffing and Lorenz: at most 3 dB of extra level and 1.5 times the settled edge. 2026-12-23 (Claude, offline): both pass. Dip: +0.4 dB Duffing, +0.7 Lorenz. Limiter with 2 ms look-ahead: +1.4 and +2.5 dB, edges at most 1.04. Claude's pick is the limiter: it does nothing until needed.
- [x] T003 [US3] Same script: every switch between circuits at the four dial places, with a held note; same limits. 2026-12-23 (Claude, offline): 144 switches pass (+0.1 dB, edge 1.00, level right at once) if the new circuit starts from a stored settled state. From the fixed start point it misses (+9.1 dB).
- [x] T004 **[Matt]** One short clip: Bright three ways, then switches. He picks Bright. Clip made: `scratch/experiments/look/attractor_gaps.mp4` (65 s, sound, local); it has low-pass, tilt and fold. **Decided: the fold** (Matt, 2026-12-23, on Claude's proposals: "Use your picks"; he did not comment on the clip itself).
- [ ] CHECKPOINT: commit.

## Phase 1: probe in Max

- [x] T005 Read the `jit.catch~` reference and `gen~`'s `Data` notes in Max's own documentation, and check the license of the Gaiko paper. Update Sources in `spec.md`. 2026-12-27 (Claude, offline): done; the Gaiko paper has only arXiv's distribution license, and only an idea came from it. Details in the spec's Sources.
- [x] T006 **[Matt]** 2026-12-23: yes to a hand-written builder and a drift list entry for `f_attractor` (plan P-1).
- [x] T007 [US1] Probe patch in `scratch/attractor/`, made by a script: Chua in `gen~` at a low level with Pitch and Chaos, and the 800-line figure with its fade. It logs audio load, frame rate, samples caught per frame, and records ten seconds. Made 2026-12-23 (Claude), checked offline only: `scratch/probes/attractor_probe.maxpat`, from `.specify/max_probes/build_sound.py`. Waits for Matt's run (T008). It records about 76 seconds, not ten.
- [x] T008 **[Matt]** Turns audio on, volume low, runs it once. Claude reads the log and the recording, records them here and settles P-6 and NF-001. First run 2026-12-23 (Matt live, read by Claude, `.specify/max_probes/attractor_result_1.txt`): the sound passes every limit in `check_sound.py` (within 1 cent at .15, .42, .60, 55 and 880 Hz; level about -16 dB; jumps .90 times the settled edge; no restarts). NF-001 settled: about .9% audio load a circuit, 16 circuits 15.2%. The figure was blank: a fault in the probe script, fixed, not yet rerun, so P-6 is open and the script times in that log are for blank lines. Second run (`attractor_result_2.txt`, stopped early by Matt): all of the sound reaches the script (about 1,024 samples a frame), 800 lines cost .24 to .30 ms, figure still blank. Cause, from reading the code: both figure codeboxes read `.x` from a stored sample, which is black on the GPU (`jit-gen-codebox` rule 2). Rewritten; the patch now also measures the figure as drawn, after the fade and on screen, and stops if one is dark. Third run (`attractor_result_3.txt`): stopped itself, "the figure is not being drawn", so nothing reached the capture and the codeboxes were not the only fault. Suspected, not shown: Max drops pixels with very low alpha. The figure sent its light as alpha, about .02; every mesh that has worked had at least .17. Alpha is now 1, and the patch opens with a six-second test of four ways to draw. Fourth run (`attractor_result_4.txt`): one large triangle showed, the figure stayed blank with alpha 1 too, so alpha was not the cause. Drawing works; suspected now, not shown: the values the script reads from the `jit.catch~` matrix (their count was checked, never their content). The patch now checks the values, tries four ways to read them (one through a `buffer~`), keeps the first that is real, and draws a made-up circle first. Fifth run (`attractor_result_5.txt`): all four ways of reading the sound give the right values, so the sound was not the cause either. A made-up circle, bright and wide, is blank too, with corners and colors in range. Cause not known. **Next:** `scratch/probes/bisect_probe.maxpat` (Claude runs it, on Matt's go): no sound, about 25 s, from the triangle that shows to the figure one difference at a time. **Found the same day** (Claude in Max, `bisect_result_1.txt` and `_2.txt`): the mesh was flat shaded, so each triangle took its last corner's color, which is always black in this figure. `@smooth_shading 1` draws it at its real settings. In the patch; not yet seen with sound. Sixth run (Matt live, read by Claude, `attractor_result_6.txt`): the figure draws, all of the sound is caught, 60 fps throughout. Script time a frame: 800 lines .03 to .17 ms, 1,600 .51, 3,200 .62, 6,400 1.23 (GPU time not measured). **P-6 settled: cost is no obstacle.** The figure was overexposed: light after the fade reached 11 to 35 at 800 lines and about 6 at 1,600 and up (Chaos .60), where the screen is full at about 5. **Matt:** "the sound feels somewhat connected to the drawing -- but could be more interesting. I can work with this and would likely furhter projcess the sound anyway". For the build (Claude's proposals): set the light so a steady figure sits below white whatever Fade is; judge the link again with Bright, Push and all three circuits, none of which were in this patch (T019).

## Phase 2: offline core

**Verify**: test: `tests/run.sh -q tests/modules/attractor/test_attractor.py` -> all pass

- [x] T009 [US1, US2, US3] `src/f_attractor/tables.py`: writes the dial tables for all three circuits from the mirror; a second run gives the same file. 2026-12-27 (Claude, offline): `src/f_attractor/tables.json` (committed, about 70 KB): per circuit the dial's number, rate, left and right gain and settled peak (401 places) and settled states (41). Two runs compared equal byte for byte; test T in T011 re-measures it. About 30 s. Needs numba.
- [x] T010 [US1 to US5] `tests/modules/attractor/attractor_mirror.py`: circuit, Bright, level fix, switching, restart, push, figure. 2026-12-27 (Claude, offline). Where it differs from `plan.md` or adds to it, each for T013 and T014 to follow:
  - **Pitch is smoothed** like the dial (4 ms twice). With an instant change of step, 28 of 40 pitch jumps on Chua and Duffing missed the click limit (up to 8.4 times).
  - **The limiter comes before the fold.** After it, Lorenz's overshoot on a jump from chaos to tone was folded first (4.2 times at Bright 1).
  - A restart starts from the stored settled state, as a switch does (P-8 did not say).
  - The figure is drawn from the outlets' samples taken **before Level**, so a low Level does not shrink it.
  - A steady figure's light is set from the fade itself, so frame rate and Fade do not change its brightness (LIGHT .04 squared frame heights; bright pixels .80 to .93 of white).
- [ ] T011 [US1, US2, US3] `tests/modules/attractor/test_attractor.py`: the spec's limits on all three: kinds each at least 10% of the dial, steady part within 50 cents, no clicks, at most 3 dB, five minutes at the corners, back within 0.1 s after a bad number. 2026-12-27 (Claude, offline; `tests/run.sh -q`, about 150 s, log `tests/logs/20261227-222225-offline.log`, local): **written and run; one limit missed, so not ticked.** Kinds, pitch (at most 1.8 cents), dial and pitch jumps (edge at most 1.13 times, extra level at most +2.0 dB), loudness over the dial (at most 2.2 dB), Bright, 25 minutes a circuit with no restart, and bad numbers all pass. **Miss:** 2 of 756 circuit switches (Chua or Duffing to Lorenz, dial 1.0, 110 Hz, Bright 0) dip to -19.7 dB at .56 s, against a settled range of -16.1 to -12.6 (limit: within 3 dB by .1 s). Edge and peak pass there. Lorenz left alone at that setting for 60 s also dips, to -19.3, so this looks like chaos wandering and not the switch (inferred).
- [ ] T012 [US4, US5] Same file: a picture against a steady push; the figure at 30 and 60 fps and at 1:1 and 16:9. 2026-12-27 (Claude, offline, same run): **written and run; not ticked.** The figure and hard-push limits pass. **Miss: the picture against a steady push** (story 4) with the push read once a frame, as P-9 said: all three circuits, and far weaker than reading every sample (spectrum distance from no push, Chua doubled .0005, Lorenz noise-like .05).
  **Matt, 2026-12-27: "Read every sample".** Done in the mirror the same day, with the pen now reading the picture at the figure's own place in a 16:9 frame (the spike used its own square mapping), from a 128 x 72 picture. Rerun (Claude, offline, log `tests/logs/20261227-224418-offline.log`, local), picture/steady push at tone, doubled, rough, noise-like (0 is the same as no push):

  | | picture | steady push of the same average |
  |---|---|---|
  | Chua (passes) | .0188, .0112, .0124, .0259 | .0000, .0000, .0002, .0050 |
  | Duffing (**misses**) | **.0001**, .0189, .0223, **.0114** | .0001, .0058, .0145, .0270 |
  | Lorenz (passes) | .0556, .1133, .1361, .6951 | .0045, .0357, .1108, .0524 |

  Duffing at the tone place barely moves either way, and at noise-like the steady push moves it more. Not heard by anyone. Not ticked while this and T011's switch miss stand.
- [ ] CHECKPOINT: commit.

## Phase 3: circuit and figure

**Verify**: command: `tests/bench.sh -q tests/modules/attractor/bench_attractor.py` -> all pass

- [x] T013 [US1, US2, US3, US4] `src/f_attractor/codebox_circuit.gen` for `gen~` (`gen-tilde-codebox` skill first). Push reads a `buffer~` every sample (plan P-9): the pen is the last figure sample (before Level), placed as the figure places it (`SCALE` by circuit, times Size, over the frame's aspect). The cost of the script writing 128 x 72 into the `buffer~` each frame is not measured. 2026-12-27 (Claude, offline): written. `tests/run.sh -q tests/modules/attractor/test_attractor_codebox.py` all ok (log `tests/logs/20261227-225114-offline.log`, local): rewritten as JavaScript and run under node, it matches the mirror to 1e-13 through notes, jumps, switches and restarts, and in chaos up to the growth of rounding. **Never compiled by `gen~`.** Buffers are named by message (`att_tab <name>`), from memory.
- [x] T014 [US1, US5] `package/javascript/f_attractor.js`, `src/f_attractor/codebox_pic.gen`, `codebox_fade.gen`, `codebox_look.gen` (`jit-gen-codebox` skill first). 2026-12-27 (Claude, offline): written, with `codebox_hold.gen`. `tests/run.sh -q tests/modules/attractor/test_attractor_script.py` all ok (log `tests/logs/20261227-225231-offline.log`, local): buffers, line geometry and light, fade, push picture, controls. **The four picture codeboxes have not run anywhere.** The tables moved to `package/javascript/f_attractor_tables.json`, where the script can find them. **To check in Max** (T015, T016), all inferred until then:
  - `gen~` compiles the circuit codebox, and `att_tab <name>` rebinds its buffers.
  - A bad voltage (not a number) is still caught there.
  - Audio load: the limiter reads 96 samples and Bright sums a 15-term series every sample, on top of the probe's .9%. Limit 5% (NF-001).
  - `File` reads the 70 KB table; `Buffer.poke` takes 9,216 values each frame while Push is up, and what that costs.
  - The small picture reads back with its top row first.
  - The lines deposit the light the script computes (on the mirror a steady figure sits below white).
- [ ] T015 `tests/modules/attractor/bench_attractor.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): fade and look against T010 at a non-square size; the figure's cost at 1080p against 2 ms. 2026-12-27 (Claude, offline): **written, not run, not registered:** `tests/modules/attractor/attractor_bench.py` (fade, look and small picture against the mirror at 320 x 180; fade and look cost at 1080p). It is to be renamed `bench_attractor.py` when its line goes into `tests/lib/benchdeps.py`, which this session was told not to edit; the line is in the file's header. The codebox bench cannot draw the mesh, so the lines' GPU cost against 2 ms is still not measurable there.
- [ ] T016 [US1, US2, US3] A patch in `scratch/attractor/` that records a fixed run of notes, dial moves and switches. **[Matt]** runs it once; T011's limits run on the file. 2026-12-27 (Claude, offline): **written, waits for Matt's run.** `.specify/max_probes/build_attractor_record.py` writes `tests/modules/attractor/record/attractor_record.maxpat` (committed, with its driver; moved from `scratch/` on Matt's ask; run the script before opening, to copy the script and tables beside it): the shipped codeboxes and script, about 170 s of notes, dial jumps, 12 switches, a picture push and bypass, a recording and a log of audio load, frame gap and script time. `check_attractor_record.py` judges the recording; `--rehearse` on the mirror's own sound passes all. It covers 12 switches, not T011's 756. **First run in Max (Matt ran it, Claude judged, 2026-12-27), 48 kHz:** 8 missed, 7 of them Duffing, which restarted about once a sample and went silent; the eighth is its push. Chua and Lorenz match the mirror within .03 dB unpushed; 12 switches, the tune, jumps and bypass pass; Chua pushed is +1.04 dB from the mirror (change .0135 against .0206). Audio load 1.0 to 4.0, median frame gap 8 to 17 ms (longest 182), script 0 to 1 ms. Cause, **inferred**: the whole number 8000000000 in the codebox's Duffing limit, past 32 bits. Changed to 1000 and a check added to `test_attractor_codebox.py` (all ok, `tests/logs/20261227-231252-offline.log`). **Needs a second run.**
- [ ] CHECKPOINT: commit.

## Phase 4: module

**Verify**: command: `tests/bench.sh -q tests/modules/attractor/bench_attractor_module.py` -> all pass

- [ ] T017 [US1 to US5] `src/f_attractor/build_attractor_patcher.py`: picture inlet, figure outlet, two audio outlets, Circuit menu on top, panel with the audio-off note, bypass (`vsynth-bpatcher` and `maxpat-json-authoring` skills first; `references/signal-model.md`). The `demo_attractor` stub row in `README.md` in the same change.
- [ ] T018 `tests/modules/attractor/bench_attractor_module.py`: black with audio off and in bypass; two copies do not affect each other.
- [ ] CHECKPOINT: commit.
- [ ] T019 **[Matt]** [US1, US2, US3] Sweep Chaos, play notes, jump Chaos on a beat, switch circuits on a held note.
- [ ] T020 **[Matt]** [US4, US5] Push from live video; the figure into other modules; the panel. He sets the default Level and the rest.
- [ ] T021 Tuning goes back into `src/f_attractor/` and the mirror; tests rerun. Commit.

## Phase 5: close-out

**Verify**: command: `build/py.sh build/preflight.py f_attractor` -> no RED

- [ ] T022 `docs/f-reference/f_attractor.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the Rizzuti paper (CC BY 4.0) in the module's docs, `docs/provenance.md` and `package/credits.md`.
- [ ] T023 `package/help/f_attractor.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
- [ ] T024 README Patches row (110 characters) and `src/f_modules/menu.py` (Audio is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
- [ ] T025 `module-preflight` skill; counts recorded here. Reconcile the root `.specify/plan.md` and this file.
- [ ] T026 **[Matt]** Go for `.specify/stable/f_attractor/`.

## Order

T001, T002 and T003 before T004; T004 blocks T009. T007 can run before or after T004, since it needs neither. T006 blocks T017. T016 needs T013. T019 and T020 in one session.
