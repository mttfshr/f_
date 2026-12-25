// Runs package/javascript/f_soap.js in Node with a stand-in for outlet(), the clock and Math.random.  Called by test_soap.py:
//   node run_script.js '<json job>'
// job: aspect, frames: [ms since the last frame, ...], at: {frame: [[message, ...args], ...]} (sent before that frame), rnd: the random numbers, in order.
// Prints { grid: [[w, h], ...], frames: [ {outlet: {param: value}} , ...] }.
const fs = require("fs"), vm = require("vm"), path = require("path");
const JS = path.join(__dirname, "../../../package/javascript/f_soap.js");
const q = JSON.parse(process.argv[2]), clock = { t: 5000 }, res = { grid: [], frames: [] };
let used = 0, now = null;
const box = { Date: { now: () => clock.t }, outlet: (o, ...a) => {
    if (a[0] === "grid") { res.grid.push(a.slice(1)); return; }
    if (a[0] !== "param" || a.length !== 3 || !Number.isFinite(a[2])) throw Error("odd message: " + [o, ...a]);
    if (now[o] && a[1] in now[o]) throw Error("sent twice in a frame: " + a[1]);
    (now[o] = now[o] || {})[a[1]] = a[2];
} };
vm.createContext(box);
vm.runInContext("Math", box).random = () => q.rnd[used++ % q.rnd.length];
vm.runInContext(fs.readFileSync(JS, "utf8"), box, { filename: "f_soap.js" });
box.dim(Math.round(1080 * q.aspect), 1080);
q.frames.forEach((ms, i) => {
    clock.t += ms;
    for (const [name, ...a] of (q.at || {})[i] || []) box[name](...a);
    now = {}; box.bang(); res.frames.push(now);
});
console.log(JSON.stringify(res));
