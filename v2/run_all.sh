#!/bin/bash
# run_all.sh : export + every check for all four variants (bash: no zsh word-splitting surprises)
cd "$(dirname "$0")"
for V in offset straight; do for M in rim glass; do
  echo "######## $V $M"; ./export.sh $V $M 2>&1 | tail -4
  if [ $V = straight ]; then O=30; S=1; else O=73.0175; S=-1; fi
  ~/.venvs/cad/bin/python check_v2.py asm/${V}_${M} --out $O --sdir $S 2>&1 | grep -E "^FAIL|^SNAP|SUMMARY|Error|Traceback"
  ./scad_checks.sh $V $M 2>&1 | grep -v "^PASS"; echo "scad checks done $V $M"
done; done; echo ALLDONE
