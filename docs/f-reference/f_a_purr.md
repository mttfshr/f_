# f_a_purr — Patch Reference (As-Built DSP)

**Type:** Audio module (`gen~`), no texture path, no GL context. A generator, with an optional breath-phase signal input.
**Status:** ⚠ Built 2026-11-16 by the `audio_gen` archetype; per the docs, the built module has not been opened or heard in Max (`.specify/f_a_purr/tasks.md` T047). Helpfile written 2026-12-29 (seen loading in Max by Claude, not heard). In the `f_modules` Audio category.

_Reference written 2026-12-20 (Claude, offline) from `src/f_a_purr/{definition.py,codebox.gen}`, `package/patchers/f_a_purr.maxpat`, `.specify/f_a_purr/{spec,plan,tasks}.md` and `ideas/f_a_purr_realism_research.md`. Behavior described here is read from the code and patch, **not verified in Max**, unless a line says who heard it and when._

---

## What it does

A parametric cat-purr synthesizer: no samples and no loops. A train of short noise clicks, about 25 per second, rings a resonator, and a slow breath cycle modulates level, click rate and a layer of breath noise. Per-click jitter is what keeps it from sounding like a motor. It puts out the audio and the breath phase it is using, so other modules can follow the breathing without having to detect it.

---

## Inlets and outlets

| Port | Signal |
|---|---|
| inlet 0 | External breath phase, 0–1 (0 to 0.5 inhale, 0.5 to 1 exhale). Used only when `breath_src` is above 0 |
| inlet 1 | Control messages: `<name> <value>`, plus `bypass 0/1` |
| outlet 0 | The purr (mono audio) |
| outlet 1 | The breath phase in use, 0–1 (internal, external, or the crossfade between them) |

An input value outside 0–1 falls back to the internal oscillator for as long as it lasts. An unconnected inlet 0 should read 0, which is a valid phase: with `breath_src` 1 and nothing connected the breath would sit still at the start of the inhale (inferred, not verified in Max).

---

## Signal flow

```
inlet 1 -> route bypass <25 names> -> live.dial -> prepend <name> ------┐
                                   -> Bypass toggle -> prepend bypass_gate ┤
inlet 0 (breath phase) ------------------------------------------------┴-> gen~ -> outlet 0 (purr)
                                                                                 -> outlet 1 (breath phase)

inside gen~:
breath oscillator / external phase -> breath curve -> level, click rate, breath noise
click accumulator -> decaying envelope x lowpassed noise -> two-pole resonator
  -> x breath level + breath noise -> x inhale/exhale level x gain -> tanh -> bypass mute
```

A message goes through its dial before it reaches `gen~`, so the dial range should apply to messages too (not verified in Max). The codebox clamps every value again, in places more widely than the dial: `rate_jit` to 0.5, `amp_jit` to 0.9, `res_hz` to a quarter of the sample rate.

---

## Parameters

25 dials, listed here in panel order (7 across, 4 rows), plus Bypass in the title bar. Defaults are the by-ear preset Matt found in the scratch patch on 2026-07-27 (T011), with the later additions at 0 (off).

### Click train

| Label | Message | Range | Default | What it does |
|---|---|---|---|---|
| Rate Hz | `rate_hz` | 1–200 | 25 | Clicks per second. The dial is curved for finer control at the low end |
| Rate Jit | `rate_jit` | 0–0.2 | 0.05 | Random variation of the rate, redrawn each click, as a fraction |
| Amp Jit | `amp_jit` | 0–0.2 | 0.05 | The same for click level |
| Jit Tau | `jit_tau` | 0–10 s | 0 | How long the three click jitters stay correlated. 0 draws each click independently; higher makes them drift |
| Decay ms | `decay_ms` | 0.2–200 | 3.7 | Click decay time constant. Curved dial |
| Decay Jit | `decay_jit` | 0–0.9 | 0.6 | Random variation of the decay, per click |
| Tilt | `tilt` | 0.02–1 | 0.5 | Lowpass coefficient on the click noise; lower is duller |

### Resonator

| Label | Message | Range | Default | What it does |
|---|---|---|---|---|
| Res Hz | `res_hz` | 20–400 | 215.5 | Center frequency of the body resonance. Curved dial |
| Res Q | `res_q` | 0.5–0.999 | 0.9919 | Pole radius, not a Q factor in the usual sense: nearer 1 rings longer |

