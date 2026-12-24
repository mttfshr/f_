---
theme: simulation
status: research
checked: 2026-12-22
summary: Vertical roll and horizontal tearing driven by a lock that is lost and regained, with state, not a fixed overlay. Needs a frame clock. Concept from the media map. Offline 2026-12-22: a real lock works and plays, but its strong settings look like a stock TV fault. Matt: outstanding. Spec drafted: .specify/f_slip/.
axes: derived, medium, field
---

# Sync loss as a signal with state

_History: 2026-12-15, Claude with Matt in chat. Split out of `media_artifacts_map.md` (map of the signal path from capture to screen) so it shows on the idea map; the parent keeps the framing and the comparison. Written offline. Nothing here was built, run or seen in Max._

## Gist

Row-offset ramps with a wrap, vertical roll and horizontal tearing, behaving like a loop that loses and regains lock. The parent's stage-5 table says it needs a frame clock and that `vs_sync` is a different thing (global time). The taste filter lists 'sync loss as a signal with state' as likely to pass; hum bars and stock rolling bars would not.

## A route: a real lock in gen~ (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

Build the thing that fails, instead of drawing the failure. A `gen~` loop tries to follow a stream of row pulses. Noise, dropouts or the picture's own brightness disturb the pulses; the loop slips, hunts, and locks again. Its error for each row becomes that row's sideways offset.

- **Rate (arithmetic):** one value per row at 480 rows and 60 fps is 28,800 per second, which fits in 48 kHz. 1,080 rows would be 64,800, which does not.
- `jit.poke~` or `jit.catch~` collects the values into a 1 x 480 matrix, and a one-line pix applies the offsets.
- The audio clock and the draw clock are separate, so rows need an index and not only an order.
- It needs DSP on. A `js` or `v8` loop over 480 rows per frame is the version without it, and may be enough.

**First question:** whether the recovery reads as a system losing its grip, or as the stock rolling-bar look this note wants to avoid.

## Offline test (2026-12-22)

_Sonnet subagent, offline Python, 2026-12-22; numbers rerun by Claude with the same results. `ideas/sync_loss_spike.py`; clip `scratch/experiments/look/sync_played.mp4` (84 s, labeled, silent, local). **Matt, 2026-12-22, on this clip and the two others sent with it: "these are all outstanding".** Claude had leaned toward dropping this one; his look decides. Limits written before the first run. Nothing in Max. No audio engine is needed: 540 small steps per frame._

| | Limit | Result |
|---|---|---|
| Undisturbed picture stays still | 0.1 px | 0.00 px |
| Recovery after a hit, set by Grip | 10 to 1 range | 3.6 s to 0.17 s |
| Detune range where it slips only now and then | 15% of the dial | **2%** at Grip .5 (22% at Grip .2) |
| Different pictures bend differently | under .3 alike | .07 to .17 |
| The same frame after different pasts | over 1 px apart | 10 to 28 px at first, mostly gone in 0.5 s |

- **The first question, answered by Claude's look at stills:** weak-Grip hits, constant slipping and vertical roll look like an old TV losing its picture, the stock look this note wants to avoid. A strong-Grip hit is a quick S-shaped whip, and Pull (the picture's brightness disturbing itself) is a quiet bend. Neither looks stock, and neither clearly reads as following the picture.
- Missing pulses do nothing on a clean signal: the loop coasts, as it should.
- Not tested: faster loops that would tear within one frame, color.

## What already overlaps

The parent's jit.fx check (2026-11-27, offline) found `tp.delay`, `tp.warp`, `repos`, `slide` and `wake` as possible building blocks or precedents, and `crt`, `vhs`, `bitcrush` and `grain` as stock single-pass looks; none was run in Max. Passes the parent's taste filter (content or state dependent, not an overlay), which is an inference from Matt's remark, not his statement. `jit.fx crt` has `roll_line_amount` and `roll_speed`, a rolling bar overlay by its attribute names; that is the stock version, not a state-dependent one. Related notes: `interlace_tearing_rolling_shutter.md`, `f_lfo.md`, `variable_framerate.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Everything here is from the parent note and model memory; nothing was tried in Max.

## Sources

- `media_artifacts_map.md` (the parent note), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the mechanism named above, from memory.
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
- Phase-locked loops and TV sync: written from model memory, checked against sources 2026-12-23; the list and the comparison are in `.specify/f_slip/spec.md`.
