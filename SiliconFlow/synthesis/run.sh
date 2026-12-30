set -euo pipefail
set -x
for d in base split; do
 def=""
 if [[ $d == split ]]; then def="-DSPLIT"; fi
 cat >results/$d.ys <<YS
read_verilog -sv $def rtl/alu.sv
hierarchy -check -top alu
proc
opt
check -assert
select -assert-none t:\$dlatch
show -format svg -prefix reports/$d alu
synth -top alu -noabc
stat
write_verilog -noattr results/$d.generic.v
dfflibmap -liberty $LIB
abc -liberty $LIB $(awk 'NF && !/^#/ {printf "-dont_use %s ",$1}' "$PDK_ROOT"/sky130A/libs.tech/openlane/sky130_fd_sc_hd/{drc_exclude,no_synth}.cells)
clean
read_liberty -lib -ignore_miss_func $LIB
hierarchy -check -top alu
check -assert
stat -liberty $LIB
write_verilog -noattr -noexpr -nodec results/$d.v
YS
 yosys -l reports/$d.synth.log results/$d.ys
done
