// ESP32 fish feeder v2 - PRINTABLE PARTS (approved 2026-12-06 layout: shared pod + reach option + mount option)
// One source for every part, hardware envelope and fit check.  PART= selects; check_* / fit_* must render EMPTY.
//
// LOCAL frame (all parts): origin = jar centre on the lid surface, z = 0 = underside of base and shell,
// +x = toward the drop (nose), +y = toward the viewer (button side), -y = back (USB-C, mount).
// WORLD frame (75g tank): x in from the rim's inner face, y along the rim, z = 0 rim/lid top.
//
// Carried over unchanged from feeder_parts.scad (all confirmed by prints / samplers):
//   jar adapter + its socket and bayonet, auger flight profile, shaft socket DSHAFT [5.5,3.3],
//   servo spline 5.1 press fit, M4 sizes (+0.4 for this printer's tight holes), rim clamp geometry,
//   twist-lock clearance 0.5, measured hole position / size.
V = "offset";            // "offset" = nose reaches the lid hole | "straight" = drops just in front of the jar
MOUNT = "rim";           // "rim" = 75g rim + square opening | "glass" = rimless glass clamp (4-15 mm)
GLASS_T = 10;            // glass thickness used for the rimless renders / checks
PART = "assembly";
$fn = 64;

// ====================== measured / proven values ======================
HOLE = [28.4, -42.5]; HOLE_D = 19; RIM_W = 18.8;
JAR_CREST = 68.5; JAR_PITCH = 5.0; JAR_CLR = 0.75; JAR_DEPTH = 1.3;
SPLINE_D = 5.1; DSHAFT = [5.5, 3.3];
M4_CLR = 4.6; M4_NUT_AF = 7.4; M4_NUT_T = 3.6; M4_HEAD_D = 7.6; M4_HEAD_H = 4.4;
TCLR = 0.5;

// ====================== layout ======================
JC  = [30, 30.5];                                   // offset option: jar centre (pod covers the whole square opening)
ANG = atan2(HOLE[1]-JC[1], HOLE[0]-JC[0]);          // local +x -> world
OUT = V == "offset" ? norm(HOLE - JC) : 30;         // drop centre (local x)
SDIR = V == "offset" ? -1 : 1;                      // servo body runs back toward the pod (offset) or out into the nose (straight)
PR = 48; AW = 2; PRI = PR - AW;                     // pod outer radius, shell wall, pod inner radius
SC = 0.3;                                           // shell <-> base clearance
FL = 2;                                             // base floor
LIFT = 25;                                          // pod underside sits 25 mm above the lid / rim top (lid lifts and slides out under it)
SLOPE = 10;                                         // auger runs 10 deg downhill from the jar to the drop (food + moisture run away from the motor)
XF = -19.5;                                         // motor face (ears) x, in the auger frame
CAN_Z = 25.8;                                       // motor can centre height (same in both layouts): can hangs BELOW the shaft so it clears the funnel.
                                                    // 2026-12-07 base test print: +4 so the wire box (confirmed on the BOTTOM) has ~7 mm over the floor for the lead to bend
AZ = CAN_Z - (OUT - XF + 9.5)*sin(SLOPE) + 8*cos(SLOPE);   // auger axis height at the drop (offset 12.0, straight 19.4)
AZ0 = AZ + OUT*tan(SLOPE);                          // axis height under the jar (x = 0)
TUBE_D = 16; BORE = 10.4;                           // food tube (integrated in the base)
AFL_D = 12.6; AFL_T = 1.2; CB_D = 13.4;             // auger seal flange in a counterbore; its front face runs 0.15 off the step
AUG0 = XF + 1.6 + 0.2;                              // auger back face: 0.2 in front of the motor boss -> step gap is 0.15..0.35 (< 0.5 pellet)
CB_X = AUG0 + AFL_T + 0.15;                         // counterbore step (seal face; also stops the auger walking forward)
TUBE_X0 = XF + 0.4; TUBE_X1 = OUT + 7; BORE_X1 = OUT + 5.5;
WIN = [12, 9];                                      // funnel outlet slot (x length, y width): opens straight into the auger trough; 9 <= bore width at FB along the whole sloped window (no ledges)
FB = AZ0 + 1.5;                                     // funnel inner bottom: 1.5 above the axis under the jar -> the funnel feeds an open trough over the auger (no closed tube under it)
FANG = 50; FUN_D = 59; FUN_H = 2/sin(FANG);         // funnel wall angle, top inner dia, horizontal wall thickness
SZ = FB + (FUN_D - WIN[1])/2 * tan(FANG);           // socket floor = jar-adapter seat (56.4)
FTOP = SZ - 0.25;                                   // funnel lip top (0.25 under the adapter's bottom face)
AH = SZ + 8;                                        // shell top
// servo (SG90, measured): shaft DOWN, gate disc under the floor
SY = 15; ZC = 11.8;                                 // shaft y, servo boss-face height (spline tip = ZC-8.4 = 1 mm into the gate)
SV_CASE = [23.3, 12.4, 24.3]; SV_SHAFT = 5.9;       // footprint length/width, height (along shaft), shaft from the near end
SV_EAR = [33, 3.0, 2.6]; SV_HOLES = 27;             // ear span, ear offset from boss face, ear thickness, hole spacing
function sv_cx() = OUT + SDIR*(SV_CASE[0]/2 - SV_SHAFT);   // case centre x
NT = ZC + SV_CASE[2] + 4.2;                          // nose inner top: servo top + cable bend
NX1 = V == "offset" ? OUT + 13.5 : OUT + 25.5;      // nose inner end (room for the floor-plate hook + 1.6 mm wall)
NY = [-14, 23];                                     // nose inner y range (-14: room for the spout pad round the outlet)
ZB = 32;                                            // feed-button height (pod front wall, +y)
// gate chamber: enclosed inside the nose, closed underneath by the floor plate (+ spout). Gate never touches the lid.
PT = 2.0;                                            // floor plate thickness (its top = chamber floor)
GZ0 = PT + 0.4; GT = 1.6; CH_TOP = GZ0 + GT + 0.3;   // gate bottom / thickness, chamber ceiling (0.4 below, 0.3 above)
GATE_L = SY + 7.5; GATE_W = 15; GATE_OPEN = 60;      // 2.5 mm overlap round the d10 drop; 60 deg fully uncovers it
HUB_D = 7; HUB_HOLE = 7.6;                           // gate hub in the chamber ceiling (0.3 radial)
RING = [9.8, 11.8]; RING_H = 1.0; GROOVE = [9.2, 12.4];   // labyrinth: ring on the gate top runs in a ceiling groove (0.3 all round)
GATE_HUB = 12.8; COLLAR_D = 15.2;                    // gate disc round the hub (covers the ring), base collar round the groove
SPOUT_GAP = 4;                                       // spout tip stops 4 mm above the lid (lid can tip ~10 deg and slide out under it)
SPOUT_DIP = V == "offset" ? LIFT - SPOUT_GAP : 0;   // offset: spout from the gate outlet down to just above the lid hole; straight: flush outlet (open water)
// spout = funnel: pushed up into the plate from below and twisted 90 deg to lock (hidden bayonet, hard stop)
SP_TOP = 20; SP_TIP = 16;                            // outside dia at the pod / at the tip (tip wall 2 mm: sturdy, not a thin wet edge)
SP_IN = [10.6, 12];                                  // bore at the top / at the tip: widens downward, the 10 mm pellet stream never touches the wet tip
SP_COL = 13; SP_R = 10.5;                            // collar through the plate (hole 13.4); plate pad radius round the outlet
SP_LUG = [3, 8.0, 0.9]; SP_LOCK = 90;                // lug width, outer radius, thickness; twist to lock
SP_REC = [8.3, 1.0];                                 // lug recess outer radius, depth (in the plate top)
PS = V == "offset" ? [44, 11.5] : [15, -12];         // floor-plate screw (M4x16 from underneath into a dropped-in nut)
PSJ = V == "offset" ? [58, 8] : [26, -3];            // where the screw tab joins the plate
PX1 = OUT + (SDIR > 0 ? 15*sin(GATE_OPEN) + 9.1 : 10.1);   // plate's hook end (x): clears the CLOSED gate tip (OUT+7.5) by 0.4 while the plate goes up 1.2 short
SLIDE = 1.2;                                         // plate goes up 1.2 mm short of home, then slides +x onto its hook
TAB_H = M4_HEAD_H + 1.2;                             // screw tab: flush counterbore + 1.2 web
// screws
BOSS = [[-29,-29], [29,-29], [-26,32]];             // shell screws (M4x16 from underneath)
SHELL_BOSS_Z = 7;
// mount screws: world points on the fin (M4x20 from under the fin), mapped to local
MSW = [[5.25, 13], [5.25, 48]];
PLATE_W = [[-27.8, 10.5], [6, 54]];                 // mount plate footprint (world x, y)
PLATE_T = 3;

