"""Spike: f_vf_fluid cell -> f_particles cell, native Python (ideas/notebook_chains.md). Contact sheets go to scratch/.
Run: uv run --no-project --with numpy --with pillow python3 ideas/notebook_chains_spike.py"""
import json, sys, time, statistics
from pathlib import Path
sys.dont_write_bytecode = True
R = Path(__file__).resolve().parents[1]; OUT = R / 'scratch' / 'notebook_chains'; OUT.mkdir(parents=True, exist_ok=True)
for p in ('build/notebook/runtime', 'build/notebook/cells', 'tests/lib', 'tests/modules/fluid', 'tests/modules/particles'):
    sys.path.insert(0, str(R / p))
import numpy as np
from PIL import Image, ImageDraw
import cellrun, fluid, particles, fluid_mirror as fm

load = lambda i: json.loads((R / f'build/notebook/cells/{i}.json').read_text())

def fluid_out(r):  # the outlet the adapter does not expose
    return fm.enc(None, r.state["s"], float(r.ctx.params["gain"]), 0.0, 1.0, size=(r.ctx.n, r.ctx.n))

def make(nf, np_):
    a, b = load('fluid'), load('particles'); a['size'], b['size'] = nf, np_
    return cellrun.Runner(a), cellrun.Runner(b)

# 1. naive: unmodified particles adapter, upstream field of another size as ctx.src
a, b = make(256, 128); a.frame_array()
b.ctx.src = fluid_out(a)
try:
    s = particles.step(b.state, b.ctx); particles.render(s, b.ctx); print('naive mismatch: ran (wrong sizes accepted)')
except Exception as e:
    print('naive mismatch:', type(e).__name__, e)

def run(nf, np_, frames=180, keep=(1, 30, 90, 180)):
    a, b = make(nf, np_); T = [[], [], []]; shots = []
    for t in range(1, frames + 1):
        t0 = time.perf_counter(); a._load_inputs(); a.state = fluid.step(a.state, a.ctx); a.ctx.t += 1
        t1 = time.perf_counter(); field = fluid_out(a)
        t2 = time.perf_counter()
        # particles adapter step, with the field size decoupled from the particle count
        m, c, p = particles.m, b.ctx, b.ctx.params
        s = b.state["state"]
        for _ in range(int(p["steps"])):
            s = m.step(s, field, b.state["seed"], fw=nf, fh=nf, nstate=np_,
                       push_mode={"field": 0, "descend": 1, "ascend": 2}[p["push"]], speed_pct=p["speed"],
                       respawn_pct=p["respawn"], rphase=(c.t % 997) * 0.0113, inertia=p["inertia"], ease=p["ease"])
        b.state = dict(b.state, state=s)
        c.src = field[::nf // np_, ::nf // np_]  # background only, point-sampled
        img = particles.render(b.state, c); c.t += 1
        t3 = time.perf_counter()
        T[0].append(t1 - t0); T[1].append(t2 - t1); T[2].append(t3 - t2)
        if t in keep:
            shots.append((t, a.ctx.viz.vec_to_rgb(field, float(a.ctx.params["dgain"])), img))
    med = [1000 * statistics.median(x) for x in T]
    v = b.state["state"][..., 2:4]
    occ = len({(int(x * np_), int(y * np_)) for x, y in b.state["state"][..., :2].reshape(-1, 2)}) / np_ ** 2
    print(f'field {nf} particles {np_}^2: fluid {med[0]:.1f} ms, encode {med[1]:.1f}, particles+draw {med[2]:.1f}, total {sum(med):.1f} ms; '
          f'mean speed {np.hypot(v[...,0], v[...,1]).mean():.3f} texels/frame; cells occupied {occ:.2f}; finite {np.isfinite(b.state["state"]).all()}')
    return shots

for nf, np_ in ((256, 128), (128, 128), (256, 256)):
    shots = run(nf, np_)
    sheet = Image.new('RGB', (256 * len(shots), 532), 'black'); d = ImageDraw.Draw(sheet)
    for i, (t, f, im) in enumerate(shots):
        sheet.paste(Image.fromarray(f).resize((256, 256), 0), (256 * i, 0))
        sheet.paste(Image.fromarray(im).resize((256, 256), 0), (256 * i, 276))
        d.text((256 * i + 4, 260), f'frame {t}: field above, particles below', fill='white')
    sheet.save(OUT / f'chain_{nf}_{np_}.png')
