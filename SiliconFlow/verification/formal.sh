set -eu
for d in ${@:-base split}; do
 def=""
 if [ "$d" = split ]; then def="-DSPLIT"; fi
 yosys -p "
  read_verilog -sv $def rtl/alu.sv
  prep -top alu
  techmap; opt
  rename alu gold
  read_verilog results/$d.generic.v
  proc; opt
  rename alu gate
  equiv_make gold gate equiv
  hierarchy -top equiv
  equiv_struct
  equiv_simple -seq 3
  equiv_induct -seq 3
  equiv_status -assert
 " > reports/$d.formal.log 2>&1
done
