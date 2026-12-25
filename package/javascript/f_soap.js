// f_soap.js (v8) -- the clocks and hands of f_soap: how old each of four holes is, pushes added up between frames, where down is, the frame's
// length.  It sends numbers only and draws nothing.  .specify/stable/f_soap/plan.md (P-6)
//
// In:  bang (once per frame, before the film is drawn); dim W H (the render size: only its shape counts); the controls tilt (degrees), heal
//      (seconds a hole takes to close), pushsize (radius, in long sides); places x y run 0 to 1 from the top left: pop x y;
//      push x y dx dy, dx dy how far the hand moved (1 = the frame's width or height); restart
// Out: every message is `param <name> <value>`, every frame, so a stage that was rebuilt catches up by itself
//      0 to carry: frame_dt, grav_x, grav_y, film_restart, push_size, and four pushes push_xa push_ya push_ua push_va, ..b, ..c, ..d
//      1 to spec: frame_dt
//      2 to hole: frame_dt, film_restart, age_a .. age_d (seconds since the pop; -1 on the frame of the pop), hole_xa hole_ya .. hole_yd (long
//        sides), ring_a .. ring_d (16, or 0 where there is no hole to read), close_speed, hole_life, ring_turn
//      3 to film: frame_dt, film_restart, age_a .. age_d, grav_x, grav_y, feed_clock, start_seed
//      5 to wall: grav_x, grav_y
//      4 on every new shape: grid W H MW MH, the flow's cells (long side 256) and the waves kept each way; the film has twice the cells each way
//
// Its Python twin is Clock in tests/modules/soap/soap_mirror.py.
autowatch = 1;
inlets = 1;
outlets = 6;

const LONG = 256, MODES = 128, HOLES = 4, SPOTS = 4;
const SLOWEST = 1 / 30;                              // a frame counts as at most this
const OPEN = 0.5, CLOSE = 0.077, LIFE = 1.6;         // seconds of opening; closing speed at Heal 1; when a hole counts as gone, in Heals
const PUSH_GAIN = 10;                                // speed given for a move of one long side
const PUSH_RATE = 120;                               // most speed given in a second; the rest of a hard push waits for the next frames
const PUSH_MOST = 10;                                // most that can wait in one spot
const CLOCK_WRAP = 200 * Math.PI;                    // the feed's sines all repeat after this many seconds
const NEVER = 1e4, WARM = 0.5;                       // seconds of fresh film after a load or a new shape, while the stages compile
const LETTER = ["a", "b", "c", "d"];

// ---- math: no Max calls below this line until "Max side" ----

function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)); }

function makeHands(rnd) {
    const ages = [NEVER, NEVER, NEVER, NEVER], hx = [0, 0, 0, 0], hy = [0, 0, 0, 0];
    let next = 0, spots = [], clock = 0, seed = 0;

    function nearest(x, y) {
        let best = null, d = Infinity;
        for (const s of spots) { const e = Math.hypot(s.x - x, s.y - y); if (e < d) { d = e; best = s; } }
        return { best, d };
    }
    function join(s, x, y, u, v) {                   // the harder push decides more of the place
        const m0 = Math.hypot(s.u, s.v), m1 = Math.hypot(u, v), f = m0 + m1 > 0 ? m1 / (m0 + m1) : 0;
        s.x += f * (x - s.x); s.y += f * (y - s.y); s.u += u; s.v += v;
        const k = Math.min(1, PUSH_MOST / Math.max(Math.hypot(s.u, s.v), 1e-9));
        s.u *= k; s.v *= k;
    }
    return {
        fresh() { ages.fill(NEVER); spots = []; clock = rnd() * CLOCK_WRAP; seed = rnd() * 100; },
        pop(x, y) { ages[next] = -1; hx[next] = x; hy[next] = y; next = (next + 1) % HOLES; },
        push(x, y, u, v, radius) {
            const { best, d } = nearest(x, y);
            if (!best || (d > radius && spots.length < SPOTS)) spots.push({ x, y, u, v }); else join(best, x, y, u, v);
        },
        // The numbers of this frame; then everything is moved on by it.  A rounding crumb must not stay behind: it would hold one of the four spots
        frame(dt) {
            const out = { dt, ages: ages.slice(), hx: hx.slice(), hy: hy.slice(), turn: rnd() * Math.PI / 8, clock, seed, spots: [] }, left = [];
            for (const s of spots) {
                const k = Math.min(1, PUSH_RATE * dt / Math.max(Math.hypot(s.u, s.v), 1e-9));
                out.spots.push([s.x, s.y, s.u * k, s.v * k]);
                if (k < 1 - 1e-9) left.push({ x: s.x, y: s.y, u: s.u * (1 - k), v: s.v * (1 - k) });
            }
            spots = left;
            for (let i = 0; i < HOLES; i++) ages[i] = ages[i] < 0 ? 0 : Math.min(ages[i] + dt, NEVER);
            clock = (clock + dt) % CLOCK_WRAP;
            return out;
        }
    };
}

