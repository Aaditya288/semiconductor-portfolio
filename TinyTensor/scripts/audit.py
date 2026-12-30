"""Check the published reference snapshot after reproducing with pinned tools."""
import json
import re
from pathlib import Path
from xml.etree import ElementTree
for path in Path('.').rglob('*.md'):
    if 'build' in path.parts:
        continue
    for link in re.findall(r'\]\(([^)]+)\)',path.read_text()):
        if not link.startswith('https://'):
            assert (path.parent/link).is_file(), link
for path in Path('docs').glob('*.svg'):
    ElementTree.parse(path)
for src in json.loads(Path('config.json').read_text())['VERILOG_FILES']:
    assert Path(src.split('::')[1]).is_file()
for top,lat,cells,area,setup,hold in [
        ('tinytensor',10,10694,90267.824,10.966,0.128),
        ('serial_mac',64,3333,33465.8464,8.681,0.127)]:
    def read(suffix):
        return Path('results/'+top+suffix).read_text()
    for suffix in ['.log','_gate.log','_sky.log']:
        log=read(suffix)
        assert log.count(' cycles=')==263
        assert log.count('PASS random_')==256
        assert f'4208 lanes, latency={lat}' in log
    assert len(re.findall(r'^  sky130_',read('.sky.v'),re.M))==cells
    assert f'{area:.6f}' in read('.sky.rpt')
    sta=read('.sta.rpt')
    assert 'Error:' not in sta and 'Warning:' not in sta
    for slack in [setup,hold]:
        assert f'{slack:.3f}   slack (MET)' in sta
    print('Checked',top)
