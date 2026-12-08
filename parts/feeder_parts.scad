// ESP32 fish feeder — PRINTABLE PARTS for the 75g Marineland (Xtreme Nano jar, ARM-80, lid-hole tip,
// rim-hook mount). Source of truth for the STLs. Built from the approved v13 concept with these
// hardware fixes found when sizing real parts:
//   * SG90 is 31 mm along its shaft axis -> head is a longer capsule (r26), the servo lies along the
//     arm in a sealed pocket; only its gear boss passes the pocket wall, the flap hub presses onto
//     the spline from inside the food chute.
//   * ULN2003 board (35x32, ~15 mm parts) stands upright in the middle of the bay so it fits through
//     the d39 twist-lock bay opening.
//   * Food chimney (d10 bore, 1.5 mm wall) carries pellets from the turret through the motor ball
//     straight into the cartridge inlet - food never enters the motor space.
//   * Module wiring: an 8-wire pigtail leaves the dispense turret into a slack ring (lets the module
//     turn), passes a slot into the electronics bay and plugs in there. No connector at the turret.
//   * Joints are hidden bayonet twist-locks; printed thumbscrews (T10 thread) are the only adjusters.
//   * The core's height on the post is fixed by the dovetail floor (no height screw).
//
// Frames: world = x in from the rim's inner face, y along the rim, z up, rim top z = 0.
// core frame: turret axis, core bottom at z = 0.  dispense frame: turret axis, arm along +x.
PART = "assembly";
FN = 96;
$fn = FN;

// ====================== measured / chosen values ======================
HOLE = [28.4, -42.5];               // lid feeding hole centre: fit test 2026-12-05 (ruler break ~42.5, +0.4 toward the front)
HOLE_D = 19.0;                      // fit test gauge: 19 mm step is the largest that enters
JAR_CREST = 68.5; JAR_PITCH = 5.0; JAR_CLR = 0.75; JAR_DEPTH = 1.3;   // test rings round 2
SPLINE_D = 5.1;                     // SG90 spline press fit: sampler 2 dots chosen 2026-12-05
DSHAFT = [5.5, 3.3];                // 28BYJ-48 socket: sampler #1 (5.5/3.4) fit with slight play -> flats tightened to 3.3
SHAFT_SIZES = [[5.5, 3.4], [5.7, 3.6], [5.9, 3.8]];   // sampler sockets 1/2/3 dots: [round dia, across flats]
module shaft_socket(rd, fl, depth=9.5) {             // socket opening at z = 0 (bed side), 0.6 mm entry chamfer beats elephant foot
    translate([0,0,-1]) cylinder(d=rd, h=4.6);                                       // round root of the shaft
    translate([0,0,-1]) intersection() { cylinder(d=rd, h=depth+1); translate([-fl/2,-5,0]) cube([fl,10,depth+2]); }   // flats
    translate([0,0,-0.01]) cylinder(d1=rd+1.2, d2=rd, h=0.6);                        // chamfer
}
AT = 80;                            // ARM-80
AXZ = -14;                          // auger axis height (dispense frame)
RAISE = 15;                         // 2026-12-05: lid is ~flush with the rim (photo) -> feeder raised 15 mm
CZ = 42 + RAISE;                    // core bottom above the rim top
NECK_Z = -46;                       // spout-tip socket at the bottom of the head (head ball reaches -43)
TIP_L = 16 + RAISE - 6;                 // spout tip lengthened by the same amount: tip depth in the hole unchanged
TCLR = 0.5;                         // twist-lock radial clearance (0.3 was too tight on this printer)
POST_X = -26;                       // post back face (world x); post spans POST_X..POST_X+10
LID_Y0 = 11.54;                     // post centre y, solved so ARM-80 lands on the measured hole (see check_lid_landing)
SLIDE = 0;                          // 0..20 mm reach adjustment
RIM_W = 18.8;

// ====================== helpers ======================
function frac(x) = x - floor(x);
module rrect(x0, x1, hw, r) translate([x0+r, -hw+r]) offset(r) square([x1-x0-2*r, 2*hw-2*r]);
module teardrop_x(d, x0, len, y=0, z=0)          // horizontal bore along +x with a 45 deg roof (prints without support)
    translate([x0, y, z]) rotate([0,90,0]) rotate([0,0,180]) linear_extrude(len) hull() { circle(d=d); translate([d/2*1.414,0]) square(0.01, center=true); }
module lugs(r_in, r_out, z0, h, n=3, w=6, a0=0) for (i=[0:n-1]) rotate(a0+i*360/n) translate([0,0,z0])
    intersection() { difference() { cylinder(r=r_out, h=h); translate([0,0,-1]) cylinder(r=r_in-0.5, h=h+2); } translate([0,-w/2,0]) cube([r_out+1, w, h]); }
module bayonet_cut(r_in0, r_out, z_open, z0, z1, n=3, w=6, a0=0) {     // locking groove z0..z1 + entry slots from z_open
    r_in = r_in0 - 0.05;                                                  // overlap the socket bore so no coincident faces are left
    translate([0,0,z0]) difference() { cylinder(r=r_out, h=z1-z0); translate([0,0,-1]) cylinder(r=r_in, h=z1-z0+2); }
    for (i=[0:n-1]) rotate(a0+i*360/n) intersection() {
        translate([0,0,min(z_open,z0)-0.01]) difference() { cylinder(r=r_out, h=max(z_open,z1)-min(z_open,z0)+0.02); translate([0,0,-1]) cylinder(r=r_in, h=200); }
        translate([0,-(w+0.6)/2,-100]) cube([r_out+1, w+0.6, 200]); }
}
// trapezoid thread: external rod, or the cavity to subtract for an internal thread
module thread_poly(r_root, depth, pitch, h, internal=false, segs=96) {
    rows = ceil(h / (pitch/16));
    function prof(u) = let(d = abs(u-0.5)) d < 0.125 ? 1 : d < 0.35 ? 1-(d-0.125)/0.225 : 0;
    function rr(z,a) = let(ramp = max(0, min(1, z/1.5, (h-z)/1.5)))
        internal ? r_root + depth - depth*prof(frac(z/pitch - a/360))*ramp : r_root + depth*prof(frac(z/pitch - a/360))*ramp;
    pts = concat([for (i=[0:rows]) for (j=[0:segs-1]) let(z=i*h/rows, a=j*360/segs, r=rr(z,a)) [r*cos(a), r*sin(a), z]], [[0,0,0],[0,0,h]]);
    function o(i,j) = i*segs + (j%segs);
    nb = (rows+1)*segs;
    faces = concat([for (i=[0:rows-1]) for (j=[0:segs-1]) [o(i,j), o(i+1,j), o(i+1,j+1), o(i,j+1)]],
                   [for (j=[0:segs-1]) [o(0,j), o(0,j+1), nb]], [for (j=[0:segs-1]) [o(rows,j), nb+1, o(rows,j+1)]]);
    polyhedron(points=pts, faces=faces, convexity=10);
}
T10 = [4.1, 1.0, 2.5];              // (printed threads retired 2026-12-05: they don't print clean on this printer)
M4_CLR = 4.6; M4_NUT_AF = 7.4; M4_NUT_T = 3.6; M4_HEAD_AF = 7.4;   // M4 hardware, +0.4 for this printer's tight holes

