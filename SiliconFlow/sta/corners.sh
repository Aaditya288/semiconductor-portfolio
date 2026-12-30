set -euo pipefail
export CLOCK_PERIOD=20
p=${1:-layouts/base_20_45}
export NETLIST=$p/final.v SPEF=$p/final.spef
for corner in tt_025C_1v80 ff_n40C_1v95 ss_100C_1v60; do
  export LIB="$HD/lib/sky130_fd_sc_hd__$corner.lib"
  sta -exit sta/check.tcl >"$p/$corner.log" 2>&1
  ! grep -i '^Error' "$p/$corner.log" || exit 1
  grep 'slack (' "$p/$corner.log"
done
