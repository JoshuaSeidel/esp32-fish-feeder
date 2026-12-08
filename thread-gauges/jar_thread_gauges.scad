// Thread test rings for the Xtreme Nano 9 oz jar neck (feeder hopper adapter).
// Round 1 result: the 5 TPI ring fit best but not as well as the stock lid -> round 2 (REFINE=true)
// keeps ~5 mm pitch (metric 5.0) and varies clearance.
// Measured: 68.5 mm across the thread crests, "2-3 threads in 16 mm" -> pitch is uncertain.
// 68.5 mm crests match the SPI 70-400 finish (6 TPI), so that is the most likely one.
// Print all three, screw each onto the jar, keep the one that runs on smoothly for a full turn.
// Number of tabs on the outside identifies the pitch:
//   1 tab  = 6 TPI (4.23 mm)  <- SPI 70-400, most likely
//   2 tabs = 5 TPI (5.08 mm)
//   3 tabs = 4 TPI (6.35 mm)
// Each ring is one closed polyhedron (no CGAL needed). Prints flat, either face down, no supports.

which     = 0;          // 0 = 6 TPI, 1 = 5 TPI, 2 = 4 TPI, -1 = all three on one plate
REFINE    = false;      // round 2: 5.0 mm pitch at three clearances (tabs 1/2/3 = 0.45/0.60/0.75 mm); round 1 5 TPI ring (0.35) was too tight
CLRS      = [0.45, 0.60, 0.75];
NECK_T    = 68.5;       // measured thread crest diameter of the jar
DEPTH     = 1.3;        // thread depth (typical for 400 finishes at this size)
CLR       = 0.35;       // radial clearance at crest and at root
RING_H    = 12;
WALL      = 3;
FLANK     = 30;         // flank half-angle, printable without supports
segs      = 180;
rows_per_p = 24;

TPIS = [6, 5, 4];

R_GROOVE = NECK_T / 2 + CLR;           // ring groove bottom (clears the jar crest)
R_RIDGE  = R_GROOVE - DEPTH;           // ring ridge tip (clears the jar root)
R_OUT    = R_GROOVE + WALL;

function frac(x) = x - floor(x);
function ramp(z) = max(0, min(1, z / 2, (RING_H - z) / 2));       // 2 mm lead-in at both faces
function ridge(u, P) =                                             // 0 = groove, 1 = ridge tip
    let(tip = 0.25, fl = DEPTH * tan(FLANK) / P, d = abs(u - 0.5))
    d < tip / 2 ? 1 : d < tip / 2 + fl ? 1 - (d - tip / 2) / fl : 0;
function r_in(z, a, P, clr=CLR) = NECK_T / 2 + clr - DEPTH * ridge(frac(z / P - a / 360), P) * ramp(z);
function r_out(a, tabs) =
    let(k = floor(a / (360 / segs) + 0.5))
    (k % (segs / 12) < 2 ? 0.6 : 0)                                // grip ribs
    + R_OUT + ((tabs > 0 && floor(a) % 120 < 8 && floor(a) / 120 < tabs) ? 4 : 0);   // ID tabs

module ring(idx) {
    P  = REFINE ? 5.0 : 25.4 / TPIS[idx];
    clr = REFINE ? CLRS[idx] : CLR;
    nz = ceil(RING_H / (P / rows_per_p));
    zs = [for (i = [0 : nz]) i * RING_H / nz];
    ni = len(zs);
    pts = concat(
        [for (z = zs) for (j = [0 : segs - 1]) let(a = j * 360 / segs, r = r_in(z, a, P, clr)) [r * cos(a), r * sin(a), z]],
        [for (z = [0, RING_H]) for (j = [0 : segs - 1]) let(a = j * 360 / segs, r = r_out(a, idx + 1)) [r * cos(a), r * sin(a), z]]);
    function I(i, j) = i * segs + (j % segs);
    function O(k, j) = ni * segs + k * segs + (j % segs);
    faces = concat(
        [for (i = [0 : ni - 2]) for (j = [0 : segs - 1]) [I(i, j), I(i, j + 1), I(i + 1, j + 1), I(i + 1, j)]],
        [for (j = [0 : segs - 1]) [O(0, j), O(1, j), O(1, j + 1), O(0, j + 1)]],
        [for (j = [0 : segs - 1]) [O(0, j), O(0, j + 1), I(0, j + 1), I(0, j)]],
        [for (j = [0 : segs - 1]) [O(1, j), I(ni - 1, j), I(ni - 1, j + 1), O(1, j + 1)]]);
    polyhedron(points = pts, faces = faces, convexity = 10);
}

if (which < 0) for (i = [0 : 2]) translate([i * (2 * R_OUT + 14), 0, 0]) ring(i);
else ring(which);