// ====================== JAR ADAPTER (Xtreme Nano) + gasket ======================
JA_OD = JAR_CREST+2*JAR_CLR+7;
module jar_adapter() difference() {
    union() {
        cylinder(d=80, h=6);
        lugs(40, 41.3, 1.9, 1.7, n=3, w=8);
        hull() { translate([0,0,5.9]) cylinder(d=80, h=0.1); translate([0,0,10]) cylinder(d=JA_OD, h=16); }
        for (a=[0:12:359]) rotate(a) translate([JA_OD/2,0,10]) cylinder(d=2.6, h=16, $fn=16);
    }
    translate([0,0,12]) thread_poly(JAR_CREST/2+JAR_CLR-JAR_DEPTH, JAR_DEPTH, JAR_PITCH, 14.01, internal=true);
    hull() { translate([0,0,-1]) cylinder(d=58, h=1); translate([0,0,10]) cylinder(d=JAR_CREST-8, h=0.1); }
    translate([0,0,9.9]) cylinder(d=JAR_CREST-8, h=3);
}
// No gasket needed (dry food, the flap seals the outlet); jar_gasket is not part of the build.
module jar_gasket() difference() { cylinder(d=JAR_CREST+2*JAR_CLR-0.4, h=2); translate([0,0,-1]) cylinder(d=JAR_CREST-7.6, h=4); }

// ====================== CORE ======================
LOBE = [-73.5, -28, 26];
BAY = [-70, -29, 21, 3, 44];
COVER_X = -50.3; COVER_D = 40;    // 40: the measured 35.3 mm ULN2003 must pass through the opening
FUN_TOP = [60, 46]; FUN_BOT = [14, 8];
USB = [10, 8.8];
BTN = [-62, -8];                    // feed button on the rear housing, clear of the jar adapter (r 43.5)
module core_hull() union() {             // MINIMAL core (2026-12-06): only what holds parts
    hull() { translate([0,0,43]) cylinder(d=87, h=11); translate([0,0,43-(87-66)/2]) cylinder(d=66, h=0.1); }   // jar socket ring on a 45 deg skirt (prints without support)
    hull() { translate([0,0,FUN_BOT[1]-2]) cylinder(d=FUN_BOT[0]+6, h=0.1); translate([0,0,FUN_TOP[1]]) cylinder(d=FUN_TOP[0]+6, h=0.1); }   // funnel shell
    cylinder(d=56, h=10);                                                                           // collar for the arm's twist-lock
    linear_extrude(47) rrect(LOBE[0], -24, 24.5, 5);                                                 // electronics box (back = dovetail face)
}
module funnel_solid(g=0) hull() { translate([0,0,FUN_TOP[1]]) cylinder(d=FUN_TOP[0]+2*g, h=0.1); translate([0,0,FUN_BOT[1]]) cylinder(d=FUN_BOT[0]+2*g, h=0.1); }
module bay_space() difference() { translate([0,0,BAY[3]]) linear_extrude(BAY[4]-BAY[3]) rrect(BAY[0], BAY[1], BAY[2], 3); funnel_solid(3); }
module tongue() translate([LOBE[0], -14, 12]) linear_extrude(32) polygon([[0.01,-5.8],[0.01,5.8],[-3,5.8],[-5.9,9.6],[-5.9,-9.6],[-3,-5.8]]);   // slimmed to fit the printed mount's groove with ~0.5 mm play
module bay_keep() {   // solid features left inside the bay: ESP32 rails, ULN guide ribs
    translate([-70,-0.5,3]) cube([10,1.5,3]); translate([-70,19,3]) cube([10,1.5,3]); translate([-50,19,3]) cube([3,1.5,3]);
    intersection() { for (s=[-1,1]) translate([-43.8, s>0 ? 17 : -21, 12]) cube([4.8,4,32]); linear_extrude(50) rrect(BAY[0], BAY[1], BAY[2], 3); }
}
module esp32()   { translate([-69.3,1,6]) cube([22,18,4.2]); translate([-70.3,USB[0]-4.5,USB[1]-1.6]) cube([7.5,9,3.2]); }   // measured 18 x 22, 23.5 incl. USB-C
module uln2003() { translate([-43.6,-17.65,12]) cube([1.6,35.3,31]); translate([-53.3,-16.5,12.5]) cube([9.7,33,30]); }   // measured 35.3 x 31 x 11.3 thick
module tact()    translate([BTN[0]-3,BTN[1]-3,38]) cube([6,6,5]);
module core() difference() {
    union() { core_hull(); tongue(); }
    funnel_solid(); translate([0,0,-1]) cylinder(d=14, h=FUN_BOT[1]+1.1);
    translate([0,0,FUN_TOP[1]]) cylinder(d=81, h=20);                                   // jar adapter socket (adapter ring is 80)
    bayonet_cut(40.5, 41.9, FUN_TOP[1]+20, FUN_TOP[1]+1.6, FUN_TOP[1]+4.0, n=3, w=9);   // entry slots open at the TOP rim (bug fix 2026-12-06)
    difference() { bay_space(); bay_keep(); }
    for (s=[-1,1]) translate([-43.8, s>0 ? 17 : -18.2, 12]) cube([2,1.2,33]);
    translate([COVER_X,0,-1]) cylinder(d=COVER_D, h=BAY[3]+1.01);
    translate([COVER_X,0,0]) bayonet_cut(COVER_D/2, COVER_D/2+1.3, -1, 0.7, 2.6, n=3, w=7);
    translate([0,0,-1]) cylinder(d=49, h=9);
    bayonet_cut(24.5, 25.8, -1, 5.1, 7.4, n=3, w=7);
    translate([-30,-11,0.8]) cube([7.5,22,4.2]);
    translate([LOBE[0]-1, USB[0], USB[1]]) rotate([0,90,0]) hull() for (s=[-1,1]) translate([0,s*3.0,0]) cylinder(d=7.2, h=5.5);
    translate([BTN[0],BTN[1],42.9]) cylinder(d=10.4, h=5);
    motor_relief();                                                                       // motor ball top clears the core's underside through the 60 deg turret twist
}
// arm goes in turned 60 deg CCW (from above) and twists CW to lock; reliefs cover that sweep (+ the balls' own width)
module motor_relief() {
    rotate([0,0,lid_ang()+145]) rotate_extrude(angle=130, $fn=96)                                  // motor ball top
        intersection() { translate([-MOTOR_C[0],MOTOR_C[2]]) circle(r=MOTOR_R+0.8, $fn=96); translate([0,-60]) square([60,120]); }
    rotate_extrude($fn=96) translate([23.5,-5]) square([7.5,6.6]);                                  // full ring: arm tube top (z +1) + turret hull blend (z +0.7)
}
module bay_cover() union() { cylinder(d=COVER_D-2*TCLR, h=BAY[3]-0.4); lugs(COVER_D/2-TCLR, COVER_D/2+0.8, 1.05, 1.2, n=3, w=6); }
module button_cap() { cylinder(d=10, h=4.1); cylinder(d=13, h=1); }

