#!/bin/sh
set -eu
mkdir -p build
for top in "${@:-core}"; do
    yosys -Q -l reports/$top.yosys.log -p "
        read_verilog -Irtl rtl/*.v
        hierarchy -check -top $top
        proc; opt; check -assert
        select -assert-none t:\$dlatch t:\$adlatch
        show -format dot -prefix docs/$top $top
        synth -top $top -flatten
        check -assert
        tee -o reports/$top.stat stat
        write_verilog -noattr build/$top.net.v
    " >build/$top.out
    dot -Tsvg docs/$top.dot -o docs/$top.svg
    cat reports/$top.stat
done
