// ESP32 fish feeder v10 — fully modular concept (visual review model, not printable yet).
//
//  CORE            jar socket + hopper + ESP32/driver + button + USB-C. Back: dovetail slot (mount).
//                  Bottom: TURRET port — hopper outlet + 8-pin connector; dispense module locks in
//                  at any 15 deg step (24 detents), so the spout can point front / left / right / back.
//  DISPENSE MODULE carries its own motor, auger cartridge, sealed flap + servo and spout-tip socket:
//                  DROP (straight down, right under the feeder), ARM-45, ARM-80.
//  AUGER CARTRIDGE nano 0.5 mm / small pellet 1-2 mm (slides into any dispense module).
//  SPOUT TIP       lid-hole tip / open-water drip tip (bayonet, fits any dispense module).
//  MOUNT           rim hook (rimmed tanks) / glass clamp (rimless), each with a vertical dovetail rail
//                  so the core height is adjustable; core slides on and locks with a thumbscrew.
// Frame: x = in from the back rim's inner face, y = along the rim, z = up, rim top at z = 0.
MODE = "catalog";   // catalog | rimmed_lid | rimmed_right | rimless_drop
$fn = 56;

HOLE = [28, -41.5];
CX = 17; CY = 0;            // core axis
CZ = 42;                    // core bottom height above the rim top
NECK_D = 68.5; JAR_D = 89;
GLASS = 10;

C_CORE = [0.22,0.22,0.24];
C_MOD  = [0.36,0.36,0.38];
C_MNT  = [0.85,0.45,0.15];
C_MNT2 = [0.25,0.6,0.35];

// ---------------- CORE ----------------
module core() color(C_CORE) difference() {
    hull() {
        translate([0,0,0]) cylinder(d=60, h=2);
        translate([0,0,20]) scale([1,1,0.6]) sphere(d=74);
        translate([0,0,40]) cylinder(d=88, h=12);
    }
    translate([0,0,46]) cylinder(d=80.6, h=20);                               // standard bayonet socket (jar adapters)
    translate([0,0,-1]) cylinder(d=40.4, h=6);                                // turret port
    translate([-38,-9,14]) cube([8,18,20]);                                   // dovetail slot (back)
}
module jar() {
    color([0.95,0.95,0.93]) cylinder(d=NECK_D, h=12);
    color([0.95,0.95,0.93]) translate([0,0,12]) cylinder(d1=NECK_D+4, d2=JAR_D, h=6);
    color([0.95,0.95,0.93]) translate([0,0,18]) cylinder(d=JAR_D, h=84);
    color([0.1,0.45,0.75]) translate([0,0,36]) cylinder(d=JAR_D+0.6, h=46);
}
module button() color([0.55,0.85,0.95]) translate([-30,18,22]) rotate([0,-70,0]) cylinder(d=16, h=3);

// ---------------- JAR ADAPTERS ----------------
// Core top = one standard 82 mm bayonet socket. Each adapter: bayonet below, container's own thread
// on top, internal funnel down to the core hopper. Generated from 3 numbers per container
// (thread crest diameter, pitch, clearance) - the test-ring workflow measures them.
ADAPTERS = [   // [label, thread crest dia, pitch, jar body dia for the render]
    ["Xtreme Nano 9 oz (measured)", 68.5, 5.0,     89],
    ["38-400", 38.0, 25.4/6, 48],  ["43-400", 43.0, 25.4/6, 54],  ["48-400", 48.0, 25.4/6, 60],
    ["53-400", 53.0, 25.4/6, 64],  ["58-400", 58.0, 25.4/6, 70],  ["63-400", 63.0, 25.4/6, 76],
    ["70-400", 70.0, 25.4/6, 84],  ["83-400", 83.0, 25.4/6, 96],  ["89-400", 89.0, 25.4/6, 100]];
