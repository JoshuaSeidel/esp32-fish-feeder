#!/bin/bash
# render.sh : review pictures (review/*.png + 900 px *_s.jpg) from the checked assembled-position STLs in asm/<V>_<MOUNT>/
# Run ./run_all.sh first (it exports asm/). Cut views use halves pre-cut at y = 0 (asm/<V>_<MOUNT>_cut/).
cd "$(dirname "$0")"
~/.venvs/cad/bin/python - <<'EOF' || exit 1
import numpy as np, trimesh, manifold3d as m3, os
keep = m3.Manifold.cube([600, 600, 600]).translate([-300, -600, -300])
for V in ["offset_rim", "straight_rim"]:
    D = f"asm/{V}"; O = f"asm/{V}_cut"; os.makedirs(O, exist_ok=True)
    for f in os.listdir(O): os.remove(f"{O}/{f}")
    for n in ["A_shell", "A_base", "A_jar_adapter", "A_auger", "A_gate", "A_plate", "A_spout", "A_mount", "X_can", "X_ears", "X_box_bot",
              "X_shaft", "X_bossf", "X_sv_case", "X_sv_ears", "X_sv_boss", "X_sv_spline", "X_sv_cable"]:
        if not os.path.exists(f"{D}/{n}.stl"): continue
        t = trimesh.load(f"{D}/{n}.stl", force="mesh")
        m = m3.Manifold(m3.Mesh(vert_properties=np.asarray(t.vertices, np.float32), tri_verts=np.asarray(t.faces, np.uint32))) ^ keep
        mm = m.to_mesh(); trimesh.Trimesh(np.asarray(mm.vert_properties)[:, :3], np.asarray(mm.tri_verts)).export(f"{O}/{n}.stl")
    for n in ["X_esp", "X_usb_plug", "A_tank"]: trimesh.load(f"{D}/{n}.stl", force="mesh").export(f"{O}/{n}.stl")
print("cuts ok")
EOF
# per-layout values: jar seat height from the adapter STL, layout numbers from the A_base echo
defs() {
  local d=asm/$1
  local jz=$(~/.venvs/cad/bin/python -c "import trimesh; print(round(trimesh.load('$d/A_jar_adapter.stl').bounds[1][2], 2))")
  local e=$(grep "ECHO: OUT" $d/A_base.log | sed 's/ECHO: //')
  local v; for k in ANG LIFT SLOPE JCX JCY; do v=$(echo "$e" | grep -o "$k = [-0-9.e]*" | sed 's/.* = //'); printf -- '-D %s=%s ' $k $v; done
  printf -- '-D JAR_Z=%s' $jz
}
rm -f review/*.png review/*_s.jpg review/*.log
R() { openscad -o review/$1.png --imgsize=1400,1100 --projection=${5:-p} --colorscheme=Tomorrow --camera=$3 -D "DIR=\"asm/$2\"" -D "VIEW=\"$4\"" $(defs $2) render.scad >review/$1.log 2>&1 || echo "FAIL $1"; }
R 01_offset_rim offset_rim 25,0,30,82,0,35,860 closed & R 02_straight_rim straight_rim 5,0,75,55,0,30,740 closed & R 03_offset_glass offset_glass 20,0,60,62,0,30,800 closed & R 04_straight_glass straight_glass 5,0,60,62,0,150,780 closed & wait
R 05_cutaway offset_rim 20,0,40,80,0,180,430 cut & R 05b_cutaway_straight straight_rim 10,0,40,80,0,180,400 cut & R 06_inside offset_rim 20,0,25,35,0,200,390 inside & R 07_exploded offset_rim 30,-20,130,62,0,0,1750 exploded & wait
R 10_nose_cut offset_rim 70,0,0,88,0,180,200 nose_cut & R 10b_nose_cut_straight straight_rim 40,0,0,88,0,180,200 nose_cut & R 11_underside offset_rim 60,0,0,130,0,200,320 underside & R 12_plate_parts offset_rim 45,0,0,60,0,200,460 plate_parts & wait
R 13_swing offset_rim 66,6,0,180,0,0,150 swing o & R 14_side_gap offset_rim 25,0,30,90,0,180,420 closed o & R 15_lid_out offset_rim 20,20,20,85,0,270,820 lid_out o & wait
for f in review/*.png; do sips -Z 900 "$f" --out "${f%.png}_s.jpg" -s format jpeg >/dev/null; done
grep -l "ERROR\|WARNING: Can't open\|WARNING: Ignoring" review/*.log; echo "$(ls review/*.png | wc -l | tr -d ' ') renders"
