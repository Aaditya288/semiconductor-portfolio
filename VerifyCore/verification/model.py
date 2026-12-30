"""Compile command-level expectations independently of simulated RTL."""
from collections import Counter

def reject(t):
    if not 1<=t.n<=64: return 'length'
    if t.cfg not in (0,1): return 'mode'
    if t.s%4 or t.d%4: return 'alignment'
    if max(t.s,t.d)+4*t.n>2**32: return 'overflow'
    if max(t.s,t.d)+4*t.n>4096: return 'range'
    if abs(t.s-t.d)<4*t.n: return 'overlap'

class Oracle:
    def __init__(self,out):
        self.out=out
        self.ram=[0xdeadbeef ^ (i*0x10203) for i in range(1024)]
        self.clear()
        self.hits=Counter()
        self.cycles=0

    def clear(self):
        self.reg=[0]*8
        self.status=self.irq=self.left=0

    def cycle(self,r=5,x=None,ready=1,reset=0,phase=0,a=0,data=0):
        self.reg[5]=self.status
        # Drive inputs and expected pre-edge observations on one line.
        fields=[self.case,reset,int(x is not None),r,x or 0,ready,phase,a,data,
                self.status,self.irq,self.left,self.reg[r]]
        print(*(format(v,'x') for v in fields),file=self.out)
        self.cycles+=1
        self.irq=0
        if reset: self.clear()
        elif x is not None and r<4 and phase==0: self.reg[r]=x

    def run(self,index,ops,rng):
        self.case=index
        self.cycle(reset=1)
        self.cycle()
        for op in ops:
            if op!='again':
                t=op
                for r,x in enumerate([t.s,t.d,t.n,t.cfg]): self.cycle(r,x)
            self.cycle(4,1)
            problem=reject(t)
            self.hits['align_'+str(int(bool(t.s%4))+2*int(bool(t.d%4)))]+=1
            if problem:
                self.status=4
                self.hits['error_'+problem]+=1
                continue
            self.status=1
            self.left=t.n
            size='min' if t.n==1 else 'max' if t.n==64 else 'mid'
            self.hits['size_'+size]+=1
            self.hits['src_'+str(t.s//1024)]+=1
            self.hits['dst_'+str(t.d//1024)]+=1
            # Snapshot guarantees that the oracle never samples DUT output.
            words=self.ram[t.s//4:t.s//4+t.n]
            beat=0
            for i,value in enumerate(words):
                for phase,base,delay in [(1,t.s,t.read),(2,t.d,t.write)]:
                    a=base+4*i
                    if i==t.abort and phase==t.phase:
                        self.cycle(ready=0,phase=phase,a=a,data=value)
                        self.cycle(reset=1,phase=phase)
                        break
                    wait=rng.choice([0,0,1,2,3,8]) if delay<0 else delay
                    for j in range(wait+1):
                        r,x=(beat%5,1) if t.interfere else (5,None)
                        self.cycle(r,x,int(j==wait),phase=phase,a=a,data=value)
                        beat+=1
                    if phase==2:
                        self.ram[a//4]=value
                        self.left-=1
                else: continue
                break
            else:
                self.status=2
                self.irq=t.cfg
                self.hits[f'cross_{size}_{t.cfg}']+=1
        for r in [5,0,1,2,3,4,6,7,5]: self.cycle(r)
