"""
probe_gaussian.py -- throwaway probe (2026-12-09, Matt's go): why does the Gaussian-IR case of bench_convolve.py miss the
float64 blur by 4.4e-3 on noise? Runs the chain stage by stage on the bench and compares each GPU stage to (a) the float32
mirror stage and (b) float64 numpy, printing max errors absolute and relative to the stage's peak. Not a test.
Run:  tests/bench.sh -q tests/modules/convolve/probe_gaussian.py
"""
GROUP = "record"
ORDER = 199
import importlib.util
import paths as _paths  # noqa: F401
import numpy as np
import benchclient as bc
from harness import check, note, run
import convolve_mirror as m

_s = importlib.util.spec_from_file_location("bcv", _paths.REPO / "tests" / "modules" / "convolve" / "bench_convolve.py")
B = importlib.util.module_from_spec(_s); _s.loader.exec_module(B)
F32 = np.float32


def rel(name, got, ref):
    a = np.abs(np.asarray(got, np.complex128) - np.asarray(ref, np.complex128)).max()
    pk = np.abs(ref).max()
    note(f"{name}: max abs {a:.3e}, peak {pk:.3e}, relative {a / max(pk, 1e-30):.3e}", "")


def test_probe():
    n = 256
    src = np.ascontiguousarray(B.noise_src(3)[::2, ::2])
    sigma = 3.0
    y, x = np.mgrid[0:n, 0:n].astype(np.float64)
    k = np.exp(-((y - n // 2) ** 2 + (x - n // 2) ** 2) / (2 * sigma ** 2)); k /= k.sum()
    ir = B.rgba(np.stack([k, k, k], -1).astype(F32) / F32(k.max()))
    pm = {"edge_mode": 0.0}
    a0 = B.stage("min_src", [B.BANG, src], pm, (n, n))
    rel("smin R,G,B vs source", a0[..., :3], src[..., :3])
    a1 = B.stage("dft_fx", [a0], {}, (n, n)); a2 = B.stage("dft_fy", [a1], {}, (n, n))
    u = (src[..., 0] + 1j * src[..., 1]).astype(np.complex128)
    U = np.fft.fft2(u)
    rel("source spectrum u (R,G) vs float64 fft2", a2[..., 0] + 1j * a2[..., 1], U)
    rel("source spectrum v (B) vs float64 fft2", a2[..., 2] + 1j * a2[..., 3], np.fft.fft2(src[..., 2].astype(np.float64)))
    b0 = B.stage("min_ir", [B.BANG, ir], pm, (n, n))
    h = (ir[..., 0] * F32(0.299) + ir[..., 1] * F32(0.587) + ir[..., 2] * F32(0.114)).astype(np.float64)
    rel("imin vs IR luma", b0[..., 0], h)
    b1 = B.stage("dft_fx", [b0], {}, (n, n)); b2 = B.stage("dft_fy", [b1], {}, (n, n))
    H = np.fft.fft2(h)
    rel("IR spectrum vs float64 fft2", b2[..., 0] + 1j * b2[..., 1], H)
    note(f"IR DC bin GPU {b2[0, 0, 0]:.9g} vs float64 sum {h.sum():.9g}", "")
    c0 = B.stage("mul", [a2, b2], dict(B.PINNED["mul"]), (n, n))
    sg = 1 - 2 * ((np.arange(n)[:, None] + np.arange(n)[None, :]) % 2)
    Hs = H * sg / h.sum()
    rel("mul u vs float64", c0[..., 0] + 1j * c0[..., 1], U * Hs)
    c1 = B.stage("dft_iy", [c0], {}, (n, n)); c2 = B.stage("dft_ix", [c1], {}, (n, n))
    want = np.fft.ifft2(U * Hs)
    rel("inverse u (R,G) vs float64", c2[..., 0] + 1j * c2[..., 1], want)
    # the same inverse pair fed the float64 product, to separate multiply error from inverse error
    cin = np.zeros((n, n, 4), F32)
    P = U * Hs
    cin[..., 0], cin[..., 1] = P.real, P.imag
    d1 = B.stage("dft_iy", [cin], {}, (n, n)); d2 = B.stage("dft_ix", [d1], {}, (n, n))
    rel("inverse of the exact product vs float64", d2[..., 0] + 1j * d2[..., 1], want)
    # sparse versus broadband input through the forward pair alone
    for label, img in (("noise", src), ("smooth gradient", np.dstack([np.tile(np.linspace(0, 1, n, dtype=F32), (n, 1))] * 3 + [np.ones((n, n), F32)]))):
        s1 = B.stage("dft_fx", [img], {}, (n, n)); s2 = B.stage("dft_fy", [s1], {}, (n, n))
        rel(f"forward pair on {label} vs float64", s2[..., 0] + 1j * s2[..., 1], np.fft.fft2(img[..., 0].astype(np.float64) + 1j * img[..., 1].astype(np.float64)))


if __name__ == "__main__":
    bc.require_bench()
    import sys
    sys.exit(run(globals()))
