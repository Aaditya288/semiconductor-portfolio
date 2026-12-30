"""Generate one edge per line with an independent mathematical oracle."""
import random
from collections import deque
M=2**32
def signed(x):
    return x-M if x>=M//2 else x

def alu(k,a,b):
    x,y=signed(a),signed(b)
    n=b%32
    exact=[x+y,x-y,x<y,a<b,a&b,a|b,a^b,a*2**n,a//2**n,x//2**n,x*y,0,0,0,0,0][k]
    r=exact%M
    c=(k==0 and a+b>=M) or (k==1 and a>=b)
    v=k<2 and not -M//2<=exact<M//2
    return (8+4*(r==0)+2*c+v)*M+r

def vectors():
    yield 1,1,0,1,2
    bounds=[0,1,2,15,16,31,32,33,65535,65536,M//2-1,M//2,M-1,M-2,0xaaaaaaaa,0x55555555]
    for k in range(16):
        for a in bounds:
            for b in bounds:
                yield 0,1,k,a,b
    for seed in (130,2026):
        g=random.Random(seed)
        for i in range(5000):
            yield int(i%701==1),int(g.randrange(5)!=0),g.randrange(11),g.randrange(M),g.randrange(M)
    for i in range(3):
        yield 0,0,0,0,0

for name,d in [('base',1),('split',2)]:
    q=deque([0]*d)
    count=0
    with open('results/'+name+'.mem','w') as f:
        for rst,valid,k,a,b in vectors():
            if rst:
                q=deque([0]*d)
            q.append(alu(k,a,b) if valid and not rst else 0)
            expected=q.popleft()
            count+=expected>>35
            print(f'{rst*32+valid*16+k:02x}{a:08x}{b:08x}{expected:09x}',file=f)
    print(name,'valid outputs',count)
