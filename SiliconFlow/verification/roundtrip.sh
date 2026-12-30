# Check that writing and re-reading generic Verilog preserves the synthesized design.
set -eu
for d in base split; do
 def=""
 if [ "$d" = split ]; then def="-DSPLIT"; fi
 yosys -p "
  read_verilog -sv $def rtl/alu.sv
  synth -top alu -noabc
  rename alu gold
  read_verilog results/$d.generic.v
  setattr -mod -unset top gold
  proc; opt; techmap; opt
  rename alu gate
  equiv_make gold gate equiv
  hierarchy -top equiv
  equiv_struct
  equiv_simple -seq 2
  equiv_status -assert
 " >reports/$d.roundtrip.log 2>&1
done
