# f_slip

**Type:** Processor with memory (two outlets): one picture in
**Status:** Built 2026-12-23. Benches pass (`.specify/stable/f_slip/tasks.md` T008, T010, T011); Matt's live looks passed the same
day (T012, T013). Panel name: Slip.

_Written 2026-12-23 from `src/f_slip/`, `package/javascript/f_slip.js` and the bench runs._

## What it does

A picture that can lose its place and catch it again. Every row is held in step by a loop, the way an old television held its
lines. Hit it on a beat and it whips sideways and settles. Detune it and the rows lean, slip now and then, then slide away.
Let the picture's own brightness pull on it and it bends by itself, differently for every video.

When the loop is locked and nothing disturbs it, the picture is an exact copy. Nothing is ever drawn on it: no lines, noise or
color fringes, only its own rows moved.

## Inlets

| Inlet | What |
|---|---|
| 0 | The picture (required), and control messages |

## Outlets

| Outlet | What |
|---|---|
| out0 | The picture with its rows moved, in color. Rows leaving one side return on the other |
| out1 | Each row's shift as gray, float32: 0.5 = none, 0 = half a width left, 1 = half a width right. Roll is not in it |

Outlet 1 lets other modules move with the slip, as a modulation picture. Both outlets always show the same frame's shifts.

Bypass passes the picture through, sets outlet 1 to 0.5 and stops the loop where it is.

## Controls

| Control | Message | What it does |
|---|---|---|
| Grip | `grip 0-1` | How hard the picture holds its place. Low recovers slowly from a hit, high quickly; high also catches a slipping picture |
| Damping | `damping 0-1` | Low swings back and forth before it settles, and holds less firmly. High settles without swinging |
| Pull | `pull 0-1` | How much the picture's own brightness bends it. 0 leaves only Hit, Detune and Roll |
| Detune | `detune 0-1` | Pushes the rows out of step: to about .15 the loop makes up for it, then the rows lean, from about .55 they slip now and then, near 1 several times a second (at Grip .5) |
| Roll | `roll -1-1` | Rolls the frame, up for negative and down for positive. Small amounts are held back by Grip |
| Feedback | `feedback 0/1` | On: Pull follows the bent picture instead of the one coming in |
| Hit | `hit [strength] [direction]` | Knocks the picture sideways and vertically together. Strength 0 to 2 (1 if left out). Direction 1 goes left and down, -1 right and up |

Defaults: Grip .5, Damping .5, Pull .3, Detune 0, Roll 0, Feedback off. So when first patched the picture bends gently by
itself; turn Pull to 0 to see it hold still.

`timing 1` prints the script's time per frame to the Max console every 5 seconds; `timing 0` stops it.

## How it works

A script runs down 540 rows every frame, whatever the picture's height. Each row starts from where the row above ended up,
measures how far out of step it is, and corrects in two ways: a direct push, and a slowly learned one that makes up for steady
detuning. The learned part is limited, which is why enough Detune can break the lock. A second, slower loop holds the whole
frame against rolling.

For Pull, the brightness of the right eighth of each row is measured on the graphics card and read back. A row brighter or
darker than the recent average shifts the next one. The brightness of the bottom of the picture pulls on the roll the same way.

The shifts go back to the graphics card as a strip one pixel wide, and each row of the picture is slid by its own.

## Notes and limits

- **Grip catches.** The Detune dial is laid out for Grip .5 and does not move when Grip does. A picture slipping there stops
  when Grip goes up and slips again when it comes back.
- **The now-and-then zone is widest at middle Grip,** about a third of the Detune dial. At low Grip it is a few percent.
- **Full Detune breaks Grip .75 but not Grip 1** at middle Damping. Low Damping loosens the hold, so there it breaks Grip 1 too.
- **Pull arrives a frame or more late,** because the brightness is read back. It does not change the bends, only when they
  come. With Feedback on, a longer delay makes the bending calmer.
- **A black or flat picture has no pull;** Hit, Detune and Roll still work.
- Settling times are in seconds and do not change with the frame rate (tested from 24 to 120 frames a second; below 15
  the loop runs slow). At 60, slants within a
  frame are about half as steep as at 30.
- Just after loading it needs a few seconds to come to rest completely.
- **Unlike a real set:** a healthy television ignores the picture's brightness, so Pull imitates a fault or a weak signal. The
  vertical hold here is a second loop, which sets generally did not have, and full Detune slides and leans without shredding.
- Cost: the script took .28 to .36 ms per frame on the bench, in runs of about 23 seconds; the readback's unpacking is not in
  that. The graphics card's share at 1080p is at most about 1.6 ms, an upper bound.

## References

The loop is a standard phase-locked loop with a direct and a learned correction, run down the rows of a picture. The equations
were written from memory and checked afterward against these; no code was taken.

- Leonov, Kuznetsov, Yuldashev, Yuldashev (2015). "Hold-in, pull-in, and lock-in ranges of PLL circuits."
  https://arxiv.org/abs/1505.04262
- Planat (2005). "Huyghens, Bohr, Riemann and Galois: Phase-Locking." https://arxiv.org/abs/math-ph/0510044 (how often a
  loop slips)
- "Basic Television: Principles / Servicing," chapter 16, Sync Circuits. https://www.gammaelectronics.xyz/basic_tv_1975_16.html
  (how a set behaves)
- Goldwasser. "Notes on the Troubleshooting and Repair of Television Sets." https://www.repairfaq.org/sam/tvfaq.htm (bright
  scenes disturbing the sync)
- US patent 7706533 B2. https://patents.google.com/patent/US7706533B2/en (brightness at the right edge disturbing the next row)

## Provenance

- **Used:** the lock loop's equations and the slip-rate formula, written from model memory on 2026-12-22 and confirmed on
  2026-12-23 against Leonov et al. and Planat (above). The television sources gave facts for the comparison, nothing in the
  model; the patent's method is not used. Also read, nothing taken: US patent 4317133 A,
  https://patents.google.com/patent/US4317133A/en.
- **License and notices:** none needed; no code or constants taken. The patents' status was seen only as Google lists it
  (expired).
- **Ours:** the form of Pull, the layout of the Detune dial, the learned part's limit, the second loop for Roll, the 540 rows,
  every constant, the script and the codeboxes.
- **How known:** recorded at the time (2026-12-22 and 23), in `.specify/stable/f_slip/spec.md`.
