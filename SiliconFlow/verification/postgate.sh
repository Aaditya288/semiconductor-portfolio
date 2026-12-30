set -euxo pipefail
p=${1:-layouts/base_20_45}
d=$(basename "$p" |cut -d_ -f1)
iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY= -s check -o results/$d.post.gate tb/check.sv "$HD"/verilog/{primitives,sky130_fd_sc_hd}.v "$p/final.v"
vvp results/$d.post.gate +DATA=results/$d.mem
