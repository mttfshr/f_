// Lines for test B from the unmodified growth step, full-white picture: 60 consecutive steps once the count reaches the goal
"use strict";
const { make, step, crossings, BASE } = require("./grow.js"), fs = require("fs");
const out = {};
for (const goal of [500, 1500, 3000]) {
    const g = make({ ...BASE, R: 36, L: 12, rate: 0.03, seed: 1, cap: goal + 100 }); let k = 0;
    while (g.n < goal - 60 && k++ < 20000) step(g);
    const frames = [];
    for (let i = 0; i < 60; i++) { step(g); if (crossings(g)) throw "crossing"; frames.push([Array.from(g.X.subarray(0, g.n)), Array.from(g.Y.subarray(0, g.n))]); }
    console.log(goal, "reached", frames[0][0].length, "to", g.n, "after", k, "steps");
    out[goal] = frames;
}
fs.writeFileSync(__dirname + "/b_lines.json", JSON.stringify(out));
