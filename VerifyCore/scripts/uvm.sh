#!/bin/bash
set -eu
: "${UVM_HOME:?Set UVM_HOME to extracted Accellera root}"
mkdir -p build
${VERILATOR:-verilator-cli} --binary --timing -j 4 -Wno-fatal -DUVM_NO_DPI -I"$UVM_HOME/src" "$UVM_HOME/src/uvm_pkg.sv" rtl/dma.sv verification/properties.sv --assert uvm/top.sv --top-module top --Mdir build/smoke >results/smoke_build.log 2>&1
timeout 120 build/smoke/Vtop +verilator+seed+321 >results/smoke.log 2>&1
for s in ERROR FATAL; do grep -Eq "UVM_$s *: +0" results/smoke.log; done
test "$(grep -c "^UVM_INFO.*"'\[COPY\]' results/smoke.log)" = 12
