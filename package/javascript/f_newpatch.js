// New untitled patch with the Vsynth module menu, the f_ menu bar, a render, an output
// (corner pins), Vsynth presets and its pattrstorage. Opened from the f_Launch
// "New patch" button. Modelled on Vsynth's vs_newpatch.js and its
// "2. Synth Default Patch" clipping.

autowatch = 0;

function add(target, file, varname, x, y, w, h) {
    var obj = target.newobject("bpatcher");
    obj.rect = [x, y, x + w, y + h]; // Max js rects are left, top, right, bottom
    obj.message("bgmode", 1);
    obj.message("border", 1);
    obj.replace(file);
    obj.varname = varname;
    return obj;
}

function bang() {
    var p = new Patcher(60, 80, 1065, 780);
    p.message("title", "f_ Default");
    p.message("gridonopen", 1);

    add(p, "vs_modules.maxpat", "vs_modules", 8, 10, 79, 316);
    // the bar across the top; it opens downward over the patch, so it has no border and modules go under it
    add(p, "f_menubar.maxpat", "f_menubar", 95, 10, 780, 30).message("border", 0);
    add(p, "vs_output.maxpat", "vs_output", 269, 520, 158, 23);
    add(p, "vs_render.maxpat", "vs_render", 695, 520, 97, 147);
    var presets = add(p, "vsc_presets.maxpat", "vs_presets", 800, 520, 170, 145);

    // The name "Vsynth" is what Vsynth's preset modules expect.
    var storage = p.newdefault(800, 675, "pattrstorage", "Vsynth", "@greedy", 1, "@changemode", 1);
    storage.varname = "Vsynth";
    storage.hidden = 1;
    p.connect(presets, 0, storage, 0);

    p.locked = 1;
    p.front();
}
