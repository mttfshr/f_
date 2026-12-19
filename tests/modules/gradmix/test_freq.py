"""
test_freq.py -- tier-1 NumPy mirror tests for f_rivalry's Frequency mode (.specify/stable/f_rivalry/spec_freq.md, tasks_freq.md T002).
Ground truth is independent of the mirror's own split: numpy's fft of each picture alone, the f_phasemag mirror's swap_bins for
w = 1 and w = 0, closed forms for constant weights. Mutations: a wrong bin -k index in the Hermitian split, and a weight that
is not symmetrized, must each break a check.

  - the split: F_A, F_B from the packed spectrum equal fft2 of each picture alone (float32, 1e-4 relative);
  - w = 1 equals f_phasemag's swap (A's magnitude, B's phase), w = 0 its reverse (spec FR-005);
  - A = B: the result is the picture for any weight (identical spectra cross to themselves);
  - a symmetrized weight gives a real result (the imaginary part is rounding); an unsymmetrized one does not;
  - the weight: constant for equal dominance (Rivalry 0), symmetric, in 0..1, smoothing keeps constants and the mean;
  - the whole mode on the spike-style pairs: A leads a share of bins between the limits, the picture changes with time, the
    output is in 0..1, differs from a pixel mix, Mix 0 is the 50/50 mix;
  - finite on flat and impulse inputs.
Empirical limits (set at the first run, recorded in tasks_freq.md): LEAD_RANGE, MIN_CHANGE, MIN_LINE_DIST.
Run through tests/run.sh only (the system python3 has no numpy).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

import freq_mirror as fm
import gradmix_mirror as gm
from phasemag_mirror import swap_bins

F = np.float32
TOL = 1e-4


def rings(n=256):
    y, x = (np.mgrid[0:n, 0:n] - n / 2) / n
    r = np.sqrt(x * x + y * y)
    g = 0.5 + 0.5 * np.sin(2 * np.pi * 14 * r)
    return np.stack([g, 0.6 * g, 0.2 + 0.3 * g], -1).astype(F)


def noise(n=256, seed=3):
    rng = np.random.default_rng(seed)
    g = gm_smooth(rng.random((n, n)).astype(F))
    return np.stack([g, 0.4 + 0.5 * np.roll(g, 9, 0), 0.7 - 0.6 * g], -1).astype(F)


def gm_smooth(g):
    return fm.blur(g, 1.5, 4)


def bars(n=256):
    x = np.tile(((np.arange(n)[None, :] // 24) % 2), (n, 1))
    y = np.tile(np.linspace(0, 1, n)[:, None], (1, n))
    g = np.clip(0.2 + 0.6 * x + 0.2 * y, 0, 1).astype(F)
    return np.stack([g, 0.3 + 0.4 * (1 - x), 0.5 * g], -1).astype(F)


def gradient(n=256):
    g = np.tile(np.linspace(0, 1, n, dtype=F)[None, :], (n, 1))
    return np.stack([g, 1 - g, 0.5 * np.ones_like(g)], -1).astype(F)


PAIRS = {"noise/rings": (noise(), rings()), "gradient/bars": (gradient(), bars())}


def test_split_equals_each_spectrum():
    a, b = PAIRS["noise/rings"]
    u = np.fft.fft2(fm.fpic(a, b))
    fa, fb = fm.split(u)
    la, lb = gm.mirror_pad(fm.reduce_luma(a)), gm.mirror_pad(fm.reduce_luma(b))
    ra, rb = np.fft.fft2(la), np.fft.fft2(lb)
    check("F_A from the packed spectrum equals fft2(A)", float(np.abs(fa - ra).max() / np.abs(ra).max()), TOL)
    check("F_B from the packed spectrum equals fft2(B)", float(np.abs(fb - rb).max() / np.abs(rb).max()), TOL)
    # mutation: bin -k off by one (the roll without the +1): must break the split
    n = 256
    bad_idx = (n - np.arange(n) - 1) % n
    um = np.conj(u[np.ix_(bad_idx, bad_idx)])
    bad = (u + um) / 2
    if not float(np.abs(bad - ra).max() / np.abs(ra).max()) > 1e-2:
        raise AssertionError("mutation survived: an off-by-one -k index still splits the spectra")


def test_extreme_weights_are_the_phasemag_swap():
    a, b = PAIRS["gradient/bars"]
    u = np.fft.fft2(fm.fpic(a, b))
    fa, fb = fm.split(u)
    one = np.ones((256, 256), F)
    zero = np.zeros((256, 256), F)
    got1 = fm.fbin(u, one)          # a constant weight is its own centred and unshifted form
    got0 = fm.fbin(u, zero)
    check("w = 1 equals f_phasemag swap_bins (A's magnitude, B's phase)", float(np.abs(got1 - swap_bins(fa, fb, 0.0, 1.0)).max()
                                                                          / np.abs(fa).max()), 1e-4)
    check("w = 0 equals the reverse swap (B's magnitude, A's phase)", float(np.abs(got0 - swap_bins(fa, fb, 1.0, 0.0)).max()
                                                                      / np.abs(fa).max()), 1e-4)


def test_identical_pictures_cross_to_themselves():
    a, _ = PAIRS["noise/rings"]
    rng = np.random.default_rng(5)
    w = fm.hermitian(rng.random((256, 256)).astype(F))
    u = np.fft.fft2(fm.fpic(a, a))
    x = np.fft.ifft2(fm.fbin(u, w))
    la = gm.mirror_pad(fm.reduce_luma(a))
    check("A = B: the result is the picture for any weight", float(np.abs(x.real - la).max()), 5e-4)


def test_real_result_needs_a_symmetric_weight():
    a, b = PAIRS["noise/rings"]
    rng = np.random.default_rng(6)
    raw = rng.random((256, 256)).astype(F)
    u = np.fft.fft2(fm.fpic(a, b))
    imag_sym = float(np.abs(np.fft.ifft2(fm.fbin(u, fm.hermitian(raw))).imag).max())
    imag_raw = float(np.abs(np.fft.ifft2(fm.fbin(u, raw)).imag).max())
    note("imaginary part of the result: symmetrized weight, raw weight", (round(imag_sym, 6), round(imag_raw, 4)))
    check("a symmetrized weight gives a real result", imag_sym, 1e-3)
    if not imag_raw > 50 * max(imag_sym, 1e-6):
        raise AssertionError(f"mutation survived: an unsymmetrized weight is also real ({imag_raw:.2e} against {imag_sym:.2e})")


def test_weight_stage():
    s = np.zeros((256, 256, 4), F)
    w0 = fm.fwt(s)
    check("equal dominance gives the constant weight 0.5", float(np.abs(w0 - 0.5).max()), 1e-6)
    st = fm.run_state(60)
    w = fm.fwt(st)
    check("the weight is within 0..1", float(max(-w.min(), w.max() - 1, 0)), 1e-6)
    n = 256
    idx = (n - np.arange(n)) % n
    check("the weight is symmetric about DC (w(k) = w(-k))", float(np.abs(w - w[np.ix_(idx, idx)]).max()), 1e-6)
    c = np.full((256, 256), 0.3, F)
    check("the Gaussian keeps a constant", float(np.abs(fm.blur(c) - c).max()), 1e-6)
    r = np.random.default_rng(7).random((256, 256)).astype(F)
    check("the Gaussian keeps the mean (wrapped)", abs(float(fm.blur(r).mean() - r.mean())), 1e-6)
    check("the kernel sums to 1", abs(float(fm.gauss_kernel().sum()) - 1.0), 1e-6)


def test_weight_stages_split():
    """codebox_fq_wth / fq_wtv: symmetrize + blur along x, then blur along y, equals the mirror's hermitian(blur(widen))."""
    st = fm.run_state(120)
    d = fm.widen((st[..., 0] - st[..., 1]).astype(F))
    k = fm.gauss_kernel()
    n = 256
    idx = (n - np.arange(n)) % n
    sym = (F(0.5) * (d + d[np.ix_(idx, idx)])).astype(F)
    hx = sum(kv * np.roll(sym, i - fm.RADIUS, 1) for i, kv in enumerate(k)).astype(F)       # stage wth
    hy = sum(kv * np.roll(hx, i - fm.RADIUS, 0) for i, kv in enumerate(k)).astype(F)         # stage wtv
    check("wth then wtv equals the mirror's weight", float(np.abs(hy - fm.fwt(st)).max()), 1e-6)
    ksum = sum(float(np.exp(-0.5 * (x / 3.0) ** 2)) for x in range(-9, 10))
    check("the kernel sum written in the codeboxes (7.5088607)", abs(ksum - 7.5088607), 1e-6)


