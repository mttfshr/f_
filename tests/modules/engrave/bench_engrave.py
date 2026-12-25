"""
bench_engrave.py -- f_engrave Tier 2 (tasks.md T044): every stage codebox under src/f_engrave/ run on the GPU
through the codebox bench and diffed against the NumPy mirror (engrave_mirror.py), then the alignment loop
host-sequenced over frames and the cost of the heavy stages.

Each stage is one job, fed the MIRROR's output for the stage before it, so a stage's error is its own and does
not accumulate. Stages and their inlets (the headers of the codebox files):
    pre_h, pre_v  in1 = picture / horizontally blurred luminance          640 x 360
    mask_h        in1 = blurred luminance; out1 = levels 0-3, out2 = levels 4-7   320 x 180
    mask_v        in1, in2 = the two horizontally blurred mask textures; out1, out2 likewise
    field         in1, in2 = blurred masks, in3 = luminance, in4 = vecfield     640 x 360 (R axis, G level, B period)
    align         in1 = field, in2 = previous state                              320 x 180
    hold          in1 = state (identity)
    phase         in1 = state, in2 = field, in3 = luminance                      render size
    draw          in1 = phase output, in2 = field, in3 = luminance, in4 = picture; four outlets

The bench is the only thing that runs the shaders: test_engrave.py checks the mirror, and a shader that reads a name
it never defines (the `level` of the first tone-range build, 2026-12-09) compiles clean and passes the mirror's tests.
test_tone_range_splits_the_ink_on_the_gpu is the check that would have caught it.

Tolerances are PROVISIONAL (set from the mechanism, not yet from a run): the first run's numbers go in the T044 record
and the tolerances are tightened or explained from them. Where a metric is a percentile, the texels it drops are the
ones next to a level cut, where the two sides of a threshold legitimately disagree by one texel.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/engrave/bench_engrave.py     (Max must be in front; ask Matt first)
"""
GROUP = "regression"   # see tests/lib/benchdeps.py list --group
ORDER = 190

import sys
from pathlib import Path

import numpy as np

import benchclient as bc
import paths as _paths
from harness import check, note, run, slow

sys.path.insert(0, str(Path(__file__).parent))
import engrave_mirror as m  # noqa: E402

F32 = np.float32
SRC = _paths.REPO / "src" / "f_engrave"
W, H = 640, 360
ASPECT = W / H
PITCH = 0.02          # coarse enough that the mirror's per-kernel loops stay quick; the shaders do not care
STAGES = ("pre_h", "pre_v", "mask_h", "mask_v", "field", "align", "hold", "phase", "draw")


def code(stage):
    return (SRC / f"codebox_{stage}.gen").read_text()


# The bench keeps a Param's last value between jobs, and an undeclared Param is an "invalid message": every job sends
# the full base set below, cut down to what the stage declares, plus the case's deltas.
BASE = dict(width=float(W), height=float(H), soften=0.005, areas=4.0, line_angle=0.0, angle_spread=1.0, bend=0.8,
            spacing=1.0, field_amt=1.0, src_vec=0.0, pitch=PITCH, stroke_len=1.0, order=1.0, lattice=0.0,
            cross_hatch=1.0, drift=0.0, hairline=0.08, swell=1.6, marks=1.0, outline=0.9, tone_lo=0.0, tone_hi=1.0,
            tone_falloff=0.0, plate_mode=0.0, src_picture=1.0, bypass_gate=0.0)  # src_picture 1 = a picture is connected (0 blanks the ink)


def gpu(stage, inputs, dim, all_outputs=False, **deltas):
    declared = bc.param_defaults(code(stage))
    params = {k: v for k, v in {**BASE, **deltas}.items() if k in declared}
    unknown = [k for k in deltas if k not in declared]
    if unknown:
        raise AssertionError(f"{stage} declares no Param {unknown}")
    out, r = bc.run_pass(code(stage), inputs, dim=dim, params=params, timeout_ms=60000, all_outputs=all_outputs)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"{stage}: bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


# ---------------------------------------------------------------- fixtures (built once; the mirror is slow)

_CACHE = {}


