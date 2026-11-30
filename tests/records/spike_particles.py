#!/usr/bin/env python3
"""NumPy tier of the f_particles spike (ideas/f_particles_spike.md): particles pushed down a Chladni field.

    uv run --no-project --with numpy python3 tests/records/spike_particles.py

Offline, CPU, NumPy, no Max, no API calls. Written 2026-11-29 (Claude). Summaries to scratch/experiments/particles_spike/
(gitignored). Reuses the f_chladni mirror (tests/modules/chladni/chladni_mirror.py: chladni(), modal_A()).

Field: the mirror's mode-A total T at 256 x 256, notes 40 / 60 / 80 (dish radius 1, no reflection). Sand seeks the nodes
(T = 0), i.e. descends |T|. Reference nodal set = texels whose T changes sign against the right or lower neighbor (the
zero crossing); distance to it by a chunked brute-force min. Particles live in the annulus 0.06 < r < 0.38 of the unit
square (the rim mask and the center singularity of f_chladni's amplitude are left out; both are artificial nodes).

Questions (spike note, "What to find out"):
  Q1  Is the sign of T needed? Velocity variants: TRUE (descend |T|), SIGNED_OUT (uses out2's direction and the TRUE sign,
      which no outlet carries), SIGNLESS (out2 direction times out3 magnitude, no sign: what the outlets alone give),
      OUT3GRAD (a gradient taken from out3 = |T| * gain, clamped, by the particle layer itself).
  Q2  Convergence: share of particles within 1.5 texels of the nodal set against frames, against the uniform start.
  Q3  Texture baseline: the same velocity field carrying a DENSITY by semi-Lagrangian bilinear advection (what a
      f_vf_advect-style loop does, without decay), same measure (mass-weighted).
  Q4  Count: N = 65536, 262144, 1048576; particles per nodal-band texel and the Poisson noise 1 / sqrt(count).
  Q5  Clumping and respawn: max count in one texel; respawn rates 0, 1 and 5 percent per frame.
  Q6  Second field: a steady cellular flow (sin sin, divergence free): a stripe pattern carried by particles (exact) against
      the same stripes carried as a texture (smears): stripe contrast against frames.
  Q7  Determinism: a float32 sin hash against float64 for 262144 indices.
  Q8  Which path: not answerable offline (needs Max timings).
"""
import json, os, sys, time
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
for base in ("tests/lib", "tests/modules/chladni"):
    sys.path.insert(0, os.path.join(ROOT, base))
import chladni_mirror as cm  # noqa: E402

F32 = np.float32
H = W = 256
NOTES = (40.0, 60.0, 80.0)
STEP = 0.4                      # texels per frame
FRAMES = (0, 25, 50, 100, 200, 400)
NEAR = 1.5                      # texels: "on the line"
NPART = 262144
RNG_SEED = 12345


def field(note):
    nx, ny, _, _ = cm.g.grid(H, W)
    z_pos = np.minimum(cm.Z0 + (F32(note) / F32(127.0)) * (cm.Z7 - cm.Z0), cm.Z7).astype(F32)
    T = cm.modal_A(nx, ny, z_pos, 1.0, 0.0, F32(0.0)).astype(np.float64)
    return T


def central_grad(A):
    gx = (np.roll(A, -1, 1) - np.roll(A, 1, 1)) / 2.0
    gy = (np.roll(A, -1, 0) - np.roll(A, 1, 0)) / 2.0
    return gx, gy


def annulus():
    y, x = np.mgrid[0:H, 0:W]
    r = np.hypot((x + 0.5) / W - 0.5, (y + 0.5) / H - 0.5)
    return (r > 0.06) & (r < 0.38)


def nodal_distance(T):
    """Texels from each texel to the nearest sign change of T (right or lower neighbor)."""
    s = np.sign(T)
    cross = (s != np.roll(s, -1, 1)) | (s != np.roll(s, -1, 0))
    ys, xs = np.nonzero(cross)
    pts = np.stack([ys, xs], 1).astype(np.float64)
    gy, gx = np.mgrid[0:H, 0:W]
    q = np.stack([gy.ravel(), gx.ravel()], 1).astype(np.float64)
    d = np.empty(len(q))
    for i in range(0, len(q), 2048):
        c = q[i:i + 2048]
        dd = ((c[:, None, :] - pts[None, :, :]) ** 2).sum(-1)
        d[i:i + 2048] = np.sqrt(dd.min(1))
    return d.reshape(H, W), cross


def bilerp(A, px, py):
    """Bilinear sample of A (H, W) at texel coordinates px (x), py (y), clamped at the border."""
    x0 = np.clip(np.floor(px).astype(int), 0, W - 2)
    y0 = np.clip(np.floor(py).astype(int), 0, H - 2)
    fx = np.clip(px - x0, 0, 1)
    fy = np.clip(py - y0, 0, 1)
    return ((A[y0, x0] * (1 - fx) + A[y0, x0 + 1] * fx) * (1 - fy)
            + (A[y0 + 1, x0] * (1 - fx) + A[y0 + 1, x0 + 1] * fx) * fy)


