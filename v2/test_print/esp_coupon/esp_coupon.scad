// ESP32-C3 SuperMini retention coupons (3 variants side by side, ~3 g each).
// Same board seat as the feeder base, cut down to the pocket: the board presses straight down between two side walls.
// Each wall has 3 vertical crush ribs (grip the bare PCB edge) and 2 ramped snap bumps over the PCB top edge.
// Variant n = number of notches on the label tab: rib interference / bump overlap per side.
$fn = 32;
B = [18, 22.52];  // SuperMini PCB (nominal 18 x 22.52)
T = 1.0;          // PCB thickness allowance (bumps sit 0.05 above this)
S = 3.5;          // support height (solder joints underneath get 2.6+ mm)
F = 1.6;          // coupon floor
W = 1.4;          // side wall thickness (thin so it flexes for the snap)
G = 0.15;         // wall-to-PCB gap (the ribs take it up)
VAR = [[0.10, 0.30], [0.20, 0.40], [0.30, 0.50]];   // [rib interference, bump overlap]

module coupon(n) {
    ri = VAR[n-1][0]; bo = VAR[n-1][1];
    H = F + S + T + 1.6;                                                       // wall top
    difference() {
        union() {
            translate([-B[0]/2-G-W-1, -2, 0]) cube([B[0]+2*G+2*W+2, B[1]+5.5, F]);                     // floor
            translate([-5, 0, 0]) cube([10, 1.5, F+S]);                                                    // USB-end support
            translate([-3, 1.5, 0]) cube([6, B[1]-3, F+S]);                                                // centre rib (clear of both pin rows)
            translate([-B[0]/2, B[1]-1.5, 0]) cube([B[0], 1.5, F+S]);                                      // far-end support
            translate([-B[0]/2-G-W, B[1]+0.15, 0]) cube([B[0]+2*G+2*W, 1.6, F+S+T+0.6]);                  // far-end stop (no lip)
            for (s=[-1,1]) mirror([s<0?1:0,0,0]) {
                translate([B[0]/2+G, -1, 0]) cube([W, B[1]+2.75, H]);                                      // side wall
                for (y=[3, 11.26, 19.5]) translate([B[0]/2+G, y, F+S-1]) cylinder(r=G+ri, h=H-(F+S-1));    // crush rib (reaches ri past the edge)
                for (y=[7.1, 15.4]) translate([B[0]/2+G, y, 0]) hull() {                                   // snap bump: flat underside at PCB top +0.05,
                    translate([-(G+bo), 0, F+S+T+0.05]) cube([G+bo, 1.6, 0.3]);                           //   45 deg ramp up to the wall top
                    translate([-0.01, 0, H-0.01]) cube([0.01, 1.6, 0.01]); }
            }
            translate([-B[0]/2-G-W-1, -6, 0]) cube([10, 4.01, F]);                                         // label tab
        }
        for (k=[1:n]) translate([-B[0]/2-G-W-1+k*2.5, -6.01, -1]) cube([1, 2, 5]);                        // n notches
    }
}
for (n=[1:3]) translate([(n-1)*27, 0, 0]) coupon(n);
