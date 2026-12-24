#!/usr/bin/env python3
"""
check_cell.py -- headless check of notebook live cells (no browser). Spec: .specify/notebook/contract.md section 5.

Runs a cell's adapter natively through the same cellrun.Runner the browser worker uses, and reports named
PASS / WARN / FAIL lines. Exit 1 if any FAIL. Timings are NATIVE NumPy at the cell's size; browser speed
was 0.75 to 1.3 times native on the 2026-11-29 cgl spike (not re-run), so they are guides, not promises.

    uv run --no-project --with numpy python3 build/notebook/check_cell.py cgl
    uv run --no-project --with numpy python3 build/notebook/check_cell.py --all [--sheet]
    uv run --no-project --with numpy python3 build/notebook/check_cell.py ks --run-dir RUN   # RUN/ks/{ks.py,ks.json}

Options: --n N (frames, default 60), --budget-ms MS (default 60; over it is a WARN "slow", not a failure, per
Matt 2026-11-30), --sheet (write a contact sheet PNG), --json (also print the report), --pyodide (not built yet:
work item 3). Writes build/notebook_out/check/<id>.json (and .png with --sheet).
"""
import argparse
import ast
import hashlib
import json
import re
import statistics
import struct
import subprocess
import sys
import tempfile
import time
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
sys.path.insert(0, str(REPO / "build"))
import export_notebook as ex  # noqa: E402  (file_index, closure, imports_of, constants)

import numpy as np  # noqa: E402

OUT = REPO / "build" / "notebook_out" / "check"
CLASSES = ("S", "F", "P", "G")
SIZES = (128, 192, 256)
ALLOWED_STD = {"numpy", "math", "dataclasses", "functools", "typing", "__future__"}
FORBIDDEN_IMPORTS = {"os", "sys", "subprocess", "urllib", "socket", "requests", "pathlib", "shutil", "importlib",
                     "http", "ctypes", "pickle", "builtins"}
FORBIDDEN_CALLS = {"open", "eval", "exec", "compile", "__import__", "input"}
BANNED_PHRASES = ["bit-exact", "bit for bit identical", "identical to", "matches the patch", "same as the patch"]
BRITISH = ["colour", "behaviour", "centre", "grey", "neighbour", "optimis", "analyse", "favour", "metre"]
FRAMES_FOR_SHEET = (1, 10, 30, 60)


class Report:
    def __init__(self, cid):
        self.cid = cid
        self.lines = []

    def add(self, level, name, detail=""):
        self.lines.append({"level": level, "name": name, "detail": detail})
        print(f"  {level:4} {name}" + (f": {detail}" if detail else ""))

    @property
    def failed(self):
        return any(l["level"] == "FAIL" for l in self.lines)


# ---------- static and schema checks -------------------------------------------------------------

