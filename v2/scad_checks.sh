#!/bin/bash
# scad_checks.sh <V> <MOUNT> : coverage / sealing checks that are easiest in OpenSCAD. Each must export EMPTY.
V=${1:-offset}; M=${2:-rim}; D=checks/${V}_${M}; mkdir -p $D
C="check_auger_socket_closed check_hw_inside check_food_vs_hw check_food_sealed check_square_covered check_drop_in_hole check_fin_in_square fit_gate_seals fit_gate_opens check_chamber_sealed check_plate_covers fit_button_rest fit_mount_on_rim check_auger_seal check_drop_clear check_tool_access"
for c in $C; do
  rm -f $D/$c.stl
  openscad -o $D/$c.stl -D "V=\"$V\"" -D "MOUNT=\"$M\"" -D "PART=\"$c\"" feeder_v2.scad >$D/$c.log 2>&1 &
done
wait
for c in $C; do
  if grep -q "ERROR" $D/$c.log; then echo "ERROR $c (see $D/$c.log)"; continue; fi
  f=$(grep -c facet $D/$c.stl 2>/dev/null); if [ "${f:-0}" -gt 0 ]; then echo "FAIL $c ($f facets)"; else echo "PASS $c"; fi
done
