// Fish feeder concept v2 - one shared pod, two reach options. Body = tight shell around what it holds.
// Local frame: origin = jar centre on the lid surface, +x = toward the spout, z up.
$fn = 64;
V = "offset";              // "offset" (lid hole away from the mount) | "straight" (drops just in front of the jar)
SHOW = "full"; CUTZ = 31; JAR = true;             // full | cut | hw | chk_*
AW = 2; CL = 1;            // wall, clearance
AZ = 10;                   // auger axis height (sleeve OD16 sits on the floor)
FB = AZ + 5.2;             // funnel bottom (top of the 10.4 bore)
FANG = 55;                 // funnel wall angle
FH = 25 * tan(FANG);       // funnel d12 -> d62
SZ = FB + FH;              // socket floor
AH = SZ + 14;              // total height (14 mm twist-lock socket)
// reach per option
RIM_W = 18.8; HOLE = [28.4, -42.5]; HOLE_D = 19;
JC = [26, 30.5];           // offset option: jar centre right over the square opening (= over the mount)
OUT = V == "offset" ? norm(HOLE - JC) : 22;
echo(AH=AH, OUT=OUT);
ANG = atan2(HOLE[1]-JC[1], HOLE[0]-JC[0]);
PR = 48;                   // pod radius, set by check "chk_pr" (hardware must fit)
STEEL=[0.62,0.70,0.86]; BODY=[0.15,0.15,0.17];
module motor() color(STEEL) { cylinder(d=28,h=19); translate([-17.5,-3.5,15]) cube([35,7,1]); translate([-7.5,9,0]) cube([15,6,17]); translate([0,-8,19]) cylinder(d=5,h=9); }
module servo() color([0.15,0.35,0.9]) { cube([23,12.2,22.5]); translate([-4.7,0,16]) cube([32.5,12.2,2.5]); translate([5.9,6.1,22.5]) cylinder(d=11.8,h=4); }
// ---- hardware (shared pod) ----
module h_motor() translate([-41,0,AZ+8]) rotate([0,90,0]) rotate([0,0,90]) motor();     // can x -41..-22, shaft coaxial with the auger
module h_uln()   color([0.1,0.55,0.25]) translate([-17,-41.5,AW]) cube([35.3,31,11.3]);   // lies flat under the funnel
module h_esp()   color([0.15,0.15,0.6])  translate([-44.5,-11,33.5]) cube([18,22,4.2]);        // on top of the motor, USB-C out the back
// ---- reach-dependent ----
// gate servo: shaft points DOWN beside the drop and turns a gate disc in the floor under the drop
module h_servo() if (V == "offset") translate([OUT, 15, AW+4+22.5]) translate([5.9,-6.1,0]) rotate([0,0,180]) rotate([180,0,0]) servo();   // lies along the nose
                 else translate([OUT+6.1, 13.1, AW+4+22.5]) rotate([0,0,90]) rotate([180,0,0]) translate([0,-12.2,0]) servo();                // across the pod
module capsule(p, d, z0, z1) hull() { translate([p[0],p[1],z0]) cylinder(d=d, h=1); translate([p[0],p[1],z1-d/2]) sphere(d=d); }
module h_all() { h_motor(); h_uln(); h_esp(); h_servo(); }
module food() { translate([0,0,FB]) cylinder(d1=12, d2=62, h=FH+0.01);
                translate([-12,0,AZ]) rotate([0,90,0]) cylinder(d=16, h=OUT+12);
                translate([OUT,0,-12]) cylinder(d=16, h=AZ+12); }
module funnel_shell() translate([0,0,FB]) cylinder(d1=12+2*AW/cos(FANG), d2=62+2*AW/cos(FANG), h=FH);
// inner volume: round pod (jar) + tight hull out to the drop/servo
module inner() hull() {
  translate([0,0,AW]) hull() { cylinder(r=PR-AW-6, h=AH-2*AW); cylinder(r=PR-AW, h=AH-2*AW-8); }   // pod: flat foot, soft top edge
  capsule([OUT,0], 18, AW, AZ+9+CL+9);                                               // drop + sleeve end
  if (V == "offset") for (x=[OUT-21.8+4.2, OUT+10.6-4.2]) capsule([x,15], 16.4, AW, AW+26.5+CL+8.2);   // servo + ears
  else translate([OUT-6.1-CL, 8.4-CL, AW]) cube([12.2+2*CL, 23+2*4.7+2*CL, 22.5+4+CL]);
}
module body() difference() {
  intersection() { minkowski() { inner(); sphere(r=AW, $fn=16); } translate([-200,-200,0]) cube([400,400,AH]); }
  inner_cut();
  translate([0,0,SZ]) cylinder(d=72, h=20);                                          // jar socket (hidden twist-lock)
  translate([OUT,0,-1]) cylinder(d=12, h=AW+2);                                      // drop exit
  if (V == "offset") rotate([0,0,-ANG]) translate([-JC[0],-JC[1],0]) translate([-RIM_W-6.6,7.4,-1]) cube([RIM_W+6+29.7,46.2,3.6]);   // pocket over the mount bridge
}
module inner_cut() intersection() { inner(); translate([-200,-200,AW]) cube([400,400,SZ-AW]); }
module spout() color(BODY) translate([OUT,0,-12]) difference() { cylinder(d=18.2, h=12); translate([0,0,-1]) cylinder(d=12, h=20); }
module jar(z) translate([0,0,z]) { color([0.80,0.83,0.87]) cylinder(d=68.5,h=12); color([0.80,0.83,0.87]) translate([0,0,12]) cylinder(d1=72,d2=89,h=6);
  color([0.80,0.83,0.87]) translate([0,0,18]) cylinder(d=89,h=84); color([0.1,0.45,0.75]) translate([0,0,36]) cylinder(d=89.6,h=46); }
