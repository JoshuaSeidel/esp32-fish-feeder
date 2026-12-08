// ESP32 fish feeder — MOCKUP v3: over the rim + lid, outlet over the lid's round feeding hole.
// Visual only, not the printable model. X points into the tank, Z up, rim top at z = 0.
//
// Measured: 75g Marineland rim 18.8 mm wide, inner lip 11 mm deep, thumbscrews 10 mm below
//           rim top (feeder_rim_mount_75gal_v11.stl); lid funnel v6 = 19 mm tube, 35 mm flare.
//           Feeding hole centre 28 mm in from the rim's inner edge; rectangular bracket opening
//           31.5 mm from the hole edge; wall 82.5 mm (3.25 in) behind the rim; jar neck 68.5 mm
//           across crests (70-400 likely, pitch being checked with test rings).
// ASSUMED: lid top 6 mm below rim top; jar body ~89 mm wide (listing).
CUT  = false;
TANK = true;
WALL = true;
$fn = 72;

RIM_OUT = 8; RIM_W = 18.8; RIM_IN = RIM_OUT + RIM_W;
LID_Z  = -6;                    // ASSUMED
FUN_X  = RIM_IN + 28;           // measured
ZC     = 22;                    // auger axis
HOPX   = 6;                     // hopper axis (jar overhangs behind the rim; wall is 82 mm back)
JAR_D  = 89;                    // jar body
NECK_D = 68.5;                  // measured thread crests
PETG   = [0.3,0.3,0.32];

module xcyl(r, x0, x1, y=0, z=ZC) translate([x0,y,z]) rotate([0,90,0]) cylinder(r=r, h=x1-x0);
module rbox(p, s, r=4) translate(p + [r,r,0]) linear_extrude(s[2]) offset(r) square([s[0]-2*r, s[1]-2*r]);

// ---------------- tank context ----------------
module tank() {
    color([0.08,0.1,0.16]) translate([RIM_OUT,-90,-20]) cube([RIM_W,180,20]);            // rim
    color([0.75,0.9,0.95,0.3]) translate([10,-90,-110]) cube([6,180,90]);                // glass
    color([0.2,0.5,0.85,0.16]) translate([16,-90,-110]) cube([110,180,70]);              // water
    color([0.85,0.9,0.95,0.35]) difference() {                                           // lid
        translate([RIM_IN,-90,LID_Z-4]) cube([100,180,4]);
        translate([FUN_X,0,LID_Z-5]) cylinder(d=19.4, h=6);
        translate([RIM_IN+4,9.7+31.5,LID_Z-5]) cube([40,45,6]);                          // bracket opening
    }
    if (WALL) color([0.93,0.9,0.86]) translate([RIM_OUT-82.5-6,-90,-110]) cube([6,180,300]);        // wall
    color([0.25,0.25,0.27]) translate([FUN_X,0,LID_Z-9]) difference() {                 // existing funnel v6
        union() { cylinder(d=19, h=9); translate([0,0,9]) cylinder(d1=19, d2=35, h=10); }
        translate([0,0,-1]) cylinder(d=16.6, h=9.01+1); translate([0,0,9]) cylinder(d1=16.6, d2=32.6, h=10.01);
    }
}

