"""Rebuild both precise SVG figures with the Python standard library."""
from pathlib import Path

def canvas(h):
    return [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 {h}" width="800" height="{h}">',
            '<rect width="100%" height="100%" rx="15" fill="#102139"/>',
            '<g font-family="Arial,sans-serif" font-size="16" text-anchor="middle" fill="#f3f6fc">']

def label(x,y,text,color="#f3f6fc",size=16):
    svg.append(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}">{text}</text>')

def box(x,y,w,h,color):
    svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="6" fill="{color}"/>')

def save(name):
    Path(f'docs/{name}.svg').write_text('\n'.join(svg+['</g></svg>']))

mint, gold = '#6cead4', '#ffc875'
svg=canvas(468)
label(400,35,'TinyTensor  /  Registered data paths',size=23)
for i in range(4):
    label(242+144*i,76,f'B column {i}',gold)
    label(80,149+84*i,f'A row {i}',mint)
    for j in range(4):
        x,y=242+144*j,143+84*i
        box(x-52,y-22,104,44,'#254365')
        label(x,y+6,f'C[{i},{j}]')
        label(x-73,y+7,'→',mint,26)
        label(x,y-35,'↓',gold,24)
label(400,448,'Each cell holds its own sum. Arrows carry signed bytes one hop per clock.')
save('mesh')
svg=canvas(322)
label(400,36,'Skew and fill  /  Compute edge after acceptance',size=22)
for t in range(10):
    x=183+61*t
    label(x,77,t+1)
    for i in range(4):
        k=t-i
        live=0<=k<4
        box(x-27,91+i*41,54,34,'#146b68' if live else '#203952')
        label(x,114+i*41,f'k={k}' if live else '0',mint if live else '#98abc2')
    label(x,287,sum(0<=t-i-j<4 for i in range(4) for j in range(4)),gold)
for i in range(4):
    label(77,114+i*41,f'Lane {i}')
label(77,287,'Useful MACs',gold)
save('schedule')
