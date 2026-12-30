#!/usr/bin/env bash
# Optional local tool bundle for Debian 13 x86-64. No global installation.
set -euo pipefail
mkdir -p build/tools
cd build/tools
fetch() {
    local path=$1 digest=$2 file=${1##*/}
    if [[ ! -f $file ]]; then
        curl --retry 2 -fsSL "https://deb.debian.org/debian/pool/main/$path" -o "$file"
    fi
    echo "$digest  $file" | sha256sum -c -
    dpkg-deb -x "$file" .
}
fetch i/iverilog/iverilog_11.0-1.1+b1_amd64.deb 14d9d14dc8256fd89667fb68c3bd93f1c57310b9c95b33fb0d4b7719c887ae2f
fetch y/yosys/yosys_0.52-2_amd64.deb c950e58a1f554546a91602e5124eb05019a92040e57b0aaa43cf33b032ee9c40
fetch y/yosys/yosys-abc_0.52-2_amd64.deb f54c92c5ce88959f6aedc71c7b01eaf2b39d6c8c3e5f02784b6ce24736dc50e4
fetch o/opensta/opensta_0~20191111gitc018cb2+dfsg-1.1_amd64.deb 070f1da9b307cc9273453ea50e7dffbadf1b95ee8712f2430f518bc7008e4e10
ln -sfn lib/x86_64-linux-gnu usr/x86_64-linux-gnu
