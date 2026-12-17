// f_bitfield: turns a typed integer formula into the module's codebox and loads it into the pix.
// The codebox is f_bitfield_codebox.gen (a copy of src/f_bitfield/codebox_bitfield.gen) with the part between
// <formula> and </formula> replaced. A menu choice loads the unchanged copy again.
// Variables: x, y (cell), z (their bits interleaved), t (counter that scrolls with time), f (time steps).
// Operators as in C.
autowatch = 1;
inlets = 1;
outlets = 4; // 0: to pix, 1: status line, 2: stored formula (pattr), 3: text box

var VARS = { x: "xi", y: "yi", z: "z_ctr", t: "t_ctr", f: "steps" };
var LEVELS = [["|"], ["^"], ["&"], ["==", "!="], ["<", ">", "<=", ">="], ["<<", ">>"], ["+", "-"], ["*", "/", "%"]];
var CALLS = { "*": "bt_mul", "/": "bt_div", "%": "bt_mod", "<<": "bt_shl", ">>": "bt_shr" };
var BITS = { "^": 0, "&": 1, "|": 2 };

function translate(src) {
    var tok = src.match(/<<|>>|<=|>=|==|!=|0x[0-9a-fA-F]+|\d+|[A-Za-z_]\w*|\S/g) || [];
    var pos = 0, bitops = 0;
    function level(n) {
        if (n === LEVELS.length) return unary();
        var a = level(n + 1), op, b;
        while (LEVELS[n].indexOf(tok[pos]) >= 0) {
            op = tok[pos++];
            b = level(n + 1);
            if (BITS.hasOwnProperty(op)) {
                bitops++;
                a = "bt_bits(" + a + ", " + b + ", " + BITS[op] + ")";
            } else if (CALLS.hasOwnProperty(op)) a = CALLS[op] + "(" + a + ", " + b + ")";
            else a = "(" + a + " " + op + " " + b + ")";
        }
        return a;
    }
    function unary() {
        var k = tok[pos++], inner;
        if (k === undefined) throw new Error("formula ends too soon");
        if (k === "-") return "(0 - " + unary() + ")";
        if (k === "~") return "(0 - " + unary() + " - 1)";
        if (k === "(") {
            inner = level(0);
            if (tok[pos++] !== ")") throw new Error("missing )");
            return inner;
        }
        if (/^(0x[0-9a-fA-F]+|\d+)$/.test(k)) {
            if (Number(k) > 16777215) throw new Error("number too large: " + k);
            return String(Number(k));
        }
        if (VARS.hasOwnProperty(k)) return VARS[k];
        throw new Error("don't know '" + k + "' (use x y z t f)");
    }
    var expr = level(0);
    if (pos < tok.length) throw new Error("don't understand '" + tok[pos] + "'");
    return { expr: expr, bitops: bitops };
}

// bit operators see the low 16 bits; * keeps the low 16 bits of the product, exactly
var HELPERS = [
    "bt_bits(a, b, op) {",
    "    r = 0;",
    "    p = 1;",
    "    k = 0;",
    "    ba = 0;",
    "    bb = 0;",
    "    for (k = 0; k < 16; k += 1) {",
    "        ba = mod(floor(a / p), 2);",
    "        bb = mod(floor(b / p), 2);",
    "        r += p * switch(op < 0.5, abs(ba - bb), switch(op < 1.5, ba * bb, max(ba, bb)));",
    "        p *= 2;",
    "    }",
    "    return r;",
    "}",
    // x0 y0 x1 y1 ...: numbers the cells quadrant within quadrant. 9 bits each covers 512 cells
    "bt_morton(x, y) {",
    "    r = 0;",
    "    p = 1;",
    "    q = 1;",
    "    k = 0;",
    "    for (k = 0; k < 9; k += 1) {",
    "        r += q * (mod(floor(x / p), 2) + 2 * mod(floor(y / p), 2));",
    "        p *= 2;",
    "        q *= 4;",
    "    }",
    "    return r;",
    "}",
    "bt_mul(a, b) {",
    "    al = mod(a, 256);",
    "    ah = mod(floor(a / 256), 256);",
    "    bl = mod(b, 256);",
    "    bh = mod(floor(b / 256), 256);",
    "    return mod(al * bl + 256 * mod(al * bh + ah * bl, 256), 65536);",
    "}",
    "bt_div(a, b) {",
    "    return switch(b == 0, 0, floor((a + 0.5) / b));",
    "}",
    "bt_mod(a, b) {",
    "    return switch(b == 0, 0, a - b * floor((a + 0.5) / b));",
    "}",
    "bt_pow2(n) {",
    "    return floor(pow(2, clamp(n, 0, 30)) + 0.5);",
    "}",
    "bt_shl(a, n) {",
    "    p = bt_pow2(n);",
    "    return switch(p < 65535, mod(a, 65536 / p) * p, 0);",
    "}",
    "bt_shr(a, n) {",
    "    return floor((a + 0.5) / bt_pow2(n));",
    "}"
].join("\n");

function typedCodebox(template, expr) {
    var body = [
        "// the counter wraps after 32256 steps, so that with 512 cells it stays below 2^24",
        "t_ctr = yi * n_cells + xi + mod(steps, 32256) * n_cells;",
        expr.indexOf("z_ctr") < 0 ? "" : "z_ctr = bt_morton(xi, yi);",
        "v = mod(" + expr + ", 256);",
        "n = switch(mod_n > 1.5, floor(mod_n + 0.5), 256);",
        "v = bf_mod(v, n);",
        ""
    ].join("\n");
    var a = template.indexOf("// <formula>"), b = template.indexOf("// </formula>");
    if (a < 0 || b < a || template.indexOf("// <typed functions>") < 0) throw new Error("the codebox file has no markers");
    var out = template.slice(0, a) + body + template.slice(b);
    return out.replace("// <typed functions>", function () { return HELPERS; });
}

