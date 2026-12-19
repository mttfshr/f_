"""
gradmix_mirror.py -- NumPy mirror of the future f_gradmix module (.specify/stable/f_gradmix/spec.md, plan.md; tasks.md T002).
No codebox exists yet: every function is the arithmetic of one future stage, float32.

What it computes (spec FR-003, plan "The math the mirror checks"). With the plain mix M = B + (A - B) w, the picture
rebuilt from the mixed gradient w grad A + (1 - w) grad B equals M plus a correction c that solves
    laplacian(c) = - div( D grad w ),   D(i + 1) = (A - B) read one cell ahead,
with forward differences for grad and backward differences for div (the factor one cell ahead is the discrete product rule:
grad(w A)(i) = w(i) grad A(i) + A(i + 1) grad w(i)). Per Fourier bin the solve is a divide by the discrete Laplacian's
symbol (2 cos(2 pi kx / n) - 2) + (2 cos(2 pi ky / n) - 2), the (0, 0) bin zeroed, so the correction has mean 0 and the output
keeps the plain mix's mean (FR-003). Exact at full size (`ideas/rivalry_gradmix_check.py`, 0.0000); the module solves on a
fixed grid (spec D2, Q2: 256 x 256, soft) and adds the bilinear-magnified correction to the plain mix at full resolution.

Conventions chosen where the spec is silent:
  - the grid is reduced from the render size by a box average (the render size must be a multiple of the grid, as the
    phasemag minify's 8 x 8 taps assume); a render size equal to the grid is passed through;
  - Wrap solves on the n x n grid as it is (periodic); Mirror mirrors the grid to 2n x 2n first, solves there and keeps the
    top-left quadrant, and the magnify clamps at the frame edge instead of wrapping;
  - Color "channel" solves each of R, G, B; "luma" solves the Rec.709 luminance difference once and adds the result to all three
    channels (the luma weights sum to 1, so the output luminance moves by the correction and the chroma stays the plain mix's);
  - no weight map is a constant 0.5; Mix is linear in the correction, so Mix 0 is the plain mix and Mix 100 the full result;
  - the output is clamped to 0..1 (spec Q4) and alpha is 1.
"""
import numpy as np

F32 = np.float32
GRID = 256
COLORS = ("channel", "luma")
EDGES = ("wrap", "mirror")


def luma(t):
    """Rec.709 luma of an (H, W, >=3) texture; alpha ignored."""
    t = np.asarray(t, F32)
    return (F32(0.2126) * t[..., 0] + F32(0.7152) * t[..., 1] + F32(0.0722) * t[..., 2]).astype(F32)


def minify(p, n=GRID):
    """Box average to n x n (the render size must be a multiple of n); a size equal to n passes through."""
    p = np.asarray(p, F32)
    h, w = p.shape[:2]
    if (h, w) == (n, n):
        return p.copy()
    if h % n or w % n:
        raise ValueError(f"render size {h} x {w} is not a multiple of the grid {n}")
    sy, sx = h // n, w // n
    return p.reshape(n, sy, n, sx, *p.shape[2:]).mean((1, 3)).astype(F32)


def mirror_pad(p):
    """The picture mirrored to twice the size in both axes (periodic and continuous across the original frame edge)."""
    top = np.concatenate([p, p[:, ::-1]], 1)
    return np.concatenate([top, top[::-1]], 0)


def magnify(c, h, w, wrap=True):
    """Bilinear magnify of an (n, n[, k]) field to (h, w[, k]), texel-centre sampling; wrapped or clamped at the edges."""
    n = c.shape[0]
    gy = (np.arange(h) + 0.5) / h * n - 0.5
    gx = (np.arange(w) + 0.5) / w * n - 0.5
    y0, x0 = np.floor(gy).astype(int), np.floor(gx).astype(int)
    fy, fx = (gy - y0).astype(F32), (gx - x0).astype(F32)

    def idx(i):
        return i % n if wrap else np.clip(i, 0, n - 1)
    fyb = fy.reshape((-1,) + (1,) * (c.ndim - 1))
    fxb = fx.reshape((1, -1) + (1,) * (c.ndim - 2))
    rows = c[idx(y0)] * (1 - fyb) + c[idx(y0 + 1)] * fyb
    return (rows[:, idx(x0)] * (1 - fxb) + rows[:, idx(x0 + 1)] * fxb).astype(F32)


