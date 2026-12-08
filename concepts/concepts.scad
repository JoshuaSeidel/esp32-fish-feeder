// Look-and-feel concepts (v14 direction study). Real tank context + real hardware envelopes; not yet engineered parts.
$fn = 96;
C = "A"; CUT = false; MOUNT = false;
RIM_W = 18.8; HOLE = [28.4, -42.5]; HOLE_D = 19;
BODY = [0.15,0.15,0.17]; ACC = [0.35,0.75,1.0]; STEEL=[0.62,0.70,0.86];
module rim() { color([0.08,0.1,0.16]) translate([-RIM_W,-80,-20]) cube([RIM_W,160,20]);
  color([0.10,0.14,0.20]) translate([-RIM_W/2-3,-80,-120]) cube([6,160,100]);                       // glass below the rim
  color([0.72,0.84,0.96,0.6]) difference() { translate([0,-80,-4]) cube([120,160,4]);
     translate([HOLE[0],HOLE[1],-5]) cylinder(d=HOLE_D,h=6); translate([-1,0,-5]) cube([30,61,6]); } }
module jar(z) translate([0,0,z]) {   // Xtreme Nano jar, upside down (mouth into the feeder)
  color([0.85,0.87,0.9]) cylinder(d=68.5, h=12); color([0.85,0.87,0.9]) translate([0,0,12]) cylinder(d1=72,d2=89,h=6);
  color([0.85,0.87,0.9]) translate([0,0,18]) cylinder(d=89,h=84); color([0.1,0.45,0.75]) translate([0,0,36]) cylinder(d=89.6,h=46); }
module rounded_cyl(d, h, r) hull() { for (z=[r, h-r]) translate([0,0,z]) rotate_extrude() translate([d/2-r,0]) circle(r=r); }
module motor() color(STEEL) { cylinder(d=28,h=19); translate([-17.5,-3.5,15]) cube([35,7,1]); translate([-7.5,9,0]) cube([15,6,17]); translate([0,-8,19]) cylinder(d=5,h=9); }
module servo() color([0.15,0.35,0.9]) { cube([23,12.2,22.5]); translate([-4.7,0,16]) cube([32.5,12.2,2.5]); translate([5.9,6.1,22.5]) cylinder(d=11.8,h=4); }
module board(s, c) color(c) cube(s);
module cut() if (CUT) intersection() { children(); translate([-300,-300,-300]) cube([600,300+0,600]); } else children();

// ---------- A: COLUMN - oval plinth under the jar; covers the whole square opening AND the feed hole ----------
// rev 2026-12-06: footprint solved so the square opening (mount) and the hole both sit under it, nothing left bare
AC = [25, 7];                                            // oval centre (= jar centre)
AANG = atan2(HOLE[1]-AC[1], HOLE[0]-AC[0]);              // local +x (long axis) points at the hole
AD = 96; AL = 136; AW = 1.8; AH = 72; AZ = 20;           // width, length, wall, height, auger axis height
OUT = norm([HOLE[0]-AC[0], HOLE[1]-AC[1]]);              // outlet x (local) ~49.6
module oval(d, h, r) scale([AL/AD,1,1]) rounded_cyl(d, h, r);
// hidden rim mount (world frame): plug filling the square opening + inner lip + outside clamp leg, top flush 2 mm plate
module a_mount() color([0.12,0.55,0.5]) {
  translate([-0.5,0.5,-4]) cube([29,60,4]);              // plug: fills the square opening
  translate([0,8,-15]) cube([5,45,11]);                  // inner lip, 11 mm down inside the tank
  translate([-0.5,0.5,0]) cube([29,60,2]);              // 2 mm plate over the square (body pockets over it)
  translate([-RIM_W-6,3,0]) cube([RIM_W+6,32,2]);        // bridge over the rim
  translate([-RIM_W-6,3,-52]) cube([6,32,52]);           // outside leg (2x M4 thumbscrews 25 apart), behind the tank
}
module column_body() difference() {
  oval(AD, AH, 6);
  rotate([0,0,-AANG]) translate([-AC[0],-AC[1],0]) minkowski() { intersection() { a_mount(); translate([-300,-300,0]) cube(600); } cube(0.6,center=true); }   // pocket over the mount plate
  translate([0,0,AH-14]) cylinder(d=72, h=20);          // jar socket (hidden twist-lock)
}
module a_food() { translate([0,0,AZ+6]) cylinder(d1=12, d2=62, h=AH-14-AZ-6+0.01);                     // funnel, walls ~56 deg
                  translate([-4,0,AZ]) rotate([0,90,0]) cylinder(d=16, h=OUT+4);                       // sleeve (shaft enters its end wall)
                  translate([OUT,0,-12]) cylinder(d=16, h=AZ+12); }                                   // outlet drop + spout