def picture():
    """640 x 360 float32 RGBA: blobs, a ramp, a hard-edged block and a little noise, so every tone from black to white is present."""
    if "picture" not in _CACHE:
        v, u = np.mgrid[0:H, 0:W].astype(F32)
        x, y = u / W * ASPECT, v / H
        lum = 0.5 + 0.28 * np.sin(5.0 * x + 1.0) * np.cos(4.0 * y) + 0.25 * np.exp(-((x - 0.8) ** 2 + (y - 0.5) ** 2) / 0.05)
        lum = lum - 0.55 * np.exp(-((x - 1.4) ** 2 + (y - 0.35) ** 2) / 0.03) + 0.1 * (x / ASPECT - 0.5)
        lum = lum + 0.03 * np.random.default_rng(3).standard_normal((H, W))
        lum[110:250, 400:520] = 0.12          # a hard-edged dark block: the outline needs a real step in tone to draw anywhere
        lum = np.clip(lum, 0.0, 1.0).astype(F32)
        _CACHE["picture"] = np.stack([lum, np.clip(lum * 0.9 + 0.05, 0, 1), np.clip(lum * 0.7 + 0.1, 0, 1),
                                      np.ones_like(lum)], -1).astype(F32)
    return _CACHE["picture"]


def chain(areas=4, **kw):
    """The mirror's stages for the fixture: (lum_h, lum, masks_h, masks, field, state)."""
    key = ("chain", areas, tuple(sorted(kw.items())))
    if key not in _CACHE:
        pic = picture()
        lum_h = m.pre_blur(pic, ASPECT, 0.005, 0, True)
        lum = m.pre_blur(lum_h, ASPECT, 0.005, 1, False)
        masks_h = m.mask_blur(lum, ASPECT, areas, 0, True)
        masks = m.mask_blur(masks_h, ASPECT, areas, 1, False)
        field = m.field_stage(lum, masks, ASPECT, areas, 0.0, 0.8, **kw)
        _CACHE[key] = (lum_h, lum, masks_h, masks, field)
    return _CACHE[key]


def state_after(sweeps, areas=4):
    key = ("state", sweeps, areas)
    if key not in _CACHE:
        field = chain(areas)[4]
        _CACHE[key] = m.settle(field, W, H, PITCH, sweeps)
    return _CACHE[key]


def circ(a, b):
    """Distance between two phases in cycles (0 to 0.5)."""
    d = np.abs(a - b)
    return np.minimum(d, 1.0 - d)


def split8(t):
    return np.ascontiguousarray(t[..., :4]), np.ascontiguousarray(t[..., 4:])


# ---------------------------------------------------------------- tests

def test_every_stage_compiles_and_runs():
    """The cheapest check, and the one a bad name or a statement-budget overflow fails: each shipped codebox loads with
    no Max errors and produces a frame (draw: all four outlets)."""
    lum_h, lum, masks_h, masks, field = chain()
    mh1, mh2 = split8(masks_h)
    st = state_after(1)
    zero = np.zeros((H, W, 4), F32)
    jobs = {"pre_h": ([picture()], (W, H)), "pre_v": ([lum_h], (W, H)), "mask_h": ([lum], (320, 180)),
            "mask_v": ([mh1, mh2], (320, 180)), "field": ([split8(masks)[0], split8(masks)[1], lum, zero], (W, H)),
            "align": ([field, st], (320, 180)), "hold": ([st], (320, 180)),
            "phase": ([st, field, lum], (W, H)), "draw": ([lum, field, lum, picture()], (W, H))}
    for stage in STAGES:
        ins, dim = jobs[stage]
        out, r = bc.run_pass(code(stage), ins, dim=dim, all_outputs=True,
                             params={k: v for k, v in BASE.items() if k in bc.param_defaults(code(stage))}, timeout_ms=60000)
        for e in r["errors"]:
            print(f"      {stage} error text: {e}")
        check(f"{stage}: status ok", 0 if r["status"] == "ok" else 1, 0)
        check(f"{stage}: first outlet captured", 0 if out[0] is not None else 1, 0)
        check(f"{stage}: frame is finite", 0 if np.isfinite(out[0]).all() else 1, 0)
    # draw writes four outlets
    out, _ = bc.run_pass(code("draw"), jobs["draw"][0], dim=(W, H), all_outputs=True,
                         params={k: v for k, v in BASE.items() if k in bc.param_defaults(code("draw"))}, timeout_ms=60000)
    check("draw: all four outlets captured", sum(o is None for o in out), 0)