// ====================== frame helpers ======================
U = [cos(ANG), sin(ANG)]; Vv = [-sin(ANG), cos(ANG)];
function to_local(p) = [ (p[0]-JC[0])*U[0] + (p[1]-JC[1])*U[1], (p[0]-JC[0])*Vv[0] + (p[1]-JC[1])*Vv[1] ];
MS = [for (p = MSW) to_local(p)];
echo(OUT=OUT, ANG=ANG, MS=MS, SZ=SZ, AH=AH, LIFT=LIFT, SLOPE=SLOPE, AZ=AZ, JCX=JC[0], JCY=JC[1], UX0=UX0, UY=UY, UZ0=UZ0, ULNW=ULN_S[0], ULNH=ULN_S[1]);
module to_world() translate([JC[0], JC[1], LIFT]) rotate([0,0,ANG]) children();          // local -> world (pod raised by LIFT)
module from_world() rotate([0,0,-ANG]) translate([-JC[0], -JC[1], -LIFT]) children();
module to_world_xy() translate([JC[0], JC[1], 0]) rotate([0,0,ANG]) children();          // plan-view only (no lift)
module from_world_xy() rotate([0,0,-ANG]) translate([-JC[0], -JC[1], 0]) children();
module axis_frame() translate([OUT, 0, AZ]) rotate([0, SLOPE, 0]) translate([-OUT, 0, -AZ]) children();   // auger frame: tilted about the drop, motor end UP

// ====================== generic helpers ======================
function frac(x) = x - floor(x);
module rslot(l, w) hull() for (s=[-1,1]) translate([s*(l-w)/2, 0]) circle(d=w);
module rbox2(x0, x1, y0, y1, r) translate([x0+r, y0+r]) offset(r) square([x1-x0-2*r, y1-y0-2*r]);
module lugs(r_in, r_out, z0, h, n=3, w=6, a0=0) for (i=[0:n-1]) rotate(a0+i*360/n) translate([0,0,z0])
    intersection() { difference() { cylinder(r=r_out, h=h); translate([0,0,-1]) cylinder(r=r_in-0.5, h=h+2); } translate([0,-w/2,0]) cube([r_out+1, w, h]); }
BAY_LOCK = -60;   // twist direction + angle to lock (clockwise from above = the jar thread's tightening direction)
module bayonet_cut(r_in0, r_out, z_open, z0, z1, n=3, w=6, a0=0) {
    r_in = r_in0 - 0.05;
    a_slot = asin((w+0.6)/2/r_in) + 0.2;    // half-angle of the entry slot
    a_lug  = asin(4/40) + 1.0;              // half-angle of the lug (w 8 at r 40) + 1 deg
    for (i=[0:n-1]) rotate(a0 + i*360/n + BAY_LOCK - a_lug) rotate_extrude(angle = -BAY_LOCK + a_lug + a_slot, $fn=180)
        polygon([[r_in-0.6, z0], [r_out, z0], [r_out, z1-(r_out-r_in)], [r_in, z1], [r_in-0.6, z1]]);   // ceiling 45 deg: prints upright
    for (i=[0:n-1]) rotate(a0+i*360/n) intersection() {
        translate([0,0,min(z_open,z0)-0.01]) difference() { cylinder(r=r_out, h=max(z_open,z1)-min(z_open,z0)+0.02); translate([0,0,-1]) cylinder(r=r_in, h=200); }
        translate([0,-(w+0.6)/2,-100]) cube([r_out+1, w+0.6, 200]); }
}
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
module shaft_socket(rd, fl, depth=9.5) {             // proven (sampler #1): round root + flats + 0.6 entry chamfer, opening at z = 0
    translate([0,0,-1]) cylinder(d=rd, h=4.6);
    translate([0,0,-1]) intersection() { cylinder(d=rd, h=depth+1); translate([-fl/2,-5,0]) cube([fl,10,depth+2]); }
    translate([0,0,-0.01]) cylinder(d1=rd+1.2, d2=rd, h=0.6);
}
// horizontal bore along +x printable without support: 45 deg flanks + 4 mm bridge on top
module bore2d(d) hull() { circle(d=d); translate([-(d/2+0.16),0]) square([0.01, 2*(d/2*sqrt(2)-(d/2+0.16))], center=true); }   // 45 deg flanks, flat 0.16 over the top
module bore_x(d, x0, x1) translate([x0,0,AZ]) rotate([0,90,0]) linear_extrude(x1-x0) bore2d(d);

// ====================== JAR ADAPTER (printed, unchanged from feeder_parts.scad) ======================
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

// ====================== HARDWARE ENVELOPES (measured; used by every check) ======================
MC = [XF-9.5, 0, AZ-8];                              // motor can centre, auger frame (can hangs 8 mm below the shaft)
module m_can()    axis_frame() translate([XF-19, 0, MC[2]]) rotate([0,90,0]) cylinder(r=14, h=19);
module m_ears()   axis_frame() translate([XF-1, -21.75, MC[2]-3.5]) cube([1, 43.5, 7]);
module m_box_bot() axis_frame() translate([XF-17, -8, MC[2]-14-3]) cube([12, 16, 3.5]);     // blue wire box: on the BOTTOM (seen on the 2026-12-07 test fit)
module m_boxes()  m_box_bot();
// motor lead: leaves the box end straight down, bends on the floor and runs forward (+y side of the tube web) to the coil space
module m_lead()   intersection() { translate([-300, -300, FL+0.05]) cube(600); union() {          // (above the floor)
                    axis_frame() translate([XF-16, -6.5, MC[2]-60]) cube([10, 13, 60-17]);             // below the box
                    hull() { axis_frame() translate([XF-16, 5.5, MC[2]-60]) cube([1, 6.3, 60-17-0.5]);  // forward along the floor, +y of the web
                             axis_frame() translate([XF+7.5, 5.5, MC[2]-60]) cube([1, 6.3, 60-17-0.5]); } } }
EAR_Y = 35.5/2;                                      // ear hole spacing measured 35.5
M3_CLR = 3.6; M3_NUT = [5.9, 2.9]; M3_HEAD = [5.8, 3.2];   // +0.4 for this printer's tight holes; nut AF/thickness pocket; screw head envelope
MEB = [XF+0.1, XF+8.4];                              // ear screw blocks (x, auger frame): ear face bears on them
MNUT_X = XF + 3.0;                                   // captive nut pocket starts here (M3x8..10 screw from behind the ear)
module m_screws() for (s=[-1,1]) axis_frame() translate([0, s*EAR_Y, MC[2]]) rotate([0,90,0]) {
    translate([0,0,XF-1]) cylinder(d=3, h=10);                                     // M3x10 shank: through the ear into the nut
    translate([0,0,XF-1-M3_HEAD[1]]) cylinder(d=M3_HEAD[0], h=M3_HEAD[1]); }        // head behind the ear (beside the can)
module m_shaft()  axis_frame() { translate([XF, 0, AZ]) rotate([0,90,0]) cylinder(d=5, h=3);
                    translate([XF+3, 0, AZ]) rotate([0,90,0]) intersection() { cylinder(d=5, h=6.7); translate([-1.5,-3,0]) cube([3,6,6.7]); } }
module m_bossf()  axis_frame() translate([XF, 0, AZ]) rotate([0,90,0]) cylinder(d=9.5, h=1.6);   // possible bearing boss on the face
module motor28()  { m_can(); m_ears(); m_boxes(); m_shaft(); m_bossf(); }   // (lead and M3 screws are checked separately: fitted after the motor slides in)
// SG90, shaft pointing down at (OUT, SY)
module sv_frame() translate([OUT, SY, ZC]) mirror([SDIR > 0 ? 0 : 1, 0, 0]) children();   // local +x = along the body
module s_case()   sv_frame() translate([-SV_SHAFT, -SV_CASE[1]/2, 0]) cube(SV_CASE);
module s_ears()   difference() { sv_frame() translate([-SV_SHAFT + SV_CASE[0]/2 - SV_EAR[0]/2, -SV_CASE[1]/2, SV_EAR[1]]) cube([SV_EAR[0], SV_CASE[1], SV_EAR[2]]);
                    for (i=[0,1]) translate([sv_hole(i), SY, 0]) cylinder(d=2.0, h=40, $fn=24); }   // ear holes (d 2.0)
