// node run_script.js in.bin out.bin < job.json : runs package/javascript/f_stylus.js under a small Max v8 shim and a
// fake clock. job: {"ops": [["strip", ms], ["bypass", ms, 0|1], ["refresh", ms], ["resize", ms]]}; the n-th "strip"
// op reads the n-th strip (1024 x 2 x 4 float32, ARGB) of in.bin. Every slot written is appended to out.bin, left
// then right. Prints {total, log: [[ms, outlet, ...]], writes: [[ms, slot]], size, ms: script time per strip}.
var fs = require("fs"), vm = require("vm"), path = require("path");
var job = JSON.parse(fs.readFileSync(0, "utf8"));
var file = fs.readFileSync(process.argv[2]), strips = new Float32Array(file.buffer.slice(file.byteOffset, file.byteOffset + file.length));
var out = fs.openSync(process.argv[3], "w");
var clock = 0, used = 0, current = null, log = [], writes = [], posts = [], times = [];
var buffer = {frames: 0, channels: 1, data: []};
function Buffer_() {
  this.framecount = function () { return buffer.frames; };
  this.channelcount = function () { return buffer.channels; };
  this.poke = function (ch, at, a) {
    if (at + a.length > buffer.frames || ch > buffer.channels) throw new Error("poke past the end of the buffer~");
    var copy = new Float32Array(a);
    fs.writeSync(out, new Uint8Array(copy.buffer));
    if (ch === 1) writes.push([clock, at / a.length]);
  };
}
function JitterMatrix_() {
  this.planecount = 4; this.type = "float32"; this.dim = [1024, 2];
  this.copymatrixtoarray = function (a) { a.set(current); };
}
var ctx = {jsarguments: ["f_stylus.js", "test_wave"], Buffer: Buffer_, JitterMatrix: JitterMatrix_, Date: {now: function () { return clock; }},
  Math: Math, Float32Array: Float32Array, Float64Array: Float64Array, Uint32Array: Uint32Array,
  post: function () { posts.push(Array.prototype.join.call(arguments, " ")); },
  outlet: function () {
    var a = Array.prototype.slice.call(arguments);
    if (a[0] === 1 && a[1] === "sizeinsamps") { buffer.frames = a[2]; buffer.channels = a[3]; }
    log.push([clock].concat(a));
  }};
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(__dirname, "../../../package/javascript/f_stylus.js"), "utf8"), ctx);
job.ops.forEach(function (op) {
  clock = op[1];
  if (op[0] === "strip") {
    current = strips.subarray(used * 8192, (used + 1) * 8192); used++;
    var t = process.hrtime.bigint(); ctx.jit_matrix("strip");
    times.push(Number(process.hrtime.bigint() - t) / 1e6);
  } else if (op[0] === "bypass") ctx.bypass(op[2]);
  else if (op[0] === "refresh") ctx.refresh();
  else if (op[0] === "resize") buffer.frames = 0;                 // as if the buffer~ had lost its size
});
fs.closeSync(out);
process.stdout.write(JSON.stringify({total: vm.runInContext("TOTAL", ctx), log: log, writes: writes, size: [buffer.frames, buffer.channels], posts: posts, ms: times}));
