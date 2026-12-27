// f_brush: the brush menu. Built-in pictures (package/media/brushes), one picked file, or every picture in a folder.
// inlet 0: init, choose <menu index>, path <file or folder>, brush <n> (nth picture, from 0)
// outlet 0: to the menu; outlet 1: importmovie <file>; outlet 2: the chosen path (kept in a pattr); outlet 3: open a file (bang 0) or folder (bang 1) dialog
inlets = 1;
outlets = 4;

var NAMES = ["dot", "ring", "square", "diamond", "cross", "triangle", "bristles", "chalk"];   // menu order
var HEAD = 3;                       // Browse..., Folder..., separator
var files = [];                     // full paths, menu order
var current = "";

function builtins() {
    var f = new File("f_brush_dot.png"), dir = f.foldername, out = [];
    f.close();
    for (var i = 0; i < NAMES.length; i++) out.push(dir + "/f_brush_" + NAMES[i] + ".png");
    return out;
}

function isPicture(name) { return /\.(png|jpe?g|tiff?|gif|bmp)$/i.test(name); }

function listFolder(dir) {
    var f = new Folder(dir), out = [];
    while (!f.end) {
        if (isPicture(f.filename)) out.push(dir.replace(/\/$/, "") + "/" + f.filename);
        f.next();
    }
    f.close();
    return out.sort();
}

function label(path) {
    return path.replace(/.*\//, "").replace(/\.[^.]*$/, "").replace(/^f_brush_/, "");
}

function fill() {
    outlet(0, "clear");
    outlet(0, "append", "Browse...");
    outlet(0, "append", "Folder...");
    outlet(0, "append", "<separator>");
    for (var i = 0; i < files.length; i++) outlet(0, "append", label(files[i]));
}

function load(path) {
    current = path;
    var i = files.indexOf(path);
    if (i >= 0) outlet(0, "set", i + HEAD);
    outlet(1, "importmovie", path);
}

function init() {
    files = builtins();
    fill();
    load(current != "" && isPicture(current) ? current : files[0]);
}

function choose(i) {
    if (i == 0) outlet(3, 0);
    else if (i == 1) outlet(3, 1);
    else if (i >= HEAD && i - HEAD < files.length) { load(files[i - HEAD]); outlet(2, current); }
}

function brush(n) { choose(Math.max(0, Math.min(files.length - 1, Math.floor(n))) + HEAD); }

// a file joins the menu and is loaded; a folder's pictures replace the added ones
function path() {
    var p = arrayfromargs(arguments).join(" ");
    if (p == "" || p == current) return;
    if (isPicture(p)) {
        if (files.indexOf(p) < 0) { files.push(p); fill(); }
        load(p);
    } else {
        var found = listFolder(p);
        if (!found.length) { post("f_brush: no pictures in " + p + "\n"); return; }
        files = builtins().concat(found);
        fill();
        load(found[0]);
    }
    outlet(2, current);
}
