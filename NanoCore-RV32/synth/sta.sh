#!/bin/sh
set -eu
for top in core pipeline; do
    TOP=$top sta -no_init -exit synth/timing.tcl > reports/$top.sta 2>&1
    if grep -q '^Error' reports/$top.sta; then exit 1; fi
    grep -E 'Warning|slack' reports/$top.sta
done
