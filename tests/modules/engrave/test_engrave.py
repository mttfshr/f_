"""The f_engrave mirror meets the spec's limits (SC-001 to SC-007, set by Matt 2026-12-07).

Run:  tests/run.sh -q tests/modules/engrave/test_engrave.py
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent / "spike"))

from harness import check, run  # noqa: E402
import engrave_mirror as m  # noqa: E402
import fields as f  # noqa: E402
import metrics as mt  # noqa: E402

N, P, T, SWEEPS = 512, 0.03, 0.5, 100
SMOOTH = ["F1_0", "F1_45", "F1_90", "F1_23", "F3_bend", "F2_rings"]
CV_LIMIT = {"F2_rings": 0.18}  # SC-002: 0.10, except rings
F32 = np.float32


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def flat(level, h=N, w=N):
    t = np.full((h, w, 4), level, F32)
    t[..., 3] = 1
    return t


def render(name, tone=T, sweeps=SWEEPS, n=N, pitch=P, **kw):
    tensor = f.tensor(name, n)
    state = m.settle(tensor, n, n, pitch, sweeps, **kw)
    return m.draw(state, tensor, flat(tone, n, n), pitch, **kw), state, tensor


def test_grid_follows_pitch_and_aspect_not_pixels():
    for w, h in ((512, 512), (1920, 1080)):
        ok(f"{w}x{h}", m.grid_dim(w, h, P) == (34, int(np.ceil(w / h / P - 1e-4))))


def test_sc001_to_003_on_smooth_fields():
    for name in SMOOTH:
        img = render(name, offsets=(0.0, 0.0, 0.0))[0][..., 0]
        along = f.axis(name, *f.coords(N))
        area, angle = mt.area_error(img, T, P), mt.angle_error(img, along, P)[0]
        cv = mt.spacing(img, along, P)[1]
        print(f"  {name:9s} area {area:.4f} cv {cv:.3f} angle {angle:.1f} gap95 {mt.continuity(img, along, P)[1]:.2f}")
        check(name + " area", area, 0.01)
        check(name + " spacing cv", cv, CV_LIMIT.get(name, 0.10))
        check(name + " angle deg", angle, 7.0)


def test_area_law_across_tones_and_exact_extremes():
    for level in (0.1, 0.3, 0.8):
        check(f"tone {level}", mt.area_error(render("F1_23", level)[0][..., 0], level, P), 0.01)
    ok("tone 0 is blank", render("F2_rings", 0.0)[0][..., :3].max() == 0)
    ok("tone 1 is solid", render("F2_rings", 1.0)[0][..., :3].min() == 1)


def test_plate_offsets_turn_the_lines():
    out = render("F1_0")[0]
    for p, deg in enumerate(m.OFFSETS):
        along = np.full((N, N), np.radians(deg))
        check(f"plate {p} at {deg:.0f} deg", mt.angle_error(out[..., p], along, P)[0], 7.0)


def test_sc006_plates_are_independent():
    base, _, tensor = render("F3_bend", sweeps=30)
    other = m.draw(m.settle(tensor, N, N, P, 30, offsets=(0.0, 60.0, 45.0)), tensor, flat(T), P,
                   offsets=(0.0, 60.0, 45.0))
    ok("R unchanged", np.array_equal(base[..., 0], other[..., 0]))
    ok("B unchanged", np.array_equal(base[..., 2], other[..., 2]))
    ok("G changed", not np.array_equal(base[..., 1], other[..., 1]))


def test_sc005_motion_one_sweep_per_frame():
    for name in ("F2_rings", "F3_bend", "F5_saddle"):
        state = m.settle(f.tensor(name, N), N, N, P, SWEEPS)
        prev, changes = None, []
        for k in range(30):
            tensor = f.tensor(name, N, (k / N, 0.4 * k / N))
            state = m.align(state, tensor, N, N, P)
            img = m.draw(state, tensor, flat(T), P)[..., :3]
            if prev is not None:
                changes.append(max(mt.stability(prev[..., p], img[..., p], T) for p in range(3)))
            prev = img
        print(f"  {name:9s} frame change median {np.median(changes):.3f} worst {max(changes):.3f}")
        check(name + " worst frame", max(changes), 0.10)


def test_sc005_draw_is_deterministic():
    a, state, tensor = render("F2_rings", sweeps=10)
    ok("same input, same output", np.array_equal(a, m.draw(state, tensor, flat(T), P)))


def test_sc007_render_size_and_aspect():
    for w, h in ((512, 512), (256, 256), (910, 512)):
        tensor = np.broadcast_to(f.tensor("F1_90", 4)[0, 0], (h, w, 4)).copy()  # vertical lines
        state = m.settle(tensor, w, h, P, SWEEPS)
        row = m.draw(state, tensor, flat(T, h, w), P)[h // 2, :, 0] > 0.5
        count = int((row[1:] & ~row[:-1]).sum())
        print(f"  {w}x{h}: {count} lines across")
        ok(f"{w}x{h} line count", abs(count - w / h / P) <= 2)


def test_zero_tensor_takes_the_fallback_angle():
    tensor = np.zeros((N, N, 4), F32)
    tensor[..., 1], tensor[..., 3] = 0.5, 1
    out = m.draw(m.settle(tensor, N, N, P, SWEEPS), tensor, flat(T), P)
    ok("finite", np.isfinite(out).all())
    check("plate R angle", mt.angle_error(out[..., 0], np.full((N, N), np.radians(45.0)), P)[0], 7.0)


def test_non_finite_input_does_not_reach_the_output():
    tensor, tone = f.tensor("F3_bend", 128), flat(T, 128, 128)
    tensor[10:20, 10:20], tone[30:40, 30:40] = np.nan, np.inf
    out = m.draw(m.settle(tensor, 128, 128, 0.08, 5), tensor, tone, 0.08)
    ok("finite and bounded", np.isfinite(out).all() and out.min() >= 0 and out.max() <= 1)


def test_bypass_passes_the_tone():
    tone = flat(0.3, 64, 64)
    ok("bypass", np.array_equal(m.draw(m.settle(tone, 64, 64, 0.1, 1), tone, tone, 0.1, bypass=1), tone))


def test_pitch_change_resettles_from_the_old_state():
    tensor = f.tensor("F2_rings", N)
    state = m.settle(tensor, N, N, 0.045, SWEEPS)
    state = m.settle(tensor, N, N, P, SWEEPS, state=state)
    img = m.draw(state, tensor, flat(T), P)[..., 0]
    check("spacing cv after a pitch change", mt.spacing(img, f.axis("F2_rings", *f.coords(N)), P)[1], CV_LIMIT["F2_rings"])


if __name__ == "__main__":
    sys.exit(run(globals()))
