// How the electronics go into the core: bay open at the bottom, closed by the base cover.
include <modular_v10.scad>
MODE = "none";
module core_shell() color([0.22,0.22,0.24]) difference() { core(); translate([0,0,-1]) cylinder(d=54, h=30); }
module base_cover() color([0.48,0.48,0.5]) {     // twist-lock: 3 lugs, quarter turn, click detent
    difference() { cylinder(d=60, h=3); translate([0,0,-1]) cylinder(d=40.4, h=5); }
    for (a=[0,120,240]) rotate(a) translate([27,-5,3]) cube([4,10,4]);
    for (a=[0,120,240]) color([0.95,0.8,0.2]) rotate(a+40) translate([26,-3,3]) cube([2,6,6]);    // board snap clips
}
module boards() {
    color([0.1,0.45,0.2]) translate([-28,-16,3]) cube([16,32,24]);         // ULN2003 (standing, held by snap clips)
    color([0.1,0.1,0.35]) translate([12,-11,3]) cube([16,22.5,8]);          // ESP32-C3
    color([0.95,0.95,0.9]) translate([-6,22,3]) cube([20,6,7]);             // 8-pin socket for the dispense module
    color([0.85,0.2,0.1]) for (y=[-6,0,6]) hull() { translate([-12,y,20]) sphere(1); translate([12,y,10]) sphere(1); }
}
translate([0,0,70]) core_shell();
translate([0,0,70+46+40]) { jar_adapter(0); gasket(0); }
base_cover(); boards();
color([0.55,0.85,0.95]) translate([-38,18,92]) rotate([0,-70,0]) cylinder(d=16, h=3);
