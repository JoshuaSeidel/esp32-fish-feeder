#!/bin/bash
# run_one.sh <V> <MOUNT> : export + every check for one variant (same steps as run_all.sh)
cd "$(dirname "$0")"; V=$1; M=$2
echo "######## $V $M"; ./export.sh $V $M 2>&1 | tail -4
if [ $V = straight ]; then O=30; S=1; else O=73.0175; S=-1; fi
~/.venvs/cad/bin/python check_v2.py asm/${V}_${M} --out $O --sdir $S 2>&1 | grep -E "^FAIL|^SNAP|SUMMARY|Error|Traceback"
./scad_checks.sh $V $M 2>&1 | grep -v "^PASS"; echo "scad checks done $V $M"
