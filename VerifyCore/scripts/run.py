from pathlib import Path as P
import subprocess as sp
import os,sys,re,json
from tests.cases import cases
from tests.mutations import faults
from verification.model import Oracle

seeds=list(map(int,os.getenv('SEEDS','17 73 2027').split()))
P('build').mkdir(exist_ok=True)
names=[]
with open('build/vectors','w') as out:
    m=Oracle(out)
    for index,(name,ops,rng) in enumerate(cases(seeds),1):
        names.append(name)
        m.run(index,ops,rng)
P('build/gold').write_text(''.join(f'{x:08x}\n' for x in m.ram))

def run(label,src,wave=False):
    exe='build/'+label
    sp.run(['iverilog','-g2012','-s','tb','-o',exe,src,'verification/tb.sv'],check=True)
    p=sp.run(['vvp',exe]+(['+wave'] if wave else []),text=True,stdout=sp.PIPE,stderr=sp.STDOUT,timeout=120)
    log=[]
    for line in p.stdout.splitlines():
        if line.startswith('BIN '):
            if label=='clean': m.hits[line.split()[1]]+=1
            continue
        if line.startswith(('BEGIN ','PASS ')):
            line+=' '+names[int(line.split()[1])-1]
        log.append(line)
    text='\n'.join(log)+'\n'
    P('results/'+label+'.log').write_text(text)
    return p.returncode,text

src='rtl/dma.sv'
rc,log=run('clean',src,True)
passed=re.findall(r'^PASS (\d+) (.*)$',log,re.M)
if rc or [n for _,n in passed]!=names or f'COMPLETE {m.cycles}\n' not in log:
    sys.exit(log[-600:])
print(f'{len(names)} cases passed, 0 failures, {m.cycles} cycles')
goals=['interrupt']
for group,values in [('size','min mid max'),('align','0 1 2 3'),('error','length mode alignment overflow range overlap'),
                     ('state','0 1 2'),('reset','0 1 2'),('src','0 1 2 3'),('dst','0 1 2 3')]:
    goals += [group+'_'+v for v in values.split()]
goals += [f'cross_{s}_{e}' for s in ['min','mid','max'] for e in range(2)]
goals += [f'stall_{w}_{d}' for w in range(2) for d in range(4)]
miss=[k for k in goals if not m.hits[k]]
P('reports/coverage.json').write_text(json.dumps(dict(seeds=seeds,cycles=m.cycles,passed=len(names),
    failed=0,total_bins=len(goals),missing=miss,hits={k:m.hits[k] for k in goals}),indent=2)+'\n')
print('Uncovered:',miss)
if '--bugs' in sys.argv:
    table=['# Mutation audit','','Variant | Root cause | First case | Detector | Result | Log','---|---|---|---|---|---']
    for label,(old,new,why,detector) in faults.items():
        rtl=P(src).read_text()
        assert rtl.count(old)==1
        path=P('build/'+label+'.sv')
        path.write_text(rtl.replace(old,new))
        rc,log=run(label,path)
        first=re.findall(r'^BEGIN \d+ (.*)$',log,re.M)[-1]
        if rc==0 or not re.search(r'FATAL: .*: '+detector+r'\b',log): sys.exit(log[-500:])
        table.append(f'{label}|{why}|{first}|{detector}|Detected|[log](../results/{label}.log)')
    P('reports/bugs.md').write_text('\n'.join(table)+'\n')
    print('All seven detected')
if miss: sys.exit('incomplete coverage')
