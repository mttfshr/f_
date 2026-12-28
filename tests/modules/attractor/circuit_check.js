// node circuit_check.js job.json out.bin : runs src/f_attractor/codebox_circuit.gen outside Max, by rewriting its GenExpr as JavaScript.
// Only what that codebox uses is rewritten: Param, History, Data, Buffer, functions with several returns, peek, poke, switch and the math names.
// Every variable is declared in its own function, as GenExpr scopes them. What gen~ itself does with it is NOT covered.
// job: {"float32": bool, "tab": [5 channels], "st": [5 channels], "pic": [samples], "ops": [["param", name, v], ["history", name, v], ["run", n]]}
var fs = require("fs"), path = require("path");
var job = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
var src = fs.readFileSync(path.join(__dirname, "../../../src/f_attractor/codebox_circuit.gen"), "utf8").replace(/\/\/[^\n]*/g, "");

var decl = {Param: [], History: [], Data: [], Buffer: []};
src = src.replace(/^(Param|History|Data|Buffer) (\w+)(?:\(([^)]*)\))?;\n/gm, function (_, kind, name, v) { decl[kind].push([name, v]); return ""; });
var funcs = [];
src = src.replace(/^(\w+)\(([^)]*)\) \{\n([\s\S]*?)^\}\n/gm, function (_, name, args, body) { funcs.push([name, args, body]); return ""; });
var globals = decl.Param.concat(decl.History).map(function (d) { return d[0]; });
function js(body) {
  return body.replace(/^(\s*)(\w+(?:, \w+)+) = /gm, "$1[$2] = ").replace(/return ([^;]+);/g, function (_, list) {
    var parts = [], depth = 0, start = 0;
    for (var i = 0; i <= list.length; i++) {
      if (list[i] === "(") depth++;
      if (list[i] === ")") depth--;
      if (i === list.length || (list[i] === "," && !depth)) { parts.push(list.slice(start, i)); start = i + 1; }
    }
    return "return [" + parts.join(",") + "];";
  }).replace(/\bswitch\(/g, "sw(");
}
function locals(body, skip) {
  var seen = {}, m, re = /(?:^|[;{(]\s*)\[?((?:\w+, )*\w+)\]? (?:\+)?=(?!=)/gm;
  while ((m = re.exec(body))) m[1].split(", ").forEach(function (n) { if (skip.indexOf(n) < 0) seen[n] = 1; });
  return Object.keys(seen);
}
var code = "var twopi = 2 * Math.PI, halfpi = Math.PI / 2, sqrt2 = Math.SQRT2, samplerate = 48000;\n" +
  "var abs = Math.abs, min = Math.min, max = Math.max, floor = Math.floor, sin = Math.sin, cos = Math.cos, exp = Math.exp, sqrt = Math.sqrt, pow = Math.pow;\n" +
  "function clamp(x, a, b) { return min(max(x, a), b); }\nfunction mod(a, b) { return a % b; }\nfunction sw(c, a, b) { return c ? a : b; }\n" +
  "function peek(b, i, c) { var d = Array.isArray(b) ? b[c || 0] : b; i = floor(i); return i >= 0 && i < d.length ? d[i] : 0; }\nfunction poke(b, v, i) { b[floor(i)] = v; }\n";
decl.Param.concat(decl.History).forEach(function (d) { code += "var " + d[0] + " = " + d[1] + ";\n"; });
decl.Data.forEach(function (d) { code += "var " + d[0] + " = new Float64Array(" + d[1] + ");\n"; });
funcs.forEach(function (f) {
  var args = f[1].split(", "), body = js(f[2]), l = locals(body, args);
  code += "function " + f[0] + "(" + f[1] + ") {\n" + (l.length ? "var " + l.join(", ") + ";\n" : "") + body + "}\n";
});
var main = js(src), own = locals(main, globals.concat(decl.Data.map(function (d) { return d[0]; })));
code += "function step(o) {\nvar in1 = 0, " + own.join(", ") + ";\n" + main.replace(/^out(\d) = /gm, "o[$1 - 1] = ") + "}\n";
code += "return {step: step, set: function (name, v) { eval(name + ' = v'); }, names: " + JSON.stringify(globals.concat(own)) + "};";

var Arr = job.float32 ? Float32Array : Float64Array, list = function (c) { return c.map(function (a) { return Arr.from(a); }); };
var unit = new Function("att_tab", "att_st", "att_pic", code)(list(job.tab), list(job.st), Arr.from(job.pic));
var total = 0;
job.ops.forEach(function (op) { if (op[0] === "run") total += op[1]; });
var out = new Float64Array(total * 5), o = [0, 0, 0, 0, 0], at = 0;
job.ops.forEach(function (op) {
  if (op[0] !== "run") {
    if (unit.names.indexOf(op[1]) < 0) throw new Error("no such name: " + op[1]);
    return unit.set(op[1], op[2] === "nan" ? NaN : op[2]);
  }
  for (var i = 0; i < op[1]; i++) { unit.step(o); for (var c = 0; c < 5; c++) out[at * 5 + c] = o[c]; at++; }
});
fs.writeFileSync(process.argv[3], Buffer.from(out.buffer));
