set -eu
export CHECKPOINT=$1 OUT=$2 DESIGN=$(basename "$1"|cut -d_ -f1) CLOCK_PERIOD=20
mkdir -p "$OUT"
openroad -no_init -threads 4 -exit openroad/tuned.tcl >"$OUT/tuned.log" 2>&1
