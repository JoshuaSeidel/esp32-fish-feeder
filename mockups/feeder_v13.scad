// ESP32 fish feeder v13 — consolidated review model (visual concept, not printable yet).
// Fixes from the v12 review: electronics bay inside a proper rear lobe (no holes), flush round bay
// cover, mount interface is a dovetail tongue on the flat back (no jagged cut), dispense head is a
// ball with a round twist-lock end cap (clean ring seam), every view uses the same core.
//
// World frame: x = in from the back rim's inner face (into the tank), y = along the rim,
// z = up, rim top at z = 0.  Core local frame: turret centre at origin, core bottom at z = 0.
MODE = "rimmed_lid";
// catalog | rimmed_lid | rimmed_out | rimless_drop | core_back | core_under | core_cut |
// disp_closed | disp_exploded | disp_xray | adapters | check_funnel | check_bay | check_shell
FLAP_OPEN = false;
SLIDE = 0;
$fn = 48;

// ---------------- colours ----------------
C_CORE = [0.30,0.30,0.33]; C_CAP = [0.80,0.80,0.85]; C_MOD = [0.38,0.38,0.41];
C_MNT = [0.85,0.45,0.15];  C_MNT2 = [0.25,0.6,0.35]; C_ADP = [0.62,0.64,0.66];
C_ESP = [0.12,0.12,0.45];  C_ULN = [0.1,0.5,0.22];   C_USB = [0.8,0.8,0.83];
C_WIRE = [0.85,0.2,0.1];   C_SERVO = [0.15,0.35,0.85]; C_FLAP = [0.97,0.97,0.97];
C_AUG = [0.95,0.45,0.1];   C_FOOD = [0.55,0.32,0.14]; C_MOTOR = [0.75,0.75,0.78];

// ---------------- measured / design values ----------------
HOLE = [28, -41.5]; NECK_D = 68.5; JAR_D = 89;
CX = 50; CZ = 42;                       // core turret position (x) and core bottom height
WALL = 3;

// ================= JAR ADAPTERS =================
ADAPTERS = [["Xtreme Nano", 68.5, 89], ["38-400", 38, 48], ["53-400", 53, 64], ["70-400", 70, 84], ["89-400", 89, 100]];
module jar_adapter(i) let(d = ADAPTERS[i][1]) color(C_ADP) render() difference() {
    union() { cylinder(d=80, h=6); hull() { translate([0,0,5]) cylinder(d=80, h=1); translate([0,0,10]) cylinder(d=d+9, h=14); } }
    translate([0,0,12]) cylinder(d=d+0.8, h=20);
    translate([0,0,10.5]) difference() { cylinder(d=d+0.8, h=2); cylinder(d=d-7, h=2); }
    hull() { translate([0,0,-1]) cylinder(d=56, h=1); translate([0,0,12]) cylinder(d=min(d-6,74), h=0.1); }
    for (a=[0:12:359]) rotate(a) translate([(d+9)/2+0.3,0,12]) cylinder(d=2.4, h=14, $fn=12);
}
module jar(i=0) let(n = ADAPTERS[i][1], b = ADAPTERS[i][2]) {
    color([0.95,0.95,0.93]) cylinder(d=n, h=12);
    color([0.95,0.95,0.93]) translate([0,0,12]) cylinder(d1=n+4, d2=b, h=6);
    color([0.95,0.95,0.93]) translate([0,0,18]) cylinder(d=b, h=84);
    color(i == 0 ? [0.1,0.45,0.75] : [0.75,0.3,0.25]) translate([0,0,36]) cylinder(d=b+0.6, h=46);
}

