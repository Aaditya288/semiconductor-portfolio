#!/bin/sh
# Show that a plausible ALU sign bug is caught by the processor scoreboard.
set -eu
sed 's/\$signed(a)<\$signed(b)/a<b/' rtl/execute.v > build/broken.v
iverilog -g2012 -Irtl -s processor_tb -o build/mutant rtl/core.v rtl/decode.v rtl/nanocore.v rtl/state.v build/broken.v tb/processor.sv
if vvp build/mutant +case=edges > build/mutant.log 2>&1; then
    echo "ERROR: mutant survived"
    exit 1
fi
grep 'step 5 got' build/mutant.log
echo 'PASS: the test rejected the unsigned SLT mutant.'
