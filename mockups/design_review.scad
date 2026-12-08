// ESP32 fish feeder — DESIGN REVIEW model (v8). Shows every piece before anything is printed.
// MODE = "assembled" | "exploded" | "plates" (printed pieces laid out in print orientation)
// Frame: x = in from the back rim's inner face, y = along the rim, z = up, rim top at z = 0.
// Measured: rim 18.8 mm, inner leg 11 mm into the square lid opening, thumbscrews 10 mm below rim
// top / 25 mm apart, feeding hole 28 mm in from the rim, jar neck 68.5 mm (5.0 mm pitch, 0.75 mm
// clearance from test ring round 2). ASSUMED: hole centre 41.5 mm left of the square opening's edge,
// round hole ID ~20 mm (the 19 mm OD funnel tube fits it). The down-spout replaces the funnel.
MODE = "exploded";
$fn = 64;

T      = 8;                  // base plate thickness (body sits on it)
AZ     = 38;                 // auger axis height
HOLE   = [28, -41.5];
J      = [28, 30];           // jar axis
NECK_D = 68.5;
JAR_D  = 89;
SOCK_Z = 71;                 // threaded jar socket bottom
TOP_Z  = 83;                 // collar top
SPOUT_OD = 18.4;             // down-spout goes straight into the round lid hole (funnel removed)
SPOUT_L  = 16;               // length below the rim top

PETG  = [0.22,0.22,0.24];
PETG2 = [0.34,0.34,0.36];    // second shade so neighbouring printed pieces read apart
BUY   = [0.72,0.74,0.78];