module s_boss()   translate([OUT, SY, ZC-4.4]) cylinder(d=11.8, h=4.4);
module s_spline() translate([OUT, SY, ZC-8.4]) cylinder(d=4.8, h=4.01);
module s_cable()  sv_frame() translate([-SV_SHAFT + SV_CASE[0] - 4, -3, SV_CASE[2]]) cube([6, 6, 4]);
module sg90()     { s_case(); s_ears(); s_boss(); s_spline(); s_cable(); }
function sv_hole(i) = sv_cx() + (i == 0 ? -1 : 1) * SV_HOLES/2;
// ULN2003 board (measured 35.3 x 31, 11.3 thick) on 4 corner posts; ESP32-C3 SuperMini (18 x 22, 23.5 with USB-C)
// ULN2003 stands UPRIGHT against the front wall (2026-12-07: the flat board blocked the motor's ear screw and left no wire room).
// PCB in the x-z plane, parts facing the centre (-y), solder side to the wall. Drops into two end slots. In front of it a clear
// zone for the dupont plugs (ESP wires) and the motor's white plug, whichever edge the headers end up on.
ULN_S = [35.3, 31]; ULN_PCB = 1.6; ULN_PARTS = 11.3 - ULN_PCB; ULN_PINS = 2.5;
UX0 = -13; UY = 34.2; UZ0 = FL + 1;                  // board x start, PCB back face (-y side) y, bottom edge z
module uln()      { translate([UX0, UY, UZ0]) cube([ULN_S[0], ULN_PCB, ULN_S[1]]);
                    translate([UX0+1.5, UY-ULN_PARTS, UZ0+1]) cube([ULN_S[0]-3, ULN_PARTS, ULN_S[1]-2]);       // parts (to 11.3 incl. the PCB)
                    translate([UX0+1.5, UY+ULN_PCB, UZ0+1]) cube([ULN_S[0]-3, ULN_PINS, ULN_S[1]-2]);         // solder pins on the back (none in the end 1.5 mm)
                    }
module uln_plugs() translate([UX0+4, UY-ULN_PARTS-11.5, UZ0]) cube([ULN_S[0]-8, 11.5, ULN_S[1]]);          // dupont + motor plug room (kept clear of print)
// ESP32-C3 SuperMini: USB-C mouth 0.8 mm inside the outer skin (was 4 mm in: plugs could not reach), PCB raised so the
// solder joints under the board have >= 3.5 mm of air. Pin rows at x = +-7.62.
ESP_S = [18, 22.52]; ESP_PCB = 1.0; ESP = [-9, -(PR - 0.8) + 1.5, 8.5];
module esp()      { translate(ESP) cube([ESP_S[0], ESP_S[1], ESP_PCB]);
                    translate([ESP[0]+2, ESP[1]+1, ESP[2]+ESP_PCB]) cube([ESP_S[0]-4, ESP_S[1]-2, 3.2]);
                    translate([-4.5, ESP[1]-1.5, ESP[2]+ESP_PCB]) cube([9, 7.5, 3.2]);                  // USB-C receptacle, mouth at y = ESP[1]-1.5
                    esp_joints(); }
module esp_joints() for (s=[-1,1]) translate([s*7.62-0.85, ESP[1]+1.5, ESP[2]-2.6]) cube([1.7, ESP_S[1]-3, ESP_PCB+2.6+2.6]);   // pads ~1.7 wide   // solder joints + wire ends, 2.6 below / above
module usb_plug() translate([0, ESP[1]-1.5, ESP[2]+ESP_PCB+1.6]) rotate([90,0,0]) {
                    translate([0,0,0.2]) linear_extrude(30) rslot(12, 7); }                                  // over-mould + cable (from 0.2 mm outside the mouth)
module tact()     { translate([-3, 37.5+2.5, ZB+3-3]) cube([6, 3.5, 6]); translate([0, 37.5+6, ZB+3]) rotate([-90,0,0]) cylinder(d=3.5, h=1.5); }   // body y 40..43.5, actuator to 45.0
module boards()   { uln(); uln_plugs(); esp(); tact(); }
module m4(p, z0, l) translate([p[0], p[1], z0]) cylinder(d=4, h=l);

// ====================== SHELL (cover) ======================
module pod3d() hull() { cylinder(r=PRI, h=AH-AW-6); cylinder(r=PRI-6, h=AH-AW); }
module nose2d() rbox2(28, NX1, NY[0], NY[1], 5);
// ---- smooth minimal cover: low rounded body + nose at servo height, a 45 deg shoulder hugging the funnel up to the jar collar ----
NB = 42;                                             // body roof (inside): above the button holder (40.8), motor wire box (38.8), servo + cable (40.3)
RB = 5; RN = 5; RC = 4; FIL = 3;                     // rounding radii: body top edge, nose top edge, collar top edge; shoulder fillet
RS = PRI - (SZ - 2 - (NB - 1));                      // shoulder radius at the body roof (45 deg flank up to the collar)
function nc() = [[28+5, NY[0]+5], [NX1-5, NY[0]+5], [28+5, NY[1]-5], [NX1-5, NY[1]-5]];   // nose corner centres (rbox2 radius 5)
module shape(g) union() {                            // g = 0: inside of the cover, g = AW: outside (walls stay AW thick, also on the 45 deg flank)
    hull() {                                         // body + nose, all top edges rounded
        cylinder(r=PRI+g, h=NB-RB); translate([0,0,NB-RB]) rotate_extrude($fn=96) translate([PRI-RB,0]) circle(r=RB+g, $fn=32);
        for (c=nc()) translate(c) { cylinder(r=5+g, h=NT-RN); translate([0,0,NT-RN]) sphere(r=RN+g, $fn=32); } }
    hull() {                                         // shoulder + collar
        translate([0,0,NB-1]) cylinder(r=RS+g*sqrt(2), h=1, $fn=96);
        translate([0,0,SZ-2]) cylinder(r=PRI+g, h=AH-AW-RC-(SZ-2), $fn=96);
        translate([0,0,AH-AW-RC]) rotate_extrude($fn=96) translate([PRI-RC,0]) circle(r=RC+g, $fn=32); }
    rotate_extrude($fn=96) shoulder_fillet2d(g);     // concave fillet where the shoulder leaves the body roof
}
module shoulder_fillet2d(g) let(f = max(FIL - g, 0.5), t = f/tan(22.5), c = [RS + g*sqrt(2) + g + 1, NB + g],
        o = c + f/sin(22.5)*[cos(22.5), sin(22.5)])
    difference() { polygon([c, c + [t, 0], o, c + t*[cos(45), sin(45)]]); translate(o) circle(r=f, $fn=48); }
module inner() shape(0);
module fp_inner() hull() { circle(r=PRI); nose2d(); }
module outer() intersection() { shape(AW); translate([-300,-300,0]) cube([600,600,AH]); }
module plate_local(grow=0.4, z0=-1, z1=PLATE_T+SC) from_world_xy() translate([PLATE_W[0][0]-grow, PLATE_W[1][0]-grow, z0])
    cube([PLATE_W[0][1]-PLATE_W[0][0]+2*grow, PLATE_W[1][1]-PLATE_W[1][0]+2*grow, z1-z0]);
module ring_solid() intersection() { outer(); difference() {
    translate([0,0,SZ-12.5]) cylinder(r=PRI+7, h=AH-SZ+12.5);
    translate([0,0,SZ-12.5-0.01]) cylinder(r1=PRI+7, r2=40.5, h=12.51); } }   // 45 deg underside out to r 53 (no flat ledge where the pod meets the nose)
module shell_bosses() intersection() { inner(); for (b=BOSS) hull() for (k=[1, 1.25]) translate([b[0]*k, b[1]*k, SHELL_BOSS_Z]) cylinder(d=11, h=15); }   // web ties each boss to the wall
// feed button: flexure tab in the front wall (hinge at the bottom), nub presses the tact switch held in the holder
module btn_holder() {
    difference() {
        union() {
            for (s=[-1,1]) hull() { translate([s > 0 ? 6.6 : -7.8, 38.8, ZB-4]) cube([1.2, 8.5, 12.8]);          // side plates, 45 deg underside
                                    translate([s > 0 ? 6.6 : -7.8, 47.2, ZB-4-8.4]) cube([1.2, 0.1, 0.1]); }
            translate([-7.8, 38.8, ZB-4]) cube([15.6, 1.2, 12.8]);                                       // back plate (bridges between the side plates)
            for (s=[-1,1]) translate([s > 0 ? 3.15 : -6.6, 40, ZB-4]) cube([3.45, 3.5, 12.8]);       // ribs that locate the tact body
            translate([-6.6, 43.5, ZB-4]) cube([13.2, 1.2, 12.8]);                                       // front stop (actuator hole)
            translate([-6.6, 38.8, ZB+3+3.15+0.05]) cube([13.2, 5.9, 1.2]);                              // pocket roof
            intersection() { inner(); hull() { translate([-7.8, 38.8, ZB-4]) cube([15.6, 6.4, 0.01]);       // 45 deg underside down to the wall
                                               translate([-7.8, 45.19, ZB-4-6.4]) cube([15.6, 6, 0.01]); } }
        }
        translate([0, 42, ZB+3]) rotate([-90,0,0]) cylinder(d=4.6, h=4);                                // actuator / nub hole
        translate([-2.3, 43.3, ZB-16]) cube([4.6, 1.6, 19]);                                              // actuator slides up this slot
        translate([-3.15, 39.8, ZB-16]) cube([6.3, 3.7, 3+3.15+16+0.05]);                                // tact pocket, open at the BOTTOM (body 3.5 deep)
        for (s=[-1,1]) translate([s > 0 ? 2.5 : -4.1, 38.7, ZB-16]) cube([1.6, 1.2, 3+3.15+16+0.05]);   // its 4 legs pass the back plate
        translate([-6.6, 44.7, ZB-14]) cube([13.2, 5, 30]);                                              // keep clear of the tab
    }
}
module btn_crush() for (s=[-1,1]) translate([s*3.15, 41.65, ZB-1]) cylinder(d=0.5, h=7.2, $fn=12);   // 0.1 mm crush ribs hold the switch in its pocket
module btn_tab_cut() translate([0, PRI-1, 0]) rotate([-90,0,0]) linear_extrude(5) difference() {
    translate([0,-ZB]) offset(0.4) rbox2(-6, 6, -7, 7, 2.5);  translate([0,-ZB]) offset(-0.4) rbox2(-6, 6, -7, 7.5, 2.5);  translate([-6.4, -ZB+6.7]) square([12.8, 1]); }
