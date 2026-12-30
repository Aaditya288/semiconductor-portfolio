#!/usr/bin/env bash
# Debian 13 amd64. Run from project root. No root required for local tools.
set -euo pipefail
root=$PWD/.tools
mkdir -p "$root"
python3 -m venv "$root/venv"
source "$root/venv/bin/activate"
pip install -r requirements.txt
volare enable --pdk sky130 0fe599b2afb6708d281543108caf8310912f54af
uv python install 3.10.22
cd "$root"
for pkg in i/iverilog/iverilog_12.0-2+b1 y/yosys/yosys_0.52-2 y/yosys/yosys-abc_0.52-2 o/opensta/opensta_0~20191111gitc018cb2+dfsg-1.1 t/tclreadline/tcl-tclreadline_2.3.8-1 k/klayout/klayout_0.30.0-1+b1 r/ruby3.3/libruby3.3_3.3.8-2 q/qtxmlpatterns-opensource-src/libqt5xmlpatterns5_5.15.15-2; do
  file=${pkg##*/}_amd64.deb
  curl --retry 2 -fsSL "https://deb.debian.org/debian/pool/main/${pkg}_amd64.deb" -o "$file"
  dpkg-deb -x "$file" .
done
curl --retry 2 -fsSL https://github.com/Precision-Innovations/OpenROAD/releases/download/2024-12-14/openroad_2.0-17598-ga008522d8_amd64-ubuntu-22.04.deb -o road.deb
dpkg-deb -x road.deb .
ln -sfn lib/x86_64-linux-gnu usr/x86_64-linux-gnu
sed -i "s@/usr/lib/@$root/usr/lib/@g;s@LD_LIBRARY_PATH=@LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:@" usr/bin/klayout
cd ..
source scripts/activate.sh
openroad -version
yosys -V
klayout -b -v