// ====================== DISPENSE MODULE ======================
HEAD_L = 16; HEAD_R = 27; HEAD_W = 2;
MOTOR_C = [-14, 0, -22]; MOTOR_R = 26.3; MOTOR_W = 2;   // 26.3: measured ears (35.5 mm holes) need a 23.8 mm inner radius
CHUTE = [AT-6, 14];
SERVO_X0 = AT+5.7;                 // servo top face: the whole gear boss stays in the wall hole / pocket
FLAP = [AT+1, 0, -28.5];           // servo shaft = flap hinge (x = chute/pocket wall), under the auger outlet
MCAP_X = -21; HCAP_X = AT+15;   // head-cap twist ring clear of the servo ears; motor-cap seam behind the turret flange (r20) so the cap is a clean sphere segment (no sliver)
MCS = sqrt(pow(MOTOR_R-MOTOR_W,2) - pow(MCAP_X-MOTOR_C[0],2));   // inner radius of the motor ball at the cap seam
module disp_outer() {
    cylinder(d=40, h=5.5); translate([0,0,5.5]) cylinder(d=47.8, h=1.5);
    hull() { translate([0,0,-2]) cylinder(d=52, h=2); translate(MOTOR_C) sphere(r=MOTOR_R); }
    hull() { translate([0,0,AXZ]) sphere(r=15); translate([AT,0,AXZ]) sphere(r=15); }
    hull() { translate([AT,0,-16]) sphere(r=HEAD_R); translate([AT+HEAD_L,0,-16]) sphere(r=HEAD_R); }
    translate([CHUTE[0],0,NECK_Z]) cylinder(d1=28, d2=30, h=-NECK_Z-24);
}
// cavity ceilings shaped for printing without internal supports: the round dome becomes a 45 deg roof
// with a short flat bridge at the top (prints upright, z up)
module peaked(c, r, top) intersection() {           // sphere r at c, roof peaked at 45 deg, flat bridge at c.z+top
    hull() { translate(c) sphere(r=r); translate([c[0],c[1],c[2]+r*1.414]) sphere(r=0.01); }
    translate([c[0]-r-1,c[1]-r-1,c[2]-r-1]) cube([2*r+2,2*r+2,r+1+top]);
}
module motor_cavity() peaked(MOTOR_C, MOTOR_R-MOTOR_W, MOTOR_R-MOTOR_W);   // flat 20 mm bridge at the old dome top: wall stays 2 mm
module servo_space() intersection() {
    hull() { peaked([AT,0,-16], HEAD_R-HEAD_W, HEAD_R-HEAD_W); peaked([AT+HEAD_L,0,-16], HEAD_R-HEAD_W, HEAD_R-HEAD_W); }
    translate([AT+3,-40,-60]) cube([60,80,90]); }
module chute_space() translate([CHUTE[0],0,NECK_Z-1]) cylinder(d=CHUTE[1], h=-NECK_Z+1+AXZ-7);
module food_column() { translate([0,0,AXZ+4]) cylinder(d=9, h=-AXZ+4); translate([0,0,3]) cylinder(d1=9, d2=14, h=4.01); }   // d9 lands fully on the cartridge inlet; cone up to the core outlet
module chimney_solid() { translate([0,0,-7.9]) cylinder(d=13, h=8.4);                                // clear of the motor can (top z -8)
    intersection() { translate([0,0,-12]) cylinder(d=13, h=12.5); translate([-4.8,-10,-13]) cube([20,20,14]); } }   // hugs the cartridge on the auger side
module boss_hole() { translate([FLAP[0]-0.01,FLAP[1],FLAP[2]]) rotate([0,90,0]) cylinder(d=12.4, h=SERVO_X0+0.2-FLAP[0]);
                     translate([FLAP[0]-3,FLAP[1],FLAP[2]]) rotate([0,90,0]) cylinder(d=6, h=3.1); }   // spline clearance at the wall corner
