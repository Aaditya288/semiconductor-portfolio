"""Stream the routed DEF with the PDK's mapping and full cell geometries."""
import klayout.db as db
import os,sys
from pathlib import Path
p=Path(sys.argv[1])
tech=Path(os.environ['PDK_ROOT'])/'sky130A/libs.tech/klayout/tech'
hd=Path(os.environ['HD'])
t=db.Technology()
t.load(str(tech/'sky130A.lyt'))
opts=t.load_layout_options
cfg=opts.lefdef_config
cfg.read_lef_with_def=False
cfg.lef_files=[str(hd/'techlef/sky130_fd_sc_hd__nom.tlef'),str(hd/'lef/sky130_fd_sc_hd.lef')]
cfg.map_file=str(tech/'sky130A.map')
opts.lefdef_config=cfg
layout=db.Layout()
layout.read(str(p/'final.def'),opts)
for cell in layout.each_cell():
    if cell.name.startswith('sky130_'):
        cell.clear()
layout.read(str(hd/'gds/sky130_fd_sc_hd.gds'))
out=db.Layout()
out.dbu=layout.dbu
top=out.create_cell('alu')
top.copy_tree(layout.cell('alu'))
missing=[c.name for c in out.each_cell() if c.is_empty()]
if missing: raise RuntimeError(missing)
out.write(str(p/'alu.gds'))
check=db.Layout()
check.read(str(p/'alu.gds'))
print('GDS re-read:',check.top_cell().name,check.cells(),'cells',check.top_cell().dbbox())