def check_schema(cell, rep, cid):
    ok = True

    def fail(msg):
        nonlocal ok
        ok = False
        rep.add("FAIL", "schema", msg)

    for k in ("id", "title", "module", "class", "adapter", "size", "params", "blurb", "controls", "status"):
        if k not in cell:
            fail(f"missing field {k}")
    if not ok:
        return False
    if cell["id"] != cid:
        fail("id differs from the file name")
    if cell["class"] not in CLASSES:
        fail(f"class must be one of {CLASSES}")
    if cell["size"] not in SIZES:
        fail(f"size must be one of {SIZES}")
    if cell["status"] not in ex.CELL_STATUSES:
        fail(f"status must be one of {ex.CELL_STATUSES}")
    if cell["adapter"] != cid + ".py":
        fail("adapter must be <id>.py")
    if "fps" in cell and not (isinstance(cell["fps"], int) and 1 <= cell["fps"] <= 60):
        fail("fps must be a whole number from 1 to 60")
    params = cell["params"]
    if len(params) > 8:
        fail(f"{len(params)} params (at most 8)")
    for k, p in params.items():
        if p.get("type") == "choice":
            if not p.get("options") or p.get("default") not in p["options"]:
                fail(f"param {k}: choice needs options and a default among them")
        else:
            for f in ("default", "min", "max", "step"):
                if f not in p:
                    fail(f"param {k}: missing {f}")
            if all(f in p for f in ("default", "min", "max", "step")):
                if not (p["min"] <= p["default"] <= p["max"]):
                    fail(f"param {k}: default outside min..max")
                if p["step"] <= 0 or p["min"] >= p["max"]:
                    fail(f"param {k}: step must be > 0 and min < max")
                if p.get("scale") == "log" and p["min"] <= 0:
                    fail(f"param {k}: log scale needs min > 0")
    inp = cell.get("inputs")
    if inp:
        import sources
        kinds = sources.KINDS
        if inp.get("kind") not in kinds:
            fail("inputs.kind must be one of " + ", ".join(kinds))
        else:
            bad = [s for s in inp.get("sources", []) if s not in kinds[inp["kind"]]]
            if bad or not inp.get("sources") or inp.get("default") not in inp.get("sources", []):
                fail(f"inputs.sources/default invalid (unknown: {bad})")
            sec = inp.get("second")
            if sec and (sec.get("kind") not in kinds or sec.get("default") not in kinds.get(sec.get("kind"), [])):
                fail("inputs.second invalid")
    for b in cell.get("buttons") or []:
        if not (b.get("id") and b.get("label")):
            fail("buttons need id and label")
    note, ref = cell.get("note"), cell.get("reference")
    if not (note or ref):
        fail("at least one of note / reference is required")
    if note and not (REPO / "ideas" / f"{note}.md").exists():
        fail(f"note slug {note}: no ideas/{note}.md")
    if ref and not (REPO / "docs" / "f-reference" / f"{ref}.md").exists():
        fail(f"reference slug {ref}: no docs/f-reference/{ref}.md")
    blurb = cell["blurb"]
    if not (20 <= len(blurb) <= 300):
        fail(f"blurb is {len(blurb)} characters (20 to 300)")
    need = len(params) + len(cell.get("buttons") or []) + (1 if inp else 0)
    if len(cell["controls"]) < need:
        fail(f"controls has {len(cell['controls'])} bullets, needs at least {need} (one per param, button, input)")
    text = " ".join([blurb, *cell["controls"], cell["title"]]).lower()
    for ph in BANNED_PHRASES:
        if ph in text:
            fail(f"banned phrase in text: {ph}")
    for w in BRITISH:
        if w in text:
            fail(f"non-US spelling in text: {w}")
    if ok:
        rep.add("PASS", "schema")
    return ok


def check_static(py_path, idx, rep):
    src = py_path.read_text(encoding="utf-8")
    tree = ast.parse(src)
    problems = []
    allowed = ALLOWED_STD | {s for s in idx} | {"viz", "sources"}
    for node in ast.walk(tree):
        names = []
        if isinstance(node, ast.Import):
            names = [a.name.split(".")[0] for a in node.names]
        elif isinstance(node, ast.ImportFrom):
            if node.level:
                problems.append("relative import")
            names = [(node.module or "").split(".")[0]]
        for n in names:
            if n in FORBIDDEN_IMPORTS or n not in allowed:
                problems.append(f"import {n} not allowed")
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id in FORBIDDEN_CALLS:
            problems.append(f"call to {node.func.id}")
    funcs = {n.name: n for n in tree.body if isinstance(n, ast.FunctionDef)}
    for need in ("init", "render"):
        if need not in funcs:
            problems.append(f"missing function {need}")
    for name in ("step", "render"):
        if name in funcs:
            for node in ast.walk(funcs[name]):
                if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == "print":
                    problems.append(f"print in {name}")
    if problems:
        rep.add("FAIL", "static", "; ".join(sorted(set(problems))))
        return False
    rep.add("PASS", "static")
    return True


def check_mirrors_untouched(bundle, idx, rep):
    if not (REPO / ".git").exists():
        rep.add("INFO", "mirrors untouched", "skipped: no git checkout (a read-only snapshot)")
        return True
    dirty = []
    for name in bundle:
        p = idx.get(name[:-3])
        if p is None or REPO / "tests" not in p.parents:
            continue
        r = subprocess.run(["git", "status", "--porcelain", "--", str(p)], cwd=REPO, capture_output=True, text=True)
        if r.stdout.strip():
            dirty.append(p.name)
    if dirty:
        rep.add("FAIL", "mirrors untouched", "differs from HEAD: " + ", ".join(dirty))
        return False
    rep.add("PASS", "mirrors untouched")
    return True


# ---------- running ------------------------------------------------------------------------------

