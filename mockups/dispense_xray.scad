// See-through view of the ARM-45 dispense module: where the moisture flap + servo sit.
include <modular_v10.scad>
MODE = "none";
FLAP_OPEN = false;
SHOW_XRAY = true;
L = 45;            // arm length
AXZ = -13;         // auger axis height in the module frame
module shell_out() { collar(); hull() { translate([0,0,-14]) sphere(r=10); translate([L,0,-12]) sphere(r=9); } head(L); }
module shell_in() {                     // 2 mm walls
    hull() { translate([-10,0,-22]) scale([1.05,1,1]) sphere(r=16); translate([0,0,-4]) cylinder(d=36, h=1); }
    hull() { translate([0,0,-14]) sphere(r=8); translate([L,0,-12]) sphere(r=7); }
    translate([L,0,0]) hull() { translate([0,0,-12]) sphere(r=12); translate([0,-9,-16]) scale([1.35,0.95,1]) sphere(r=10); translate([0,0,-30]) cylinder(d=12, h=1); }
}
module ghost() color([0.36,0.36,0.38]) difference() {      // hollow shell, near half cut away
    shell_out(); shell_in();
    translate([-100,-1,-100]) cube([300,200,300]);
    translate([L,0,-40]) cylinder(d=12, h=30);
}
module internals() {
    // motor (28BYJ-48) in the collar, coaxial with the auger
    color([0.75,0.75,0.78]) translate([-24,0,AXZ-8]) rotate([0,90,0]) cylinder(d=28, h=19);   // can hangs below the shaft
    // auger cartridge: sleeve + nano auger
    color([0.95,0.45,0.1]) translate([-4,0,AXZ]) rotate([0,90,0])
        linear_extrude(height=L+4, twist=-360*(L+4)/8, slices=200)
            union() { circle(2); intersection() { circle(4.9); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
    color([0.85,0.85,0.88,0.35]) translate([-4,0,AXZ]) rotate([0,90,0]) difference() { cylinder(d=16, h=L+6); translate([0,0,-1]) cylinder(d=10.4, h=L+8); }
    // MOISTURE FLAP under the auger outlet: closed = pressed up against the outlet, open = swung down
    color([0.95,0.95,0.95]) translate([L, 0, AXZ-9]) rotate([FLAP_OPEN ? 0 : 0, 0, 0])
        translate([0,7,0]) rotate([FLAP_OPEN ? -90 : 0,0,0]) translate([-7,-14,0]) cube([14,14,2]);
    // flap hinge/hub driven by the servo
    color([0.95,0.95,0.95]) translate([L-8,7,AXZ-8]) rotate([0,90,0]) cylinder(r=2.5, h=16);
    // SG90 servo in the sealed lobe (blue)
    color([0.15,0.35,0.85]) translate([L-11.3, -15, AXZ-9]) cube([22.6, 12.2, 12.2]);
    // servo wire through the internal channel back to the core connector (red)
    color([0.85,0.2,0.1]) hull() { translate([L-10,-12,AXZ-10]) sphere(1.3); translate([0,-9,AXZ-6]) sphere(1.3); }
    color([0.85,0.2,0.1]) hull() { translate([0,-9,AXZ-6]) sphere(1.3); translate([0,-9,4]) sphere(1.3); }
    // drop path below the flap: 65 deg cone into the spout bore (food falls straight down)
    color([0.2,0.6,0.95,0.5]) translate([L,0,-33]) cylinder(d=12, h=12);
    // falling pellets when open
    if (FLAP_OPEN) color([0.55,0.3,0.15]) for (i=[0:5]) translate([L-2+(i%2)*3, (i%3)-1, AXZ-14-i*4]) sphere(r=1.2);
    // spout tip
    translate([L,0,-33]) tip_lid();
}
module internals_no_tip() { render_parts(); }
if (SHOW_XRAY) { ghost(); internals(); }

module render_parts() {
    // motor (28BYJ-48) in the collar, coaxial with the auger
    color([0.75,0.75,0.78]) translate([-24,0,AXZ-8]) rotate([0,90,0]) cylinder(d=28, h=19);   // can hangs below the shaft
    // auger cartridge: sleeve + nano auger
    color([0.95,0.45,0.1]) translate([-4,0,AXZ]) rotate([0,90,0])
        linear_extrude(height=L+4, twist=-360*(L+4)/8, slices=200)
            union() { circle(2); intersection() { circle(4.9); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
    color([0.85,0.85,0.88,0.35]) translate([-4,0,AXZ]) rotate([0,90,0]) difference() { cylinder(d=16, h=L+6); translate([0,0,-1]) cylinder(d=10.4, h=L+8); }
    // MOISTURE FLAP under the auger outlet: closed = pressed up against the outlet, open = swung down
    color([0.95,0.95,0.95]) translate([L, 0, AXZ-9]) rotate([FLAP_OPEN ? 0 : 0, 0, 0])
        translate([0,7,0]) rotate([FLAP_OPEN ? -90 : 0,0,0]) translate([-7,-14,0]) cube([14,14,2]);
    // flap hinge/hub driven by the servo
    color([0.95,0.95,0.95]) translate([L-8,7,AXZ-8]) rotate([0,90,0]) cylinder(r=2.5, h=16);
    // SG90 servo in the sealed lobe (blue)
    color([0.15,0.35,0.85]) translate([L-11.3, -15, AXZ-9]) cube([22.6, 12.2, 12.2]);
    // servo wire through the internal channel back to the core connector (red)
    color([0.85,0.2,0.1]) hull() { translate([L-10,-12,AXZ-10]) sphere(1.3); translate([0,-9,AXZ-6]) sphere(1.3); }
    color([0.85,0.2,0.1]) hull() { translate([0,-9,AXZ-6]) sphere(1.3); translate([0,-9,4]) sphere(1.3); }
    // drop path below the flap: 65 deg cone into the spout bore (food falls straight down)
    color([0.2,0.6,0.95,0.5]) translate([L,0,-33]) cylinder(d=12, h=12);
    // falling pellets when open
    if (FLAP_OPEN) color([0.55,0.3,0.15]) for (i=[0:5]) translate([L-2+(i%2)*3, (i%3)-1, AXZ-14-i*4]) sphere(r=1.2);
}
