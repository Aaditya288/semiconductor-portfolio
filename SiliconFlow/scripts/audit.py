"""Check evidence consistency. No implicit pass for missing files or failed physical checks."""
from pathlib import Path
import re,xml.etree.ElementTree as et,sys
def require(condition,msg):
    if not condition: raise RuntimeError(msg)
for kind in ['test','gates']:
    require(Path('reports/'+kind+'.log').read_text().count('PASS 14100 cycles')==2,kind)
for d in ['base','split']:
    r=Path('results')
    require(len((r/(d+'.mem')).read_text().splitlines())==14100,d+' vectors')
    require((r/(d+'.vcd')).stat().st_size>10000,d+' VCD')
    require('Chip area for module' in Path('reports/'+d+'.synth.log').read_text(),d+' area')
    require('Equivalence successfully proven!' in Path('reports/'+d+'.roundtrip.log').read_text(),d+' roundtrip')
    require('sky130_fd_sc_hd__dfxtp_' in (r/(d+'.v')).read_text(),d+' mapped cells')
require('Equivalence successfully proven!' in Path('reports/base.formal.log').read_text(),'generic proof')
for name in ('base_20_45','base_20_30','base_20_60','split_20_45'):
    p=Path('layouts')/name
    for filename in ('floorplan.def','placed.def','cts.def','final.def','final.v','final.sdc','final.spef','final.sdf','final.lef','alu.gds','drc.xml','antenna.rpt','compare.log'):
        require((p/filename).is_file(),str(p/filename))
    require((p/'alu.gds').read_bytes()[:4]==bytes.fromhex('00060002'),name+' GDS header')
    require('GDS re-read: alu' in (p/'stream.log').read_text(),name+' stream-out')
    require('*D_NET' in (p/'final.spef').read_text(),name+' SPEF')
    xml=et.parse(p/'drc.xml')
    require(xml.find('items') is not None,name+' DRC database')
    drc=len(xml.findall('items/item'))
    lvs=(p/'compare.log').read_text().strip().endswith('Circuits match uniquely.')
    route=(p/'route.drc').read_text().count('violation type:')
    print(name,'router',route,'KLayout markers',drc,'Netgen match',lvs)
    require(not drc and not route and lvs,name+" physical evidence requires investigation")
    require("Netlists don't match" in (p/"lvs.log").read_text(),name+" KLayout verdict changed. Review audit.")
    print("  OPEN: KLayout LVS mismatch. Review lvs-metrics.log.")
print('Core evidence checks passed. Inspect VERIFICATION_STATUS.md for timing, antenna, electrical and simulation failures.')
