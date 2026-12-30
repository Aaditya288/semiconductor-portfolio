#!/bin/bash
# Optional standalone extraction binary used by verification/magic.sh
set -euo pipefail
prefix=$PWD/.tools/magic-local
mkdir -p .tools/magic-src
cd .tools/magic-src
curl --retry 2 -fsSL https://deb.debian.org/debian/pool/main/m/magic/magic_8.3.703.orig.tar.gz | tar xz --strip-components=1
./configure --prefix="$prefix" --with-interpreter=no --without-x --without-cairo --without-opengl --disable-readline
make -j2
make install
