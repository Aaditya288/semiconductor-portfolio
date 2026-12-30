"""Summarize constraint and path details from full_clock_expanded text."""
from pathlib import Path
import re,csv
p=Path('layouts/base_20_45')
with open('reports/paths.csv','w',newline='') as f:
    w=csv.writer(f)
    w.writerow('stage launch_pin capture_pin launch_clock_ns launch_Q_ns logic_ns wire_ns capture_arrival_ns slew_viol cap_viol fanout_viol'.split())
    for log in ['flow','tuned','finish','retry','full']:
        if not (p/(log+'.log')).exists():continue
        for section in (p/(log+'.log')).read_text().split('STAGE ')[1:]:
            stage=section.splitlines()[0]
            path=section.split('data arrival time')[0]
            steps=[]
            for line in path.splitlines():
                m=re.search(r'([-\d.]+)\s+([-\d.]+)\s+[\^v]\s+(\S+) \(sky130',line)
                if m: steps.append((float(m[1]),float(m[2]),m[3]))
            if not steps:continue
            i=next((k for k,s in enumerate(steps) if s[2].endswith('/Q')),None)
            if not i:continue
            logic=sum(z[0] for z in steps[i+2::2])
            wire=sum(z[0] for z in steps[i+1::2])
            counts=[]
            for name in ['slew','capacitance','fanout']:
                part=section.split('\nmax '+name+'\n')
                counts.append(part[1].split('\n\nDesign area')[0].split('\nmax ')[0].count('(VIOLATED)') if len(part)>1 else 0)
            w.writerow([stage,steps[i][2],steps[-1][2],steps[i-1][1],steps[i][0],round(logic,4),round(wire,4),steps[-1][1],*counts])