module jar_adapter(i) let(d = ADAPTERS[i][1]) color([0.62,0.64,0.66]) difference() {
    union() {
        cylinder(d=80, h=6);                                                   // bayonet ring (fits every core)
        for (a=[0,120,240]) rotate(a) translate([40,0,1]) cube([4,8,4], center=true);   // bayonet lugs
        hull() { translate([0,0,5]) cylinder(d=80, h=1); translate([0,0,10]) cylinder(d=d+9, h=14); }
    }
    translate([0,0,12]) cylinder(d=d+0.8, h=20);                               // container thread socket
    translate([0,0,10.5]) difference() { cylinder(d=d+0.8, h=2); cylinder(d=d-7, h=2); }   // gasket seat
    hull() { translate([0,0,-1]) cylinder(d=56, h=1); translate([0,0,12]) cylinder(d=min(d-6, 74), h=0.1); }   // funnel
    for (a=[0:12:359]) rotate(a) translate([(d+9)/2+0.3,0,12]) cylinder(d=2.4, h=14, $fn=12);           // grip ribs
}
module gasket(i) color([0.05,0.05,0.05]) translate([0,0,10.6]) difference() { cylinder(d=ADAPTERS[i][1]+0.4, h=1.8); translate([0,0,-1]) cylinder(d=ADAPTERS[i][1]-6.6, h=4); }
module jar_generic(neck, body) {
    color([0.95,0.95,0.93]) cylinder(d=neck, h=12);
    color([0.95,0.95,0.93]) translate([0,0,12]) cylinder(d1=neck+4, d2=body, h=6);
    color([0.95,0.95,0.93]) translate([0,0,18]) cylinder(d=body, h=70);
}

// ---------------- DISPENSE MODULES (local frame: turret centre at origin, arm along +x) ----------------
module collar() {                                     // turret plug + motor housing
    cylinder(d=40, h=6);
    hull() { translate([0,0,-2]) cylinder(d=44, h=2); translate([-10,0,-22]) scale([1.05,1,1]) sphere(r=18); }   // motor sits below the auger line
}
module head(at) translate([at,0,0]) hull() {          // sealed flap + servo head, tapering into the tip socket
    translate([0,0,-12]) sphere(r=14);
    translate([0,-9,-16]) scale([1.35,0.95,1]) sphere(r=12);       // servo pod (fits SG90)
    translate([0,0,-32]) cylinder(d=24, h=1);
}
module tip_socket(at) translate([at,0,-33]) difference() { cylinder(d=24, h=1); }
module dispense(len) color(C_MOD) {
    collar();
    if (len > 0) hull() { translate([0,0,-14]) sphere(r=10); translate([len,0,-12]) sphere(r=9); }
    head(len > 0 ? len : 22);
}
module mod_drop()  dispense(0);
module mod_arm45() dispense(45);
module mod_arm80() dispense(80);

// ---------------- AUGER CARTRIDGES ----------------
module cartridge(bore, aug, pitch, col, L=60) color(col) rotate([0,90,0]) {
    difference() { cylinder(d=16, h=L); translate([0,0,-1]) cylinder(d=bore, h=L+2); }
    translate([0,0,-10]) linear_extrude(height=L+6, twist=-360*(L+6)/pitch, slices=240)
        union() { circle(2); intersection() { circle(aug/2); polygon([[0,0],[aug,-aug/2],[aug,aug],[-aug/2,aug]]); } }
}

// ---------------- SPOUT TIPS ----------------
module tip_lid()  color(C_MNT)  difference() { union() { cylinder(d=24, h=3); translate([0,0,-16]) cylinder(d=18.4, h=16.01); } translate([0,0,-17]) cylinder(d=13, h=21); }
module tip_open() color(C_MNT2) difference() { union() { cylinder(d=24, h=3); translate([0,0,-8]) cylinder(d1=19, d2=17, h=8.01); } translate([0,0,-9]) cylinder(d=13, h=13); }

