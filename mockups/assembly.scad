// How the parts go in: the dispense module is a two-piece clamshell split on the auger line.
include <dispense_xray.scad>
STEP = "exploded";     // exploded | closed
SPLIT = AXZ;           // split plane = auger axis height
LIFT = 55;
module half(lower) color(lower ? [0.36,0.36,0.38] : [0.48,0.48,0.5]) difference() {
    shell_out(); shell_in();
    translate([L,0,-40]) cylinder(d=12, h=30);
    if (lower) translate([-100,-100,SPLIT]) cube([300,200,200]);
    else       translate([-100,-100,SPLIT-200]) cube([300,200,200]);
}
module gasket_line() color([0.62,0.62,0.66]) translate([0,0,SPLIT-0.3]) linear_extrude(1.8) difference() {   // tongue: seats in a groove in the top half = moisture seal
    projection(cut=true) translate([0,0,-SPLIT]) shell_out();
    offset(-1.2) projection(cut=true) translate([0,0,-SPLIT]) shell_out();
}
// hidden snaps: hooks stand just INSIDE the wall and click into a groove on the inside of the top half
SNAPS = [[-22,0,0],[-10,12,90],[-10,-12,-90],[20,6.2,90],[20,-6.2,-90],[L+9,3,20],[L-3,-14,-90]];
module snap_hooks() color([0.95,0.8,0.2]) for (s = SNAPS) translate([s[0],s[1],SPLIT]) rotate([0,0,s[2]])
    { translate([-3,-0.8,0]) cube([6,1.6,6]); translate([-3,0.8,4.5]) hull() { cube([6,0.1,1.5]); translate([0,0,0.75]) cube([6,1.0,0.1]); } }
module screws(z) color([0.7,0.7,0.72]) for (p=[[-22,13],[-22,-13],[L-8,10],[L+8,-10],[20,8]]) translate([p[0],p[1],z]) cylinder(d=5.5, h=3);
module plug() {     // 8-pin JST-XH pigtail to the core (motor 5 + servo 3 wires)
    color([0.95,0.95,0.9]) translate([-4,-6,8]) cube([20,6,7]);
    color([0.85,0.2,0.1]) hull() { translate([0,-3,0]) sphere(1.5); translate([2,-3,8]) sphere(1.5); }
}
if (STEP == "exploded") {
    half(true); gasket_line(); snap_hooks(); internals_no_tip(); plug();
    translate([0,0,LIFT]) half(false);
    translate([L,0,-33-30]) tip_lid();
} else {
    difference() { union() { half(true); half(false); }
        // 0.8 mm styling groove along the seam: the split reads as a design line, hooks stay hidden inside
        translate([0,0,SPLIT-0.4]) linear_extrude(0.8) difference() { offset(2) projection(cut=true) translate([0,0,-SPLIT]) shell_out(); offset(-0.6) projection(cut=true) translate([0,0,-SPLIT]) shell_out(); } }
    translate([L,0,-33]) tip_lid();
}
