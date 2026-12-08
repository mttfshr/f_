"""The f_engrave mirror, revision 2 (area-defined engraving): geometry, areas, controls and safety.

Run:  tests/run.sh -q tests/modules/engrave/test_engrave.py
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent / "spike"))

from harness import check, run  # noqa: E402
import engrave_mirror as m  # noqa: E402
import metrics as mt  # noqa: E402

N, P = 384, 0.03
F32 = np.float32
PLAIN = dict(pitch=P, mix=0.0, cross=0.0, outline=0.0, bend=0.0)


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def flat(level, h=N, w=N):
    t = np.full((h, w, 4), level, F32)
    t[..., 3] = 1
    return t


def split(a, b):
    t = flat(a)
    t[:, N // 2:, :3] = b
    return t


def test_flat_gray_gives_even_lines_at_the_level_angle():
    ink = m.render(flat(0.5), **PLAIN)[1]
    along = np.full((N, N), np.radians(m.ANGLES[2]))  # 0.5 is level 2 of 4
    angle, cv = mt.angle_error(ink, along, P)[0], mt.spacing(ink, along, P)[1]
    print(f"  angle {angle:.2f} cv {cv:.3f}")
    check("angle deg", angle, 7.0)
    check("spacing cv", cv, 0.10)


def test_white_is_paper_and_black_is_nearly_solid():
    ok("white has no ink", m.render(flat(1.0), sweeps=5, pitch=P)[1].max() == 0)
    check("black unfilled fraction", 1 - m.render(flat(0.0), pitch=P)[1].mean(), 0.2)


def test_lines_stop_at_area_edges():
    ink = m.render(split(0.3, 0.55), **PLAIN)[1]
    for name, cols, level in (("left", slice(0, N // 2), 1), ("right", slice(N // 2, N), 2)):
        along = np.full((N, N), np.radians(m.ANGLES[level]))
        half = np.where(np.arange(N)[None, :] < N // 2, ink[:, :], 0) if name == "left" else \
            np.where(np.arange(N)[None, :] >= N // 2, ink[:, :], 0)
        crop = half[:, cols]
        square = crop[N // 4: N // 4 + N // 2, :]
        err = mt.angle_error(square, along[:N // 2, :N // 2], P)[0]
        print(f"  {name}: angle off {err:.1f} deg")
        check(name + " keeps its own direction", err, 10.0)


def test_outline_can_be_removed():
    pic = split(0.05, 0.95)
    with_line = m.render(pic, sweeps=5, pitch=P, outline=1.0)
    without = m.draw(with_line[2], with_line[3], with_line[4], pic, pitch=P, outline=0.0)[1]
    seam = slice(N // 2 - 4, N // 2 + 4)
    added = float((with_line[1][:, seam] - without[:, seam]).max(axis=1).mean())
    print(f"  outline adds {added:.2f} at the seam")
    ok("outline drawn", added > 0.5)
    ok("outline 0 leaves the white side blank past the blur", without[:, N // 2 + 5:N // 2 + 12].max() < 0.05)


def test_length_breaks_the_lines():
    along = np.full((N, N), np.radians(m.ANGLES[2]))
    long_ = mt.continuity(m.render(flat(0.5), **PLAIN)[1], along, P)[0]
    flick = mt.continuity(m.render(flat(0.5), **dict(PLAIN, length=0.0))[1], along, P)[0]
    print(f"  median gap: unbroken {long_:.2f}, flicks {flick:.2f} pitches")
    ok("flicks have gaps", flick > long_ + 0.2)


def test_hairline_and_swell_set_the_width():
    light = flat(0.8)
    thin = m.render(light, **dict(PLAIN, hairline=0.0, swell=3.0))[1].mean()
    hair = m.render(light, **dict(PLAIN, hairline=0.2, swell=3.0))[1].mean()
    ok("hairline adds ink in the lights", hair > thin + 0.1)


def test_still_input_settles_and_drawing_repeats():
    pic = split(0.3, 0.55)
    ink, state, field, lum = m.render(pic, pitch=P)[1:]
    ok("same input, same output", np.array_equal(ink, m.draw(state, field, lum, pic, pitch=P)[1]))
    nxt = m.draw(m.align(state, field, N, N, P), field, lum, pic, pitch=P)[1]
    check("change after one more sweep", float(np.abs(nxt - ink).mean()), 0.02)


def test_state_grid_follows_pitch_and_aspect():
    ok("square", m.grid_dim(512, 512, P) == (34, 34))
    ok("fits the state texture", m.grid_dim(2560, 1080, 0.001) <= m.STATE_DIM)


def test_safety():
    pic = flat(0.5, 128, 128)
    pic[20:40, 20:40], pic[60:70] = np.nan, np.inf
    printed, ink = m.render(pic, sweeps=3, pitch=0.08)[:2]
    ok("finite and bounded", np.isfinite(printed).all() and printed.min() >= 0 and printed.max() <= 1)
    clean = flat(0.3, 64, 64)
    ok("bypass passes the picture", np.array_equal(m.draw(None, None, None, clean, bypass=1)[0], clean))
    r = m.render(clean, sweeps=1, pitch=0.1)
    ok("unconnected is black", m.draw(r[2], r[3], r[4], clean, live=0.0, pitch=0.1)[0][..., :3].max() == 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