module wire_paths(r=2) {
    hull() { translate([AT+4,10.5,-2]) sphere(r=r); translate([AT-6,10.5,-3]) sphere(r=r); }
    hull() { translate([AT-6,10.5,-3]) sphere(r=r); translate([AT-20,10.5,AXZ-6]) sphere(r=r); }
    hull() { translate([AT-20,10.5,AXZ-6]) sphere(r=r); translate([AT-20,0,AXZ-11.5]) sphere(r=r); }
    hull() { translate([AT-20,0,AXZ-11.5]) sphere(r=r); translate([-3,0,AXZ-11.5]) sphere(r=r); }
    hull() { translate([-3,0,AXZ-11.5]) sphere(r=r); translate([-3,16,AXZ-11.5]) sphere(r=r); }
    hull() { translate([-3,16,AXZ-11.5]) sphere(r=r); translate([-3,16,-12]) sphere(r=r); }     // up in front of the motor ears
    hull() { translate([-3,16,-12]) sphere(r=r); translate([-8,16,-12]) sphere(r=r); }
    hull() { translate([-8,16,-12]) sphere(r=r); translate([-8,16,2.5]) sphere(r=r); }
    hull() { translate([-8,16,2.5]) sphere(r=r); translate([-10.5,19.5,2.5]) sphere(r=r); }
}
module disp_inner() {
    difference() { motor_cavity(); chimney_solid(); }
    food_column();
    teardrop_x(16.4, -8, AT+10, 0, AXZ);                     // starts behind the chimney so the cartridge slides in clear
    servo_space(); chute_space(); boss_hole();
    teardrop_x(4, -3, AT-17, 0, AXZ-11.5);
    wire_paths(2);
    flap_sweep();                                            // room for the flap through its whole 0-75 deg swing (+0.4 mm)
}
module disp_shell() difference() { disp_outer(); disp_inner(); }
module mcap_zone() translate([-100,-60,-90]) cube([100+MCAP_X,120,94]);   // half-space x<MCAP_X, below the turret lugs (z<4)
module hcap_zone() translate([HCAP_X,-40,-80]) cube([60,80,120]);
module neck_cut() translate([CHUTE[0],0,NECK_Z-0.01]) { cylinder(d=22, h=4.2); bayonet_cut(11.0, 12.3, 0, 0.9, 2.9, n=3, w=6); }   // fits the printed tip (flange 21, lugs to 11.6)
module dispense_body() difference() {
    union() { disp_shell(); lugs(23.9, 25.2, 5.6, 1.3, n=3, w=6); }
    translate([0.02,0,0]) mcap_zone(); translate([-0.02,0,0]) hcap_zone(); neck_cut();   // 0.02 overlap: no coincident faces (zero-volume sheets) at the cap seams
    translate([MCAP_X,MOTOR_C[1],MOTOR_C[2]]) rotate([0,90,0]) bayonet_cut(MCS+0.14, MCS+1.14, 0, 0.4, 2.6, n=3, w=7);
    translate([MCAP_X,MOTOR_C[1],MOTOR_C[2]]) rotate([0,90,0]) translate([0,0,-0.01]) cylinder(r=MCS+0.2, h=3.3);   // true round seat for the cap's spigot
    translate([HCAP_X,0,-16]) rotate([0,-90,0]) bayonet_cut(23.9, 24.9, 0, 0.4, 2.6, n=3, w=7);
}
module motor_cap() union() {
    intersection() { mcap_zone(); translate(MOTOR_C) difference() { sphere(r=MOTOR_R); sphere(r=MOTOR_R-MOTOR_W); } }
    // true 2 mm dome: no turret-disc hull blend (was a 1.5 mm point) and no 45 deg print roof (cap prints dome-up; the roof left a loose island)
    translate([MCAP_X,MOTOR_C[1],MOTOR_C[2]]) rotate([0,90,0]) difference() {
        union() { translate([0,0,-0.6]) cylinder(r=MCS+0.04-TCLR, h=3.6); lugs(MCS+0.04-TCLR, MCS+0.64, 0.6, 1.6, n=3, w=6);
                  translate([0,0,-1.2]) cylinder(r=MCS+0.84, h=1.2); }                                 // ledge joins the spigot to the dome (cap side only)
        translate([0,0,-2]) cylinder(r=MCS-0.76, h=6); }
}
module head_cap() union() {
    intersection() { disp_shell(); hcap_zone(); }
    translate([HCAP_X,0,-16]) rotate([0,-90,0]) difference() {
        union() { translate([0,0,-0.6]) cylinder(r=23.7-TCLR, h=3.6); lugs(23.7-TCLR, 24.4, 0.6, 1.6, n=3, w=6);
                  translate([0,0,-1.2]) cylinder(r=25.5, h=1.2); }   // ledge overlaps the dome wall -> one solid
        translate([0,0,-2]) cylinder(r=22.6, h=6); }
}
module lid_tip() union() {
    difference() { union() { cylinder(d=21.0, h=4); translate([0,0,-TIP_L]) cylinder(d=18.4, h=TIP_L+0.01); } translate([0,0,-TIP_L-1]) cylinder(d=12, h=TIP_L+6); }
    lugs(10.5, 11.6, 1.2, 1.4, n=3, w=5);
}
// flap, local frame: hub axis = local z (spline enters from +z), plate on local -x side
module flap_local() difference() {
    union() { cylinder(d=7, h=4.5); translate([-6.5,-3.5,-8.5]) cube([1.6,9.5,13]); translate([-4.95,-1,0]) cube([4.95,2,4.5]); }
    translate([0,0,1]) cylinder(d=SPLINE_D, h=4, $fn=64);
    translate([0,0,4.0]) cylinder(d1=SPLINE_D, d2=SPLINE_D+1, h=0.51, $fn=64);   // entry chamfer
}
module flap_env_local() hull() { translate([-6.9,-3.9,-8.9]) cube([2.4,10.3,13.8]); translate([0,0,-0.4]) cylinder(d=7.8, h=5.3); }
module flap_at(a) translate([FLAP[0]-4.5, FLAP[1], FLAP[2]]) rotate([a,0,0]) multmatrix([[0,0,1,0],[0,1,0,0],[-1,0,0,0],[0,0,0,1]]) children();
module flap_sweep() for (a=[0:15:60]) hull() { flap_at(a) flap_env_local(); flap_at(a+15) flap_env_local(); }
module flap_placed(open=false) translate([FLAP[0]-4.5, FLAP[1], FLAP[2]]) rotate([open?75:0,0,0]) multmatrix([[0,0,1,0],[0,1,0,0],[-1,0,0,0],[0,0,0,1]]) flap_local();