module btn_tab_thin() intersection() { translate([-5.7, 0, ZB-6.7]) cube([11.4, PRI+0.8, 13.4]); difference() { cylinder(r=PRI+0.8, h=100); cylinder(r=PRI-0.6, h=100); } }   // from 45.4: the rounded top edge pulls the inner wall in to ~45.6 there (was a loose sliver); holder front stop is at 44.7
module btn_nub() translate([0, 0, ZB+3]) rotate([-90,0,0]) translate([0,0,45.3]) cylinder(d=4, h=PRI+0.8-45.3+0.01);
// ESP32 at the back wall: the cover drops over the board. Its wall is relieved (open at the bottom) round the PCB's rear corners
// (ceiling 0.3 over the PCB holds the board down) and round the USB-C receptacle; the base fills the wall under the plug slot.
USB_Z = ESP[2] + ESP_PCB + 1.6;                      // receptacle / plug centre height
module esp_wall_cut() { translate([-9.3, ESP[1]-0.2, -1]) cube([18.6, 20, ESP[2]+ESP_PCB+0.3+1]);   // PCB corners (0.2 past the edge)
                        translate([-4.8, -PR-2, -1]) cube([9.6, PR+2+ESP[1], USB_Z+1]); }          // receptacle passes down the wall (0.3 round it)
module usb_slot() translate([0, -PR-2, USB_Z]) rotate([-90,0,0]) linear_extrude(8) rslot(12.6, 7.6);   // USB-C (plug over-mould passes the wall)
module usb_tab() intersection() { cylinder(r=PR, h=USB_Z-3.8-0.3, $fn=192); translate([-4.5, -PR-1, 0]) cube([9, 4, 10]); }   // base: closes the wall under the plug slot
module motor_stop() axis_frame() hull() { translate([-PRI-3, -6, MC[2]-6]) cube([PRI+3+XF-19.5, 12, 18]);   // reaches into the wall (fused)   // keeps the motor from backing out
    translate([-PRI-3, -6, MC[2]-6-(PRI+3+XF-19.5)*tan(45+SLOPE)]) cube([0.5, 12, 1]); }                       // underside >= 45 deg after the tilt
module shell() union() { difference() {
    union() {
        difference() { outer(); inner(); }
        ring_solid(); shell_bosses(); btn_holder(); intersection() { outer(); motor_stop(); }
        btn_nub();
    }
    translate([0,0,SZ]) cylinder(r=40.5, h=20);                                                          // jar-adapter socket
    bayonet_cut(40.5, 41.9, AH+1, SZ+1.6, SZ+4.65, n=3, w=9);   // ceiling 45 deg from SZ+3.2 (r 41.9) to SZ+4.65 (r 40.45)
    for (b=BOSS) { translate([b[0], b[1], SHELL_BOSS_Z-1]) cylinder(d=M4_CLR, h=17);
                   translate([b[0], b[1], SHELL_BOSS_Z+3.5]) rotate([0,0,atan2(-b[1],-b[0])]) translate([-4.4,-M4_NUT_AF/2,0]) cube([24.4, M4_NUT_AF, 4.0]); }   // side-loaded M4 nut: runs past the screw so the nut CENTRES on it; 7.4 wide = the proven hex-pocket fit (nut stays put)
    usb_slot();
    esp_wall_cut();
    btn_tab_cut(); difference() { btn_tab_thin(); btn_nub(); }
    plate_local();                                                                                       // shell sits on the mount plate at the back
    translate([0,0,-10]) cylinder(r=300, h=10);
    }
    btn_crush();
}

// ====================== BASE ======================
module fp_base() offset(delta=-SC) fp_inner();
module funnel_in() hull() { translate([0,0,FB]) linear_extrude(0.01) rslot(WIN[0], WIN[1]); translate([0,0,SZ]) cylinder(d=FUN_D, h=0.01); }
module funnel_out() { hull() { translate([0,0,FB]) linear_extrude(0.01) offset(FUN_H) rslot(WIN[0], WIN[1]);
                               translate([0,0,FTOP-0.01]) cylinder(d=FUN_D+2*FUN_H, h=0.01); }
                      translate([0,0,AZ0-2]) linear_extrude(FB-AZ0+2.01) offset(FUN_H) rslot(WIN[0], WIN[1]); }
module above_floor() intersection() { children(); translate([-300, -300, 0]) cube(600); }
module tube() axis_frame() translate([TUBE_X0, 0, AZ]) rotate([0,90,0]) cylinder(d=TUBE_D, h=TUBE_X1-TUBE_X0);
module tube_web() above_floor() axis_frame() translate([TUBE_X0, -5, AZ-60]) cube([TUBE_X1-TUBE_X0, 10, 60]);   // web down to the floor
module food_path() { axis_frame() bore_x(BORE, CB_X, BORE_X1);                                             // sloped bore (the auger flange seals its motor end)
                     funnel_in(); translate([0,0,SZ-0.01]) cylinder(d=FUN_D, h=1);
                     translate([OUT, 0, CH_TOP-0.01]) cylinder(d=10, h=AZ-CH_TOP+0.01); }                     // drop to the gate (up to the axis: no pocket above the bore)
