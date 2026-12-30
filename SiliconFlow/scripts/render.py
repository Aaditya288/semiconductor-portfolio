"""Headless KLayout views of the actual GDS."""
import klayout.lay as lay
import klayout.db as db
import os,sys
from pathlib import Path
p=Path(sys.argv[1])
view=lay.LayoutView()
view.load_layout(str(p/'alu.gds'),True)
lyp=Path(os.getenv("PDK_ROOT","."))/"sky130A/libs.tech/klayout/tech/sky130A.lyp"
if lyp.is_file(): view.load_layer_props(str(lyp))
view.max_hier()
view.set_config('background-color','#101723')
view.set_config('grid-visible','false')
view.set_config('text-visible','false')
box=view.active_cellview().cell.dbbox()
c=box.center()
for label,layers,w in [('chip',None,box.width()*1.04),('pdn',{71,72},box.width()*1.04),('metal',{68,69,70,71,72},85),('rows',{64,65,66,67,68},45),('cell',None,12)]:
    for layer in view.each_layer():
        if layer.source_layer>=0:
            layer.visible=(layers is None or layer.source_layer in layers) and layer.source_datatype in (20,44,16)
    view.zoom_box(db.DBox(c.x-w/2,c.y-w/2,c.x+w/2,c.y+w/2))
    view.save_image(str(p/(label+'.png')),1400,1400)
