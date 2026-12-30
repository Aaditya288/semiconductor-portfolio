import subprocess as sp
import sys
from pathlib import Path
from model import run
from programs import cases,assemble

def call(*args):
    p = sp.run(args,stdout=sp.PIPE,text=True)
    if p.returncode:
        print(p.stdout)
        p.check_returncode()
    return p.stdout

def save(path,rows):
    Path(path).write_text(''.join(' '.join(f'{v:08x}' for v in row)+'\n' for row in rows))

def test(arch):
    gate = arch.startswith('net_')
    mode = arch.split('_')[-1]
    flags = ['-DPIPELINE'] if mode=='pipe' else []
    log = []
    def record(s):
        print(s,flush=True)
        log.append(s)
    def compile_tb(top,file):
        sources = sorted(map(str,Path('rtl').glob('*.v')))
        if gate:
            topfile = 'core' if mode=='single' else 'pipeline'
            sources = ['-DNETLIST','rtl/state.v','rtl/nanocore.v',f'build/{topfile}.net.v']
        call('iverilog','-g2012','-Irtl',*flags,'-s',top,'-o','build/'+arch,
             *sources,'tb/'+file+'.sv')
    total=0
    vectors=[]
    for name,code,answer in cases():
        words=assemble(name,code)
        rows,regs,mem,fault=run(words)
        assert (fault is None)==(answer is not None)
        if isinstance(answer,int):
            assert mem[0]==answer
        if name=='edges':
            assert regs[1:12]==[2**31,2**31-1,2**31,2**31,1,2**32-1,1,2**31,0,2**32-1,2**32-1]
        stores=[r[-1] for r in rows if r[-1] is not None]
        base='build/'+name
        save(base+'.stores',stores)
        save(base+'.regs',[(v,) for v in regs])
        Path(base+'.trace').write_text(
            f'{len(rows)} {len(stores)} {int(fault is not None)} {fault or 0:x}\n'+
            ''.join(' '.join(f'{v:08x}' for v in row[:-1])+'\n' for row in rows))
        total+=len(rows)
        vectors.append(name)
    for unit in [] if gate else 'alu decoder immediate control branch execute pc regfile imem dmem'.split():
        compile_tb(unit+'_tb','units')
        call('vvp','build/'+arch)
        record('PASS unit '+unit)
    compile_tb('processor_tb','processor')
    for name in vectors:
        wave=[] if gate or name.startswith('random') else [f'+wave=waves/{arch}_{name}.vcd']
        output=call('vvp','build/'+arch,'+case='+name,*wave)
        record(next(s for s in output.splitlines() if s.startswith('PASS')))
    record(f'{arch}: {len(vectors)} cases, {total} retirements')
    Path('reports/'+arch+'.log').write_text('\n'.join(log)+'\n')

if __name__=='__main__':
    Path('build').mkdir(exist_ok=True)
    for architecture in sys.argv[1:] or ['single','pipe']:
        assert architecture in ('single','pipe','net_single','net_pipe')
        test(architecture)
