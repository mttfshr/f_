// pyodide_check.mjs <spec.json> -- run a notebook cell's Runner in Pyodide under Node and print one JSON line.
// spec: {cell, files: {name: absolute path}, frames, site}. Uses the site's npm pyodide and its self-hosted
// numpy wheel (docs/public/f-pyodide, filled by `npm run f:sync` there), so it needs no network.
// Called by build/notebook/check_cell.py --pyodide. Output: {load_ms, ms: [per frame], first: [base64 of frames 1..3]}.
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const spec = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
try {
  const t0 = performance.now();
  const { loadPyodide } = await import(pathToFileURL(path.join(spec.site, 'node_modules/pyodide/pyodide.mjs')).href);
  const py = await loadPyodide({ indexURL: path.join(spec.site, 'docs/public/f-pyodide') + '/' });
  await py.loadPackage('numpy');
  py.FS.mkdirTree('/home/pyodide');
  for (const [name, p] of Object.entries(spec.files)) py.FS.writeFile('/home/pyodide/' + name, fs.readFileSync(p, 'utf8'));
  py.globals.set('cell_json', JSON.stringify(spec.cell));
  py.globals.set('n_frames', spec.frames);
  const out = await py.runPythonAsync(`
import sys, json, time, base64
sys.path.insert(0, '/home/pyodide')
import cellrun
r = cellrun.Runner(cell_json)
r.reset(1)
ms, first = [], []
for k in range(int(n_frames)):
    a = time.perf_counter()
    img = r.frame_array()
    ms.append((time.perf_counter() - a) * 1000.0)
    if k < 3:
        first.append(base64.b64encode(img.tobytes()).decode())
json.dumps({'ms': ms, 'first': first})
`);
  const res = JSON.parse(out);
  res.load_ms = Math.round(performance.now() - t0);
  console.log(JSON.stringify(res));
} catch (e) {
  console.log(JSON.stringify({ error: String(e).split('\n').slice(-3).join(' ').slice(0, 400) }));
}
