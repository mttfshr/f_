"""play_codebox.py -- runs codebox_play.gen's own text in Python, one sample at a time, to hold it to the mirror.
Knows only what that file uses: Param, History, Buffer, if and for blocks, `name = cond ? a : b`, a ternary inside one
pair of brackets, peek. Catches wrong order, names and signs. It says nothing about compiling in gen~, reserved names
or cost. History is only read at the top and written at the bottom of the file, so its one-sample delay does not show."""
import math
import re

import numpy as np


def ternaries(st):
    st = re.sub(r"\(([^()?]+?) \? ([^():]+?) : ([^():]+?)\)", r"((\2) if (\1) else (\3))", st)
    if m := re.fullmatch(r"(.*? = )(.+?) \? (.+?) : (.+)", st):
        st = f"{m[1]}(({m[3]}) if ({m[2]}) else ({m[4]}))"
    return st


def translate(text):
    out, depth, state = [], 0, {}
    for line in text.split("\n"):
        st = re.sub(r"//.*", "", line).strip()
        if not st or st.startswith("Buffer "): continue
        if m := re.fullmatch(r"(?:Param|History) (\w+)\((.*)\);", st): state[m[1]] = float(m[2]); continue
        if st == "}": depth -= 1; continue
        if m := re.fullmatch(r"for \((\w+) = 0; \1 < (\w+); \1 \+= 1\) \{", st): out.append("    " * depth + f"for {m[1]} in range(int({m[2]})):"); depth += 1; continue
        if m := re.fullmatch(r"if \((.*)\) \{", st): out.append("    " * depth + f"if {m[1].replace('&&', 'and')}:"); depth += 1; continue
        assert st.endswith(";") and st.count(";") == 1, st
        out.append("    " * depth + ternaries(st[:-1]))
    return compile("\n".join(out), "codebox_play", "exec"), state


class Codebox:
    def __init__(self, path, buffer, samplerate=48000):
        self.code, self.state = translate(open(path).read())
        left, right = memoryview(buffer[0]), memoryview(buffer[1])
        self.env = dict(self.state, samplerate=samplerate, wave=(left, right), in1=0.0,
                        peek=lambda w, i, ch: w[ch][int(i)], floor=math.floor, ceil=math.ceil, log2=math.log2, exp=math.exp,
                        tanh=math.tanh, pow=pow, min=min, max=max, abs=abs, range=range, int=int,
                        clamp=lambda v, a, b: min(max(v, a), b), wrap=lambda v, a, b: a + (v - a) % (b - a),
                        sign=lambda v: (v > 0) - (v < 0))

    def set(self, **params):
        assert set(params) <= set(self.state), params
        self.env.update(params)

    def run(self, n):
        out = np.zeros((n, 2))
        env, code = self.env, self.code
        for s in range(n):
            exec(code, env)
            out[s] = env["out1"], env["out2"]
        return out