module a_motor()  translate([-33,0,AZ]) rotate([0,90,0]) motor();                                     // can x -33..-14, shaft -> +x through the sleeve end into the auger
SV = [OUT-1, 15, 32.5]; SVA = 166;                      // servo shaft points DOWN beside the drop; rotary gate swings across the drop at z~6
module a_servo()  translate(SV) rotate([0,0,SVA]) rotate([180,0,0]) translate([-5.9,-6.1,0]) servo();
module a_uln()    translate([-17,-31.5,8]) board([35.3,11.3,31],[0.1,0.55,0.25]);
module a_esp()    translate([-42,-9,34]) board([22,18,4.2],[0.15,0.15,0.6]);
module a_hw() { a_motor(); a_servo(); a_uln(); a_esp(); }
module a_inner() translate([0,0,AW]) scale([(AL-2*AW)/(AD-2*AW),1,1]) cylinder(d=AD-2*AW, h=AH-14-AW);
module a_body_world() translate([AC[0],AC[1],0]) rotate([0,0,AANG]) difference() { column_body(); }
if (C == "A") {
  rim(); if (CUT || MOUNT) a_mount();
  translate([AC[0],AC[1],0]) rotate([0,0,AANG]) {
    if (CUT) color(BODY) intersection() { column_body(); translate([-80,-60,-1]) cube([160,120,AZ+1]); }
    else color(BODY) column_body();
    if (!CUT) color(ACC) translate([0,0,AH-20]) rotate_extrude() translate([AD/2-0.1,0]) square([0.5,1.2]);
    if (!CUT) color([0.25,0.25,0.28]) translate([AD/2-0.8,0,AH-34]) rotate([0,90,0]) cylinder(d=12,h=1.6);   // one button, front
    color(BODY) translate([OUT,0,-12]) difference() { cylinder(d=18.2,h=12.5); translate([0,0,-1]) cylinder(d=12,h=20); }
    if (!CUT) jar(AH-12);
    if (CUT) { a_hw(); color([0.55,0.78,0.95,0.7]) translate([-6,0,AZ]) rotate([0,90,0]) cylinder(d=16,h=OUT+6);
               color([0.95,0.8,0.15]) translate([-4,0,AZ]) rotate([0,90,0]) cylinder(d=9.8,h=OUT+2);
               color([0.5,0.5,0.55,0.5]) translate([0,0,AZ+6]) cylinder(d1=12, d2=62, h=AH-14-AZ-6); }
  }
}
// side cutaway (local frame, front half removed)
if (C == "A_sec") {
  color(BODY) intersection() { difference() { column_body(); a_inner(); } translate([-80,0,-1]) cube([160,60,100]); }
  color([0.4,0.4,0.45]) intersection() { difference() { translate([0,0,AZ+6]) cylinder(d1=15.6, d2=65.6, h=AH-14-AZ-6); translate([0,0,AZ+5.9]) cylinder(d1=12, d2=62, h=AH-14-AZ-5.8); } translate([-80,0,-1]) cube([160,60,100]); }
  a_motor(); a_servo(); color([0.15,0.15,0.6]) intersection() { a_esp(); translate([-80,0,-1]) cube([160,60,100]); }
  color([0.55,0.78,0.95]) intersection() { difference() { translate([-4,0,AZ]) rotate([0,90,0]) cylinder(d=16,h=OUT+4); translate([-3,0,AZ]) rotate([0,90,0]) cylinder(d=10.4,h=OUT+6); } translate([-80,0,-1]) cube([160,60,100]); }
  color([0.95,0.8,0.15]) translate([-3,0,AZ]) rotate([0,90,0]) cylinder(d=9.8,h=OUT+1);
  color([0.93,0.52,0.13]) translate([OUT,0,-12]) difference() { cylinder(d=18.2,h=12.5); translate([0,0,-1]) cylinder(d=12,h=20); }
  color([0.72,0.84,0.96]) translate([-80,0,-4]) cube([160,1,4]);
  intersection() { jar(AH-12); translate([-80,0,-1]) cube([160,60,300]); }
}
// fit checks (local frame) - all must render empty
if (C == "A_chk_wall")  difference() { a_hw(); a_inner(); }
if (C == "A_chk_food")  intersection() { a_hw(); a_food(); }
if (C == "A_chk_hw")    union() { intersection() { a_motor(); union() { a_servo(); a_uln(); a_esp(); } } intersection() { a_servo(); union() { a_uln(); a_esp(); } } intersection() { a_uln(); a_esp(); } }
// ---------- B: PEBBLE - low smooth pod from the rim to the hole, jar at the back ----------
PB = [8, 26]; PF = [HOLE[0], HOLE[1]];
module pebble() hull() {
  translate([PB[0],PB[1],0]) scale([1,1,0.5]) sphere(r=47);
  translate([PF[0],PF[1],0]) scale([1,1,0.62]) sphere(r=27); }
