// f_lines.js -- soft lines of any width as a mesh, for scripts that keep a list of line pieces (f_crack, f_branch; planned f_meander).
// Loaded with require("f_lines").  No Max calls.  .specify/stable/f_crack/plan.md P-4
//
// const lines = require("f_lines").maker();  lines.size(W, H);  lines.pad(p);  lines.build(S, n, V, C);
//   S  8 numbers a piece: x0 y0 x1 y1 (pixels of a W x H frame, y down), radius at each end (pixels), brightness at each end (0 to 1)
//   V  VERTS x 3 floats a piece: triangles in -1..1, y up.  Drawn with a depth test.  Depth is the distance inside the line's own outline, on
//      one scale for all, so where lines cross the thicker one wins inside its own body.
//   C  VERTS x 4 floats a piece, the same at every corner, so they survive the capture unblended:
//      R = (round(8 r0) + (x0 / W + .25) / 1.5) / 256     G = (round(200 b0) + (y0 / H + .25) / 1.5) / 256     B, A = the same for the other end
//      pad: how far past its radius a line is drawn, in pixels (1 to 100): room for the soft edge, or for a glow the codebox adds.
//      tuck: how much smaller the round end at x0 y0 is drawn, as a share (0, the default, to .1).  Where pieces join, their round ends are
//      equally near, and being FAN flat sides each they would take turns: thin whiskers, one piece's color in the other's.  With .01, more
//      than the flat sides differ by (1 - cos(pi / 2 FAN) = .0086), the piece that ends at the joint has the outside of it to itself.
//      All zero = nothing drawn there.  The codebox works out each pixel's distance to the piece from these.
const FAN = 12, VERTS = 12 + 2 * FAN * 3;       // two slopes along the piece, half a cone at each end
const RADIUS_MAX = 31;                          // what the color can carry

exports.VERTS = VERTS;
exports.RADIUS_MAX = RADIUS_MAX;

exports.maker = function () {
    const Math = globalThis.Math, round = Math.round, sqrt = Math.sqrt, fan = FAN, verts = VERTS, rmax = RADIUS_MAX;
    const wide = 1 / Math.cos(Math.PI / (2 * FAN)), cs = [], sn = [];
    for (let k = 0; k <= FAN; k++) { cs.push(Math.cos(Math.PI * k / FAN)); sn.push(Math.sin(Math.PI * k / FAN)); }
    let pad = 1, start = 1, k0 = 0.9 / ((RADIUS_MAX + 1) * wide);
    let W = 1280, H = 720, sx = 2 / W, sy = 2 / H, V = null, C = null, p = 0, q = 0;

    function corner(x, y, z) { V[p++] = x * sx - 1; V[p++] = 1 - y * sy; V[p++] = z; }

    // One side of the piece: from the center line down to the edge.  nx, ny point to that side.
    function slope(ax, ay, bx, by, nx, ny, ra, rb, za, zb, ea, eb) {
        corner(ax, ay, za); corner(bx, by, zb); corner(ax + nx * ra, ay + ny * ra, ea);
        corner(ax + nx * ra, ay + ny * ra, ea); corner(bx, by, zb); corner(bx + nx * rb, by + ny * rb, eb);
    }

    // The round end at x, y.  ux, uy point away from the piece; Q: how far the cone reaches
    function cap(x, y, nx, ny, ux, uy, Q, z) {
        for (let k = 0; k < fan; k++) {
            corner(x, y, z);
            corner(x + Q * (nx * cs[k] + ux * sn[k]), y + Q * (ny * cs[k] + uy * sn[k]), 0);
            corner(x + Q * (nx * cs[k + 1] + ux * sn[k + 1]), y + Q * (ny * cs[k + 1] + uy * sn[k + 1]), 0);
        }
    }

    function radius(r) { return r > rmax ? rmax : r > 0 ? r : 0; }
    function pack(whole, part) { return (whole + (part + 0.25) / 1.5) / 256; }
    function paint(c0, c1, c2, c3) { for (let k = 0; k < verts; k++) { C[q++] = c0; C[q++] = c1; C[q++] = c2; C[q++] = c3; } }

    function piece(S, o) {
        const ax = S[o], ay = S[o + 1], bx = S[o + 2], by = S[o + 3], r0 = radius(S[o + 4]), r1 = radius(S[o + 5]);
        const ra = r0 + pad, rb = r1 + pad, qa = ra * wide, qb = rb * wide, qs = qa * start, dx = bx - ax, dy = by - ay, L = sqrt(dx * dx + dy * dy);
        const ux = L > 1e-6 ? dx / L : 1, uy = L > 1e-6 ? dy / L : 0;
        slope(ax, ay, bx, by, uy, -ux, ra, rb, k0 * qa, k0 * qb, k0 * (qa - ra), k0 * (qb - rb));
        slope(ax, ay, bx, by, -uy, ux, ra, rb, k0 * qa, k0 * qb, k0 * (qa - ra), k0 * (qb - rb));
        cap(ax, ay, -uy, ux, -ux, -uy, qs, k0 * qs);
        cap(bx, by, -uy, ux, ux, uy, qb, k0 * qb);
        paint(pack(round(8 * r0), ax / W), pack(round(200 * S[o + 6]), ay / H), pack(round(8 * r1), bx / W), pack(round(200 * S[o + 7]), by / H));
    }

    return {
        size(w, h) { W = w; H = h; sx = 2 / w; sy = 2 / h; },
        pad(p) { pad = p > 1 ? (p < 100 ? p : 100) : 1; k0 = 0.9 / ((RADIUS_MAX + pad) * wide); },
        tuck(q) { start = 1 - (q > 0 ? (q < 0.1 ? q : 0.1) : 0); },
        build(S, n, verticesOut, colorsOut) { V = verticesOut; C = colorsOut; p = q = 0; for (let i = 0; i < n; i++) piece(S, i * 8); }
    };
};