// ====================== CARTRIDGE ======================
SLEEVE = [-4.6, AT+2];             // 0.4 mm clear of the motor face
module sleeve() difference() {
    union() { translate([SLEEVE[0],0,AXZ]) rotate([0,90,0]) cylinder(d=16, h=SLEEVE[1]-SLEEVE[0]);
              translate([SLEEVE[0],-0.9,AXZ+7.5]) cube([SLEEVE[1]-SLEEVE[0],1.8,2.5]); }
    translate([SLEEVE[0]+1.2,0,AXZ]) rotate([0,90,0]) cylinder(d=10.4, h=SLEEVE[1]-SLEEVE[0]);   // bore, closed at the motor end
    translate([SLEEVE[0]-1,0,AXZ]) rotate([0,90,0]) cylinder(d=6, h=3);                     // shaft hole in the end wall
    translate([SLEEVE[0]+1.2,-4,AXZ]) cube([5-SLEEVE[0]-1.2,8,12]);                              // inlet window starts after the end wall
    translate([CHUTE[0]-6,-3,AXZ-12]) cube([12,6,12]);
}
AUG = [-3.0, AT-2.5];              // auger x range (dispense frame); 0.4 mm clear of the sleeve end wall, same length as the printed auger
module auger() translate([AUG[0],0,AXZ]) rotate([0,90,0]) difference() {
    union() { cylinder(d=7.5, h=9);                                                        // hub over the motor shaft
              linear_extrude(height=AUG[1]-AUG[0], twist=-360*(AUG[1]-AUG[0])/8, slices=(AUG[1]-AUG[0])*6)
                  union() { circle(d=4); intersection() { circle(d=9.8); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } } }   // flights run over the hub too
    shaft_socket(DSHAFT[0], DSHAFT[1]);                                                                   // same socket as the sampler (chamfered entry)
}

// ====================== MOUNT ======================
CAR = [POST_X-1, POST_X+20];        // carriage base x range at SLIDE 0
module mount_base() difference() {
    union() {
        translate([-27.8,-6,0]) cube([42.8,64,5]);                                                    // plate (covers the slide track)
        hull() for (y=[6,56]) translate([2.5,y,-11]) cylinder(r=2.5, h=13, $fn=24);                      // inner leg, 2 mm into the plate
        translate([-27.8,-6,-40]) cube([9,64,45]);
        for (s=[-1,1]) translate([-27.8, LID_Y0 + s*15.75 - 1.25, 5]) cube([42.8,2.5,5]);
        for (s=[-1,1]) translate([-27.8, LID_Y0 + s*13.75 - 1.25, 8.5]) cube([42.8,2.5,1.5]);
    }
    translate([-RIM_W,-10,-60]) cube([RIM_W,80,60]);
    for (y=[18.5,43.5]) {                                                       // M4 clearance + hidden nut pocket on the rim-facing side
        translate([-28.8,y,-10]) rotate([0,90,0]) cylinder(d=M4_CLR, h=11, $fn=32);
        translate([-RIM_W-M4_NUT_T,y,-10]) rotate([0,90,0]) rotate([0,0,30]) cylinder(d=M4_NUT_AF/cos(30), h=M4_NUT_T+0.01, $fn=6); }
}
module carriage_post() difference() {
    union() {
        translate([CAR[0], LID_Y0-14.2, 5.3]) cube([CAR[1]-CAR[0],28.4,2.9]);
        translate([CAR[0], LID_Y0-12.2, 8.2]) cube([CAR[1]-CAR[0],24.4,4]);
        translate([POST_X, LID_Y0-12, 8.2]) cube([10,24,CZ+45-8.2]);
    }
    translate([POST_X+10.01, LID_Y0, CZ+12]) rotate([0,0,180]) linear_extrude(40) polygon([[0,-6.3],[0,6.3],[3,6.3],[6.4,10.8],[6.4,-10.8],[3,-6.3]]);
    translate([CAR[1]-5, LID_Y0, 4]) cylinder(d=M4_CLR, h=10, $fn=32);                               // M4 lock bolt
    translate([CAR[1]-5, LID_Y0, 5.29]) rotate([0,0,30]) cylinder(d=M4_NUT_AF/cos(30), h=M4_NUT_T, $fn=6);   // nut pocket in the underside (hidden)
}
module thumbscrew() difference() {                                          // printed knob for an M4 bolt (head pressed into the top)
    cylinder(d=20, h=8, $fn=12);
    translate([0,0,-1]) cylinder(d=M4_CLR, h=10, $fn=32);
    translate([0,0,8-4.5]) rotate([0,0,30]) cylinder(d=M4_HEAD_AF/cos(30), h=5, $fn=6);  // fits an M4 hex head or 7 mm socket-cap head
}

// ====================== placement ======================
function core_xy() = [POST_X + 4 - (LOBE[0] - 6) + SLIDE, LID_Y0 + 14];
function lid_ang() = let(c = core_xy()) atan2(HOLE[1]-c[1], HOLE[0]-c[0]);
module at_core() translate([core_xy()[0], core_xy()[1], CZ]) children();
module at_disp() at_core() rotate([0,0,lid_ang()]) children();
module rim_ctx() translate([-RIM_W,-80,-20]) cube([RIM_W,160,20]);
LID_TOP = 3;                        // worst case: lid/raised frame 3 mm ABOVE the rim top (photo shows ~flush)
module lid_ctx() difference() { translate([0,-80,LID_TOP-4]) cube([120,160,4]); translate([HOLE[0],HOLE[1],LID_TOP-5]) cylinder(d=HOLE_D,h=6); translate([-1,0,LID_TOP-5]) cube([30,61,6]); }

// ====================== real hardware envelopes (for checks) ======================
module m_can()   translate([-24,0,-22]) rotate([0,90,0]) cylinder(d=28, h=19);
module m_ears()  translate([-6,-21.75,-25.5]) cube([1,43.5,7]);   // measured: holes 35.5 apart -> ears ~42.5 tip-to-tip, +1 mm margin
module m_box()   translate([-22,-8,-9]) cube([12,16,5]);
module m_shaft() { translate([-5,0,AXZ]) rotate([0,90,0]) cylinder(d=5, h=3);                       // round root
    translate([-2,0,AXZ]) rotate([0,90,0]) intersection() { cylinder(d=5, h=6.7); translate([-1.5,-3,0]) cube([3,6,6.7]); } }   // measured 9.7 mm total   // 6 mm with flats (3 mm across)
