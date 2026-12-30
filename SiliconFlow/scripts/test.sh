set -euo pipefail
set -x
python3 reference_model/generate.py
for d in base split; do
  opts=()
  if [[ $d == split ]]; then opts=(-DSPLIT); fi
  iverilog -g2012 -s check "${opts[@]}" -o results/$d.sim rtl/alu.sv tb/check.sv
  vvp results/$d.sim +DATA=results/$d.mem +TRACE=results/$d.vcd
done