def velocity_fields(T):
    """Per-variant velocity fields in texels per frame (vx, vy), shape (H, W)."""
    A = np.abs(T)
    gx, gy = central_grad(A)                        # gradient of |T|
    mag = np.maximum(np.hypot(gx, gy), 1e-9)
    tx, ty = central_grad(T)                        # gradient of T (f_chladni out2 before normalizing)
    tmag = np.maximum(np.hypot(tx, ty), 1e-9)
    out2x, out2y = tx / tmag, ty / tmag             # out2: unit gradient of T
    out3 = np.clip(A * 1.0, 0.0, 1.0)               # out3 at gain 1
    sgn = np.sign(T)
    v = {}
    v["TRUE"] = (-STEP * gx / mag, -STEP * gy / mag)
    v["SIGNED_OUT"] = (-STEP * sgn * out2x, -STEP * sgn * out2y)
    v["SIGNLESS"] = (-STEP * out2x, -STEP * out2y)
    g3x, g3y = central_grad(out3)
    m3 = np.maximum(np.hypot(g3x, g3y), 1e-9)
    v["OUT3GRAD"] = (-STEP * g3x / m3, -STEP * g3y / m3)
    return v


def seed(n, rng, mask):
    ys, xs = np.nonzero(mask)
    k = rng.integers(0, len(ys), n)
    return xs[k] + rng.random(n), ys[k] + rng.random(n)      # texel coordinates


def share_near(px, py, dmap):
    d = bilerp(dmap, px, py)
    return float((d <= NEAR).mean()), float(np.median(d))


def run_particles(T, vel, n, frames, mask, dmap, respawn=0.0, rng_seed=RNG_SEED):
    rng = np.random.default_rng(rng_seed)
    px, py = seed(n, rng, mask)
    vx, vy = vel
    out = {}
    for f in range(0, max(frames) + 1):
        if f in frames:
            out[f] = share_near(px, py, dmap)
        ux, uy = bilerp(vx, px, py), bilerp(vy, px, py)
        px, py = px + ux, py + uy
        if respawn > 0:
            k = rng.random(n) < respawn
            if k.any():
                nx, ny = seed(int(k.sum()), rng, mask)
                px[k], py[k] = nx, ny
    return out, px, py


def run_texture(T, vel, frames, mask, dmap):
    """Semi-Lagrangian density advection of a uniform density inside the annulus (f_vf_advect-style, no decay)."""
    rho = mask.astype(np.float64)
    vx, vy = vel
    gy, gx = np.mgrid[0:H, 0:W].astype(np.float64)
    out = {}
    for f in range(0, max(frames) + 1):
        if f in frames:
            m = rho.sum()
            out[f] = (float((rho * (dmap <= NEAR)).sum() / m), float(m))
        rho = bilerp(rho, gx - vx, gy - vy)
    return out


def texel_counts(px, py):
    ix = np.clip(px.astype(int), 0, W - 1)
    iy = np.clip(py.astype(int), 0, H - 1)
    return np.bincount(iy * W + ix, minlength=H * W).reshape(H, W)


def hash32(idx, seed_f=12.9898):
    x = np.sin(idx.astype(np.float32) * np.float32(seed_f)) * np.float32(43758.5453)
    return (x - np.floor(x)).astype(np.float32)


def hash64(idx, seed_f=12.9898):
    x = np.sin(idx.astype(np.float64) * seed_f) * 43758.5453
    return x - np.floor(x)


def second_field(n_part=262144, frames=(0, 25, 100, 200)):
    """Cellular flow u = (sin(2 pi y) cos... ) incompressible; stripes carried as particles against as a texture."""
    gy, gx = np.mgrid[0:H, 0:W].astype(np.float64)
    X, Y = (gx + 0.5) / W, (gy + 0.5) / H
    amp = 1.2                                    # texels per frame peak
    vx = amp * np.sin(2 * np.pi * X) * np.cos(2 * np.pi * Y)
    vy = -amp * np.cos(2 * np.pi * X) * np.sin(2 * np.pi * Y)
    rng = np.random.default_rng(7)
    px, py = rng.random(n_part) * W, rng.random(n_part) * H
    label = (np.floor(py / 16).astype(int) % 2).astype(float)      # stripes of 16 texels, fixed to the particle
    rho = ((np.floor(gy / 16) % 2)).astype(np.float64)             # the same stripes as a texture
    out = {}
    for f in range(0, max(frames) + 1):
        if f in frames:
            # contrast: mean label of particles in a texel, binned, then max-min of 8-texel blocks' smoothed signal
            cnt = texel_counts(px, py).astype(float)
            sm = texel_counts_weighted(px, py, label)
            part_img = np.where(cnt > 0, sm / np.maximum(cnt, 1), 0.5)
            out[f] = (float(part_img.std()), float(rho.std()))
        ux, uy = bilerp(vx, px, py), bilerp(vy, px, py)
        px = (px + ux) % W
        py = (py + uy) % H
        rho = bilerp(np.pad(rho, 2, mode="wrap"), gx - vx + 2, gy - vy + 2)
    return out


