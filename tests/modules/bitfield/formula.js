// Node side of the typed-formula tests: loads the package translator.
//   node formula.js code "<formula>"   -> the codebox the module would load
//   node formula.js check              -> translated expressions against plain integer math
const fs = require('fs'), vm = require('vm'), path = require('path');
const pkg = path.join(__dirname, '../../../package/javascript');
const ctx = { Error: Error };
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(pkg, 'f_bitfield_formula.js'), 'utf8'), ctx);
const template = fs.readFileSync(path.join(pkg, 'f_bitfield_codebox.gen'), 'utf8');

if (process.argv[2] === 'code') {
    process.stdout.write(ctx.typedCodebox(template, ctx.translate(process.argv[3]).expr));
    process.exit(0);
}

const prelude = "var mod=(a,b)=>a-b*Math.floor(a/b),floor=Math.floor,pow=Math.pow,abs=Math.abs,max=Math.max," +
    "clamp=(v,a,b)=>Math.min(Math.max(v,a),b),sw=(c,a,b)=>c?a:b;";
function compile(expr) {      // runs the emitted helper functions and expression themselves
    const code = ctx.typedCodebox(template, expr);
    const funcs = code.match(/^bt_\w+\([^)]*\) \{[\s\S]*?^\}/gm).join('\n')
        .replace(/^(bt_\w+\()/gm, 'function $1').replace(/switch\(/g, 'sw(');
    const e = code.match(/^v = mod\((.*), 256\);$/m)[1];
    const z = (code.match(/^z_ctr = .*;$/m) || [''])[0];
    return new Function('xi', 'yi', 't_ctr', 'steps', prelude + funcs + "\n" + z + "\nreturn mod(" + e + ",256);");
}
// [formula as typed, the same thing in plain integer JavaScript (D = divide, M = remainder)]
const FORMS = [
    ["x ^ y", "x^y"], ["(x^y)+f", "(x^y)+f"], ["(x*y)>>4", "(x*y)>>4"],
    ["(x*x+y*y)>>(6+f%4)", "(x*x+y*y)>>(6+M(f,4))"], ["(x+f)&(y-f)", "(x+f)&(y-f)"], ["t&t>>8", "t&t>>8"],
    ["(x%32)*(y%32)+f", "M(x,32)*M(y,32)+f"], ["(x|y)%37*7", "M(x|y,37)*7"], ["t*(5&t>>10)", "t*(5&t>>10)"],
    ["x/(y+1)", "D(x,y+1)"], ["~x&y", "~x&y"], ["-x+y", "-x+y"], ["x<<3^y", "x<<3^y"], ["(x>y)*255", "(x>y)*255"],
    ["t*t>>8", "t*t>>8"], ["x/0+y%0", "D(x,0)+M(y,0)"], ["t>>4|t<<2", "t>>4|t<<2"],
    ["z", "Z"], ["(z>>8)+f", "(Z>>8)+f"], ["z&z>>5", "Z&Z>>5"],
    ["(x==y)+(x!=y)*7", "(x==y)+(x!=y)*7"], ["0xff&t*5>>7", "0xff&t*5>>7"],
];
let seed = 1;
const rand = n => (seed = (seed * 48271) % 2147483647) % n;
let wrong = 0, total = 0;
for (const [typed, plain] of FORMS) {
    const fn = compile(ctx.translate(typed).expr);
    const ref = new Function('x', 'y', 't', 'f', 'Z',
        "const D=(a,b)=>b?Math.floor(a/b):0,M=(a,b)=>b?a-b*Math.floor(a/b):0;return " + plain);
    for (let i = 0; i < 2000; i++) {
        const x = rand(256), y = rand(256), f = rand(100), t = (y * 256 + x + f * 256) % 65536;
        let Z = 0;
        for (let k = 0; k < 9; k++) Z += (((x >> k) & 1) + 2 * ((y >> k) & 1)) * 4 ** k;
        const want = ((Number(ref(x, y, t, f, Z)) % 256) + 256) % 256;
        total++;
        if (fn(x, y, t, f) !== want) wrong++;
    }
}
const bad = ["x +", "x $ y", "(x", "w", "x y", "99999999"].filter(s => {
    try { ctx.translate(s); return true; } catch (e) { return false; }
});
console.log(JSON.stringify({ total: total, wrong: wrong, accepted_bad: bad.length }));
