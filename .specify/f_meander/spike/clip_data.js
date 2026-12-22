// Steps 1200 to 3000, every second step (real time at 30 fps), plus the picture at 1/20 size. node clip_data.js <picture>
const { make, step, BASE } = require("./grow.js"), { PICS } = require("./breathe.js"), n = process.argv[2], pic = PICS[n], F = [];
const g = make({ ...BASE, R: 36, L: 12, rate: 0.03, shrink: 0.05, cap: 6000, map: pic, seed: 1 });
for (let i = 1; i <= 3000; i++) { step(g); if (i > 1200 && i % 2 === 0) { const m = []; for (let y = 10; y < 720; y += 20) for (let x = 10; x < 1280; x += 20) m.push(Math.round(70 * pic(x, y, i)));
    F.push({ x: Array.from(g.X.subarray(0, g.n), v => +v.toFixed(1)), y: Array.from(g.Y.subarray(0, g.n), v => +v.toFixed(1)), m }); } }
require("fs").writeFileSync(`${__dirname}/clip_${n}.json`, JSON.stringify(F));
