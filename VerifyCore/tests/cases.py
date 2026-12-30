from dataclasses import dataclass
from random import Random

@dataclass(frozen=True)
class Copy:
    s:int=0
    d:int=2048
    n:int=4
    cfg:int=1
    read:int=0
    write:int=0
    abort:int=-1   # completed words before reset
    phase:int=1
    interfere:bool=False

def cases(seeds):
    c=Copy
    directed=dict(idle_reset=[],single=[c(n=1)],multi=[c(cfg=0)],
        maximum=[c(n=64,d=3840)],adjacent=[c(d=16)],edge=[c(s=4092,d=0,n=1,cfg=0)],
        slow_read=[c(read=9)],slow_write=[c(write=12)],
        abort_read=[c(abort=0)],abort_write=[c(abort=2,phase=2),c(s=2048,d=512)],
        busy_writes=[c(n=6,interfere=True)],zero=[c(n=0)],long=[c(n=65)],
        reserved=[c(cfg=3)],bad_src=[c(s=4096)],bad_dst=[c(d=8192)],
        wrap_src=[c(s=0xfffffffc)],wrap_dst=[c(d=0xfffffff8)],
        cross_end=[c(d=4092)],mis_src=[c(s=1)],mis_dst=[c(d=2050)],
        mis_both=[c(s=3,d=2049)],same=[c(d=0)],forward=[c(d=8)],
        reverse=[c(s=8,d=0)],recovery=[c(n=0),c()],restart=[c(n=2),'again'],
        max_masked=[c(n=64,cfg=0)],short_stalls=[c(read=1,write=1)])
    for name,ops in directed.items():
        yield name,ops,Random(0)
    for seed in seeds:
        r=Random(seed)
        for i in range(50):
            n=r.choice([1,64,r.randint(2,63)])
            s,d=r.randrange(1025-n),r.randrange(1025-n)
            while abs(s-d)<n:
                d=r.randrange(1025-n)
            yield f'random_{seed}_{i}',[c(4*s,4*d,n,r.randrange(2),-1,-1)],r
