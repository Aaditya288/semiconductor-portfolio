set -euo pipefail
export DESIGN=${1:-base} CLOCK_PERIOD=${2:-20} UTIL=${3:-45}
export OUT=layouts/${DESIGN}_${CLOCK_PERIOD}_$UTIL
mkdir -p "$OUT"
openroad -no_init -threads 1 -exit openroad/flow.tcl >"$OUT/flow.log" 2>&1
