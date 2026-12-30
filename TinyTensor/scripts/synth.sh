#!/usr/bin/env bash
set -euo pipefail
mkdir -p results
for top in tinytensor serial_mac; do
    yosys -ql "results/$top.yosys.log" -p "
      read_verilog -sv rtl/*.v
      hierarchy -check -top $top
      proc; flatten; opt
      tee -o results/$top.rtl.rpt stat -width
      synth -top $top
      check -assert
      tee -o results/$top.cells.rpt stat
      write_verilog -noattr results/$top.v
    "
done