if (C == "B") {
  rim();
  cut() color(BODY) intersection() { pebble(); translate([-200,-200,0]) cube(400); }
  translate([PF[0],PF[1],-12]) color(BODY) difference() { cylinder(d=18.2,h=13); translate([0,0,-1]) cylinder(d=12,h=20); }
  color(ACC) translate([PF[0]+4,PF[1]-16,13]) rotate([25,0,0]) cylinder(d=9,h=1.5);
  translate([PB[0],PB[1],0]) jar(20);
  if (CUT) {
    color([0.95,0.8,0.15]) hull() { translate([PB[0],PB[1],12]) sphere(d=9.8); translate([PF[0],PF[1],10]) sphere(d=9.8); }
    translate([PB[0]-20,PB[1]+18,4]) rotate([0,0,-70]) rotate([0,90,0]) motor();
    translate([PF[0]-6,PF[1]+2,1]) servo();
  }
}
// ---------- C: REFINED CURRENT - same layout, one continuous swept shell ----------
CC = [45, 25]; CZ = 30;
if (C == "C") {
  rim();
  color(BODY) {
    hull() { translate([CC[0],CC[1],CZ]) rounded_cyl(88, 34, 8);                         // core
             translate([-20,CC[1]-6,CZ+6]) scale([0.5,1,1]) rounded_cyl(56, 28, 8); }     // back + electronics, over the rim
    hull() { translate([CC[0],CC[1],CZ+4]) scale([1,1,0.4]) sphere(r=30);                 // one tapering swept arm
             translate([HOLE[0],HOLE[1],14]) scale([1,1,0.8]) sphere(r=17); }
    translate([HOLE[0],HOLE[1],-12]) difference() { cylinder(d=18.2,h=22); translate([0,0,-1]) cylinder(d=12,h=30); }
    translate([-RIM_W-6,CC[1]-20,-22]) cube([6,40,CZ+34]);                                 // rim clip, outside the tank
  }
  color(ACC) translate([CC[0],CC[1],CZ+20]) rotate_extrude() translate([43.9,0]) square([0.5,1.2]);
  translate([CC[0],CC[1],0]) jar(CZ+22);
}

// mount checks (world frame): square fully covered, hole inside the footprint, mount hidden under the body
if (C == "A_chk_sq")    difference() { translate([-1,0,-1]) cube([30,61,0.5]); translate([AC[0],AC[1],-2]) rotate([0,0,AANG]) scale([AL/AD,1,1]) cylinder(d=AD-4,h=3); }
if (C == "A_chk_spout") difference() { translate([HOLE[0],HOLE[1],-1]) cylinder(d=18.2,h=0.5); translate([AC[0],AC[1],-2]) rotate([0,0,AANG]) scale([AL/AD,1,1]) cylinder(d=AD-2,h=3); }
if (C == "A_chk_mtop")  difference() { intersection() { a_mount(); translate([-300,-300,0]) cube(600); } translate([AC[0],AC[1],-1]) rotate([0,0,AANG]) scale([AL/AD,1,1]) cylinder(d=AD,h=5); translate([-RIM_W-6.01,-1,-1]) cube([6.02,70,5]); }
