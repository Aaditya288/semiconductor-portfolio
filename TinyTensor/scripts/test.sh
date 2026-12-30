#!/usr/bin/env bash
set -euo pipefail
mkdir -p build results
python3 scripts/vectors.py
for top in tinytensor serial_mac; do
    flags=()
    [[ $top == serial_mac ]] && flags+=(-DSERIAL)
    src=(rtl/*.v)
    name=$top
    if [[ ${1:-} == sky ]]; then
        src=(build/models.v "results/$top.sky.v")
        name=${top}_sky
    elif [[ ${1:-} == gate ]]; then
        src=("results/$top.v")
        name=${top}_gate
    fi
    iverilog -g2012 -s check "${flags[@]}" -o "build/$name" "${src[@]}" tb/check.sv
    opts=()
    [[ -n ${1:-} ]] || opts+=(+trace)
    vvp "build/$name" "${opts[@]}" > "results/$name.log" || { tail "results/$name.log"; exit 1; }
    grep 'PASS 263' "results/$name.log"
done