// motor seat: open trough under the can, the motor slides +x onto the auger until its ears bear on two solid screw blocks.
// M3 screw from behind each ear (head beside the can) into a captive nut dropped into the block from the top.
// Under the wire box the trough is open to the floor and a channel runs forward (+y of the tube web) for the lead.
module motor_seat() difference() {
    intersection() { linear_extrude(60) fp_base(); above_floor() axis_frame() union() {                    // built in the auger frame, pedestals clipped at the floor
        intersection() { translate([XF-19.5, -15.75, MC[2]-60]) cube([16, 31.5, 56]);
                         translate([XF-19.5, 0, MC[2]]) rotate([0,90,0]) cylinder(r=15.75, h=16); }
        translate([XF-19.5, -15.75, MC[2]-60]) cube([16, 31.5, 47]);
        for (s=[-1,1]) mirror([0, s > 0 ? 0 : 1, 0]) {
            translate([MEB[0], 12.3, MC[2]-60]) cube([MEB[1]-MEB[0], 23.2-12.3, 60+4.6]);                      // ear screw block (floor to 4.6 over the hole)
            translate([XF-3.6, 14.4, MC[2]-60]) cube([3.7+0.01, 23.2-14.4, 60-3.9]); } } }                  // tie to the cradle, under the ear path
    axis_frame() {
        translate([XF-60, 0, MC[2]]) rotate([0,90,0]) cylinder(r=14.15, h=60.1-0.01);                       // can (and its slide path)
        translate([XF-20, 0, AZ]) rotate([0,90,0]) cylinder(d=AFL_D+0.6, h=20);                              // auger seal flange passes through the cradle
        translate([XF-17.2-14, -9, MC[2]-61]) cube([XF+0.5-(XF-17.2-14), 18, 61-14+sqrt(14.15^2-9^2)+0.1]);    // wire box + its slide travel, open to the floor and out the cradle front (no bar)
        translate([XF-17.2, -8.4, MC[2]-61]) cube([12.4+12.4, 8.4+12.0, 61-17.3]);                         // lead channel forward, beside the web (to y 12)
        translate([XF-60, -22.1, MC[2]-3.9]) cube([60, 44.2, 7.8]);                                          // ears' slide path
        for (s=[-1,1]) translate([0, s*EAR_Y, MC[2]]) {
            translate([XF-10, 0, 0]) rotate([0,90,0]) linear_extrude(MEB[1]-XF+11) rotate([0,0,0]) bore2d(M3_CLR);     // screw hole (45 deg top: no bridge)
            translate([MNUT_X, -M3_NUT[0]/2, -M3_NUT[0]/2/cos(30)]) cube([M3_NUT[1], M3_NUT[0], 30]);         // nut pocket, open at the top
            translate([XF-1-M3_HEAD[1]-0.4, 0, 0]) rotate([0,90,0]) cylinder(d=M3_HEAD[0]+0.6, h=M3_HEAD[1]+0.4); }   // head room
    }
}
// ULN2003 holder. The funnel flare is over it, so it cannot drop in from above. With the cover off the front is open:
// stand the bottom edge on the ledge against the front sill with the top leaning OUT (over the front edge), then swing the
// top in until the board meets the two front stops; its end edges click past two 0.5 mm bumps (z 8-14.5) behind them (the posts flex).
ULN_SNAP = 0.5;
module uln_holder() {
    translate([UX0+1.5, UY-0.3, FL-0.01]) cube([ULN_S[0]-3, ULN_PCB+0.6, UZ0-FL+0.01]);                       // ledge
    translate([UX0+1.5, UY-1.4, FL-0.01]) cube([ULN_S[0]-3, 1.3, UZ0+1-FL]);                                   // front sill (under the parts)
    translate([UX0+1.5, UY+ULN_PCB+0.2, FL-0.01]) cube([ULN_S[0]-3, 1.2, UZ0+0.25-FL]);                        // low back lip (lets the board lean back)
    for (e=[0,1]) let(xe = e ? UX0+ULN_S[0] : UX0, xi = e ? xe-1.2 : xe, f = e ? xe+0.1 : xe-0.1, k = e ? -1 : 1,
                      z0 = UZ0+5, z1 = UZ0+11.8) {                                                           // posts stay under the straight servo's slide-in path (boss at z 15.4)
        translate([e ? xe+0.1 : xe-2.5, UY-2.4, 0]) cube([2.4, ULN_PCB+6, z1]);                              // side post (0.3 past the board end)
        hull() { translate([min(xi, f), UY-2.4, z0]) cube([abs(f-xi)+1.2, 2.3, z1-z0]);                       // front stop over the end strip
                 translate([min(xi, f), UY-2.4, z0-2.2]) cube([abs(f-xi)+1.2, 0.01, 0.01]); }                 // (45 deg underside)
        hull() { translate([min(f, f-k*0.01), UY+ULN_PCB+0.05, z0]) cube([0.01, 1.25, z1-z0]);                  // snap bump behind the top corner
                 translate([min(f, f+k*(ULN_SNAP+0.1)), UY+ULN_PCB+0.05, z0+0.8]) cube([ULN_SNAP+0.1, 0.4, z1-z0-1.6]); }   // ramp faces out (+y)
    }
}
// wire window under the auger tube: ESP wires pass from the ULN / servo / button side (+y) to the ESP (-y). 45 deg roof, no bridge.
WWX = [0, 16]; WWZ = 10;
module wire_window() translate([0, 10, 0]) rotate([90,0,0]) linear_extrude(20)
    polygon([[WWX[0], FL], [WWX[1], FL], [WWX[1], WWZ], [(WWX[0]+WWX[1])/2, WWZ+(WWX[1]-WWX[0])/2], [WWX[0], WWZ]]);
// ESP32 holder (fit-tested coupon #3): the board slides in flat from the USB end, its long edges riding in two grooves
// (0.5 mm ledge under, 0.5 mm lip over, 1.4 mm slot, 0.15 mm side gap). Two corner stops at the far end; the far end is
// otherwise open so wires from under the board run straight out the back.
ESP_SLOT = 1.4; ESP_O = 0.5; ESP_G = 0.15; ESP_RW = 1.6; ESP_LIP = 1.2;
module esp_seat() {
    t = ESP[2] + ESP_SLOT + ESP_LIP; L = ESP_S[1] + 0.3; xr = ESP_S[0]/2 + ESP_G;
    difference() { intersection() { linear_extrude(20) fp_base(); union() {
            translate([-3, ESP[1]+1.4, 0]) cube([6, ESP_S[1]-1.4, ESP[2]]);                                     // centre rib
            for (s=[-1,1]) mirror([s<0?1:0,0,0]) {
                translate([ESP_S[0]/2-ESP_O, ESP[1]-3, 0]) cube([ESP_O+ESP_G+ESP_RW, L+3, ESP[2]]);                // ledge under the edge
                translate([xr, ESP[1]-3, 0]) cube([ESP_RW, L+3, t]);                                                // rail wall
                difference() {
                    translate([ESP_S[0]/2-ESP_O, ESP[1]-3, ESP[2]+ESP_SLOT]) cube([ESP_O+ESP_G+0.01, L+3, ESP_LIP]);   // lip over the edge
                    translate([ESP_S[0]/2-ESP_O-0.01, ESP[1]-3.01, ESP[2]+ESP_SLOT-0.01]) hull() {                   // lead-in at the open end
                        cube([0.01, 1.2, ESP_LIP+0.02]); cube([ESP_O+0.01, 0.01, ESP_LIP+0.02]); } }
                translate([ESP_S[0]/2-1.5, ESP[1]+L, 0]) cube([1.5+ESP_G+ESP_RW, 2, t]);                          // corner stop
            } } }
        plate_local(); }
}
module s_case_clear() sv_frame() translate([-SV_SHAFT-0.2, -SV_CASE[1]/2-0.2, -0.2]) cube([SV_CASE[0]+0.4, SV_CASE[1]+0.4, 40]);
function sv_peg(i) = SDIR > 0 && i == 0;   // straight: this ear sits under the funnel flare (no screwdriver room) -> printed peg, no screw
module servo_posts() for (i=[0,1]) difference() {
    union() { translate([sv_hole(i), SY, 0]) cylinder(d=6.5, h=ZC+SV_EAR[1]);
              if (sv_peg(i)) translate([sv_hole(i), SY, ZC+SV_EAR[1]-0.01]) cylinder(d=1.6, h=2.2, $fn=24); }   // locates the ear hole
    s_case_clear(); translate([OUT, SY, ZC-4.4-0.3]) cylinder(d=12.4, h=20);
    if (!sv_peg(i)) translate([sv_hole(i), SY, ZC+SV_EAR[1]-7]) cylinder(d=1.7, h=8);                     // SG90 kit screw pilot (0.8 wall to the case)
}
module base_bosses() intersection() { linear_extrude(20) fp_base(); for (b=BOSS) translate([b[0], b[1], 0]) cylinder(d=10, h=SHELL_BOSS_Z); }
module mount_bosses() for (m=MS) translate([m[0], m[1], 0]) cylinder(d=11, h=10.5);
module hub_collar() translate([OUT, SY, 0]) cylinder(d=COLLAR_D, h=ZC-4.4-0.3);
module hub_groove() translate([OUT, SY, CH_TOP-0.01]) difference() { cylinder(d=GROOVE[1], h=GZ0+GT+RING_H+0.3-CH_TOP+0.01); translate([0,0,-1]) cylinder(d=GROOVE[0], h=5); }
module gate_plan2d(g=0) offset(g) hull() { circle(d=GATE_HUB); translate([0,-GATE_L+GATE_W/2]) circle(d=GATE_W); }
module gate_sweep2d(g=0.4) for (a=[0:10:GATE_OPEN-10]) hull() { gate_at(a) gate_plan2d(g); gate_at(a+10) gate_plan2d(g); }
module chamber() translate([0,0,PT-0.01]) linear_extrude(CH_TOP-PT+0.01) gate_sweep2d(0.4);       // enclosed gate chamber
module hook2d() translate([PX1-1.0, -4]) square([1.0, 8]);
module spout_pad2d() if (SPOUT_DIP > 0) translate([OUT, 0]) circle(r=SP_R);
module hook_pad2d() hull() { translate([OUT,0]) circle(d=10); translate([PX1-2.5, -5.2]) square([2.5, 10.4]); }   // solid plate under the whole hook
module plate2d() { offset(r=1.2) gate_sweep2d(0.4); spout_pad2d(); hull() { translate(PS) circle(d=10); translate(PSJ) circle(d=8); } hook_pad2d(); }
module plate_pocket() { for (dx=[0, -SLIDE]) translate([dx,0,-1]) linear_extrude(PT+1.1) offset(0.2) plate2d();   // plate + its slide travel
    hull() for (dx=[0, -SLIDE]) translate([PS[0]+dx, PS[1], -1]) cylinder(d=10.4, h=TAB_H+1.1);                    // screw tab
    translate([PX1-1.0-SLIDE-0.2, -4.3, -1]) cube([2.0+0.4, 8.6, PT+1.1]);                                       // hook + lip pass up through the floor here ...
    hook_channels(); }
