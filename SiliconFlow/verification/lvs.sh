set -eu
p=$1
python3 verification/reference.py "$1"
python3 verification/primitive.py "$1"
klayout -b -r "$PDK_ROOT/sky130A/libs.tech/klayout/lvs/sky130.lvs" -rd input="$PWD/$p/alu.gds" -rd schematic="$PWD/$p/klayout.spice" -rd report="$PWD/$p/lvs.lvsdb" -rd target_netlist="$PWD/$p/extracted.spice" -rd top_lvl_pins=true -rd lvs_sub=VSS -rd thr=2 -rd run_mode=deep -rd schematic_simplify=true -rd combine=true -rd purge=true -rd purge_nets=true >"$p/lvs.log" 2>&1
grep -i 'netlists match' "$p/lvs.log"
