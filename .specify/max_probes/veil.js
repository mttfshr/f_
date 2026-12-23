// The figure: lines from each moment of the sound to the one a third of a cycle earlier. Every line carries the same light, bright along its middle, dark at its edges.
const VW = 1280, VH = 720, SCALE = 780, HALF = 1.5, LV = 12, KEEP = 8192;
let solid = true;                                               // alpha 1: faint alpha drew nothing in Max (2026-12-23)
const hx = new Float64Array(KEEP), hy = new Float64Array(KEEP); let head = 0;
function remember(a, n) { for (let i = 0; i < n; i++) { hx[head & 8191] = a[i * 2]; hy[head & 8191] = a[i * 2 + 1]; head++; } }
function readAt(h, t) { const i = Math.floor(t), f = t - i; return h[i & 8191] * (1 - f) + h[(i + 1) & 8191] * f; }
function corner(v, c, k, x, y, l) { const q = k * 3, r = k * 4; v[q] = x * SCALE * 2 / VW; v[q + 1] = y * SCALE * 2 / VH; v[q + 2] = 0; c[r] = l * .5; c[r + 1] = l * .75; c[r + 2] = l; c[r + 3] = solid ? 1 : l; }
function half(v, c, k, x, y, X, Y, nx, ny, l) { corner(v, c, k, x, y, l); corner(v, c, k + 1, X, Y, l); corner(v, c, k + 2, X + nx, Y + ny, 0); corner(v, c, k + 3, x, y, l); corner(v, c, k + 4, X + nx, Y + ny, 0); corner(v, c, k + 5, x + nx, y + ny, 0); }
function veilLine(v, c, k, x, y, X, Y, light) {
    const dx = X - x, dy = Y - y, d = Math.sqrt(dx * dx + dy * dy), px = d * SCALE, s = HALF / SCALE / Math.max(d, 1e-9), nx = -dy * s, ny = dx * s, l = light / (px + 1);
    half(v, c, k, x, y, X, Y, nx, ny, l); half(v, c, k + 6, x, y, X, Y, -nx, -ny, l);
}
function buildVeil(v, c, n, count, lag, light) { for (let j = 0; j < count; j++) { const t = head - n + (j + .5) * (n - 1) / count, u = t - lag; veilLine(v, c, j * LV, readAt(hx, t), readAt(hy, t), readAt(hx, u), readAt(hy, u), light); } }
