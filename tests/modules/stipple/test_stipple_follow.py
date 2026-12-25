"""test_stipple_follow.py -- tier-1 checks for Stipple's tensor inlet: the new codebox's text against the shipped one (nothing changes for existing
patches) and against the mirror, then direction, density, seam and drift.
Run:  tests/run.sh -q tests/modules/stipple/test_stipple_follow.py"""
import sys

import numpy as np

import paths as _paths
from harness import check, run
import codebox_np
import stipple_mirror as m

F = np.float32
GEN = _paths.REPO / "src/f_stipple/codebox_stipple.gen"
OLD = _paths.REPO / "tests/modules/stipple/codebox_before_follow.gen"
H, W = 360, 640          # not square, on purpose


def picture(h=H, w=W, v=None):
    y, x = np.mgrid[0:h, 0:w].astype(F)
    t = np.ones((h, w, 4), F)
    t[..., 0], t[..., 1], t[..., 2] = x / w, y / h, .5 + .5 * np.sin(x * .05)
    if v is not None:
        t[..., :3] = v
    return t


def tensor(lines_at, coh=1., strength=1., h=H, w=W):
    """Lines running at `lines_at` degrees (a number, or one per pixel)."""
    a = np.radians(2 * (np.asarray(lines_at, float) + 90))
    t = np.ones((h, w, 4), F)
    t[..., 0], t[..., 1], t[..., 2] = strength / 2 * (1 + coh * np.cos(a)), strength / 4 * coh * np.sin(a) + .5, strength / 2 * (1 - coh * np.cos(a))
    return t


def turning(h=H, w=W):
    y, x = np.mgrid[0:h, 0:w]
    return np.degrees(np.arctan2(y - h / 2, x - w / 2)) + 90


def noise(h=H, w=W):
    r = np.random.default_rng(3)
    return tensor(r.random((h, w)) * 180, r.random((h, w)), r.random((h, w)) ** 4 * 60, h, w)


def text(path, src, ten, **kw):
    ins = [src, np.zeros_like(src) if ten is None else ten] if path == GEN else [src]
    if path == GEN:
        kw = dict(kw, width=src.shape[1], height=src.shape[0])
    return codebox_np.execute(path, ins, **kw)


def grain(ten, **kw):
    """The grain itself: a wide Soft. in source mode leaves the hash readable instead of cut to dots."""
    kw = dict(dict(anisotropy=1., softness=1., threshold=.5, src_mode=0.), **kw)
    return m.stipple(picture(), tensor=ten, **kw)[1][..., 0].astype(float)


def spectrum(a):
    h, w = a.shape
    p = np.abs(np.fft.fft2((a - a.mean()) * np.hanning(h)[:, None] * np.hanning(w))) ** 2
    return p, np.fft.fftfreq(h)[:, None], np.fft.fftfreq(w)[None, :]


def lines_at(a):
    """Direction of the strongest lines, degrees."""
    p, fy, fx = spectrum(a)
    i, j = np.unravel_index(p.argmax(), p.shape)
    return np.degrees(np.arctan2(fy[i, 0], fx[0, j])) + 90


def peak_share(a):
    p = spectrum(a)[0]
    return float(p.max() / p.sum())


def off(a, b):
    return abs((a - b + 90) % 180 - 90)


SETTINGS = (dict(), dict(anisotropy=1., angle=33., freq=7.), dict(anisotropy=2.5, zoom=.6, along_phase=.3, across_phase=-.2),
            dict(softness=1., threshold=.8, colorize=.7, coarseness=70.), dict(bypass_gate=1.))


def test_nothing_changes_without_a_tensor():
    src = picture()
    for i, kw in enumerate(SETTINGS):
        for mode in (0., 1.):
            old = text(OLD, src, None, src_mode=mode, **kw)
            for name, ten, fol in (("no tensor, Follow 1", None, 1.), ("no tensor, Follow 0.4", None, .4), ("a tensor, Follow 0", noise(), 0.)):
                for k, (a, b) in enumerate(zip(old, text(GEN, src, ten, src_mode=mode, follow=fol, **kw))):
                    check(f"settings {i}, src_mode {mode}, {name}: outlet {k} exactly as before", np.abs(a - b).max(), 0)


def test_text_matches_the_mirror():
    src = picture()
    for i, kw in enumerate(SETTINGS):
        for mode in (0., 1.):
            for name, ten in (("noise", noise()), ("turning", tensor(turning(), .8)), ("zero", tensor(0, 0, 0))):
                kw2 = dict(kw, src_mode=mode, follow=.7)
                for k, (a, b) in enumerate(zip(text(GEN, src, ten, **kw2), m.stipple(src, tensor=ten, **kw2))):
                    bad = (np.abs(a - b).max(-1) > .02).mean() * 100
                    check(f"settings {i}, src_mode {mode}, {name}, outlet {k}: percent of pixels off", bad, .5)


def test_direction():
    errs = [off(lines_at(grain(tensor(d))), d) for d in range(0, 180, 5)]
    check("straight fields, worst degrees off", max(errs), 6.5)
    check("straight fields, mean degrees off (FR-003: 10)", float(np.mean(errs)), 4)
    slots = [off(lines_at(grain(tensor(d))), d) for d in np.arange(16) * 11.25]
    check("on one of the 16 directions, degrees off", max(slots), 1.5)
    for ang in (45, -90):
        check(f"Angle {ang} turns lines at 22.5 by as much", off(lines_at(grain(tensor(22.5), angle=ang)), 22.5 + ang), 1.5)


def test_no_seam_and_strength():
    check("0 and 180 degrees give the same grain", (np.abs(grain(tensor(0)) - grain(tensor(180))) > .02).mean(), .002)
    a = grain(tensor(turning(), .7))
    for s in (.01, 60.):
        check(f"strength {s}: share of pixels that change", (np.abs(a - grain(tensor(turning(), .7, s))) > .02).mean(), .002)


def test_no_direction_no_lines():
    lined, bare, zero = (peak_share(grain(t)) for t in (tensor(30), tensor(30, 0.), tensor(0, 0, 0)))
    check("directional: a peak 100 times plain white noise's (0 = yes)", 0 if lined > 100 * peak_share(np.random.default_rng(0).random((H, W))) else 1, 0)
    check("no directionality: peak against the lined grain's", bare / lined, .1)
    check("zero strength: the same", zero / lined, .1)


def test_density():
    for an in (.5, 1., 2.):
        for coh in (0., .5, 1.):
            for t in (.2, .5, .8):
                kw = dict(anisotropy=an, threshold=t, softness=.1)
                d = grain(tensor(turning(), coh), **kw).mean() - grain(tensor(turning(), coh), follow=0., **kw).mean()
                check(f"Aniso. {an}, directionality {coh}, Thresh. {t}: points of white (FR-005: 2)", abs(d) * 100, 2)


def test_along_slides_the_lines():
    a, b = grain(tensor(90)), grain(tensor(90), along_phase=10 / W)
    check("Along by 10 pixels", np.abs(a[:, 10:] - b[:, :-10]).max(), .03)


def test_mutations_are_caught():
    e = max(off(lines_at(grain(tensor(d), cap=99.)), d) for d in (20, 70, 110))
    check("without the spacing cap the lines go wrong (0 = caught)", 0 if e > 15 else 1, 0)
    e = max(off(lines_at(grain(tensor(d), directions=4)), d) for d in (20, 65))
    check("with 4 directions the error shows (0 = caught)", 0 if e > 10 else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