// ---- Max side ----

const p = { tilt: 0, heal: 3, pushsize: 0.03 };
const hands = makeHands(() => Math.random());
let W = 256, H = 144, last = 0, warm = WARM, again = true;
hands.fresh();

function numbers(a) { a = a.map(Number); return a.every(isFinite) ? a : null; }
function limit(name, v, lo, hi) { v = Number(v); if (isFinite(v)) p[name] = clamp(v, lo, hi); }
function tilt(v) { v = Number(v); if (isFinite(v)) p.tilt = v % 360; }
function heal(v) { limit("heal", v, 0.25, 30); }
function pushsize(v) { limit("pushsize", v, 0.005, 0.5); }

function dim(w, h) {                                 // a new shape starts a fresh film, a new size does not
    const a = clamp(w / h, 0.25, 4);
    if (!(a > 0)) return;
    const gw = a >= 1 ? LONG : Math.round(LONG * a), gh = a >= 1 ? Math.round(LONG / a) : LONG;
    if (gw === W && gh === H && last) return;
    if (gw !== W || gh !== H) { hands.fresh(); warm = WARM; }
    W = gw; H = gh;
    outlet(4, "grid", W, H, Math.ceil(W * MODES / LONG), Math.ceil(H * MODES / LONG));
}
function pop(x, y) {
    const a = numbers([x, y]);
    if (a) hands.pop(clamp(a[0], 0, 1) * W / LONG, clamp(a[1], 0, 1) * H / LONG);
}
function push(x, y, dx, dy) {
    const a = numbers([x, y, dx, dy]);
    if (a) hands.push(clamp(a[0], 0, 1) * W / LONG, clamp(a[1], 0, 1) * H / LONG, PUSH_GAIN * clamp(a[2], -1, 1) * W / LONG, PUSH_GAIN * clamp(a[3], -1, 1) * H / LONG, p.pushsize);
}
function restart() { hands.fresh(); again = true; }

function send(o, name, v) { outlet(o, "param", name, v); }

function bang() {
    const now = Date.now(), dt = last ? clamp((now - last) / 1000, 0, SLOWEST) : 1 / 60;
    last = now;
    const n = hands.frame(dt), g = p.tilt * Math.PI / 180, gx = Math.sin(g), gy = Math.cos(g), start = again || warm > 0 ? 1 : 0;
    warm -= dt; again = false;
    for (let o = 0; o < 4; o++) send(o, "frame_dt", dt);
    for (const o of [0, 2, 3]) send(o, "film_restart", start);
    for (const o of [0, 3, 5]) { send(o, "grav_x", gx); send(o, "grav_y", gy); }
    send(0, "push_size", p.pushsize);
    for (let i = 0; i < SPOTS; i++) sendSpot(LETTER[i], n.spots[i] || [0, 0, 0, 0]);
    for (let i = 0; i < HOLES; i++) sendHole(LETTER[i], n.ages[i], n.hx[i], n.hy[i]);
    send(2, "close_speed", CLOSE / p.heal);
    send(2, "hole_life", OPEN + LIFE * p.heal);
    send(2, "ring_turn", n.turn);
    send(3, "feed_clock", n.clock);
    send(3, "start_seed", n.seed);
}
function sendSpot(c, s) { send(0, "push_x" + c, s[0]); send(0, "push_y" + c, s[1]); send(0, "push_u" + c, s[2]); send(0, "push_v" + c, s[3]); }
function sendHole(c, age, x, y) { send(2, "age_" + c, age); send(3, "age_" + c, age); send(2, "hole_x" + c, x); send(2, "hole_y" + c, y); send(2, "ring_" + c, age >= 0 && age <= OPEN + LIFE * p.heal ? 16 : 0); }
