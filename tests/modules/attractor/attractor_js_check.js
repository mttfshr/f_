// node attractor_js_check.js < job.json : runs package/javascript/f_attractor.js under a tiny Max-js shim.
// job: {"ops": [["msg", name, args...], ["audio", [left], [right]], ["picture", [128*72 values]], ["bang"]]}
// Prints {"buffers": {name: [channels]}, "log": [[outlet, args...]], "frames": [{"v": [...], "c": [...]}], "posts": []}
var fs = require("fs"), vm = require("vm"), path = require("path");
var job = JSON.parse(fs.readFileSync(0, "utf8")), log = [], frames = [], posts = [], buffers = {}, mats = {}, serial = 0, clock = 1000000, held = {};
function FakeDate() { this.getTime = function () { return clock; }; }
function FakeBuffer(name) {
  var b = buffers[name] || (buffers[name] = []);
  this.send = function (msg, n) { if (msg === "sizeinsamps") b.size = n; };
  this.poke = function (ch, at, a) { var c = b[ch - 1] || (b[ch - 1] = []); for (var i = 0; i < a.length; i++) c[at + i] = a[i]; };
}
function JitterMatrix(a) {
  if (typeof a === "string") return mats[a];
  var self = this; this.name = "m" + (++serial); this.data = [];
  this.copyarraytomatrix = function (x) { self.data = Array.from(x); };
  mats[this.name] = this;
}
function give(planecount, dim, values) {
  var m = {name: "in" + (++serial), planecount: planecount, dim: dim, copymatrixtoarray: function (a) { a.set(values); }};
  mats[m.name] = m; return m.name;
}
function File(name) {
  var p = path.join(__dirname, "../../../package/javascript", name), text = fs.existsSync(p) ? fs.readFileSync(p, "utf8") : null;
  this.isopen = text !== null; this.position = 0; this.eof = text === null ? 0 : text.length; this.close = function () {};
  this.readstring = function (n) { var s = text.slice(this.position, this.position + n); this.position += s.length; return s; };
}
var ctx = {post: function () { posts.push(Array.prototype.join.call(arguments, " ")); }, arrayfromargs: function (x) { return Array.prototype.slice.call(x); },
  Date: FakeDate, JitterMatrix: JitterMatrix, Buffer: FakeBuffer, File: File, messagename: "", jsarguments: ["f_attractor.js", "i7"],
  outlet: function () {
    var a = Array.prototype.slice.call(arguments);
    if (a[0] <= 1) { held[a[0]] = mats[a[2]].data; if (a[0] === 0) frames.push({v: held[0], c: held[1]}); return; }
    log.push(a);
  }};
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(__dirname, "../../../package/javascript/f_attractor.js"), "utf8"), ctx);
function msg(name, args) { if (ctx[name] && name === "bypass") return ctx.bypass(args[0]); ctx.messagename = name; ctx.anything.apply(ctx, args); }
job.ops.forEach(function (op) {
  if (op[0] === "msg") return msg(op[1], op.slice(2));
  if (op[0] === "audio") { var x = new Float32Array(op[1].length * 2); for (var i = 0; i < op[1].length; i++) { x[i * 2] = op[1][i]; x[i * 2 + 1] = op[2][i]; } return msg("aud", ["jit_matrix", give(2, op[1].length, x)]); }
  if (op[0] === "picture") { var y = new Float32Array(op[1].length * 4); for (var j = 0; j < op[1].length; j++) y[j * 4 + 1] = op[1][j]; return msg("pic", ["jit_matrix", give(4, [128, 72], y)]); }
  clock += 17; ctx.bang();
});
process.stdout.write(JSON.stringify({buffers: buffers, log: log, frames: frames, posts: posts}));
