// f_timemap_ring.js -- the 121-frame store (up to 120 frames back) of f_timemap, a 3D texture written one slice per incoming frame
// (the write side follows Jitter Tools' jit.fx.tp.delay).  Argument: the GL context.
// Inlet 0: the picture, plus `freeze 0|1` and `reset`.  Inlet 1: the time map.
// Outlets: 0 the ring texture, 1 `head written`, 2 the map as a rectangle=0 texture (the shader reads it
// with 0..1 coordinates; jit.fx.tp.warp copies its map the same way).
autowatch = 1;
inlets = 2;
outlets = 3;

var ctx = jsarguments.length > 1 ? jsarguments[1] : "vsynth";
var N = 121;
var count = 0, frozen = 0;
var ring = null, texIn = null, texMap = null;

function freeze(v) { frozen = v ? 1 : 0; }

// With frozen on, the next incoming frame redraws and shows black (written 0) until unfrozen.
function reset() { count = 0; }

function setup() {
    ring = new JitterObject("jit.gl.texture", ctx);
    ring.rectangle = 0;
    ring.type = "char";          // 8 bits whatever the source is: 121 frames at 1080p is about 1 GB
    ring.dim = [1, 1, 1];
    texIn = new JitterObject("jit.gl.texture", ctx);
    texIn.rectangle = 0;
    texMap = new JitterObject("jit.gl.texture", ctx);
    texMap.rectangle = 0;
}

function jit_gl_texture(name) {
    if (!ring) setup();
    if (inlet == 1) {
        texMap.jit_gl_texture(name);
        outlet(2, "jit_gl_texture", texMap.name);
        return;
    }
    // Frozen: nothing is copied, and a size change is ignored so the stored frames survive.
    if (!frozen) {
        texIn.jit_gl_texture(name);
        var d = texIn.dim;
        if (ring.dim[0] != d[0] || ring.dim[1] != d[1] || ring.dim[2] != N) {
            ring.dim = [d[0], d[1], N];
            count = 0;
        }
        ring.slice = count % N;
        ring.jit_gl_texture(texIn.name);
        count++;
    }
    outlet(1, (count + N - 1) % N, Math.min(count, N));
    outlet(0, "jit_gl_texture", ring.name);
}

function notifydeleted() {
    if (!ring) return;
    ring.freepeer();
    texIn.freepeer();
    texMap.freepeer();
}