def dist_from_line(x, a, b):
    lo, hi = np.minimum(a, b), np.maximum(a, b)
    return np.maximum(0, np.maximum(lo - x, x - hi))


def test_mode_on_pairs():
    """The spike-style measures, on the mirror's own pairs; limits are EMPIRICAL (first run), recorded in tasks_freq.md."""
    for name, (a, b) in PAIRS.items():
        s150, s200 = fm.run_state(150), fm.run_state(200)
        for tag, st in (("150", s150), ("200", s200)):
            w = fm.fwt(st)
            lead = float((w > 0.5).mean())
            note(f"{name}, step {tag}: share of bins where A leads", round(lead, 3))
        lead = float((fm.fwt(s200) > 0.5).mean())
        check(f"{name}: A leads between 5% and 95% of bins (not stuck)", 0.0 if 0.05 < lead < 0.95 else 1.0, 0.0)
        o150, o200 = fm.frequency(a, b, s150), fm.frequency(a, b, s200)
        change = float(np.abs(o200 - o150)[..., :3].mean())
        note(f"{name}: mean change between step 150 and 200", round(change, 4))
        check(f"{name}: the picture changes with time", 0.0 if change > 0.002 else 1.0, 0.0)
        check(f"{name}: output within 0..1, alpha 1", float(max(-o200.min(), o200.max() - 1, np.abs(o200[..., 3] - 1).max())), 1e-6)
        lm = gm.luma(o200[..., :3])
        la, lb = gm.luma(a), gm.luma(b)
        d = float(dist_from_line(lm, la, lb).mean())
        note(f"{name}: mean luma distance from the A..B interval (0 for a mask)", round(d, 4))
        mix50 = (a + b) / 2
        check(f"{name}: Mix 0 is the 50/50 mix", float(np.abs(fm.frequency(a, b, s200, mix_pct=0.0)[..., :3] - np.clip(mix50, 0, 1)).max()), 1e-6)
        check(f"{name}: differs from the 50/50 mix at Mix 100", 0.0 if float(np.abs(o200[..., :3] - mix50).mean()) > 0.005 else 1.0, 0.0)