module hook_channels() {   // the hook's space above the plate (shared by the base and check_chamber_sealed)
    translate([PX1-1.0-SLIDE-0.2, -4.3, PT-0.01]) cube([1.0+SLIDE+0.4, 8.6, 3.2]);                               // hook goes up here ...
    translate([PX1-SLIDE-0.2, -4.3, PT+1.8]) cube([SLIDE+1.4, 8.6, 1.4]);                                       // ... and slides over the ledge
    translate([0, 4.3, 0]) rotate([90,0,0]) linear_extrude(8.6) polygon([[PX1+0.19, PT+0.99], [PX1+1.01, PT+1.81], [PX1+0.19, PT+1.81]]); }   // ledge corner: 45 deg, 0.2 under the lip
module gate_at(a) translate([OUT, SY, 0]) rotate([0,0,SDIR*a]) children();   // 0 = closed (over the drop), GATE_OPEN = open
module base() difference() {
    union() {
        linear_extrude(FL) fp_base();
        difference() { linear_extrude(6) difference() { fp_base(); offset(delta=-1.2) fp_base(); }       // perimeter lip
            translate([-11, -60, PLATE_T+SC+1.6]) cube([22, 20, 10]);                                       // notch: ESP slides in / USB-C
            translate([-60, -8.6, FL]) cube([20, 17.2, 10]);                                                // notch: motor wire box
            }
        tube(); tube_web(); funnel_out(); motor_seat(); intersection() { linear_extrude(40) fp_base(); uln_holder(); } esp_seat(); usb_tab(); servo_posts();   // rails clipped to the base outline
        base_bosses(); mount_bosses(); hub_collar();
        translate([OUT, 0, 0]) cylinder(d=16, h=AZ);                                                       // drop block
        intersection() { linear_extrude(CH_TOP+1.6) fp_base(); linear_extrude(CH_TOP+1.6) offset(2.0) plate2d(); }   // body round the chamber + plate pocket
        intersection() { linear_extrude(30) fp_base(); translate([PS[0], PS[1], 0]) cylinder(d=12, h=TAB_H+12.2); }       // floor-plate screw boss
        intersection() { linear_extrude(30) fp_base(); hull() for (dx=[0,-SLIDE]) translate([PS[0]+dx, PS[1], 0]) cylinder(d=10.4+3.2, h=TAB_H+1.6); }   // 1.6 wall round the tab pocket
        intersection() { linear_extrude(30) fp_base(); translate([PX1-4.0, -5.9, 0]) cube([6.8, 11.8, PT+3.2+1.6]); }   // 1.6 roof/walls round the hook pocket
        intersection() { linear_extrude(PLATE_T+SC+1.6) fp_base(); plate_local(2.0, 0, PLATE_T+SC+1.6); }      // floor over the mount pocket
    }
    food_path();
    axis_frame() bore_x(CB_D, TUBE_X0-1, CB_X);                                                            // seal counterbore (the auger flange runs in it)
    for (b=BOSS) { translate([b[0], b[1], PART == "base" ? M4_HEAD_H+0.25 : -1]) cylinder(d=M4_CLR, h=SHELL_BOSS_Z+2);   // print file: 0.25 mm sacrificial membrane over the counterbore (screw pierces it)
                   translate([b[0], b[1], -1]) cylinder(d=M4_HEAD_D, h=M4_HEAD_H+1); }                     // counterbored from underneath
    for (m=MS) { translate([m[0], m[1], -1]) cylinder(d=M4_CLR, h=20);
                 translate([m[0], m[1], 6.6]) rotate([0,0,30]) cylinder(d=M4_NUT_AF/cos(30), h=10, $fn=6); }   // nut dropped in from the top
    translate([OUT, SY, CH_TOP-0.01]) cylinder(d=HUB_HOLE, h=20);                                         // gate hub hole (0.3 mm round the hub)
    hub_groove();                                                                                          // labyrinth groove for the gate's ring
    chamber(); plate_pocket();
    translate([PS[0], PS[1], TAB_H-0.01]) cylinder(d=M4_CLR, h=12.2+0.02);                                // plate screw (through the boss only)
    translate([PS[0], PS[1], TAB_H+8.4]) rotate([0,0,30]) cylinder(d=M4_NUT_AF/cos(30), h=3.8+0.5, $fn=6);  // its nut, dropped in from the top (pocket stops at the boss top: straight has the funnel above)
    plate_local();                                                                                         // mount-plate pocket
    wire_window();
    translate([0,0,-10]) cylinder(r=300, h=10);
}

// ====================== AUGER, GATE, KNOB ======================
AUG1 = OUT + 3;
module auger() translate([AUG0, 0, AZ]) rotate([0,90,0]) difference() {      // print standing on the seal flange
    union() { cylinder(d=AFL_D, h=AFL_T);                                      // seal flange: covers the whole bore section, runs 0.15 off the step
              cylinder(d=7.5, h=10);                                           // hub (1.5 mm solid past the shaft socket)
              linear_extrude(height=AUG1-AUG0, twist=-360*(AUG1-AUG0)/8, slices=round((AUG1-AUG0)*6))
                  union() { circle(d=4); intersection() { circle(d=9.8); polygon([[0,0],[6,-3],[6,6],[-3,6]]); } } }
    shaft_socket(DSHAFT[0], DSHAFT[1], depth=8.5);   // shaft reaches 7.7; 1.5 mm solid end cap
}
module gate() difference() {                                                   // assembled pose: closed, hub on the spline
    union() { translate([0,0,GZ0]) linear_extrude(GT) gate_plan2d();
              translate([0,0,GZ0]) cylinder(d=HUB_D, h=ZC-4.4-0.3-GZ0);
              translate([0,0,GZ0+GT-0.01]) difference() { cylinder(d=RING[1], h=RING_H+0.01); translate([0,0,-1]) cylinder(d=RING[0], h=3); } }   // labyrinth ring
    translate([0,0,GZ0+0.7]) cylinder(d=SPLINE_D, h=20, $fn=64);               // closed underneath (0.7 floor); spline tip 0.3 clear of it
    translate([0,0,ZC-4.4-0.3-0.5]) cylinder(d1=SPLINE_D, d2=SPLINE_D+1, h=0.51, $fn=64);
}
// floor plate: closes the gate chamber from below, hooks over a ledge at the drop end, one hidden M4 at the other end
module floor_plate() difference() {
    union() { linear_extrude(PT) plate2d();
              translate([PS[0], PS[1], 0]) cylinder(d=10, h=TAB_H);
              translate([PX1-1.0, -4, PT]) cube([1.0, 8, 3.0]);                  // hook upright
              hull() { translate([PX1-0.01, -4, PT+1.0]) cube([0.01, 8, 2.0]); translate([PX1, -4, PT+2.0]) cube([1.0, 8, 1.0]); } }   // hook lip, 45 deg underside
    if (SPOUT_DIP > 0) translate([OUT, 0, 0]) {
        translate([0,0,-1]) cylinder(d=SP_COL+0.4, h=PT+2);                                                // collar hole
        for (a=[0,180]) rotate(a) {
            translate([0, -(SP_LUG[0]+0.6)/2, -1]) cube([SP_REC[0], SP_LUG[0]+0.6, PT+2]);                 // lug entry notch (insert position)
            translate([0,0,PT-SP_REC[1]]) rotate(-asin((SP_LUG[0]/2+0.3)/SP_REC[0])) rotate_extrude(angle=SP_LOCK + 2*asin((SP_LUG[0]/2+0.3)/SP_REC[0]), $fn=96)
                translate([SP_COL/2, 0]) square([SP_REC[0]-SP_COL/2, SP_REC[1]+0.01]); } }               // lug path to the lock; its end is the hard stop
    else { translate([OUT, 0, -1]) cylinder(d=10, h=PT+2); translate([OUT, 0, -0.01]) cylinder(d1=12, d2=10, h=1); }   // flush outlet with drip chamfer
    translate([PS[0], PS[1], PART == "floor_plate" ? M4_HEAD_H+0.25 : -1]) cylinder(d=M4_CLR, h=TAB_H+2);
    translate([PS[0], PS[1], -1]) cylinder(d=M4_HEAD_D, h=M4_HEAD_H+1);
}
// spout funnel: tapered from the pod to 4 mm above the lid hole; collar up through the plate, two lugs twist over the plate (locked = SP_LOCK)
module spout_raw() difference() {     // lugs at 0/180 = insert position
    union() { translate([0,0,-SPOUT_DIP+1]) cylinder(d1=SP_TIP, d2=SP_TOP, h=SPOUT_DIP-1);            // funnel body
              translate([0,0,-SPOUT_DIP]) cylinder(d1=SP_TIP-2, d2=SP_TIP, h=1.01);                   // 45 deg drip chamfer at the tip
              cylinder(d=SP_COL, h=PT);                                                                // collar through the plate
              for (a=[0,180]) rotate(a) translate([0, -SP_LUG[0]/2, PT-SP_REC[1]+0.05]) cube([SP_LUG[0+1], SP_LUG[0], SP_LUG[2]]); }   // lugs (sit in the recess)
    translate([0,0,-SPOUT_DIP-1]) cylinder(d=SP_IN[1], h=1.01);
    translate([0,0,-SPOUT_DIP]) cylinder(d1=SP_IN[1], d2=SP_IN[0], h=SPOUT_DIP+0.01);                 // bore widens toward the tip
    cylinder(d=SP_IN[0], h=PT+1);
    translate([0,0,PT-0.6]) cylinder(d1=SP_IN[0], d2=SP_IN[0]+1.2, h=0.61); }                         // lead-in from the chamber
