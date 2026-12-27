// f_tf_hatch: what the Style menu changes besides a Param (.specify/stable/f_tf_hatch/spec_lines.md).
// Messages: style 0|1 (Strokes, Lines), size <w> <h> (the render size) and source 0|1 (is the second inlet fed). Tone
// follows that inlet's picture, so it shows only in Lines with something connected.
// outlet 0 -> thispatcher: show the controls of the current style
// outlet 1 -> the loop stages that use it: param grid_w / grid_h
// outlet 2 -> every loop stage: dim. Lines gets a grid of about 960 x 540 texels in the frame's shape; Strokes shrinks
//             the unused stages to 16 x 16, so they cost next to nothing.
inlets = 1;
outlets = 3;

var TEXELS = 518400;
var IDLE = 16;
var on = 0, fed = 0, frameW = 1920, frameH = 1080;
var PICTURE = ["tone", "lbl_tone", "glyphs_6"];

var STROKES = ["reach", "lbl_reach", "grain", "lbl_grain", "density", "lbl_density", "coh_floor", "lbl_coh_floor",
               "glyphs_0", "glyphs_3"];
var LINES = ["line_gap", "lbl_line_gap", "bite", "lbl_bite", "soften", "lbl_soften", "inject",
             "lbl_inject", "regrow_face", "regrow_button", "regrow_outline", "lbl_regrow", "glyphs_1", "glyphs_4"];

function style(v) { on = v > 0.5 ? 1 : 0; panel(); grid(); }
function source(v) { fed = v > 0.5 ? 1 : 0; panel(); }
function size(w, h) { if (w > 0 && h > 0) { frameW = w; frameH = h; grid(); } }

function panel() {
    var i;
    for (i = 0; i < STROKES.length; i++) outlet(0, "script", "sendbox", STROKES[i], "hidden", on);
    for (i = 0; i < LINES.length; i++) outlet(0, "script", "sendbox", LINES[i], "hidden", 1 - on);
    for (i = 0; i < PICTURE.length; i++) outlet(0, "script", "sendbox", PICTURE[i], "hidden", 1 - on * fed);
}

function grid() {
    var gw = on ? Math.floor(Math.sqrt(TEXELS * frameW / frameH) + 0.5) : IDLE;
    var gh = on ? Math.floor(Math.sqrt(TEXELS * frameH / frameW) + 0.5) : IDLE;
    outlet(1, "param", "grid_w", gw);
    outlet(1, "param", "grid_h", gh);
    outlet(2, "dim", gw, gh);
}