def grad_fwd(p):
    """Forward differences, periodic (the module's pixel reads wrap)."""
    return np.roll(p, -1, 1) - p, np.roll(p, -1, 0) - p


def div_bwd(gx, gy):
    return gx - np.roll(gx, 1, 1) + gy - np.roll(gy, 1, 0)


def laplacian(p):
    """The 5-point discrete Laplacian, periodic: div_bwd of grad_fwd."""
    return div_bwd(*grad_fwd(p))


def poisson(rhs):
    """Periodic solve of laplacian(c) = rhs for c with mean 0, per Fourier bin (rhs: (n, n) or (n, n, k))."""
    n = rhs.shape[0]
    ky, kx = np.fft.fftfreq(n)[:, None], np.fft.fftfreq(n)[None, :]
    lam = ((2 * np.cos(2 * np.pi * kx) - 2) + (2 * np.cos(2 * np.pi * ky) - 2)).astype(F32)
    lam[0, 0] = 1.0
    if rhs.ndim == 3:
        lam = lam[..., None]
    f = np.fft.fft2(rhs, axes=(0, 1)) / lam
    f[0, 0] = 0
    return np.fft.ifft2(f, axes=(0, 1)).real.astype(F32)


def rhs_of(a, b, w, shifted=True):
    """The right-hand side - div(D grad w) on a grid: a, b (n, n, k), w (n, n). `shifted` is the exact discrete form."""
    wx, wy = grad_fwd(w)
    dab = a - b
    if shifted:
        dx, dy = np.roll(dab, -1, 1) * wx[..., None], np.roll(dab, -1, 0) * wy[..., None]
    else:
        dx, dy = dab * wx[..., None], dab * wy[..., None]       # the continuous product rule: only for the mutation test
    return (-div_bwd(dx, dy)).astype(F32)


def correction(a, b, w, color="channel", edge="wrap", shifted=True):
    """The smooth correction c on the grid: (n, n, 3). a, b: (n, n, 3), w: (n, n)."""
    if edge == "mirror":
        n = w.shape[0]
        a, b, w = mirror_pad(a), mirror_pad(b), mirror_pad(w)
    if color == "luma":
        la, lb = luma(a)[..., None], luma(b)[..., None]
        c = np.repeat(poisson(rhs_of(la, lb, w, shifted)), 3, -1)
    else:
        c = poisson(rhs_of(a, b, w, shifted))
    if edge == "mirror":
        c = c[:n, :n]
    return c.astype(F32)


def gradmix(A, B, w=None, mix_pct=100.0, color="channel", edge="wrap", n=GRID, raw=False, shifted=True, wgrid=None):
    """The solve: A, B (H, W, 3 or 4), w (H, W) in 0..1 or None (a constant 0.5). Returns (H, W, 4) float32, alpha 1.
    wgrid (n, n): the weight on the solve grid when it is not the box average of w. In f_rivalry's Seamless mode it is rivalry's
    own weight evaluated at the grid texel centers (codebox_gm_w.gen), while w is the view's full-size weight (D4, T006)."""
    if color not in COLORS or edge not in EDGES:
        raise ValueError((color, edge))
    A = np.asarray(A, F32)[..., :3]
    B = np.asarray(B, F32)[..., :3]
    h, wd = A.shape[:2]
    w = np.full((h, wd), 0.5, F32) if w is None else np.asarray(w, F32)
    mixed = (B + (A - B) * w[..., None]).astype(F32)
    c = correction(minify(A, n), minify(B, n), minify(w, n) if wgrid is None else np.asarray(wgrid, F32), color, edge, shifted)
    c_full = magnify(c, h, wd, wrap=(edge == "wrap"))
    out = mixed + F32(mix_pct / 100.0) * c_full
    if not raw:
        out = np.clip(out, 0, 1)
    return np.concatenate([out, np.ones((h, wd, 1), F32)], -1).astype(F32)


