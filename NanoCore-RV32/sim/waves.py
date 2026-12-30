"""Render top-level Icarus VCD transitions in Chromium, then capture the viewport."""
import os
from pathlib import Path
from playwright.sync_api import sync_playwright

def read(name):
    signals,changes,depth,t = {},{},0,0
    for line in Path('waves/'+name+'.vcd').read_text().splitlines():
        if line.startswith('$scope'):
            depth+=1
        elif line.startswith('$upscope'):
            depth-=1
        elif line.startswith('$var') and depth==1:
            _,_,width,code,key,_ = line.split(maxsplit=5)
            signals[code]=key
            changes[key]=[]
        elif line.startswith('#'):
            t=int(line[1:])/1000
        elif line and line[0] in '01xzbr':
            v,k=line[1:].split() if line[0] in 'br' else (line[0],line[1:])
            if k in signals:
                changes[signals[k]].append((t,v))
    return changes

def draw(page,name,title,start,keys):
    data=read(name)
    end=start+100
    def x(t):
        return 180+(t-start)*11
    body=['<body style="margin:0;background:#101c2f"><svg width="1320" height="580" font-family="monospace">']
    def label(u,v,s,c='#eaf3ff',size=16,align='start'):
        body.append(f'<text x="{u}" y="{v}" fill="{c}" font-size="{size}" text-anchor="{align}">{s}</text>')
    label(32,40,title,size=23)
    label(1280,40,'NanoCore RV32   /   time in ns   /   buses in hex','#93b0ce',14,'end')
    for t in range(start,end+1,5):
        xx=x(t)
        body.append(f'<path d="M{xx} 85V540" stroke="#293f58"/>')
        if t%10==5:
            label(xx,75,t,'#a2bdd7',14,'middle')
    for k,key in enumerate(keys.split()):
        y=114+50*k
        label(30,y+5,key)
        color='#ffc163' if key in ('stalled','flushed','we') else '#53dfc4'
        events=[(start,[v for t,v in data[key] if t<=start][-1])]
        events+=[(t,v) for t,v in data[key] if start<t<end]+[(end,'')]
        for (t,v),(u,_) in zip(events,events[1:]):
            l,r=x(t),x(u)
            if key in ('clk','valid','reg_we','we','stalled','flushed'):
                z=y-12 if v=='1' else y+12
                d=f'M{l} {z}H{r}'+(f'V{2*y-z}' if u<end else '')
            else:
                d=f'M{l} {y}l5 -15H{r-5}L{r} {y}l-5 15H{l+5}Z'
                val='X' if 'x' in v else f'{int(v,2):08X}'
                label((l+r)/2,y+5,val,'#d1f6ff',14,'middle')
            body.append(f'<path d="{d}" stroke="{color}" fill="none" stroke-width="1.8"/>')
    label(30,563,name+'.vcd   /   sample immediately before rising edges   /   ignore retirement buses when valid = 0','#93b0ce',14)
    page.set_content(''.join(body)+'</svg></body>')
    page.screenshot(path='docs/'+name+'.png')

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv('CHROME'))
    page=browser.new_page(viewport={'width':1320,'height':580})
    draw(page,'single_fibonacci','Single cycle   /   final two iterations',485,
         'clk pc retire_insn next_pc reg_we wb we wdata addr')
    draw(page,'pipe_sum','Pipeline   /   load-use stall and redirect',205,
         'clk pc stalled flushed valid retire_pc retire_insn reg_we wb')
    browser.close()