// ---------------- MOUNTS (with dovetail rail) ----------------
module rail(x) translate([x,-8,0]) hull() { cube([6,16,1]); translate([0,0,CZ+40]) cube([6,16,1]); }
SLIDE = 0;   // 0..25 mm: core slides in/out across the rim (reach adjustment)
module carriage(x, ry) {      // rail base riding in the track, thumbscrew lock
    translate([x, ry-12, 5]) cube([10, 24, 4]);
    translate([x, 0, 0]) translate([0,ry,0]) rail(0);
    color([0.6,0.6,0.62]) translate([x+5, ry+12, 7]) rotate([-90,0,0]) cylinder(d=10, h=4);
}
module mount_rimmed(ry=31) {   // rim hook; the rail rides a 25 mm slide track across the rim
    color(C_MNT) difference() {
        union() {
            translate([-27.8,4,0]) cube([42.8,54,5]);
            hull() for (y=[6,56]) translate([2.5,y,-11]) cylinder(r=2.5, h=11.01, $fn=20);
            hull() for (y=[4,58], z=[-38,2]) translate([-23.3,y,z]) sphere(r=4.5, $fn=20);
            for (dy=[-13,13]) translate([-26,ry+dy-1.5,5]) cube([40,3,3]);        // slide track
        }
        translate([-18.8,-10,-50]) cube([18.8,80,50]);
    }
    color(C_MNT) carriage(-24+SLIDE, ry);
    color([0.6,0.6,0.62]) for (y=[18.5,43.5]) translate([-36,y,-10]) rotate([0,90,0]) cylinder(d=12, h=4);
}
JAW = 16;   // clamp opening: fits 4-15 mm glass via the screw pad
module mount_rimless() {
    color(C_MNT2) difference() {
        union() {
            translate([-JAW-12,4,0]) cube([JAW+27,54,5]);
            hull() for (y=[6,56], z=[-26,0]) translate([2,y,z]) sphere(r=2, $fn=16);          // inner jaw
            hull() for (y=[4,58], z=[-30,2]) translate([-JAW-6,y,z]) sphere(r=4.5, $fn=20);    // outer jaw
            for (dy=[-13,13]) translate([-JAW-10,31+dy-1.5,5]) cube([40,3,3]);              // slide track
        }
        translate([-JAW,-10,-50]) cube([JAW,80,50]);
    }
    color([0.15,0.15,0.15]) translate([-GLASS-3,10,-24]) cube([3,42,18]);                   // screw pad (pushes glass)
    color([0.6,0.6,0.62]) for (y=[18.5,43.5]) translate([-JAW-14,y,-15]) rotate([0,90,0]) { cylinder(d=12,h=4); cylinder(d=4,h=JAW-GLASS+12); }
    color(C_MNT2) carriage(-JAW-8+SLIDE, 31);
}
// ---------------- assemblies ----------------
module feeder(ang, modsel, tip, y0=31) translate([CX+SLIDE,y0,CZ]) {
    core(); translate([0,0,46]) { jar_adapter(0); gasket(0); } translate([0,0,58]) jar(); button();
    rotate([0,0,ang]) {
        if (modsel == 0) mod_drop(); if (modsel == 1) mod_arm45(); if (modsel == 2) mod_arm80();
        at = modsel == 0 ? 22 : modsel == 1 ? 45 : 80;
        translate([at,0,-33]) { if (tip == 0) tip_lid(); else tip_open(); }
    }
}
module rim_ctx()   color([0.08,0.1,0.16]) translate([-18.8,-110,-20]) cube([18.8,260,20]);
module lid_ctx()   color([0.85,0.9,0.95,0.4]) difference() { translate([0,-110,-10]) cube([110,260,4]); translate([HOLE[0],HOLE[1],-11]) cylinder(d=20,h=6); }
module glass_ctx() { color([0.75,0.9,0.95,0.5]) translate([-GLASS,-110,-120]) cube([GLASS,260,120]);
                     color([0.2,0.5,0.85,0.18]) translate([0,-110,-120]) cube([110,260,95]); }

if (MODE == "rimmed_lid")   { rim_ctx(); lid_ctx(); mount_rimmed(2); feeder(-75, 1, 0, 2); }
if (MODE == "rimmed_right") { rim_ctx(); lid_ctx(); mount_rimmed(31); feeder(0, 2, 1); }
if (MODE == "rimless_drop") { glass_ctx(); mount_rimless(); translate([4,0,0]) feeder(0, 0, 1, 31); }
if (MODE == "catalog") {
    // row 1: core + jar
    translate([0,0,60]) { core(); translate([0,0,70]) jar_adapter(0); translate([0,0,130]) jar(); }
    // jar adapters for other containers
    for (k = [0:2]) let(i = [1,4,9][k]) translate([-140 + k*110, 120, 60]) { jar_adapter(i); translate([0,0,60]) jar_generic(ADAPTERS[i][1], ADAPTERS[i][3]); }
    // row 2: dispense modules
    translate([-90,-120,0]) mod_drop(); translate([10,-120,0]) mod_arm45(); translate([120,-120,0]) mod_arm80();
    // row 3: auger cartridges + spout tips
    translate([-60,-220,-10]) cartridge(10.4, 9.8, 8, [0.95,0.45,0.1]);
    translate([-60,-250,-10]) cartridge(14, 13.4, 12, [0.95,0.75,0.1]);
    translate([60,-235,-10]) tip_lid(); translate([100,-235,-10]) tip_open();
    // row 4: mounts
    translate([170,40,0]) mount_rimmed(); translate([170,150,0]) mount_rimless();
}