# ---- stage-wise arithmetic of the shipped codeboxes (src/f_gradmix/codebox_*.gen), Wrap only; T003 -------------------------
def stage_mind(a, b, n=GRID):
    """codebox_mind: the grid difference vec(dR, dG, dB, dL), (n, n, 4)."""
    d = minify(np.asarray(a, F32)[..., :3], n) - minify(np.asarray(b, F32)[..., :3], n)
    return np.concatenate([d, luma(d)[..., None]], -1).astype(F32)


def stage_minw(w, n=GRID):
    return minify(np.asarray(w, F32), n)


def stage_rhs(dgrid, wgrid):
    """codebox_rhs: - div(D grad w) with D read one cell ahead, per channel and luma, periodic: (n, n, 4)."""
    wx_p = np.roll(wgrid, -1, 1) - wgrid           # w(i + 1) - w(i)
    wx_m = wgrid - np.roll(wgrid, 1, 1)            # w(i) - w(i - 1)
    wy_p = np.roll(wgrid, -1, 0) - wgrid
    wy_m = wgrid - np.roll(wgrid, 1, 0)
    wxp, wxm, wyp, wym = (v[..., None] for v in (wx_p, wx_m, wy_p, wy_m))
    d = dgrid
    return (0 - ((np.roll(d, -1, 1) * wxp - d * wxm) + (np.roll(d, -1, 0) * wyp - d * wym))).astype(F32)


def stage_solve_chain(rhs):
    """fx, fy, solve, iy, ix on the packing u = R + iG, v = B + iL; returns (n, n, 4) real [cR, cG, cB, cL]."""
    u = np.fft.fft2(rhs[..., 0].astype(np.complex64) + 1j * rhs[..., 1])
    v = np.fft.fft2(rhs[..., 2].astype(np.complex64) + 1j * rhs[..., 3])
    n = rhs.shape[0]
    k = np.arange(n)
    lam = ((2 * np.cos(2 * np.pi * k[None, :] / n) - 2) + (2 * np.cos(2 * np.pi * k[:, None] / n) - 2)).astype(F32)
    ilam = np.where(lam == 0, 0, 1 / np.where(lam == 0, 1, lam)).astype(F32)
    cu, cv = np.fft.ifft2(u * ilam), np.fft.ifft2(v * ilam)
    return np.stack([cu.real, cu.imag, cv.real, cv.imag], -1).astype(F32)


def stage_out(A, B, w, cgrid, color="channel", mix_pct=100.0, src_w=True):
    """codebox_out at render size: plain mix + wrapped bilinear correction, Color, Mix, clamp, alpha 1."""
    A = np.asarray(A, F32)[..., :3]
    B = np.asarray(B, F32)[..., :3]
    h, wd = A.shape[:2]
    wmap = np.asarray(w, F32) if src_w else np.full((h, wd), 0.5, F32)
    c = magnify(cgrid, h, wd, wrap=True)
    c = np.repeat(c[..., 3:4], 3, -1) if color == "luma" else c[..., :3]
    out = np.clip(B + (A - B) * wmap[..., None] + F32(mix_pct / 100.0) * c, 0, 1)
    return np.concatenate([out, np.ones((h, wd, 1), F32)], -1).astype(F32)


def stage_seam(view_picture, cgrid, color="channel", mix_pct=100.0, seamless=True, bypass=False):
    """codebox_gm_seam in f_rivalry: the view's picture (H, W, 3 or 4) plus the wrapped bilinear correction, clamp, alpha 1.
    Bypass blacks the picture (rgb 0, alpha 1), as the view's bypass did. Returns (H, W, 4) float32."""
    pic = np.asarray(view_picture, F32)[..., :3]
    h, wd = pic.shape[:2]
    c = magnify(cgrid, h, wd, wrap=True)
    c = np.repeat(c[..., 3:4], 3, -1) if color == "luma" else c[..., :3]
    out = np.clip(pic + (F32(mix_pct / 100.0) if seamless else F32(0.0)) * c, 0, 1)
    if bypass:
        out = np.zeros_like(out)
    return np.concatenate([out, np.ones((h, wd, 1), F32)], -1).astype(F32)