// ================= CORE =================
FUN_TOP = [60, 46]; FUN_BOT = [14, 8];
LOBE = [-70, -28, 26];                  // x0, x1, half-width (flat-bottomed rear lobe)
BAY  = [-65, -36, 23, 3, 44];           // x0, x1, half-width, z0, z1 (3 mm walls)
USB  = [10, 8.8];                       // USB-C port centre on the back face (y, z)
COVER = [-50.5, 34];                    // bay cover centre x, diameter (stays inside the bay walls)
module rrect(x0, x1, hw, r) translate([x0+r, -hw+r]) offset(r) square([x1-x0-2*r, 2*hw-2*r]);
module funnel_solid(g=0) hull() { translate([0,0,FUN_TOP[1]]) cylinder(d=FUN_TOP[0]+2*g, h=0.1); translate([0,0,FUN_BOT[1]]) cylinder(d=FUN_BOT[0]+2*g, h=0.1); }
module core_outer() intersection() { translate([-200,-200,0]) cube([400,400,200]); core_hull(); }   // flat base at z = 0 (printable)
module core_hull() hull() {
    cylinder(d=60, h=2);
    translate([0,0,20]) scale([1,1,0.6]) sphere(d=74);
    translate([0,0,40]) cylinder(d=88, h=12);
    linear_extrude(47) rrect(LOBE[0], LOBE[1], LOBE[2], 8);
}
module bay() translate([0,0,BAY[3]]) linear_extrude(BAY[4]-BAY[3]) rrect(BAY[0], BAY[1], BAY[2], 3);
module usb_port() translate([LOBE[0]-1, USB[0], USB[1]]) rotate([0,90,0]) hull() for (s=[-1,1]) translate([0,s*3.6,0]) cylinder(d=7.2, h=LOBE[0]*-1-60);
module tongue() translate([LOBE[0], -14, 12]) linear_extrude(32) polygon([[0.01,-6],[0.01,6],[-3,6],[-6,10],[-6,-10],[-3,-6]]);   // dovetail onto the mount post
module core() color(C_CORE) render() difference() {
    union() { core_outer(); tongue(); }
    funnel_solid(); translate([0,0,-1]) cylinder(d=14, h=FUN_BOT[1]+1.1); translate([0,0,FUN_TOP[1]]) cylinder(d=80.6, h=20);
    bay(); usb_port();
    translate([COVER[0],0,-1]) cylinder(d=COVER[1], h=BAY[3]+1.01);                  // round bay opening
    translate([-18.5,-5,-1]) cube([7,10,9]);                                          // module socket pocket (15 mm from the food outlet axis)
    hull() { translate([-37,0,5.5]) sphere(r=2.5); translate([-15,0,5.5]) sphere(r=2.5); }    // wire duct bay -> socket, below the funnel
    translate([0,0,-1]) difference() { cylinder(d=40.4, h=3); cylinder(d=20, h=3); } // turret seat
}
module bay_cover() color(C_CAP) translate([COVER[0],0,-0.3]) cylinder(d=COVER[1]-0.4, h=BAY[3]-0.2);   // sits 0.3 mm proud so the seam reads
module socket8() color([0.98,0.92,0.7]) translate([-18,-4.5,-0.2]) cube([6,9,7]);      // 8-pin socket for the dispense module plug
module esp32()   { color(C_ESP) translate([-64,1,6]) cube([22.5,18,1.2]); color(C_USB) translate([-64.8,USB[0]-4.5,USB[1]-1.6]) cube([7.5,9,3.2]); }
module uln2003() color(C_ULN) translate([-58,-21,12]) cube([16,32,31]);
module bay_wires() color(C_WIRE) { hull() { translate([-44,0,14]) sphere(1.2); translate([-38,0,5.5]) sphere(1.2); } hull() { translate([-38,0,5.5]) sphere(1.2); translate([-15,0,5.5]) sphere(1.2); } }
module electronics() { esp32(); uln2003(); bay_wires(); socket8(); }
module usb_cable() color([0.25,0.25,0.27]) translate([LOBE[0],USB[0],USB[1]]) rotate([0,-90,0]) { hull() for (s=[-1,1]) translate([0,s*3,0]) cylinder(d=6,h=9); translate([0,0,9]) cylinder(d=4,h=28); }
module button() { color([0.55,0.85,0.95]) translate([LOBE[0]-1.5,10,32]) rotate([0,-90,0]) cylinder(d=16, h=1.5); color([0.85,0.95,1]) translate([LOBE[0]-1.6,10,32]) rotate([0,-90,0]) difference() { cylinder(d=17.4,h=0.2); cylinder(d=16,h=0.2); } }   // feed button + light ring on the back face