def hash_state(obj, depth=0):
    h = hashlib.md5()

    def walk(o, d):
        if d > 6:
            return
        if isinstance(o, np.ndarray):
            h.update(str(o.shape).encode() + str(o.dtype).encode() + np.ascontiguousarray(o).tobytes())
        elif isinstance(o, (int, float, str, bool, np.generic)) or o is None:
            h.update(repr(o).encode())
        elif isinstance(o, dict):
            for k in sorted(o, key=str):
                h.update(str(k).encode())
                walk(o[k], d + 1)
        elif isinstance(o, (list, tuple)):
            for x in o:
                walk(x, d + 1)
        elif hasattr(o, "__dict__"):
            walk(vars(o), d + 1)

    walk(obj, 0)
    return h.hexdigest()


def state_finite(obj, depth=0):
    if depth > 6:
        return True
    if isinstance(obj, np.ndarray):
        return bool(np.isfinite(obj).all()) if obj.dtype.kind in "fc" else True
    if isinstance(obj, (float, np.floating)):
        return bool(np.isfinite(obj))
    if isinstance(obj, dict):
        return all(state_finite(v, depth + 1) for v in obj.values())
    if isinstance(obj, (list, tuple)):
        return all(state_finite(v, depth + 1) for v in obj)
    if hasattr(obj, "__dict__") and not isinstance(obj, type):
        return state_finite(vars(obj), depth + 1)
    return True


def make_runner(cell, **over):
    import cellrun
    c = dict(cell)
    c.update(over)
    return cellrun.Runner(c)


def run_frames(r, n, times=None, finite_label=None):
    imgs = []
    for _ in range(n):
        t0 = time.perf_counter()
        img = r.frame_array()
        if times is not None:
            times.append((time.perf_counter() - t0) * 1000.0)
        if not state_finite(r.state):
            raise FloatingPointError("non-finite value in the state at frame %d" % r.ctx.t)
        imgs.append(img)
    return imgs


def nonconst(img):
    return float(img.astype(np.float32).std(axis=(0, 1)).max()) > 2.0  # spatial variation in some channel


def unsaturated(img):
    mid = ((img > 1) & (img < 254)).any(axis=2)
    return float(mid.mean()) > 0.02


def set_param(r, key, spec, which):
    if spec.get("type") == "choice":
        return spec["options"][which]
    return spec["min"] if which == 0 else spec["max"]