module motor28() { m_can(); m_ears(); m_box(); m_shaft(); }
// SG90 measured 2026-12-05: body 23 x 12 x 24 (24 along the shaft), boss top 28.4 from the base, ear holes 27 apart
module s_spline() translate([SERVO_X0-8.4,FLAP[1],FLAP[2]]) rotate([0,90,0]) cylinder(d=4.8, h=8.4);   // boss 4.4 + spline ~4
module s_boss()   translate([SERVO_X0-4.4,FLAP[1],FLAP[2]]) rotate([0,90,0]) cylinder(d=11.8, h=4.4);
module s_case()   translate([SERVO_X0,FLAP[1]-6.2,FLAP[2]-5.9]) cube([24.3,12.4,23.3]);   // measured +0.3 margin
module s_ears()   translate([SERVO_X0+3.0,FLAP[1]-6.2,FLAP[2]-5.9-4.9]) cube([2.6,12.4,33.0]);   // 27 mm holes -> ~32.5 tip-to-tip
module sg90() { s_spline(); s_boss(); s_case(); s_ears(); }
module cart_env() translate([SLEEVE[0],0,AXZ]) rotate([0,90,0]) cylinder(d=16, h=SLEEVE[1]-SLEEVE[0]);
module food_spaces() { food_column(); difference() { translate([AUG[0],0,AXZ]) rotate([0,90,0]) cylinder(d=10.4, h=AT); translate([AUG[0]-1,0,AXZ]) rotate([0,90,0]) cylinder(d=7.5, h=10); } chute_space(); }   // auger bore minus the hub core
module sweep(dx) for (i=[0:$children-1]) hull() { children(i); translate([dx,0,0]) children(i); }

// ====================== checks (each must render EMPTY) ======================
if (PART == "check_motor_fits")    difference() { motor28(); disp_inner(); }
if (PART == "check_motor_path")    intersection() { sweep(-80) { m_can(); m_ears(); m_box(); m_shaft(); } difference() { disp_shell(); mcap_zone(); } }
if (PART == "check_servo_fits")    difference() { sg90(); union() { servo_space(); boss_hole(); chute_space(); } }
if (PART == "check_servo_path")    intersection() { sweep(80) { s_spline(); s_boss(); s_case(); s_ears(); } difference() { disp_shell(); hcap_zone(); } }
if (PART == "check_cart_path")     intersection() { sweep(-110) cart_env(); difference() { disp_shell(); mcap_zone(); } }
if (PART == "check_parts_clash")   union() { intersection() { motor28(); sg90(); } intersection() { cart_env(); sg90(); } intersection() { cart_env(); m_can(); }
                                             intersection() { cart_env(); m_ears(); } intersection() { cart_env(); m_box(); } intersection() { motor28(); difference() { chimney_solid(); teardrop_x(16.4, -8, AT+10, 0, AXZ); } } }
if (PART == "check_food_vs_motor") union() { intersection() { motor28(); food_spaces(); } intersection() { food_column(); difference() { translate(MOTOR_C) sphere(r=MOTOR_R-MOTOR_W); chimney_solid(); cart_env(); } } }   // food column may only meet chimney or cartridge
if (PART == "check_servo_vs_food") intersection() { minkowski() { union() { s_case(); s_ears(); } cube(1.6, center=true); } food_spaces(); }
if (PART == "check_wires_vs_food") intersection() { wire_paths(2); food_spaces(); }
if (PART == "check_wires_vs_motor") intersection() { wire_paths(1.2); motor28(); }
if (PART == "check_uln_insert")    difference() { hull() { uln2003(); translate([0,0,-40]) uln2003(); } union() { bay_space(); translate([COVER_X,0,-50]) cylinder(d=COVER_D, h=60); } }
if (PART == "check_boards_fit")    difference() { union() { esp32(); uln2003(); tact(); } union() { bay_space(); translate([LOBE[0]-1,USB[0]-6.5,USB[1]-4]) cube([8,13,8]); } }
if (PART == "check_boards_clash")  union() { intersection() { esp32(); uln2003(); } intersection() { tact(); uln2003(); } intersection() { union() { esp32(); uln2003(); tact(); } difference() { bay_keep(); for (s=[-1,1]) translate([-43.8, s>0 ? 17 : -18.2, 12]) cube([2,1.2,33]); } } }
if (PART == "check_electronics_vs_food") intersection() { union() { esp32(); uln2003(); tact(); } funnel_solid(3); }
if (PART == "check_tongue_fits")   intersection() { at_core() tongue(); mount(); }
if (PART == "check_vs_rim")        intersection() { union() { at_core() core(); at_disp() { dispense_body(); motor_cap(); head_cap(); } mount(); } rim_ctx(); }
if (PART == "check_vs_lid")        intersection() { union() { at_core() core(); at_disp() { dispense_body(); motor_cap(); head_cap(); } } lid_ctx(); }
if (PART == "check_tip_in_hole")   intersection() { at_disp() translate([CHUTE[0],0,NECK_Z]) lid_tip(); lid_ctx(); }
if (PART == "check_lid_landing")   echo(SPOUT_DIST = norm([HOLE[0]-core_xy()[0], HOLE[1]-core_xy()[1]]), SPOUT_RADIUS = CHUTE[0]);

// ====================== print-ready parts (sitting on the bed, z >= 0) ======================
if (PART == "jar_adapter")   jar_adapter();
if (PART == "core")          core();
if (PART == "bay_cover")     bay_cover();
if (PART == "button_cap")    button_cap();
if (PART == "dispense_body") translate([0,0,-(MOTOR_C[2]-MOTOR_R)]) dispense_body();      // lowest point (motor ball) on the bed
if (PART == "motor_cap")     translate([0,0,3]) rotate([0,90,0]) translate([-MCAP_X,0,-MOTOR_C[2]]) motor_cap();
if (PART == "head_cap")      translate([0,0,3]) rotate([0,-90,0]) translate([-HCAP_X,0,16]) head_cap();
if (PART == "flap")          translate([0,0,3.5]) rotate([0,90,0]) flap_local();
if (PART == "lid_tip")       rotate([180,0,0]) translate([0,0,-4]) lid_tip();
if (PART == "sleeve")        rotate([0,-90,0]) translate([-SLEEVE[0],0,-AXZ]) sleeve();
if (PART == "auger")         rotate([0,-90,0]) translate([-AUG[0],0,-AXZ]) auger();
if (PART == "mount_base")    rotate([0,-90,0]) translate([27.8,0,0]) mount_base();
if (PART == "carriage_post") translate([0,0,-5.3]) carriage_post();
if (PART == "thumbscrew")    thumbscrew();

