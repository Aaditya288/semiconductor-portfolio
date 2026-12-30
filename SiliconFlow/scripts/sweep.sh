set -euo pipefail
export DESIGN=base OUT=layouts/base_20_45
for CLOCK_PERIOD in 40 20 10; do
 export CLOCK_PERIOD
 awk -v t="$CLOCK_PERIOD" '/^#/{print "#" substr($0,2)*t/20;next}1' results/base.vcd >"$OUT/period$CLOCK_PERIOD.vcd"
 openroad -no_init -threads 1 -exit sta/routed.tcl >"$OUT/period$CLOCK_PERIOD.log" 2>&1
 rm "$OUT/period$CLOCK_PERIOD.vcd"
done
