// Review scenes: import pre-exported assembled parts (asm/*.stl) so renders are fast.
include <feeder_parts.scad>
PART = "none";
S = "final";
A = "asm/";
C_BODY=[0.30,0.30,0.33]; C_CAP=[0.66,0.66,0.70]; C_TIP=[0.93,0.52,0.13]; C_MOUNT=[0.15,0.62,0.58];
C_FLAP=[0.85,0.15,0.65]; C_SLV=[0.55,0.78,0.95,0.45]; C_AUG=[0.95,0.80,0.15]; C_ADP=[0.52,0.54,0.58];
module P(n, c, off=[0,0,0]) color(c) translate(off) import(str(A, n, ".stl"));
module to_local() rotate([0,0,-lid_ang()]) translate([-core_xy()[0], -core_xy()[1], -CZ]) children();   // world -> arm frame
module L(n, c, off=[0,0,0]) translate(off) to_local() P(n, c);   // part shown in the arm frame, offset along arm axes
module about_core(a) translate([core_xy()[0], core_xy()[1], 0]) rotate([0,0,a]) translate([-core_xy()[0], -core_xy()[1], 0]) children();
module jar_model() at_core() translate([0,0,FUN_TOP[1]+12]) {
    color([0.80,0.83,0.87]) cylinder(d=68.5, h=12);
    color([0.80,0.83,0.87]) translate([0,0,12]) cylinder(d1=72, d2=89, h=6);
    color([0.80,0.83,0.87]) translate([0,0,18]) cylinder(d=89, h=84);
    color([0.1,0.45,0.75]) translate([0,0,36]) cylinder(d=89.6, h=46); }
module rim() { color([0.08,0.1,0.16]) rim_ctx(); color([0.70,0.82,0.95,0.55]) lid_ctx(); }
module arm_all() { P("dispense_body", C_BODY); P("motor_cap", C_CAP); P("head_cap", C_CAP); P("lid_tip", C_TIP); }
module core_all() { P("core", C_BODY); P("bay_cover", C_CAP); P("button_cap", [0.45,0.8,0.95]); P("jar_adapter", C_ADP); }
C_ARW=[0.9,0.1,0.1];
module arrow(from, to, r=1.6) color(C_ARW) let(d=to-from, L=norm(d), u=d/L) translate(from)
    multmatrix(rot_to(u)) { cylinder(r=r, h=L-3.2*r*2); translate([0,0,L-6.4*r]) cylinder(r1=r*2.6, r2=0, h=6.4*r); }
function rot_to(u) = let(z=[0,0,1], v=cross(z,u), s=norm(v), c=u*z) s < 1e-6 ? (c > 0 ? [[1,0,0,0],[0,1,0,0],[0,0,1,0],[0,0,0,1]] : [[1,0,0,0],[0,-1,0,0],[0,0,-1,0],[0,0,0,1]]) :
    let(k=v/s, K=[[0,-k[2],k[1]],[k[2],0,-k[0]],[-k[1],k[0],0]], R=[[1,0,0],[0,1,0],[0,0,1]] + s*K + (1-c)*K*K) [[R[0][0],R[0][1],R[0][2],0],[R[1][0],R[1][1],R[1][2],0],[R[2][0],R[2][1],R[2][2],0],[0,0,0,1]];
module twist_ring(z, r, a=0) twist_arrow(z, r, a+300, a);
module twist_arrow(z, r, a0, a1) color(C_ARW) translate([core_xy()[0], core_xy()[1], z]) {     // clockwise (seen from above) from a0 down to a1
    rotate([0,0,a1]) rotate_extrude(angle=a0-a1) translate([r,0]) circle(r=1.6);
    rotate([0,0,a1]) translate([r,0,0]) rotate([90,0,0]) cylinder(r1=6, r2=0, h=15); }
module motor_c() color([0.62,0.70,0.86]) motor28();
module servo_c() color([0.15,0.35,0.90]) sg90();

if (S == "final")  { rim(); P("mount", C_MOUNT); core_all(); arm_all(); jar_model(); }
if (S == "final_nojar") { rim(); P("mount", C_MOUNT); core_all(); arm_all(); }
// 1: electronics into the core (core frame, seen from below/behind)
if (S == "step1")  { P("core", C_BODY); P("button_cap", [0.45,0.8,0.95], [0,0,-14]);
                     at_core() translate([0,0,-30]) { color([0.15,0.15,0.6]) esp32(); color([0.1,0.55,0.25]) uln2003(); color("white") tact(); }
                     P("bay_cover", C_CAP, [0,0,-60]);
                     arrow([core_xy()[0]-52, core_xy()[1]+30, CZ-80], [core_xy()[0]-52, core_xy()[1]+30, CZ-20]); }