// ====================== assembly (world frame, for renders) ======================
if (PART == "assembly") {
    color([0.08,0.1,0.16]) rim_ctx();
    color([0.85,0.9,0.95,0.4]) render() lid_ctx();
    color([0.85,0.45,0.15]) render() mount();
    at_core() { color([0.3,0.3,0.33]) render() core(); color([0.66,0.66,0.7]) render() bay_cover();
                translate([0,0,FUN_TOP[1]]) color([0.62,0.64,0.66]) render() jar_adapter(); }
    at_disp() { color([0.38,0.38,0.41]) render() dispense_body(); color([0.66,0.66,0.7]) { render() motor_cap(); render() head_cap(); }
                translate([CHUTE[0],0,NECK_Z]) color([0.85,0.45,0.15]) render() lid_tip(); }
}

// motor-shaft socket sampler: print socket-down (same as the auger); 1/2/3 dots on top
module shaft_sampler() for (i=[0:2]) translate([i*16,0,0]) difference() {
    cylinder(d=12, h=12, $fn=6);
    shaft_socket(SHAFT_SIZES[i][0], SHAFT_SIZES[i][1]);
    for (k=[0:i]) translate([-2+k*2,-3.5,11.4]) cylinder(d=1.2, h=1, $fn=12);
}
if (PART == "shaft_sampler") shaft_sampler();

// servo-spline press-fit sampler: holes horizontal like the flap hub; 1/2/3 dots = 4.9 / 5.1 / 5.3 mm
SPLINE_SIZES = [4.9, 5.1, 5.3];
module spline_sampler() for (i=[0:2]) translate([i*14,40,0]) difference() {
    translate([-5,-5,0]) cube([10,8,10]);
    translate([0,-6,5]) rotate([-90,0,0]) { cylinder(d=SPLINE_SIZES[i], h=6, $fn=64); translate([0,0,-0.01]) cylinder(d1=SPLINE_SIZES[i]+1, d2=SPLINE_SIZES[i], h=0.5, $fn=64); }
    for (k=[0:i]) translate([-2+k*2,1,9.4]) cylinder(d=1.2, h=1, $fn=12);
}
if (PART == "samplers") { shaft_sampler(); spline_sampler(); }

// ONE-PIECE MOUNT (2026-12-05): rim hook + post merged (no slide, no carriage, no lock screw).
// Post runs from the back face (x=-27.8, flush with the back leg so the part prints flat on that face)
// to x=-16; a gusset ties it to the plate.
module mount() difference() {
    union() {
        translate([-27.8,-6,0]) cube([42.8,64,5]);                                                    // plate
        hull() for (y=[6,56]) translate([2.5,y,-11]) cylinder(r=2.5, h=13, $fn=24);                      // inner leg
        translate([-27.8,-6,-40]) cube([9,64,45]);                                                       // back leg
        translate([-27.8, LID_Y0-12, 4]) cube([POST_X+10+27.8, 24, CZ+45-4]);                            // post
        hull() { translate([POST_X+10-0.01, LID_Y0-4, 4]) cube([0.01, 8, 36]); translate([POST_X+10+14, LID_Y0-4, 4]) cube([0.01, 8, 1]); }   // gusset
    }
    translate([-RIM_W,-10,-60]) cube([RIM_W,80,60]);
    for (y=[18.5,43.5]) {
        translate([-28.8,y,-10]) rotate([0,90,0]) cylinder(d=M4_CLR, h=11, $fn=32);
        translate([-RIM_W-M4_NUT_T,y,-10]) rotate([0,90,0]) rotate([0,0,30]) cylinder(d=M4_NUT_AF/cos(30), h=M4_NUT_T+0.01, $fn=6); }
    translate([POST_X+10.01, LID_Y0, CZ+12]) rotate([0,0,180]) linear_extrude(40) polygon([[0,-6.3],[0,6.3],[3,6.3],[6.4,10.8],[6.4,-10.8],[3,-6.3]]);   // dovetail for the core
}
if (PART == "mount") rotate([0,-90,0]) translate([27.8,0,0]) mount();
if (PART == "check_mount_vs_feeder") intersection() { mount(); union() { difference() { at_core() core(); at_core() tongue(); } at_disp() { dispense_body(); motor_cap(); head_cap(); } } }

