set -eu
export CASE=$(realpath "$1")
python3 verification/reference.py "$1"
magic -dnull -noconsole -rcfile "$PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc" "$PWD/verification/extract.tcl" >"$CASE/magic.log" 2>&1
netgen-lvs -batch lvs "$CASE/magic.spice alu" "$CASE/reference.spice alu" "$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl" "$CASE/compare.log" >"$CASE/netgen.log" 2>&1
tail -1 "$CASE/compare.log" | grep -i "Circuits match uniquely"