def test_blur_stages_match_the_mirror():
    """pre_h, pre_v: 17-tap Gaussians on one axis. Pure sums of samples: stacked-sample tolerance (bench-test-authoring 7)."""
    lum_h, lum, _, _, _ = chain()
    got_h = gpu("pre_h", [picture()], (W, H))
    got_v = gpu("pre_v", [lum_h], (W, H))
    check("pre_h vs mirror (max abs)", np.abs(got_h[..., 0] - lum_h[..., 0]).max(), 2e-3)
    check("pre_v vs mirror (max abs)", np.abs(got_v[..., 0] - lum[..., 0]).max(), 2e-3)


def _away_from_cuts(lum, areas, eps=2e-3, reach=40):
    """320 x 180 boolean: no texel within `reach` source texels (the blur's footprint is about +-0.05 frame heights = 18) has its
    luminance within `eps` of a level cut. A threshold on a flat region that sits on a cut flips on the hardware's 8-bit bilinear
    weights (about 1e-4), and flips many of the 19 taps together, so those texels are judged by their means, not texel by texel."""
    near = np.min([np.abs(lum[..., 0] - np.float32(c)) for c in m.CUTS[areas]], axis=0) < eps
    out = near.copy()
    for ax in (0, 1):
        acc = out.copy()
        for k in range(1, reach + 1):
            acc |= np.roll(out, k, ax) | np.roll(out, -k, ax)
        out = acc
    return ~out[::2, ::2]


def test_mask_stages_match_the_mirror():
    """mask_h cuts the luminance into eight level masks and blurs them across; mask_v blurs them down. mask_h is a threshold of
    a sample, so it is judged away from the cuts (see _away_from_cuts) by max abs, and everywhere by the plane means;
    mask_v (no threshold) by max abs everywhere."""
    for areas in (3, 4, 6):
        _, lum, masks_h, masks, _ = chain(areas)
        o1, o2 = gpu("mask_h", [lum], (320, 180), all_outputs=True, areas=float(areas))[:2]
        got = np.concatenate([o1, o2], -1)
        d = np.abs(got - masks_h)
        far = _away_from_cuts(lum, areas)
        note(f"mask_h areas={areas}: texels judged / max diff there / max diff anywhere", f"{far.mean():.1%} / {d[far].max():.2e} / {d.max():.2e}")
        check(f"mask_h areas={areas}: max abs away from the cuts", d[far].max() if far.any() else 0.0, 2e-3)
        check(f"mask_h areas={areas}: plane means vs mirror (max abs)", np.abs(got.reshape(-1, 8).mean(0) - masks_h.reshape(-1, 8).mean(0)).max(), 5e-3)
        mh1, mh2 = split8(masks_h)
        v1, v2 = gpu("mask_v", [mh1, mh2], (320, 180), all_outputs=True)[:2]
        check(f"mask_v areas={areas} vs mirror (max abs)", np.abs(np.concatenate([v1, v2], -1) - masks).max(), 2e-3)


def _field_error(got, want):
    same = np.abs(got[..., 1] - want[..., 1]) < 0.5
    d = np.abs(np.sin(2.0 * (got[..., 0] - want[..., 0])))      # axis is a line direction: 180 degrees is the same line
    return same, d


def test_field_matches_the_mirror_and_follows_a_vecfield():
    """field: R axis, G level, B across period. Level is a threshold (share of texels), axis is compared as a line
    direction where the levels agree (99.5th percentile, edge texels dropped), period by max abs."""
    _, lum, _, masks, field = chain()
    m1, m2 = split8(masks)
    zero = np.zeros((H, W, 4), F32)
    got = gpu("field", [m1, m2, lum, zero], (W, H))
    same, d = _field_error(got, field)
    note("field: level mismatch share", f"{1 - same.mean():.4%}")
    check("field: level mismatch share", 1 - same.mean(), 5e-3)
    check("field: axis error, 99.5th percentile of |sin 2d|", np.percentile(d[same], 99.5), 5e-2)
    check("field: period vs mirror (max abs)", np.abs(got[..., 2] - field[..., 2]).max(), 5e-3)
    # a vecfield pointing straight up (0.5, 1.0): the lines run vertically where it is strong enough to count
    vec = np.zeros((H, W, 4), F32)
    vec[..., 0], vec[..., 1], vec[..., 2], vec[..., 3] = 0.5, 1.0, 0.5, 1.0
    want = m.field_stage(lum, masks, ASPECT, 4, 0.0, 0.8, vec=vec)
    got_v = gpu("field", [m1, m2, lum, vec], (W, H), src_vec=1.0)
    same, d = _field_error(got_v, want)
    check("field with vecfield: axis error, 99.5th percentile", np.percentile(d[same], 99.5), 5e-2)
    moved = np.abs(np.sin(2.0 * (got_v[..., 0] - got[..., 0]))).mean()
    note("field with vecfield: mean axis change vs no vecfield", f"{moved:.3f}")
    check("the vecfield changes the axis (mean |sin 2d| > 0.2)", 0 if moved > 0.2 else 1, 0)


