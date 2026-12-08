// render.scad : review pictures built from the checked assembled-position STLs (asm/<V>_<MOUNT>/)
// openscad -o x.png -D 'DIR="asm/offset_rim"' -D 'VIEW="closed"' render.scad
DIR = "asm/offset_rim";
VIEW = "closed";
OFF = DIR == "asm/offset_rim" || DIR == "asm/offset_glass";   // offset = the 75g layout (drops through the lid hole)   // VIEW: closed | cut | inside | exploded | s1..s6 | nose_cut | underside | plate_parts | swing | lid_out
SLOPE = 10; LIFT = 25; ANG = 0; JCX = 0; JCY = 0;   // passed in by render.sh from the A_base.log echo
JAR_Z = 0;                                          // adapter top: passed in by render.sh (from the adapter STL)
STEP_DZ = 0;

C_SHELL = [0.13,0.13,0.15]; C_BASE = [0.22,0.22,0.25]; C_AUGER = [0.95,0.78,0.15]; C_GATE = [0.95,0.5,0.15];
C_ADAPT = [0.32,0.33,0.36]; C_MOUNT = [0.1,0.42,0.42]; C_TANK = [0.75,0.85,0.95,0.35];
C_MOTOR = [0.72,0.74,0.78]; C_SERVO = [0.2,0.35,0.8]; C_PCB = [0.1,0.45,0.2]; C_ESP = [0.15,0.2,0.5]; C_SCREW = [0.6,0.6,0.62];
C_USB = [1,1,1];

module P(n) import(str(DIR, "/", n, ".stl"), convexity=10);
module shell()  color(C_SHELL) P("A_shell");
module base()   color(C_BASE) P("A_base");
module auger()  color(C_AUGER) P("A_auger");
module gate()   color(C_GATE) P("A_gate");
module plate()  color([0.3,0.3,0.34]) P("A_plate");
module spoutp() color([0.45,0.45,0.5]) if (OFF) P("A_spout");
module adapter() color(C_ADAPT) P("A_jar_adapter");
module mount()  color(C_MOUNT) P("A_mount");
module tank()   color(C_TANK) if (OFF) P("A_tank"); else P("A_dropctx");   // straight: shown on an open-top rim (it is not meant for the 75g lid)
module motor()  color(C_MOTOR) { P("X_can"); P("X_ears"); P("X_box_bot"); P("X_shaft"); P("X_bossf"); }
module servo()  color(C_SERVO) { P("X_sv_case"); P("X_sv_ears"); P("X_sv_boss"); P("X_sv_spline"); P("X_sv_cable"); }
module uln()    color(C_PCB) P("X_uln");
module esp()    color(C_ESP) P("X_esp");
module tact()   color([0.3,0.3,0.3]) P("X_tact");
module screws() color(C_SCREW) P("X_screws");
module usb()    color(C_USB) { P("X_usb_plug");                              // plug + its cable leaving the back
    hull() { translate([0,-74,8.6]) sphere(d=4, $fn=16); translate([0,-95,6]) sphere(d=4, $fn=16); }
    hull() { translate([0,-95,6]) sphere(d=4, $fn=16); translate([0,-105,-40]) sphere(d=4, $fn=16); } }
module jar()    color([0.85,0.9,0.95,0.3]) translate([0,0,JAR_Z-14]) { cylinder(d=70, h=16, $fn=64);   // jar (approximate shape: body not measured)
    translate([0,0,16]) cylinder(d1=70, d2=84, h=8, $fn=64); translate([0,0,24]) cylinder(d=84, h=95, $fn=64); }
module H(c, n) color(c) import(str(DIR, "_cut/", n, ".stl"), convexity=10);   // halves pre-cut at y = 0 (real cut faces, keep their colour)

if (VIEW == "closed")   { shell(); base(); gate(); plate(); spoutp(); adapter(); jar(); mount(); tank(); usb(); }
if (VIEW == "wiring") { base(); auger(); motor(); servo(); uln(); esp(); mount();
    color([0.95,0.45,0.75]) P("X_lead"); color([0.85,0.85,0.9]) P("X_m3"); color([1,0.6,0.1,0.35]) P("X_uln_plugs"); }
