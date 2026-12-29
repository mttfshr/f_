// Used by the lesson patches. A lesson holds no vs_render of its own, because a
// second one anywhere in Max gets its own window and costs frames. After loading,
// the lesson sends "check": a Render that is already running is left alone, one
// that is switched off is switched on, and if there is none the Vsynth launcher
// is opened to provide it.
autowatch = 0;
outlets = 1; // to pcontrol

var draws = 0;

// each "r draw" bang while the lesson waits to check
function bang() {
    draws++;
}

function isRender(p) {
    return /^vs_render(\.maxpat)?$/.test(String(p.name)) || /\/vs_render\.maxpat$/.test(String(p.filepath));
}
isRender.local = 1;

function findRender(p, depth) {
    if (isRender(p)) return p;
    for (var o = p.firstobject; o; o = o.nextobject) {
        var s = o.subpatcher ? o.subpatcher() : null;
        if (s && depth < 8) {
            var hit = findRender(s, depth + 1);
            if (hit) return hit;
        }
    }
    return null;
}
findRender.local = 1;

// The window list can miss windows, so it is only used for a Render that is
// switched off. The front window can also be null while a patch is loading.
function findOpenRender(own) {
    var starts = [max.frontpatcher ? max.frontpatcher.wind : null, own.wind];
    for (var k = 0; k < starts.length; k++) {
        var w = starts[k];
        for (var i = 0; w && i < 200; i++, w = w.next) {
            var p = w.assoc;
            if (p && p.firstobject !== undefined) {
                var hit = findRender(p, 0);
                if (hit) return hit;
            }
        }
    }
    return null;
}
findOpenRender.local = 1;

function check() {
    if (draws > 0) return;
    var render = findOpenRender(this.patcher);
    if (render) {
        var on = render.getnamed("live.text[1]"); // the ON button in vs_render
        if (on && Number(on.getvalueof()) === 0) on.message("int", 1);
        return;
    }
    outlet(0, "loadunique", "Vsynth Launch.maxpat");
    this.patcher.wind.bringtofront();
}
