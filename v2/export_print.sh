#!/bin/bash
# export_print.sh : every printable part in its print orientation -> stl/  (old files deleted first; jar_adapter is the proven print, kept)
cd "$(dirname "$0")"
J="shell:offset shell:straight base:offset base:straight auger:offset auger:straight floor_plate:offset floor_plate:straight spout:offset gate:offset mount:rim:mount_rim mount:glass:mount_glass thumbscrew:offset glass_pad:offset"
find stl -name "*.stl" ! -name "jar_adapter.stl" -delete; rm -f stl/*.log
n=0
for j in $J; do
  IFS=: read P V O <<< "$j"
  if [ "$P" = mount ]; then out=$O; M=$V; V=offset; else M=rim; case $P in shell|base|auger|floor_plate) out=${P}_$V;; *) out=$P;; esac; fi
  openscad -o stl/$out.stl -D "V=\"$V\"" -D "MOUNT=\"$M\"" -D "PART=\"$P\"" feeder_v2.scad >stl/$out.log 2>&1 &
  n=$((n+1)); if [ $((n % 7)) -eq 0 ]; then wait; fi
done
wait
bad=0
for f in stl/*.log; do if grep -q ERROR $f || [ ! -s ${f%.log}.stl ]; then echo "FAIL $f"; bad=1; fi; done
echo "$(ls stl/*.stl | wc -l | tr -d ' ') print STLs"; exit $bad
