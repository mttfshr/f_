"""cellrun.py -- the one runtime for notebook cells. Run by the browser worker (Pyodide) and, natively, by
build/notebook/check_cell.py. Contract: .specify/notebook/contract.md.

An adapter module (build/notebook/cells/<id>.py) defines init(ctx), optionally step(state, ctx), render(state, ctx)
and optionally info(state, ctx). The Runner owns ctx, parameter clamping, input sources and timing-free frame
production; it never touches the mirror.
"""
import importlib
import json

import numpy as np

import viz


class Ctx:
    """Everything an adapter may read. Fields: n, params, fixed, seed, t, src, src2, event, viz."""

    def __init__(self, n, fixed):
        self.n = n
        self.fixed = fixed
        self.params = {}
        self.seed = 0
        self.t = 0
        self.src = None
        self.src2 = None
        self.event = None
        self.viz = viz


class Runner:
    def __init__(self, cell, adapter=None):
        self.cell = cell if isinstance(cell, dict) else json.loads(cell)
        c = self.cell
        self.adapter = adapter or importlib.import_module(c["adapter"].rsplit(".", 1)[0])
        self.ctx = Ctx(int(c["size"]), dict(c.get("fixed") or {}))
        self.inputs = c.get("inputs")
        self.source = self.inputs["default"] if self.inputs else None
        self.state = None
        self.set_params({k: v.get("default") for k, v in c["params"].items()})
        if self.inputs:
            self._sources = importlib.import_module("sources")  # dynamic: only cells with inputs bundle it
        self.reset(1)

    # --- control ---------------------------------------------------------------------------
    def set_params(self, values):
        specs = self.cell["params"]
        out = dict(self.ctx.params)
        for k, spec in specs.items():
            if k not in values:
                continue
            v = values[k]
            if spec.get("type") == "choice":
                out[k] = v if v in spec["options"] else spec["default"]
            else:
                out[k] = float(min(max(float(v), spec["min"]), spec["max"]))
        self.ctx.params = out

    def set_params_json(self, text):
        self.set_params(json.loads(text))

    def set_source(self, name):
        if self.inputs and name in self.inputs["sources"]:
            self.source = name

    def event(self, ev):
        self.ctx.event = ev

    def reset(self, seed):
        self.ctx.seed = int(seed)
        self.ctx.t = 0
        self.ctx.event = None
        self._load_inputs()
        self.state = self.adapter.init(self.ctx)

    # --- frames ----------------------------------------------------------------------------
    def _load_inputs(self):
        if not self.inputs:
            return
        c, t = self.ctx, self.ctx.t
        c.src = self._sources.get(self.inputs["kind"], self.source, c.n, t)
        sec = self.inputs.get("second")
        if sec:
            c.src2 = self._sources.get(sec["kind"], sec["default"], c.n, t)

    def frame_array(self):
        """Advance one frame and return the uint8 (n, n, 3) image."""
        c = self.ctx
        self._load_inputs()
        step = getattr(self.adapter, "step", None)
        if step is not None:
            self.state = step(self.state, c)
        img = self.adapter.render(self.state, c)
        c.event = None
        c.t += 1
        if not (isinstance(img, np.ndarray) and img.dtype == np.uint8 and img.shape == (c.n, c.n, 3)):
            raise ValueError("render must return uint8 (%d, %d, 3), got %s %s" % (
                c.n, c.n, getattr(img, "dtype", type(img)), getattr(img, "shape", "")))
        return np.ascontiguousarray(img)

    def frame(self):
        return self.frame_array().tobytes()

    def info(self):
        fn = getattr(self.adapter, "info", None)
        return str(fn(self.state, self.ctx)) if fn else ""
