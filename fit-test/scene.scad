include <fit_test.scad>

VIEW="inuse";
module tankbits() {
    color([0.08,0.1,0.16]) translate([-RIM_W,-110,-20]) cube([RIM_W,190,20]);                 // rim
    color([0.85,0.9,0.95,0.45]) difference() {                                                 // lid (assumed 6 mm below rim top)
        translate([0,-110,-10]) cube([90,190,4]);
        translate([HOLE_X,-41.5,-11]) cylinder(d=20, h=6);
        translate([-1,0,-11]) cube([30,61,6]);
    }
}
if (VIEW=="inuse") {
    tankbits();
    color([0.95,0.55,0.15]) template();
    color([0.2,0.45,0.85]) translate([0,-41.5,0]) puck();
    color([0.6,0.6,0.62]) for (y=SCREW_Y) translate([-RIM_W-BACK_T-8,y,SCREW_Z]) rotate([0,90,0]) { cylinder(d=12,h=4); cylinder(d=4,h=16); }
}
if (VIEW=="kit") {
    color([0.95,0.55,0.15]) plate();
}
