// Runs the band editor of a built f_hue_processor.maxpat: its own patchcords, param_connect bindings and
// scripts, with stand-ins for live.numbox, attrui and the pix. Not Max: message order and the live objects'
// behavior are modeled. Usage: node hue_band_sim.js <patcher> <javascript folder> <steps as JSON>
// Steps: ["load"] | ["type", "hue_lower", 40] | ["drag", from_deg, to_deg]. Prints the state after each step.
const fs = require("fs"), vm = require("vm"), path = require("path");
const [, , patch, jsdir, stepsArg] = process.argv;
const doc = JSON.parse(fs.readFileSync(patch, "utf8")).patcher;
const boxes = {}, pix = {}, value = {}, ctx = {};
doc.boxes.forEach(b => { boxes[b.box.id] = b.box; });
const cords = doc.lines.map(l => l.patchline);
let depth = 0;

function send(id, out, v) {
    if (++depth > 200) throw new Error("message loop");
    cords.filter(c => c.source[0] === id && c.source[1] === out)
        .sort((a, b) => boxes[b.destination[0]].patching_rect[0] - boxes[a.destination[0]].patching_rect[0])
        .forEach(c => receive(c.destination[0], c.destination[1], v));
    depth--;
}
function receive(id, inl, v) {
    const b = boxes[id];
    if (b.maxclass === "live.numbox") {
        const p = b.saved_attribute_attributes.valueof;
        v = Math.min(Math.max(v, p.parameter_mmin || 0), p.parameter_mmax);
        value[id] = v;
        if (b.param_connect) pix[b.param_connect.split("::")[1]] = v;
        send(id, 0, v);
    } else if (b.maxclass === "attrui") {
        pix[b.attr] = v;
    } else if (ctx[id]) {
        ctx[id].inlet = inl;
        ctx[id].msg_float(v);
    }
}
for (const id in boxes) {
    const b = boxes[id];
    const f = /hue_r(slider|ange)\.js/.exec(b.filename || b.text || "");
    if (!f) continue;
    const r = b.presentation_rect || [0, 0, 100, 20];
    ctx[id] = vm.createContext({
        Math, inlet: 0, setinletassist() {}, setoutletassist() {},
        outlet: (o, v) => send(id, o, v), box: { rect: [0, 0, r[2], r[3]] },
        mgraphics: { init() {}, redraw() {} }
    });
    vm.runInContext(fs.readFileSync(path.join(jsdir, f[0]), "utf8"), ctx[id]);
}
const named = n => Object.keys(boxes).find(i => boxes[i].varname === n && boxes[i].maxclass === "live.numbox");
const strip = ctx[Object.keys(ctx).find(i => boxes[i].maxclass === "jsui")];
const out = JSON.parse(stepsArg).map(([op, a, b]) => {
    if (op === "load") Object.keys(boxes).forEach(i => {
        const p = ((boxes[i].saved_attribute_attributes || {}).valueof) || {};
        if (boxes[i].maxclass === "live.numbox" && p.parameter_initial_enable) receive(i, 0, p.parameter_initial[0]);
    });
    if (op === "type") receive(named(a), 0, b);
    if (op === "drag") {
        const w = strip.box.rect[2];
        strip.onclick(a / 360 * w, 5); strip.ondrag(b / 360 * w, 5); strip.onmouseup();
    }
    return { pix: { ...pix }, strip: [strip.low, strip.high], boxes: [value[named("hue_lower")], value[named("hue_upper")]] };
});
console.log(JSON.stringify(out));
