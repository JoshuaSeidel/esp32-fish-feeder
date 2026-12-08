// ESP32 fish feeder — MOCKUP v7: sleek, organic one-piece body (visual only, not printable yet).
// Same fit as v6: built-in rim clamp (18.8 mm slot, inner leg into the lid's square opening,
// 2 thumbscrews 10 mm below the rim top), nano auger along the rim, enclosed servo + wire,
// 65 deg drop into a spout whose tip sits inside the lid funnel's flare.
// Frame: x = in from the back rim's inner face, y = along the rim, z = up, rim top at z = 0.
// ASSUMED: hole centre 41.5 mm left of the square opening's edge, lid top 6 mm below rim top.
XRAY = false;
CUT  = false;   // slice along the auger to show the inside
TANK = true;
$fn = 96;

HOLE   = [28, -41.5];
LID_Z  = -6;
AX_Z   = 34;                 // auger axis
JAR    = [25, 26];           // jar axis (x, y)
NECK_D = 68.5;
JAR_D  = 89;
COLLAR_Z = 52;
BODY   = XRAY ? [0.3,0.3,0.32,0.3] : [0.24,0.24,0.26];
ACCENT = [0.62,0.64,0.66];

module tank() {
    color([0.08,0.1,0.16]) translate([-18.8,-120,-20]) cube([18.8,240,20]);
    color([0.75,0.9,0.95,0.3]) translate([-16.8,-120,-110]) cube([6,240,90]);
    color([0.2,0.5,0.85,0.16]) translate([-10.8,-120,-110]) cube([110,240,70]);
    color([0.85,0.9,0.95,0.35]) difference() {
        translate([0,-120,LID_Z-4]) cube([100,240,4]);
        translate([HOLE[0],HOLE[1],LID_Z-5]) cylinder(d=20, h=6);
        translate([HOLE[0],HOLE[1],LID_Z-1.5]) cylinder(d=38, h=6);
        translate([-1,0,LID_Z-5]) cube([30,61,6]);
    }
    color([0.25,0.25,0.27]) translate([HOLE[0],HOLE[1],LID_Z-9]) difference() {
        union() { cylinder(d=19, h=9); translate([0,0,9]) cylinder(d1=19, d2=35, h=10); }
        translate([0,0,-1]) cylinder(d=16.6, h=10); translate([0,0,9]) cylinder(d1=16.6, d2=32.6, h=10.01);
    }
}

// ---------- the body: three hulls that blend into one form ----------
module pedestal()      // soft tapered pedestal that grows into the jar collar
    hull() {
        for (p = [[-14,12],[-14,50]]) translate([p[0],p[1],0]) cylinder(r=12, h=1);
        translate([JAR[0]+4,JAR[1],0]) scale([1,1.25,1]) cylinder(r=26, h=1);
        translate([-14,31,20]) scale([1,1.6,1]) sphere(r=14);
        translate([JAR[0],JAR[1],COLLAR_Z-6]) cylinder(d=NECK_D+12, h=6);
    }
module neck()          // tapered neck carrying the auger along the rim
    hull() {
        translate([HOLE[0],8,AX_Z]) sphere(r=11);
        translate([HOLE[0],HOLE[1]+6,AX_Z]) sphere(r=10);
    }
module head()          // rounded head: flap + servo inside, tapering into the drop spout
    hull() {
        translate([HOLE[0]+4,HOLE[1],AX_Z-2]) sphere(r=17);
        translate([HOLE[0]+4,HOLE[1],AX_Z-14]) sphere(r=17);
        translate([HOLE[0],HOLE[1],-1]) cylinder(d=20, h=1);
    }
