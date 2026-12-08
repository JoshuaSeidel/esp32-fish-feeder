#!/bin/bash
# export.sh <V> <MOUNT> : assembled-position STLs (local frame) for check_v2.py -> asm/<V>_<MOUNT>/
# Every file is deleted first; a part that legitimately renders empty (straight: no spout) leaves no file.
V=${1:-offset}; M=${2:-rim}; D=asm/${V}_${M}; mkdir -p $D
P="A_shell A_base A_auger A_gate A_plate A_spout A_jar_adapter A_mount A_tank A_lid A_dropctx X_can X_ears X_box_bot X_lead X_m3 X_shaft X_bossf X_sv_case X_sv_ears X_sv_boss X_sv_spline X_sv_cable X_uln X_uln_plugs X_esp X_tact X_usb_plug X_screws X_food X_inner X_motor_stop"
rm -f $D/*.stl $D/*.log
n=0
for p in $P; do
  openscad -o $D/$p.stl -D "V=\"$V\"" -D "MOUNT=\"$M\"" -D "PART=\"$p\"" feeder_v2.scad >$D/$p.log 2>&1 &
  n=$((n+1)); if [ $((n % 7)) -eq 0 ]; then wait; fi
done
wait
bad=0
for p in $P; do
  if grep -q "ERROR" $D/$p.log; then echo "FAIL $p (error, see $D/$p.log)"; bad=1
  elif [ ! -s $D/$p.stl ] && ! grep -q "empty" $D/$p.log; then echo "FAIL $p (no output)"; bad=1; fi
done
echo "$(ls $D/*.stl | wc -l | tr -d ' ') STLs"; exit $bad
