# Spec: f_slip (a picture that loses its lock and catches it again)

_Created: 2026-12-22 (Claude, on Matt's "write up the spec for all three"). **Status: all questions answered by Matt (D1 to D7). Plan and tasks written the same day (Claude's, not reviewed). Nothing built or run in Max; Matt has judged an offline clip only.**_
_Idea note: `ideas/sync_loss_state.md` (test and numbers)._

Every row of the picture is placed by a loop that tries to stay in step. Hit it, detune it, or let the picture's own brightness
pull on it, and rows slide, hunt and settle. Nothing is drawn on: only the picture's own rows move.

## Seen so far (offline; `scratch/experiments/look/sync_played.mp4`, local)

- **Matt, 2026-12-22, on this clip and two others: "these are all outstanding".** Claude had read its strong settings from stills as close to a stock TV fault and suggested dropping it. Matt's look decides: every move in the clip stays.
- **Perfectly still when locked** (0.00 px).
- **Grip sets recovery** after a hit: 3.6 s at the weakest, 0.17 s at the strongest.
- **The picture matters:** two clips bend differently (alikeness .07 to .17), and the same frame bends differently after different pasts, for about half a second.
- **Slipping now and then is a narrow spot:** 2% of the Detune dial at Grip .5, 22% at Grip .2 (limit 15%).
- **Missing pulses** do nothing unless it is also detuned.
- **Not tested:** color, other row counts. (60 frames a second and a late pull were tested next, below.)

## Offline test: 60 frames a second, a late pull, a wider Detune (2026-12-22)

_Claude, NumPy: `spike/late_pull.py`; side-by-side clip `scratch/experiments/look/slip_compare.mp4` (67 s, labeled, silent, local), not judged by Matt yet. Limits written before the first run. "The clip" is the one Matt liked: 30 frames a second, no delay._

| | Limit | Result |
|---|---|---|
| Recovery after a hit, 60 against 30 frames a second | within 15% | the same at five Grip settings |
| Bend size from Pull | within 25% | within 5%, no correction needed |
| Pull 1 to 3 frames late, Feedback off | the same bends | identical, only later |
| Feedback, pull late, against no delay at 60 | within 30% | 1 frame -3 to -15%; 2 frames up to **-39%**; 3 frames up to **-44%** |
| Two videos still bend differently at 2 frames late | under .3 alike | .17 |
| Now-and-then slipping (.1 to 1.2 a second), share of the new Detune dial | 15% at every Grip | 27 to 54% at Grip 0 to .5; 24 and **10%** at .75; **2** and **12%** at 1 (two videos) |
| The same on the old dial | | 0 to 5% |

- Bold misses. **Feedback at 60 with the pull one frame late is within about 7% of the clip,** which already had one 30-a-second frame of delay. Later than that it is calmer, and Pull can be raised.
- **The new Detune dial sets slips per second** instead of raw detuning: 0 to .15 re-centers, to .55 leans up to a quarter width, to .8 slips .1 to 1 a second, then up to 4. It was reshaped once after missing at high Grip; it still misses there, because a strong lock passes on more of the picture's shaking.
- **Its cost:** with Detune held at .65, raising Grip no longer catches the picture. On the old dial it did (0 slips in 7 s against 10). Matt chose catching (D6, next).
- **A visible difference:** at 60 frames a second, tears and slants within a frame are about half as steep, since a frame lasts half as long. Timing is unchanged. Open for Matt.

**Grip catches (D6), tested the same day** (`late_pull.py catch`, two videos, pull two frames late). The new dial is laid out for Grip .5 and stays put when Grip moves.

- **It catches:** a picture slipping at Grip .5, at any Detune from .6 to 1, stops completely at Grip .75 and slips again when Grip returns to .5.
- **The wide zone is now at middle Grip only:** 27 and 34% of the Detune dial at Grip .5. At .25 and below, slipping starts near Detune .2 and the zone is 2 to 5%.
- **At Grip .75 and up, full Detune could not break the lock.** Changed next (D7).

**Detune breaks a strong Grip (D7), tested the same day** (`late_pull.py breaks`, same two videos and delay; limits written first, all four met). Only the last fifth of the dial changed: it now ends at about 6 slips a second at Grip .5, not 4.

- **Grip .75:** full Detune slips about 4 times a second. It lets go only at the very top (from .98), and at once, not now and then. Detune .65 is still caught.
- **Grip 1:** no slips at any Detune, at Damping .5.
- **Grip .5:** the now-and-then zone is unchanged (27 and 34%).
- **Damping changes the lock's strength too.** At full Detune, Grip 1 slips about 4 times a second at Damping .25 and 10 at Damping 0. At Damping 1, Grip .75 holds again. So "Grip 1 always holds" is true only from about middle Damping up. Whether Damping should be separated from strength is a plan question.

## Overlap check

- `jit.fx crt` and `vhs`: overlays by their attribute names. Here the bend comes from a loop with memory.
- `vs_sync`: chooses how a module follows time. Unrelated.
- `f_vf_warp` with a row-shaped field could show a bend, but has no lock, slip or recovery.
- `f_firefly` (planned): clocks that pull each other into step. Same theme, a trigger source.