// 2: auger cartridge, motor, motor cap - in from the back of the motor ball (arm frame, side-on)
if (S == "step2")  { L("dispense_body", C_BODY); L("auger", C_AUG, [-130,0,0]); L("sleeve", C_SLV, [-130,0,0]); L("motor_cap", C_CAP, [-265,0,0]);
                     translate([-205,0,0]) motor_c();
                     arrow([-175,0,AXZ+26], [-120,0,AXZ+26]); arrow([-245,0,AXZ+26], [-215,0,AXZ+26]); arrow([-325,0,AXZ+26], [-290,0,AXZ+26]); }
// 3: servo into the head, flap up through the chute onto the spline, head cap, spout tip (arm frame)
if (S == "step3")  { L("dispense_body", C_BODY); L("motor_cap", C_CAP); L("head_cap", C_CAP, [95,0,0]); L("flap", C_FLAP, [0,0,-50]); L("lid_tip", C_TIP, [0,0,-95]);
                     translate([45,0,0]) servo_c(); arrow([160,0,22], [125,0,22]); arrow([225,0,22], [190,0,22]); arrow([74,-25,-110], [74,-25,-75]); arrow([60,0,-125], [60,0,-95]); }
// 4: arm into the core turret: offered up turned 60 deg CCW, pushed up, twisted CW to lock
if (S == "step4")  { P("core", C_BODY); P("bay_cover", C_CAP); about_core(60) translate([0,0,-40]) arm_all();
                     arrow([core_xy()[0]-28, core_xy()[1]+48, CZ-95], [core_xy()[0]-28, core_xy()[1]+48, CZ-40]); twist_ring(CZ-14, 34); }
// 5: mount over the rim (inner leg into the square opening), 2 M4 screws
if (S == "step5")  { rim(); P("mount", C_MOUNT, [0,0,90]); arrow([-14,40,170], [-14,40,110]); }
// 6: core + arm slide down onto the mount post
if (S == "step6")  { rim(); P("mount", C_MOUNT); translate([0,0,70]) { P("core", C_BODY); P("bay_cover", C_CAP); P("button_cap", [0.45,0.8,0.95]); arm_all(); } arrow([POST_X,LID_Y0+14,230], [POST_X,LID_Y0+14,170]); }
// 7: jar screws into the adapter, adapter twists into the core
if (S == "step7")  { rim(); P("mount", C_MOUNT); P("core", C_BODY); P("bay_cover", C_CAP); P("button_cap", [0.45,0.8,0.95]); arm_all();
                     P("jar_adapter", C_ADP, [0,0,40]); translate([0,0,95]) jar_model(); arrow([core_xy()[0]+50, core_xy()[1]+87, CZ+135], [core_xy()[0]+50, core_xy()[1]+87, CZ+60], r=2.6); }
// close-up from under the lid: spout tip through the lid hole
if (S == "spout") { color([0.70,0.82,0.95,0.35]) lid_ctx(); color("black") translate([HOLE[0],HOLE[1],LID_TOP-4.1]) difference() { cylinder(d=HOLE_D+2, h=4.2); translate([0,0,-1]) cylinder(d=HOLE_D, h=7); }
                    arm_all(); P("core", C_BODY); }
// cutaway through the arm's centre plane (meshes pre-cut in asm/section, arm frame): food path
module SC(n, c) color(c) import(str(A, "section/", n, ".stl"));
module half() intersection() { children(); translate([-400,0,-400]) cube(800); }
if (S == "section") {
    SC("dispense_body", C_BODY); SC("motor_cap", C_CAP); SC("head_cap", C_CAP); SC("lid_tip", C_TIP); SC("core", [0.42,0.42,0.46]); SC("jar_adapter", C_ADP);
    SC("sleeve", [0.55,0.78,0.95]); SC("auger", C_AUG); SC("flap", C_FLAP);
    color([0.62,0.70,0.86]) half() motor28(); color([0.15,0.35,0.90]) half() sg90();
    color([0.55,0.75,0.95]) half() to_local() lid_ctx(); color([0.08,0.1,0.16]) half() to_local() rim_ctx();
}