// ---------------- feeder body ----------------
module body_solid() {
    // base: houses motor + electronics, sits on the rim
    rbox([-34,-36,0], [72,72,40], 8);
    // hopper collar on top
    translate([HOPX,0,40]) cylinder(d=NECK_D+12, h=18);
    // outlet arm reaching over the lid to the funnel (underside clears the funnel flare)
    hull() { xcyl(9, 30, FUN_X+12); translate([30,-12,LID_Z+14]) cube([FUN_X+12-30,24,1]); }
    translate([FUN_X-14,-13,LID_Z+14]) cube([26,26,ZC-LID_Z-14]);
    rbox([FUN_X-15,12,LID_Z+14], [28,24,24], 3);                  // servo pod
    // rim clamp: plate, inner lip, outer leg with thumbscrews
    translate([0,-25,-0.01]) cube([RIM_IN+5,50,1]);
    translate([RIM_IN,-25,-11]) cube([5,50,11]);
    translate([-4,-25,-24]) cube([6,50,24]);
}
module body() color(PETG) difference() {
    body_solid();
    xcyl(5.3, -14, FUN_X+9);                                                       // auger bore (nano pellets)
    translate([HOPX,0,44]) cylinder(d=NECK_D+1, h=20);                            // threaded jar socket
    hull() { translate([HOPX,0,44]) cylinder(d=58,h=1); translate([HOPX-8,-4,ZC]) cube([16,8,1]); }  // hopper funnel
    translate([FUN_X-11,-11,LID_Z+12]) cube([20,22,ZC-LID_Z-15]);               // flap chamber
    translate([FUN_X-6,-4,ZC-6]) cube([10,8,6]);                                 // outlet hole
    difference() { translate([-30,-32,4]) cube([64,64,32]); translate([-10,-14,0]) cube([44,28,40]); }   // motor + electronics bay around the auger
    translate([-35,-8,6]) cube([4,16,7]);                                        // USB-C
    if (CUT) translate([-200,-200,-200]) cube([400,200,400]);
}

// ---------------- parts ----------------
module auger() color([0.95,0.45,0.1]) {
    xcyl(4, -9, -3);
    translate([-3,0,ZC]) rotate([0,90,0]) linear_extrude(height=FUN_X+6, twist=-360*(FUN_X+6)/8, slices=220)
        union() { circle(2); intersection() { circle(4.9); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
}
module motor() {
    color([0.75,0.75,0.78]) translate([-29,0,ZC+8]) rotate([0,90,0]) cylinder(d=28, h=19);
    color([0.15,0.35,0.85]) translate([-28,-8,ZC+21]) cube([14,16,5]);
}
module boards() {
    color([0.1,0.45,0.2]) translate([-10,-30,5]) cube([24,1.6,35]);      // ULN2003 (vertical, -Y wall)
    color([0.1,0.1,0.35]) translate([-10,28,6]) cube([22.5,1.2,18]);      // ESP32-C3 SuperMini (+Y wall)
}
module flap() color([0.92,0.92,0.92]) {
    translate([FUN_X-9,-6,ZC-9.5]) cube([13,12,2]);
    translate([FUN_X+4,-6,ZC-10.5]) rotate([-90,0,0]) cylinder(r=2.5, h=19);
}
module servo() color([0.15,0.35,0.85]) translate([FUN_X-13,19,LID_Z+17]) cube([22.8,12.2,16]);
module adapter() color([0.22,0.22,0.24]) translate([HOPX,0,58]) difference() {
    cylinder(d=NECK_D+14, h=10);
    for (a=[0:10:359]) rotate(a) translate([(NECK_D+14)/2+0.4,0,-1]) cylinder(d=2.4, h=12, $fn=12);
}
module jar() translate([HOPX,0,62]) {     // Xtreme Nano 9 oz, upside down
    color([0.95,0.95,0.93,0.92]) translate([0,0,-4]) cylinder(d=NECK_D, h=12);
    color([0.95,0.95,0.93,0.92]) translate([0,0,6]) cylinder(d1=NECK_D+4, d2=JAR_D, h=6);
    color([0.95,0.95,0.93,0.92]) translate([0,0,12]) cylinder(d=JAR_D, h=84);
    color([0.1,0.45,0.75]) translate([0,0,30]) cylinder(d=JAR_D+0.6, h=46);   // label
    color([0.55,0.35,0.2]) if (CUT) translate([0,0,6]) cylinder(d=JAR_D-4, h=40);
}
module button() color([0.8,0.1,0.1]) translate([-34.5,18,26]) rotate([0,-90,0]) cylinder(d=12, h=3);
module thumbscrews() color([0.6,0.6,0.62]) for (y=[-12.5,12.5]) translate([-10,y,-10]) rotate([0,90,0]) cylinder(d=12, h=6, $fn=12);

if (TANK) tank();
body(); auger(); motor(); flap(); servo(); adapter(); jar(); button(); thumbscrews();
if (CUT) color([0.1,0.1,0.35]) translate([0,28,6]) cube([22.5,1.2,18]);   // only the +Y board shows in the cutaway
