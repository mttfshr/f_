# f_util_envelope: a scalar conditioner

_Started 2026-11-23. **Status:** ⚪ concept only, nothing specced or built._

**Provenance.** Written from reading `ideas/f_util_analysis.md`, `ideas/CV_TRIGGER_INVENTORY.md`
and `ideas/vsynth_lfo_expansion.md` (offline, Claude, 2026-11-23) plus general Max knowledge.
Nothing here was tried in Max. Items marked *(inferred)* are worked out, not observed.
`ideas/f_util_analysis.md` already names `f_util_envelope` as the conditioning step; this
file is the first one dedicated to it.

## Scope (decided in chat 2026-11-23)

**A conditioner on scalars, and lists of scalars.** Not on textures, vecfields or tensors.
A per-pixel temporal filter on a field is a different idea (a lag or persistence on a
field, likely overlapping the temporal modules) and is out of scope here.

Why scalar: the LFO's float stream (`ideas/vsynth_lfo_expansion.md`), the analysis
utilities' outputs (`f_util_profile` gives a 1xN matrix, which is a list of N), and audio
followers all produce scalars. One conditioner serves all three.

## What it is for

`ideas/f_util_analysis.md`: raw analysis output is noisy and jumpy, and the gap between
"the GPU produces a number" and "that number usefully drives a parameter" is mostly
conditioning. This is that step. It also covers the shaping ideas that came up for the LFO
(slew, sample and hold, quantize, a response curve, invert), which belong here rather than
inside the LFO because they work on any scalar source. **Exception (Matt, 2026-11-23):** `f_lfo` also gets its own rise/fall smoothing stage (`.specify/f_lfo/spec.md`, story 11) so the LFO can round its steps; this module stays the general conditioner for any other scalar.

## Candidate functions

### Smoothing and following
1. **Attack and release** (separate rise and fall times). An envelope follower on a scalar.
   `vs_envelope_follower` already does this for audio in Vsynth (per
   `CV_TRIGGER_INVENTORY.md`); this one is for any scalar, not audio.
2. **Slew**, rise and fall separately, from instant to long. The same math as 1 with
   different intent; one control set could cover both.
3. **Frame-rate-independent time constants.** Times in milliseconds, not per-frame
   coefficients, so the feel does not change when the draw rate does *(inferred as a
   requirement: a per-frame smoother changes character at 30 versus 60 fps)*.
4. **Peak hold with decay** (a meter-style top that falls slowly).
5. **Median or outlier rejection** for analysis values that spike for a single frame.

### Gating and holding
6. **Threshold with hysteresis** (a Schmitt trigger), so a noisy signal does not chatter,
   with a gate output as well as the scalar.
7. **Sample and hold**, clocked from Hz, a beat, or an incoming bang, with optional slew
   into the held value.
8. **Freeze** (hold the current output until released).
9. **Dead band** (ignore changes below a size).

### Mapping
10. **Range scale** (in-min, in-max, out-min, out-max) with clamp or wrap.
11. **Response curve** (bend toward the low or high end).
12. **Invert and rectify.**
13. **Quantize** to N levels, which is useful for discrete-item parameters.

### Derived outputs
14. **Rate of change** (derivative, smoothed) as a second output. `f_util_analysis.md`
    notes that a slowly oscillating value and a jumping one are different things, and this
    makes that visible.
15. **Difference or ratio of two inputs.** The same note says a ratio of two analysis
    outputs is often steadier than either alone. Needs a second input.

### Lists
16. **Per-element or shared settings.** For an N-list, one set of controls applied to all
    elements, with an option to give each element its own freeze or hold (the per-channel
    freeze idea from the LFO note). Open: how elements are addressed in a bpatcher UI.

## The generator question (not decided)

A **one-shot envelope** (an ADSR-style shape fired by a trigger) is a separate thing from a
conditioner. It could be a mode of `f_lfo` (retrigger and one-shot, item 7 of the LFO note)
or a small module of its own. It is a scalar too, so it could share the carrier and the UI
vocabulary with this module. Matt has not decided; ask again once `f_lfo`'s shape is
clearer.

## Questions

- **How is it wired into Vsynth?** Scalar in and out as messages, or as texture inlets
  carrying a 1x1 value. The LFO note recommends scalar-first, which suggests message
  inlets and outlets; the Vsynth pattern for scalar-only modules has not been checked.
- **What is new compared with Max's own objects?** Smoothing, slew, scale and sample-and-hold
  all exist as Max objects, and `vs_envelope_follower` exists. The value of a module is the
  bundle: one place with frame-rate-independent times, hysteresis, holds, a list mode and a
  display, with `f_` conventions. If a patch can do it with two objects and no UI, the module
  needs to earn its place. Worth a check against what `vs_audio2video` and the Vizzie
  followers in `CV_TRIGGER_INVENTORY.md` already cover.
- **Where does the CPU state live?** A conditioner needs memory across frames, so it must
  run in Max (an object or `js`), not in a pix. Which one is not decided and not tried.
- **Display.** A small trace of input and output on the module would show what the smoother
  is doing; same jsui question as the LFO's display.

## Suggested first slice (a recommendation, not a decision)

Items 1/2 (attack and release), 10 (range scale), 6 (threshold with hysteresis) and a
list mode for item 16. That covers the analysis-conditioning case `f_util_analysis.md`
describes. Sample and hold, quantize and derived outputs follow once that is live-checked.
