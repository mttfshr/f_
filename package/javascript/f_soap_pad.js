// f_soap_pad.js (v8), used by package/examples/f_demo_soap.maxpat -- a pictslider's x (inlet 0) and y (inlet 1), 0 to 127 with y up, into f_soap's `push x y dx dy`. A pause of .15 s starts a new stroke.
inlets = 2;
outlets = 1;
let y = 0.5, lx = 0, ly = 0, last = 0;
function msg_int(v) {
    if (inlet === 1) { y = 1 - v / 127; if (Date.now() - last < 150) stroke(lx, y); return; }
    stroke(v / 127, y);
}
function msg_float(v) { msg_int(v); }
function stroke(x, yy) {
    const now = Date.now();
    if (now - last < 150 && (x !== lx || yy !== ly)) outlet(0, "push", x, yy, x - lx, yy - ly);
    lx = x; ly = yy; last = now;
}