module feeder(cut=false) {
  if (cut) { color(BODY) intersection() { body(); translate([-200,-200,-1]) cube([400,400,CUTZ+1]); }
             h_all(); color([0.95,0.8,0.15]) translate([-12,0,AZ]) rotate([0,90,0]) cylinder(d=9.8,h=OUT+12);
             color([0.55,0.6,0.65]) intersection() { difference() { funnel_shell(); translate([0,0,FB-0.01]) cylinder(d1=12,d2=62,h=FH+0.02); } translate([-200,-200,-1]) cube([400,400,CUTZ+1]); } }
  else { color(BODY) body(); color([0.35,0.75,1.0]) translate([0,0,AH-12]) rotate_extrude() translate([PR-0.1,0]) square([0.5,1.2]); if (JAR) jar(AH-12); }
  if (V == "offset") spout();
}
// ---- world context ----
module lid() { color([0.08,0.1,0.16]) translate([-RIM_W,-90,-20]) cube([RIM_W,190,20]);
  color([0.80,0.88,0.97]) difference() { translate([0,-90,-4.02]) cube([130,190,4]); translate([HOLE[0],HOLE[1],-5]) cylinder(d=HOLE_D,h=6); translate([-1,0,-5]) cube([30,61,6]); } }
module mount() color([0.12,0.55,0.5]) {                               // hidden: plug fills the square, lip inside, leg outside
  translate([-0.5,0.5,-4]) cube([29,60,4]); translate([0,8,-15]) cube([5,45,11]);
  translate([-RIM_W-6,8,-52]) cube([6,45,54]); translate([-RIM_W-6,8,0]) cube([RIM_W+6+28.5,45,2]); }   // 2 mm bridge over the rim, body pockets over it
module glass_tank() { color([0.6,0.8,0.9,0.5]) translate([-6,-90,-160]) cube([6,190,160]); color([0.3,0.5,0.7,0.35]) translate([0,-90,-160]) cube([130,190,135]); }
module clamp() color([0.12,0.55,0.5]) { translate([-12,-20,-30]) cube([4,40,30]); translate([-12,-20,-0.01]) cube([12,40,0.01]); }   // glass clamp under the back
module place() if (V == "offset") translate([JC[0],JC[1],0]) rotate([0,0,ANG]) children(); else translate([PR-20,0,0]) children();
if (SHOW == "full" || SHOW == "cut") {
  if (V == "offset") { lid(); if (SHOW == "cut") mount(); }
  else { glass_tank(); if (SHOW == "cut") translate([0,0,0]) clamp(); }
  place() feeder(SHOW == "cut");
}
// ---- checks (all must be empty) ----
if (SHOW == "chk_wall")  difference() { h_all(); inner(); }
if (SHOW == "chk_food")  intersection() { h_all(); union() { food(); funnel_shell(); } }
if (SHOW == "chk_hw")    union() { intersection() { h_motor(); union() { h_servo(); h_uln(); h_esp(); } } intersection() { h_servo(); union() { h_uln(); h_esp(); } } intersection() { h_uln(); h_esp(); } }
if (SHOW == "chk_foodwall") difference() { intersection() { food(); translate([-200,-200,AW]) cube([400,400,SZ-AW]); } inner(); }
if (SHOW == "chk_sq")    if (V == "offset") difference() { translate([-1,0,-1]) cube([30,61,0.5]); translate([JC[0],JC[1],-2]) rotate([0,0,ANG]) scale([1,1,1]) linear_extrude(3) projection() inner(); }
if (SHOW == "chk_spout") if (V == "offset") difference() { translate([HOLE[0],HOLE[1],-1]) cylinder(d=12,h=0.5); translate([JC[0],JC[1],-2]) rotate([0,0,ANG]) translate([OUT,0,0]) cylinder(d=12.3,h=3); }
if (SHOW == "body") body();