### Breath

| Label | Message | Range | Default | What it does |
|---|---|---|---|---|
| Breath Hz | `breath_hz` | 0.05–2 | 0.32 | Breaths per second (internal oscillator) |
| Skew | `breath_skew` | −1 to 1 | 0.79 | Inhale share of the breath, `0.5 − 0.4 × skew`: −1 gives 90 %, 0 gives 50 %, 1 gives 10 %. The default is about 18 % |
| Depth | `breath_depth` | 0–1 | 0.3 | How far the breath lowers the level; the quietest point is `1 − depth` |
| Rate Mod | `breath_rate_mod` | −0.5 to 0.5 | 0.464 | How far the breath curve raises (positive) or lowers (negative) the click rate |
| Shape | `breath_shape` | 0–1 | 0 | 0: one swell per breath, loudest where inhale turns to exhale. 1: two swells, mid-inhale and mid-exhale, dipping at both turns |
| Breath Jit | `breath_jit` | 0–0.3 | 0 | Random variation of each breath's length (standard deviation of its rate multiplier) |
| Run Prob | `run_prob` | 0–1 | 0 | Chance, at each breath, of starting a run of 1–5 breaths at another tempo |
| Run Oct | `run_oct` | 0–1.5 | 0.6 | How far a run's tempo can move, in octaves either way |
| Noise | `breath_noise` | 0–1 | 0.15 | Level of soft breath noise, following the breath curve |

### Breath source

| Label | Message | Range | Default | What it does |
|---|---|---|---|---|
| Src | `breath_src` | 0–1 | 0 | 0 = internal oscillator, 1 = the phase at inlet 0; between blends the two phases the short way round the cycle |
| Src ms | `breath_src_ms` | 1–2000 | 50 | Time constant of the move to a new `breath_src` value. Curved dial |

With an external phase in use, `breath_hz`, `breath_skew`, `breath_jit`, `run_prob` and `run_oct` have no effect.

### Inhale / exhale contrast

Each is weighted by the breath phase: full positive mid-inhale, full negative mid-exhale, nothing at the two turns. 0 is off; a positive value gives the inhale more.

| Label | Message | Range | Default | Full-scale effect |
|---|---|---|---|---|
| Ph Gain | `ph_gain` | −1 to 1 | 0 | Level, ±6 dB |
| Ph Tilt | `ph_tilt` | −1 to 1 | 0 | Brightness: `tilt` multiplied by e^±1 |
| Ph Res | `ph_res` | −1 to 1 | 0 | Resonator frequency, ±6 semitones |
| Ph Rate | `ph_rate` | −1 to 1 | 0 | Click rate, ±15 % |

The full-scale sizes are choices, not measurements.

### Output

| Label | Message | Range | Default | What it does |
|---|---|---|---|---|
| Gain | `gain` | 0–1 | 0.3 | Level into the `tanh` ceiling. The default is a guess; the raw level has not been measured |
| Bypass | `bypass` | 0/1 | 0 | Mutes outlet 0 with about a 5 ms slew. Outlet 1 keeps running |

---

## Algorithm

- **Clicks.** An accumulator fires at the click rate. Rate and decay are latched at each firing, so they are fixed within a click cycle: changing them continuously would be vibrato, not irregularity. The envelope is an exponential decay, independent of the rate, multiplying one-pole-lowpassed noise.
- **Jitter.** Three noise values (rate, amplitude, decay) are drawn per click. With `jit_tau` above 0 each is a first-order autoregressive series with that correlation time, scaled to keep the same spread, and limited to ±3.
- **Breath.** A phase runs from 0 to 1, warped by `breath_skew` so that 0–0.5 is the inhale and 0.5–1 the exhale. The breath curve is a raised cosine with one cycle per breath, morphed toward two cycles by `breath_shape`. It drives level, click rate and breath noise together.
- **Runs.** At each breath boundary, `run_prob` decides whether to hold a random tempo multiplier for 1–5 breaths.
- **Resonator.** A hand-written two-pole, input scaled by `1 − res_q` so level stays roughly steady as the radius changes.
- **Output.** `tanh((resonator × breath level + breath noise) × inhale/exhale gain × gain)`, then the bypass mute. The breath noise is lowpassed with a fixed coefficient and has no tone control.

---

## Panel

