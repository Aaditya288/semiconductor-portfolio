#!/usr/bin/env bash
set -euo pipefail
iverilog -V >build/version 2>&1
head -1 build/version
for pair in 2:731 0:109 7:9021; do
    waits=${pair%:*}
    seed=${pair#*:}
    iverilog -g2012 -s system_tb -Psystem_tb.WAITS="$waits" -o build/system rtl/*.sv tb/system_tb.sv
    flags=()
    if [[ "$waits" == 2 ]]; then flags+=(+trace); fi
    vvp build/system "+seed=$seed" "${flags[@]}"
done
iverilog -g2012 -s adapter_tb -o build/adapter rtl/*.sv tb/adapter_tb.sv
vvp build/adapter