// ---------------- printed pieces ----------------
module foot2d() hull() {     // shared outline of body bottom and base plate
    for (p = [[-14,10],[-14,52]]) translate(p) circle(r=11);
    translate([30,31]) scale([1,1.15]) circle(r=26);
}
module pedestal() hull() {
    translate([0,0,T]) linear_extrude(1) foot2d();
    translate([-8,31,T+24]) scale([1,1.7,1]) sphere(r=12);
    translate([J[0],J[1],SOCK_Z-8]) cylinder(d=NECK_D+12, h=TOP_Z-SOCK_Z+8);
}
module neck() hull() {
    translate([28,10,AZ]) sphere(r=10);
    translate([28,HOLE[1]+6,AZ]) sphere(r=9.5);
    translate([12,10,AZ-8]) sphere(r=6);                     // wire channel lobe
    translate([12,HOLE[1]+6,AZ-8]) sphere(r=6);
}
module head_shape() hull() {
    translate([30,HOLE[1],AZ-4]) sphere(r=15);
    translate([30,HOLE[1],AZ-17]) sphere(r=14);
    hull() for (x=[-6,14]) translate([x,HOLE[1],AZ-9]) scale([0.6,0.5,1]) sphere(r=19);   // servo pocket lobe: fits SG90 (22.6 x 12.2, tabs 31.8)
    translate([HOLE[0],HOLE[1],T]) cylinder(d=22, h=1);          // spout foot
}
HATCH_X = 42;   // flap access cover: head beyond this x
COVER_X = 0;    // servo cover: head behind this x
module body() color(PETG) render() difference() {
    union() { pedestal(); neck(); head_shape(); }
    translate([HATCH_X,HOLE[1]-30,0]) cube([100,60,200]);                                  // hatch split
    translate([COVER_X-100,HOLE[1]-30,0]) cube([100,60,200]);                              // cover split
    translate([J[0],J[1],SOCK_Z]) cylinder(d=NECK_D+2, h=20);                             // jar socket
    translate([J[0],J[1],SOCK_Z+0.5]) cylinder(d=58, h=1, center=true);
    translate([HOLE[0],HOLE[1],T-1]) cylinder(d=12, h=12);                                // spout bore
    translate([0,0,T-1]) linear_extrude(16) offset(-3) foot2d();                          // electronics bay (open bottom)
    translate([-25,24,T+14]) rotate([0,-70,0]) cylinder(d=16.2, h=10);                    // button hole
    translate([-27,46,T+4]) cube([8,10,6]);                                               // USB-C
}
module flap_hatch() color(PETG2) render() intersection() { head_shape(); translate([HATCH_X,HOLE[1]-30,0]) cube([100,60,200]); }
module servo_cover() color(PETG2) render() intersection() {
    head_shape(); translate([COVER_X-100,HOLE[1]-30,0]) cube([100,60,200]);
}
module base() color(PETG2) render() difference() {
    union() {
        linear_extrude(T) { foot2d(); hull() { translate([28,8]) circle(r=10); translate(HOLE) circle(r=12); } }   // plate runs under the arm
        translate([HOLE[0],HOLE[1],-SPOUT_L]) cylinder(d=SPOUT_OD, h=SPOUT_L+0.01);          // down-spout into the lid hole
        hull() for (y=[6,56]) translate([2.5,y,-11]) cylinder(r=2.5, h=11.01, $fn=24);      // inner leg
        hull() for (y=[4,58], z=[-38,T-3]) translate([-23.3,y,z]) sphere(r=4.5, $fn=24);     // back leg
    }
    translate([-18.8,-10,-50]) cube([18.8,80,50]);                                       // rim slot
    translate([HOLE[0],HOLE[1],-SPOUT_L-1]) cylinder(d=13, h=SPOUT_L+T+2);                // spout bore (1 mm wider than the body's, so nothing catches)
    for (y=[18.5,43.5]) translate([-35,y,-10]) rotate([0,90,0]) cylinder(d=4.2, h=20);   // thumbscrews
}
module auger() color([0.95,0.45,0.1]) rotate([-90,0,0]) {
    cylinder(d=6, h=6);
    translate([0,0,6]) linear_extrude(height=80, twist=-360*80/8, slices=300)
        union() { circle(2); intersection() { circle(4.8); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
    translate([0,0,86]) cylinder(d=3, h=3);
}
module flap() color([0.92,0.92,0.92]) {
    translate([-7,-6,0]) cube([14,13,2]);
    translate([-12,7,-1]) rotate([0,90,0]) cylinder(r=3, h=19);
}

// ---------------- bought parts ----------------
module motor()  { color(BUY) rotate([-90,0,0]) cylinder(d=28, h=19); color([0.15,0.35,0.85]) translate([-8,2,12]) cube([16,14,5]); }
module servo()  color([0.15,0.35,0.85]) { translate([-12.3,-6.1,-11.3]) cube([24.6,12.2,22.6]); translate([-12.3+17.4,-6.1,-15.9]) cube([2.6,12.2,31.8]); }
module uln()    color([0.1,0.45,0.2]) cube([35,32,1.6]);
module esp()    color([0.1,0.1,0.35]) cube([18,22.5,1.2]);
module button() color([0.55,0.85,0.95]) rotate([0,-70,0]) cylinder(d=16, h=18);
module screw()  color(BUY) rotate([0,90,0]) { cylinder(d=12, h=4); cylinder(d=4, h=20); }
module jar()    {
    color([0.95,0.95,0.93]) cylinder(d=NECK_D, h=12);
    color([0.95,0.95,0.93]) translate([0,0,12]) cylinder(d1=NECK_D+4, d2=JAR_D, h=6);
    color([0.95,0.95,0.93]) translate([0,0,18]) cylinder(d=JAR_D, h=84);
    color([0.1,0.45,0.75]) translate([0,0,36]) cylinder(d=JAR_D+0.6, h=46);
}

module label(t, p) {}   // callouts are added in the review sheet instead


// =================== MODULAR SYSTEM (v9) ===================
// Feeder CORE (body + core base + flap/servo/auger) is the same on every tank.
// Interchangeable modules attach to standard interfaces:
//   MOUNT   -> 4x M3 heat-set inserts in the core base, 40 x 30 mm pattern; mounts have 12 mm slots
//              so the reach over the tank is adjustable.
//   SPOUT   -> bayonet socket (24 mm) under the head: lid-hole tip or open-water drip tip.
//   AUGER   -> 16 mm cartridge bore: sleeve + auger pair slides in from the motor end
//              (nano 0.5 mm pellets, or small 1-2 mm pellets).
MT   = 5;                           // mount plate thickness (core base sits on it)
CB   = T - MT;                      // core base thickness (3 mm)
PAT  = [[2,16],[2,46],[32,16],[32,46]];   // M3 insert pattern (x, y): 30 mm across the rim x 30 mm along it
module core_base() color(PETG2) render() difference() {
    translate([0,0,MT]) linear_extrude(CB) { foot2d(); hull() { translate([28,8]) circle(r=10); translate(HOLE) circle(r=12); } }
    for (p = PAT) translate([p[0],p[1],MT-1]) cylinder(d=4.2, h=CB+2);           // heat-set inserts
    translate([HOLE[0],HOLE[1],MT-1]) cylinder(d=24.4, h=CB+2);                   // spout bayonet socket
}
module mount_plate2d(x0, x1) hull() { translate([x0, 4]) square([x1-x0, 54]); }
module slots() for (p = PAT) hull() for (dx = [-6, 6]) translate([p[0]+dx, p[1], -1]) cylinder(d=3.4, h=MT+2);
module mount_rimmed() color([0.85,0.45,0.15]) render() difference() {     // Marineland 75g rimmed tank
    union() {
        linear_extrude(MT) mount_plate2d(-27.8, 40);
        hull() for (y=[6,56]) translate([2.5,y,-11]) cylinder(r=2.5, h=11.01, $fn=24);       // inner leg
        hull() for (y=[4,58], z=[-38,MT-3]) translate([-23.3,y,z]) sphere(r=4.5, $fn=24);      // back leg
    }
    translate([-18.8,-10,-50]) cube([18.8,80,50]);
    for (y=[18.5,43.5]) translate([-35,y,-10]) rotate([0,90,0]) cylinder(d=4.2, h=20);
    slots();
}
GLASS = 10;                         // rimless glass thickness (parameter)
module mount_rimless() color([0.25,0.6,0.35]) render() difference() {     // rimless tank: clamps the glass edge
    union() {
        linear_extrude(MT) mount_plate2d(-GLASS-12, 40);
        hull() for (y=[6,56], z=[-26,0]) translate([2,y,z]) sphere(r=2, $fn=20);              // inner jaw
        hull() for (y=[4,58], z=[-30,MT-3]) translate([-GLASS-6,y,z]) sphere(r=4.5, $fn=24);   // outer jaw
    }
    translate([-GLASS,-10,-50]) cube([GLASS,80,50]);                                          // glass slot
    for (y=[18.5,43.5]) translate([-GLASS-20,y,-14]) rotate([0,90,0]) cylinder(d=4.2, h=20); // thumbscrews
    slots();
}
module spout_lid()  color([0.85,0.45,0.15]) difference() {                 // goes into the lid hole
    union() { cylinder(d=24, h=CB); translate([0,0,-SPOUT_L]) cylinder(d=SPOUT_OD, h=SPOUT_L+0.01); }
    translate([0,0,-SPOUT_L-1]) cylinder(d=13, h=SPOUT_L+CB+2);
}
module spout_open() color([0.25,0.6,0.35]) difference() {                  // open water: short tip with drip edge
    union() { cylinder(d=24, h=CB); translate([0,0,-8]) cylinder(d1=19, d2=17, h=8.01); }
    translate([0,0,-9]) cylinder(d=13, h=8+CB+2);
    translate([0,0,-6]) difference() { cylinder(d=20, h=1.2); cylinder(d=17.6, h=1.2); }      // drip groove
}
module cartridge(bore, aug, pitch, col) color(col) rotate([-90,0,0]) {
    difference() { cylinder(d=16, h=80); translate([0,0,-1]) cylinder(d=bore, h=82); translate([-4,0,20]) cube([8,10,16]); }
    translate([0,0,-12]) linear_extrude(height=78, twist=-360*78/pitch, slices=300)
        union() { circle(2); intersection() { circle(aug/2); polygon([[0,0],[aug,-aug/2],[aug,aug],[-aug/2,aug]]); } }
}
module core() { core_base(); body(); flap_hatch(); servo_cover(); }
module modular() {
    // core in the middle
    translate([0,0,40]) core();
    translate([J[0],J[1],SOCK_Z+40+55]) jar();
    // mount options (left: rimmed, right: rimless)
    translate([0,-10,-45]) mount_rimmed();
    translate([0,120,-45]) mount_rimless();
    // spout tips
    translate([HOLE[0],HOLE[1],-5]) spout_lid();
    translate([HOLE[0]+55,HOLE[1],-5]) spout_open();
    // auger cartridges
    translate([95,40,45]) cartridge(10.4, 9.8, 8, [0.95,0.45,0.1]);
    translate([125,40,45]) cartridge(14, 13.4, 12, [0.95,0.75,0.1]);
}
module setup_rimmed() {
    color([0.08,0.1,0.16]) translate([-18.8,-90,-20]) cube([18.8,180,20]);
    mount_rimmed(); core(); translate([HOLE[0],HOLE[1],MT]) spout_lid();
    translate([J[0],J[1],SOCK_Z+0.5]) jar();
}
module setup_rimless() {
    color([0.75,0.9,0.95,0.5]) translate([-GLASS,-90,-120]) cube([GLASS,180,120]);
    mount_rimless(); core(); translate([HOLE[0],HOLE[1],MT]) spout_open();
    translate([J[0],J[1],SOCK_Z+0.5]) jar();
}

module assembled() {
    base(); body(); flap_hatch(); servo_cover();
    translate([J[0],J[1],SOCK_Z+0.5]) jar();
    for (y=[18.5,43.5]) translate([-38,y,-10]) screw();
}
module exploded() {
    translate([0,0,-70]) base();                         label("2  BASE + RIM HOOK", [20,95,-75]);
    body();                                              label("1  BODY", [70,95,75]);
    translate([J[0],J[1],SOCK_Z+60]) jar();              label("JAR (yours, screws in)", [J[0]+30,J[1]+70,SOCK_Z+120]);
    translate([28,130,AZ]) auger();                      label("3  AUGER", [40,175,AZ+18]);
    translate([28,235,AZ+8]) motor();                    label("STEPPER", [40,255,AZ+40]);
    translate([75,0,0]) flap_hatch();                    label("6  FLAP HATCH", [125,HOLE[1]+10,AZ+28]);
    translate([HOLE[0]+50,HOLE[1]-55,AZ-8]) flap();      label("4  FLAP", [HOLE[0]+55,HOLE[1]-75,AZ+8]);
    translate([-85,0,0]) servo_cover();                  label("5  SERVO COVER", [-85,HOLE[1]-25,AZ+30]);
    translate([-45,HOLE[1]-10,AZ-9]) servo();            label("SERVO", [-45,HOLE[1]-40,AZ-25]);
    translate([-12,8,-35]) uln(); translate([-12,44,-35]) esp(); label("ESP32-C3 + DRIVER", [55,10,-40]);
    translate([-70,30,T+14]) button();                   label("FEED BUTTON", [-80,60,T+40]);
    for (y=[18.5,43.5]) translate([-70,y,-80]) screw();  label("2x THUMBSCREW", [-80,30,-100]);
}
module plates() {   // every printed piece in its print orientation
    body();
    translate([0,150,0]) mirror([0,0,1]) translate([0,0,-T]) base();
    translate([110,140,0]) rotate([90,0,0]) auger();
    translate([130,-40,0]) rotate([0,-90,0]) translate([-HATCH_X,0,0]) flap_hatch();
    translate([170,40,0]) rotate([0,90,0]) translate([-COVER_X,0,0]) servo_cover();
    translate([150,110,3]) rotate([0,90,0]) flap();
}

if (MODE == "modular") modular();
else if (MODE == "rimmed") setup_rimmed();
else if (MODE == "rimless") setup_rimless();
else if (MODE == "assembled") assembled();
else if (MODE == "exploded") exploded();
else plates();
