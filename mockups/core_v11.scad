// Core v11: food path and electronics fully separated.
//   FOOD PATH   jar adapter -> sealed funnel (60 deg walls) -> 14 mm outlet in the centre of the turret port.
//               Nothing but food touches it.
//   ELECTRONICS separate sealed bay in the rear lobe (toward the mount), walled off from the funnel.
//               Own twist-lock cover underneath. Wires reach the dispense-module connector through
//               a walled pocket beside the turret - never through the food path.
VIEW = "cut";     // cut | under | exploded
$fn = 72;
LOBE = [-36, 0];          // electronics lobe centre
module outer() hull() {
    cylinder(d=60, h=2);
    translate([0,0,20]) scale([1,1,0.6]) sphere(d=74);
    translate([0,0,40]) cylinder(d=88, h=12);
    translate([LOBE[0],0,0]) cylinder(d=46, h=2);
    translate([LOBE[0],0,30]) scale([1,1,0.7]) sphere(d=46);
}
module funnel() hull() { translate([0,0,46]) cylinder(d=60, h=0.1); translate([0,0,8]) cylinder(d=14, h=0.1); }
module food_path() { funnel(); translate([0,0,-1]) cylinder(d=14, h=9.1); translate([0,0,46]) cylinder(d=80.6, h=20); }
module bay() difference() {
    translate([LOBE[0],0,3]) cylinder(d=38, h=34);
    hull() { translate([0,0,46]) cylinder(d=66, h=0.1); translate([0,0,8]) cylinder(d=20, h=0.1); translate([0,0,-1]) cylinder(d=20, h=1); }   // funnel + 3 mm wall
}
module conn_pocket() translate([-17,-5,-1]) cube([7,10,9]);                     // 8-pin socket, beside the food outlet
module wire_duct() hull() { translate([-21,0,4]) sphere(r=2.5); translate([-14,0,4]) sphere(r=2.5); }
module core() color([0.22,0.22,0.24]) difference() {
    outer();
    food_path(); bay(); conn_pocket(); wire_duct();
    translate([LOBE[0],0,-1]) cylinder(d=38, h=4.01);                             // electronics cover opening
    translate([0,0,-1]) difference() { cylinder(d=40.4, h=3); cylinder(d=20, h=3); }   // turret ring seat
}
module cover() color([0.48,0.48,0.5]) translate([LOBE[0],0,0]) cylinder(d=37.6, h=3);
module boards() {
    color([0.1,0.45,0.2]) translate([LOBE[0]-14,2,5]) cube([32,1.6,30]);       // ULN2003 standing
    color([0.1,0.1,0.35]) translate([LOBE[0]-9,4,5]) cube([18,1.2,22.5]);        // ESP32-C3 standing
    color([0.95,0.95,0.9]) translate([-16.5,-4.5,0]) cube([6,9,7]);              // 8-pin socket
    color([0.85,0.2,0.1]) hull() { translate([LOBE[0]+8,0,18]) sphere(1.2); translate([-15,0,6]) sphere(1.2); }
}
module pellets() color([0.6,0.35,0.15]) for (i=[0:60]) let(z=10+(i*37)%34, r=(z-8)/38*24*((i*13)%10)/10, a=i*67)
    translate([r*cos(a), r*sin(a), z]) sphere(r=1.6, $fn=10);
if (VIEW == "cut") {
    difference() { core(); translate([-100,-100,-50]) cube([200,100,200]); }
    cover(); boards();
    intersection() { pellets(); translate([-100,0,-50]) cube([200,100,200]); }
    color([0.6,0.35,0.15]) for (i=[0:4]) translate([0,2,6-i*5]) sphere(r=1.6,$fn=10);
}
if (VIEW == "under") { core(); }
if (VIEW == "exploded") { core(); translate([0,0,-40]) { cover(); boards(); } }
