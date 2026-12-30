set -eu
p=$(realpath "$1")
python3 verification/reference.py "$p"
root=$PWD
cd "$p"
"${MAGIC:-magic}" -dnull -T "$PDK_ROOT/sky130A/libs.tech/magic/sky130A.tech" <"$root/verification/magic.cmd" >magic-standalone.log 2>&1
test -s magic.spice
netgen-lvs -batch lvs "magic.spice alu" "reference.spice alu" "$PDK_ROOT/sky130A/libs.tech/netgen/sky130A_setup.tcl" compare.log >netgen.log 2>&1
tail -1 compare.log | grep -i "Circuits match uniquely"
