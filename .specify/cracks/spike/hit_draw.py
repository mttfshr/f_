"""Draws the film pieces hit.js exports as a clip. f_crack T002, 2026-12-22, Claude, offline.
Run from the repo root: node .specify/cracks/spike/hit.js export <base> ; then PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with pillow --with numba python3 .specify/cracks/spike/hit_draw.py <base> scratch/experiments/look/crack_hit.mp4"""
import sys, json, subprocess
import numpy as np
from numba import njit
from PIL import Image, ImageDraw, ImageFont
base, out = sys.argv[1:3]; J = json.load(open(base + ".json")); D = np.fromfile(base + ".bin", np.float32).reshape(-1, 6); W, H = 1280, 720
font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 24); Y, X = np.mgrid[:H, :W] + .5

@njit(fastmath=True)
def draw(S, P):
    for ax, ay, bx, by, r0, r1 in S:
        q = max(r0, r1) + 1; dx = bx - ax; dy = by - ay; L = dx * dx + dy * dy + 1e-9
        for y in range(max(0, int(min(ay, by) - q)), min(720, int(max(ay, by) + q) + 2)):
            for x in range(max(0, int(min(ax, bx) - q)), min(1280, int(max(ax, bx) + q) + 2)):
                u = x + .5 - ax; v = y + .5 - ay; t = min(max((u * dx + v * dy) / L, 0.), 1.); d = np.sqrt((u - t * dx) ** 2 + (v - t * dy) ** 2); P[y, x] = max(P[y, x], min(max(.5 - (d - (r0 + (r1 - r0) * t)), 0.), 1.))

def soft(cx, cy, r): q = np.clip((r + 50 - np.hypot(X - cx, Y - cy)) / 100, 0, 1); return q * q * (3 - 2 * q)
f = subprocess.Popen(f"ffmpeg -y -loglevel error -f rawvideo -pix_fmt gray -s {W}x{H} -r 60 -i - -c:v libx264 -crf 16 -pix_fmt yuv420p {out}".split(), stdin=subprocess.PIPE)
o = 0; mark = None; age = 99; wet = 99; last = -1
for m in J["meta"]:
    S = D[o:o + m["n"]]; o += m["n"]; P = np.zeros((H, W), np.float32); draw(S, P)
    if m["k"] != last: age = wet = 99; last = m["k"]
    for q in m["marks"]:
        if q == "wet": wet = 0
        else: mark, age = q, 0
    P = np.maximum(P, .22 * np.maximum(soft(640 + m["l"][0], 360 + m["l"][1], 190), soft(640 - m["l"][0], 360 - m["l"][1], 150)))
    im = Image.fromarray((P * 255).astype(np.uint8)); d = ImageDraw.Draw(im); d.text((16, 12), J["shots"][m["k"]] + ("    closing" if wet < 30 else ""), font=font, fill=255)
    if age < 8: d.ellipse([mark[0] - 7, mark[1] - 7, mark[0] + 7, mark[1] + 7], fill=255)
    age += 1; wet += 1; f.stdin.write(im.tobytes())
f.stdin.close(); f.wait()
