// Dispense module closed with hidden twist-locks (no snaps): one-piece arm body + two round caps.
//   MOTOR CAP  under the collar: motor goes in from below, cap twists shut.
//   HEAD CAP   on the end of the head: servo, flap and auger cartridge go in from the end, cap twists shut.
// Lugs sit inside the cap's inner ring, so from outside you only see a thin ring line.
include <dispense_xray.scad>
SHOW_XRAY = false;
VIEW = "exploded";        // exploded | closed
MC = [-10, 0, -28];       // motor cap: twist axis vertical, seam at z = -28
HC = [L+5, -3, -14];      // head cap: twist axis along x, seam at x = L+5
module motor_cap_zone() translate([MC[0],MC[1],MC[2]-40]) cylinder(d=40, h=40);
module head_cap_zone()  translate([HC[0],HC[1],HC[2]]) rotate([0,90,0]) cylinder(d=30, h=40);
module hollow() difference() { shell_out(); shell_in(); translate([L,0,-40]) cylinder(d=12, h=30); }
module body_piece() color([0.36,0.36,0.38]) difference() { hollow(); motor_cap_zone(); head_cap_zone(); }
module lugs(n=3, r=14) color([0.95,0.8,0.2]) for (a=[0:360/n:359]) rotate([0,0,a]) translate([r-1.5,-3,0]) cube([3,6,3]);
module motor_cap() {
    color([0.5,0.5,0.53]) intersection() { hollow(); motor_cap_zone(); }
    translate([MC[0],MC[1],MC[2]-0.5]) { color([0.5,0.5,0.53]) difference() { cylinder(d=36, h=4); translate([0,0,-1]) cylinder(d=33, h=6); } translate([0,0,2]) lugs(3, 15); }
}
module head_cap() {
    color([0.5,0.5,0.53]) intersection() { hollow(); head_cap_zone(); }
    translate([HC[0],HC[1],HC[2]]) rotate([0,-90,0]) { color([0.5,0.5,0.53]) difference() { cylinder(d=27, h=4); translate([0,0,-1]) cylinder(d=24, h=6); } translate([0,0,2]) lugs(3, 12); }
}
module wires() color([0.85,0.2,0.1]) { hull() { translate([L-10,-12,AXZ-10]) sphere(1.3); translate([0,-9,AXZ-6]) sphere(1.3); } hull() { translate([0,-9,AXZ-6]) sphere(1.3); translate([0,-9,4]) sphere(1.3); } }
if (VIEW == "exploded") {
    body_piece(); wires();
    // motor + its cap come up from below
    translate([0,0,-45]) { motor_cap(); color([0.75,0.75,0.78]) translate([-24,0,AXZ-8+20]) rotate([0,90,0]) cylinder(d=28, h=19); }
    // servo, flap, auger cartridge + head cap come in from the end of the head
    translate([70,0,0]) {
        head_cap();
        color([0.15,0.35,0.85]) translate([L-11.3, -15, AXZ-9]) cube([22.6, 12.2, 12.2]);
        color([0.95,0.95,0.95]) translate([L-7, -7, AXZ-9]) cube([14,14,2]);
    }
    translate([150,-45,0]) {
        color([0.95,0.45,0.1]) translate([-4,0,AXZ]) rotate([0,90,0]) linear_extrude(height=L+4, twist=-360*(L+4)/8, slices=200)
            union() { circle(2); intersection() { circle(4.9); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
        color([0.85,0.85,0.88,0.5]) translate([-4,0,AXZ]) rotate([0,90,0]) difference() { cylinder(d=16, h=L+6); translate([0,0,-1]) cylinder(d=10.4, h=L+8); }
    }
    translate([L,0,-33-30]) tip_lid();
} else {
    body_piece(); motor_cap(); head_cap(); translate([L,0,-33]) tip_lid();
}
