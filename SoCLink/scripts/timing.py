"""Draw a short interval from the Icarus VCD, in simulator time steps."""
from pathlib import Path

names = "awvalid awready wvalid wready arvalid arready psel pwrite penable pready bvalid bready rvalid rready".split()
signals = {}
events = {n: [] for n in names}
time = 0
with open("results/system.vcd") as trace:
    for raw in trace:
        line = raw.strip()
        if line.startswith("$var"):
            _, _, _, key, name, *_ = line.split()
            if name in names and name not in signals.values():
                signals[key] = name
        elif line.startswith("#"):
            time = int(line[1:])
            if time > 400000:
                break
        elif line and line[0] in "b01xz":
            value, key = line[1:].split() if line[0]=="b" else (line[0],line[1:])
            if key in signals:
                events[signals[key]].append((time, int("1" in value)))
assert all(events.values())
svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="1210" height="594" viewBox="0 0 1210 594">',
       '<rect width="100%" height="100%" fill="#0e2034"/>',
       '<g font-family="monospace" fill="#ecf5ff">',
       '<text x="24" y="32" font-size="19">SoCLink   /   First write and read   ·   bank   ·   2 waits</text>',
       '<text x="24" y="56">Nanoseconds   |   Vertical guides mark rising edges   |   PSEL shows any selection</text>']
for t in range(5,400,10):
    x=143+2.6*t
    svg.append(f'<path stroke="#284157" d="M{x} 88V575"/>')
    if t%40==5:
        svg.append(f'<text x="{x-8}" y="82">{t}</text>')
for i,name in enumerate(names):
    y=115+i*35
    color="#5ee1c3" if i<6 else "#ffbf66" if i<10 else "#8ec6ff"
    svg.append(f'<text x="24" y="{y-4}" font-size="16">{name.upper()}</text>')
    path=f"M143 {y}"
    for t,v in events[name]:
        path+=f" H{143+t*.0026:.2f} V{y-v*19}"
    svg.append(f'<path d="{path} H1183" fill="none" stroke="{color}" stroke-width="2"/>')
Path("results/timing.svg").write_text("\n".join(svg+["</g></svg>"]))
