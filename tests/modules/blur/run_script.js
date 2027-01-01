// Loads package/javascript/f_blur.js in Node and prints state(width, w, h) for each case given as JSON.
const fs = require("fs"), path = require("path"), vm = require("vm");
const sent = [];
const ctx = { Math: Math, outlet: (o, ...a) => sent.push([o, ...a]) };
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(__dirname, "../../../package/javascript/f_blur.js"), "utf8"), ctx);
const q = JSON.parse(process.argv[2]);
if (q.messages) {
    for (const [name, ...args] of q.messages) { sent.push(["--", name]); vm.runInContext(`${name}(${args.join(",")})`, ctx); }
    console.log(JSON.stringify(sent));
} else {
    console.log(JSON.stringify(q.cases.map(([width, w, h]) => ctx.state(width, w, h))));
}
