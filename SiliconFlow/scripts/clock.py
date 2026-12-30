"""KLayout layer view of routed clock geometry isolated by DEF net names."""
import os,re,sys,tempfile
from pathlib import Path
from klayout import db,lay
p=Path(sys.argv[1])
tech=Path(os.environ['PDK_ROOT'])/'sky130A/libs.tech/klayout/tech'
hd=Path(os.environ['HD'])
s=(p/'final.def').read_text()
head,nets=re.split(r'(?m)^NETS \d+ ;',s)
head=head.split('COMPONENTS ')[0]
items=re.findall(r'(?ms)^    - (?:clk |clknet_).*?;',nets)
assert len(items)>1
routes=['    - '+i.split()[1]+' + USE CLOCK'+i.split('+ USE CLOCK',1)[1] for i in items]
with tempfile.TemporaryDirectory() as d:
    tmp=Path(d)/'clock.def'
    tmp.write_text(head+f'NETS {len(items)} ;\n'+'\n'.join(routes)+'\nEND NETS\nEND DESIGN\n')
    t=db.Technology()
    t.load(str(tech/'sky130A.lyt'))
    opts=t.load_layout_options
    cfg=opts.lefdef_config
    cfg.read_lef_with_def=False
    cfg.lef_files=[str(hd/'techlef/sky130_fd_sc_hd__nom.tlef')]
    cfg.map_file=str(tech/'sky130A.map')
    opts.lefdef_config=cfg
    layout=db.Layout()
    layout.read(str(tmp),opts)
    file=str(Path(d)/'clock.gds')
    layout.write(file)
    v=lay.LayoutView()
    v.load_layout(file,True)
    v.max_hier()
    v.set_config('background-color','#101723')
    v.set_config('grid-visible','false')
    v.set_config('text-visible','false')
    for layer in v.each_layer():
        layer.visible=layer.source_layer in range(67,73) and layer.source_datatype in (20,44)
        layer.frame_color={67:0xfbd46d,68:0x5af7ed,69:0x68e7ff,70:0xffb650,71:0xfd6596,72:0xfabaff}.get(layer.source_layer,0xdddddd)
        layer.fill_color=layer.frame_color
        layer.width=3
    v.zoom_fit()
    v.save_image(str(p/'clock.png'),1600,1600)
    print('Routed DEF clock nets',len(routes),[r.split()[1] for r in routes])