module clamp() {       // rim hook with rounded edges
    hull() for (y=[6,56]) translate([0,y,-11]) cylinder(r=2.5, h=11.01, $fn=24);                         // inner leg
    hull() for (y=[0,62], z=[-38,0]) translate([-23.3,y,z]) rotate([0,90,0]) cylinder(r=4.5, h=0.01, $fn=24) ;
    hull() for (y=[0,62], z=[-38,0]) translate([-23.3,y,z]) sphere(r=4.5, $fn=24);                        // back leg
    hull() for (y=[0,62]) { translate([-23.3,y,-0.5]) sphere(r=4.5,$fn=24); translate([2.5,y,-0.5]) sphere(r=4.5,$fn=24); }
}
module body() color(BODY) render() difference() {
    union() { pedestal(); neck(); head(); clamp(); }
    translate([-18.8,-10,-45]) cube([18.8,80,45]);                               // rim slot
    translate([JAR[0],JAR[1],COLLAR_Z-4]) cylinder(d=NECK_D+1, h=10);            // threaded jar socket
    translate([HOLE[0],HOLE[1],-2]) cylinder(d=12, h=AX_Z-24);                   // spout bore
    if (CUT) translate([-100,-100,-60]) cube([100+HOLE[0],250,250]);
}

// ---------- parts ----------
module jar_ring() color(ACCENT) translate([JAR[0],JAR[1],COLLAR_Z]) difference() {
    hull() { cylinder(d=NECK_D+13, h=9); translate([0,0,1]) cylinder(d=NECK_D+15, h=7); }
    for (a=[0:12:359]) rotate(a) translate([(NECK_D+15)/2+0.2,0,-1]) cylinder(d=2.6, h=12, $fn=16);
}
module jar() translate([JAR[0],JAR[1],COLLAR_Z+4]) {
    color([0.95,0.95,0.93]) translate([0,0,-4]) cylinder(d=NECK_D, h=12);
    color([0.95,0.95,0.93]) translate([0,0,6]) cylinder(d1=NECK_D+4, d2=JAR_D, h=6);
    color([0.95,0.95,0.93]) translate([0,0,12]) cylinder(d=JAR_D, h=84);
    color([0.1,0.45,0.75]) translate([0,0,30]) cylinder(d=JAR_D+0.6, h=46);
}
module knobs() color(ACCENT) for (y=[17.5,42.5]) translate([-34,y,-10]) rotate([0,90,0])
    hull() { cylinder(d=13, h=4, $fn=40); translate([0,0,4]) cylinder(d=11, h=2, $fn=40); }
module feed_button() {   // big round button on the back slope, with a status light ring
    translate([-26.5,31,22]) rotate([0,-70,0]) {
        color([0.55,0.85,0.95]) cylinder(d=17, h=0.8);
        color(ACCENT) translate([0,0,0.2]) cylinder(d=13.5, h=2.2);
    }
}
module internals() {
    color([0.95,0.45,0.1]) translate([HOLE[0],HOLE[1]-6,AX_Z]) rotate([-90,0,0])
        linear_extrude(height=56, twist=-360*56/8, slices=240)
            union() { circle(2); intersection() { circle(4.9); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
    color([0.75,0.75,0.78]) translate([HOLE[0],48,AX_Z+8]) rotate([-90,0,0]) cylinder(d=28, h=19);   // stepper
    color([0.15,0.35,0.85]) translate([HOLE[0]+4,HOLE[1]-11.4,AX_Z-20]) cube([12.2,22.8,16]);        // servo
    color([0.92,0.92,0.92]) translate([HOLE[0]-6,HOLE[1]-7,AX_Z-8.5]) cube([12,13,2]);               // flap
    color([0.85,0.35,0.1]) hull() { translate([HOLE[0]+15,HOLE[1]+8,AX_Z-6]) sphere(1.2); translate([HOLE[0]-4,6,AX_Z-6]) sphere(1.2); } // servo wire
    if (!CUT) color([0.1,0.45,0.2]) translate([-20,18,4]) cube([1.6,30,24]);                                  // ULN2003
    if (!CUT) color([0.1,0.1,0.35]) translate([-8,40,4]) cube([22.5,1.2,18]);                                 // ESP32-C3
}

if (TANK) tank();
body(); jar_ring(); if (!CUT) { knobs(); feed_button(); }
if (XRAY || CUT) internals(); else jar();
