"""The f_engrave mirror, revision 2 (area-defined engraving): geometry, areas, controls and safety.

Run:  tests/run.sh -q tests/modules/engrave/test_engrave.py
"""
import re
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent / "spike"))

from harness import check, run  # noqa: E402
import codebox_np as cb  # noqa: E402
import engrave_mirror as m  # noqa: E402
import metrics as mt  # noqa: E402

N, P = 384, 0.03
F32 = np.float32
PLAIN = dict(pitch=P, mix=0.0, cross=0.0, outline=0.0, bend=0.0, length=3.0, spacing=0.0)


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def flat(level, h=N, w=N):
    t = np.full((h, w, 4), level, F32)
    t[..., 3] = 1
    return t


def components(on):
    """Number of 4-connected shapes (no scipy in the test environment)."""
    seen, count = np.zeros_like(on), 0
    for y, x in zip(*np.nonzero(on)):
        if seen[y, x]:
            continue
        count, stack = count + 1, [(y, x)]
        seen[y, x] = True
        while stack:
            cy, cx = stack.pop()
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < on.shape[0] and 0 <= nx < on.shape[1] and on[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    stack.append((ny, nx))
    return count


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


def test_length_past_one_lengthens_mixed_marks_too():
    along = np.full((N, N), np.radians(m.ANGLES[2]))
    mean = [float(m.render(flat(0.5), **dict(PLAIN, mix=1.0, length=v))[1].mean()) for v in (0.0, 1.0, 3.0)]
    print(f"  ink at length 0, 1, 3: {mean[0]:.3f} {mean[1]:.3f} {mean[2]:.3f}")
    ok("longer is more joined", mean[0] < mean[1] < mean[2])


def test_eight_areas_are_distinct_and_keep_their_angles():
    got = m.levels_of(np.linspace(0, 1, 1000, dtype=F32), 8)
    ok("eight levels", sorted(set(got.tolist())) == list(range(8)))
    lum = 0.52  # level 4 of 8
    ink = m.render(flat(lum), **dict(PLAIN, areas=8))[1]
    k = int(m.levels_of(np.array([lum], F32), 8)[0])
    check("angle deg", mt.angle_error(ink, np.full((N, N), np.radians(m.ANGLES8[k])), P)[0], 7.0)


def test_vecfield_steers_the_lines_where_it_has_strength():
    vec = flat(0.5)
    vec[..., 1] = 1.0  # pointing down: vertical lines
    up = np.full((N, N), np.pi / 2)
    check("along the vectors", mt.angle_error(m.render(flat(0.5), vec=vec, **PLAIN)[1], up, P)[0], 7.0)
    none = m.render(flat(0.5), **PLAIN)[1]
    lum, masks = np.full((90, 160, 4), 0.5, F32), np.zeros((90, 160, 4), F32)
    vec45 = flat(0.5)
    vec45[..., 0], vec45[..., 1] = 0.5 + 0.2 * 9 / 16, 0.7                        # 45 degrees on a 16:9 screen
    ax = m.field_stage(lum, masks, 16 / 9, 4, 0.0, 0.0, vec=vec45)[..., 0]
    check("45 degrees on screen on a wide frame", float(np.abs(ax - np.pi / 4).max()), 1e-3)
    ok("zero vectors change nothing", np.array_equal(none, m.render(flat(0.5), vec=flat(0.5), **PLAIN)[1]))
    ok("amount 0 changes nothing", np.array_equal(none, m.render(flat(0.5), vec=vec, field_amt=0.0, **PLAIN)[1]))


def test_spacing_follows_tone_and_zero_is_even():
    along = np.full((N, N), np.radians(m.ANGLES[2]))
    def pitch_of(lum, spacing, level):
        ink = m.render(flat(lum), **dict(PLAIN, spacing=spacing))[1]
        return mt.spacing(ink, np.full((N, N), np.radians(m.ANGLES[level])), P)[0]
    dark, light = pitch_of(0.3, 1.0, 1), pitch_of(0.6, 1.0, 2)
    even = pitch_of(0.3, 0.0, 1), pitch_of(0.6, 0.0, 2)
    print(f"  line spacing in pitches: dark {dark:.2f}, light {light:.2f}; even {even[0]:.2f}, {even[1]:.2f}")
    ok("darker is tighter", dark < 0.8 * light)
    ok("zero is even", abs(even[0] - 1) < 0.1 and abs(even[1] - 1) < 0.1)


def test_order_zero_is_noise_not_stripes():
    along = np.full((N, N), np.radians(m.ANGLES[2]))
    cv = lambda order: mt.spacing(m.render(flat(0.5), **dict(PLAIN, order=order))[1], along, P)[1]
    ink = m.render(flat(0.5), **dict(PLAIN, order=0.0))[1].mean()
    print(f"  spacing cv: order 1 {cv(1.0):.2f}, order 0 {cv(0.0):.2f}; ink at order 0 {ink:.2f}")
    ok("order 0 is irregular", cv(0.0) > 0.15 and cv(0.0) > 2 * cv(1.0))
    ok("order 0 still has ink", ink > 0.2)


def test_drift_slides_the_lines_and_wraps():
    pic = flat(0.5)
    r = m.render(pic, **PLAIN)
    ink = lambda d: m.draw(r[2], r[3], r[4], pic, **dict(PLAIN, drift=d))[1]
    ok("a whole period is the same picture", float(np.abs(ink(1.0) - ink(0.0)).mean()) < 0.01)
    ok("half a period moves them", float(np.abs(ink(0.5) - ink(0.0)).mean()) > 0.3)


def test_phase_maps_are_sawtooth_positions_of_the_lines():
    pic = flat(0.5)
    r = m.render(pic, **PLAIN)
    out = m.draw(r[2], r[3], r[4], pic, maps=True, **PLAIN)
    across, along = out[2], out[3]
    ok("in range", across.min() >= 0 and across.max() <= 1 and along.min() >= 0 and along.max() <= 1)
    on_center = np.abs(across - 0.5) < 0.1
    ok("ink on the line centers", float(out[1][on_center].mean()) > 0.95)
    ok("blank between lines", float(out[1][np.abs(across - 0.5) > 0.45].mean()) < 0.05)
    ok("unconnected is zero", m.draw(r[2], r[3], r[4], pic, live=0.0, maps=True, **PLAIN)[2].max() == 0)


def test_lattice_makes_one_dot_per_cell_and_zero_changes_nothing():
    pic = flat(0.45)
    base = m.render(pic, **PLAIN)
    dots = m.render(pic, **dict(PLAIN, lattice=1.0))[1]
    count = components(dots > 0.5)
    cells = (1 / P) ** 2
    print(f"  lattice: {count} dots for about {cells:.0f} cells, ink {dots.mean():.2f}")
    ok("one dot per cell", 0.75 * cells < count < 1.15 * cells)
    ok("dot area follows tone", 0.3 < dots.mean() < 0.65)
    ok("lattice 0 is the lines", np.array_equal(base[1], m.draw(base[2], base[3], base[4], pic, **dict(PLAIN, lattice=0.0))[1]))


def test_tone_ranges_split_the_ink_exactly():
    ramp = flat(0.0)
    ramp[..., :3] = np.linspace(0.05, 0.9, N, dtype=F32)[None, :, None]
    base = dict(PLAIN, marks=1.0, outline=0.9)
    r = m.render(ramp, **base)
    ink = lambda lo, hi, f=0.0: m.draw(r[2], r[3], r[4], ramp, **dict(base, tone_lo=lo, tone_hi=hi, tone_falloff=f))[1]
    for f in (0.0, 0.2):
        dark, light = ink(0.0, 0.5, f), ink(0.5, 1.0, f)
        ok(f"falloff {f}: two ranges add up to the whole", np.allclose(dark + light, r[1], atol=1e-5))
    dark, light = ink(0.0, 0.5), ink(0.5, 1.0)
    ok("each draws something", dark.max() > 0.5 and light.max() > 0.5)
    ok("dark range stays on the dark side", float(dark[:, N * 3 // 4:].max()) == 0.0)
    ok("light range stays on the light side", float(light[:, :N // 4].max()) == 0.0)
    ok("swapped handles are sorted", np.array_equal(ink(0.7, 0.2), ink(0.2, 0.7)))
    ok("default draws everything", np.array_equal(ink(0.0, 1.0), r[1]))


def test_angle_spread_zero_gives_every_area_the_same_direction():
    pic = split(0.3, 0.55)  # two areas that normally run at 18 and 128 degrees
    ink = m.render(pic, **dict(PLAIN, angle_spread=0.0))[1]
    for name, cols in (("left", slice(N // 8, N // 8 + N // 4)), ("right", slice(N // 2 + N // 8, N // 2 + N // 8 + N // 4))):
        crop = ink[N // 4: N // 4 + N // 4, cols]  # square, as the metric expects
        err = mt.angle_error(crop, np.zeros(crop.shape), P)[0]
        print(f"  {name}: {err:.1f} deg from horizontal")
        check(name + " is horizontal", err, 10.0)
    ok("default is unchanged", np.array_equal(m.render(pic, **PLAIN)[1], m.render(pic, **dict(PLAIN, angle_spread=1.0))[1]))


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


def test_shaders_assign_to_no_built_in_name():
    """Assigning to a constant or operator stops a shader compiling; its Params then read as invalid messages."""
    reserved = r"(pi|twopi|halfpi|e|phi|sqrt2|DEGTORAD|RADTODEG|norm|snorm|dim|cell|in|out|mix|step|length|cross|noise|active)"
    for path in sorted((Path(__file__).parents[3] / "src" / "f_engrave").glob("codebox_*.gen")):
        code = re.sub(r"//.*", "", path.read_text())
        found = re.findall(r"(?:^|[;{,])\s*" + reserved + r"\s*(?:\+=|=(?!=))", code, re.M)
        found += re.findall(r"Param\s+" + reserved + r"\s*\(", code)
        ok(f"{path.name}: {found}", not found)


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


TEAL, ORANGE = np.array([0.0, 0.6, 0.6], F32), np.array([1.0, 0.25, 0.0], F32)


def plate_of(color, cov):
    """A plate as f_separate makes one: ink color times coverage, on black."""
    t = flat(0.0)
    t[..., :3] = np.broadcast_to(np.asarray(cov, F32), (N, N))[..., None] * color
    return t


def test_plate_draws_where_the_ink_is_and_leaves_black_empty():
    cov = np.where(np.arange(N) < N // 2, 0.9, 0.0)[None, :]
    pic = plate_of(ORANGE, cov)
    printed, ink = m.render(pic, pitch=P, plate=1.0)[:2]
    edge = N // 16
    ok("marks on the inked half", ink[:, :N // 2 - edge].mean() > 0.4)
    ok("the empty half is exactly black", printed[:, N // 2 + edge:, :3].max() == 0)
    ok("Picture mode inks the empty half (why Plate exists)", m.render(pic, pitch=P)[1][:, N // 2 + edge:].mean() > 0.7)


def test_plate_marks_keep_the_inks_hue_at_full_brightness():
    printed, ink = m.render(plate_of(TEAL, 0.8), pitch=P, plate=1.0)[:2]
    want = ink[..., None] * (TEAL / TEAL.max())
    check("color is the normalized ink times the mark", float(np.abs(printed[..., :3] - want).max()), 1e-4)


def test_plate_ink_grows_with_coverage():
    means = [float(m.render(plate_of(ORANGE, c), pitch=P, plate=1.0)[1].mean()) for c in (0.0, 0.25, 0.5, 0.75, 1.0)]
    print("  coverage 0 to 1:", [round(x, 3) for x in means])
    ok("none, then rising", means[0] == 0 and all(b > a for a, b in zip(means, means[1:])))


def test_plate_matches_picture_of_the_inverse_tone():
    """Plate changes only the tone read and the final color: its marks are Picture's marks for 1 - coverage,
    except the faint end, where paper goes blank and a plate does not (next test)."""
    cov = np.linspace(0.35, 1.0, N, dtype=F32)[None, :]
    inverse = flat(0.0)
    inverse[..., :3] = (1 - np.broadcast_to(cov, (N, N)))[..., None]
    a = m.render(plate_of(np.array([1, 0, 0], F32), cov), pitch=P, plate=1.0)[1]
    b = m.render(inverse, pitch=P)[1]
    check("mean ink difference", float(np.abs(a - b).mean()), 5e-3)


def test_plate_faint_ink_area_follows_its_coverage():
    for kw in ({}, dict(lattice=1.0)):
        area = {c: float(m.render(plate_of(ORANGE, c), pitch=P, plate=1.0, **kw)[1].mean()) for c in (0.02, 0.06, 0.1, 0.15, 0.2, 0.25)}
        print("  coverage: ink area", {c: round(a, 3) for c, a in area.items()})
        ok("noise in the black stays black", area.pop(0.02) == 0)
        for c, a in area.items():
            check(f"area at {c}", abs(a - c), 0.05)
        ok("rising", list(area.values()) == sorted(area.values()))
    ok("Picture still leaves its lightest tones blank", m.render(flat(0.9), pitch=P)[1].max() == 0)


def test_plate_safety():
    pic = plate_of(ORANGE, 0.5)
    pic[20:40, 20:40], pic[60:70] = np.nan, 5.0
    printed = m.render(pic, sweeps=3, pitch=0.08, plate=1.0)[0]
    ok("finite and bounded", np.isfinite(printed).all() and printed.min() >= 0 and printed.max() <= 1)
    r = m.render(pic, sweeps=1, pitch=0.1, plate=1.0)
    ok("unconnected is black", m.draw(r[2], r[3], r[4], pic, live=0.0, pitch=0.1, plate=1.0)[0][..., :3].max() == 0)


def test_shipped_shaders_match_the_mirror_in_both_modes():
    """The text of pre_h, pre_v and draw, run in NumPy (not the GPU: that is bench_engrave.py), against the mirror."""
    h, w, p = 360, 640, 0.03  # the blur stages' own size
    aspect, src = w / h, Path(__file__).parents[3] / "src" / "f_engrave"
    v, u = np.mgrid[0:h, 0:w].astype(F32) / F32(h)
    u = u / F32(aspect)
    color, ink = np.ones((h, w, 4), F32), np.ones((h, w, 4), F32)
    color[..., :3] = np.stack([u, v, 0.5 + 0.5 * np.sin(9 * u) * np.cos(7 * v)], -1)
    ink[..., :3] = (u * 1.05 - 0.02).clip(0, 1)[..., None] * np.array([0.45, 0.0, 1.0], F32)
    for plate, pic in ((0.0, color), (1.0, ink)):
        kw = dict(plate_mode=plate, width=w, height=h)
        soft = m.DEFAULTS["smooth"]
        first = cb.execute(src / "codebox_pre_h.gen", [pic], soften=soft, **kw)[0]
        lum = cb.execute(src / "codebox_pre_v.gen", [first], soften=soft)[0]
        want, field = m.prepare(pic, **dict(m.DEFAULTS, pitch=p, plate=plate))
        n = 4 if plate else 3   # the fourth channel carries color in Plate mode only
        check(f"plate {plate}: blur", float(np.abs(lum - want)[..., :n].max()), 1e-4)
        state = m.settle(field, w, h, p, 6)
        for look in ({}, dict(marks=0.0), dict(lattice=1.0), dict(lattice=0.5), dict(tone_lo=0.2, tone_hi=0.8, tone_falloff=0.1)):
            st = m.settle(field, w, h, p, 6, lattice=look["lattice"]) if "lattice" in look else state
            mk = {{"marks": "mix"}.get(k, k): x for k, x in look.items()} | dict(pitch=p, plate=plate)  # the mirror's names
            across, along, cross = _positions(st, field, want, pic, mk)
            phases = np.stack([across, along, cross, np.ones_like(across)], -1)
            got = cb.execute(src / "codebox_draw.gen", [phases, field, want, pic], pitch=p, src_picture=1.0, cross_hatch=0.0, **kw, **look)
            printed, mask = m.draw(st, field, want, pic, **mk)
            # cross positions are not an output of the mirror, so the cross set is off on both sides
            print(f"  plate {plate} {look}: print {np.abs(got[0] - printed).max():.1e} mask {np.abs(got[1][..., 0] - mask).max():.1e}")
            check("print", float(np.abs(got[0] - printed).max()), 2e-3)
            check("mask", float(np.abs(got[1][..., 0] - mask).max()), 2e-3)
            ok("draws something", mask.max() > 0.5)


def _positions(state, field, lum, pic, params):
    """Line positions in cycles from the mirror's maps (sawtooth 0 to 1, 0.5 on a line)."""
    params["cross"] = 0.0
    _, _, across, along = m.draw(state, field, lum, pic, maps=True, **params)
    return across - F32(0.5), along - F32(0.5), np.zeros_like(across)


if __name__ == "__main__":
    sys.exit(run(globals()))
