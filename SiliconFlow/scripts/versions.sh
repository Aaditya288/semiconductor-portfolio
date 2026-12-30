set -e
python3 -V
iverilog -V
yosys -V
openroad -version
sta -version
klayout -b -v
openlane --version
volare --version
dot -V
sha256sum "$LIB"
ls "$HD"/lib/*.lib | xargs -n1 basename
