// ESP32 fish feeder — MOCKUP v5: all-in-one. The feeder's own base hooks over the back rim
// (inner leg drops into the lid's square opening, back leg with 2 thumbscrews), and the auger
// runs along the rim to the round feeding hole. Clamp dimensions copied from the user's proven
// bracket (feeder_rim_mount_75gal_v11.stl), which is NOT used. Visual only.
//
// Frame: x = distance in from the back rim's inner face (into the tank), y = along the rim
// (+y = right, seen from the front of the tank), z = up, rim top at z = 0.
//
// Measured: bracket geometry + 4x M3 holes 24 x 39 mm (from the STL); feeding hole centre 28 mm
//           in from the rim; 31.5 mm from the hole edge to the square opening; wall 82.5 mm
//           behind the rim; jar neck 68.5 mm across crests.
// ASSUMED: the bracket's left end lines up with the square opening's left edge, hole diameter
//          20 mm (so the hole centre is 31.5 + 10 = 41.5 mm left of the bracket); lid top 6 mm
//          below the rim top; jar body ~89 mm wide.
CUT  = false;
TANK = true;
$fn = 72;

BRACKET = "/Users/joshuaseidel/Downloads/feeder_rim_mount_75gal_v11.stl";
SHELF_Z = 4;                  // base floor thickness over the rim
HOLE_X  = 28;                 // measured
HOLE_Y  = -(31.5 + 10);       // ASSUMED (see header)
LID_Z   = -6;                 // ASSUMED
NECK_D  = 68.5;
JAR_D   = 89;
AX_X    = HOLE_X;             // auger runs along the rim, straight over the hole
AX_Z    = SHELF_Z + 16;       // auger axis height
HOP_Y   = 26;                 // jar sits over the bracket
PETG    = [0.3,0.3,0.32];

module ycyl(r, y0, y1, x=AX_X, z=AX_Z) translate([x,y0,z]) rotate([-90,0,0]) cylinder(r=r, h=y1-y0);
module rbox(p, s, r=4) translate(p + [r,r,0]) linear_extrude(s[2]) offset(r) square([s[0]-2*r, s[1]-2*r]);

// existing bracket, mapped from its STL frame (rim slot top at Y=49.4, rim inner face at X=43,
// its hole end at Z=75.1) into this frame
module bracket() color([0.45,0.45,0.48])
    multmatrix([[-1,0,0,43],[0,0,-1,75.1],[0,-1,0,49.4],[0,0,0,1]]) import(BRACKET);

module tank() {
    color([0.08,0.1,0.16]) translate([-18.8,-120,-20]) cube([18.8,240,20]);            // rim
    color([0.75,0.9,0.95,0.3]) translate([-16.8,-120,-110]) cube([6,240,90]);          // glass
    color([0.2,0.5,0.85,0.16]) translate([-10.8,-120,-110]) cube([110,240,70]);        // water
    color([0.85,0.9,0.95,0.35]) difference() {                                         // lid
        translate([0,-120,LID_Z-4]) cube([100,240,4]);
        translate([HOLE_X,HOLE_Y,LID_Z-5]) cylinder(d=20, h=6);
        translate([HOLE_X,HOLE_Y,LID_Z-1.5]) cylinder(d=38, h=6);                     // stepped ring
        translate([-1,0,LID_Z-5]) cube([30,61,6]);                                    // square opening
    }
    color([0.25,0.25,0.27]) translate([HOLE_X,HOLE_Y,LID_Z-9]) difference() {         // funnel v6
        union() { cylinder(d=19, h=9); translate([0,0,9]) cylinder(d1=19, d2=35, h=10); }
        translate([0,0,-1]) cylinder(d=16.6, h=10); translate([0,0,9]) cylinder(d1=16.6, d2=32.6, h=10.01);
    }
}

