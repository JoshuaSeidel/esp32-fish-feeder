// ESP32 fish feeder — FIT TEST kit. Low-filament pieces that check every critical measurement
// and spacing on the real tank and real parts before the full feeder is printed.
//
// PART = "plate" (everything laid out for printing) or one of:
//   "template"  A  rim + lid template: real rim hook (inner leg, rim slot, back fingers with
//                  M4 thumbscrew hole + nut pocket), real footprint outline, and a ruler arm
//                  along the feeding hole's centre line.
//   "puck"      B  down-spout puck: the real 18.4 mm spout. Slides in the ruler slot; drop it in
//                  the lid hole and read where the hole is from the arrow on the ruler.
//   "gauge"     C  stepped plug gauge 17-22 mm: push into the round hole, read its inside diameter.
//   "coupon"    D  hardware coupon: 28BYJ-48 motor face (shaft/boss/2 screws), SG90 body
//                  cut-out + ear screw holes, 16 mm button hole, USB-C slot, M3/M4 holes, M4 nut pocket.
//   "sampler"   E  press-fit sampler: 3 servo-spline holes + 3 motor D-shaft sockets.
//   "auger"     F  short auger + tube (both nano-pellet clearances) to turn by hand with real pellets.
//   "auger_tube"
// Use frame (template): x = in from the back rim's inner face, y = along the rim (y = 0 is the
// LEFT edge of the lid's square opening, seen from the front), z = up, rim top at z = 0.
PART = "plate";
$fn = 64;

// ---------- measured / design values ----------
RIM_W    = 18.8;   // rim top width (from the user's v11 bracket)
LEG_T    = 5;      // inner leg thickness
LEG_D    = 11;     // inner leg depth into the square opening
BACK_T   = 9;      // back leg thickness
SCREW_Z  = -10;    // thumbscrews 10 mm below the rim top
SCREW_Y  = [18.5, 43.5];
HOLE_X   = 28;     // feeding hole centre, in from the rim (measured)
T        = 2.4;    // template plate thickness (real base plate is 8 mm)
SPOUT_OD = 18.4;
SPOUT_ID = 13;
SPOUT_L  = 16;
SLOT_W   = 20;     // ruler slot (spout passes through, 0.8 mm side play)
RULE_Y   = [-75, -12];   // ruler range along the rim

// ---------- shared outline (same as design_review.scad) ----------
module foot2d() hull() {
    for (p = [[-14,10],[-14,52]]) translate(p) circle(r=11);
    translate([30,31]) scale([1,1.15]) circle(r=26);
}
module arm2d() hull() { translate([HOLE_X-21, RULE_Y[0]-3]) square([42, 1]); translate([HOLE_X-21, 4]) square([42, 1]); }

module engrave_text(t, p, s=3.6) translate(p) linear_extrude(1) text(t, size=s, halign="center", valign="center", font="Liberation Sans:style=Bold");

