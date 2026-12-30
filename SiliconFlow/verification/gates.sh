set -euo pipefail
set -x
for d in ${@:-base split}; do
  iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY= -s check -o results/$d.gate tb/check.sv "$HD"/verilog/{primitives,sky130_fd_sc_hd}.v results/$d.v
  vvp results/$d.gate +DATA=results/${d%_route}.mem
done
