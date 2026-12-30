set -eu
export OUT=$1 DESIGN=$(basename "$1"|cut -d_ -f1) CLOCK_PERIOD=20
openroad -no_init -threads 3 -exit openroad/bounded.tcl >"$OUT/finish.log" 2>&1