module body_solid() {
    rbox([-27.8,-2,0], [79.8,66,SHELF_Z+34], 6);                                // base, sits on the rim
    translate([0,2,-11]) cube([5,58,11.01]);                                    // inner leg into the square opening
    translate([-27.8,-2,-40]) cube([9,66,40.01]);                                // back leg
    translate([25,HOP_Y,SHELF_Z+34]) cylinder(d=NECK_D+12, h=16);               // jar collar
    hull() { ycyl(9, HOLE_Y-12, 4); translate([AX_X-12,HOLE_Y-12,LID_Z+14]) cube([24,16,1]); }  // arm
    translate([AX_X-13,HOLE_Y-13,LID_Z+14]) cube([26,26,AX_Z-LID_Z-14]);        // flap chamber
    rbox([AX_X+12,HOLE_Y-14,LID_Z+14], [24,28,24], 3);                          // servo pod
}
module body() color(PETG) difference() {
    body_solid();
    ycyl(5.3, HOLE_Y-9, 50);                                                    // nano auger bore
    translate([25,HOP_Y,SHELF_Z+38]) cylinder(d=NECK_D+1, h=20);                // threaded jar socket
    hull() { translate([25,HOP_Y,SHELF_Z+38]) cylinder(d=56,h=1); translate([AX_X-4,HOP_Y-8,AX_Z]) cube([8,16,1]); }
    translate([AX_X-11,HOLE_Y-11,LID_Z+12]) cube([22,22,AX_Z-LID_Z-15]);       // flap chamber
    translate([AX_X-4,HOLE_Y-6,AX_Z-6]) cube([8,10,6]);                         // outlet
    translate([-22,2,SHELF_Z]) cube([70,58,30]);                                // motor + electronics bay
    translate([-18.8,-3,-0.01-40]) cube([18.8,70,40]);                           // rim slot (18.8 mm)
    for (y=[17.5, 42.5]) translate([-30,y,-10]) rotate([0,90,0]) cylinder(d=4.2, h=12);   // M4 thumbscrews
    if (CUT) translate([-200,-200,-200]) cube([200+AX_X,400,400]);
}

module auger() color([0.95,0.45,0.1]) translate([AX_X,HOLE_Y-6,AX_Z]) rotate([-90,0,0])
    linear_extrude(height=46-HOLE_Y, twist=-360*(46-HOLE_Y)/8, slices=260)
        union() { circle(2); intersection() { circle(4.9); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
module motor() {
    color([0.75,0.75,0.78]) translate([AX_X,46,AX_Z+8]) rotate([-90,0,0]) cylinder(d=28, h=19);
    color([0.15,0.35,0.85]) translate([AX_X-8,47,AX_Z+21]) cube([16,14,5]);
}
module boards() {
    color([0.1,0.45,0.2]) translate([-20,6,SHELF_Z+2]) cube([1.6,35,24]);      // ULN2003
    color([0.1,0.1,0.35]) translate([45,4,SHELF_Z+4]) cube([1.2,22.5,18]);     // ESP32-C3 SuperMini
}
module flap() color([0.92,0.92,0.92]) {
    translate([AX_X-6,HOLE_Y-9,AX_Z-9.5]) cube([12,13,2]);
    translate([AX_X-6,HOLE_Y+4,AX_Z-10.5]) rotate([0,90,0]) cylinder(r=2.5, h=20);
}
module servo() color([0.15,0.35,0.85]) translate([AX_X+15,HOLE_Y-12,LID_Z+17]) cube([12.2,22.8,16]);
module adapter() color([0.22,0.22,0.24]) translate([25,HOP_Y,SHELF_Z+50]) difference() {
    cylinder(d=NECK_D+14, h=10);
    for (a=[0:10:359]) rotate(a) translate([(NECK_D+14)/2+0.4,0,-1]) cylinder(d=2.4, h=12, $fn=12);
}
module jar() translate([25,HOP_Y,SHELF_Z+54]) {
    color([0.95,0.95,0.93,0.92]) translate([0,0,-4]) cylinder(d=NECK_D, h=12);
    color([0.95,0.95,0.93,0.92]) translate([0,0,6]) cylinder(d1=NECK_D+4, d2=JAR_D, h=6);
    color([0.95,0.95,0.93,0.92]) translate([0,0,12]) cylinder(d=JAR_D, h=84);
    color([0.1,0.45,0.75]) translate([0,0,30]) cylinder(d=JAR_D+0.6, h=46);
}
module thumbscrews() color([0.6,0.6,0.62]) for (y=[17.5, 42.5]) translate([-36,y,-10]) rotate([0,90,0]) cylinder(d=12, h=8, $fn=12);
module button() color([0.8,0.1,0.1]) translate([-27.3,40,SHELF_Z+24]) rotate([0,-90,0]) cylinder(d=12, h=3);

if (TANK) tank();
body(); thumbscrews(); auger(); motor(); flap(); servo(); adapter(); button();
if (CUT) boards(); else jar();