module spout(a=SP_LOCK) if (SPOUT_DIP > 0) translate([OUT, 0, 0]) rotate(a) spout_raw();
module thumbscrew() difference() { cylinder(d=20, h=8, $fn=12); translate([0,0,-1]) cylinder(d=M4_CLR, h=10, $fn=32);
    translate([0,0,8-4.5]) rotate([0,0,30]) cylinder(d=7.4/cos(30), h=5, $fn=6); }
module glass_pad() difference() { cylinder(d=10, h=5); translate([0,0,1.2]) cylinder(d=4.3, h=5); }   // pushes on the glass instead of the screw tip

// ====================== MOUNTS (world frame) ======================
module mount_rim() difference() {
    union() {
        translate([PLATE_W[0][0], PLATE_W[1][0], 0]) cube([PLATE_W[0][1]-PLATE_W[0][0], PLATE_W[1][1]-PLATE_W[1][0], LIFT+PLATE_T]);   // riser + plate: over the rim and the lid's notch only
        translate([0, PLATE_W[1][0], -11]) cube([10.5, PLATE_W[1][1]-PLATE_W[1][0], 11.01]);                  // inner fin (hugs the rim's inner face), full-length screw block
        translate([PLATE_W[0][0], PLATE_W[1][0], -40]) cube([9, PLATE_W[1][1]-PLATE_W[1][0], 40.01]);       // outside leg
    }
    translate([-RIM_W, PLATE_W[1][0]-10, -60]) cube([RIM_W, 80, 60]);
    for (y=[18.5, 43.5]) { translate([-28.8, y, -10]) rotate([0,90,0]) cylinder(d=M4_CLR, h=11, $fn=32);
        translate([-RIM_W-M4_NUT_T, y, -10]) rotate([0,90,0]) rotate([0,0,30]) cylinder(d=M4_NUT_AF/cos(30), h=M4_NUT_T+0.01, $fn=6); }
    mount_screw_holes();
}
module td_z(d, h, cap=99) linear_extrude(h) intersection() { hull() { circle(d=d); translate([0, d/2*sqrt(2)-0.01]) square(0.02, center=true); }
    translate([-d, -d]) square([2*d, d+cap]); }   // hole along z, 45 deg point to +y (up when printed on end), tip optionally flattened at +cap
module mount_screw_holes() for (p=MSW) translate([p[0], p[1], -12]) { td_z(M4_CLR, LIFT+PLATE_T+13); td_z(M4_HEAD_D, 12+LIFT-5, cap=PLATE_W[1][1]-1.4-p[1]); }   // M4x16 from under the fin: head seats 5 mm under the riser top; >= 1.4 wall to the riser's +y face
GLEG = -20.5 - 9;   // glass clamp leg (inner face at -20.5: 15 mm glass + 5 mm pad + 0.5)
GLASS_SCREW = 25; GPAD = [1.2, 3.8];   // M4x25; pad face / socket depth
assert(GLEG + GLASS_SCREW >= -4 - GPAD[0], "glass clamp: M4 too short for 4 mm glass");
assert(-15 - GPAD[0] - GPAD[1] >= GLEG + 9, "glass clamp: no room for the pad on 15 mm glass");
module mount_glass() difference() {
    union() {
        translate([GLEG, PLATE_W[1][0], 0]) cube([PLATE_W[0][1]-GLEG, PLATE_W[1][1]-PLATE_W[1][0], LIFT+PLATE_T]);          // riser + plate
        translate([0, PLATE_W[1][0], -11]) cube([10.5, PLATE_W[1][1]-PLATE_W[1][0], 11.01]);                  // fin + full-length screw block
        translate([GLEG, PLATE_W[1][0], -40]) cube([9, PLATE_W[1][1]-PLATE_W[1][0], 40.01]);
    }
    for (y=[18.5, 43.5]) { translate([GLEG-1, y, -14]) rotate([0,90,0]) cylinder(d=M4_CLR, h=11, $fn=32);
        translate([GLEG+9-M4_NUT_T, y, -14]) rotate([0,90,0]) rotate([0,0,30]) cylinder(d=M4_NUT_AF/cos(30), h=M4_NUT_T+0.01, $fn=6); }
    mount_screw_holes();
}
module mount() if (MOUNT == "rim") mount_rim(); else mount_glass();

// ====================== TANK CONTEXT (world) ======================
module rim_ctx() translate([-RIM_W, -80, -20]) cube([RIM_W, 200, 20]);
module lid_ctx() difference() { translate([0, -80, -4]) cube([140, 200, 4]); translate([HOLE[0], HOLE[1], -5]) cylinder(d=HOLE_D, h=6); translate([-1, 0, -5]) cube([30, 61, 6]); }
module glass_ctx() translate([-GLASS_T, -80, -150]) cube([GLASS_T, 200, 150]);
module tank_ctx() if (MOUNT == "rim") { rim_ctx(); lid_ctx(); } else glass_ctx();
// what the falling food must miss. offset = the 75g lid (food goes through its hole). straight = open water under the outlet
// (open-top tank, or a hole cut in the lid there): the 75g lid is NOT a straight-drop target.
module drop_obstacles() { mount(); if (MOUNT == "rim") { rim_ctx(); if (V == "offset") lid_ctx(); } else glass_ctx(); }   // the mount riser is in the way too

// ====================== ASSEMBLED POSITIONS ======================
module jar_adapter_at(a=0) translate([0,0,SZ]) rotate([0,0,a]) import("../parts/stl/jar_adapter.stl");   // the adapter you already printed
module gate_placed(a=0) gate_at(a) gate();
module auger_placed() axis_frame() auger();
module hw_all() { motor28(); m_lead(); m_screws(); sg90(); boards(); }
module screws_all() { for (b=BOSS) m4(b, M4_HEAD_H, 16); for (m=MS) m4(m, -5, 16); m4(PS, M4_HEAD_H, 16); }
assert(CB_X - (AUG0+AFL_T) + (AUG0 - (XF+1.6)) < 0.5, "auger seal: worst-case gap reaches pellet size");
assert(sqrt(pow(BORE/2,2) - pow(FB - (AZ0 - WIN[0]/2*tan(SLOPE)), 2)) >= WIN[1]/2, "funnel slot wider than the bore at its low end: would leave a ledge");
assert(FANG >= 45, "funnel underside must stay printable (>= 45 deg)");

// ====================== PRINT ORIENTATIONS ======================
if (PART == "shell")       shell();
if (PART == "base")        base();
if (PART == "auger")       rotate([0,-90,0]) translate([-AUG0, 0, -AZ]) auger();
if (PART == "gate")        translate([0,0,-GZ0]) gate();
if (PART == "floor_plate") floor_plate();
if (PART == "spout")       translate([0, 0, SPOUT_DIP]) spout_raw();   // standing on its tip (drip chamfer on the bed)
if (PART == "jar_adapter") jar_adapter();
if (PART == "mount")       rotate([90,0,0]) translate([0, -PLATE_W[1][0], 0]) mount();   // on its end: the clamp U-profile lies in every layer (strongest, no overhangs)
if (PART == "thumbscrew")  thumbscrew();
if (PART == "glass_pad")   glass_pad();

// assembled-position exports (local frame; mount + tank converted to local)
if (PART == "A_shell") shell();
if (PART == "A_base") base();
if (PART == "A_auger") auger_placed();
if (PART == "A_gate") gate_placed();
if (PART == "A_plate") floor_plate();
if (PART == "A_spout") spout();
if (PART == "A_jar_adapter") jar_adapter_at();
if (PART == "A_mount") from_world() mount();
if (PART == "A_tank") from_world() tank_ctx();
if (PART == "A_lid") if (MOUNT == "rim") from_world() lid_ctx();
if (PART == "A_dropctx") from_world() { if (MOUNT == "rim") { rim_ctx(); if (V == "offset") lid_ctx(); } else glass_ctx(); }   // render context (the mount is drawn separately)   // render context: straight = open-top rim (no lid)
if (PART == "H_motor") motor28();
if (PART == "H_servo") sg90();
if (PART == "H_uln") uln();
if (PART == "H_esp") esp();
if (PART == "H_tact") tact();
if (PART == "H_screws") screws_all();

