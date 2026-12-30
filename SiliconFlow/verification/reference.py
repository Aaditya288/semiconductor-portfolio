"""Bind the OpenROAD top-level instance list to transistor subcircuits by port order."""
from pathlib import Path
import re,sys,os
p=Path(sys.argv[1])
lib=Path(os.environ['HD'])
def parse(file):
    text=file.read_text().replace('\n+',' ')
    return {m[1]: (m[2].split(),m[0]) for m in re.finditer(r'(?ims)^\.subckt\s+(\S+)[ \t]+([^\n]+)\n.*?^\.ends[^\n]*',text)}
a=parse(lib/'cdl/sky130_fd_sc_hd.cdl')
b=parse(lib/'spice/sky130_fd_sc_hd.spice')
top=(p/'final.cdl').read_text()
cells=sorted(set(re.findall(r'sky130_fd_sc_hd__\w+',top)))
assert cells
with (p/'reference.spice').open('w') as f:
    print('* SKY130 standard-cell reference',file=f)
    for name in cells:
        assert a[name][0]==b[name][0],(name,a[name][0],b[name][0])
        print(b[name][1],file=f)
    print(top,file=f)
print('Checked pin order for',len(cells),'cell types')