def seg_dist(x, a, b):
    """Distance of each pixel x (H, W, 3) from the RGB segment A..B."""
    ab = b - a
    t = np.clip(((x - a) * ab).sum(-1) / np.maximum((ab * ab).sum(-1), 1e-9), 0, 1)[..., None]
    return np.sqrt(((x - (a + t * ab)) ** 2).sum(-1))


def test_per_channel():
    """Per channel (Matt, 2026-12-18): the packed pipeline equals three separate single-channel runs; the two forms measured
    against the RGB segment A..B (the spike's measure, 0 for a mask). Limits EMPIRICAL, recorded in tasks_freq.md."""
    a, b = PAIRS["noise/rings"]
    st = fm.run_state(200)
    w = fm.fwt(st)
    got = fm.rgb_result(a, b, st)
    for k in range(3):
        la = gm.mirror_pad(fm.reduce_rgb(a)[..., k])
        lb = gm.mirror_pad(fm.reduce_rgb(b)[..., k])
        x = np.fft.ifft2(fm.fbin(np.fft.fft2(la.astype(np.complex64) + 1j * lb.astype(np.complex64)), w)).real
        check(f"channel {k}: packed R+iG / B inverse equals the single-channel run", float(np.abs(got[..., k] - x).max()), 5e-4)
    for name, (a, b) in PAIRS.items():
        s150, s200 = fm.run_state(150), fm.run_state(200)
        for form in ("correction", "hybrid"):
            o = fm.frequency_rgb(a, b, s200, form=form)
            o150 = fm.frequency_rgb(a, b, s150, form=form)
            d = float(seg_dist(o[..., :3], a, b).mean())
            ch = float(np.abs(o - o150)[..., :3].mean())
            ra = float(((o[..., :3] < -1e-6) | (o[..., :3] > 1 + 1e-6)).mean())
            note(f"{name}, per channel, {form}: mean RGB distance from the A..B segment, change 150 to 200",
                 (round(d, 4), round(ch, 4)))
            check(f"{name} {form}: within 0..1, alpha 1", float(max(-o.min(), o.max() - 1, np.abs(o[..., 3] - 1).max())), 1e-6)
            m0 = fm.frequency_rgb(a, b, s200, mix_pct=0.0, form=form)
            check(f"{name} {form}: Mix 0 is the 50/50 mix", float(np.abs(m0[..., :3] - np.clip((a + b) / 2, 0, 1)).max()), 1e-6)


def test_finite():
    st = fm.run_state(20)
    flat = np.full((256, 256, 3), 0.5, F)
    imp = np.zeros((256, 256, 3), F)
    imp[100, 100] = 1
    for name, (a, b) in {"flat": (flat, flat), "flat/impulse": (flat, imp), "zero": (np.zeros_like(flat),) * 2}.items():
        o = fm.frequency(a, b, st, raw=True)
        check(f"finite on {name}", 0.0 if np.isfinite(o).all() else 1.0, 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
