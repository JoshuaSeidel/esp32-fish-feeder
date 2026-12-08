// ESP32-C3 SuperMini SLIDE-IN holder coupons (3 variants, notches on the tab = variant).
// The board slides in flat along its length, USB end leading out of the open end, pin edges riding in two side grooves
// (0.5 mm ledge under + 0.5 mm lip over each long edge, clear of the pin pads). It stops against the back wall, which has
// an open-top slit for the wires. Variants differ only in the groove height (PCB thickness slot).
$fn = 32;
B = [18, 22.52];          // SuperMini PCB
F = 1.6;                  // coupon floor
S = 3.5;                  // groove floor height above the coupon floor (solder joints under the board get 2.6+ mm)
G = 0.15;                 // side gap, PCB edge to groove back
O = 0.5;                  // ledge / lip overlap onto the PCB edge (pads end ~0.6 mm in from the edge)
RW = 1.6;                 // rail outer wall
LIP = 1.2;                // lip thickness above the slot
SLOT = [1.10, 1.25, 1.40];
L = B[1] + 0.3;           // groove length to the back wall

module coupon(n) {
    h = SLOT[n-1]; top = F + S + h + LIP;
    xo = B[0]/2 + G + RW;
    difference() {
        union() {
            translate([-xo-1, -2, 0]) cube([2*xo+2, L+2+2, F]);                                                // floor
            translate([-3, 0, 0]) cube([6, L, F+S]);                                                             // centre rib
            for (s=[-1,1]) mirror([s<0?1:0,0,0]) {
                translate([B[0]/2-O, 0, 0]) cube([O+G+RW, L, F+S]);                                              // ledge under the edge
                translate([B[0]/2+G, 0, 0]) cube([RW, L, top]);                                                  // rail wall
                difference() {
                    translate([B[0]/2-O, 0, F+S+h]) cube([O+G+0.01, L, LIP]);                                    // lip over the edge
                    translate([B[0]/2-O-0.01, -0.01, F+S+h-0.01]) rotate([0,0,0]) hull() {                       // lead-in chamfer at the open end
                        cube([0.01, 1.2, LIP+0.02]); cube([O+0.01, 0.01, LIP+0.02]); }
                }
            }
            difference() {                                                                                       // back wall with a wire slit
                translate([-xo, L, 0]) cube([2*xo, 2, top]);
                translate([-7, L-0.01, F+S+h+0.2]) cube([14, 2.02, top]);                                        // open-top slit, 14 wide
            }
            translate([-xo-1, -6, 0]) cube([10, 4.01, F]);                                                       // label tab
        }
        for (k=[1:n]) translate([-xo-1+k*2.5, -6.01, -1]) cube([1, 2, 5]);
    }
}
for (n=[1:3]) translate([(n-1)*28, 0, 0]) coupon(n);