if (VIEW == "back_usb") { shell(); base(); mount(); usb(); color(C_ESP) P("X_esp"); }
if (VIEW == "inside")   { base(); auger(); gate(); motor(); servo(); uln(); esp(); tact(); mount(); usb(); }
if (VIEW == "cut")      { H([0.55,0.55,0.58],"A_shell"); H([0.72,0.68,0.62],"A_base"); H([0.62,0.63,0.66],"A_jar_adapter"); H(C_AUGER,"A_auger"); H(C_GATE,"A_gate"); H([0.55,0.75,0.95],"A_plate"); if (OFF) H([0.45,0.47,0.52],"A_spout");
                          H(C_MOUNT,"A_mount"); for (n=["X_can","X_ears","X_box_bot","X_shaft","X_bossf"]) H([0.92,0.93,0.96],n);
                          for (n=["X_sv_case","X_sv_ears","X_sv_boss","X_sv_spline","X_sv_cable"]) H(C_SERVO,n);
                          esp(); usb(); tank(); }                              // section through the auger axis, seen from the cut face
if (VIEW == "exploded") { translate([0,0,160]) adapter(); translate([0,0,200]) jar(); translate([0,0,100]) shell(); base(); translate([-130,0,12]) auger();
                          translate([-70,0,60]) motor(); translate([70,-120,50]) servo(); translate([0,0,-35]) gate();
                          translate([0,0,-65]) plate(); translate([0,0,-100]) spoutp();
                          translate([135,45,0]) uln(); translate([140,-45,0]) esp(); translate([0,0,-150]) mount(); }
if (VIEW == "s1") { base(); translate([-40*cos(SLOPE),0,40*sin(SLOPE)]) auger(); }   // slides down the 10 deg axis
if (VIEW == "s2") { base(); auger(); translate([-30*cos(SLOPE),0,30*sin(SLOPE)+STEP_DZ]) motor(); }
if (VIEW == "s3") { base(); auger(); motor(); translate([0,0,25]) servo(); translate([0,0,-30]) gate(); }
if (VIEW == "s4") { base(); auger(); motor(); servo(); gate(); translate([0,25,0]) uln(); translate([0,-20,0]) esp(); }
if (VIEW == "s5") { base(); auger(); motor(); servo(); gate(); uln(); esp(); translate([0,0,80]) shell(); }
if (VIEW == "s6") { shell(); base(); gate(); translate([0,0,-50]) mount(); translate([0,0,30]) adapter(); }
// nose close-up from the side: spout from the gate outlet down to 4 mm over the lid hole, gate chamber cut open
if (VIEW == "nose_cut") { H([0.72,0.68,0.62],"A_base"); H([0.55,0.55,0.58],"A_shell"); H(C_GATE,"A_gate"); H([0.55,0.75,0.95],"A_plate"); if (OFF) H([0.45,0.47,0.52],"A_spout");
                          H(C_AUGER,"A_auger"); for (n=["X_sv_case","X_sv_ears","X_sv_boss","X_sv_spline","X_sv_cable"]) H(C_SERVO,n); tank(); }
if (VIEW == "underside") { base(); gate(); plate(); spoutp(); shell(); }
if (VIEW == "plate_parts") { translate([0,0,-25]) plate(); translate([0,0,-55]) spoutp(); base(); gate(); }
// gate swing, seen from underneath with the floor plate off: solid = closed, see-through = open (60 deg)
OUTX = 73.0175; SYY = 15;
if (VIEW == "swing") { color([0.35,0.35,0.38]) P("A_base"); color(C_GATE) P("A_gate");
    color([1,0.6,0.2,0.45]) translate([OUTX,SYY,0]) rotate([0,0,-60]) translate([-OUTX,-SYY,0]) P("A_gate");
    color(C_SERVO) P("X_sv_spline");
    color([0,0.85,0.9]) translate([OUTX,0,-2]) difference() { cylinder(d=10.8, h=0.5, $fn=64); translate([0,0,-1]) cylinder(d=9.6, h=3, $fn=64); }   // drop hole outline
    color([0.1,0.3,1]) translate([OUTX,SYY,-2]) cylinder(d=3, h=0.5, $fn=32); }   // pivot (servo shaft)
// lid removal with the feeder in place: the lid's far edge lifted 10 deg about its back edge, then pulled 60 mm out (the path check_v2 verifies)
module from_world() rotate([0,0,-ANG]) translate([-JCX, -JCY, -LIFT]) children();
module to_world() translate([JCX, JCY, LIFT]) rotate([0,0,ANG]) children();
if (VIEW == "lid_out") { shell(); base(); gate(); plate(); spoutp(); adapter(); jar(); mount(); usb();
    color(C_TANK) from_world() translate([-18.8, -80, -20]) cube([18.8, 200, 20]);                                // rim (approx. context)
    color([0.55,0.75,0.95,0.55]) from_world() translate([60,0,0]) rotate([0,-10,0]) to_world() P("A_lid"); }
