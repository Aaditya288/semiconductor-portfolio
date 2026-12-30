"""Tabulate final reports, keeping incomplete runs and their missing fields explicit."""
from pathlib import Path
import csv,re,xml.etree.ElementTree as et
NA='NOT AVAILABLE'
def last(rx,s):
    hits=re.findall(rx,s,re.M)
    return hits[-1] if hits else NA
def read(f):
    return f.read_text(errors='replace') if f.exists() else ''
def count(file):
    s=read(file)
    return s.count('(VIOLATED)') if 'No paths found' in s or 'Endpoint' in s else NA
def drc(p):
    x=p/'drc.xml'
    if x.is_file() and et.parse(x).find('items') is not None:
        return len(et.parse(x).findall('items/item'))
    return NA
rows=[]
stages=[]
for p in sorted(Path('layouts').glob('*_*_*')):
    d,t,u=p.name.split('_')
    s=read(p/'flow.log')
    logs=s+''.join(read(p/(k+'.log')) for k in ['resume','retry','tuned','finish','full'])
    synth=read(Path('reports')/(d+'.synth.log'))
    die=last(r'DIEAREA .*?\( (\d+) (\d+) \) ;',read(p/'floorplan.def'))
    for stage in ['synth','placed','cts','routed','period40','period20','period10']:
        txt=read(p/(stage+'.log')) if stage.startswith('period') else logs
        key='STAGE '+stage+'\n'
        if key not in txt: continue
        section=txt.split(key)[-1].split('STAGE ')[0]
        sl=re.findall(r'^worst slack ([-.\d]+)',section,re.M)
        if len(sl)!=2: continue
        tns=last(r'^tns ([-.\d]+)',section)
        v=[count(p/(stage+'.'+typ+'.rpt')) for typ in ['max','min']]
        area=last(r'^Design area (\d+) u',section)
        util=last(r'^Design area \d+ u\^2 (\d+)%',section)
        path=section.split('data arrival time')[0]
        ends=[last(k+r': (\S+)',path) for k in ['Startpoint','Endpoint']]
        arr=last(r'([.\d]+) +data arrival time',section.split('data required time')[0])
        stages.append([p.name,stage,*sl,tns,*v,*ends,arr,area])
        if stage in ('placed','synth','cts','period20'): continue
        period=int(stage[6:]) if stage.startswith('period') else int(t)
        power=last(r'^Total\s+([\d.e+-]+)\s+([\d.e+-]+)\s+([\d.e+-]+)\s+([\d.e+-]+)\s+100',section)
        lvs=read(p/'lvs.log')
        match='MATCH' if 'Netlists match.' in lvs else ('MISMATCH' if "Netlists don\'t match" in lvs else NA)
        final=read(p/'final.def')
        active=sum('__fill_' not in line and '__tap' not in line for line in final.splitlines() if re.match(r'\s*- \S+ sky130_fd_sc_hd__',line))
        rows.append([p.name,period,1000/period,u,util,*sl,min(0,float(sl[0])),tns,*v,last(r'Number of cells:\s+(\d+)',synth),active or NA,area,int(die[0])*int(die[1])/1e6 if die!=NA else NA,*(power if power!=NA else [NA]*4),last(r'Number of violations = (\d+)\.',logs),drc(p),match,("MATCH" if read(p/"compare.log").strip().endswith("Circuits match uniquely.") else NA),'STA resweep' if stage.startswith('period') else 'Routed STA'])
    if not any(r[0]==p.name for r in rows):
        rows.append([p.name,t,1000/int(t),u]+[NA]*19+['INCOMPLETE'])
def save(name,header,records):
    with open('reports/'+name+'.csv','w',newline='') as f:
        w=csv.writer(f)
        w.writerow(header.split())
        for row in records:
            assert len(row)==len(header.split()),row
            w.writerow(row)
save('timing','run stage max_slack_ns min_slack_ns setup_TNS_ns setup_viol hold_viol launch capture arrival_ns area_um2',stages)
save('ppa','run period_ns target_MHz target_util_pct achieved_pct setup_slack_ns hold_slack_ns setup_WNS_ns setup_TNS_ns setup_viol hold_viol mapped_cells final_nonfill_nontap_cells area_um2 die_um2 internal_W switching_W leakage_W total_W router_markers DRC_markers KLayout_LVS Netgen_LVS status',rows)
