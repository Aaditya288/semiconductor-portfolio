#!/bin/sh
set -eu
mkdir -p build
if [ ! -f build/sky.lib ]; then
    curl -fLsS https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/master/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib -o build/sky.lib
fi
sha256sum -c synth/sky.sha256
for top in core pipeline; do
    yosys -Q -l reports/$top.sky.log -p "
        read_verilog -Irtl rtl/*.v
        synth -flatten -noabc -top $top
        dfflibmap -liberty build/sky.lib
        abc -liberty build/sky.lib -constr synth/drive.constr
        clean
        tee -o reports/$top.sky.stat stat -liberty build/sky.lib
        write_verilog -noattr -noexpr -nodec build/$top.sky.v
    " >build/$top.map.out
    grep 'Chip area' reports/$top.sky.stat
done
