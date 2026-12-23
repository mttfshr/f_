"""rain_step.js against step() in ideas/rain_glass_spike.py: same landings, 600 steps. Limits first: count within 2% at every 60th step, water within 2%, largest single difference reported up to step 60 at most 1e-6.
Run from the repo root: PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 .specify/max_probes/check_rain.py"""
import json, os, subprocess, sys, tempfile
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "../../ideas"))
import rain_glass_spike as R
rng = np.random.default_rng(4); N = 600; D = np.zeros((6000, 12)); wet = np.zeros((R.GH, R.GW)); grip = np.ones_like(wet); acc = np.zeros(3); m = 0; L = []; out = []
for i in range(N):
    n = 10; u = rng.random((n, 4)); land = np.column_stack([u[:, 0] * R.WX, u[:, 1], .004 * (1 + 2.2 * u[:, 2] ** 5), u[:, 3]]); L.append(land.ravel().tolist())
    m, _ = R.step(D, m, land, .003, 1.2e-6, 0., 1., wet, grip, True, acc)
    if i in (0, 9, 59) or i % 60 == 59: out.append((i, m, D[:m].copy()))
f = tempfile.mktemp(suffix=".json"); json.dump(dict(land=L, glass=R.GLASS.ravel().tolist(), at=[o[0] for o in out]), open(f, "w"))
js = """const fs=require('fs'),J=JSON.parse(fs.readFileSync(process.argv[1])),{makeRain}=require(process.argv[2]);const r=makeRain(6000,Float64Array.from(J.glass),96,54);let m=0;const o=[];J.land.forEach((l,i)=>{m=r.step(m,l,l.length/4,.003,1.2e-6,0,1);if(J.at.includes(i))o.push(Array.from(r.D.subarray(0,m*12)))});console.log(JSON.stringify(o))"""
got = json.loads(subprocess.run(["node", "-e", js, f, os.path.join(HERE, "rain_step.js")], capture_output=True, text=True, check=True).stdout); os.remove(f); ok = True
for (i, n, d), g in zip(out, got):
    g = np.array(g).reshape(-1, 12); w = d[:, 4:6].sum(), g[:, 4:6].sum(); diff = np.abs(g - d).max() if len(g) == n else np.nan
    good = abs(len(g) - n) <= .02 * n and abs(w[0] - w[1]) <= .02 * w[0] and (i > 59 or diff <= 1e-6); ok &= bool(good)
    print(f"step {i+1}: drops {n} / {len(g)}, running {int(d[:,9].sum())}, water off {100*abs(w[0]-w[1])/w[0]:.4f}%, largest difference {diff:.2e} {'ok' if good else 'MISS'}")
print("ALL OK" if ok else "MISS")
