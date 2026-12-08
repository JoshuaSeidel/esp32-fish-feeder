// ESP32 fish feeder — visual MOCKUP of the compact "backpack" layout (not the printable model).
// X points into the tank, Z up, rim top at z = 0.
CUT  = false;   // true = cut away the -Y half to show auger, flap and electronics
TANK = true;    // draw rim, glass and water for context
$fn = 64;

ZC = 30;            // auger axis height
HOPX = 8;           // hopper axis (sits over the rim)
PETG = [0.3,0.3,0.32];   // black PETG, lightened so the shapes read in renders

module xcyl(r, x0, x1, y=0, z=ZC) translate([x0,y,z]) rotate([0,90,0]) cylinder(r=r, h=x1-x0);
module rbox(p, s, r=3) translate(p + [r,r,0]) linear_extrude(s[2]) offset(r) square([s[0]-2*r, s[1]-2*r]);

// ---------------- tank ----------------
module tank() {
    color([0.08,0.1,0.16]) translate([8,-75,-20]) cube([18.8,150,20]);   // 18.8 mm rim (from feeder_rim_mount_75gal_v11)           // rim frame
    color([0.75,0.9,0.95,0.25]) translate([10,-75,-110]) cube([6,150,90]);    // glass
    color([0.2,0.5,0.85,0.18]) translate([16,-75,-110]) cube([90,150,75]);   // water
    color([0.08,0.1,0.16]) translate([26.8,-75,-11]) cube([0.01,150,11]);          // rim inner lip
}

// ---------------- feeder body (one print) ----------------
module body_solid() {
    // auger housing + pedestal
    hull() { xcyl(12, -8, 62); translate([-8,-13,0]) cube([70,26,1]); }
    // outlet chamber + servo pocket block
    translate([32,-15,0]) cube([30,27,ZC]);
    rbox([30,10,0], [34,32,25], 3);
    // hopper tower
    translate([HOPX,0,0]) cylinder(d=47, h=64);
    // motor hood
    hull() {
        translate([-31,-22,0]) cube([23,44,1]);
        translate([-31,0,38]) rotate([0,90,0]) cylinder(r=20, h=23);
    }
    // electronics backpack hanging behind the tank (its front face is the clamp leg)
    rbox([-26,-24,-54], [32,48,56], 4);
    // clamp plate over the rim + inner lip
    translate([-26,-20,-0.01]) cube([57.8,40,4]);
    translate([26.8,-20,-11]) cube([5,40,11]);   // inner lip, 11 mm deep
}
module body() {
    color(PETG) difference() {
        body_solid();
        xcyl(8.3, -8, 56);                                            // auger bore
        translate([HOPX,0,64-14]) cylinder(d=40.6, h=20);              // collar
        hull() { translate([HOPX,0,50]) cylinder(d=34,h=1); translate([HOPX-12,-6.5,ZC]) cube([24,13,1]); }
        translate([34,-13,4]) cube([25,22.5,15]);                      // flap chamber
        translate([38,-6.5,15]) cube([12,13,10]);                      // outlet hole
        translate([36,-12,-1]) cube([18,21.5,6]);                      // drop opening
        translate([0,0,-1]) linear_extrude(2.2) difference() { translate([31,-17]) square([28,31.5]); translate([33,-15]) square([24,27.5]); }  // drip groove
        translate([35.5,12,8.6]) cube([24,24,20]);                     // servo pocket
        translate([-23,-21,-51]) cube([26,42,48]);                     // backpack cavity
        translate([-29,-14,-46]) cube([6,10,7]);                       // USB-C port
        if (CUT) translate([-200,-200,-200]) cube([400,200,400]);
    }
}

// ---------------- parts ----------------
module auger() color([0.95,0.45,0.1]) {
    xcyl(5, -7, 1);
    translate([1,0,ZC]) rotate([0,90,0])
        linear_extrude(height=51, twist=-360*51/12, slices=200)
            union() { circle(3); intersection() { circle(7.7); polygon([[0,0],[9,-4],[9,9],[-4,9]]); } }
    xcyl(2, 52, 55);
}
module flap() color([0.9,0.9,0.9]) {
    translate([36,-8.5,16.6]) cube([16,17,2.4]);
    translate([52,-8.5,15]) rotate([-90,0,0]) cylinder(r=4, h=22);
}
module servo() color([0.15,0.35,0.85]) translate([35.1,22.5,8.9]) cube([22.8,22.7,12.2]);
module motor() {
    color([0.75,0.75,0.78]) translate([-27,0,38]) rotate([0,90,0]) cylinder(d=28, h=19);
    color([0.15,0.35,0.85]) translate([-25,-8,50]) cube([14,16,5]);
}
module boards() {
    color([0.1,0.45,0.2]) translate([-6,-17.5,-47]) cube([1.6,35,32]);            // ULN2003
    color([0.1,0.1,0.35]) translate([-20,-20,-49]) cube([1.2,18,22.5]);           // ESP32-C3 SuperMini
}
module end_plug() color(PETG*1.6) { xcyl(12, 62, 64); }
module adapter() color([0.22,0.22,0.24]) {
    translate([HOPX,0,64]) cylinder(d1=46, d2=62, h=8);
    translate([HOPX,0,72]) difference() {
        cylinder(d=62, h=16);
        for (a=[0:15:359]) rotate(a) translate([31.5,0,-1]) cylinder(d=2.2, h=18, $fn=12);
    }
}
module container() {   // generic food jar, upside down, 53 mm neck
    translate([HOPX,0,80]) {
        color([0.95,0.95,0.92]) cylinder(d=53, h=14);                         // neck (inside adapter)
        color([0.97,0.97,0.95,0.9]) translate([0,0,14]) cylinder(d1=56, d2=66, h=8);
        color([0.97,0.97,0.95,0.9]) translate([0,0,22]) cylinder(d=66, h=88);
        color([0.85,0.2,0.15]) translate([0,0,42]) cylinder(d=66.6, h=42);    // label
    }
}
module button() color([0.8,0.1,0.1]) translate([-20,0,56]) rotate([0,-30,0]) cylinder(d=12, h=4);
module thumbscrew() color([0.6,0.6,0.62]) for (y=[-12.5,12.5]) translate([-32,y,-10]) rotate([0,90,0]) cylinder(d=12, h=6, $fn=12);   // 2x M4, 10 mm below rim top, 25 mm apart

if (TANK) tank();
body(); auger(); flap(); servo(); motor(); end_plug(); adapter(); button(); thumbscrew();
if (CUT) boards(); else container();