// ================= A: template =================
module template() difference() {
    union() {
        // footprint outline (4 mm band) so you can see the real feeder's footprint on the lid
        linear_extrude(T) difference() { foot2d(); offset(-4) foot2d(); }
        // solid bridge over the rim + the ruler arm
        translate([-RIM_W-BACK_T, 0, 0]) cube([RIM_W+BACK_T+LEG_T, 58, T]);
        linear_extrude(T) arm2d();
        // inner leg: push it LEFT against the square opening's left edge (y = 0 datum)
        translate([0, 0.5, -LEG_D]) cube([LEG_T, 50, LEG_D+0.01]);
        // back fingers at the two thumbscrew positions
        for (y = SCREW_Y) translate([-RIM_W-BACK_T, y-7, SCREW_Z-7]) cube([BACK_T, 14, T-SCREW_Z+7]);
    }
    // rim slot
    translate([-RIM_W, -5, -40]) cube([RIM_W, 70, 40]);
    // M4 thumbscrew holes + hex nut pockets on the rim side of each finger
    for (y = SCREW_Y) {
        translate([-RIM_W-BACK_T-1, y, SCREW_Z]) rotate([0,90,0]) cylinder(d=4.3, h=BACK_T+2);
        translate([-RIM_W-3.4, y, SCREW_Z]) rotate([0,90,0]) cylinder(d=7.4/cos(30), h=3.5, $fn=6);
    }
    // ruler slot along the hole's centre line
    translate([HOLE_X-SLOT_W/2, RULE_Y[0], -1]) cube([SLOT_W, RULE_Y[1]-RULE_Y[0], T+2]);
    // tick marks (engraved on the top face): every 1 mm, long every 5, numbered every 10
    for (y = [RULE_Y[0]+2 : 1 : RULE_Y[1]-2], s = [-1, 1]) {
        len = (round(y) % 10 == 0) ? 6 : (round(y) % 5 == 0) ? 4 : 2.5;
        translate([HOLE_X + s*(SLOT_W/2+0.3) + (s < 0 ? -len : 0), y-0.25, T-0.6]) cube([len, 0.5, 1]);
    }
    for (y = [-70 : 10 : -20]) translate([0,0,T-0.6]) engrave_text(str(-y), [HOLE_X+SLOT_W/2+11, y], 3.6);
    // labels (engraved on the top face)
    translate([0,0,T-0.6]) engrave_text("0 >", [LEG_T+5, 3], 3);
    translate([-9.4, 29, T-0.6]) rotate([0,0,90]) engrave_text("RIM HOOK", [0,0], 4.2);
    translate([HOLE_X-SLOT_W/2-5.5, -44, T-0.6]) rotate([0,0,90]) engrave_text("HOLE CENTER mm", [0,0], 3.4);
    translate([30, 44, T-0.6]) engrave_text("FOOTPRINT", [0,0], 4);
}

// ================= B: puck (real down-spout) =================
module puck() difference() {
    union() {
        translate([HOLE_X-13, -11, T]) cube([26, 22, 2]);                              // flange rests on the ruler
        translate([HOLE_X, 0, -SPOUT_L]) cylinder(d=SPOUT_OD, h=SPOUT_L+T+0.01);       // spout
    }
    translate([HOLE_X, 0, -SPOUT_L-1]) cylinder(d=SPOUT_ID, h=SPOUT_L+T+4);
    // pointer notches at the spout centre, both sides
    for (s = [-1, 1]) translate([HOLE_X + s*13, 0, T-1]) rotate([0,0,45]) cube([2.4,2.4,5], center=true);
    translate([HOLE_X-9.8, 0, T+1.4]) rotate([0,0,90]) engrave_text("SPOUT", [0,0], 2.8);
    translate([HOLE_X+9.8, 0, T+1.4]) rotate([0,0,90]) engrave_text("18.4", [0,0], 2.8);
}

// ================= C: stepped hole gauge =================
GAUGE = [22, 21, 20, 19, 18, 17];
module gauge() difference() {     // use orientation: 17 mm end first into the hole, flag on top
    union() {
        for (i = [0 : len(GAUGE)-1]) translate([0,0,(len(GAUGE)-1-i)*3]) cylinder(d=GAUGE[i], h=3.01);
        translate([-24,-16,len(GAUGE)*3]) cube([48,32,2]);                           // label flag / handle
    }
    translate([0,0,-1]) cylinder(d=12, h=len(GAUGE)*3+0.5);                          // hollow to save filament
    translate([0, 11, len(GAUGE)*3+1.4]) engrave_text("HOLE ID", [0,0], 4);
    translate([0,-11.5, len(GAUGE)*3+1.4]) engrave_text("17 tip > 22 top", [0,0], 3.2);
    translate([-18, 0, len(GAUGE)*3+1.4]) engrave_text("1mm", [0,0], 2.6);
    translate([ 18, 0, len(GAUGE)*3+1.4]) engrave_text("/step", [0,0], 2.6);
}