def check_run(cell, rep, nframes, budget, want_sheet):
    cid = cell["id"]
    result = {"frames": nframes}
    try:
        r = make_runner(cell)
    except Exception as e:  # noqa: BLE001
        rep.add("FAIL", "load", f"{type(e).__name__}: {e}")
        return result, None
    # determinism
    try:
        r.reset(7)
        h1 = hash_state(r.state)
        r.reset(7)
        h2 = hash_state(r.state)
        rep.add("PASS" if h1 == h2 else "FAIL", "determinism", "" if h1 == h2 else "init differs for one seed")
        if cell.get("reseed"):
            r.reset(8)
            rep.add("PASS" if hash_state(r.state) != h1 else "WARN", "reseed changes state",
                    "" if hash_state(r.state) != h1 else "init ignores the seed")
    except Exception as e:  # noqa: BLE001
        rep.add("FAIL", "determinism", f"{type(e).__name__}: {e}")
        return result, None
    # main run
    r.reset(1)
    times = []
    try:
        imgs = run_frames(r, nframes, times)
    except Exception as e:  # noqa: BLE001
        rep.add("FAIL", "run", f"{type(e).__name__}: {e}")
        return result, None
    rep.add("PASS", f"run {nframes} frames", "uint8 (n, n, 3), C-contiguous, state finite")
    last = imgs[-1]
    rep.add("PASS" if nonconst(last) else "FAIL", "not constant", f"max channel std {last.astype(np.float32).std(axis=(0, 1)).max():.1f}")
    rep.add("PASS" if unsaturated(last) else "WARN", "not saturated")
    moving_default = (cell.get("inputs") or {}).get("default") == "moving"
    if cell["class"] == "S" or (cell["class"] == "F" and moving_default):
        a, b = imgs[min(4, nframes - 1)], imgs[-1]
        d = float(np.abs(a.astype(np.float32) - b.astype(np.float32)).mean())
        rep.add("PASS" if d > 0.5 else "FAIL", "not frozen", f"mean abs diff frame 5 vs {nframes}: {d:.2f}")
    # time
    med, p95 = statistics.median(times), sorted(times)[int(0.95 * (len(times) - 1))]
    result.update(ms_native_median=round(med, 2), ms_native_p95=round(p95, 2), size=cell["size"])
    level = "FAIL" if med > 500 else ("WARN" if med > 30 else "PASS")
    note = "slow (over budget)" if med > budget else ("above 30 ms" if med > 30 else "")
    rep.add(level, "time (native)", f"median {med:.1f} ms, p95 {p95:.1f} ms at {cell['size']}" + (f"; {note}" if note else ""))
    sizes = {}
    for s in SIZES:
        if s == cell["size"]:
            sizes[s] = med
            continue
        try:
            rs = make_runner(cell, size=s)
            ts = []
            run_frames(rs, 12, ts)
            sizes[s] = statistics.median(ts[2:])
        except Exception as e:  # noqa: BLE001
            sizes[s] = None
    result["ms_by_size"] = {str(k): (round(v, 2) if v is not None else None) for k, v in sizes.items()}
    fits = [s for s, v in sizes.items() if v is not None and v <= budget]
    rep.add("INFO", "sizes meeting budget", f"{fits or 'none'} of {SIZES} at {budget} ms (median ms: {result['ms_by_size']})")
    # param sweep and dead sliders
    sheet_rows = {"max": [], "min": []}
    for key, spec in cell["params"].items():
        outs = []
        for which in (0, 1):
            vals = spec["options"] if spec.get("type") == "choice" else [set_param(r, key, spec, which)]
            for v in vals:
                try:
                    rr = make_runner(cell)
                    rr.reset(1)
                    rr.set_params({key: v})
                    im = run_frames(rr, 10)
                    outs.append((which, v, im[-1]))
                except Exception as e:  # noqa: BLE001
                    rep.add("FAIL", f"param {key}={v}", f"{type(e).__name__}: {e}")
                    return result, None
        rep.add("PASS", f"param {key} at extremes", "10 frames each, finite")
        # dead slider: compare the default run to the farthest value
        base = make_runner(cell)
        base.reset(1)
        bimg = run_frames(base, 10)[-1]
        far = max(outs, key=lambda o: float(np.abs(o[2].astype(np.float32) - bimg.astype(np.float32)).mean()))
        diff = float(np.abs(far[2].astype(np.float32) - bimg.astype(np.float32)).mean())
        rep.add("PASS" if diff >= 1.0 else "WARN", f"param {key} has a visible effect", f"max mean abs diff {diff:.1f} gray levels")
        if want_sheet:
            for which, v, im in outs:
                label = f"{key}={v:g}" if isinstance(v, float) else f"{key}={v}"
                (sheet_rows["min"] if which == 0 else sheet_rows["max"]).append((label, im))
    # buttons and inputs
    for b in cell.get("buttons") or []:
        try:
            rr = make_runner(cell)
            rr.reset(1)
            run_frames(rr, 3)
            rr.event(b["id"])
            run_frames(rr, 3)
            rep.add("PASS", f"button {b['id']}")
        except Exception as e:  # noqa: BLE001
            rep.add("FAIL", f"button {b['id']}", f"{type(e).__name__}: {e}")
    for s in (cell.get("inputs") or {}).get("sources", []):
        try:
            rr = make_runner(cell)
            rr.set_source(s)
            rr.reset(1)
            im = run_frames(rr, 3)
            ok = nonconst(im[-1])
            rep.add("PASS" if ok else "WARN", f"input {s}", "" if ok else "constant output")
        except Exception as e:  # noqa: BLE001
            rep.add("FAIL", f"input {s}", f"{type(e).__name__}: {e}")
    info = r.info()
    if info:
        rep.add("INFO", "info readout", info)
    sheet = None
    if want_sheet:
        sheet = {"frames": [(f"frame {i}", imgs[i - 1]) for i in FRAMES_FOR_SHEET if i <= nframes],
                 "max": sheet_rows["max"][:4], "min": sheet_rows["min"][:4]}
    return result, sheet


# ---------- contact sheet ------------------------------------------------------------------------

def write_png(path, rgb):
    h, w = rgb.shape[:2]
    raw = b"".join(b"\x00" + rgb[y].tobytes() for y in range(h))

    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) \
        + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b"")
    Path(path).write_bytes(png)


