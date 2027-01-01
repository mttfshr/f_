// f_blur.js (v8) -- sets the stages of f_blur: how many halvings a Width needs, which gates pass the texture on, each
// stage's size and the Params that go with it. Runs when a message arrives, not per frame. .specify/stable/f_blur/plan.md
//
// In:  dim W H (from `r dim`), width v (sigma as a share of the frame height).
// Out: 0-6 the gates after the source and after halvings 1-6; 7-13 halvings 1-7; 14 blur across; 15 blur down;
//      16 the last stage.
autowatch = 1;
inlets = 1;
outlets = 17;

const LEVELS = 7, MARGIN = 15, SIGMA_LOW = 2, SIGMA_MAX = 512;
const GATES = 0, DOWN = 7, BLURH = 14, BLURV = 15, LAST = 16;

// ---- math: no Max calls below this line until "Max side" (tests/modules/blur/test_blur_js.py runs these in Node) ----

// the mirror's `plan`, with the sigma capped where seven halvings end
function plan(width, height) {
    const sigma = Math.min(Math.max(width, 0) * height, SIGMA_MAX);
    let levels = 0;
    while (levels < LEVELS && sigma >= SIGMA_LOW * Math.pow(2, levels + 1)) levels++;
    if (!levels) return { levels: 0, sigma: sigma };
    const f = Math.pow(2, levels);
    return { levels: levels, sigma: Math.sqrt(sigma * sigma - (f * f - 1) / 4 - f * f / 3) / f };
}

function size(n, level, levels) {
    return Math.ceil(n / Math.pow(2, level)) + MARGIN * Math.pow(2, levels - level);
}

// gates: one int for each of the seven; stages: {out, dim, params} for each stage that renders
function state(width, w, h) {
    const p = plan(width, h), L = p.levels, gates = [L > 0 ? 1 : 2], stages = [];
    for (let k = 1; k < LEVELS; k++) gates.push(k < L ? 1 : k === L ? 2 : 0);
    let tw = w, th = h;
    for (let k = 1; k <= L; k++) {
        const dw = size(w, k, L), dh = size(h, k, L);
        stages.push({ out: DOWN + k - 1, dim: [dw, dh], params: [["src_w", tw], ["src_h", th], ["dst_w", dw], ["dst_h", dh]] });
        tw = dw;
        th = dh;
    }
    for (const [out, vertical] of [[BLURH, 0], [BLURV, 1]])
        stages.push({ out: out, dim: [tw, th], params: [["tex_w", tw], ["tex_h", th], ["sigma", p.sigma], ["vertical", vertical]] });
    stages.push({ out: LAST, dim: [w, h], params: [["tex_w", tw], ["tex_h", th], ["ren_w", w], ["ren_h", h], ["level", L]] });
    return { levels: L, gates: gates, stages: stages };
}

// ---- Max side -------------------------------------------------------------------------------------------------------

let frame = null, spread = 0.02;
const dims = {};          // outlet -> the size last sent, so a stage is resized only when its size changes

function send() {
    if (!frame) return;
    const s = state(spread, frame[0], frame[1]);
    s.gates.forEach((v, k) => outlet(GATES + k, v));
    for (const st of s.stages) {
        const key = st.dim.join(" ");
        if (dims[st.out] !== key) {
            dims[st.out] = key;
            outlet(st.out, "dim", st.dim[0], st.dim[1]);
        }
        for (const [name, v] of st.params) outlet(st.out, "param", name, v);
    }
}

function dim(w, h) {
    if (w < 1 || h < 1) return;
    frame = [w, h];
    send();
}

function width(v) {
    spread = v;
    send();
}
