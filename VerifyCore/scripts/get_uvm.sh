#!/bin/bash
set -eu
mkdir -p build
curl -fLsS https://www.accellera.org/images/downloads/standards/uvm/UVM-1800.2-2020.3.1.tar.gz -o build/uvm.tar.gz
echo '0d6a2ca5811c787e5aa1e945abaaaa5d5c295148d5e704c9fa910d7b288cbcf7  build/uvm.tar.gz' | sha256sum -c -
tar xf build/uvm.tar.gz -C build