def make_sheet(sheet, n, path, title=""):
    """Tiles with a label strip above each (PIL if importable; otherwise unlabeled, and the caller is told)."""
    try:
        from PIL import Image, ImageDraw
    except ImportError:
        Image = None
    rows = [r for r in (sheet["frames"], sheet["max"], sheet["min"]) if r]
    cols = max(len(r) for r in rows)
    gap, strip = 4, (16 if Image else 0)
    H = len(rows) * (n + strip + gap) - gap + (strip if Image else 0)
    canvas = np.full((H, cols * (n + gap) - gap, 3), 32, np.uint8)
    top = strip if Image else 0
    for ri, row in enumerate(rows):
        for ci, (label, im) in enumerate(row):
            y0 = top + ri * (n + strip + gap) + strip
            canvas[y0:y0 + n, ci * (n + gap):ci * (n + gap) + n] = im
    if Image:
        img = Image.fromarray(canvas)
        d = ImageDraw.Draw(img)
        d.text((2, 2), title, fill=(200, 200, 200))
        for ri, row in enumerate(rows):
            for ci, (label, im) in enumerate(row):
                y0 = top + ri * (n + strip + gap)
                d.text((ci * (n + gap) + 2, y0 + 2), ("MAX " if row is sheet["max"] else "MIN " if row is sheet["min"] else "") + label,
                       fill=(200, 200, 200))
        canvas = np.asarray(img)
    write_png(path, canvas)
    return bool(Image)


# ---------- Pyodide pass -------------------------------------------------------------------------

def pyodide_pass(cell, bundle, idx, rep, args, result):
    """The same Runner in Pyodide under Node (build/notebook/pyodide_check.mjs). Needs node, and the site's
    node_modules/pyodide plus the self-hosted numpy wheel in docs/public/f-pyodide (npm run f:sync there)."""
    import base64
    import shutil
    node = shutil.which("node")
    site = Path(args.site)
    if not node or not (site / "node_modules" / "pyodide").is_dir() or not (site / "docs/public/f-pyodide").is_dir():
        rep.add("WARN", "pyodide pass", f"skipped: needs node and {site}/node_modules/pyodide and docs/public/f-pyodide")
        return
    files = {}
    for name in bundle:
        p = idx.get(name[:-3])
        files[name] = str(p)
    with tempfile.TemporaryDirectory() as d:
        spec = Path(d) / "spec.json"
        spec.write_text(json.dumps({"cell": cell, "files": files, "frames": min(args.n, 30), "site": str(site)}), encoding="utf-8")
        try:
            r = subprocess.run([node, str(HERE / "pyodide_check.mjs"), str(spec)], capture_output=True, text=True, timeout=600)
        except subprocess.TimeoutExpired:
            rep.add("FAIL", "pyodide pass", "timed out after 600 s")
            return
    if r.returncode != 0:
        rep.add("FAIL", "pyodide pass", (r.stderr or r.stdout).strip().splitlines()[-1][:300] if (r.stderr or r.stdout).strip() else "node failed")
        return
    out = json.loads(r.stdout.strip().splitlines()[-1])
    if out.get("error"):
        rep.add("FAIL", "pyodide pass", out["error"])
        return
    nat = make_runner(cell)
    nat.reset(1)
    worst = 0.0
    for k, b64 in enumerate(out["first"]):
        a = nat.frame_array().astype(np.int16)
        b = np.frombuffer(base64.b64decode(b64), np.uint8).reshape(a.shape).astype(np.int16)
        worst = max(worst, float(np.abs(a - b).max()))
    ms = out["ms"]
    med = statistics.median(ms)
    result["ms_pyodide_median"] = round(med, 2)
    rep.add("PASS", "pyodide loads and runs", f"{len(ms)} frames, load {out['load_ms']} ms, median {med:.1f} ms"
            + (f" ({med / result['ms_native_median']:.2f} x native)" if result.get("ms_native_median") else ""))
    rep.add("PASS" if worst <= 8 else "WARN", "pyodide vs native, first frames", f"max abs diff {worst:.0f} gray levels over the first {len(out['first'])} frames (drift is expected, never bit-exact)")


# ---------- driver -------------------------------------------------------------------------------