if (PART == "assembly") {
    color([0.15,0.15,0.17]) shell(); color([0.3,0.3,0.33]) base();
    color([0.95,0.8,0.15]) auger_placed(); color([0.9,0.5,0.15]) gate_placed();
    color([0.6,0.62,0.65]) jar_adapter_at();
    color([0.12,0.55,0.5]) from_world() mount(); color([0.7,0.8,0.9,0.5]) from_world() tank_ctx();
}

// ====================== CHECKS (each must render EMPTY) ======================
// --- hardware fits inside its printed seat and never touches a printed part
if (PART == "check_hw_vs_base")   intersection() { hw_all(); base(); }
if (PART == "check_hw_vs_shell")  intersection() { hw_all(); shell(); }
if (PART == "check_hw_vs_hw")     union() { intersection() { motor28(); union() { sg90(); boards(); } } intersection() { sg90(); boards(); }
                                            intersection() { uln(); union() { esp(); tact(); } } intersection() { esp(); tact(); } }
if (PART == "check_hw_inside")    difference() { union() { motor28(); m_lead(); sg90(); uln(); esp(); } inner(); esp_wall_cut(); usb_slot(); }   // the ESP corners + USB-C sit in the relieved back wall
// --- food path: never touches hardware, sealed from the electronics space
if (PART == "check_auger_socket_closed") difference() { translate([AUG0, 0, AZ]) rotate([0,90,0]) difference() { translate([0,0,0.6]) cylinder(d=DSHAFT[0]+0.8, h=8.5+0.4-0.6); shaft_socket(DSHAFT[0], DSHAFT[1], depth=8.5); } auger(); }   // >= 0.4 mm of auger all round the socket (apart from its drive-end mouth)
if (PART == "check_food_vs_hw")   intersection() { difference() { food_path(); auger_placed(); axis_frame() translate([AUG0, 0, AZ]) rotate([0,90,0]) shaft_socket(DSHAFT[0], DSHAFT[1], depth=8.5); } union() { hw_all(); } }   // food space (from the seal step on) never meets hardware
if (PART == "check_food_sealed")  difference() {   // 1 mm band around the food path must be solid base except at its 4 designed openings
    intersection() { minkowski() { food_path(); sphere(r=1, $fn=8); } translate([-200,-200,CH_TOP-0.5]) cube([400,400,FTOP-CH_TOP-0.5]); }
    food_path(); base(); chamber(); axis_frame() translate([CB_X-10, -10, AZ-15]) cube([10.02, 20, 30]); }   // +0.02: the box face would sit exactly on the (tilted) counterbore end face -> zero-volume slivers   // openings: seal step (check_auger_seal), top lip (under the adapter), the gate chamber
// --- shell <-> base, and every part against every other part in place
if (PART == "check_shell_vs_base") intersection() { shell(); base(); }
if (PART == "check_parts")        union() {
    intersection() { auger_placed(); union() { base(); shell(); gate_placed(); } }
    intersection() { gate_placed(); union() { base(); shell(); } }
    intersection() { jar_adapter_at(); union() { base(); shell(); } }
    intersection() { from_world() mount(); union() { base(); shell(); gate_placed(); } } }
if (PART == "check_screws")       intersection() { screws_all(); union() { base(); shell(); from_world() mount(); } }
if (PART == "check_tank")         intersection() { from_world() tank_ctx(); union() { base(); shell(); gate_placed(); } }
// --- the mount fills the square, the spout lands in the hole
if (PART == "check_square_covered") if (MOUNT == "rim") difference() { translate([-1,0,-0.5]) cube([30,61,0.4]); to_world_xy() linear_extrude(1, center=true) fp_base(); }   // plan view: the pod covers the notch
if (PART == "check_auger_seal")   linear_extrude(1) union() {   // flange covers the whole bore section with >= 0.5 overlap; 0.3+ radial room in its counterbore
    difference() { offset(0.5) bore2d(BORE); circle(d=AFL_D); }
    difference() { circle(d=AFL_D+0.6); bore2d(CB_D); } }
if (PART == "check_drop_clear")   intersection() { to_world() translate([OUT, 0, -80]) cylinder(d=10, h=80); drop_obstacles(); }   // from the outlet (25 mm up) down past the lid   // falling food misses rim / glass / lid
if (PART == "check_tool_access")  intersection() { union() { for (i=[0,1]) if (!sv_peg(i)) translate([sv_hole(i), SY, ZC+SV_EAR[1]+SV_EAR[2]+0.3]) cylinder(d=6, h=150);
        for (s=[-1,1]) axis_frame() translate([XF-1-M3_HEAD[1]-0.3, s*EAR_Y, MC[2]]) rotate([0,-90,0]) cylinder(d=6, h=60); }   // screwdriver behind each motor ear (along the axis, cover off)
    base(); }   // screwdriver column above every servo screw (cover off)
if (PART == "check_drop_in_hole")   if (V == "offset") difference() { to_world_xy() translate([OUT,0,-1]) cylinder(d=10, h=0.5); translate([HOLE[0],HOLE[1],-2]) cylinder(d=HOLE_D, h=3); }
if (PART == "check_fin_in_square")  if (MOUNT == "rim") difference() { intersection() { mount(); translate([-0.01,-100,-4]) cube([100,300,3.9]); } translate([-1,0,-5]) cube([30,61,6]); }
if (PART == "fit_gate_seals")     difference() { translate([OUT,0,GZ0]) cylinder(d=10+2*2, h=GT); gate_placed(0); }   // closed gate covers the drop with 2 mm overlap
if (PART == "fit_gate_opens")     intersection() { translate([OUT,0,GZ0-1]) cylinder(d=10.4, h=GT+2); gate_placed(GATE_OPEN); }   // open gate fully clears the drop
if (PART == "check_chamber_sealed") difference() {   // 1 mm band round the chamber walls + ceiling must be solid base; only the drop, hub and hook-channel openings
    union() { translate([0,0,PT+0.15]) linear_extrude(CH_TOP-PT+0.85) offset(1) gate_sweep2d(0.4);
              translate([PX1-1.0-SLIDE-0.2-1, -4.3-1, PT+0.15]) cube([1.0+SLIDE+0.4+1.4+2, 8.6+2, 3.2-0.15+1]); }   // + 1 mm round the hook pocket
    chamber(); base();
    translate([OUT,0,0]) cylinder(d=10.01, h=CH_TOP+5); translate([OUT,SY,0]) cylinder(d=HUB_HOLE+0.01, h=30); hub_groove();
    hook_channels(); }   // hook + lip channels (closed: the band round them must be solid)
if (PART == "check_plate_covers") difference() { linear_extrude(1) offset(1) gate_sweep2d(0.4); linear_extrude(1) plate2d(); }   // plate reaches >= 1 mm past the chamber all round
if (PART == "fit_button_rest")    intersection() { btn_nub(); tact(); }
if (PART == "fit_mount_on_rim")   if (MOUNT == "rim") intersection() { mount(); union() {   // rim / lid shrunk 0.01: touching faces are fine, overlap is not
    translate([-RIM_W+0.01, -80, -20]) cube([RIM_W-0.02, 200, 19.99]);
    difference() { translate([0.01, -80, -3.99]) cube([140, 200, 3.98]); translate([HOLE[0], HOLE[1], -5]) cylinder(d=HOLE_D+0.02, h=6); translate([-1, -0.01, -5]) cube([30.02, 61.02, 6]); } } }

// ====================== COMPONENT EXPORTS for check_v2.py (local frame, assembled pose) ======================
if (PART == "X_can") m_can();
if (PART == "X_ears") m_ears();
if (PART == "X_lead") m_lead();
if (PART == "X_m3") m_screws();
if (PART == "X_box_bot") m_box_bot();
if (PART == "X_shaft") m_shaft();
if (PART == "X_bossf") m_bossf();
if (PART == "X_sv_case") s_case();
if (PART == "X_sv_ears") s_ears();
if (PART == "X_sv_boss") s_boss();
if (PART == "X_sv_spline") s_spline();
if (PART == "X_sv_cable") s_cable();
if (PART == "X_uln") uln();
if (PART == "X_uln_plugs") uln_plugs();
if (PART == "X_esp") esp();
if (PART == "X_tact") tact();
if (PART == "X_usb_plug") usb_plug();
if (PART == "X_screws") screws_all();
if (PART == "X_food") food_path();
if (PART == "X_inner") inner();
if (PART == "X_motor_stop") intersection() { inner(); motor_stop(); }