def texel_counts_weighted(px, py, wgt):
    ix = np.clip(px.astype(int), 0, W - 1)
    iy = np.clip(py.astype(int), 0, H - 1)
    return np.bincount(iy * W + ix, weights=wgt, minlength=H * W).reshape(H, W)


def main():
    t0 = time.time()
    res = {"notes": {}}
    mask = annulus()
    base_share = {}
    for note in NOTES:
        T = field(note)
        dmap, cross = nodal_distance(T)
        area_near = float(((dmap <= NEAR) & mask).sum() / mask.sum())
        vels = velocity_fields(T)
        rec = {"area_share_near_line": area_near, "nodal_texels": int(cross.sum()), "variants": {}, "texture": {}}
        for name, vel in vels.items():
            out, _, _ = run_particles(T, vel, NPART, set(FRAMES), mask, dmap)
            rec["variants"][name] = {str(f): out[f] for f in FRAMES}
            print(f"note {note:.0f} {name:10s} share near line by frame: "
                  + ", ".join(f"{f}:{out[f][0]:.3f}" for f in FRAMES) + f"  (area share {area_near:.3f})", flush=True)
        for name in ("TRUE", "OUT3GRAD"):
            out = run_texture(T, vels[name], set(FRAMES), mask, dmap)
            rec["texture"][name] = {str(f): out[f] for f in FRAMES}
            print(f"note {note:.0f} texture {name:8s} share near line by frame: "
                  + ", ".join(f"{f}:{out[f][0]:.3f}" for f in FRAMES) + f"; mass at 400: {out[400][1]:.0f} of {mask.sum()}", flush=True)
        res["notes"][str(note)] = rec

    # Q4, Q5 on note 60 with the TRUE velocity
    T = field(60.0)
    dmap, cross = nodal_distance(T)
    vel = velocity_fields(T)["TRUE"]
    q4 = {}
    band = int(((dmap <= NEAR) & mask).sum())
    for n in (65536, 262144, 1048576):
        out, px, py = run_particles(T, vel, n, {100, 400}, mask, dmap)
        cnt = texel_counts(px, py)
        inband = cnt[(dmap <= NEAR) & mask]
        q4[str(n)] = {"share_near_400": out[400][0], "per_band_texel_mean": float(inband.mean()),
                      "poisson_noise": float(1 / np.sqrt(max(inband.mean(), 1e-9))), "max_in_texel": int(cnt.max()),
                      "texels_with_ge_10": int((cnt >= 10).sum())}
        print(f"N={n}: share near line {out[400][0]:.3f}, per band texel {inband.mean():.1f}, Poisson noise {1/np.sqrt(max(inband.mean(),1e-9)):.3f}, max in a texel {cnt.max()}", flush=True)
    res["q4"] = q4
    res["band_texels"] = band
    q5 = {}
    for rs in (0.0, 0.01, 0.05):
        out, px, py = run_particles(T, vel, NPART, {100, 400}, mask, dmap, respawn=rs)
        cnt = texel_counts(px, py)
        q5[str(rs)] = {"share_near_400": out[400][0], "max_in_texel": int(cnt.max()), "texels_ge_10": int((cnt >= 10).sum())}
        print(f"respawn {rs}: share near line at 400 {out[400][0]:.3f}, max in a texel {cnt.max()}, texels >= 10: {(cnt >= 10).sum()}", flush=True)
    res["q5"] = q5

    q6 = second_field()
    res["q6"] = {str(k): v for k, v in q6.items()}
    for f, (pc, tc) in q6.items():
        print(f"cellular flow frame {f}: stripe contrast (std) particles {pc:.3f}, texture {tc:.3f}", flush=True)

    idx = np.arange(NPART)
    d = np.abs(hash32(idx).astype(np.float64) - hash64(idx))
    d = np.minimum(d, 1 - d)
    res["q7"] = {"max_abs_diff": float(d.max()), "share_gt_1e-3": float((d > 1e-3).mean()), "share_gt_1e-2": float((d > 1e-2).mean())}
    print(f"hash float32 vs float64 over {NPART}: max diff {d.max():.3f}, share > 1e-3 {(d > 1e-3).mean():.3f}, share > 1e-2 {(d > 1e-2).mean():.3f}", flush=True)

    os.makedirs(os.path.join(ROOT, "scratch", "experiments", "particles_spike"), exist_ok=True)
    with open(os.path.join(ROOT, "scratch", "experiments", "particles_spike", "summary.json"), "w") as f:
        json.dump(res, f, indent=1)
    print(f"total {time.time() - t0:.0f} s")


if __name__ == "__main__":
    sys.exit(main())
