#!/bin/bash
# Runs every geometry/fit check in feeder_parts.scad in parallel; each must report 0 overlap.
cd "$(dirname "$0")"
CHECKS="${ONLY:-fit_jar_insert fit_jar_locked fit_cover_insert fit_cover_locked fit_turret_insert fit_turret_locked fit_mcap_insert fit_mcap_locked fit_mcap_dome_body fit_hcap_dome_body fit_mcap_dome_core fit_mcap_dome_static check_core_vs_arm0 check_core_vs_arm-30 check_core_vs_arm-60 fit_hcap_insert fit_hcap_locked fit_tip_insert fit_tip_locked fit_tongue_slide check_boards_fit check_boards_clash check_uln_insert check_electronics_vs_food check_motor_fits check_motor_path check_servo_fits check_servo_path check_cart_path check_parts_clash check_food_vs_motor check_servo_vs_food check_wires_vs_food check_wires_vs_motor check_vs_lid check_vs_rim check_tip_in_hole check_flap_swing check_flap_pocket_sealed check_motor_vs_caps check_servo_vs_caps}"
for m in $CHECKS; do
 ( rm -f /tmp/f2_$m.stl; openscad -o /tmp/f2_$m.stl -D "PART=\"$m\"" -D FN=48 feeder_parts.scad >/tmp/f2_$m.log 2>&1
   python3 - "$m" <<'PY'
import re,sys,numpy as np,os
m=sys.argv[1]; p=f'/tmp/f2_{m}.stl'
t=open(p).read() if os.path.exists(p) else ''
T=np.array(re.findall(r'vertex\s+(\S+)\s+(\S+)\s+(\S+)',t),float).reshape(-1,3,3)
v=abs(np.einsum('ij,ij->i',T[:,0],np.cross(T[:,1],T[:,2])).sum()/6) if len(T) else 0
err=any('ERROR' in l for l in open(f'/tmp/f2_{m}.log'))
P=T.reshape(-1,3)
loc=f"  at {P.min(0).round(1)}..{P.max(0).round(1)}" if v>0.5 else ''
print(f"{'FAIL' if v>0.5 or err else 'ok  '} {m:26s} overlap {v:8.2f} mm3{' ERROR' if err else ''}{loc}")
PY
 ) &
done; wait
openscad -o /tmp/l.csg -D 'PART="check_lid_landing"' feeder_parts.scad 2>&1 | grep ECHO