def test_one_align_sweep_matches_the_mirror():
    """align: one sweep from a mirror state. Phases are circular (compared mod 1 cycle); the level/axis code is exact."""
    field = chain()[4]
    s0 = state_after(2)
    want = m.align(s0, field, W, H, PITCH)
    got = gpu("align", [field, s0], (320, 180))
    rows, cols = m.grid_dim(W, H, PITCH)
    live = (slice(0, rows), slice(0, cols))
    err = np.stack([circ(got[live][..., c] / m.TWOPI, want[live][..., c] / m.TWOPI) for c in range(3)], -1)
    note("align: phase error p99.5 (cycles)", f"{np.percentile(err, 99.5):.2e}")
    check("align: phase error, 99.5th percentile (cycles)", np.percentile(err, 99.5), 1e-2)
    check("align: level/axis code mismatch share", (np.abs(got[live][..., 3] - want[live][..., 3]) > 1e-3).mean(), 5e-3)


def test_align_loop_settles_like_the_mirror():
    """The feedback loop on the bench (slot 1 out -> in2): after s frames the state is s sweeps from zero, as the mirror's
    settle(). Then the frame-to-frame change must fall: a loop that does not settle is not aligning."""
    field = chain()[4]
    steps = [1, 4, 19, 20, 39, 40]
    frames, r = bc.run_temporal(code("align"), [field, np.zeros((180, 320, 4), F32)], steps, feedback=(1, 2), dim=(320, 180),
                                params={k: v for k, v in BASE.items() if k in bc.param_defaults(code("align"))},
                                timeout_ms=120000)
    check("temporal: status ok", 0 if r["status"] == "ok" else 1, 0)
    rows, cols = m.grid_dim(W, H, PITCH)
    live = (slice(0, rows), slice(0, cols))
    for s in (1, 4):
        want = state_after(s)
        got = frames[s][0]
        e = np.percentile(circ(got[live][..., :3] / m.TWOPI, want[live][..., :3] / m.TWOPI), 99.5)
        note(f"step {s}: phase error p99.5 (cycles)", f"{e:.2e}")
        check(f"step {s}: phase vs mirror, 99.5th percentile (cycles)", e, 2e-2)

    def change(a, b):
        return float(np.mean(circ(frames[a][0][live][..., :3] / m.TWOPI, frames[b][0][live][..., :3] / m.TWOPI)))

    early, late = change(19, 20), change(39, 40)
    note("frame-to-frame change at 20 and 40", f"{early:.2e}, {late:.2e}")
    check("the loop settles (late change <= early change)", 0 if late <= early * 1.05 else 1, 0)


def test_hold_is_an_exact_identity():
    st = state_after(1)
    check("hold passes the state through unchanged", np.abs(gpu("hold", [st], (320, 180)) - st).max(), 0)


def _phase_and_draw(state, field, lum, pic, **deltas):
    ph = gpu("phase", [state, field, lum], (W, H), **{k: v for k, v in deltas.items() if k in bc.param_defaults(code("phase"))})
    return gpu("draw", [ph, field, lum, pic], (W, H), all_outputs=True, **deltas)


