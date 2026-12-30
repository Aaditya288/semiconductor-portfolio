set -eu
p=${1:-layouts/base_20_45}
d=$(basename "$p"|cut -d_ -f1)
# Sample later in the cycle so that Q and the clock tree can settle.
sed -e 's/#1;/#7;/' -e 's/#9 clk=0;/#3 clk=0;/' -e '/alu dut/a\ initial $sdf_annotate("layouts/base_20_45/final.sdf",dut);' tb/check.sv > results/annotated.sv
sed -i "s#layouts/base_20_45#$p#g" results/annotated.sv
iverilog -g2012 -gspecify -Ttyp -s check -o results/timed.sim results/annotated.sv "$HD"/verilog/{primitives,sky130_fd_sc_hd}.v "$p/final.v"
vvp results/timed.sim +DATA=results/$d.mem
