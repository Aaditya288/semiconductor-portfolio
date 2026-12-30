set -eu
p=$1
klayout -b -r "$PDK_ROOT/sky130A/libs.tech/klayout/drc/sky130A.lydrc" -rd input="$PWD/$p/alu.gds" -rd report="$PWD/$p/drc.xml" >"$p/drc.log" 2>&1
python3 - "$p/drc.xml" <<'PY'
import sys,xml.etree.ElementTree as et
from collections import Counter
r=et.parse(sys.argv[1])
assert r.find('items') is not None
items=r.findall('items/item')
print('DRC markers',len(items),Counter(x.findtext('category') for x in items))
sys.exit(bool(items))
PY
