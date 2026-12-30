set -eu
export OUT=$1 DESIGN=$(basename "$1"|cut -d_ -f1) CLOCK_PERIOD=$(basename "$1"|cut -d_ -f2)
openroad -no_init -threads 1 -exit openroad/resume.tcl >"$OUT/resume.log" 2>&1