def test_phase_and_draw_match_the_mirror():
    """phase then draw on the GPU, against the mirror's draw: the print, the ink mask and the two phase maps. Marks have
    hard edges, so the ink is judged by the share of texels that differ and its mean, not by max abs."""
    _, lum, _, _, field = chain()
    state = state_after(8)
    pic = picture()
    want_print, want_ink, want_across, want_along = m.draw(state, field, lum, pic, maps=True, pitch=PITCH)
    got_print, got_ink, got_across, got_along = [o for o in _phase_and_draw(state, field, lum, pic)]
    ink = got_ink[..., 0]
    off = (np.abs(ink - want_ink) > 0.25).mean()
    note("draw: share of texels whose ink differs by > 0.25", f"{off:.4%}")
    check("draw: share of texels whose ink differs", off, 2e-2)
    check("draw: mean ink vs mirror", abs(float(ink.mean()) - float(want_ink.mean())), 1e-2)
    check("draw: ink is drawn at all", 0 if ink.max() > 0.5 else 1, 0)
    pr = np.abs(got_print[..., :3] - want_print[..., :3]).mean()
    check("draw: print vs mirror (mean abs)", pr, 1e-2)
    for name, got, want in (("across", got_across, want_across), ("along", got_along, want_along)):
        e = circ(got[..., 0], want)
        note(f"draw: {name} map error p99 (cycles)", f"{np.percentile(e, 99):.2e}")
        check(f"draw: {name} map vs mirror, 99th percentile (cycles)", np.percentile(e, 99), 2e-2)


def test_draw_controls_reach_the_gpu():
    """Each control on the draw stage changes the frame in the direction the mirror says. Only the drawn frame is compared
    (not mirror values): a Param that never takes its value gives zero change, which is what this catches."""
    _, lum, _, _, field = chain()
    state = state_after(8)
    pic = picture()
    ph = gpu("phase", [state, field, lum], (W, H))

    def ink(**d):
        return gpu("draw", [ph, field, lum, pic], (W, H), all_outputs=True, **d)[1][..., 0]

    base = ink()
    for name, delta in (("outline", dict(outline=0.0)), ("cross_hatch", dict(cross_hatch=0.0)), ("hairline", dict(hairline=0.0, swell=3.0)),
                        ("stroke_len", dict(stroke_len=0.3)), ("lattice", dict(lattice=1.0)), ("drift", dict(drift=0.5)),
                        ("marks", dict(marks=0.0))):
        change = float(np.abs(ink(**delta) - base).mean())
        note(f"{name}: mean ink change", f"{change:.4f}")
        check(f"{name} changes the ink (mean change > 1e-3)", 0 if change > 1e-3 else 1, 0)


def plate_picture():
    """A violet ink on black, coverage 0 to 1 across the frame, as f_separate makes a plate."""
    pic = np.zeros((H, W, 4), F32)
    cov = np.clip(np.linspace(-0.05, 1.05, W, dtype=F32), 0, 1)[None, :, None]
    pic[..., :3] = cov * np.array([0.45, 0.1, 1.0], F32)
    pic[..., 3] = 1
    return pic


def test_plate_mode_matches_the_mirror():
    """Plate mode, stage by stage: pre_h and pre_v carry tone plus the plate's color, draw prints that color on black.
    The faint end (3 to 20 percent coverage) must draw, and ink under 2 percent must not."""
    pic = plate_picture()
    first = m.pre_blur(pic, ASPECT, 0.005, 0, True, 1.0)
    lum, field = m.prepare(pic, **dict(m.DEFAULTS, pitch=PITCH, plate=1.0))
    check("plate pre_h vs mirror, all four channels", np.abs(gpu("pre_h", [pic], (W, H), plate_mode=1.0) - first).max(), 2e-3)
    check("plate pre_v vs mirror, all four channels", np.abs(gpu("pre_v", [first], (W, H)) - lum).max(), 2e-3)
    state = m.settle(field, W, H, PITCH, 8)
    want_print, want_ink = m.draw(state, field, lum, pic, pitch=PITCH, plate=1.0)
    got = _phase_and_draw(state, field, lum, pic, plate_mode=1.0)
    ink = got[1][..., 0]
    check("plate draw: share of texels whose ink differs", (np.abs(ink - want_ink) > 0.25).mean(), 2e-2)
    check("plate draw: mean ink vs mirror", abs(float(ink.mean()) - float(want_ink.mean())), 1e-2)
    check("plate draw: print vs mirror (mean abs)", np.abs(got[0][..., :3] - want_print[..., :3]).mean(), 1e-2)
    cov = 1.0 - lum[..., 0]
    faint = (cov > 0.05) & (cov < 0.20)
    note("plate draw: faint ink area, GPU / mirror / coverage", f"{ink[faint].mean():.3f} / {want_ink[faint].mean():.3f} / {cov[faint].mean():.3f}")
    check("plate draw: faint ink area follows its coverage", abs(float(ink[faint].mean() - cov[faint].mean())), 5e-2)
    check("plate draw: nothing under 2 percent coverage", float(got[0][..., :3][cov < 0.02].max()), 1e-6)


