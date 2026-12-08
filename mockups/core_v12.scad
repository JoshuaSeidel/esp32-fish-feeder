// Core v12: electronics bay entirely BEHIND the funnel (no shared space), USB-C straight out the back.
// x = toward the tank (front), -x = back (mount side / wall), z = up.
VIEW = "cut";       // cut | back | check
$fn = 72;
WALL = 3;
FUN_TOP_D = 60; FUN_TOP_Z = 46; FUN_BOT_D = 14; FUN_BOT_Z = 8;
FUN_MAX_R = FUN_TOP_D/2 + WALL;          // 33: funnel + its wall never extends behind x = -33
BAY = [-60, -36, -22, 22, 3, 44];        // x0,x1,y0,y1,z0,z1 : starts 3 mm behind the funnel wall
USB = [-60, 14, 9];                      // port centre on the back face (y, z)
RAIL_Y = -12;                            // mount dovetail moved to the other side of the back

module funnel_solid(grow=0) hull() {
    translate([0,0,FUN_TOP_Z]) cylinder(d=FUN_TOP_D+2*grow, h=0.1);
    translate([0,0,FUN_BOT_Z]) cylinder(d=FUN_BOT_D+2*grow, h=0.1);
}
module food_path() { funnel_solid(); translate([0,0,-1]) cylinder(d=14, h=FUN_BOT_Z+1.1); translate([0,0,FUN_TOP_Z]) cylinder(d=80.6, h=20); }
module outer() hull() {
    cylinder(d=60, h=2);
    translate([0,0,20]) scale([1,1,0.6]) sphere(d=74);
    translate([0,0,40]) cylinder(d=88, h=12);
    translate([-50,0,2]) scale([0.8,1,1]) cylinder(d=56, h=1);
    translate([-50,0,26]) scale([0.65,1,1.15]) sphere(d=52);
}
module bay() translate([BAY[0],BAY[2],BAY[4]]) cube([BAY[1]-BAY[0],BAY[3]-BAY[2],BAY[5]-BAY[4]]);
module usb_port() translate([USB[0]-5,USB[1],USB[2]]) rotate([0,90,0]) hull() for (s=[-1,1]) translate([0,s*3.6,0]) cylinder(d=7.2, h=10);
module rail_slot() translate([-64,RAIL_Y-8,12]) cube([8,16,30]);
module core() color([0.42,0.42,0.45]) difference() {
    outer(); food_path(); bay(); usb_port(); rail_slot();
    translate([-48,0,-1]) cylinder(d=40, h=4.01);                                         // round bay opening (twist-lock cover)
    translate([-21,-5,-1]) cube([7,10,9]);                                                // 8-pin socket pocket (walled, beside outlet)
}
// ---------- electronics (all inside BAY) ----------
module esp32()   color([0.1,0.1,0.35]) translate([-57.8, USB[1]-9, USB[2]-2.6]) cube([22.5, 18, 1.2]);     // flat, USB edge at the back wall
module usbc()    color([0.75,0.75,0.78]) translate([-58.6, USB[1]-4.5, USB[2]-1.6]) cube([7.5, 9, 3.2]);
module uln2003() color([0.1,0.45,0.2]) translate([-56, -12, 12]) cube([16, 32, 31]);                    // standing, components incl.
module wiring()  color([0.85,0.2,0.1]) hull() { translate([-40,0,14]) sphere(1.2); translate([-40,0,4]) sphere(1.2); }
module electronics() { esp32(); usbc(); uln2003(); wiring(); }
module plug() color([0.3,0.3,0.32]) translate([-60,USB[1],USB[2]]) rotate([0,-90,0]) { hull() for (s=[-1,1]) translate([0,s*3,0]) cylinder(d=6,h=8); translate([0,0,8]) cylinder(d=4,h=30); }

if (VIEW == "check") {   // must render EMPTY: electronics vs funnel + its wall
    intersection() { electronics(); funnel_solid(WALL); }
}
if (VIEW == "cut") {
    difference() { core(); translate([-100,-100,-50]) cube([200,100,200]); }
    electronics(); plug();
    color([0.6,0.35,0.15]) for (i=[0:40]) let(z=10+(i*37)%34, r=(z-8)/38*26*((i*13)%10)/10, a=180+(i*67)%180)
        translate([r*cos(a), abs(r*sin(a))*0.3+3, z]) sphere(r=1.6, $fn=10);
}
module bay_cover() color([0.42,0.42,0.45]) translate([-48,0,0]) difference() {
    cylinder(d=39.6, h=3);
    translate([0,0,-0.01]) difference() { cylinder(d=46, h=0.5); cylinder(d=38.8, h=0.5); }   // thin seam line
}
if (VIEW == "back") { core(); plug(); }
if (VIEW == "closed") { core(); bay_cover(); plug(); }
