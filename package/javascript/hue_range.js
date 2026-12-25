// hue_range.js
autowatch = 1;
inlets  = 2;
outlets = 3;

setinletassist(0, "one end of the band, from its number box (0–360)");
setinletassist(1, "other end of the band, from its number box (0–360)");
setoutletassist(0, "hue_center — midpoint of range");
setoutletassist(1, "hue_lower — half-width below center");
setoutletassist(2, "hue_upper — half-width above center");

var low  = 84.0;
var high = 156.0;

function msg_float(v) {
    if (inlet == 0) low  = v;
    if (inlet == 1) high = v;
    calc();
}

msg_int = msg_float;

function calc() {
    var lo = Math.min(low, high), hi = Math.max(low, high);   // either box may hold the larger value
    var center = (lo + hi) / 2.0;
    var lower  = center - lo;
    var upper  = hi - center;
    outlet(2, upper);
    outlet(1, lower);
    outlet(0, center);
}

// No calc() here: outlet() at global scope runs before the object's outlets exist
// ("bad outlet index", 3x per load). Outputs are sent whenever low/high arrive on the inlets.