## User stories

### 1. Knock it and watch it recover (P1)
**Why**: the hit and its recovery are the most direct thing to play.
**Verify**: test: `ideas/sync_loss_spike.py` limits (still when locked, recovery range of at least 10 to 1) on the module's own script; manual: Matt hits it on a beat
- **Given** a locked picture, **then** it is exactly still.
- **Given** `hit`, **then** the picture whips sideways on that frame and settles, quickly with strong Grip, slowly with weak.
- **Given** low Damping, **then** it overshoots and rings before settling.

### 2. Let the picture disturb itself (P1)
**Verify**: test: two clips give bends less than 30% alike; manual: Matt raises Pull on live video
- **Given** Pull rises, **then** the picture bends according to its own brightness.
- **Given** Feedback is on, **then** the bent picture is what disturbs it next.

### 3. Lose it and catch it (P1)
**Verify**: test: Detune up, then to 0, and the time to lock again; manual: Matt rides Detune
- **Given** Detune rises past what Grip can hold, **then** rows slide away again and again.
- **Given** Detune returns to 0, **then** it catches and becomes still.
- **Given** Roll rises, **then** the frame rolls up or down, and catches when let go.

### 4. Drive other modules (P2)
**Verify**: test: outlet 1 equals the shift used on each row; manual: Matt patches it into another module
- **Given** outlet 1, **then** it carries each row's shift.

## Requirements

- **FR-001** Inlet 0: picture and control messages. The picture is required.
- **FR-002** Outlets at the render size: 0 the moved picture, in color; 1 each row's shift as a gray float map, 0.5 meaning none (D3).
- **FR-003** All color channels move together. No fringing, noise, lines or bars are ever added.
- **FR-004** Rows leaving one side return on the other. Shifts fall between pixels smoothly.
- **FR-005** The loop runs over 540 rows whatever the render height, and rows between are interpolated.
- **FR-006** Recovery times are in seconds and do not change with the frame rate.
- **FR-007** Controls (first proposal): Grip, Damping, Pull, Detune, Roll, Feedback (toggle), Hit (button). `hit` takes an optional strength and direction.
- **FR-008** Detune is shaped so the now-and-then zone covers at least 15% of its travel at Grip .5, the default (D4). The dial does not shift when Grip moves, so more Grip catches the picture and less lets it go (D6). At the default Damping, its top breaks Grip .75 but not Grip 1 (D7). Method tested offline.
- **FR-009** The picture's brightness is read back from the GPU, so its pull arrives a frame or more late. Only the strip used is read.
- **FR-010** Bypass passes the picture through untouched. Two instances do not affect each other.
- **NF-001** The loop takes at most 1 ms per frame in Max's script engine. Not measured; it took about 0.02 ms compiled, offline.
- **NF-002** GPU cost at most 2 ms at 1080p (constitution, Constraint 7).

## Edge cases

- **The delay in FR-009** is harmless to Pull; with Feedback, more than one frame makes the bending calmer.
- **A black or flat picture:** no pull; hits and Detune still work.
- **Wide frames:** the shift is a share of the width.
- **Hits faster than recovery:** they add up, and the picture may slip a whole width before catching. Accepted.
- **Rendering stopped, then started:** carries on from where it was.

## Out of scope for v1

Scanlines, noise, color effects, dropouts as a control (they only show with Detune), columns instead of rows, tearing within a
single row, audio-rate loops.

## Decided

Matt, 2026-12-22, on Claude's proposals for `f_orbit`, `f_faraday` and `f_slip`: "Agree with all".

- **D1** The name is `f_slip`, panel name Slip.
- **D2** When first patched, Pull is 0.3, so the picture bends gently by itself.
- **D3** The second outlet is each row's shift, to drive other modules.
- **D4** The now-and-then zone on Detune is widened (FR-008).
- **D5** A hit knocks the picture sideways and vertically together; Roll has its own dial.
- **D6** Turning up Grip catches a slipping picture (Matt, 2026-12-22, after `slip_compare.mp4`: "Let Grip catch it"). This limits D4: the wide zone holds around Grip .5, not at every Grip.
- **D7** Full Detune can break a strong Grip (Matt, 2026-12-22: "Let Detune break it"). Claude's proposal that he answered: it breaks Grip .75, and Grip 1 holds. Tested true at Damping .5, not at low Damping.

## Gates touched

None found. The loop is a script that fills a small texture, and the picture is moved in a codebox. The plan checks this against the codebox-first rule.

## Sources

- `ideas/sync_loss_state.md`, `ideas/media_artifacts_map.md`, `ideas/sync_loss_spike.py`. Ours.
- `docs/f-reference/module-inventory.md`, `docs/vsynth-reference/module-inventory.md` (search), read 2026-12-22. Took: overlap.
- Lock loops and how a TV finds its rows: from model memory, not checked. To be read and credited before anything is built.