def check_one(cid, args, cells_dir=None):
    print(f"== {cid}")
    rep = Report(cid)
    cj = (cells_dir or ex.CELLS_DIR) / f"{cid}.json"
    if not cj.exists() or not (cells_dir or ex.CELLS_DIR).joinpath(f"{cid}.py").exists():
        rep.add("FAIL", "files", f"{cid}.json and {cid}.py must both exist in {cells_dir or ex.CELLS_DIR}")
        return rep
    cell = json.loads(cj.read_text(encoding="utf-8"))
    rep.add("PASS", "files")
    idx = ex.file_index()
    ok = check_schema(cell, rep, cid)
    ok = check_static(cj.with_suffix(".py"), idx, rep) and ok
    roots = [cid, *ex.BASE_RUNTIME] + (["sources"] if cell.get("inputs") else [])
    kinds = [(cell.get("inputs") or {}).get("kind"), ((cell.get("inputs") or {}).get("second") or {}).get("kind")]
    if "tensor" in kinds:
        roots.append("tf_tensormap_mirror")
    bundle = sorted(p.name for p in ex.closure(roots, idx).values())
    rep.add("INFO", "bundle", f"{len(bundle)} files: {' '.join(bundle)}")
    ok = check_mirrors_untouched(bundle, idx, rep) and ok
    result, sheet = {}, None
    if ok:
        before = set(sys.modules)
        result, sheet = check_run(cell, rep, args.n, args.budget_ms, args.sheet)
        for m in set(sys.modules) - before:
            sys.modules.pop(m, None)
    if args.pyodide and ok:
        pyodide_pass(cell, bundle, idx, rep, args, result)
    OUT.mkdir(parents=True, exist_ok=True)
    adapter = cj.with_suffix(".py")
    doc = {"id": cid, "checked_at": time.strftime("%Y-%m-%dT%H:%M:%S"), "adapter_mtime": adapter.stat().st_mtime,
           "native": True, "passed": not rep.failed, "lines": rep.lines, **result}
    (OUT / f"{cid}.json").write_text(json.dumps(doc, indent=1) + "\n", encoding="utf-8")
    if sheet:
        labeled = make_sheet(sheet, cell["size"], OUT / f"{cid}.png", f"{cid}  (native check, {'PASS' if not rep.failed else 'FAIL'})")
        print(f"  INFO sheet: {OUT / (cid + '.png')}" + ("" if labeled else " (unlabeled: add --with pillow to the uv run)"))
    print(f"  => {'FAIL' if rep.failed else 'ok'}")
    return rep


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("id", nargs="?")
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--n", type=int, default=60)
    ap.add_argument("--budget-ms", type=float, default=60.0)
    ap.add_argument("--sheet", action="store_true")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--pyodide", action="store_true")
    ap.add_argument("--site", default=str(REPO.parent / "mattfisher.io"), help="site checkout holding node_modules/pyodide")
    ap.add_argument("--run-dir")
    ap.add_argument("--out", help="write results here instead of build/notebook_out/check (for worker runs)")
    ap.add_argument("--count-attempts", action="store_true", help="worker runs: count and cap attempts per unit")
    ap.add_argument("--max-attempts", type=int, default=3, help="with --run-dir and --out: attempts allowed per unit")
    args = ap.parse_args(argv)
    if not args.id and not args.all:
        ap.error("give a cell id or --all")
    sys.path.insert(0, str(ex.RUNTIME_DIR))
    for d in [REPO / "tests" / "lib", *sorted((REPO / "tests" / "modules").glob("*"))]:
        if d.is_dir():
            sys.path.insert(0, str(d))
    import cellrun, viz  # noqa: F401,E401  (baseline modules, kept across cells)

    global OUT
    if args.out:
        OUT = Path(args.out)
    tmp = None
    cells_dir = None
    if args.run_dir:
        src = Path(args.run_dir) / args.id
        tmp = tempfile.TemporaryDirectory()
        cells_dir = Path(tmp.name)
        for f in src.glob("*"):
            if f.suffix in (".py", ".json"):
                (cells_dir / f.name).write_bytes(f.read_bytes())
        ex.CELLS_DIR = cells_dir
    sys.path.insert(0, str(ex.CELLS_DIR))
    if args.run_dir and args.out and args.count_attempts:
        OUT.mkdir(parents=True, exist_ok=True)
        af = OUT / f"{args.id}.attempts"
        k = int(af.read_text()) + 1 if af.exists() else 1
        af.write_text(str(k))
        print(f"attempt {k} of {args.max_attempts} for {args.id}")
        if k > args.max_attempts:
            print("ATTEMPTS EXHAUSTED: stop. Write notes.md with what still fails and end your work.")
            return 2
    ids = [p.stem for p in sorted(ex.CELLS_DIR.glob("*.json"))] if args.all else [args.id]
    failed = []
    for cid in ids:
        rep = check_one(cid, args, cells_dir)
        if rep.failed:
            failed.append(cid)
    if args.json:
        print(json.dumps({"failed": failed}))
    print(f"{len(ids) - len(failed)} of {len(ids)} cells ok" + (f"; failed: {' '.join(failed)}" if failed else ""))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