function genjit(code) {
    function box(o) { return { box: o }; }
    function cord(a, b) { return { patchline: { source: [a, 0], destination: [b, 0] } }; }
    return JSON.stringify({ patcher: {
        fileversion: 1,
        appversion: { major: 9, minor: 1, revision: 4, architecture: "x64", modernui: 1 },
        classnamespace: "jit.gen",
        rect: [100, 100, 620, 540],
        boxes: [
            box({ id: "in-1", maxclass: "newobj", text: "in 1", numinlets: 0, numoutlets: 1, outlettype: [""], patching_rect: [22, 20, 34, 22] }),
            box({ id: "codebox", maxclass: "codebox", code: code, numinlets: 1, numoutlets: 1, outlettype: [""], patching_rect: [22, 60, 560, 400] }),
            box({ id: "out-1", maxclass: "newobj", text: "out 1", numinlets: 1, numoutlets: 0, patching_rect: [22, 480, 40, 22] })
        ],
        lines: [cord("in-1", "codebox"), cord("codebox", "out-1")]
    } }, null, 1);
}

// a name from the code itself: the same formula reuses its file, and Max cannot show a stale compile
function hashName(text) {
    var h = 5381, i;
    for (i = 0; i < text.length; i++) h = (h * 33 + text.charCodeAt(i)) % 2147483647;
    return "bitfield_" + h + "_" + text.length;
}

// ---- Max side -------------------------------------------------------------------------------
var NONE = "-";               // stored value meaning "a menu formula is showing"
var CONTROLS = ["formula_sel", "num_a", "cells", "bit_mask", "mod_n", "thresh_at", "bit_show", "color_on", "offset_amt"];
var current = NONE, wanted = null, sizeW = 0, sizeH = 0, bypassed = 0, resend = null, settle = null;

function status(s) { outlet(1, "set", s); }

function readTemplate() {
    var file = new File("f_bitfield_codebox.gen", "read"), s = "", chunk;
    if (!file.isopen) throw new Error("f_bitfield_codebox.gen not found");
    while (file.position < file.eof) {
        chunk = file.readstring(8000);
        if (!chunk || !chunk.length) break;
        s += chunk;
    }
    file.close();
    return s;
}

function writeGen(code) {
    var dir = patcher.filepath.replace(/[^\/]*$/, "").replace(/^[^\/]+:/, "") + "../code/bitfield_generated/";
    var path = dir + hashName(code) + ".genjit";
    var file = new File(path, "write", "TEXT");
    if (!file.isopen) throw new Error("could not write " + path);
    var text = genjit(code);
    for (var i = 0; i < text.length; i += 16000) file.writestring(text.substr(i, 16000));
    file.eof = file.position;
    file.close();
    return path;
}

function values() {
    var v = {}, i, o;
    for (i = 0; i < CONTROLS.length; i++) {
        o = patcher.getnamed(CONTROLS[i]);
        if (o) v[CONTROLS[i]] = Number(o.getvalueof());
    }
    return v;
}

// loading a gen resets every Param, so the controls are sent again once it has compiled
function send(path) {
    var keep = values();
    outlet(0, "gen", path);
    if (resend) resend.cancel();
    resend = new Task(function () {
        var k;
        for (k in keep) outlet(0, "param", k, keep[k]);
        if (sizeW > 0) {
            outlet(0, "param", "width", sizeW);
            outlet(0, "param", "height", sizeH);
        }
        outlet(0, "param", "bypass_gate", bypassed);
    }, this);
    resend.schedule(300);
}

function show(src) {
    var made, template;
    try {
        template = readTemplate();
        if (src === NONE) {
            send(writeGen(template));
        } else {
            made = translate(src);
            send(writeGen(typedCodebox(template, made.expr)));
        }
    } catch (e) {
        status(e.message);      // the old picture stays
        return;
    }
    current = src;
    status(src === NONE ? "menu formula" : "typed formula running");
    // as a tagged list, one atom per word: a single symbol with spaces shows quoted and may not be stored
    outlet.apply(this, [2, "formula"].concat(atoms(src)));
}

function atoms(src) {
    return src.split(/\s+/).map(function (w) { return /^\d+$/.test(w) ? Number(w) : w; });
}
function words(list) { return list.join(" ").replace(/"/g, "").replace(/^\s+|\s+$/g, ""); }

// a preset recall sends both the menu and the stored text, in either order: wait, and let a stored formula win
function later(src) {
    if (src !== NONE || wanted === null) wanted = src;
    if (settle) settle.cancel();
    settle = new Task(function () {
        var w = wanted;
        wanted = null;
        if (w !== current) show(w);
    }, this);
    settle.schedule(50);
}

function text() {
    var src = words(arrayfromargs(arguments));
    if (src.length) show(src);
}
function example() {
    var src = words(arrayfromargs(arguments));
    if (!src.length || src === "examples") return;
    outlet.apply(this, [3, "set"].concat(atoms(src)));
    show(src);
}
function menu() { later(NONE); }
function stored() {
    var list = arrayfromargs(arguments), src;
    if (list[0] !== "formula") return;
    src = words(list.slice(1)) || NONE;
    if (src !== current) {
        if (src !== NONE) outlet.apply(this, [3, "set"].concat(atoms(src)));
    }
    later(src);
}
// the builder's render size and bypass messages, kept so they can be sent again
function param(name, v) {
    if (name === "bypass_gate") bypassed = v;
    else if (name === "width") sizeW = v;
    else if (name === "height") sizeH = v;
}