// ================= D: hardware coupon =================
module coupon() difference() {
    linear_extrude(3) offset(3) square([92, 44]);
    // 28BYJ-48 face: shaft hole, boss recess, 2 tab screws 35 mm apart, 8 mm above the shaft
    translate([22, 14, -1]) { cylinder(d=7, h=5); translate([0,0,2.4]) cylinder(d=9.6, h=2); }   // 1.6 mm boss recess
    for (s = [-1, 1]) translate([22 + s*17.5, 22, -1]) cylinder(d=2.7, h=5);          // M3 self-tap pilots
    // SG90 body cut-out (22.6 x 12.2 + clearance) with ear screw pilots 27.8 apart
    translate([62-11.7, 6-6.5, -1]) cube([23.4, 13, 5]);
    for (s = [-1, 1]) translate([62 + s*13.9, 6, -1]) cylinder(d=1.8, h=5);
    // 16 mm LED button hole
    translate([62, 32, -1]) cylinder(d=16.2, h=5);
    // USB-C plug opening (plug overmould ~12 x 6.5)
    translate([82-6.6, 26-3.75, -1]) cube([13.2, 7.5, 5]);
    // M3 clearance, M3 pilot, M4 clearance
    translate([4, 40, -1]) cylinder(d=3.4, h=5);
    translate([12, 40, -1]) cylinder(d=2.7, h=5);
    translate([22, 40, -1]) cylinder(d=4.3, h=5);
    // M4 nut pocket
    translate([34, 40, 1.4]) cylinder(d=7.4/cos(30), h=3, $fn=6);
}

// ================= E: press-fit sampler =================
SPLINE = [4.6, 4.8, 5.0];
DFLAT  = [3.0, 3.15, 3.3];
module sampler() difference() {
    hull() for (x = [0, 50]) translate([x, 0, 0]) cylinder(r=5, h=8);
    for (i = [0:2]) {
        translate([i*9, 0, 4]) cylinder(d=SPLINE[i], h=5, $fn=48);                          // servo spline
        translate([28 + i*9, 0, 1.5]) intersection() { cylinder(d=5.25, h=7, $fn=48);       // motor D-shaft
                                                         cube([DFLAT[i], 6, 20], center=true); }
        for (k = [0:i]) translate([i*9 - 2 + k*2, -4.2, 7.4]) cube([0.8, 0.8, 1]);            // 1/2/3 dots
        for (k = [0:i]) translate([28 + i*9 - 2 + k*2, -4.2, 7.4]) cube([0.8, 0.8, 1]);
    }
}

// ================= F: auger + tube =================
BORE = 10.4;    // tube bore
AUG  = 9.8;     // auger flight diameter (0.3 mm radial clearance)
module auger() {
    difference() { cylinder(d=18, h=4, $fn=12);                                          // finger knob
                   translate([0,0,-0.4]) mirror([1,0,0]) engrave_text("9.8", [0,0], 4); }
    translate([0,0,4]) linear_extrude(height=30, twist=-360*30/8, slices=150)
        union() { circle(2); intersection() { circle(AUG/2); polygon([[0,0],[7,-3.5],[7,7],[-3.5,7]]); } }
}
module auger_tube() difference() {
    union() { cylinder(d=BORE+4, h=26); cylinder(d=30, h=2); }                          // base flange for the label
    translate([0,-10.5,1.4]) engrave_text("BORE", [0,0], 3);
    translate([0, 10.5,1.4]) engrave_text("10.4", [0,0], 3);
    translate([0,0,-1]) cylinder(d=BORE, h=28);
    translate([0, 0, 9]) rotate([0,90,0]) translate([-4,-4,0]) cube([8, 8, 10]);      // pellet window
}

// ================= print layout =================
module plate() {
    translate([60, 120, 0]) rotate([180,0,0]) translate([0,0,-T]) template();
    translate([150, 20, 0]) rotate([180,0,0]) translate([-HOLE_X,0,-T-2]) puck();
    translate([190, 30, 0]) rotate([180,0,0]) translate([0,0,-len(GAUGE)*3-2]) gauge();
    // D (coupon) and E (sampler) wait until the motor/servo/button arrive
    translate([150, 80, 0]) auger();
    translate([190, 80, 0]) auger_tube();
}

if      (PART == "template")   template();
else if (PART == "puck")       puck();
else if (PART == "gauge")      gauge();
else if (PART == "coupon")     coupon();
else if (PART == "sampler")    sampler();
else if (PART == "auger")      auger();
else if (PART == "auger_tube") auger_tube();
else plate();
