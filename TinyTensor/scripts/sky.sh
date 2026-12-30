#!/usr/bin/env bash
set -euo pipefail
mkdir -p build results
if [[ ! -f build/sky.lib ]]; then
    curl -fLsS https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/master/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib -o build/sky.lib
fi
echo 'ec0e1067a35c8bf20b11e58d1e8ac53326067e4dac84a125cc1b917a3518d0d9  build/sky.lib' | sha256sum -c -
printf "set_driving_cell sky130_fd_sc_hd__buf_2\nset_load 20\n" > build/abc.constr
for top in tinytensor serial_mac; do
    yosys -ql "results/$top.sky.log" -p "
        read_verilog -sv rtl/*.v
        synth -flatten -top $top -noabc
        dfflibmap -liberty build/sky.lib
        abc -liberty build/sky.lib -constr build/abc.constr -D 20000
        clean
        tee -o results/$top.sky.rpt stat -liberty build/sky.lib
        write_verilog -noattr -noexpr results/$top.sky.v
    "
    TOP=$top sta -no_init -exit scripts/sta.tcl > "results/$top.sta.rpt" 2>&1
    grep 'slack (' "results/$top.sta.rpt"
    if grep -i '^error' "results/$top.sta.rpt"; then exit 1; fi
done
# Functional, zero-delay models derived locally from Liberty.
yosys -q -p 'read_liberty -ignore_miss_func -ignore_miss_dir build/sky.lib; write_verilog -noattr build/models.v'
bash scripts/test.sh sky
