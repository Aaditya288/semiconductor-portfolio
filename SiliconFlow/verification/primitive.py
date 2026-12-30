from pathlib import Path
import sys,re
p=Path(sys.argv[1])
# KLayout's reader expects primitive MOS instances and SI dimensions.
# Open-PDKs SPICE expresses the numerical dimensions in micrometres.
def primitive(m):
    return 'M'+m[1]+f' w={float(m[2])*1e-6:g}u l={float(m[3])*1e-6:g}u'
source=(p/'reference.spice').read_text()
converted,n=re.subn(r'(?im)^X(\d+ [^\n]+ sky130_fd_pr__\w+) w=([0-9.e+-]+)u l=([0-9.e+-]+)u$',primitive,source)
def diode(m):
    return f'D{m[1]} perim={float(m[2])*1e-12:g} area={float(m[3])*1e-24:g}'
converted,k=re.subn(r'(?im)^XD(\d+ \S+ \S+ sky130_fd_pr__diode_\w+) perim=([0-9.e+-]+) area=([0-9.e+-]+)$',diode,converted)
assert n and n+k==source.count('sky130_fd_pr__')
(p/'klayout.spice').write_text(converted)