// ================= DISPENSE MODULE (local: turret at origin, arm along +x) =================
AXZ = -14;
module disp_outer(at) {
    cylinder(d=40, h=6);                                              // turret plug
    hull() { translate([0,0,-2]) cylinder(d=44, h=2); translate([-14,0,-22]) sphere(r=25.5); } // motor housing (motor slides in from the back)
    hull() { translate([0,0,AXZ]) sphere(r=15); translate([at,0,AXZ]) sphere(r=15); }            // arm (15 mm: 1.5 mm walls around the wire channel)
    hull() { translate([at,0,-16]) sphere(r=22); translate([at+8,0,-16]) sphere(r=22); }          // head (short capsule; servo + flap go in from its end)
    translate([at-6,0,-40]) cylinder(d1=22, d2=28, h=16);                                        // spout neck
}
module disp_inner(at) {
    translate([-14,0,-22]) sphere(r=23.5);
    translate([-4,0,AXZ]) rotate([0,90,0]) cylinder(d=16.4, h=at+4);
    translate([-3,0,AXZ-11.5]) rotate([0,90,0]) cylinder(d=4, h=at-17);  // servo wire channel UNDER the auger bore; stops before the drop chute
    hull() { translate([-8,16,-14]) sphere(r=2); translate([-8,16,0.5]) sphere(r=2); }  // riser beside the motor
    hull() { translate([-8,16,0.5]) sphere(r=2); translate([-15,0,3]) sphere(r=2); }    // over the motor's wire box to the plug
    translate([-18.5,-5,-1]) cube([7,10,8]);                            // plug opening in the turret top
    hull() { translate([at+8,10.5,-2]) sphere(r=2); translate([at-6,10.5,-3]) sphere(r=2); }        // lead channel from the servo pocket, over the chute
    hull() { translate([at-6,10.5,-3]) sphere(r=2); translate([at-20,10.5,AXZ-6]) sphere(r=2); }      // down beside the bore
    hull() { translate([at-20,10.5,AXZ-6]) sphere(r=2); translate([at-20,0,AXZ-11.5]) sphere(r=2); }  // into the under-bore channel
    intersection() { hull() { translate([at,0,-16]) sphere(r=20); translate([at+8,0,-16]) sphere(r=20); } translate([at+3,-30,-60]) cube([40,60,80]); }   // SERVO POCKET (sealed, x >= at+3)
    translate([at-6,0,-41]) cylinder(d=14, h=41+AXZ+1);                                                 // FOOD CHUTE (outlet -> spout), wall to the pocket at x at+1..at+3
    intersection() { hull() { translate([at,0,-16]) sphere(r=20); translate([at+8,0,-16]) sphere(r=20); } translate([at-30,-7,AXZ-10]) cube([31,14,12]); }   // flap swing space inside the chute
    translate([0,0,-1]) cylinder(d=14, h=8);
}
MCAP_X = -18;                                   // motor cap = back dome of the motor ball (x < -18), below the turret flange
module mcap_zone() difference() { translate([-100,-60,-90]) cube([100+MCAP_X, 120, 100]); translate([0,0,-0.01]) cylinder(d=40.4, h=10); }
HCAP_DX = 4;                                    // head cap = end dome of the head ball (x > at+4)
module hcap_zone(at) translate([at+HCAP_DX,-40,-80]) cube([60,80,120]);
module disp_body(at) color(C_MOD) render() difference() { disp_outer(at); disp_inner(at); mcap_zone(); hcap_zone(at); }
module motor_cap(at) color(C_CAP) render() intersection() { difference() { disp_outer(at); disp_inner(at); } mcap_zone(); }
module head_cap(at)  color(C_CAP) render() intersection() { difference() { disp_outer(at); disp_inner(at); } hcap_zone(at); }
// real-size bought parts (local frame of the dispense module)
module motor28() {           // 28BYJ-48: can 28x19, ears 42 tip-to-tip (7 wide, at the shaft face), wire box on top, shaft 5 mm on the auger axis
    color(C_MOTOR) translate([-24,0,-22]) rotate([0,90,0]) cylinder(d=28, h=19);
    color(C_MOTOR) translate([-6,-21,-25.5]) cube([1,42,7]);
    color([0.2,0.4,0.85]) translate([-22,-8,-22+13]) cube([14,16,5]);
    color(C_MOTOR) translate([-5,0,AXZ]) rotate([0,90,0]) cylinder(d=5, h=9);
}
module sg90() color(C_SERVO) {   // 22.6 x 12.2 body, ears 31.8 along its length (vertical here), output on top facing +x
    translate([0,-6.1,-29]) cube([12.2,12.2,22.6]);
    translate([2,-6.1,-29-4.6]) cube([2.6,12.2,31.8]);
}
module disp_parts(at) {
    motor28();
    color(C_AUG) translate([-4,0,AXZ]) rotate([0,90,0]) linear_extrude(height=at, twist=-360*at/8, slices=max(40,at*4))
        union() { circle(2); intersection() { circle(4.9); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
    color([0.85,0.85,0.88,0.4]) translate([-4,0,AXZ]) rotate([0,90,0]) difference() { cylinder(d=16, h=at+2); translate([0,0,-1]) cylinder(d=10.4, h=at+4); translate([-9,0,0.5]) cube([10,7,13]); }   // inlet window under the turret
    translate([at+3.5,0,1.5]) sg90();
    color(C_FLAP) translate([at+1,0,AXZ-9]) rotate([0,FLAP_OPEN?75:0,0]) translate([-14,-7,0]) cube([14,14,1.6]);   // hinged at the chute wall; servo shaft passes through a sealed hole
    color(C_WIRE) {   // servo -> channel under the bore -> around the motor end -> up beside the motor -> plug
        hull() { translate([at+8,10.5,-2]) sphere(1.2); translate([at-6,10.5,-3]) sphere(1.2); }     // servo lead leaves the servo pocket over the chute
        hull() { translate([at-6,10.5,-3]) sphere(1.2); translate([at-20,10.5,AXZ-6]) sphere(1.2); }    // down beside the bore, behind the drop chute
        hull() { translate([at-20,10.5,AXZ-6]) sphere(1.2); translate([at-20,0,AXZ-11.5]) sphere(1.2); }
        hull() { translate([at-20,0,AXZ-11.5]) sphere(1.2); translate([-3,0,AXZ-11.5]) sphere(1.2); }
        hull() { translate([-3,0,AXZ-11.5]) sphere(1.2); translate([-3,16,AXZ-11.5]) sphere(1.2); }
        hull() { translate([-3,16,AXZ-11.5]) sphere(1.2); translate([-8,16,-14]) sphere(1.2); }
        hull() { translate([-8,16,-14]) sphere(1.2); translate([-8,16,0.5]) sphere(1.2); }
        hull() { translate([-8,16,0.5]) sphere(1.2); translate([-15,0,1.5]) sphere(1.2); }
    }
    color([0.98,0.92,0.7]) translate([-18,-4.5,0.5]) cube([6,9,6]);  // 8-pin plug (pushes up into the core socket)
    if (FLAP_OPEN) color(C_FOOD) for (i=[0:7]) translate([at-8+(i%2)*2, (i%3)-1, AXZ-4-i*4.5]) sphere(r=1.6);
}
module dispense(at) { disp_body(at); motor_cap(at); head_cap(at); }
module tip_lid()  color(C_MNT)  render() difference() { union() { cylinder(d=22, h=3); translate([0,0,-16]) cylinder(d=18.4, h=16.01); } translate([0,0,-17]) cylinder(d=12, h=21); }
module tip_open() color(C_MNT2) render() difference() { union() { cylinder(d=22, h=3); translate([0,0,-8]) cylinder(d1=19, d2=17, h=8.01); } translate([0,0,-9]) cylinder(d=12, h=13); }
ARMS = [22, 45, 80];                            // DROP, ARM-45, ARM-80 (head centre distance)
function spout_r(k) = ARMS[k] - 6;

// ================= MOUNTS =================
POST_X = -32;                                   // world x of the mount post (core tongue slides in)
module post(y) translate([POST_X, y-12-14+14, 5]) cube([6, 20, CZ+12+32-5]);   // stops at the tongue top; cable passes beside it
module carriage(y) { translate([POST_X-2, y-14, 5]) cube([12, 28, 4]); color([0.6,0.6,0.62]) translate([POST_X+4, y+14, 7]) rotate([-90,0,0]) cylinder(d=10, h=4); }
module mount_rimmed(py) {
    color(C_MNT) render() difference() {
        union() {
            translate([-36,4,0]) cube([51,54,5]);
            hull() for (y=[6,56]) translate([2.5,y,-11]) cylinder(r=2.5, h=11.01, $fn=20);
            hull() for (y=[4,58], z=[-38,2]) translate([-23.3,y,z]) sphere(r=4.5, $fn=20);
        }
        translate([-18.8,-10,-50]) cube([18.8,80,50]);
    }
    color(C_MNT) { translate([SLIDE,0,0]) { post(py); carriage(py); } }
    color([0.6,0.6,0.62]) for (y=[18.5,43.5]) translate([-36,y,-10]) rotate([0,90,0]) { cylinder(d=12, h=4); cylinder(d=4, h=17); }
}
JAW = 16; GLASS = 10;
module mount_rimless(py) {
    color(C_MNT2) render() difference() {
        union() {
            translate([-36,4,0]) cube([51,54,5]);
            hull() for (y=[6,56], z=[-26,0]) translate([2,y,z]) sphere(r=2, $fn=16);
            hull() for (y=[4,58], z=[-30,2]) translate([-JAW-6,y,z]) sphere(r=4.5, $fn=20);
        }
        translate([-JAW,-10,-50]) cube([JAW,80,50]);
    }
    color([0.15,0.15,0.15]) translate([-GLASS-3,10,-24]) cube([3,42,18]);
    color(C_MNT2) translate([SLIDE,0,0]) { post(py); carriage(py); }
}

// ================= ASSEMBLIES =================
// core placed so its back tongue sits in the mount post: tongue tip at LOBE[0]-6 = POST_X+6
module feeder(y0, ang, k, tip) translate([POST_X+6-(LOBE[0]-6)+SLIDE, y0+14, CZ]) {
    core(); bay_cover(); button(); usb_cable();
    translate([0,0,FUN_TOP[1]]) { jar_adapter(0); translate([0,0,12]) jar(0); }
    rotate([0,0,ang]) translate([0,0,0]) {
        dispense(ARMS[k]);
        translate([ARMS[k]-6,0,-40]) { if (tip == 0) tip_lid(); else tip_open(); }
    }
}
function core_x() = POST_X+6-(LOBE[0]-6)+SLIDE;
module rim_ctx()   color([0.08,0.1,0.16]) translate([-18.8,-120,-20]) cube([18.8,260,20]);
module lid_ctx()   color([0.85,0.9,0.95,0.45]) render() difference() {
    translate([0,-120,-10]) cube([120,260,4]);
    translate([HOLE[0],HOLE[1],-11]) cylinder(d=20,h=6);
    translate([-1,0,-11]) cube([30,61,6]);
}
module glass_ctx() { color([0.75,0.9,0.95,0.5]) translate([-GLASS,-120,-120]) cube([GLASS,260,120]);
                     color([0.2,0.5,0.85,0.18]) translate([0.6,-119,-119]) cube([118,258,93]); }

// lid hole config: ARM-80, spout lands on the hole
LID_Y0 = 15.15;                                   // mount position along the square opening: spout lands on the hole centre
function lid_ang() = let(cx = core_x(), cy = LID_Y0+14, dx = HOLE[0]-cx, dy = HOLE[1]-cy) atan2(dy, dx);
function lid_dist() = let(cx = core_x(), cy = LID_Y0+14) norm([HOLE[0]-cx, HOLE[1]-cy]);

if (MODE == "rimmed_lid")   { rim_ctx(); lid_ctx(); mount_rimmed(LID_Y0); feeder(LID_Y0, lid_ang(), 2, 0); echo(SPOUT_DIST=lid_dist(), ARM80=spout_r(2)); }
if (MODE == "rimmed_out")   { rim_ctx(); color([0.2,0.5,0.85,0.18]) translate([0.6,-119,-80]) cube([118,258,55]); mount_rimmed(LID_Y0); feeder(LID_Y0, 0, 1, 1); }
if (MODE == "slide")        { rim_ctx(); mount_rimmed(LID_Y0); feeder(LID_Y0, 0, 1, 1); }
if (MODE == "rimless_drop") { glass_ctx(); mount_rimless(LID_Y0); feeder(LID_Y0, 0, 0, 1); }
if (MODE == "core_back" || MODE == "core_under") { core(); bay_cover(); button(); usb_cable(); socket8(); }
if (MODE == "core_cut") {
    color(C_CORE) render() difference() { core(); translate([-120,-100,-50]) cube([240,100,200]); }
    color(C_CAP) render() difference() { bay_cover(); translate([-120,-100,-50]) cube([240,100,200]); }
    electronics(); usb_cable();
    color(C_FOOD) for (i=[0:40]) let(z=10+(i*37)%34, r=(z-8)/38*26*((i*13)%10)/10, a=(i*67)%180)
        translate([r*cos(a), abs(r*sin(a))*0.3+3, z]) sphere(r=1.6, $fn=10);
}
if (MODE == "disp_closed")   { dispense(45); translate([39,0,-40]) tip_lid(); }
if (MODE == "disp_xray")     { color(C_MOD) render() difference() { disp_body(45); translate([-100,-100,-100]) cube([300,100,200]); }
                               color(C_CAP) render() difference() { motor_cap(45); translate([-100,-100,-100]) cube([300,100,200]); }
                               color(C_CAP) render() difference() { head_cap(45); translate([-100,-100,-100]) cube([300,100,200]); }
                               disp_parts(45); translate([39,0,-40]) tip_lid(); }
if (MODE == "disp_exploded") { disp_body(45); translate([-120,0,0]) motor_cap(45); translate([-60,0,0]) motor28();
                               translate([60,0,0]) head_cap(45);
                               translate([120,0,0]) { sg90(); color(C_FLAP) translate([22,-7,-20]) cube([14,14,2]); }
                               translate([40,-170,0]) { color(C_AUG) translate([-4,0,AXZ]) rotate([0,90,0]) linear_extrude(height=45, twist=-360*45/8, slices=400) union() { circle(2); intersection() { circle(4.9); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
                                                       color([0.85,0.85,0.88,0.5]) translate([-4,0,AXZ]) rotate([0,90,0]) difference() { cylinder(d=16, h=47); translate([0,0,-1]) cylinder(d=10.4, h=49); } }
                               translate([39,0,-75]) tip_lid(); }
if (MODE == "catalog") {
    core(); bay_cover(); button(); translate([0,0,70]) { jar_adapter(0); translate([0,0,40]) jar(0); }
    for (k=[0:2]) translate([-60+k*110, -150, 0]) dispense(ARMS[k]);
    translate([220,-40,0]) tip_lid(); translate([250,-40,0]) tip_open();
    translate([200,40,0]) { translate([-4,0,0]) rotate([0,90,0]) color(C_AUG) cylinder(d=16,h=50); translate([-4,25,0]) rotate([0,90,0]) color([0.95,0.75,0.1]) cylinder(d=18,h=50); }
    translate([-290,60,0]) mount_rimmed(31); translate([-290,170,0]) mount_rimless(31);
}
if (MODE == "adapters") for (k=[0:4]) translate([k*115,0,0]) { jar_adapter(k); translate([0,0,12]) jar(k); }
// ---- checks: each must render EMPTY ----
if (MODE == "check_funnel") intersection() { electronics(); funnel_solid(WALL); }
if (MODE == "check_bay")    difference() { union() { esp32(); uln2003(); } bay(); translate([LOBE[0]-2,USB[0]-6,USB[1]-4]) cube([8,12,8]); }
if (MODE == "check_shell")  difference() { translate([0,0,BAY[3]-2]) linear_extrude(BAY[4]-BAY[3]+4) offset(2) rrect(BAY[0], BAY[1], BAY[2], 3); core_outer(); }

// ---- assembly checks (each must render EMPTY); AT = arm length to test ----
AT = 45;
module body_no_caps(at) difference() { disp_outer(at); disp_inner(at); mcap_zone(); hcap_zone(at); }
module cart(at, dx=0) translate([-4+dx,0,AXZ]) rotate([0,90,0]) cylinder(d=16,h=at+2);
module servo_at(at, dx=0) translate([at+3.5+dx,0,1.5]) sg90();
if (MODE == "check_motor_fits")   difference() { motor28(); disp_inner(AT); }
if (MODE == "check_motor_path")   intersection() { hull() { motor28(); translate([-60,0,0]) motor28(); } body_no_caps(AT); }
if (MODE == "check_servo_fits")   difference() { servo_at(AT); disp_inner(AT); }
if (MODE == "check_servo_path")   intersection() { hull() { servo_at(AT); servo_at(AT, 70); } body_no_caps(AT); }
if (MODE == "check_cart_path")    intersection() { hull() { cart(AT); cart(AT, -90); } body_no_caps(AT); }      // from the BACK, before the motor
if (MODE == "check_parts_clash")  union() { intersection() { motor28(); servo_at(AT); } intersection() { cart(AT); servo_at(AT); } intersection() { cart(AT); difference() { motor28(); translate([-5,0,AXZ]) rotate([0,90,0]) cylinder(d=5.4, h=10); } } }
if (MODE == "check_servo_vs_food") intersection() { minkowski() { servo_at(AT); cube(1.6, center=true); } union() { translate([AT-6,0,-41]) cylinder(d=14, h=41+AXZ+1); cart(AT); } }   // >= 0.8 mm wall
// ---- assembly sequence (local frame of the ARM-45 dispense module) ----
STEP = 1;
module cart45(dx=0) translate([dx,0,0]) {
    color(C_AUG) translate([-4,0,AXZ]) rotate([0,90,0]) linear_extrude(height=45, twist=-360*45/8, slices=180) union() { circle(2); intersection() { circle(4.9); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } }
    color([0.85,0.85,0.88,0.45]) translate([-4,0,AXZ]) rotate([0,90,0]) difference() { cylinder(d=16, h=47); translate([0,0,-1]) cylinder(d=10.4, h=49); }
}
module cut_y(keep_pos=true) children();
if (MODE == "insert") {
    color(C_MOD) render() difference() { body_no_caps(45); translate([-100,-100,-100]) cube([300,100,200]); }
    if (STEP == 1) { cart45(-70); translate([-150,0,0]) motor28(); translate([-215,0,0]) motor_cap(45); }
    if (STEP >= 2) cart45(0);
    if (STEP == 2) { translate([-70,0,0]) motor28(); translate([-140,0,0]) motor_cap(45); }
    if (STEP >= 3) motor28();
    if (STEP == 3) { translate([-60,0,0]) motor_cap(45); servo_at(45, 55); color(C_FLAP) translate([45+1+30,0,AXZ-9]) translate([-14,-7,0]) cube([14,14,1.6]); translate([110,0,0]) head_cap(45); }
    if (STEP == 4) { servo_at(45); color(C_FLAP) translate([45+1,0,AXZ-9]) translate([-14,-7,0]) cube([14,14,1.6]);
                     color(C_CAP) render() difference() { motor_cap(45); translate([-100,-100,-100]) cube([300,100,200]); }
                     color(C_CAP) render() difference() { head_cap(45); translate([-100,-100,-100]) cube([300,100,200]); }
                     translate([39,0,-40]) tip_lid(); }
}
