// node firefly_check.js < ops.json : runs package/javascript/f_firefly.js under a tiny Max-js shim and a fake clock.
// ops: {"ops": [["msg", name, args...], ["tick", ms, repeat]], "keep": "bangs" | "all"}. Prints the outlet calls as JSON,
// each as [tick index, outlet, args...]; "bangs" keeps outlets 1 to 9 only. A texture send carries its 8 cells [A,R,G,B].
var fs = require("fs"), vm = require("vm"), path = require("path");
var job = JSON.parse(fs.readFileSync(0, "utf8")), log = [], posts = [], clock = {t: 1000000}, n = 0, mats = {}, serial = 0;
function FakeDate() { this.getTime = function () { return clock.t; }; }
function JitterMatrix() { var cells = []; this.name = "m" + (++serial); mats[this.name] = cells; this.setcell2d = function (x) { cells[x] = Array.prototype.slice.call(arguments, 2); }; }
var ctx = {post: function () { posts.push(Array.prototype.join.call(arguments, " ")); }, arrayfromargs: function (x) { return Array.prototype.slice.call(x); },
  Date: FakeDate, JitterMatrix: JitterMatrix, messagename: "",
  outlet: function () {
    var a = Array.prototype.slice.call(arguments);
    if (job.keep === "bangs" && (a[0] === 0 || a[0] === 10)) return;
    if (a[0] === 0) a.push(JSON.parse(JSON.stringify(mats[a[2]])));
    log.push([n].concat(a));
  }};
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(__dirname, "../../../package/javascript/f_firefly.js"), "utf8"), ctx);
function msg(name, args) { ctx.messagename = name; ctx.anything.apply(ctx, args); }
job.ops.forEach(function (op) {
  if (op[0] === "msg") return msg(op[1], op.slice(2));
  for (var i = 0; i < (op[2] || 1); i++) { clock.t += op[1]; msg("tick", []); n++; }
});
process.stdout.write(JSON.stringify({log: log, posts: posts}));