// ===== ASSEMBLY FIT CHECKS (2026-12-06): slide each part in along its real path with the lugs lined up
// with the entry slots, then twist it 60 deg to lock. Every check must render EMPTY.
module sweep_z(d) for (i=[0:$children-1]) hull() { children(i); translate([0,0,d]) children(i); }
module jar_env(a=0) rotate(a) { cylinder(d=80, h=6); lugs(40, 41.3, 1.9, 1.7, n=3, w=8); }     // the part of the jar adapter that enters the core
if (PART == "fit_jar_insert") intersection() { core(); translate([0,0,FUN_TOP[1]]) { sweep_z(30) cylinder(d=80, h=6); for (i=[0:2]) rotate(i*120) sweep_z(30) lugs(40,41.3,1.9,1.7,n=1,w=8); } }
if (PART == "fit_jar_locked") intersection() { core(); translate([0,0,FUN_TOP[1]]) jar_env(60); }
if (PART == "fit_cover_insert") intersection() { core(); translate([COVER_X,0,0]) { sweep_z(-30) cylinder(d=COVER_D-2*TCLR, h=BAY[3]-0.4); for (i=[0:2]) rotate(i*120) sweep_z(-30) lugs(COVER_D/2-TCLR, COVER_D/2+0.8, 1.05, 1.2, n=1, w=6); } }
if (PART == "fit_cover_locked") intersection() { core(); translate([COVER_X,0,0]) rotate(60) bay_cover(); }
module turret_env() { cylinder(d=40, h=5.5); translate([0,0,5.5]) cylinder(d=47.8, h=1.5); }
if (PART == "fit_turret_insert") intersection() { core(); { sweep_z(-30) turret_env(); for (i=[0:2]) rotate(i*120) sweep_z(-30) lugs(23.9, 25.2, 5.6, 1.3, n=1, w=6); } }
if (PART == "fit_turret_locked") intersection() { core(); rotate(60) { turret_env(); lugs(23.9, 25.2, 5.6, 1.3, n=3, w=6); } }
module mcap_ring() translate([MCAP_X,MOTOR_C[1],MOTOR_C[2]]) rotate([0,90,0]) { translate([0,0,-0.6]) cylinder(r=MCS+0.04-TCLR, h=3.6); lugs(MCS+0.04-TCLR, MCS+0.64, 0.6, 1.6, n=3, w=6); }
module mcap_ring_rot(a) translate([MCAP_X,MOTOR_C[1],MOTOR_C[2]]) rotate([0,90,0]) rotate(a) { translate([0,0,-0.6]) cylinder(r=MCS+0.04-TCLR, h=3.6); lugs(MCS+0.04-TCLR, MCS+0.64, 0.6, 1.6, n=3, w=6); }
if (PART == "fit_mcap_insert") intersection() { dispense_body(); for (i=[0:2]) hull() { translate([-20,0,0]) mcap_ring_one(i); mcap_ring_one(i); } }
module mcap_ring_one(i) translate([MCAP_X,MOTOR_C[1],MOTOR_C[2]]) rotate([0,90,0]) rotate(i*120) lugs(MCS+0.04-TCLR, MCS+0.64, 0.6, 1.6, n=1, w=6);
if (PART == "fit_mcap_locked") intersection() { dispense_body(); mcap_ring_rot(60); }
module hcap_ring_rot(a, n=3) translate([HCAP_X,0,-16]) rotate([0,-90,0]) rotate(a) { if (n==3) translate([0,0,-0.6]) cylinder(r=23.7-TCLR, h=3.6); lugs(23.7-TCLR, 24.4, 0.6, 1.6, n=n, w=6); }
if (PART == "fit_hcap_insert") intersection() { dispense_body(); for (i=[0:2]) hull() { hcap_ring_rot(i*120, 1); translate([20,0,0]) hcap_ring_rot(i*120, 1); } }
if (PART == "fit_hcap_locked") intersection() { dispense_body(); hcap_ring_rot(60); }
if (PART == "fit_tip_insert") intersection() { dispense_body(); translate([CHUTE[0],0,NECK_Z]) { sweep_z(-30) cylinder(d=21, h=4); for (i=[0:2]) rotate(i*120) sweep_z(-30) lugs(10.5, 11.6, 1.2, 1.4, n=1, w=5); } }
if (PART == "fit_tip_locked") intersection() { dispense_body(); translate([CHUTE[0],0,NECK_Z]) rotate(60) lid_tip(); }
if (PART == "fit_tongue_slide") intersection() { mount(); at_core() translate([LOBE[0], -14, 12]) linear_extrude(32+60) polygon([[0.01,-5.8],[0.01,5.8],[-3,5.8],[-5.9,9.6],[-5.9,-9.6],[-3,-5.8]]); }

// ===== parts in their ASSEMBLED position (world frame) for renders / assembly guide
if (PART == "A_mount")       mount();
if (PART == "A_core")        at_core() core();
if (PART == "A_bay_cover")   at_core() translate([COVER_X,0,0]) bay_cover();
if (PART == "A_button_cap")  at_core() translate([BTN[0],BTN[1],43]) button_cap();
if (PART == "A_jar_adapter") at_core() translate([0,0,FUN_TOP[1]]) jar_adapter();
if (PART == "A_dispense_body") at_disp() dispense_body();
if (PART == "A_motor_cap")   at_disp() motor_cap();
if (PART == "A_head_cap")    at_disp() head_cap();
if (PART == "A_lid_tip")     at_disp() translate([CHUTE[0],0,NECK_Z]) lid_tip();
if (PART == "A_flap")        at_disp() flap_placed();
if (PART == "A_sleeve")      at_disp() sleeve();
if (PART == "A_auger")       at_disp() auger();
// whole motor-cap dome twisting 60 deg about the motor axis must clear the arm body and the core
module mcap_twist(a) translate([MCAP_X,MOTOR_C[1],MOTOR_C[2]]) rotate([a,0,0]) translate([-MCAP_X,-MOTOR_C[1],-MOTOR_C[2]]) motor_cap();
if (PART == "fit_mcap_dome_body") intersection() { dispense_body(); union() { mcap_twist(30); mcap_twist(60); } }
if (PART == "fit_mcap_dome_core") intersection() { rotate([0,0,-lid_ang()]) translate([0,0,0]) core(); union() { mcap_twist(0); mcap_twist(30); mcap_twist(60); } }
if (PART == "fit_mcap_dome_static") intersection() { rotate([0,0,-lid_ang()]) core(); mcap_twist(0); }
// core vs the whole arm (body + motor cap) at rest and through the turret twist, both directions
module arm_hw() { dispense_body(); motor_cap(); }
for (a=[0,-30,-60,30,60]) if (PART == str("check_core_vs_arm", a)) intersection() { rotate([0,0,-lid_ang()+a]) core(); arm_hw(); }
module hcap_twist(a) translate([0,0,-16]) rotate([a,0,0]) translate([0,0,16]) head_cap();
if (PART == "fit_hcap_dome_body") intersection() { dispense_body(); union() { hcap_twist(30); hcap_twist(60); } }
if (PART == "check_flap_swing") intersection() { dispense_body(); for (a=[0,25,50,75]) flap_at(a) flap_local(); }
// the flap pocket must stay inside the food side: not into the servo pocket / boss hole / wires, not out through the skin (1.2 mm min wall)
if (PART == "check_flap_pocket_sealed") intersection() { flap_sweep(); union() { servo_space(); translate([FLAP[0]+0.4,-20,-40]) cube([40,40,40]); wire_paths(2);
    difference() { translate([-200,-200,-200]) cube(400); offset_outer(); } } }
module offset_outer() {   // disp_outer shrunk by 1.2 mm around the chute / head region
    hull() { translate([AT,0,-16]) sphere(r=HEAD_R-1.2); translate([AT+HEAD_L,0,-16]) sphere(r=HEAD_R-1.2); }
    hull() { translate([0,0,AXZ]) sphere(r=15-1.2); translate([AT,0,AXZ]) sphere(r=15-1.2); }
    translate([CHUTE[0],0,NECK_Z]) cylinder(d1=28-2.4, d2=30-2.4, h=-NECK_Z-24); }
if (PART == "check_motor_vs_caps") intersection() { motor28(); union() { motor_cap(); head_cap(); } }
if (PART == "check_servo_vs_caps") intersection() { sg90(); union() { motor_cap(); head_cap(); } }