def test_tone_range_splits_the_ink_on_the_gpu():
    """The check that was missing on 2026-12-09. Two ranges that meet at 0.5 add up exactly to the whole, with and without
    falloff, each range draws something, and each stays on its own side of the picture's tones."""
    _, lum, _, _, field = chain()
    state = state_after(8)
    pic = picture()
    ph = gpu("phase", [state, field, lum], (W, H))

    def ink(lo, hi, f=0.0):
        return gpu("draw", [ph, field, lum, pic], (W, H), all_outputs=True, tone_lo=lo, tone_hi=hi, tone_falloff=f)[1][..., 0]

    whole = ink(0.0, 1.0)
    check("whole range draws something", 0 if whole.max() > 0.5 else 1, 0)
    for f in (0.0, 0.2):
        dark, light = ink(0.0, 0.5, f), ink(0.5, 1.0, f)
        check(f"falloff {f}: two ranges add up to the whole (max abs)", np.abs(dark + light - whole).max(), 1e-5)
    dark, light = ink(0.0, 0.5), ink(0.5, 1.0)
    check("dark range draws something", 0 if dark.max() > 0.5 else 1, 0)
    check("light range draws something", 0 if light.max() > 0.5 else 1, 0)
    L = lum[..., 0]
    check("dark range draws nothing where the tone is above 0.55", float(dark[L > 0.55].max()), 1e-6)
    check("light range draws nothing where the tone is below 0.45", float(light[L < 0.45].max()), 1e-6)
    check("swapped handles are sorted", np.abs(ink(0.7, 0.2) - ink(0.2, 0.7)).max(), 0)


def test_bypass_passes_the_picture_and_its_red_channel():
    """bypass_gate = 1 on draw: the print is the picture exactly and the other three outlets its red channel (the contract
    bench's BYPASS_EXPECT row for f_engrave)."""
    _, lum, _, _, field = chain()
    pic = picture()
    outs = gpu("draw", [lum, field, lum, pic], (W, H), all_outputs=True, bypass_gate=1.0)
    check("bypass: out1 is the picture", np.abs(outs[0] - pic).max(), 0)
    for k in (1, 2, 3):
        check(f"bypass: out{k + 1} is the red channel", np.abs(outs[k][..., 0] - pic[..., 0]).max(), 0)


@slow
def test_cost():
    """Cost per pass of the heavy stages at the render sizes that matter (NF-001). The whole chain runs align once per
    frame plus pre/mask/field (fixed size) plus phase and draw at the render size. Chain = 8 slots (bench-test-authoring 9)."""
    _, lum, _, _, field = chain()
    state = state_after(2)
    for w, h in ((640, 360), (1280, 720), (1920, 1080)):
        pic = np.random.default_rng(1).uniform(0, 1, (h, w, 4)).astype(F32)
        ph = np.random.default_rng(2).uniform(0, 1, (h, w, 4)).astype(F32)
        for stage, ins in (("phase", [state, field, lum]), ("draw", [ph, field, lum, pic])):
            params = {k: v for k, v in {**BASE, "width": float(w), "height": float(h)}.items() if k in bc.param_defaults(code(stage))}
            r = bc.measure(code(stage), ins, dim=(w, h), chain=8, params=params)
            check(f"{stage} {w}x{h}: status ok", 0 if r["status"] == "ok" else 1, 0)
            if r.get("gpu_bound"):
                note(f"{stage} {w}x{h}: ms per pass", f"{r['ms_per_pass']:.2f}")
            else:
                note(f"{stage} {w}x{h}: ms per pass (upper bound)", f"{r.get('ms_per_pass_upper_bound', float('nan')):.2f}")
    for stage, ins, dim in (("align", [field, state], (320, 180)), ("field", [split8(chain()[3])[0], split8(chain()[3])[1], lum, np.zeros((H, W, 4), F32)], (W, H))):
        params = {k: v for k, v in BASE.items() if k in bc.param_defaults(code(stage))}
        r = bc.measure(code(stage), ins, dim=dim, chain=8, params=params)
        check(f"{stage}: status ok", 0 if r["status"] == "ok" else 1, 0)
        note(f"{stage}: ms per pass", f"{r.get('ms_per_pass', r.get('ms_per_pass_upper_bound', float('nan'))):.2f}"
             + ("" if r.get("gpu_bound") else " (upper bound)"))


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