Below the dials a collapsible drawing (`f_panel_graph.js`, kind `purr`) sketches two breaths of level and click rate and 200 ms of clicks through the resonator. It is computed from eleven of the dials, not taken from the audio, and leaves out the jitters other than `amp_jit`, the runs, breath noise, contrast and external phase. Not seen in Max.

---

## Notes

- **Sample-rate dependence.** `tilt`, `res_q` and the breath-noise lowpass are per-sample coefficients, so the same settings sound somewhat different at 44.1 and 96 kHz (inferred).
- **What the research does and does not support.** The four-cat study (Schötz & Eklund 2011) measured breaths of about 0.6–1.0 per second with inhale 51–54 % of each. The defaults (0.32 Hz, inhale about 18 %) are well away from that: they were chosen by ear before the research. A set built from the numbers, never tuned by ear, is `breath_hz` 0.8, `breath_skew` −0.1, `breath_shape` 1, `breath_jit` 0.15, `jit_tau` 0.5. The dip at both flow reversals behind `breath_shape` rests on one source seen only secondhand.
- **No safety beyond the ceiling.** The `tanh` bounds the output; it says nothing about loudness.

## Known issues / open

- **Not heard in Max as built** (T047). The realism parameters (`breath_shape`, `breath_jit`, `jit_tau`, negative `breath_skew`), the `ph_` set and the run controls have never been compiled or heard (T035–T040). `gain` as a `gen~` Param name is unchecked in Max.
- **`breath_src`** ran in a scratch copy (Matt, 2026-11-03), but its individual checks (external follow, toggle click, bad input) were not reported (T025).
- **Jitter ranges** come from one whole-preset listen, not from per-parameter sweeps (T011).
- **Open choices:** whether `breath_shape` should default to two swells (T015); per-breath resonator detune (T017).
- **Not built:** the meow and chirp scheduler and behavioral drift over minutes; there is one resonator, not the chest and tract bank of the idea note.
- **Spec lag:** `spec.md`'s parameter table has the older defaults and narrower ranges for `decay_jit` and `res_hz`; this doc follows `definition.py`.

## Verification

- Heard in the scratch patch (Matt, 2026-07-27): the click train and `rate_hz`, click decay independent of rate, the resonator, breathing rather than tremolo from `breath_skew`, no click at the inhale-to-exhale crossover (T013, T014). Jitter judged a real realism lever (T010).
- Offline (Claude, 2026-11-16, per `tasks.md`): builder tests and drift passed for the built patcher. Nothing run for this doc beyond `preflight`.
- **Acceptance not met yet:** a listener naming it as a purring cat unprompted, and no audible repeat in a 10-minute render (spec.md).

## Source files

`src/f_a_purr/{definition.py,codebox.gen,README.md}`, `package/patchers/f_a_purr.maxpat`, `tests/rigs/f_a_purr_rig.maxpat`, `.specify/f_a_purr/{spec,plan,tasks}.md`, `ideas/{f_a_purr,f_a_purr_realism_research}.md`.

## Provenance

- **Used:**
  - Stéphane Pigeon, Purrli (https://purrli.com): the idea of clustered runs of breaths at another tempo; no code taken.
  - Published studies of cat purring, listed in `ideas/f_a_purr_realism_research.md`: acoustic background.
    - https://lup.lub.lu.se/search/files/3610898/2292764.pdf
    - https://phaidra.vetmeduni.ac.at/api/object/o:3419/download
    - https://sciencedaily.com/releases/2023/10/231004105157.htm
    - https://services.phaidra.univie.ac.at/api/object/o:1681638/download
    - https://whyevolutionistrue.com/2009/02/08/how-cats-purr
    - https://manuscript.isc.ac/inventory/49/309305.htm
    - https://eprints.lib.hokudai.ac.jp/repo/huscap/all/28112/thesis2000.pdf
    - https://observatorio.fm.usp.br/entities/publication/41448492-a962-4b0b-bc71-245c3d3173dd
    - https://mdpi.com/2076-3417/11/5/1990
    - https://reed.edu/biology/courses/BIO342/2011_syllabus/2011_websites/Purring%20CH&JP/mechanism.html
- **License and notices:** Purrli's page states no license; only the idea is used.
- **Ours:** The `gen~` code, and the run length of 1 to 5 breaths.
- **How known:** recorded at the time; checked in the source audit of 2026-12-11 and 12 (Claude, offline; a search of likely sources, not proof).
