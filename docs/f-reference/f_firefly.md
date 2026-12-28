# f_firefly

**Type:** Control source: triggers, and a small texture
**Status:** built and benched 2026-12-27; live look passed (Matt, 2026-12-27: "works great -- keep 12 and 16"; which
looks he played is not recorded). The helpfile has not been opened by Matt. Not in `.specify/stable/` yet.

Eight clocks sit in a ring. Each fills up and fires a trigger. Every firing pulls the two neighboring clocks closer to
firing and pushes the others back, so the triggers come in small groups that form, trade members and do not settle. Use
it to get rhythm for anything that takes a bang: `vs_envelope`, `vs_s&h`, `f_vf_stamp` (`stamp`), `f_wave_field`
(`strike`), `f_util_vary` (`roll`). Of these, only `f_wave_field` has been patched to it (the play patch).

## Inlets and outlets

- **Inlet 0:** control messages, and `tick`. The module ticks itself on every `r draw`.
- **Outlet 0:** float32 texture, one texel per clock (8, 12 or 16 wide, 1 high): R how full the clock is (0 to 1), G a
  flash that fades after it fires, B 0, alpha 1.
- **Outlets 1 to 8:** a bang for each of clocks 1 to 8.
- **Outlet 9:** how many clocks fired on this frame, sent only when at least one did.
- **Outlet 10:** the number (1 to 16) of every clock that fired, one message each. Clocks 9 to 16 are heard only here.

On a frame with firings the order is outlet 9, the bangs, outlet 10, then the texture, so a patch can use the group
size to decide what a bang does.

## Controls

| Control | Message | Range, default | What it does |
|---|---|---|---|
| Clocks | `clocks <8/12/16>` | 8 | How many clocks. Added clocks start at random places; the others keep theirs. The menu does not follow the message |
| Rate | `rate <f>` | 0.05 to 4 Hz, 1 | Average speed of a clock |
| Coupling | `coupling <f>` | 0 to 0.38, 0.3 | How hard a firing pulls its neighbors. 0: the clocks run on their own |
| Balance | `balance <f>` | 0 to 1.25, 1 | How hard it pushes the rest, as a share of the pull. 0: all fall into step |
| Spread | `spread <f>` | 0 to 1, 0.5 | How different the speeds are: at 1 the fastest runs about 2.7 times the slowest |
| Scatter | `scatter` | button | Every clock moves to a random place in its cycle |
| Nudge | `nudge <f>` | 0 to 0.5, 0.1 | Pulls every clock toward firing. Send it on a beat and the groups lean to it; 0.5 marches |
| (red pill) | `bypass <0/1>` | 0 | Holds everything; no triggers |

The ring on the panel shows one dot per clock: how full, and a flash when it fires. Dials are saved with the patch.

## Notes

- A trigger lands on a drawn frame, so it can be up to 17 ms late at 60 fps. No audio engine is needed.
- No clock stays silent for more than 4 of its own periods: a clock ignores push-back past 2 periods' worth per cycle.
- At Spread 0.02 to 0.1 groups form but seldom trade members (offline).
- With 12 and 16 clocks neighbors stick together more (offline, at the defaults: 61% and 67% of the time, against 54%).
  24 and 32 were tried offline and left out: groups settle there whatever Balance and Coupling do.
- Which clock is fast and which slow is fixed for each count; where they start is random.
- A stall counts as at most 250 ms, so no burst of triggers follows it. Two copies do not affect each other.
- The script takes under 0.025 ms a frame (module bench, 2026-12-27; an upper bound).

## Files

`package/javascript/f_firefly.js` (engine), `f_firefly_display.js` (ring); patcher from
`src/f_firefly/build_firefly_patcher.py`. Tests: `tests/modules/f_firefly/`.

## References

- Mirollo, Strogatz (1990). "Synchronization of Pulse-Coupled Biological Oscillators." SIAM J. Appl. Math. 50.
  https://www.iasi.cnr.it/~vbonifaci/semcn/Mirollo1990.pdf

The curve each clock fills along (their equation 2.15) and the pull rule are theirs. Pull for neighbors with push for
the rest is ours.

## Provenance

- **Used:** Mirollo and Strogatz 1990, https://www.iasi.cnr.it/~vbonifaci/semcn/Mirollo1990.pdf : the curve and the pull rule (formulas). The `f_wc` module of this library: the
  idea of near pull and far push; no code or constants. `f_lfo`: the form of a script control module.
- **License and notices:** none needed; a published formula, no code or text taken (the paper is SIAM copyright).
- **Ours:** near pull with far push for pulse-coupled clocks, the guard, `nudge`, the script, the display.
- **How known:** recorded when built; the paper read in part, 2026-12-23 (Claude).
